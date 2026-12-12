-- =====================================================================
-- MyAirbnb — 07_consultas.sql : consultas de exemplo (filtros e
-- estatísticas pedidas na proposta). As mesmas consultas são usadas,
-- parametrizadas, na aplicação PHP.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE myairbnb;

-- 1. Imóveis por tipologia, intervalo de preço e comodidade
SELECT i.id_imovel, i.titulo, i.tipologia, i.preco_anunciado, i.proprietario
  FROM v_imoveis i
 WHERE i.tipologia = 'T2'
   AND i.preco_anunciado BETWEEN 700 AND 1000
   AND EXISTS (SELECT 1 FROM imovel_comodidade ic
                JOIN comodidade c ON c.id_comodidade = ic.id_comodidade
               WHERE ic.id_imovel = i.id_imovel AND c.designacao = 'Wi-Fi');

-- 2. Imóveis de um proprietário / imóveis onde um inquilino já morou
SELECT * FROM v_imoveis WHERE id_proprietario = 1;
SELECT DISTINCT i.titulo, vc.data_inicio, vc.data_fim_atual
  FROM v_contratos vc
  JOIN contrato_inquilino ci ON ci.id_contrato = vc.id_contrato
  JOIN imovel i ON i.id_imovel = vc.id_imovel
 WHERE ci.id_inquilino = 3;

-- 3. Contratos por estado
SELECT * FROM v_contratos WHERE estado_contrato = 'Em vigor';
SELECT * FROM v_contratos WHERE estado_contrato = 'Terminado';

-- 4. Histórico de arrendamentos de um imóvel
SELECT id_contrato, titular, data_inicio, data_fim_atual, valor_atual, estado_contrato
  FROM v_contratos WHERE id_imovel = 2 ORDER BY data_inicio;

-- 5. Número de imóveis por tipologia
SELECT tipologia, COUNT(*) AS num_imoveis, ROUND(AVG(preco_anunciado), 2) AS preco_medio
  FROM imovel GROUP BY tipologia ORDER BY tipologia;

-- 6. Contratos em vigor vs. terminados
SELECT estado_contrato, COUNT(*) AS num_contratos FROM contrato GROUP BY estado_contrato;

-- 7. Número de contratos por inquilino e por imóvel
SELECT q.nome, COUNT(ci.id_contrato) AS num_contratos
  FROM inquilino q LEFT JOIN contrato_inquilino ci ON ci.id_inquilino = q.id_inquilino
 GROUP BY q.id_inquilino, q.nome ORDER BY num_contratos DESC, q.nome;
SELECT i.titulo, COUNT(c.id_contrato) AS num_contratos
  FROM imovel i
  LEFT JOIN reserva r  ON r.id_imovel = i.id_imovel
  LEFT JOIN contrato c ON c.id_reserva = r.id_reserva
 GROUP BY i.id_imovel, i.titulo ORDER BY num_contratos DESC, i.titulo;

-- 8. Volume financeiro recebido por mês
SELECT DATE_FORMAT(data_pagamento, '%Y-%m') AS mes, COUNT(*) AS num_pagamentos, SUM(valor) AS total
  FROM pagamento GROUP BY mes ORDER BY mes;

-- 9. Taxa de ocupação de cada imóvel no ano corrente
--    (dias com contrato ÷ dias do ano decorridos)
SELECT i.id_imovel, i.titulo,
       ROUND(100 * COALESCE(SUM(GREATEST(0, DATEDIFF(
               LEAST(fn_fim_contrato(c.id_contrato), CURRENT_DATE + INTERVAL 1 DAY),
               GREATEST(c.data_inicio, MAKEDATE(YEAR(CURRENT_DATE), 1))))), 0)
             / DAYOFYEAR(CURRENT_DATE), 1) AS taxa_ocupacao_pct
  FROM imovel i
  LEFT JOIN reserva r  ON r.id_imovel = i.id_imovel
  LEFT JOIN contrato c ON c.id_reserva = r.id_reserva AND c.estado_contrato <> 'Cancelado'
 GROUP BY i.id_imovel, i.titulo ORDER BY taxa_ocupacao_pct DESC;

-- 10. Obrigações em atraso e valores em dívida por inquilino
SELECT * FROM v_obrigacoes WHERE estado = 'Em atraso';
SELECT nome, total_em_atraso FROM v_extrato_inquilino WHERE total_em_atraso > 0;

-- 11. Histórico de preços de um imóvel
SELECT preco_anunciado, data_inicio, data_fim FROM historico_preco WHERE id_imovel = 1 ORDER BY data_inicio;
