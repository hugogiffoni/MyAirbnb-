-- =====================================================================
-- MyAirbnb — 04_views.sql : vistas
-- O estado das obrigações e os saldos são calculados (não guardados),
-- o que mantém o esquema na 3.ª Forma Normal.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

-- ---------------------------------------------------------------------
-- Imóveis com proprietário, comodidades e indicação de ocupação hoje
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_imoveis AS
SELECT i.id_imovel, i.titulo, i.morada, i.codigo_postal, i.localidade,
       i.tipologia, i.preco_anunciado, i.estado,
       p.id_proprietario, p.nome AS proprietario,
       (SELECT GROUP_CONCAT(c.designacao ORDER BY c.designacao SEPARATOR ', ')
          FROM imovel_comodidade ic JOIN comodidade c ON c.id_comodidade = ic.id_comodidade
         WHERE ic.id_imovel = i.id_imovel) AS comodidades,
       EXISTS (SELECT 1 FROM reserva r
                WHERE r.id_imovel = i.id_imovel AND r.estado_reserva = 'Aceite'
                  AND CURRENT_DATE >= r.data_check_in AND CURRENT_DATE < r.data_check_out)
       OR EXISTS (SELECT 1 FROM reserva r JOIN contrato c ON c.id_reserva = r.id_reserva
                   WHERE r.id_imovel = i.id_imovel AND c.estado_contrato = 'Em vigor'
                     AND CURRENT_DATE >= c.data_inicio
                     AND CURRENT_DATE < fn_fim_contrato(c.id_contrato)) AS ocupado_hoje,
       EXISTS (SELECT 1 FROM bloqueio_disponibilidade b
                WHERE b.id_imovel = i.id_imovel
                  AND CURRENT_DATE BETWEEN b.data_inicio AND b.data_fim) AS bloqueado_hoje
  FROM imovel i
  JOIN proprietario p ON p.id_proprietario = i.id_proprietario;

-- ---------------------------------------------------------------------
-- Listagem rápida de imóveis disponíveis hoje
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_imoveis_disponiveis AS
SELECT id_imovel, titulo, localidade, tipologia, preco_anunciado, proprietario, comodidades
  FROM v_imoveis
 WHERE estado = 'Disponível' AND NOT ocupado_hoje AND NOT bloqueado_hoje;

-- ---------------------------------------------------------------------
-- Reservas com imóvel, inquilino, duração e custo total estimado
-- (custo = preço mensal acordado × dias / 30)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_reservas AS
SELECT r.id_reserva, r.data_solicitacao, r.data_check_in, r.data_check_out,
       DATEDIFF(r.data_check_out, r.data_check_in) AS noites,
       COALESCE(r.preco_acordado, i.preco_anunciado) AS preco_acordado,
       ROUND(COALESCE(r.preco_acordado, i.preco_anunciado)
             * DATEDIFF(r.data_check_out, r.data_check_in) / 30, 2) AS custo_total,
       r.estado_reserva,
       i.id_imovel, i.titulo AS imovel, i.tipologia,
       q.id_inquilino, q.nome AS inquilino,
       c.id_contrato
  FROM reserva r
  JOIN imovel i    ON i.id_imovel = r.id_imovel
  JOIN inquilino q ON q.id_inquilino = r.id_inquilino
  LEFT JOIN contrato c ON c.id_reserva = r.id_reserva;

-- ---------------------------------------------------------------------
-- Contratos com imóvel, titular, vigência atual e valor atual
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_contratos AS
SELECT c.id_contrato, c.id_reserva, c.data_inicio, c.data_fim AS data_fim_inicial,
       fn_fim_contrato(c.id_contrato) AS data_fim_atual,
       c.valor_acordado AS valor_inicial,
       COALESCE((SELECT rc.valor_acordado FROM renovacao_contrato rc
                  WHERE rc.id_contrato = c.id_contrato
                  ORDER BY rc.num_renovacao DESC LIMIT 1), c.valor_acordado) AS valor_atual,
       (SELECT COUNT(*) FROM renovacao_contrato rc WHERE rc.id_contrato = c.id_contrato) AS num_renovacoes,
       c.estado_contrato,
       i.id_imovel, i.titulo AS imovel, i.tipologia, i.localidade,
       q.id_inquilino AS id_titular, q.nome AS titular,
       (SELECT COUNT(*) FROM contrato_inquilino ci WHERE ci.id_contrato = c.id_contrato) AS num_intervenientes
  FROM contrato c
  JOIN reserva r   ON r.id_reserva = c.id_reserva
  JOIN imovel i    ON i.id_imovel = r.id_imovel
  LEFT JOIN contrato_inquilino t ON t.id_contrato = c.id_contrato AND t.papel = 'Titular'
  LEFT JOIN inquilino q          ON q.id_inquilino = t.id_inquilino;

-- ---------------------------------------------------------------------
-- Estado de cada obrigação, calculado a partir das imputações
-- Liquidada | Em atraso | Parcial | Pendente
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_obrigacoes AS
SELECT o.id_obrigacao, o.id_contrato, o.tipo, o.data_vencimento, o.valor_devido,
       COALESCE(SUM(ip.valor_imputado), 0) AS valor_pago,
       o.valor_devido - COALESCE(SUM(ip.valor_imputado), 0) AS valor_em_divida,
       CASE
         WHEN COALESCE(SUM(ip.valor_imputado), 0) >= o.valor_devido THEN 'Liquidada'
         WHEN o.data_vencimento < CURRENT_DATE                     THEN 'Em atraso'
         WHEN COALESCE(SUM(ip.valor_imputado), 0) > 0              THEN 'Parcial'
         ELSE 'Pendente'
       END AS estado
  FROM obrigacao o
  LEFT JOIN imputacao_pagamento ip ON ip.id_obrigacao = o.id_obrigacao
 GROUP BY o.id_obrigacao, o.id_contrato, o.tipo, o.data_vencimento, o.valor_devido;

-- ---------------------------------------------------------------------
-- Extrato de conta por inquilino (contratos em que é titular)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_extrato_inquilino AS
SELECT q.id_inquilino, q.nome, q.nif,
       COALESCE(d.total_devido, 0)       AS total_devido,
       COALESCE(d.total_vencido, 0)      AS total_vencido,
       COALESCE(p.total_pago, 0)         AS total_pago,
       COALESCE(d.total_em_atraso, 0)    AS total_em_atraso,
       COALESCE(p.total_pago, 0) - COALESCE(d.total_vencido, 0) AS saldo
  FROM inquilino q
  LEFT JOIN (SELECT ci.id_inquilino,
                    SUM(vo.valor_devido) AS total_devido,
                    SUM(CASE WHEN vo.data_vencimento <= CURRENT_DATE THEN vo.valor_devido ELSE 0 END) AS total_vencido,
                    SUM(CASE WHEN vo.estado = 'Em atraso' THEN vo.valor_em_divida ELSE 0 END) AS total_em_atraso
               FROM v_obrigacoes vo
               JOIN contrato_inquilino ci ON ci.id_contrato = vo.id_contrato AND ci.papel = 'Titular'
              GROUP BY ci.id_inquilino) d ON d.id_inquilino = q.id_inquilino
  LEFT JOIN (SELECT id_inquilino, SUM(valor) AS total_pago
               FROM pagamento GROUP BY id_inquilino) p ON p.id_inquilino = q.id_inquilino;

-- ---------------------------------------------------------------------
-- Pagamentos com o valor ainda por imputar
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_pagamentos AS
SELECT p.id_pagamento, p.data_pagamento, p.valor, p.metodo,
       q.id_inquilino, q.nome AS inquilino,
       COALESCE(SUM(ip.valor_imputado), 0) AS valor_imputado,
       p.valor - COALESCE(SUM(ip.valor_imputado), 0) AS por_imputar
  FROM pagamento p
  JOIN inquilino q ON q.id_inquilino = p.id_inquilino
  LEFT JOIN imputacao_pagamento ip ON ip.id_pagamento = p.id_pagamento
 GROUP BY p.id_pagamento, p.data_pagamento, p.valor, p.metodo, q.id_inquilino, q.nome;
