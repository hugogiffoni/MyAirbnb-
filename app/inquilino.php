<?php
/**
 * Ficha do inquilino: extrato de conta (vista v_extrato_inquilino) e
 * histórico completo de reservas, contratos e pagamentos.
 */
require_once __DIR__ . '/inc/layout.php';

$id = int_param('id');
$q = linha('SELECT q.*, e.total_devido, e.total_vencido, e.total_pago, e.total_em_atraso, e.saldo
              FROM inquilino q JOIN v_extrato_inquilino e ON e.id_inquilino = q.id_inquilino
             WHERE q.id_inquilino = ?', [$id]);
if (!$q) {
    flash('erro', 'Inquilino não encontrado.');
    redirecionar('inquilinos.php');
}
$contratos  = linhas('SELECT vc.*, ci.papel FROM v_contratos vc
                        JOIN contrato_inquilino ci ON ci.id_contrato = vc.id_contrato AND ci.id_inquilino = ?
                       ORDER BY vc.data_inicio DESC', [$id]);
$reservas   = linhas('SELECT * FROM v_reservas WHERE id_inquilino = ? ORDER BY data_check_in DESC', [$id]);
$pagamentos = linhas('SELECT * FROM v_pagamentos WHERE id_inquilino = ? ORDER BY data_pagamento DESC', [$id]);

cabecalho($q['nome'], 'inquilinos.php');
?>
<p><a href="inquilinos.php">← inquilinos</a> · <a href="crud.php?t=inquilino&a=form&k[id_inquilino]=<?= $id ?>">editar dados</a>
   · <a href="pagamentos.php?inquilino=<?= $id ?>">registar pagamento</a></p>
<div class="grelha2">
  <div class="painel">
    <h2>Dados</h2>
    <dl class="ficha">
      <dt>NIF</dt><dd><?= h($q['nif']) ?></dd>
      <dt>E-mail</dt><dd><?= h($q['email']) ?></dd>
      <dt>Telefone</dt><dd><?= h($q['telefone']) ?></dd>
      <dt>Registado em</dt><dd><?= data_pt($q['data_registo']) ?></dd>
    </dl>
  </div>
  <div class="painel">
    <h2>Extrato de conta (contratos como titular)</h2>
    <dl class="ficha">
      <dt>Total faturado</dt><dd><?= eur($q['total_devido']) ?></dd>
      <dt>Já vencido</dt><dd><?= eur($q['total_vencido']) ?></dd>
      <dt>Total pago</dt><dd><?= eur($q['total_pago']) ?></dd>
      <dt>Em atraso</dt><dd><?= $q['total_em_atraso'] > 0 ? '<b class="perigo">' . eur($q['total_em_atraso']) . '</b>' : eur(0) ?></dd>
      <dt>Saldo</dt><dd><b><?= eur($q['saldo']) ?></b> <small class="sub">(pago − vencido)</small></dd>
    </dl>
  </div>
</div>

<h2>Contratos</h2>
<?php if (!$contratos): ?><p class="sub">Sem contratos.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>#</th><th>Imóvel</th><th>Papel</th><th>Início</th><th>Fim atual</th><th class="num">Valor atual</th><th>Estado</th></tr>
  <?php foreach ($contratos as $c): ?>
  <tr><td><a href="contrato.php?id=<?= $c['id_contrato'] ?>">#<?= $c['id_contrato'] ?></a></td>
      <td><a href="imovel.php?id=<?= $c['id_imovel'] ?>"><?= h($c['imovel']) ?></a></td><td><?= badge($c['papel']) ?></td>
      <td><?= data_pt($c['data_inicio']) ?></td><td><?= data_pt($c['data_fim_atual']) ?></td>
      <td class="num"><?= eur($c['valor_atual']) ?></td><td><?= badge($c['estado_contrato']) ?></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>

<h2>Reservas</h2>
<?php if (!$reservas): ?><p class="sub">Sem reservas.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>#</th><th>Imóvel</th><th>Check-in</th><th>Check-out</th><th class="num">Preço/mês</th><th>Estado</th></tr>
  <?php foreach ($reservas as $r): ?>
  <tr><td><?= $r['id_reserva'] ?></td><td><?= h($r['imovel']) ?></td><td><?= data_pt($r['data_check_in']) ?></td>
      <td><?= data_pt($r['data_check_out']) ?></td><td class="num"><?= eur($r['preco_acordado']) ?></td><td><?= badge($r['estado_reserva']) ?></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>

<h2>Pagamentos</h2>
<?php if (!$pagamentos): ?><p class="sub">Sem pagamentos.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>#</th><th>Data</th><th>Método</th><th class="num">Valor</th><th class="num">Por imputar</th></tr>
  <?php foreach ($pagamentos as $pg): ?>
  <tr><td><a href="pagamento.php?id=<?= $pg['id_pagamento'] ?>">#<?= $pg['id_pagamento'] ?></a></td><td><?= data_pt($pg['data_pagamento']) ?></td>
      <td><?= h($pg['metodo']) ?></td><td class="num"><?= eur($pg['valor']) ?></td><td class="num"><?= $pg['por_imputar'] > 0 ? eur($pg['por_imputar']) : '—' ?></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>
<?php rodape();
