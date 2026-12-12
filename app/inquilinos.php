<?php
/**
 * Inquilinos e proprietários: listagem com extrato de conta resumido.
 * (criar/editar/apagar através do CRUD genérico)
 */
require_once __DIR__ . '/inc/layout.php';

$pesquisa = param('q');
$p = [];
$w = '';
if ($pesquisa) {
    $w = ' WHERE q.nome LIKE ? OR q.nif LIKE ? OR q.email LIKE ?';
    $p = array_fill(0, 3, '%' . $pesquisa . '%');
}
$inquilinos = linhas('SELECT q.*, e.total_devido, e.total_pago, e.total_em_atraso, e.saldo,
                             (SELECT COUNT(*) FROM contrato_inquilino ci WHERE ci.id_inquilino = q.id_inquilino) AS num_contratos,
                             (SELECT COUNT(*) FROM reserva r WHERE r.id_inquilino = q.id_inquilino) AS num_reservas
                        FROM inquilino q JOIN v_extrato_inquilino e ON e.id_inquilino = q.id_inquilino' . $w
                   . ' ORDER BY q.nome', $p);
$proprietarios = linhas('SELECT p.*, COUNT(i.id_imovel) AS num_imoveis
                           FROM proprietario p LEFT JOIN imovel i ON i.id_proprietario = p.id_proprietario
                          GROUP BY p.id_proprietario ORDER BY p.nome');

cabecalho('Inquilinos e proprietários', 'inquilinos.php');
?>
<form class="filtros" method="get">
  <input type="search" name="q" value="<?= h($pesquisa) ?>" placeholder="Nome, NIF ou e-mail">
  <button>Pesquisar</button>
  <a class="botao" href="crud.php?t=inquilino&a=form">+ Novo inquilino</a>
  <a class="botao sec" href="crud.php?t=proprietario&a=form">+ Novo proprietário</a>
</form>

<h2>Inquilinos</h2>
<div class="tabela-wrap">
<table>
  <thead><tr><th>Nome</th><th>NIF</th><th>Contacto</th><th>Registo</th><th>Reservas</th><th>Contratos</th>
             <th class="num">Total pago</th><th class="num">Em atraso</th><th></th></tr></thead>
  <tbody>
  <?php foreach ($inquilinos as $q): ?>
    <tr>
      <td><a href="inquilino.php?id=<?= $q['id_inquilino'] ?>"><?= h($q['nome']) ?></a></td>
      <td><?= h($q['nif']) ?></td>
      <td><?= h($q['email']) ?><br><small><?= h($q['telefone']) ?></small></td>
      <td><?= data_pt($q['data_registo']) ?></td>
      <td><?= $q['num_reservas'] ?></td>
      <td><?= $q['num_contratos'] ?></td>
      <td class="num"><?= eur($q['total_pago']) ?></td>
      <td class="num"><?= $q['total_em_atraso'] > 0 ? '<b class="perigo">' . eur($q['total_em_atraso']) . '</b>' : '—' ?></td>
      <td><a href="crud.php?t=inquilino&a=form&k[id_inquilino]=<?= $q['id_inquilino'] ?>">editar</a></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>

<h2>Proprietários</h2>
<div class="tabela-wrap">
<table>
  <thead><tr><th>Nome</th><th>NIF</th><th>Contacto</th><th>Registo</th><th>Imóveis</th><th></th></tr></thead>
  <tbody>
  <?php foreach ($proprietarios as $pr): ?>
    <tr>
      <td><?= h($pr['nome']) ?></td><td><?= h($pr['nif']) ?></td>
      <td><?= h($pr['email']) ?><br><small><?= h($pr['telefone']) ?></small></td>
      <td><?= data_pt($pr['data_registo']) ?></td>
      <td><a href="imoveis.php?proprietario=<?= $pr['id_proprietario'] ?>"><?= $pr['num_imoveis'] ?></a></td>
      <td><a href="crud.php?t=proprietario&a=form&k[id_proprietario]=<?= $pr['id_proprietario'] ?>">editar</a></td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
