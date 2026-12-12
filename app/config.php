<?php
/**
 * MyAirbnb — configuração da ligação à base de dados.
 * Para usar credenciais diferentes sem alterar este ficheiro, crie
 * app/config.local.php com o mesmo formato (está no .gitignore).
 */
$config = [
    'host'    => '127.0.0.1',
    'port'    => 3306,
    'db'      => 'myairbnb',
    'user'    => 'myairbnb_app',   // utilizador criado em sql/06_admin.sql
    'pass'    => 'App#2026',
    'charset' => 'utf8mb4',
];

if (is_file(__DIR__ . '/config.local.php')) {
    $config = array_merge($config, require __DIR__ . '/config.local.php');
}

return $config;
