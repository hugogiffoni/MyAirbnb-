<?php
/**
 * Ficha de um imóvel: dados, alteração de preço/estado (o trigger arquiva
 * o preço antigo), comodidades (M:N), bloqueios e histórico completo.
 */
require_once __DIR__ . '/inc/layout.php';

$id = int_param('id');
$aqui = 'imovel.php?id=' . $id;

if (e_post() && $id) {
    csrf_verificar();
    try {
        switch (param('acao')) {
            case 'preco':
                q('UPDATE imovel SET preco_anunciado = ?, estado = ? WHERE id_imovel = ?',
                  [param('preco_anunciado'), param('estado'), $id]);
                flash('ok', 'Imóvel atualizado. Se o preço mudou, o valor anterior foi arquivado no histórico.');
                break;
            case 'comodidades':
                // substitui o conjunto de comodidades numa só transação
                db()->beginTransaction();
                q('DELETE FROM imovel_comodidade WHERE id_imovel = ?', [$id]);
                foreach ((array)($_POST['comodidades'] ?? []) as $idc) {
                    q('INSERT INTO imovel_comodidade (id_imovel, id_comodidade) VALUES (?, ?)', [$id, (int)$idc]);
                }
                db()->commit();
                flash('ok', 'Comodidades atualizadas.');
                break;
            case 'bloquear':
                q('INSERT INTO bloqueio_disponibilidade (id_imovel, data_inicio, data_fim, motivo, observacoes)
                   VALUES (?, ?, ?, ?, ?)',
                  [$id, param('data_inicio'), param('data_fim'), param('motivo'), param('observacoes')]);
                flash('ok', 'Período de bloqueio registado.');
                break;
            case 'desbloquear':
                q('DELETE FROM bloqueio_disponibilidade WHERE id_bloqueio = ? AND id_imovel = ?', [int_param('id_bloqueio'), $id]);
                flash('ok', 'Bloqueio removido.');
                break;
        }
    } catch (PDOException $e) {
        if (db()->inTransaction()) {
            db()->rollBack();
        }
        flash('erro', erro_bd($e));
    }
    redirecionar($aqui);
}

$i = linha('SELECT * FROM v_imoveis WHERE id_imovel = ?', [$id]);
if (!$i) {
    flash('erro', 'Imóvel não encontrado.');
    redirecionar('imoveis.php');
}
$todas      = linhas('SELECT c.id_comodidade, c.designacao,
                             EXISTS (SELECT 1 FROM imovel_comodidade ic WHERE ic.id_imovel = ? AND ic.id_comodidade = c.id_comodidade) AS tem
                        FROM comodidade c ORDER BY c.designacao', [$id]);
$historico  = linhas('SELECT * FROM historico_preco WHERE id_imovel = ? ORDER BY data_inicio DESC, id_historico DESC', [$id]);
$bloqueios  = linhas('SELECT * FROM bloqueio_disponibilidade WHERE id_imovel = ? ORDER BY data_inicio DESC', [$id]);
$reservas   = linhas('SELECT * FROM v_reservas WHERE id_imovel = ? ORDER BY data_check_in DESC', [$id]);
$contratos  = linhas('SELECT * FROM v_contratos WHERE id_imovel = ? ORDER BY data_inicio DESC', [$id]);

cabecalho($i['titulo'], 'imoveis.php');
?>
<p><a href="imoveis.php">← imóveis</a> · <a href="crud.php?t=imovel&a=form&k[id_imovel]=<?= $id ?>">editar todos os dados</a></p>
<div class="grelha2">
  <div class="painel">
    <h2>Dados</h2>
    <dl class="ficha">
      <dt>Morada</dt><dd><?= h($i['morada']) ?>, <?= h($i['codigo_postal']) ?> <?= h($i['localidade']) ?></dd>
      <dt>Tipologia</dt><dd><?= h($i['tipologia']) ?></dd>
      <dt>Proprietário</dt><dd><?= h($i['proprietario']) ?></dd>
      <dt>Preço anunciado</dt><dd><?= eur($i['preco_anunciado']) ?> / mês</dd>
      <dt>Estado</dt><dd><?= badge($i['estado']) ?> <?= $i['ocupado_hoje'] ? '· ocupado hoje' : '' ?><?= $i['bloqueado_hoje'] ? '· bloqueado hoje' : '' ?></dd>
    </dl>
    <h2>Alterar preço / estado</h2>
    <form method="post" class="filtros">
      <?= csrf_campo() ?><input type="hidden" name="acao" value="preco">
      <label>Preço (€/mês)<input type="number" step="0.01" min="0.01" name="preco_anunciado" value="<?= h($i['preco_anunciado']) ?>" required></label>
      <label>Estado<select name="estado"><?= opcoes(kv(ESTADOS_IMOVEL), $i['estado'], false) ?></select></label>
      <button>Guardar</button>
    </form>
  </div>

  <div class="painel">
    <h2>Comodidades</h2>
    <form method="post">
      <?= csrf_campo() ?><input type="hidden" name="acao" value="comodidades">
      <div class="chips">
        <?php foreach ($todas as $c): ?>
          <label><input type="checkbox" name="comodidades[]" value="<?= $c['id_comodidade'] ?>" <?= $c['tem'] ? 'checked' : '' ?>> <?= h($c['designacao']) ?></label>
        <?php endforeach; ?>
      </div>
      <p><button class="pequeno">Guardar comodidades</button></p>
    </form>
    <h2>Histórico de preços</h2>
    <table>
      <tr><th class="num">Preço</th><th>Desde</th><th>Até</th></tr>
      <?php foreach ($historico as $hp): ?>
        <tr><td class="num"><?= eur($hp['preco_anunciado']) ?></td><td><?= data_pt($hp['data_inicio']) ?></td>
            <td><?= $hp['data_fim'] ? data_pt($hp['data_fim']) : badge('Em vigor') ?></td></tr>
      <?php endforeach; ?>
    </table>
  </div>
</div>

<h2>Bloqueios de disponibilidade</h2>
<form method="post" class="filtros">
  <?= csrf_campo() ?><input type="hidden" name="acao" value="bloquear">
  <label>Início<input type="date" name="data_inicio" required></label>
  <label>Fim<input type="date" name="data_fim" required></label>
  <label>Motivo<select name="motivo"><?= opcoes(kv(MOTIVOS), null, false) ?></select></label>
  <label>Observações<input name="observacoes" maxlength="255" style="width:280px"></label>
  <button>Bloquear período</button>
</form>
<?php if ($bloqueios): ?>
<div class="tabela-wrap"><table>
  <tr><th>Início</th><th>Fim</th><th>Motivo</th><th>Observações</th><th></th></tr>
  <?php foreach ($bloqueios as $b): ?>
  <tr><td><?= data_pt($b['data_inicio']) ?></td><td><?= data_pt($b['data_fim']) ?></td><td><?= h($b['motivo']) ?></td>
      <td><?= h($b['observacoes']) ?></td>
      <td><form method="post" class="inline" data-confirmar="Remover este bloqueio?"><?= csrf_campo() ?>
          <input type="hidden" name="acao" value="desbloquear"><input type="hidden" name="id_bloqueio" value="<?= $b['id_bloqueio'] ?>">
          <button class="link perigo">remover</button></form></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>

<h2>Histórico de contratos</h2>
<?php if (!$contratos): ?><p class="sub">Sem contratos.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>Contrato</th><th>Titular</th><th>Início</th><th>Fim atual</th><th>Renovações</th><th class="num">Valor atual</th><th>Estado</th></tr>
  <?php foreach ($contratos as $c): ?>
  <tr><td><a href="contrato.php?id=<?= $c['id_contrato'] ?>">#<?= $c['id_contrato'] ?></a></td>
      <td><a href="inquilino.php?id=<?= $c['id_titular'] ?>"><?= h($c['titular']) ?></a></td>
      <td><?= data_pt($c['data_inicio']) ?></td><td><?= data_pt($c['data_fim_atual']) ?></td>
      <td><?= $c['num_renovacoes'] ?></td><td class="num"><?= eur($c['valor_atual']) ?></td><td><?= badge($c['estado_contrato']) ?></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>

<h2>Reservas</h2>
<?php if (!$reservas): ?><p class="sub">Sem reservas.</p><?php else: ?>
<div class="tabela-wrap"><table>
  <tr><th>#</th><th>Inquilino</th><th>Check-in</th><th>Check-out</th><th class="num">Preço/mês</th><th>Estado</th></tr>
  <?php foreach ($reservas as $r): ?>
  <tr><td><?= $r['id_reserva'] ?></td><td><?= h($r['inquilino']) ?></td><td><?= data_pt($r['data_check_in']) ?></td>
      <td><?= data_pt($r['data_check_out']) ?></td><td class="num"><?= eur($r['preco_acordado']) ?></td><td><?= badge($r['estado_reserva']) ?></td></tr>
  <?php endforeach; ?>
</table></div>
<?php endif; ?>
<?php rodape();
