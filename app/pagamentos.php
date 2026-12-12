<?php
/**
 * Pagamentos: registo de recebimentos com imputação automática (FIFO,
 * procedimento sp_registar_pagamento) ou manual, e listagem.
 */
require_once __DIR__ . '/inc/layout.php';

if (e_post()) {
    csrf_verificar();
    try {
        $inq = int_param('id_inquilino');
        if (param('automatico')) {
            $idp = chamar_out('sp_registar_pagamento', [$inq, param('data_pagamento'), param('valor'), param('metodo')]);
            $imp = valor('SELECT valor_imputado FROM v_pagamentos WHERE id_pagamento = ?', [$idp]);
            flash('ok', "Pagamento #$idp registado; " . eur($imp) . ' imputados às obrigações mais antigas.');
        } else {
            q('INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo) VALUES (?, ?, ?, ?)',
              [$inq, param('data_pagamento'), param('valor'), param('metodo')]);
            $idp = db()->lastInsertId();
            flash('ok', "Pagamento #$idp registado. Indique agora as obrigações a que se destina.");
        }
        redirecionar('pagamento.php?id=' . $idp);
    } catch (PDOException $e) {
        flash('erro', erro_bd($e));
        redirecionar('pagamentos.php?inquilino=' . (int)int_param('id_inquilino'));
    }
}

$f_inquilino = int_param('inquilino');
$f_mes       = param('mes');
$where = [];
$p = [];
if ($f_inquilino) { $where[] = 'id_inquilino = ?'; $p[] = $f_inquilino; }
if ($f_mes)       { $where[] = "DATE_FORMAT(data_pagamento, '%Y-%m') = ?"; $p[] = $f_mes; }
$pagamentos = linhas('SELECT * FROM v_pagamentos' . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
                   . ' ORDER BY data_pagamento DESC, id_pagamento DESC', $p);
$total = array_sum(array_column($pagamentos, 'valor'));

$inquilinos = lista_ids('SELECT id_inquilino AS id, nome AS txt FROM inquilino ORDER BY nome');
$em_divida = $f_inquilino ? linhas(
    "SELECT vo.*, vc.imovel FROM v_obrigacoes vo
       JOIN contrato_inquilino ci ON ci.id_contrato = vo.id_contrato AND ci.id_inquilino = ?
       JOIN v_contratos vc ON vc.id_contrato = vo.id_contrato
      WHERE vo.valor_em_divida > 0 ORDER BY vo.data_vencimento LIMIT 12", [$f_inquilino]) : [];

cabecalho('Pagamentos', 'pagamentos.php');
?>
<div class="grelha2">
  <div class="painel">
    <h2>Registar pagamento</h2>
    <form method="post" class="form" style="border:none;padding:0;grid-template-columns:1fr 1fr">
      <?= csrf_campo() ?>
      <label>Inquilino *<select name="id_inquilino" required onchange="location='pagamentos.php?inquilino='+this.value"><?= opcoes($inquilinos, $f_inquilino, true, '— escolher —') ?></select></label>
      <label>Data *<input type="date" name="data_pagamento" value="<?= date('Y-m-d') ?>" required></label>
      <label>Valor (€) *<input type="number" step="0.01" min="0.01" name="valor" required></label>
      <label>Método *<select name="metodo"><?= opcoes(kv(METODOS), 'Transferência', false) ?></select></label>
      <label class="largo"><span><input type="checkbox" name="automatico" value="1" checked>
        Imputar automaticamente às obrigações em dívida mais antigas</span></label>
      <div class="acoes"><button>Registar</button></div>
    </form>
  </div>
  <div class="painel">
    <h2>Obrigações em dívida <?= $f_inquilino ? 'de ' . h($inquilinos[$f_inquilino] ?? '') : '' ?></h2>
    <?php if (!$f_inquilino): ?><p class="sub">Escolha um inquilino para ver o que está em dívida.</p>
    <?php elseif (!$em_divida): ?><p class="sub">Não tem obrigações por pagar.</p>
    <?php else: ?>
    <table>
      <tr><th>Vencimento</th><th>Contrato</th><th class="num">Em dívida</th><th>Estado</th></tr>
      <?php foreach ($em_divida as $o): ?>
      <tr><td><?= data_pt($o['data_vencimento']) ?> <small><?= h($o['tipo']) ?></small></td>
          <td><a href="contrato.php?id=<?= $o['id_contrato'] ?>">#<?= $o['id_contrato'] ?></a> <small><?= h($o['imovel']) ?></small></td>
          <td class="num"><?= eur($o['valor_em_divida']) ?></td><td><?= badge($o['estado']) ?></td></tr>
      <?php endforeach; ?>
    </table>
    <?php endif; ?>
  </div>
</div>

<form class="filtros" method="get">
  <label>Inquilino<select name="inquilino"><?= opcoes($inquilinos, $f_inquilino, true, 'Todos') ?></select></label>
  <label>Mês<input type="month" name="mes" value="<?= h($f_mes) ?>"></label>
  <button>Filtrar</button> <a class="botao sec" href="pagamentos.php">Limpar</a>
</form>
<p class="sub"><?= count($pagamentos) ?> pagamento(s) · total <?= eur($total) ?></p>
<div class="tabela-wrap">
<table>
  <thead><tr><th>#</th><th>Data</th><th>Inquilino</th><th>Método</th><th class="num">Valor</th><th class="num">Imputado</th><th class="num">Por imputar</th></tr></thead>
  <tbody>
  <?php foreach ($pagamentos as $pg): ?>
    <tr><td><a href="pagamento.php?id=<?= $pg['id_pagamento'] ?>">#<?= $pg['id_pagamento'] ?></a></td>
        <td><?= data_pt($pg['data_pagamento']) ?></td>
        <td><a href="inquilino.php?id=<?= $pg['id_inquilino'] ?>"><?= h($pg['inquilino']) ?></a></td>
        <td><?= h($pg['metodo']) ?></td><td class="num"><?= eur($pg['valor']) ?></td>
        <td class="num"><?= eur($pg['valor_imputado']) ?></td>
        <td class="num"><?= $pg['por_imputar'] > 0 ? '<b>' . eur($pg['por_imputar']) . '</b>' : '—' ?></td></tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
