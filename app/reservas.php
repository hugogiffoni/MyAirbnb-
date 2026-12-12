<?php
/**
 * Reservas: registo de pedidos, transição de estados e conversão de
 * reservas aceites em contratos (procedimento sp_criar_contrato).
 */
require_once __DIR__ . '/inc/layout.php';

if (e_post()) {
    csrf_verificar();
    $id = int_param('id_reserva');
    try {
        switch (param('acao')) {
            case 'nova':
                q('INSERT INTO reserva (id_imovel, id_inquilino, data_solicitacao, data_check_in, data_check_out, preco_acordado, estado_reserva)
                   VALUES (?, ?, CURRENT_DATE, ?, ?, ?, ?)',
                  [int_param('id_imovel'), int_param('id_inquilino'), param('data_check_in'),
                   param('data_check_out'), param('preco_acordado'), param('estado_reserva', 'Pendente')]);
                flash('ok', 'Reserva registada (#' . db()->lastInsertId() . ').');
                break;
            case 'estado':
                $novo = param('estado');
                if (!in_array($novo, ESTADOS_RESERVA, true)) {
                    throw new RuntimeException('Estado inválido.');
                }
                q('UPDATE reserva SET estado_reserva = ? WHERE id_reserva = ?', [$novo, $id]);
                flash('ok', "Reserva #$id marcada como $novo.");
                break;
            case 'contrato':
                $idc = chamar_out('sp_criar_contrato', [$id]);
                flash('ok', "Contrato #$idc criado com titular, caução e rendas mensais.");
                redirecionar('contrato.php?id=' . $idc);
        }
    } catch (PDOException $e) {
        flash('erro', erro_bd($e));
    } catch (RuntimeException $e) {
        flash('erro', $e->getMessage());
    }
    redirecionar('reservas.php?' . http_build_query(array_filter(['estado' => param('filtro_estado')])));
}

$f_estado    = param('estado');
$f_imovel    = int_param('imovel');
$f_inquilino = int_param('inquilino');
$where = [];
$p = [];
if ($f_estado)    { $where[] = 'estado_reserva = ?'; $p[] = $f_estado; }
if ($f_imovel)    { $where[] = 'id_imovel = ?';      $p[] = $f_imovel; }
if ($f_inquilino) { $where[] = 'id_inquilino = ?';   $p[] = $f_inquilino; }
$reservas = linhas('SELECT * FROM v_reservas' . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
                 . ' ORDER BY data_check_in DESC', $p);

$imoveis    = linhas("SELECT id_imovel, CONCAT('#', id_imovel, ' ', titulo, ' (', tipologia, ', ', localidade, ')') AS txt, preco_anunciado, estado
                        FROM imovel ORDER BY id_imovel");
$inquilinos = lista_ids('SELECT id_inquilino AS id, nome AS txt FROM inquilino ORDER BY nome');
$lista_imoveis = array_column($imoveis, 'txt', 'id_imovel');

cabecalho('Reservas', 'reservas.php');
?>
<div class="painel">
  <h2>Nova reserva</h2>
  <form method="post" class="form" style="border:none;padding:0">
    <?= csrf_campo() ?><input type="hidden" name="acao" value="nova">
    <label>Imóvel *
      <select name="id_imovel" id="id_imovel" required>
        <option value="">— escolher —</option>
        <?php foreach ($imoveis as $i): ?>
          <option value="<?= $i['id_imovel'] ?>" data-preco="<?= h($i['preco_anunciado']) ?>" <?= $i['estado'] !== 'Disponível' ? 'disabled' : '' ?>>
            <?= h($i['txt']) ?> — <?= eur($i['preco_anunciado']) ?><?= $i['estado'] !== 'Disponível' ? ' [' . h($i['estado']) . ']' : '' ?></option>
        <?php endforeach; ?>
      </select></label>
    <label>Inquilino *<select name="id_inquilino" required><?= opcoes($inquilinos, null, true, '— escolher —') ?></select></label>
    <label>Check-in *<input type="date" name="data_check_in" id="check_in" required></label>
    <label>Check-out *<input type="date" name="data_check_out" id="check_out" required></label>
    <label>Preço acordado (€/mês)<input type="number" step="0.01" min="0.01" name="preco_acordado" id="preco_acordado" placeholder="vazio = preço anunciado"></label>
    <label>Estado inicial<select name="estado_reserva"><?= opcoes(kv(['Pendente', 'Aceite']), 'Pendente', false) ?></select></label>
    <div class="largo">Custo total estimado: <b id="custo_estimado">—</b>
      <small class="sub">(a sobreposição com outras reservas, contratos ou bloqueios é validada por trigger)</small></div>
    <div class="acoes"><button>Registar reserva</button></div>
  </form>
</div>

<form class="filtros" method="get">
  <label>Estado<select name="estado"><?= opcoes(kv(ESTADOS_RESERVA), $f_estado, true, 'Todos') ?></select></label>
  <label>Imóvel<select name="imovel"><?= opcoes($lista_imoveis, $f_imovel, true, 'Todos') ?></select></label>
  <label>Inquilino<select name="inquilino"><?= opcoes($inquilinos, $f_inquilino, true, 'Todos') ?></select></label>
  <button>Filtrar</button> <a class="botao sec" href="reservas.php">Limpar</a>
</form>

<p class="sub"><?= count($reservas) ?> reserva(s)</p>
<div class="tabela-wrap">
<table>
  <thead><tr><th>#</th><th>Imóvel</th><th>Inquilino</th><th>Pedido</th><th>Check-in</th><th>Check-out</th>
             <th class="num">Preço/mês</th><th class="num">Custo total</th><th>Estado</th><th>Ações</th></tr></thead>
  <tbody>
  <?php foreach ($reservas as $r): ?>
    <tr>
      <td><?= $r['id_reserva'] ?></td>
      <td><a href="imovel.php?id=<?= $r['id_imovel'] ?>"><?= h($r['imovel']) ?></a></td>
      <td><a href="inquilino.php?id=<?= $r['id_inquilino'] ?>"><?= h($r['inquilino']) ?></a></td>
      <td><?= data_pt($r['data_solicitacao']) ?></td>
      <td><?= data_pt($r['data_check_in']) ?></td>
      <td><?= data_pt($r['data_check_out']) ?></td>
      <td class="num"><?= eur($r['preco_acordado']) ?></td>
      <td class="num"><?= eur($r['custo_total']) ?><br><small><?= $r['noites'] ?> dias</small></td>
      <td><?= badge($r['estado_reserva']) ?></td>
      <td class="acoes-linha">
        <?php if ($r['id_contrato']): ?>
          <a href="contrato.php?id=<?= $r['id_contrato'] ?>">Contrato #<?= $r['id_contrato'] ?></a>
        <?php else:
            $botoes = [];
            if ($r['estado_reserva'] === 'Pendente') { $botoes = ['Aceite' => 'Aceitar', 'Rejeitada' => 'Rejeitar', 'Cancelada' => 'Cancelar']; }
            if ($r['estado_reserva'] === 'Aceite')   { $botoes = ['Cancelada' => 'Cancelar']; }
            foreach ($botoes as $estado => $txt): ?>
            <form method="post" class="inline"><?= csrf_campo() ?>
              <input type="hidden" name="acao" value="estado"><input type="hidden" name="id_reserva" value="<?= $r['id_reserva'] ?>">
              <input type="hidden" name="estado" value="<?= $estado ?>"><input type="hidden" name="filtro_estado" value="<?= h($f_estado) ?>">
              <button class="pequeno <?= $estado === 'Aceite' ? '' : 'sec' ?>"><?= $txt ?></button></form>
          <?php endforeach;
            if ($r['estado_reserva'] === 'Aceite'): ?>
            <form method="post" class="inline"><?= csrf_campo() ?>
              <input type="hidden" name="acao" value="contrato"><input type="hidden" name="id_reserva" value="<?= $r['id_reserva'] ?>">
              <button class="pequeno">Criar contrato</button></form>
          <?php endif; ?>
          <a href="crud.php?t=reserva&a=form&k[id_reserva]=<?= $r['id_reserva'] ?>">editar</a>
        <?php endif; ?>
      </td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
