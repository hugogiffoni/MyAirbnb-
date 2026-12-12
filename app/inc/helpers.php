<?php
/**
 * Funções auxiliares da interface: escape de HTML, mensagens, CSRF,
 * formatação de datas e valores.
 */

session_start();
date_default_timezone_set('Europe/Lisbon');

/** Escapa texto para HTML (evita XSS). */
function h($v): string
{
    return htmlspecialchars((string)($v ?? ''), ENT_QUOTES, 'UTF-8');
}

/** Guarda uma mensagem para mostrar no próximo pedido. */
function flash(string $tipo, string $texto): void
{
    $_SESSION['flash'][] = [$tipo, $texto];
}

function redirecionar(string $url): never
{
    header('Location: ' . $url);
    exit;
}

/** Token CSRF para os formulários POST. */
function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(16));
    }
    return $_SESSION['csrf'];
}

function csrf_campo(): string
{
    return '<input type="hidden" name="csrf" value="' . csrf_token() . '">';
}

function csrf_verificar(): void
{
    if (!hash_equals(csrf_token(), $_POST['csrf'] ?? '')) {
        http_response_code(400);
        exit('Pedido inválido (token CSRF).');
    }
}

function e_post(): bool
{
    return $_SERVER['REQUEST_METHOD'] === 'POST';
}

/** Lê um parâmetro GET/POST; string vazia passa a null. */
function param(string $nome, $omissao = null)
{
    $v = $_POST[$nome] ?? $_GET[$nome] ?? $omissao;
    if (is_string($v)) {
        $v = trim($v);
        return $v === '' ? $omissao : $v;
    }
    return $v;
}

function int_param(string $nome): ?int
{
    $v = param($nome);
    return ($v === null || !ctype_digit((string)$v)) ? null : (int)$v;
}

function eur($v): string
{
    return $v === null ? '—' : number_format((float)$v, 2, ',', ' ') . ' €';
}

function data_pt($d): string
{
    if (!$d) {
        return '—';
    }
    $t = strtotime($d);
    return $t ? date('d/m/Y', $t) : h($d);
}

/** Etiqueta colorida para estados. */
function badge(?string $estado): string
{
    $cores = [
        'Disponível' => 'verde', 'Aceite' => 'verde', 'Em vigor' => 'verde', 'Liquidada' => 'verde',
        'Pendente' => 'amarelo', 'Parcial' => 'amarelo', 'Em manutenção' => 'amarelo',
        'Rejeitada' => 'vermelho', 'Cancelada' => 'vermelho', 'Cancelado' => 'vermelho',
        'Em atraso' => 'vermelho', 'Inativo' => 'cinza', 'Terminado' => 'cinza',
        'Titular' => 'azul', 'Ocupante' => 'cinza',
    ];
    $cor = $cores[$estado] ?? 'cinza';
    return '<span class="badge ' . $cor . '">' . h($estado) . '</span>';
}

/** Gera <option> a partir de um array [valor => texto]. */
function opcoes(array $lista, $selecionado = null, bool $vazio = true, string $txt_vazio = '—'): string
{
    $html = $vazio ? '<option value="">' . h($txt_vazio) . '</option>' : '';
    foreach ($lista as $v => $t) {
        $sel = ((string)$v === (string)$selecionado) ? ' selected' : '';
        $html .= '<option value="' . h($v) . '"' . $sel . '>' . h($t) . '</option>';
    }
    return $html;
}

/** Lista [id => nome] para selects. */
function lista_ids(string $sql): array
{
    $r = [];
    foreach (linhas($sql) as $l) {
        $r[$l['id']] = $l['txt'];
    }
    return $r;
}

const TIPOLOGIAS      = ['T0', 'T1', 'T2', 'T3', 'T4', 'Vivenda'];
const ESTADOS_IMOVEL  = ['Disponível', 'Em manutenção', 'Inativo'];
const ESTADOS_RESERVA = ['Pendente', 'Aceite', 'Rejeitada', 'Cancelada'];
const ESTADOS_CONTRATO = ['Em vigor', 'Terminado', 'Cancelado'];
const METODOS         = ['Transferência', 'MB Way', 'Numerário', 'Cartão'];
const MOTIVOS         = ['Manutenção', 'Uso do proprietário', 'Outro'];
const TIPOS_OBRIGACAO = ['Renda', 'Caução', 'Outro'];

/** Converte uma lista simples em [valor => valor]. */
function kv(array $a): array
{
    return array_combine($a, $a);
}
