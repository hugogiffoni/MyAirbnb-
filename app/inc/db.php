<?php
/**
 * Acesso à base de dados com PDO.
 * Todas as consultas usam prepared statements (parâmetros ?), o que
 * impede injeção de SQL.
 */

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $c = require __DIR__ . '/../config.php';
        $dsn = "mysql:host={$c['host']};port={$c['port']};dbname={$c['db']};charset={$c['charset']}";
        $pdo = new PDO($dsn, $c['user'], $c['pass'], [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ]);
        // mesma collation da BD, rotinas e vistas (evita "Illegal mix of collations")
        $pdo->exec("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
    }
    return $pdo;
}

/** Executa uma consulta parametrizada e devolve o statement. */
function q(string $sql, array $params = []): PDOStatement
{
    $st = db()->prepare($sql);
    $st->execute($params);
    return $st;
}

/** Devolve todas as linhas. */
function linhas(string $sql, array $params = []): array
{
    return q($sql, $params)->fetchAll();
}

/** Devolve uma linha (ou null). */
function linha(string $sql, array $params = []): ?array
{
    $r = q($sql, $params)->fetch();
    return $r === false ? null : $r;
}

/** Devolve o primeiro valor da primeira linha. */
function valor(string $sql, array $params = [])
{
    return q($sql, $params)->fetchColumn();
}

/**
 * Chama um procedimento com um parâmetro OUT e devolve esse valor.
 * Ex.: chamar_out('sp_criar_contrato', [5]) -> id do contrato criado
 */
function chamar_out(string $proc, array $params)
{
    $marcas = implode(', ', array_fill(0, count($params), '?'));
    q("CALL $proc($marcas" . ($marcas ? ', ' : '') . "@out)", $params);
    return valor('SELECT @out');
}

/**
 * Converte um erro do MySQL numa mensagem legível em português.
 * Os erros dos triggers (SQLSTATE 45000) já trazem a mensagem certa.
 */
function erro_bd(PDOException $e): string
{
    $codigo = $e->errorInfo[1] ?? 0;
    $msg    = $e->errorInfo[2] ?? $e->getMessage();
    switch ($codigo) {
        case 1644: return $msg;                                   // SIGNAL dos triggers
        case 1062:
            if (preg_match("/for key '(?:\\w+\\.)?(\\w+)'/", $msg, $m)) {
                $campo = str_contains($m[1], 'nif') ? 'NIF' : (str_contains($m[1], 'email') ? 'e-mail'
                       : (str_contains($m[1], 'reserva') ? 'reserva (já tem contrato)' : 'chave'));
                return "Já existe um registo com o mesmo valor de $campo.";
            }
            return 'Registo duplicado.';
        case 1451: case 1217: return 'Não é possível apagar/alterar: existem registos dependentes. '
                        . 'O histórico é preservado, por isso o registo tem de ficar.';
        case 1452: case 1216: return 'Referência inválida: o registo associado não existe.';
        case 3819:
            if (preg_match("/constraint '(\\w+)'/", $msg, $m)) {
                return 'Valor inválido (restrição ' . $m[1] . ' violada). ' . explicar_check($m[1]);
            }
            return 'Valor inválido (restrição CHECK).';
        case 1048: return 'Falta preencher um campo obrigatório.';
        case 1292: case 1366: return 'Formato de valor inválido (verifique datas e números).';
        default:   return "Erro na base de dados ($codigo): $msg";
    }
}

/** Ajuda a explicar as restrições CHECK mais comuns. */
function explicar_check(string $nome): string
{
    $m = [
        'nif'       => 'O NIF tem de ter 9 algarismos.',
        'email'     => 'O e-mail não é válido.',
        'cp'        => 'O código postal tem de ter o formato 0000-000.',
        'datas'     => 'A data de fim tem de ser posterior à data de início.',
        'pedido'    => 'A data do pedido não pode ser posterior ao check-in.',
        'preco'     => 'O preço tem de ser positivo.',
        'valor'     => 'O valor tem de ser positivo.',
    ];
    foreach ($m as $chave => $txt) {
        if (str_ends_with($nome, $chave)) {
            return $txt;
        }
    }
    return '';
}
