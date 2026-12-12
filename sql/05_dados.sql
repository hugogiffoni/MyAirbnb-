-- =====================================================================
-- MyAirbnb — 05_dados.sql : povoamento com dados de teste
-- Os contratos, rendas e imputações são criados através dos
-- procedimentos, tal como acontece na aplicação.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

-- ---------------------------------------------------------------------
-- Proprietários
-- ---------------------------------------------------------------------
INSERT INTO proprietario (nif, nome, email, telefone, data_registo) VALUES
('213456789', 'Maria Fernanda Costa',   'maria.costa@mail.pt',     '912345678', '2024-05-10'),
('224567890', 'João Pedro Martins',     'jp.martins@mail.pt',      '913456789', '2024-05-22'),
('235678901', 'Ana Rita Gonçalves',     'ana.goncalves@mail.pt',   '914567890', '2024-06-03'),
('246789012', 'Carlos Alberto Mendes',  'carlos.mendes@mail.pt',   '915678901', '2024-07-15'),
('257890123', 'Algarve Rentals, Lda.',  'geral@algarverentals.pt', '289123456', '2024-09-01'),
('268901234', 'Sofia Isabel Pires',     'sofia.pires@mail.pt',     '916789012', '2025-01-20');

-- ---------------------------------------------------------------------
-- Inquilinos
-- ---------------------------------------------------------------------
INSERT INTO inquilino (nif, nome, email, telefone, data_registo) VALUES
('201234567', 'Rui Miguel Santos',      'rui.santos@mail.pt',      '921234567', '2025-01-05'),
('202345678', 'Beatriz Lopes',          'beatriz.lopes@mail.pt',   '922345678', '2025-02-10'),
('203456789', 'Tiago Almeida',          'tiago.almeida@mail.pt',   '923456789', '2025-08-20'),
('204567890', 'Inês Carvalho',          'ines.carvalho@mail.pt',   '924567890', '2025-11-02'),
('205678901', 'Diogo Ferreira',         'diogo.ferreira@mail.pt',  '925678901', '2025-11-02'),
('206789012', 'Mariana Ribeiro',        'mariana.ribeiro@mail.pt', '926789012', '2026-04-18'),
('207890123', 'Pedro Nunes',            'pedro.nunes@mail.pt',     '927890123', '2025-07-30'),
('208901234', 'Catarina Sousa',         'catarina.sousa@mail.pt',  '928901234', '2026-08-01'),
('209012345', 'Lucas Oliveira',         'lucas.oliveira@mail.pt',  '929012345', '2026-10-12'),
('210123456', 'Joana Rodrigues',        'joana.rodrigues@mail.pt', '930123456', '2026-10-01'),
('211234567', 'Miguel Teixeira',        'miguel.teixeira@mail.pt', '931234567', '2026-11-20'),
('212345678', 'Emma Schneider',         'emma.schneider@mail.de',  '+4915112345678', '2026-12-01');

-- ---------------------------------------------------------------------
-- Comodidades
-- ---------------------------------------------------------------------
INSERT INTO comodidade (designacao, descricao) VALUES
('Wi-Fi',             'Internet de fibra incluída'),
('Ar condicionado',   'Sistema de climatização frio/quente'),
('Piscina',           'Piscina privada ou de condomínio'),
('Garagem',           'Lugar de estacionamento coberto'),
('Varanda',           'Varanda ou terraço'),
('Máquina de lavar',  'Máquina de lavar roupa'),
('Mobilado',          'Imóvel totalmente mobilado'),
('Elevador',          'Edifício com elevador'),
('Animais permitidos','Aceita animais de estimação'),
('Vista mar',         'Vista para o mar');

-- ---------------------------------------------------------------------
-- Imóveis (o trigger cria automaticamente o 1.º registo do histórico)
-- ---------------------------------------------------------------------
INSERT INTO imovel (id_proprietario, titulo, morada, codigo_postal, localidade, tipologia, preco_anunciado, estado) VALUES
(1, 'T2 renovado junto à Sé',          'Rua do Município, 12, 2.º Esq.',      '8000-398', 'Faro',      'T2',      850.00, 'Disponível'),
(1, 'T1 perto da Universidade',        'Rua Dr. José de Matos, 45, 1.º',      '8005-139', 'Faro',      'T1',      650.00, 'Disponível'),
(2, 'T3 com piscina em Loulé',         'Urbanização Quinta do Romão, Lt 7',   '8100-273', 'Loulé',     'T3',     1200.00, 'Disponível'),
(2, 'T0 no centro de Albufeira',       'Rua 5 de Outubro, 30, R/C',           '8200-109', 'Albufeira', 'T0',      550.00, 'Disponível'),
(3, 'Vivenda com jardim em Tavira',    'Sítio da Asseca, Caixa Postal 512',   '8800-118', 'Tavira',    'Vivenda', 1800.00, 'Disponível'),
(3, 'T2 vista ria em Olhão',           'Avenida 5 de Outubro, 88, 3.º Dto.',  '8700-304', 'Olhão',     'T2',      800.00, 'Disponível'),
(4, 'T1 na Praia da Rocha',            'Avenida Tomás Cabreira, 20, 6.º',     '8500-802', 'Portimão',  'T1',      900.00, 'Disponível'),
(4, 'T3 familiar em Portimão',         'Rua Júdice Fialho, 14, 2.º',          '8500-555', 'Portimão',  'T3',     1000.00, 'Disponível'),
(5, 'T2 no centro histórico de Lagos', 'Rua Cândido dos Reis, 61, 1.º',       '8600-681', 'Lagos',     'T2',      950.00, 'Disponível'),
(5, 'T4 com terraço em Lagos',         'Rua da Atalaia, 3',                   '8600-315', 'Lagos',     'T4',     1600.00, 'Disponível'),
(6, 'T1 económico em Quarteira',       'Rua Vasco da Gama, 9, 4.º',           '8125-251', 'Quarteira', 'T1',      600.00, 'Disponível'),
(6, 'Vivenda T3 em Vilamoura',         'Rua do Golfe, 22',                    '8125-406', 'Vilamoura', 'Vivenda', 2200.00, 'Disponível');

-- Datas realistas para o primeiro período de preço
UPDATE historico_preco SET data_inicio = '2024-06-01';

-- Alterações de preço: o trigger arquiva o valor antigo
UPDATE imovel SET preco_anunciado =  900.00 WHERE id_imovel = 1;
UPDATE imovel SET preco_anunciado =  700.00 WHERE id_imovel = 2;
UPDATE imovel SET preco_anunciado = 1300.00 WHERE id_imovel = 3;
UPDATE imovel SET preco_anunciado = 1750.00 WHERE id_imovel = 5;
UPDATE historico_preco SET data_fim = '2025-09-01'
 WHERE data_fim = CURRENT_DATE;
UPDATE historico_preco SET data_inicio = '2025-09-01'
 WHERE data_inicio = CURRENT_DATE AND data_fim IS NULL;
UPDATE imovel SET preco_anunciado =  950.00 WHERE id_imovel = 1;
UPDATE historico_preco SET data_fim = '2026-06-01'
 WHERE id_imovel = 1 AND data_fim = CURRENT_DATE;
UPDATE historico_preco SET data_inicio = '2026-06-01'
 WHERE id_imovel = 1 AND data_inicio = CURRENT_DATE AND data_fim IS NULL;

-- ---------------------------------------------------------------------
-- Comodidades de cada imóvel (M:N)
-- ---------------------------------------------------------------------
INSERT INTO imovel_comodidade (id_imovel, id_comodidade) VALUES
(1,1),(1,2),(1,6),(1,7),
(2,1),(2,7),
(3,1),(3,2),(3,3),(3,4),(3,5),(3,9),
(4,1),(4,7),
(5,1),(5,2),(5,3),(5,4),(5,9),
(6,1),(6,5),(6,6),(6,10),
(7,1),(7,2),(7,5),(7,8),(7,10),
(8,1),(8,4),(8,6),(8,8),
(9,1),(9,7),
(10,1),(10,2),(10,4),(10,5),(10,6),
(11,1),(11,8),
(12,1),(12,2),(12,3),(12,4),(12,5),(12,9),(12,10);

-- ---------------------------------------------------------------------
-- Reservas
-- ---------------------------------------------------------------------
INSERT INTO reserva (id_imovel, id_inquilino, data_solicitacao, data_check_in, data_check_out, preco_acordado, estado_reserva) VALUES
( 1,  1, '2025-01-10', '2025-02-01', '2026-02-01',  850.00, 'Aceite'),    -- 1  -> contrato 1 (renovado)
( 2,  2, '2025-02-15', '2025-03-01', '2025-09-01',  650.00, 'Aceite'),    -- 2  -> contrato 2 (terminado)
( 2,  3, '2025-08-25', '2025-10-01', '2026-10-01',  700.00, 'Aceite'),    -- 3  -> contrato 3 (terminado)
( 3,  4, '2025-11-05', '2026-01-01', '2027-01-01', 1300.00, 'Aceite'),    -- 4  -> contrato 4 (2 intervenientes)
( 4,  6, '2026-04-20', '2026-06-01', '2027-06-01',  550.00, 'Aceite'),    -- 5  -> contrato 5 (rendas em atraso)
( 5,  7, '2025-08-01', '2025-09-01', '2026-03-01', 1750.00, 'Aceite'),    -- 6  -> contrato 6 (renovado e terminado)
( 6,  8, '2026-08-05', '2026-09-15', '2027-09-15',  800.00, 'Aceite'),    -- 7  -> contrato 7
( 7,  1, '2026-05-02', '2026-07-01', '2026-08-01',  900.00, 'Rejeitada'), -- 8
( 8,  9, '2026-10-15', '2027-01-01', '2027-07-01', 1000.00, 'Pendente'),  -- 9
( 9, 10, '2026-10-02', '2026-11-01', '2026-12-01',  950.00, 'Cancelada'), -- 10
( 7, 11, '2026-11-25', '2027-02-01', '2027-08-01',  900.00, 'Aceite'),    -- 11 aceite, ainda sem contrato
(10, 12, '2026-12-02', '2027-03-01', '2028-03-01', 1600.00, 'Pendente'),  -- 12
( 1,  5, '2025-11-03', '2025-12-01', '2026-01-01',  850.00, 'Rejeitada'); -- 13 (sobreposta, mas rejeitada)

-- ---------------------------------------------------------------------
-- Bloqueios de disponibilidade
-- ---------------------------------------------------------------------
INSERT INTO bloqueio_disponibilidade (id_imovel, data_inicio, data_fim, motivo, observacoes) VALUES
( 9, '2027-01-05', '2027-01-20', 'Manutenção',          'Pintura interior e revisão da canalização'),
(12, '2026-12-20', '2027-01-05', 'Uso do proprietário', 'Férias de Natal do proprietário'),
( 2, '2026-10-02', '2026-10-31', 'Manutenção',          'Substituição do esquentador'),
(11, '2026-12-01', '2027-02-28', 'Outro',               'Obras no condomínio');

-- Estados de imóveis que não estão a ser comercializados
UPDATE imovel SET estado = 'Em manutenção' WHERE id_imovel = 11;

-- ---------------------------------------------------------------------
-- Contratos (gerados a partir das reservas aceites)
-- ---------------------------------------------------------------------
CALL sp_criar_contrato(1, @c1);
CALL sp_criar_contrato(2, @c2);
CALL sp_criar_contrato(3, @c3);
CALL sp_criar_contrato(4, @c4);
CALL sp_criar_contrato(5, @c5);
CALL sp_criar_contrato(6, @c6);
CALL sp_criar_contrato(7, @c7);

-- Ocupantes adicionais
INSERT INTO contrato_inquilino (id_contrato, id_inquilino, papel) VALUES
(@c4, 5, 'Ocupante'),
(@c7, 3, 'Ocupante');

-- Renovações (novo período e novo valor, sem apagar o anterior)
CALL sp_renovar_contrato(@c1, '2027-02-01', 900.00);
CALL sp_renovar_contrato(@c6, '2026-09-01', 1800.00);

-- Contratos cuja vigência (incluindo renovações) já acabou
UPDATE contrato SET estado_contrato = 'Terminado'
 WHERE fn_fim_contrato(id_contrato) < CURRENT_DATE;

-- ---------------------------------------------------------------------
-- Pagamentos: cada titular paga cada obrigação vencida até 12/12/2026,
-- 3 dias depois do vencimento, e o pagamento é imputado a essa
-- obrigação. Exceção: contrato 5 (rendas em atraso a partir de outubro,
-- com um pagamento parcial de 300 €).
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
  DECLARE v_n INT DEFAULT 0;
  DECLARE cur CURSOR FOR
    SELECT o.id_obrigacao, ci.id_inquilino, o.data_vencimento, o.valor_devido, o.id_contrato
      FROM obrigacao o
      JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato AND ci.papel = 'Titular'
     WHERE o.data_vencimento <= '2026-12-12'
     ORDER BY o.data_vencimento, o.id_obrigacao;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim = TRUE;

  OPEN cur;
  ciclo: LOOP
    FETCH cur INTO v_obr, v_inq, v_venc, v_valor, v_contrato;
    IF v_fim THEN LEAVE ciclo; END IF;
    SET v_n = v_n + 1;
    IF v_contrato = 5 AND v_venc >= '2026-10-01' THEN
      IF v_venc = '2026-10-01' THEN
        SET v_valor = 300.00;             -- pagamento parcial
      ELSE
        ITERATE ciclo;                    -- renda por pagar
      END IF;
    END IF;
    INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo)
    VALUES (v_inq, v_venc + INTERVAL 3 DAY, v_valor,
            ELT(1 + v_n MOD 4, 'Transferência', 'MB Way', 'Numerário', 'Cartão'));
    INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado)
    VALUES (LAST_INSERT_ID(), v_obr, v_valor);
  END LOOP;
  CLOSE cur;
END $$
DELIMITER ;

CALL tmp_povoar_pagamentos();
DROP PROCEDURE tmp_povoar_pagamentos;

-- Uma transferência da titular do contrato 7 que paga duas rendas de uma
-- só vez (um pagamento -> várias obrigações, relação M:N)
INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo)
VALUES (8, '2026-12-10', 1600.00, 'Transferência');
SET @p = LAST_INSERT_ID();
INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado)
SELECT @p, id_obrigacao, 800.00
  FROM obrigacao
 WHERE id_contrato = @c7 AND tipo = 'Renda' AND data_vencimento > '2026-12-12'
 ORDER BY data_vencimento LIMIT 2;
