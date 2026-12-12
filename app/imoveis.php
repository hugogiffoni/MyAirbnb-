<?php
/**
 * Imóveis: pesquisa com filtros (tipologia, preço, comodidades,
 * proprietário, inquilino, localidade, estado, disponível hoje).
 */
require_once __DIR__ . '/inc/layout.php';

$f = [
    'tipologia'    => param('tipologia'),
    'preco_min'    => param('preco_min'),
    'preco_max'    => param('preco_max'),
    'proprietario' => int_param('proprietario'),
    'inquilino'    => int_param('inquilino'),
    'localidade'   => param('localidade'),
    'estado'       => param('estado'),
    'disponivel'   => param('disponivel'),
    'comodidades'  => array_filter(array_map('intval', (array)($_GET['comodidades'] ?? []))),
];

$where = [];
$p = [];
if ($f['tipologia'])    { $where[] = 'i.tipologia = ?';         $p[] = $f['tipologia']; }
if ($f['preco_min'])    { $where[] = 'i.preco_anunciado >= ?';  $p[] = $f['preco_min']; }
if ($f['preco_max'])    { $where[] = 'i.preco_anunciado <= ?';  $p[] = $f['preco_max']; }
if ($f['proprietario']) { $where[] = 'i.id_proprietario = ?';   $p[] = $f['proprietario']; }
if ($f['localidade'])   { $where[] = 'i.localidade = ?';        $p[] = $f['localidade']; }
if ($f['estado'])       { $where[] = 'i.estado = ?';            $p[] = $f['estado']; }
if ($f['disponivel'])   { $where[] = "i.estado = 'Disponível' AND NOT i.ocupado_hoje AND NOT i.bloqueado_hoje"; }
if ($f['inquilino']) {
    // imóveis onde o inquilino teve (ou tem) contrato
    $where[] = 'i.id_imovel IN (SELECT r.id_imovel FROM reserva r
                                  JOIN contrato c ON c.id_reserva = r.id_reserva
                                  JOIN contrato_inquilino ci ON ci.id_contrato = c.id_contrato
                                 WHERE ci.id_inquilino = ?)';
    $p[] = $f['inquilino'];
}
foreach ($f['comodidades'] as $idc) {
    // o imóvel tem de ter TODAS as comodidades escolhidas
    $where[] = 'EXISTS (SELECT 1 FROM imovel_comodidade ic WHERE ic.id_imovel = i.id_imovel AND ic.id_comodidade = ?)';
    $p[] = $idc;
}

$sql = 'SELECT i.* FROM v_imoveis i' . ($where ? ' WHERE ' . implode(' AND ', $where) : '') . ' ORDER BY i.id_imovel';
$imoveis = linhas($sql, $p);

$proprietarios = lista_ids('SELECT id_proprietario AS id, nome AS txt FROM proprietario ORDER BY nome');
$inquilinos    = lista_ids('SELECT id_inquilino AS id, nome AS txt FROM inquilino ORDER BY nome');
$localidades   = kv(array_column(linhas('SELECT DISTINCT localidade FROM imovel ORDER BY localidade'), 'localidade'));
$comodidades   = lista_ids('SELECT id_comodidade AS id, designacao AS txt FROM comodidade ORDER BY designacao');

cabecalho('Imóveis', 'imoveis.php');
?>
<form class="filtros" method="get">
  <label>Tipologia<select name="tipologia"><?= opcoes(kv(TIPOLOGIAS), $f['tipologia'], true, 'Todas') ?></select></label>
  <label>Preço mín. (€)<input type="number" name="preco_min" value="<?= h($f['preco_min']) ?>" min="0" step="50" style="width:110px"></label>
  <label>Preço máx. (€)<input type="number" name="preco_max" value="<?= h($f['preco_max']) ?>" min="0" step="50" style="width:110px"></label>
  <label>Localidade<select name="localidade"><?= opcoes($localidades, $f['localidade'], true, 'Todas') ?></select></label>
  <label>Proprietário<select name="proprietario"><?= opcoes($proprietarios, $f['proprietario'], true, 'Todos') ?></select></label>
  <label>Inquilino (histórico)<select name="inquilino"><?= opcoes($inquilinos, $f['inquilino'], true, 'Todos') ?></select></label>
  <label>Estado<select name="estado"><?= opcoes(kv(ESTADOS_IMOVEL), $f['estado'], true, 'Todos') ?></select></label>
  <label><span><input type="checkbox" name="disponivel" value="1" <?= $f['disponivel'] ? 'checked' : '' ?>> Livre hoje</span></label>
  <div style="flex-basis:100%"></div>
  <div class="chips">
    <?php foreach ($comodidades as $id => $nome): ?>
      <label><input type="checkbox" name="comodidades[]" value="<?= $id ?>" <?= in_array($id, $f['comodidades']) ? 'checked' : '' ?>> <?= h($nome) ?></label>
    <?php endforeach; ?>
  </div>
  <div style="flex-basis:100%"></div>
  <button>Filtrar</button>
  <a class="botao sec" href="imoveis.php">Limpar</a>
  <a class="botao" href="crud.php?t=imovel&a=form">+ Novo imóvel</a>
</form>

<p class="sub"><?= count($imoveis) ?> imóvel(is) encontrado(s)</p>
<div class="tabela-wrap">
<table>
  <thead><tr><th>#</th><th>Título</th><th>Localidade</th><th>Tipologia</th><th class="num">Preço/mês</th>
             <th>Proprietário</th><th>Comodidades</th><th>Estado</th><th>Hoje</th></tr></thead>
  <tbody>
  <?php foreach ($imoveis as $i): ?>
    <tr>
      <td><?= $i['id_imovel'] ?></td>
      <td><a href="imovel.php?id=<?= $i['id_imovel'] ?>"><?= h($i['titulo']) ?></a></td>
      <td><?= h($i['localidade']) ?></td>
      <td><?= h($i['tipologia']) ?></td>
      <td class="num"><?= eur($i['preco_anunciado']) ?></td>
      <td><?= h($i['proprietario']) ?></td>
      <td><small><?= h($i['comodidades']) ?></small></td>
      <td><?= badge($i['estado']) ?></td>
      <td><?= $i['ocupado_hoje'] ? badge('Ocupado') : ($i['bloqueado_hoje'] ? '<span class="badge amarelo">Bloqueado</span>' : '<span class="badge verde">Livre</span>') ?></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
