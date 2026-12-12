-- =====================================================================
-- MyAirbnb — 05_dados.sql : povoamento com dados de teste
-- Conjunto pequeno, para ser fácil de acompanhar na demonstração:
-- 4 proprietários, 6 inquilinos, 6 comodidades, 8 imóveis (1 em
-- manutenção), 8 reservas, 4 contratos (1 renovado, 1 terminado) e
-- pagamentos até 12/12/2026, com rendas em atraso num contrato.
-- Os contratos e as rendas são criados pelos procedimentos, tal como
-- acontece na aplicação.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

-- ---------------------------------------------------------------------
-- Proprietários
-- ---------------------------------------------------------------------
INSERT INTO proprietario (nif, nome, email, telefone, data_registo) VALUES
('213456789', 'Maria Fernanda Costa',  'maria.costa@mail.pt',     '912345678', '2024-05-10'),
('224567890', 'João Pedro Martins',    'jp.martins@mail.pt',      '913456789', '2024-05-22'),
('235678901', 'Ana Rita Gonçalves',    'ana.goncalves@mail.pt',   '914567890', '2024-06-03'),
('257890123', 'Algarve Rentals, Lda.', 'geral@algarverentals.pt', '289123456', '2024-09-01');

-- ---------------------------------------------------------------------
-- Inquilinos
-- ---------------------------------------------------------------------
INSERT INTO inquilino (nif, nome, email, telefone, data_registo) VALUES
('201234567', 'Rui Miguel Santos', 'rui.santos@mail.pt',      '921234567', '2025-08-05'),
('202345678', 'Beatriz Lopes',     'beatriz.lopes@mail.pt',   '922345678', '2025-08-10'),
('203456789', 'Tiago Almeida',     'tiago.almeida@mail.pt',   '923456789', '2026-11-20'),
('204567890', 'Inês Carvalho',     'ines.carvalho@mail.pt',   '924567890', '2026-05-02'),
('205678901', 'Diogo Ferreira',    'diogo.ferreira@mail.pt',  '925678901', '2026-04-15'),
('206789012', 'Mariana Ribeiro',   'mariana.ribeiro@mail.pt', '926789012', '2026-07-18');

-- ---------------------------------------------------------------------
-- Comodidades
-- ---------------------------------------------------------------------
INSERT INTO comodidade (designacao, descricao) VALUES
('Wi-Fi',           'Internet de fibra incluída'),
('Ar condicionado', 'Sistema de climatização frio/quente'),
('Piscina',         'Piscina privada ou de condomínio'),
('Garagem',         'Lugar de estacionamento coberto'),
('Varanda',         'Varanda ou terraço'),
('Mobilado',        'Imóvel totalmente mobilado');

-- ---------------------------------------------------------------------
-- Imóveis (o trigger cria automaticamente o 1.º registo do histórico)
-- ---------------------------------------------------------------------
INSERT INTO imovel (id_proprietario, titulo, morada, codigo_postal, localidade, tipologia, preco_anunciado, estado) VALUES
(1, 'T2 renovado junto à Sé',       'Rua do Município, 12, 2.º Esq.',     '8000-398', 'Faro',      'T2',       850.00, 'Disponível'),
(1, 'T1 perto da Universidade',     'Rua Dr. José de Matos, 45, 1.º',     '8005-139', 'Faro',      'T1',       650.00, 'Disponível'),
(2, 'T3 com piscina em Loulé',      'Urbanização Quinta do Romão, Lt 7',  '8100-273', 'Loulé',     'T3',      1300.00, 'Disponível'),
(2, 'T0 no centro de Albufeira',    'Rua 5 de Outubro, 30, R/C',          '8200-109', 'Albufeira', 'T0',       550.00, 'Disponível'),
(3, 'Vivenda com jardim em Tavira', 'Sítio da Asseca, Caixa Postal 512',  '8800-118', 'Tavira',    'Vivenda', 1750.00, 'Disponível'),
(3, 'T2 vista ria em Olhão',        'Avenida 5 de Outubro, 88, 3.º Dto.', '8700-304', 'Olhão',     'T2',       800.00, 'Disponível'),
(4, 'T1 na Praia da Rocha',         'Avenida Tomás Cabreira, 20, 6.º',    '8500-802', 'Portimão',  'T1',       900.00, 'Disponível'),
(4, 'T1 económico em Quarteira',    'Rua Vasco da Gama, 9, 4.º',          '8125-251', 'Quarteira', 'T1',       600.00, 'Disponível');

-- Datas realistas para o primeiro período de preço
UPDATE historico_preco SET data_inicio = '2024-06-01';

-- Alterações de preço dos imóveis 1 e 2: o trigger arquiva o valor antigo
UPDATE imovel SET preco_anunciado = 900.00 WHERE id_imovel = 1;
UPDATE imovel SET preco_anunciado = 700.00 WHERE id_imovel = 2;
UPDATE historico_preco SET data_fim = '2025-09-01'
 WHERE data_fim = CURRENT_DATE;
UPDATE historico_preco SET data_inicio = '2025-09-01'
 WHERE data_inicio = CURRENT_DATE AND data_fim IS NULL;

-- ---------------------------------------------------------------------
-- Comodidades de cada imóvel (M:N)
-- ---------------------------------------------------------------------
INSERT INTO imovel_comodidade (id_imovel, id_comodidade) VALUES
(1,1),(1,2),(1,6),
(2,1),(2,6),
(3,1),(3,2),(3,3),(3,4),
(4,1),(4,6),
(5,1),(5,2),(5,3),(5,4),(5,5),
(6,1),(6,5),
(7,1),(7,2),(7,5),
(8,1);

-- ---------------------------------------------------------------------
-- Reservas
-- ---------------------------------------------------------------------
INSERT INTO reserva (id_imovel, id_inquilino, data_solicitacao, data_check_in, data_check_out, preco_acordado, estado_reserva) VALUES
(1, 1, '2025-12-10', '2026-01-01', '2026-07-01',  900.00, 'Aceite'),    -- 1 -> contrato 1 (renovado)
(2, 2, '2025-08-12', '2025-09-01', '2026-03-01',  650.00, 'Aceite'),    -- 2 -> contrato 2 (terminado)
(3, 4, '2026-05-02', '2026-07-01', '2027-01-01', 1300.00, 'Aceite'),    -- 3 -> contrato 3 (com ocupante)
(4, 6, '2026-07-18', '2026-09-01', '2027-03-01',  550.00, 'Aceite'),    -- 4 -> contrato 4 (rendas em atraso)
(5, 3, '2026-11-20', '2026-12-20', '2027-01-10', 1750.00, 'Pendente'),  -- 5 por decidir
(6, 1, '2026-10-02', '2026-11-01', '2026-12-01',  800.00, 'Rejeitada'), -- 6
(7, 2, '2026-11-25', '2027-02-01', '2027-08-01',  900.00, 'Aceite'),    -- 7 aceite, ainda sem contrato
(2, 5, '2026-04-15', '2026-05-01', '2026-11-01',  700.00, 'Cancelada'); -- 8

-- ---------------------------------------------------------------------
-- Bloqueios de disponibilidade
-- ---------------------------------------------------------------------
INSERT INTO bloqueio_disponibilidade (id_imovel, data_inicio, data_fim, motivo, observacoes) VALUES
(6, '2027-01-05', '2027-01-20', 'Manutenção',          'Pintura interior'),
(5, '2027-02-01', '2027-02-15', 'Uso do proprietário', 'Férias do proprietário'),
(8, '2026-12-01', '2027-02-28', 'Outro',               'Obras no condomínio');

-- Imóvel que não está a ser comercializado
UPDATE imovel SET estado = 'Em manutenção' WHERE id_imovel = 8;

-- ---------------------------------------------------------------------
-- Contratos (gerados a partir das reservas aceites)
-- ---------------------------------------------------------------------
CALL sp_criar_contrato(1, @c1);
CALL sp_criar_contrato(2, @c2);
CALL sp_criar_contrato(3, @c3);
CALL sp_criar_contrato(4, @c4);

-- Ocupante adicional no contrato 3
INSERT INTO contrato_inquilino (id_contrato, id_inquilino, papel) VALUES (@c3, 5, 'Ocupante');

-- Renovação do contrato 1 (novo período e novo valor, sem apagar o anterior)
CALL sp_renovar_contrato(@c1, '2027-01-01', 950.00);

-- Contratos cuja vigência (incluindo renovações) já acabou
UPDATE contrato SET estado_contrato = 'Terminado'
 WHERE fn_fim_contrato(id_contrato) < CURRENT_DATE;

-- ---------------------------------------------------------------------
-- Pagamentos: o titular paga as obrigações vencidas até 12/12/2026,
-- 3 dias depois do vencimento. A caução e a 1.ª renda (mesma data) são
-- pagas numa só transferência, imputada às duas obrigações (M:N).
-- Exceção: contrato 4 paga só 300 € da renda de outubro e deixa as de
-- novembro e dezembro em atraso.
-- ---------------------------------------------------------------------
DELIMITER $$
DROP PROCEDURE IF EXISTS tmp_povoar_pagamentos $$
CREATE PROCEDURE tmp_povoar_pagamentos()
BEGIN
  DECLARE v_fim BOOL DEFAULT FALSE;
  DECLARE v_obr INT UNSIGNED;
  DECLARE v_inq INT UNSIGNED;
  DECLARE v_venc DATE;
  DECLARE v_valor DECIMAL(10,2);
  DECLARE v_contrato INT UNSIGNED;
  DECLARE v_ant_contrato INT UNSIGNED DEFAULT 0;
  DECLARE v_ant_venc DATE DEFAULT NULL;
  DECLARE v_pag INT UNSIGNED;
  DECLARE v_n INT DEFAULT 0;
  DECLARE cur CURSOR FOR
    SELECT o.id_obrigacao, ci.id_inquilino, o.data_vencimento, o.valor_devido, o.id_contrato
      FROM obrigacao o
      JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato AND ci.papel = 'Titular'
     WHERE o.data_vencimento <= '2026-12-12'
     ORDER BY o.id_contrato, o.data_vencimento, o.id_obrigacao;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim = TRUE;

  OPEN cur;
  ciclo: LOOP
    FETCH cur INTO v_obr, v_inq, v_venc, v_valor, v_contrato;
    IF v_fim THEN LEAVE ciclo; END IF;
    IF v_contrato = 4 AND v_venc >= '2026-10-01' THEN
      IF v_venc = '2026-10-01' THEN
        SET v_valor = 300.00;             -- pagamento parcial
      ELSE
        ITERATE ciclo;                    -- renda por pagar
      END IF;
    END IF;
    IF v_contrato = v_ant_contrato AND v_venc = v_ant_venc THEN
      -- mesma data (caução + 1.ª renda): junta ao pagamento anterior
      UPDATE pagamento SET valor = valor + v_valor WHERE id_pagamento = v_pag;
    ELSE
      SET v_n = v_n + 1;
      INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo)
      VALUES (v_inq, v_venc + INTERVAL 3 DAY, v_valor,
              ELT(1 + v_n MOD 4, 'Transferência', 'MB Way', 'Numerário', 'Cartão'));
      SET v_pag = LAST_INSERT_ID();
    END IF;
    INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado)
    VALUES (v_pag, v_obr, v_valor);
    SET v_ant_contrato = v_contrato;
    SET v_ant_venc = v_venc;
  END LOOP;
  CLOSE cur;
END $$
DELIMITER ;

CALL tmp_povoar_pagamentos();
DROP PROCEDURE tmp_povoar_pagamentos;
