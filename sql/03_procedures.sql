-- =====================================================================
-- MyAirbnb — 03_procedures.sql : função e procedimentos
-- Formalização de contratos e renovações com geração automática das
-- obrigações (proposta, secções 6.2 e 6.3). Cada procedimento corre
-- numa transação: ou tudo é gravado, ou nada é.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

DELIMITER $$

-- ---------------------------------------------------------------------
-- fn_fim_contrato: data de fim atual de um contrato
-- (fim da última renovação ou, se não houver, fim do contrato)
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
  DECLARE v_estado VARCHAR(12);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    SELECT r.data_check_in, r.data_check_out, COALESCE(r.preco_acordado, i.preco_anunciado),
           r.id_inquilino, r.estado_reserva
      INTO v_inicio, v_fim, v_valor, v_inquilino, v_estado
      FROM reserva r JOIN imovel i ON i.id_imovel = r.id_imovel
     WHERE r.id_reserva = p_reserva;

    IF v_estado IS NULL OR v_estado <> 'Aceite' THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Só é possível criar contrato a partir de uma reserva aceite.';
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
-- sp_renovar_contrato: acrescenta um novo período ao contrato, a
-- começar no fim do período anterior (sem apagar os anteriores), e gera
-- as rendas desse período.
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
    IF p_novo_fim <= v_inicio THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A nova data de fim tem de ser posterior ao fim do período atual.';
    END IF;
    SELECT COUNT(*) + 1 INTO v_num FROM renovacao_contrato WHERE id_contrato = p_contrato;

    INSERT INTO renovacao_contrato (id_contrato, num_renovacao, data_inicio, data_fim, valor_acordado)
    VALUES (p_contrato, v_num, v_inicio, p_novo_fim, p_novo_valor);

    CALL sp_gerar_rendas(p_contrato, v_inicio, p_novo_fim, p_novo_valor);
  COMMIT;
END $$

DELIMITER ;
