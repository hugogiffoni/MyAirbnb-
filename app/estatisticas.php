<?php
/**
 * Estatísticas (agregações SQL: COUNT, SUM, AVG, GROUP BY).
 */
require_once __DIR__ . '/inc/layout.php';

$ano = int_param('ano') ?: (int)date('Y');

$por_tipologia = linhas('SELECT tipologia, COUNT(*) AS n, ROUND(AVG(preco_anunciado), 2) AS preco_medio,
                                MIN(preco_anunciado) AS minimo, MAX(preco_anunciado) AS maximo
                           FROM imovel GROUP BY tipologia ORDER BY tipologia');
$por_estado    = linhas('SELECT estado_contrato, COUNT(*) AS n FROM contrato GROUP BY estado_contrato ORDER BY n DESC');
$por_inquilino = linhas('SELECT q.id_inquilino, q.nome, COUNT(ci.id_contrato) AS n
                           FROM inquilino q LEFT JOIN contrato_inquilino ci ON ci.id_inquilino = q.id_inquilino
                          GROUP BY q.id_inquilino, q.nome HAVING n > 0 ORDER BY n DESC, q.nome');
$por_imovel    = linhas('SELECT i.id_imovel, i.titulo, COUNT(c.id_contrato) AS n,
                                COUNT(DISTINCT r.id_reserva) AS reservas
                           FROM imovel i
                           LEFT JOIN reserva r  ON r.id_imovel = i.id_imovel
                           LEFT JOIN contrato c ON c.id_reserva = r.id_reserva
                          GROUP BY i.id_imovel, i.titulo ORDER BY n DESC, reservas DESC, i.titulo');
$por_mes       = linhas("SELECT DATE_FORMAT(data_pagamento, '%Y-%m') AS mes, COUNT(*) AS n, SUM(valor) AS total
                           FROM pagamento WHERE YEAR(data_pagamento) = ? GROUP BY mes ORDER BY mes", [$ano]);
$faturado_mes  = array_column(linhas("SELECT DATE_FORMAT(data_vencimento, '%Y-%m') AS mes, SUM(valor_devido) AS total
                           FROM obrigacao WHERE YEAR(data_vencimento) = ? GROUP BY mes", [$ano]), 'total', 'mes');
// Taxa de ocupação no ano escolhido: dias cobertos por contratos (incl. renovações) / dias do ano
$ocupacao = linhas("SELECT i.id_imovel, i.titulo,
       ROUND(100 * COALESCE(SUM(GREATEST(0, DATEDIFF(
             LEAST(fn_fim_contrato(c.id_contrato), MAKEDATE(? + 1, 1)),
             GREATEST(c.data_inicio, MAKEDATE(?, 1))))), 0)
           / DAYOFYEAR(MAKEDATE(? + 1, 1) - INTERVAL 1 DAY), 1) AS taxa
  FROM imovel i
  LEFT JOIN reserva r  ON r.id_imovel = i.id_imovel
  LEFT JOIN contrato c ON c.id_reserva = r.id_reserva AND c.estado_contrato <> 'Cancelado'
 GROUP BY i.id_imovel, i.titulo ORDER BY taxa DESC, i.titulo", [$ano, $ano, $ano]);
$resumo = linha("SELECT ROUND(AVG(valor_acordado), 2) AS renda_media,
                        (SELECT COUNT(*) FROM reserva) AS reservas,
                        (SELECT ROUND(100 * SUM(estado_reserva = 'Aceite') / COUNT(*), 1) FROM reserva) AS taxa_aceitacao,
                        (SELECT SUM(valor) FROM pagamento) AS total_recebido
                   FROM contrato");

function barras(array $dados, string $rotulo, string $valor, bool $euros = false, string $sufixo = ''): void
{
    $max = max(array_map(fn($d) => (float)$d[$valor], $dados) ?: [1]) ?: 1;
    echo '<table>';
    foreach ($dados as $d) {
        $pct = round(100 * $d[$valor] / $max);
        $txt = $euros ? eur($d[$valor]) : h($d[$valor]) . $sufixo;
        echo '<tr><td style="width:40%">' . h($d[$rotulo]) . '</td><td><div class="barra"><div class="b" style="width:'
           . $pct . '%"></div>' . $txt . '</div></td></tr>';
    }
    echo '</table>';
}

cabecalho('Estatísticas', 'estatisticas.php');
?>
<form class="filtros" method="get">
  <label>Ano (receitas e ocupação)<input type="number" name="ano" value="<?= $ano ?>" min="2020" max="2100" style="width:100px"></label>
  <button>Atualizar</button>
</form>

<div class="cartoes">
  <div class="cartao"><span class="num"><?= eur($resumo['renda_media']) ?></span><span class="rotulo">Renda média contratada</span></div>
  <div class="cartao"><span class="num"><?= (int)$resumo['reservas'] ?></span><span class="rotulo">Reservas registadas</span></div>
  <div class="cartao"><span class="num"><?= h($resumo['taxa_aceitacao']) ?>%</span><span class="rotulo">Taxa de aceitação de reservas</span></div>
  <div class="cartao"><span class="num"><?= eur($resumo['total_recebido']) ?></span><span class="rotulo">Total recebido</span></div>
</div>

<div class="grelha2">
  <div class="painel">
    <h2>Imóveis por tipologia</h2>
    <?php barras($por_tipologia, 'tipologia', 'n'); ?>
    <table style="margin-top:10px">
      <tr><th>Tipologia</th><th class="num">N.º</th><th class="num">Preço médio</th><th class="num">Mín.</th><th class="num">Máx.</th></tr>
      <?php foreach ($por_tipologia as $t): ?>
      <tr><td><?= h($t['tipologia']) ?></td><td class="num"><?= $t['n'] ?></td><td class="num"><?= eur($t['preco_medio']) ?></td>
          <td class="num"><?= eur($t['minimo']) ?></td><td class="num"><?= eur($t['maximo']) ?></td></tr>
      <?php endforeach; ?>
    </table>
  </div>
  <div class="painel">
    <h2>Contratos em vigor vs. terminados</h2>
    <?php barras($por_estado, 'estado_contrato', 'n'); ?>
    <h2>Contratos por inquilino</h2>
    <?php barras($por_inquilino, 'nome', 'n'); ?>
  </div>
  <div class="painel">
    <h2>Volume financeiro por mês (<?= $ano ?>)</h2>
    <table>
      <tr><th>Mês</th><th class="num">Faturado</th><th>Recebido</th></tr>
      <?php $max = max(array_map(fn($m) => (float)$m['total'], $por_mes) ?: [1]);
      foreach ($por_mes as $m): ?>
      <tr><td><?= h($m['mes']) ?></td><td class="num"><?= eur($faturado_mes[$m['mes']] ?? 0) ?></td>
          <td><div class="barra"><div class="b" style="width:<?= round(100 * $m['total'] / $max) ?>%"></div><?= eur($m['total']) ?> <small>(<?= $m['n'] ?>)</small></div></td></tr>
      <?php endforeach; ?>
    </table>
  </div>
  <div class="painel">
    <h2>Taxa de ocupação por imóvel (<?= $ano ?>)</h2>
    <?php barras($ocupacao, 'titulo', 'taxa', false, '%'); ?>
    <h2>Contratos e reservas por imóvel</h2>
    <table>
      <tr><th>Imóvel</th><th class="num">Reservas</th><th class="num">Contratos</th></tr>
      <?php foreach ($por_imovel as $i): ?>
      <tr><td><a href="imovel.php?id=<?= $i['id_imovel'] ?>"><?= h($i['titulo']) ?></a></td><td class="num"><?= $i['reservas'] ?></td><td class="num"><?= $i['n'] ?></td></tr>
      <?php endforeach; ?>
    </table>
  </div>
</div>
<?php rodape();
