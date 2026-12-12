-- =====================================================================
-- MyAirbnb — 02_triggers.sql : triggers de integridade e regras de negócio
-- Os erros usam SQLSTATE '45000' com mensagens em português, que a
-- aplicação PHP mostra diretamente ao utilizador.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

DELIMITER $$

-- ---------------------------------------------------------------------
-- 0. Funções auxiliares usadas pelos triggers
-- ---------------------------------------------------------------------
-- Data de fim atual de um contrato (considera a última renovação)
DROP FUNCTION IF EXISTS fn_fim_contrato $$
CREATE FUNCTION fn_fim_contrato(p_contrato INT UNSIGNED)
RETURNS DATE
READS SQL DATA
BEGIN
  RETURN COALESCE(
    (SELECT MAX(data_fim) FROM renovacao_contrato WHERE id_contrato = p_contrato),
    (SELECT data_fim FROM contrato WHERE id_contrato = p_contrato));
END $$

-- TRUE se o imóvel já estiver ocupado em algum dia de [p_inicio, p_fim[
-- por uma reserva ativa (Pendente/Aceite) ou por um contrato não cancelado
-- (incluindo os períodos de renovação). p_excluir = reserva a ignorar.
DROP FUNCTION IF EXISTS fn_imovel_ocupado $$
CREATE FUNCTION fn_imovel_ocupado(p_imovel INT UNSIGNED, p_inicio DATE, p_fim DATE,
                                  p_excluir INT UNSIGNED)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
  RETURN EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_imovel = p_imovel
                    AND r.id_reserva <> p_excluir
                    AND r.estado_reserva IN ('Pendente','Aceite')
                    AND p_inicio < r.data_check_out
                    AND p_fim    > r.data_check_in)
      OR EXISTS (SELECT 1 FROM contrato c
                   JOIN reserva r ON r.id_reserva = c.id_reserva
                  WHERE r.id_imovel = p_imovel
                    AND r.id_reserva <> p_excluir
                    AND c.estado_contrato <> 'Cancelado'
                    AND p_inicio < fn_fim_contrato(c.id_contrato)
                    AND p_fim    > c.data_inicio);
END $$

-- ---------------------------------------------------------------------
-- 1. Histórico automático de preços (IMOVEL -> HISTORICO_PRECO)
-- ---------------------------------------------------------------------
-- Ao inserir um imóvel abre-se o primeiro período de preço.
DROP TRIGGER IF EXISTS trg_imovel_ai_historico $$
CREATE TRIGGER trg_imovel_ai_historico
AFTER INSERT ON imovel
FOR EACH ROW
BEGIN
  INSERT INTO historico_preco (id_imovel, preco_anunciado, data_inicio, data_fim)
  VALUES (NEW.id_imovel, NEW.preco_anunciado, CURRENT_DATE, NULL);
END $$

-- Ao alterar o preço fecha-se o período em vigor e abre-se um novo.
-- O valor antigo nunca é apagado nem sobrescrito.
DROP TRIGGER IF EXISTS trg_imovel_au_historico $$
CREATE TRIGGER trg_imovel_au_historico
AFTER UPDATE ON imovel
FOR EACH ROW
BEGIN
  IF NEW.preco_anunciado <> OLD.preco_anunciado THEN
    UPDATE historico_preco
       SET data_fim = CURRENT_DATE
     WHERE id_imovel = NEW.id_imovel
       AND data_fim IS NULL;
    INSERT INTO historico_preco (id_imovel, preco_anunciado, data_inicio, data_fim)
    VALUES (NEW.id_imovel, NEW.preco_anunciado, CURRENT_DATE, NULL);
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 2. Reservas: sem sobreposição com outras reservas ativas do mesmo
--    imóvel nem com períodos de BLOQUEIO_DISPONIBILIDADE.
--    Reservas ativas = 'Pendente' ou 'Aceite'.
--    Intervalo da reserva: [check_in, check_out[  (check-out livre)
--    Intervalo do bloqueio: [data_inicio, data_fim] (inclusivo)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_reserva_bi $$
CREATE TRIGGER trg_reserva_bi
BEFORE INSERT ON reserva
FOR EACH ROW
BEGIN
  DECLARE v_estado_imovel VARCHAR(20);

  SELECT estado INTO v_estado_imovel FROM imovel WHERE id_imovel = NEW.id_imovel;
  IF NEW.estado_reserva IN ('Pendente','Aceite') AND v_estado_imovel <> 'Disponível' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O imóvel não está disponível (em manutenção ou inativo).';
  END IF;

  -- Se não for indicado preço, assume-se o preço anunciado atual
  IF NEW.preco_acordado IS NULL THEN
    SET NEW.preco_acordado = (SELECT preco_anunciado FROM imovel WHERE id_imovel = NEW.id_imovel);
  END IF;

  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF fn_imovel_ocupado(NEW.id_imovel, NEW.data_check_in, NEW.data_check_out, 0) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva ou contrato deste imóvel.';
    END IF;
    IF EXISTS (SELECT 1 FROM bloqueio_disponibilidade b
                WHERE b.id_imovel = NEW.id_imovel
                  AND NEW.data_check_in  <= b.data_fim
                  AND NEW.data_check_out >  b.data_inicio) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'As datas coincidem com um período de bloqueio do imóvel.';
    END IF;
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_reserva_bu $$
CREATE TRIGGER trg_reserva_bu
BEFORE UPDATE ON reserva
FOR EACH ROW
BEGIN
  -- Uma reserva que já originou contrato fica congelada
  IF EXISTS (SELECT 1 FROM contrato c WHERE c.id_reserva = OLD.id_reserva) AND
     (NEW.estado_reserva <> OLD.estado_reserva OR NEW.id_imovel <> OLD.id_imovel OR
      NEW.id_inquilino <> OLD.id_inquilino OR NEW.data_check_in <> OLD.data_check_in OR
      NEW.data_check_out <> OLD.data_check_out OR NEW.preco_acordado <> OLD.preco_acordado) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Esta reserva já originou um contrato e não pode ser alterada.';
  END IF;

  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF fn_imovel_ocupado(NEW.id_imovel, NEW.data_check_in, NEW.data_check_out, NEW.id_reserva) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva ou contrato deste imóvel.';
    END IF;
    IF EXISTS (SELECT 1 FROM bloqueio_disponibilidade b
                WHERE b.id_imovel = NEW.id_imovel
                  AND NEW.data_check_in  <= b.data_fim
                  AND NEW.data_check_out >  b.data_inicio) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'As datas coincidem com um período de bloqueio do imóvel.';
    END IF;
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 3. Bloqueios: não podem coincidir com reservas aceites
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_bloqueio_bi $$
CREATE TRIGGER trg_bloqueio_bi
BEFORE INSERT ON bloqueio_disponibilidade
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM reserva r
              WHERE r.id_imovel = NEW.id_imovel
                AND r.estado_reserva = 'Aceite'
                AND r.data_check_in  <= NEW.data_fim
                AND r.data_check_out >  NEW.data_inicio) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O bloqueio coincide com uma reserva aceite deste imóvel.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_bloqueio_bu $$
CREATE TRIGGER trg_bloqueio_bu
BEFORE UPDATE ON bloqueio_disponibilidade
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM reserva r
              WHERE r.id_imovel = NEW.id_imovel
                AND r.estado_reserva = 'Aceite'
                AND r.data_check_in  <= NEW.data_fim
                AND r.data_check_out >  NEW.data_inicio) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O bloqueio coincide com uma reserva aceite deste imóvel.';
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 4. Contratos: só nascem de reservas aceites
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_contrato_bi $$
CREATE TRIGGER trg_contrato_bi
BEFORE INSERT ON contrato
FOR EACH ROW
BEGIN
  IF (SELECT estado_reserva FROM reserva WHERE id_reserva = NEW.id_reserva) <> 'Aceite' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Só é possível criar contrato a partir de uma reserva aceite.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_contrato_bu $$
CREATE TRIGGER trg_contrato_bu
BEFORE UPDATE ON contrato
FOR EACH ROW
BEGIN
  IF NEW.id_reserva <> OLD.id_reserva THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'A reserva de origem de um contrato não pode ser alterada.';
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 5. Renovações: cada período começa quando o anterior termina
--    (sequência sem buracos nem sobreposições)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_renovacao_bi $$
CREATE TRIGGER trg_renovacao_bi
BEFORE INSERT ON renovacao_contrato
FOR EACH ROW
BEGIN
  DECLARE v_fim_anterior DATE;
  DECLARE v_num_esperado INT;

  SELECT COUNT(*) + 1 INTO v_num_esperado
    FROM renovacao_contrato WHERE id_contrato = NEW.id_contrato;
  IF NEW.num_renovacao <> v_num_esperado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O número da renovação tem de ser o seguinte na sequência.';
  END IF;

  SELECT COALESCE(
           (SELECT MAX(data_fim) FROM renovacao_contrato WHERE id_contrato = NEW.id_contrato),
           (SELECT data_fim FROM contrato WHERE id_contrato = NEW.id_contrato))
    INTO v_fim_anterior;
  IF NEW.data_inicio <> v_fim_anterior THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'A renovação tem de começar na data de fim do período anterior.';
  END IF;

  -- o novo período não pode colidir com reservas/contratos de outros inquilinos
  IF fn_imovel_ocupado((SELECT r.id_imovel FROM contrato c JOIN reserva r ON r.id_reserva = c.id_reserva
                         WHERE c.id_contrato = NEW.id_contrato),
                       NEW.data_inicio, NEW.data_fim,
                       (SELECT id_reserva FROM contrato WHERE id_contrato = NEW.id_contrato)) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O período da renovação colide com outra reserva ou contrato do imóvel.';
  END IF;

  IF (SELECT estado_contrato FROM contrato WHERE id_contrato = NEW.id_contrato) = 'Cancelado' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Não é possível renovar um contrato cancelado.';
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 6. Intervenientes: no máximo um Titular por contrato
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_coinq_bi $$
CREATE TRIGGER trg_coinq_bi
BEFORE INSERT ON contrato_inquilino
FOR EACH ROW
BEGIN
  IF NEW.papel = 'Titular' AND EXISTS (
       SELECT 1 FROM contrato_inquilino
        WHERE id_contrato = NEW.id_contrato AND papel = 'Titular') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O contrato já tem um titular.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_coinq_bu $$
CREATE TRIGGER trg_coinq_bu
BEFORE UPDATE ON contrato_inquilino
FOR EACH ROW
BEGIN
  IF NEW.papel = 'Titular' AND EXISTS (
       SELECT 1 FROM contrato_inquilino
        WHERE id_contrato = NEW.id_contrato AND papel = 'Titular'
          AND id_inquilino <> OLD.id_inquilino) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O contrato já tem um titular.';
  END IF;
END $$

-- ---------------------------------------------------------------------
-- 7. Imputações de pagamentos
--    a) o total imputado não pode exceder o valor do pagamento;
--    b) uma obrigação não pode receber mais do que o valor devido;
--    c) quem paga tem de ser interveniente do contrato da obrigação.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_validar_imputacao $$
CREATE PROCEDURE sp_validar_imputacao(
  IN p_pagamento INT UNSIGNED, IN p_obrigacao INT UNSIGNED,
  IN p_valor DECIMAL(10,2), IN p_pag_antigo INT UNSIGNED, IN p_obr_antiga INT UNSIGNED)
BEGIN
  DECLARE v_valor_pag DECIMAL(10,2);
  DECLARE v_ja_pag    DECIMAL(10,2);
  DECLARE v_devido    DECIMAL(10,2);
  DECLARE v_ja_obr    DECIMAL(10,2);

  SELECT valor INTO v_valor_pag FROM pagamento WHERE id_pagamento = p_pagamento;
  -- soma das outras imputações deste pagamento (exclui a própria linha num UPDATE)
  SELECT COALESCE(SUM(valor_imputado), 0) INTO v_ja_pag
    FROM imputacao_pagamento
   WHERE id_pagamento = p_pagamento
     AND NOT (id_pagamento <=> p_pag_antigo AND id_obrigacao <=> p_obr_antiga);
  IF v_ja_pag + p_valor > v_valor_pag THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O total imputado excede o valor do pagamento.';
  END IF;

  SELECT valor_devido INTO v_devido FROM obrigacao WHERE id_obrigacao = p_obrigacao;
  SELECT COALESCE(SUM(valor_imputado), 0) INTO v_ja_obr
    FROM imputacao_pagamento
   WHERE id_obrigacao = p_obrigacao
     AND NOT (id_pagamento <=> p_pag_antigo AND id_obrigacao <=> p_obr_antiga);
  IF v_ja_obr + p_valor > v_devido THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O valor imputado excede o valor em dívida da obrigação.';
  END IF;

  IF NOT EXISTS (
       SELECT 1
         FROM pagamento p
         JOIN obrigacao o           ON o.id_obrigacao = p_obrigacao
         JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato
                                   AND ci.id_inquilino = p.id_inquilino
        WHERE p.id_pagamento = p_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O inquilino que pagou não é interveniente do contrato desta obrigação.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_imputacao_bi $$
CREATE TRIGGER trg_imputacao_bi
BEFORE INSERT ON imputacao_pagamento
FOR EACH ROW
BEGIN
  CALL sp_validar_imputacao(NEW.id_pagamento, NEW.id_obrigacao, NEW.valor_imputado, NULL, NULL);
END $$

DROP TRIGGER IF EXISTS trg_imputacao_bu $$
CREATE TRIGGER trg_imputacao_bu
BEFORE UPDATE ON imputacao_pagamento
FOR EACH ROW
BEGIN
  CALL sp_validar_imputacao(NEW.id_pagamento, NEW.id_obrigacao, NEW.valor_imputado,
                            OLD.id_pagamento, OLD.id_obrigacao);
END $$

-- O valor de um pagamento não pode descer abaixo do que já foi imputado
DROP TRIGGER IF EXISTS trg_pagamento_bu $$
CREATE TRIGGER trg_pagamento_bu
BEFORE UPDATE ON pagamento
FOR EACH ROW
BEGIN
  IF NEW.valor < (SELECT COALESCE(SUM(valor_imputado), 0)
                    FROM imputacao_pagamento WHERE id_pagamento = OLD.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O valor do pagamento é inferior ao total já imputado.';
  END IF;
  IF NEW.id_inquilino <> OLD.id_inquilino AND EXISTS (
       SELECT 1 FROM imputacao_pagamento WHERE id_pagamento = OLD.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Não é possível mudar o inquilino de um pagamento já imputado.';
  END IF;
END $$

DELIMITER ;
