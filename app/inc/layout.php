<?php
/**
 * Cabeçalho e rodapé comuns a todas as páginas.
 */
require_once __DIR__ . '/helpers.php';
require_once __DIR__ . '/db.php';

function cabecalho(string $titulo, string $ativo = ''): void
{
    $menu = [
        'index.php'        => 'Início',
        'imoveis.php'      => 'Imóveis',
        'reservas.php'     => 'Reservas',
        'contratos.php'    => 'Contratos',
        'pagamentos.php'   => 'Pagamentos',
        'inquilinos.php'   => 'Inquilinos',
        'estatisticas.php' => 'Estatísticas',
        'tabelas.php'      => 'Tabelas (CRUD)',
    ];
    ?>
<!DOCTYPE html>
<html lang="pt">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?= h($titulo) ?> · MyAirbnb</title>
  <link rel="stylesheet" href="css/estilo.css">
</head>
<body>
<header class="topo">
  <a class="logo" href="index.php">My<b>Airbnb</b></a>
  <nav>
    <?php foreach ($menu as $url => $txt): ?>
      <a href="<?= $url ?>" class="<?= $ativo === $url ? 'ativo' : '' ?>"><?= h($txt) ?></a>
    <?php endforeach; ?>
  </nav>
</header>
<main>
  <h1><?= h($titulo) ?></h1>
  <?php foreach ($_SESSION['flash'] ?? [] as [$tipo, $txt]): ?>
    <div class="msg <?= h($tipo) ?>"><?= h($txt) ?></div>
  <?php endforeach; unset($_SESSION['flash']); ?>
<?php
}

function rodape(): void
{
    ?>
</main>
<footer>MyAirbnb · Bases de Dados (LESTI, ISE-UAlg) · Hugo Santos n.º 91340 · MySQL + PHP</footer>
<script src="js/app.js"></script>
</body>
</html>
<?php
}

/** Página de erro quando a ligação à BD falha. */
set_exception_handler(function (Throwable $e) {
    http_response_code(500);
    echo '<!DOCTYPE html><meta charset="utf-8"><link rel="stylesheet" href="css/estilo.css"><main>';
    echo '<h1>Erro</h1><div class="msg erro">';
    echo $e instanceof PDOException ? h(erro_bd($e)) : h($e->getMessage());
    echo '</div><p>Verifique se o MySQL está a correr e as credenciais em <code>app/config.php</code>.</p></main>';
});
