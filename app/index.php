<?php
/**
 * Painel inicial: indicadores e alertas.
 */
require_once __DIR__ . '/inc/layout.php';

// mantém os estados dos contratos atualizados (o evento diário também o faz)
q('CALL sp_atualizar_estados()');

$k = linha("SELECT
    (SELECT COUNT(*) FROM imovel)                                  AS imoveis,
    (SELECT COUNT(*) FROM v_imoveis_disponiveis)                   AS disponiveis,
    (SELECT COUNT(*) FROM contrato WHERE estado_contrato = 'Em vigor') AS em_vigor,
    (SELECT COUNT(*) FROM reserva WHERE estado_reserva = 'Pendente')   AS pendentes,
    (SELECT COUNT(*) FROM inquilino)                               AS inquilinos,
    (SELECT COALESCE(SUM(valor_em_divida), 0) FROM v_obrigacoes WHERE estado = 'Em atraso') AS atraso,
    (SELECT COALESCE(SUM(valor), 0) FROM pagamento
      WHERE DATE_FORMAT(data_pagamento, '%Y-%m') = DATE_FORMAT(CURRENT_DATE, '%Y-%m')) AS recebido_mes");

$atrasos = linhas("SELECT vo.*, vc.imovel, vc.titular, vc.id_titular
                     FROM v_obrigacoes vo JOIN v_contratos vc ON vc.id_contrato = vo.id_contrato
                    WHERE vo.estado = 'Em atraso' ORDER BY vo.data_vencimento");
$pendentes = linhas("SELECT * FROM v_reservas WHERE estado_reserva = 'Pendente' ORDER BY data_check_in");
$aceites_sem_contrato = linhas("SELECT * FROM v_reservas WHERE estado_reserva = 'Aceite' AND id_contrato IS NULL ORDER BY data_check_in");
$a_terminar = linhas("SELECT * FROM v_contratos WHERE estado_contrato = 'Em vigor'
                       AND data_fim_atual <= CURRENT_DATE + INTERVAL 90 DAY ORDER BY data_fim_atual");

cabecalho('Painel', 'index.php');
?>
<div class="cartoes">
  <a class="cartao link" href="imoveis.php"><span class="num"><?= $k['imoveis'] ?></span><span class="rotulo">Imóveis registados</span></a>
  <a class="cartao link" href="imoveis.php?disponivel=1"><span class="num"><?= $k['disponiveis'] ?></span><span class="rotulo">Disponíveis hoje</span></a>
  <a class="cartao link" href="contratos.php?estado=Em+vigor"><span class="num"><?= $k['em_vigor'] ?></span><span class="rotulo">Contratos em vigor</span></a>
  <a class="cartao link" href="reservas.php?estado=Pendente"><span class="num"><?= $k['pendentes'] ?></span><span class="rotulo">Reservas pendentes</span></a>
  <a class="cartao link" href="inquilinos.php"><span class="num"><?= $k['inquilinos'] ?></span><span class="rotulo">Inquilinos</span></a>
  <a class="cartao link" href="pagamentos.php"><span class="num"><?= eur($k['recebido_mes']) ?></span><span class="rotulo">Recebido este mês</span></a>
  <div class="cartao alerta"><span class="num"><?= eur($k['atraso']) ?></span><span class="rotulo">Valor em atraso</span></div>
</div>

<div class="grelha2">
  <div class="painel">
    <h2>Obrigações em atraso</h2>
    <?php if (!$atrasos): ?><p class="sub">Não há obrigações em atraso.</p><?php else: ?>
    <table>
      <tr><th>Vencimento</th><th>Contrato</th><th>Titular</th><th class="num">Em dívida</th></tr>
      <?php foreach ($atrasos as $o): ?>
      <tr>
        <td><?= data_pt($o['data_vencimento']) ?> <small><?= h($o['tipo']) ?></small></td>
        <td><a href="contrato.php?id=<?= $o['id_contrato'] ?>">#<?= $o['id_contrato'] ?></a> <?= h($o['imovel']) ?></td>
        <td><a href="inquilino.php?id=<?= $o['id_titular'] ?>"><?= h($o['titular']) ?></a></td>
        <td class="num"><?= eur($o['valor_em_divida']) ?></td>
      </tr>
      <?php endforeach; ?>
    </table>
    <?php endif; ?>
  </div>

  <div class="painel">
    <h2>Reservas por decidir</h2>
    <?php if (!$pendentes && !$aceites_sem_contrato): ?><p class="sub">Nada pendente.</p><?php endif; ?>
    <table>
      <?php foreach ($pendentes as $r): ?>
      <tr><td><?= badge('Pendente') ?></td><td><?= h($r['imovel']) ?><br><small><?= h($r['inquilino']) ?></small></td>
          <td><?= data_pt($r['data_check_in']) ?> → <?= data_pt($r['data_check_out']) ?></td>
          <td><a href="reservas.php?estado=Pendente">decidir</a></td></tr>
      <?php endforeach; ?>
      <?php foreach ($aceites_sem_contrato as $r): ?>
      <tr><td><?= badge('Aceite') ?></td><td><?= h($r['imovel']) ?><br><small><?= h($r['inquilino']) ?></small></td>
          <td><?= data_pt($r['data_check_in']) ?> → <?= data_pt($r['data_check_out']) ?></td>
          <td><a href="reservas.php?estado=Aceite">criar contrato</a></td></tr>
      <?php endforeach; ?>
    </table>
  </div>
</div>

<div class="painel" style="margin-top:18px">
  <h2>Contratos a terminar nos próximos 90 dias</h2>
  <?php if (!$a_terminar): ?><p class="sub">Nenhum.</p><?php else: ?>
  <table>
    <tr><th>Contrato</th><th>Imóvel</th><th>Titular</th><th>Fim</th><th class="num">Valor atual</th></tr>
    <?php foreach ($a_terminar as $c): ?>
    <tr><td><a href="contrato.php?id=<?= $c['id_contrato'] ?>">#<?= $c['id_contrato'] ?></a></td>
        <td><?= h($c['imovel']) ?></td><td><?= h($c['titular']) ?></td>
        <td><?= data_pt($c['data_fim_atual']) ?></td><td class="num"><?= eur($c['valor_atual']) ?></td></tr>
    <?php endforeach; ?>
  </table>
  <?php endif; ?>
</div>
<?php rodape();
