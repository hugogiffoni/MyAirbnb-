<?php
/**
 * Página inicial: acesso aos módulos da aplicação.
 */
require_once __DIR__ . '/inc/layout.php';

$modulos = [
    'imoveis.php'      => ['Imóveis', 'Pesquisa com filtros, comodidades, bloqueios e histórico de preços'],
    'reservas.php'     => ['Reservas', 'Registo de reservas, estados e conversão em contrato'],
    'contratos.php'    => ['Contratos', 'Contratos em vigor e terminados, intervenientes, renovações e obrigações'],
    'pagamentos.php'   => ['Pagamentos', 'Registo de pagamentos e distribuição pelas obrigações'],
    'inquilinos.php'   => ['Inquilinos e proprietários', 'Dados pessoais e extrato de conta'],
    'estatisticas.php' => ['Estatísticas', 'Imóveis por tipologia, contratos, faturação e ocupação'],
    'tabelas.php'      => ['Tabelas (CRUD)', 'Criar, consultar, alterar e apagar em todas as tabelas'],
];

cabecalho('MyAirbnb — Gestão de imóveis para arrendamento', 'index.php');
?>
<div class="cartoes">
<?php foreach ($modulos as $url => [$titulo, $txt]): ?>
  <a class="cartao link" href="<?= $url ?>"><b><?= h($titulo) ?></b><span class="rotulo"><?= h($txt) ?></span></a>
<?php endforeach; ?>
</div>
<?php rodape();
