<?php
/**
 * Ficha de um contrato: intervenientes (titular/ocupantes), renovações,
 * obrigações com estado calculado e mudança de estado do contrato.
 */
require_once __DIR__ . '/inc/layout.php';

$id = int_param('id');
$aqui = 'contrato.php?id=' . $id;

if (e_post() && $id) {
    csrf_verificar();
    try {
        switch (param('acao')) {
            case 'interveniente':
                q('INSERT INTO contrato_inquilino (id_contrato, id_inquilino, papel) VALUES (?, ?, ?)',
                  [$id, int_param('id_inquilino'), param('papel', 'Ocupante')]);
                flash('ok', 'Interveniente adicionado.');
                break;
            case 'remover_interveniente':
                $papel = valor('SELECT papel FROM contrato_inquilino WHERE id_contrato = ? AND id_inquilino = ?', [$id, int_param('id_inquilino')]);
                if ($papel === 'Titular') {
                    throw new RuntimeException('O titular não pode ser removido do contrato.');
                }
                q('DELETE FROM contrato_inquilino WHERE id_contrato = ? AND id_inquilino = ?', [$id, int_param('id_inquilino')]);
                flash('ok', 'Interveniente removido.');
                break;
            case 'renovar':
                q('CALL sp_renovar_contrato(?, ?, ?)', [$id, param('data_fim'), param('valor_acordado')]);
                flash('ok', 'Contrato renovado. As rendas do novo período foram geradas.');
                break;
            case 'obrigacao':
                q('INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido) VALUES (?, ?, ?, ?)',
                  [$id, param('tipo'), param('data_vencimento'), param('valor_devido')]);
                flash('ok', 'Obrigação registada.');
                break;
            case 'estado':
                $novo = param('estado');
                if (!in_array($novo, ESTADOS_CONTRATO, true)) {
                    throw new RuntimeException('Estado inválido.');
                }
                q('UPDATE contrato SET estado_contrato = ? WHERE id_contrato = ?', [$novo, $id]);
                flash('ok', "Contrato marcado como $novo.");
                break;
        }
    } catch (PDOException $e) {
        flash('erro', erro_bd($e));
    } catch (RuntimeException $e) {
        flash('erro', $e->getMessage());
    }
    redirecionar($aqui);
}

$c = linha('SELECT * FROM v_contratos WHERE id_contrato = ?', [$id]);
if (!$c) {
    flash('erro', 'Contrato não encontrado.');
    redirecionar('contratos.php');
}
$intervenientes = linhas('SELECT ci.papel, q.* FROM contrato_inquilino ci JOIN inquilino q ON q.id_inquilino = ci.id_inquilino
                           WHERE ci.id_contrato = ? ORDER BY ci.papel DESC, q.nome', [$id]);
$renovacoes = linhas('SELECT * FROM renovacao_contrato WHERE id_contrato = ? ORDER BY num_renovacao', [$id]);
$obrigacoes = linhas('SELECT * FROM v_obrigacoes WHERE id_contrato = ? ORDER BY data_vencimento, id_obrigacao', [$id]);
$tot = ['devido' => 0, 'pago' => 0, 'divida' => 0];
foreach ($obrigacoes as $o) {
    $tot['devido'] += $o['valor_devido'];
    $tot['pago']   += $o['valor_pago'];
    $tot['divida'] += $o['valor_em_divida'];
}
$outros = lista_ids('SELECT id_inquilino AS id, nome AS txt FROM inquilino
                      WHERE id_inquilino NOT IN (SELECT id_inquilino FROM contrato_inquilino WHERE id_contrato = ' . (int)$id . ')
                      ORDER BY nome');

cabecalho('Contrato #' . $id, 'contratos.php');
?>
<p><a href="contratos.php">← contratos</a></p>
<div class="grelha2">
  <div class="painel">
    <h2>Dados do contrato</h2>
    <dl class="ficha">
      <dt>Imóvel</dt><dd><a href="imovel.php?id=<?= $c['id_imovel'] ?>"><?= h($c['imovel']) ?></a> (<?= h($c['tipologia']) ?>, <?= h($c['localidade']) ?>)</dd>
      <dt>Reserva de origem</dt><dd>#<?= $c['id_reserva'] ?></dd>
      <dt>Período inicial</dt><dd><?= data_pt($c['data_inicio']) ?> → <?= data_pt($c['data_fim_inicial']) ?> · <?= eur($c['valor_inicial']) ?>/mês</dd>
      <dt>Fim atual</dt><dd><?= data_pt($c['data_fim_atual']) ?> (<?= $c['num_renovacoes'] ?> renovação(ões))</dd>
      <dt>Valor atual</dt><dd><?= eur($c['valor_atual']) ?> / mês</dd>
      <dt>Estado</dt><dd><?= badge($c['estado_contrato']) ?></dd>
      <dt>Totais</dt><dd>devido <?= eur($tot['devido']) ?> · pago <?= eur($tot['pago']) ?> · por pagar <b><?= eur($tot['divida']) ?></b></dd>
    </dl>
    <h2>Mudar estado</h2>
    <form method="post" class="filtros"><?= csrf_campo() ?><input type="hidden" name="acao" value="estado">
      <select name="estado"><?= opcoes(kv(ESTADOS_CONTRATO), $c['estado_contrato'], false) ?></select>
      <button class="sec">Guardar estado</button>
    </form>
  </div>

  <div class="painel">
    <h2>Intervenientes</h2>
    <table>
      <?php foreach ($intervenientes as $q): ?>
      <tr><td><?= badge($q['papel']) ?></td><td><a href="inquilino.php?id=<?= $q['id_inquilino'] ?>"><?= h($q['nome']) ?></a><br><small><?= h($q['nif']) ?> · <?= h($q['email']) ?></small></td>
          <td><?php if ($q['papel'] !== 'Titular'): ?>
            <form method="post" class="inline" data-confirmar="Remover este interveniente?"><?= csrf_campo() ?>
              <input type="hidden" name="acao" value="remover_interveniente"><input type="hidden" name="id_inquilino" value="<?= $q['id_inquilino'] ?>">
              <button class="link perigo">remover</button></form><?php endif; ?></td></tr>
      <?php endforeach; ?>
    </table>
    <form method="post" class="filtros"><?= csrf_campo() ?><input type="hidden" name="acao" value="interveniente">
      <label>Inquilino<select name="id_inquilino" required><?= opcoes($outros, null, true, '— escolher —') ?></select></label>
      <label>Papel<select name="papel"><?= opcoes(kv(['Ocupante', 'Titular']), 'Ocupante', false) ?></select></label>
      <button class="pequeno">Adicionar</button>
    </form>

    <h2>Renovações</h2>
    <?php if ($renovacoes): ?>
    <table>
      <tr><th>N.º</th><th>Início</th><th>Fim</th><th class="num">Valor</th></tr>
      <?php foreach ($renovacoes as $r): ?>
      <tr><td><?= $r['num_renovacao'] ?></td><td><?= data_pt($r['data_inicio']) ?></td><td><?= data_pt($r['data_fim']) ?></td><td class="num"><?= eur($r['valor_acordado']) ?></td></tr>
      <?php endforeach; ?>
    </table>
    <?php else: ?><p class="sub">Ainda não foi renovado.</p><?php endif; ?>
    <?php if ($c['estado_contrato'] !== 'Cancelado'): ?>
    <form method="post" class="filtros"><?= csrf_campo() ?><input type="hidden" name="acao" value="renovar">
      <label>Novo período a partir de<input value="<?= data_pt($c['data_fim_atual']) ?>" disabled style="width:120px"></label>
      <label>Até *<input type="date" name="data_fim" required min="<?= h($c['data_fim_atual']) ?>"
             value="<?= h(date('Y-m-d', strtotime($c['data_fim_atual'] . ' +1 year'))) ?>"></label>
      <label>Novo valor (€/mês) *<input type="number" step="0.01" min="0.01" name="valor_acordado" value="<?= h($c['valor_atual']) ?>" required></label>
      <button class="pequeno">Renovar</button>
    </form>
    <?php endif; ?>
  </div>
</div>

<h2>Obrigações</h2>
<form method="post" class="filtros"><?= csrf_campo() ?><input type="hidden" name="acao" value="obrigacao">
  <label>Tipo<select name="tipo"><?= opcoes(kv(TIPOS_OBRIGACAO), 'Outro', false) ?></select></label>
  <label>Vencimento<input type="date" name="data_vencimento" required></label>
  <label>Valor (€)<input type="number" step="0.01" min="0.01" name="valor_devido" required></label>
  <button class="pequeno">Adicionar obrigação</button>
  <a class="botao sec pequeno" href="pagamentos.php?inquilino=<?= $c['id_titular'] ?>">Registar pagamento do titular</a>
</form>
<div class="tabela-wrap">
<table>
  <thead><tr><th>#</th><th>Tipo</th><th>Vencimento</th><th class="num">Devido</th><th class="num">Pago</th><th class="num">Em dívida</th><th>Estado</th></tr></thead>
  <tbody>
  <?php foreach ($obrigacoes as $o): ?>
    <tr><td><?= $o['id_obrigacao'] ?></td><td><?= h($o['tipo']) ?></td><td><?= data_pt($o['data_vencimento']) ?></td>
        <td class="num"><?= eur($o['valor_devido']) ?></td><td class="num"><?= eur($o['valor_pago']) ?></td>
        <td class="num"><?= eur($o['valor_em_divida']) ?></td><td><?= badge($o['estado']) ?></td></tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
