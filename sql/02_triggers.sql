-- =====================================================================
-- MyAirbnb — 02_triggers.sql : triggers prometidos na proposta (6.5)
--   1. arquivamento automático das alterações de preço;
--   2. bloqueio de sobreposição de datas entre reservas do mesmo imóvel
--      e com os períodos de BLOQUEIO_DISPONIBILIDADE;
--   3. o total imputado não pode exceder o valor de cada pagamento.
-- Os erros usam SQLSTATE '45000' com mensagens em português, que a
-- aplicação PHP mostra ao utilizador.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

DELIMITER $$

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
-- 2. Reservas sem sobreposição de datas
--    Só contam as reservas ativas ('Pendente' ou 'Aceite').
--    Reserva: [check_in, check_out[  (no dia do check-out o imóvel fica livre)
--    Bloqueio: [data_inicio, data_fim] (datas inclusivas)
--    Dois períodos sobrepõem-se se cada um começa antes de o outro acabar.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_reserva_bi $$
CREATE TRIGGER trg_reserva_bi
BEFORE INSERT ON reserva
FOR EACH ROW
BEGIN
  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF EXISTS (SELECT 1 FROM reserva r
                WHERE r.id_imovel = NEW.id_imovel
                  AND r.estado_reserva IN ('Pendente','Aceite')
                  AND NEW.data_check_in  < r.data_check_out
                  AND NEW.data_check_out > r.data_check_in) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva deste imóvel.';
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

-- Igual ao anterior, mas ignora a própria reserva que está a ser alterada
DROP TRIGGER IF EXISTS trg_reserva_bu $$
CREATE TRIGGER trg_reserva_bu
BEFORE UPDATE ON reserva
FOR EACH ROW
BEGIN
  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF EXISTS (SELECT 1 FROM reserva r
                WHERE r.id_imovel = NEW.id_imovel
                  AND r.id_reserva <> NEW.id_reserva
                  AND r.estado_reserva IN ('Pendente','Aceite')
                  AND NEW.data_check_in  < r.data_check_out
                  AND NEW.data_check_out > r.data_check_in) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva deste imóvel.';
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
-- 3. Imputações: a soma imputada não pode exceder o valor do pagamento
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_imputacao_bi $$
CREATE TRIGGER trg_imputacao_bi
BEFORE INSERT ON imputacao_pagamento
FOR EACH ROW
BEGIN
  IF (SELECT COALESCE(SUM(valor_imputado), 0) FROM imputacao_pagamento
       WHERE id_pagamento = NEW.id_pagamento) + NEW.valor_imputado
     > (SELECT valor FROM pagamento WHERE id_pagamento = NEW.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O total imputado excede o valor do pagamento.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_imputacao_bu $$
CREATE TRIGGER trg_imputacao_bu
BEFORE UPDATE ON imputacao_pagamento
FOR EACH ROW
BEGIN
  IF (SELECT COALESCE(SUM(valor_imputado), 0) FROM imputacao_pagamento
       WHERE id_pagamento = NEW.id_pagamento
         AND id_obrigacao <> OLD.id_obrigacao) + NEW.valor_imputado
     > (SELECT valor FROM pagamento WHERE id_pagamento = NEW.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O total imputado excede o valor do pagamento.';
  END IF;
END $$

DELIMITER ;
