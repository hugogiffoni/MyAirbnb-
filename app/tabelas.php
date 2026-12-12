<?php
/**
 * Índice do CRUD genérico: lista as 14 tabelas com o número de registos.
 */
require_once __DIR__ . '/inc/layout.php';
require_once __DIR__ . '/inc/tabelas.php';

cabecalho('Tabelas (CRUD)', 'tabelas.php');
?>
<p>Acesso direto às operações de criar, consultar, alterar e apagar sobre todas as relações da base de dados.
As regras de negócio (triggers, CHECK, chaves estrangeiras) aplicam-se igualmente aqui.</p>
<div class="cartoes">
<?php foreach (tabelas() as $nome => $t): ?>
  <a class="cartao link" href="crud.php?t=<?= h($nome) ?>">
    <span class="num"><?= (int)valor("SELECT COUNT(*) FROM `$nome`") ?></span>
    <span class="rotulo"><?= h($t['titulo']) ?></span>
    <code><?= h($nome) ?></code>
  </a>
<?php endforeach; ?>
</div>
<?php rodape();
