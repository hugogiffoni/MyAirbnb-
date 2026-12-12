<?php
/**
 * Contratos: listagem com filtros por estado, inquilino e imóvel.
 */
require_once __DIR__ . '/inc/layout.php';

q('CALL sp_atualizar_estados()');

$f_estado    = param('estado');
$f_inquilino = int_param('inquilino');
$f_imovel    = int_param('imovel');
$where = [];
$p = [];
if ($f_estado)    { $where[] = 'vc.estado_contrato = ?'; $p[] = $f_estado; }
if ($f_imovel)    { $where[] = 'vc.id_imovel = ?';       $p[] = $f_imovel; }
if ($f_inquilino) {
    // qualquer interveniente (titular ou ocupante)
    $where[] = 'EXISTS (SELECT 1 FROM contrato_inquilino ci WHERE ci.id_contrato = vc.id_contrato AND ci.id_inquilino = ?)';
    $p[] = $f_inquilino;
}
$contratos = linhas('SELECT vc.*,
                            (SELECT COALESCE(SUM(vo.valor_em_divida), 0) FROM v_obrigacoes vo
                              WHERE vo.id_contrato = vc.id_contrato AND vo.estado = \'Em atraso\') AS em_atraso
                       FROM v_contratos vc' . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
                  . ' ORDER BY vc.data_inicio DESC', $p);

$inquilinos = lista_ids('SELECT id_inquilino AS id, nome AS txt FROM inquilino ORDER BY nome');
$imoveis    = lista_ids("SELECT id_imovel AS id, CONCAT('#', id_imovel, ' ', titulo) AS txt FROM imovel ORDER BY id_imovel");
$contagem   = array_column(linhas('SELECT estado_contrato, COUNT(*) AS n FROM contrato GROUP BY estado_contrato'), 'n', 'estado_contrato');

cabecalho('Contratos', 'contratos.php');
?>
<div class="cartoes">
  <?php foreach (ESTADOS_CONTRATO as $e): ?>
    <a class="cartao link" href="contratos.php?estado=<?= urlencode($e) ?>"><span class="num"><?= (int)($contagem[$e] ?? 0) ?></span><span class="rotulo"><?= h($e) ?></span></a>
  <?php endforeach; ?>
</div>
<form class="filtros" method="get">
  <label>Estado<select name="estado"><?= opcoes(kv(ESTADOS_CONTRATO), $f_estado, true, 'Todos') ?></select></label>
  <label>Inquilino<select name="inquilino"><?= opcoes($inquilinos, $f_inquilino, true, 'Todos') ?></select></label>
  <label>Imóvel<select name="imovel"><?= opcoes($imoveis, $f_imovel, true, 'Todos') ?></select></label>
  <button>Filtrar</button> <a class="botao sec" href="contratos.php">Limpar</a>
  <small class="sub">Novos contratos criam-se a partir de uma reserva aceite, na página <a href="reservas.php?estado=Aceite">Reservas</a>.</small>
</form>
<p class="sub"><?= count($contratos) ?> contrato(s)</p>
<div class="tabela-wrap">
<table>
  <thead><tr><th>#</th><th>Imóvel</th><th>Titular</th><th>Intervenientes</th><th>Início</th><th>Fim atual</th>
             <th>Renovações</th><th class="num">Valor atual</th><th class="num">Em atraso</th><th>Estado</th></tr></thead>
  <tbody>
  <?php foreach ($contratos as $c): ?>
    <tr>
      <td><a href="contrato.php?id=<?= $c['id_contrato'] ?>">#<?= $c['id_contrato'] ?></a></td>
      <td><a href="imovel.php?id=<?= $c['id_imovel'] ?>"><?= h($c['imovel']) ?></a></td>
      <td><a href="inquilino.php?id=<?= $c['id_titular'] ?>"><?= h($c['titular']) ?></a></td>
      <td><?= $c['num_intervenientes'] ?></td>
      <td><?= data_pt($c['data_inicio']) ?></td>
      <td><?= data_pt($c['data_fim_atual']) ?></td>
      <td><?= $c['num_renovacoes'] ?></td>
      <td class="num"><?= eur($c['valor_atual']) ?></td>
      <td class="num"><?= $c['em_atraso'] > 0 ? '<b class="perigo">' . eur($c['em_atraso']) . '</b>' : '—' ?></td>
      <td><?= badge($c['estado_contrato']) ?></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
