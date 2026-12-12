-- =====================================================================
-- MyAirbnb — 03_procedures.sql : procedimentos, função e evento
-- Agrupam as operações do ciclo de vida do arrendamento numa transação,
-- para que nunca fiquem dados a meio (ex.: contrato sem obrigações).
-- =====================================================================
USE myairbnb;

DELIMITER $$

-- ---------------------------------------------------------------------
-- fn_fim_contrato: data de fim atual (considera a última renovação)
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_fim_contrato $$
CREATE FUNCTION fn_fim_contrato(p_contrato INT UNSIGNED)
RETURNS DATE
READS SQL DATA
BEGIN
  RETURN COALESCE(
    (SELECT MAX(data_fim) FROM renovacao_contrato WHERE id_contrato = p_contrato),
    (SELECT data_fim FROM contrato WHERE id_contrato = p_contrato));
END $$

-- ---------------------------------------------------------------------
-- sp_gerar_rendas: cria uma obrigação 'Renda' por mês no período
-- [p_inicio, p_fim[. O último mês, se incompleto, é proporcional.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_gerar_rendas $$
CREATE PROCEDURE sp_gerar_rendas(
  IN p_contrato INT UNSIGNED, IN p_inicio DATE, IN p_fim DATE, IN p_valor DECIMAL(10,2))
BEGIN
  DECLARE v_data DATE DEFAULT p_inicio;
  DECLARE v_prox DATE;
  WHILE v_data < p_fim DO
    SET v_prox = v_data + INTERVAL 1 MONTH;
    IF v_prox <= p_fim THEN
      INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
      VALUES (p_contrato, 'Renda', v_data, p_valor);
    ELSE
      INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
      VALUES (p_contrato, 'Renda', v_data,
              ROUND(p_valor * DATEDIFF(p_fim, v_data) / DATEDIFF(v_prox, v_data), 2));
    END IF;
    SET v_data = v_prox;
  END WHILE;
END $$

-- ---------------------------------------------------------------------
-- sp_criar_contrato: converte uma reserva aceite em contrato.
--   * copia datas e preço acordado da reserva (valores congelados);
--   * regista o inquilino da reserva como Titular;
--   * gera a caução (1 renda) e as rendas mensais.
-- Devolve o id do novo contrato em p_id_contrato.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_criar_contrato $$
CREATE PROCEDURE sp_criar_contrato(IN p_reserva INT UNSIGNED, OUT p_id_contrato INT UNSIGNED)
BEGIN
  DECLARE v_inicio DATE;
  DECLARE v_fim DATE;
  DECLARE v_valor DECIMAL(10,2);
  DECLARE v_inquilino INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    SELECT data_check_in, data_check_out, preco_acordado, id_inquilino
      INTO v_inicio, v_fim, v_valor, v_inquilino
      FROM reserva WHERE id_reserva = p_reserva
      FOR UPDATE;

    IF v_inicio IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reserva inexistente.';
    END IF;

    INSERT INTO contrato (id_reserva, data_inicio, data_fim, valor_acordado, estado_contrato)
    VALUES (p_reserva, v_inicio, v_fim, v_valor, 'Em vigor');
    SET p_id_contrato = LAST_INSERT_ID();

    INSERT INTO contrato_inquilino (id_contrato, id_inquilino, papel)
    VALUES (p_id_contrato, v_inquilino, 'Titular');

    INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
    VALUES (p_id_contrato, 'Caução', v_inicio, v_valor);

    CALL sp_gerar_rendas(p_id_contrato, v_inicio, v_fim, v_valor);
  COMMIT;
END $$

-- ---------------------------------------------------------------------
-- sp_renovar_contrato: acrescenta um novo período ao contrato
-- (sem apagar os anteriores) e gera as rendas desse período.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_renovar_contrato $$
CREATE PROCEDURE sp_renovar_contrato(
  IN p_contrato INT UNSIGNED, IN p_novo_fim DATE, IN p_novo_valor DECIMAL(10,2))
BEGIN
  DECLARE v_inicio DATE;
  DECLARE v_num INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    SET v_inicio = fn_fim_contrato(p_contrato);
    IF v_inicio IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Contrato inexistente.';
    END IF;
    SELECT COUNT(*) + 1 INTO v_num FROM renovacao_contrato WHERE id_contrato = p_contrato;

    INSERT INTO renovacao_contrato (id_contrato, num_renovacao, data_inicio, data_fim, valor_acordado)
    VALUES (p_contrato, v_num, v_inicio, p_novo_fim, p_novo_valor);

    -- uma renovação reativa um contrato que tenha terminado
    UPDATE contrato SET estado_contrato = 'Em vigor'
     WHERE id_contrato = p_contrato AND estado_contrato = 'Terminado'
       AND p_novo_fim > CURRENT_DATE;

    CALL sp_gerar_rendas(p_contrato, v_inicio, p_novo_fim, p_novo_valor);
  COMMIT;
END $$

-- ---------------------------------------------------------------------
-- sp_registar_pagamento: regista um pagamento e imputa-o
-- automaticamente às obrigações em dívida mais antigas dos contratos
-- em que o inquilino é interveniente (FIFO). Sobras ficam por imputar.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_registar_pagamento $$
CREATE PROCEDURE sp_registar_pagamento(
  IN p_inquilino INT UNSIGNED, IN p_data DATE, IN p_valor DECIMAL(10,2),
  IN p_metodo VARCHAR(15), OUT p_id_pagamento INT UNSIGNED)
BEGIN
  DECLARE v_resto DECIMAL(10,2) DEFAULT p_valor;
  DECLARE v_obr INT UNSIGNED;
  DECLARE v_divida DECIMAL(10,2);
  DECLARE v_fim BOOL DEFAULT FALSE;
  DECLARE cur CURSOR FOR
    SELECT o.id_obrigacao,
           o.valor_devido - COALESCE((SELECT SUM(ip.valor_imputado)
                                        FROM imputacao_pagamento ip
                                       WHERE ip.id_obrigacao = o.id_obrigacao), 0) AS divida
      FROM obrigacao o
      JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato
     WHERE ci.id_inquilino = p_inquilino
     HAVING divida > 0
     ORDER BY o.data_vencimento, o.id_obrigacao;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo)
    VALUES (p_inquilino, COALESCE(p_data, CURRENT_DATE), p_valor, p_metodo);
    SET p_id_pagamento = LAST_INSERT_ID();

    OPEN cur;
    ciclo: LOOP
      FETCH cur INTO v_obr, v_divida;
      IF v_fim OR v_resto <= 0 THEN
        LEAVE ciclo;
      END IF;
      INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado)
      VALUES (p_id_pagamento, v_obr, LEAST(v_resto, v_divida));
      SET v_resto = v_resto - LEAST(v_resto, v_divida);
    END LOOP;
    CLOSE cur;
  COMMIT;
END $$

-- ---------------------------------------------------------------------
-- sp_atualizar_estados: termina contratos cuja vigência já acabou
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_atualizar_estados $$
CREATE PROCEDURE sp_atualizar_estados()
BEGIN
  UPDATE contrato
     SET estado_contrato = 'Terminado'
   WHERE estado_contrato = 'Em vigor'
     AND fn_fim_contrato(id_contrato) < CURRENT_DATE;
END $$

DELIMITER ;

-- Evento diário que mantém os estados dos contratos atualizados
-- (requer event_scheduler=ON, ativo por omissão no MySQL 8)
DROP EVENT IF EXISTS ev_atualizar_estados;
CREATE EVENT ev_atualizar_estados
  ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 1 HOUR)
  DO CALL sp_atualizar_estados();
