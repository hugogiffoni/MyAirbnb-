<?php
/**
 * Detalhe de um pagamento e imputação manual às obrigações
 * (IMPUTACAO_PAGAMENTO). Os limites são validados por trigger.
 */
require_once __DIR__ . '/inc/layout.php';

$id = int_param('id');
$aqui = 'pagamento.php?id=' . $id;

if (e_post() && $id) {
    csrf_verificar();
    try {
        if (param('acao') === 'imputar') {
            q('INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado) VALUES (?, ?, ?)',
              [$id, int_param('id_obrigacao'), param('valor_imputado')]);
            flash('ok', 'Valor imputado.');
        } elseif (param('acao') === 'remover') {
            q('DELETE FROM imputacao_pagamento WHERE id_pagamento = ? AND id_obrigacao = ?', [$id, int_param('id_obrigacao')]);
            flash('ok', 'Imputação removida.');
        }
    } catch (PDOException $e) {
        flash('erro', erro_bd($e));
    }
    redirecionar($aqui);
}

$pg = linha('SELECT * FROM v_pagamentos WHERE id_pagamento = ?', [$id]);
if (!$pg) {
    flash('erro', 'Pagamento não encontrado.');
    redirecionar('pagamentos.php');
}
$imputacoes = linhas('SELECT ip.*, o.tipo, o.data_vencimento, o.id_contrato, o.valor_devido
                        FROM imputacao_pagamento ip JOIN obrigacao o ON o.id_obrigacao = ip.id_obrigacao
                       WHERE ip.id_pagamento = ? ORDER BY o.data_vencimento', [$id]);
$em_divida = linhas("SELECT vo.* FROM v_obrigacoes vo
                       JOIN contrato_inquilino ci ON ci.id_contrato = vo.id_contrato AND ci.id_inquilino = ?
                      WHERE vo.valor_em_divida > 0 ORDER BY vo.data_vencimento", [$pg['id_inquilino']]);
$opcoes_obr = [];
foreach ($em_divida as $o) {
    $opcoes_obr[$o['id_obrigacao']] = 'C' . $o['id_contrato'] . ' · ' . $o['tipo'] . ' ' . data_pt($o['data_vencimento'])
                                    . ' · em dívida ' . eur($o['valor_em_divida']);
}

cabecalho('Pagamento #' . $id, 'pagamentos.php');
?>
<p><a href="pagamentos.php">← pagamentos</a></p>
<div class="grelha2">
  <div class="painel">
    <h2>Dados</h2>
    <dl class="ficha">
      <dt>Inquilino</dt><dd><a href="inquilino.php?id=<?= $pg['id_inquilino'] ?>"><?= h($pg['inquilino']) ?></a></dd>
      <dt>Data</dt><dd><?= data_pt($pg['data_pagamento']) ?></dd>
      <dt>Método</dt><dd><?= h($pg['metodo']) ?></dd>
      <dt>Valor</dt><dd><?= eur($pg['valor']) ?></dd>
      <dt>Imputado</dt><dd><?= eur($pg['valor_imputado']) ?></dd>
      <dt>Por imputar</dt><dd><b><?= eur($pg['por_imputar']) ?></b></dd>
    </dl>
  </div>
  <div class="painel">
    <h2>Imputar a uma obrigação</h2>
    <?php if ($pg['por_imputar'] <= 0): ?><p class="sub">Este pagamento já está totalmente imputado.</p>
    <?php elseif (!$opcoes_obr): ?><p class="sub">O inquilino não tem obrigações em dívida.</p>
    <?php else: ?>
    <form method="post" class="form" style="border:none;padding:0;grid-template-columns:1fr"><?= csrf_campo() ?>
      <input type="hidden" name="acao" value="imputar">
      <label>Obrigação<select name="id_obrigacao" required><?= opcoes($opcoes_obr, null, false) ?></select></label>
      <label>Valor a imputar (€)<input type="number" step="0.01" min="0.01" name="valor_imputado" value="<?= h($pg['por_imputar']) ?>" required></label>
      <div class="acoes"><button>Imputar</button></div>
    </form>
    <?php endif; ?>
  </div>
</div>

<h2>Imputações deste pagamento</h2>
<?php if (!$imputacoes): ?><p class="sub">Ainda sem imputações.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>Obrigação</th><th>Contrato</th><th>Tipo</th><th>Vencimento</th><th class="num">Valor devido</th><th class="num">Imputado</th><th></th></tr>
  <?php foreach ($imputacoes as $ip): ?>
  <tr><td>#<?= $ip['id_obrigacao'] ?></td><td><a href="contrato.php?id=<?= $ip['id_contrato'] ?>">#<?= $ip['id_contrato'] ?></a></td>
      <td><?= h($ip['tipo']) ?></td><td><?= data_pt($ip['data_vencimento']) ?></td>
      <td class="num"><?= eur($ip['valor_devido']) ?></td><td class="num"><?= eur($ip['valor_imputado']) ?></td>
      <td><form method="post" class="inline" data-confirmar="Remover esta imputação?"><?= csrf_campo() ?>
          <input type="hidden" name="acao" value="remover"><input type="hidden" name="id_obrigacao" value="<?= $ip['id_obrigacao'] ?>">
          <button class="link perigo">remover</button></form></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>
<?php rodape();
