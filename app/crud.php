<?php
/**
 * CRUD genérico para qualquer tabela descrita em inc/tabelas.php.
 *   crud.php?t=TABELA                 -> listagem (com pesquisa)
 *   crud.php?t=TABELA&a=form          -> novo registo
 *   crud.php?t=TABELA&a=form&k[..]=.. -> editar registo (chave primária em k[])
 *   POST a=guardar | a=apagar
 */
require_once __DIR__ . '/inc/layout.php';
require_once __DIR__ . '/inc/tabelas.php';

$nome  = param('t');
$meta  = tabela_ou_404($nome);
$acao  = param('a', 'listar');
$pk    = $meta['pk'];
$campos = $meta['campos'];
$url   = 'crud.php?t=' . urlencode($nome);

/** Lê os valores da chave primária a partir de k[...] */
function ler_chave(array $pk): ?array
{
    $k = $_POST['k'] ?? $_GET['k'] ?? null;
    if (!is_array($k)) {
        return null;
    }
    $r = [];
    foreach ($pk as $c) {
        if (!isset($k[$c]) || $k[$c] === '') {
            return null;
        }
        $r[$c] = $k[$c];
    }
    return $r;
}

function where_chave(array $chave): array
{
    $partes = [];
    foreach (array_keys($chave) as $c) {
        $partes[] = "`$c` = ?";
    }
    return [implode(' AND ', $partes), array_values($chave)];
}

function link_chave(array $linha, array $pk): string
{
    $q = [];
    foreach ($pk as $c) {
        $q[] = 'k[' . urlencode($c) . ']=' . urlencode((string)$linha[$c]);
    }
    return implode('&', $q);
}

// Opções das chaves estrangeiras (id => texto)
$fk_opcoes = [];
foreach ($campos as $c => $def) {
    if ($def[1] === 'fk') {
        $fk_opcoes[$c] = lista_ids($def['ref']);
    }
}

/* ------------------------------------------------------------------ */
/* POST: guardar ou apagar                                             */
/* ------------------------------------------------------------------ */
if (e_post()) {
    csrf_verificar();
    $chave = ler_chave($pk);
    try {
        if ($acao === 'apagar' && $chave) {
            [$w, $p] = where_chave($chave);
            q("DELETE FROM `$nome` WHERE $w", $p);
            flash('ok', 'Registo apagado.');
            redirecionar($url);
        }

        if ($acao === 'guardar') {
            $valores = [];
            foreach ($campos as $c => $def) {
                if ($def[1] === 'id') {
                    continue;                       // auto-increment
                }
                $v = $_POST['f'][$c] ?? '';
                $v = is_string($v) ? trim($v) : $v;
                $valores[$c] = ($v === '') ? null : $v;
            }
            if ($chave) {                           // UPDATE
                $sets = implode(', ', array_map(fn($c) => "`$c` = ?", array_keys($valores)));
                [$w, $p] = where_chave($chave);
                q("UPDATE `$nome` SET $sets WHERE $w", array_merge(array_values($valores), $p));
                flash('ok', 'Registo atualizado.');
            } else {                                // INSERT
                $cols = implode(', ', array_map(fn($c) => "`$c`", array_keys($valores)));
                $marc = implode(', ', array_fill(0, count($valores), '?'));
                q("INSERT INTO `$nome` ($cols) VALUES ($marc)", array_values($valores));
                flash('ok', 'Registo criado.');
            }
            redirecionar($url);
        }
    } catch (PDOException $e) {
        flash('erro', erro_bd($e));
        // volta ao formulário mantendo os dados escritos
        $_SESSION['form_antigo'] = $_POST['f'] ?? null;
        redirecionar($url . ($acao === 'guardar' ? '&a=form' . ($chave ? '&' . link_chave($chave, $pk) : '') : ''));
    }
}

/* ------------------------------------------------------------------ */
/* Formulário (novo / editar)                                          */
/* ------------------------------------------------------------------ */
if ($acao === 'form') {
    $chave = ler_chave($pk);
    $reg = [];
    if ($chave) {
        [$w, $p] = where_chave($chave);
        $reg = linha("SELECT * FROM `$nome` WHERE $w", $p) ?? [];
        if (!$reg) {
            flash('erro', 'Registo não encontrado.');
            redirecionar($url);
        }
    }
    if (!empty($_SESSION['form_antigo'])) {
        $reg = array_merge($reg, $_SESSION['form_antigo']);
    }
    unset($_SESSION['form_antigo']);

    cabecalho(($chave ? 'Editar' : 'Novo') . ' — ' . $meta['titulo'], 'tabelas.php');
    ?>
    <p><a href="<?= h($url) ?>">← voltar à listagem</a></p>
    <form method="post" action="<?= h($url) ?>&a=guardar" class="form">
      <?= csrf_campo() ?>
      <?php if ($chave): foreach ($chave as $c => $v): ?>
        <input type="hidden" name="k[<?= h($c) ?>]" value="<?= h($v) ?>">
      <?php endforeach; endif; ?>
      <?php foreach ($campos as $c => $def):
          [$rotulo, $tipo] = $def;
          $v   = $reg[$c] ?? (!empty($def['hoje']) && !$chave ? date('Y-m-d') : '');
          $req = !empty($def['req']) ? 'required' : '';
          if ($tipo === 'id') {
              if ($chave) {
                  echo '<label>' . h($rotulo) . '<input value="' . h($v) . '" disabled></label>';
              }
              continue;
          }
          ?>
        <label><?= h($rotulo) ?><?= $req ? ' *' : '' ?>
        <?php if ($tipo === 'enum'): ?>
          <select name="f[<?= h($c) ?>]" <?= $req ?>><?= opcoes(kv($def['opcoes']), $v, !$req) ?></select>
        <?php elseif ($tipo === 'fk'): ?>
          <select name="f[<?= h($c) ?>]" <?= $req ?>><?= opcoes($fk_opcoes[$c], $v, true, '— escolher —') ?></select>
        <?php else:
            $html_tipo = ['text' => 'text', 'email' => 'email', 'tel' => 'tel', 'num' => 'number', 'date' => 'date'][$tipo] ?? 'text';
            $extra = '';
            if ($tipo === 'num') { $extra .= ' step="' . ($def['step'] ?? '0.01') . '" min="0"'; }
            if (!empty($def['pattern'])) { $extra .= ' pattern="' . h($def['pattern']) . '"'; }
            if (!empty($def['max'])) { $extra .= ' maxlength="' . (int)$def['max'] . '"'; }
            ?>
          <input type="<?= $html_tipo ?>" name="f[<?= h($c) ?>]" value="<?= h($v) ?>" <?= $req ?><?= $extra ?>>
        <?php endif; ?>
        </label>
      <?php endforeach; ?>
      <div class="acoes"><button type="submit">Guardar</button></div>
    </form>
    <?php
    rodape();
    exit;
}

/* ------------------------------------------------------------------ */
/* Listagem com pesquisa                                               */
/* ------------------------------------------------------------------ */
$pesquisa = param('q');
$sql = "SELECT * FROM `$nome`";
$params = [];
if ($pesquisa) {
    $cols = array_keys($campos);
    $sql .= ' WHERE CONCAT_WS(\' \', ' . implode(', ', array_map(fn($c) => "`$c`", $cols)) . ') LIKE ?';
    $params[] = '%' . $pesquisa . '%';
}
$sql .= ' ORDER BY ' . $meta['ordem'];
$registos = linhas($sql, $params);

cabecalho($meta['titulo'], 'tabelas.php');
?>
<p><a href="tabelas.php">← todas as tabelas</a> · tabela <code><?= h($nome) ?></code>
<?php if (!empty($meta['nota'])): ?><br><small><?= h($meta['nota']) ?></small><?php endif; ?></p>
<form class="filtros" method="get">
  <input type="hidden" name="t" value="<?= h($nome) ?>">
  <input type="search" name="q" value="<?= h($pesquisa) ?>" placeholder="Pesquisar...">
  <button>Pesquisar</button>
  <a class="botao" href="<?= h($url) ?>&a=form">+ Novo registo</a>
</form>
<p class="sub"><?= count($registos) ?> registo(s)</p>
<div class="tabela-wrap">
<table>
  <thead><tr>
    <?php foreach ($campos as $c => $def): ?><th><?= h($def[0]) ?></th><?php endforeach; ?>
    <th></th>
  </tr></thead>
  <tbody>
  <?php foreach ($registos as $r): ?>
    <tr>
      <?php foreach ($campos as $c => $def):
          $v = $r[$c];
          if ($def[1] === 'fk')       { $txt = h($fk_opcoes[$c][$v] ?? $v); }
          elseif ($def[1] === 'date') { $txt = data_pt($v); }
          elseif ($def[1] === 'enum') { $txt = badge($v); }
          elseif ($def[1] === 'num' && empty($def['step'])) { $txt = eur($v); }
          else                        { $txt = h($v); }
          ?>
        <td><?= $txt ?></td>
      <?php endforeach; ?>
      <td class="acoes-linha">
        <a href="<?= h($url) ?>&a=form&<?= link_chave($r, $pk) ?>">Editar</a>
        <form method="post" action="<?= h($url) ?>&a=apagar" class="inline" data-confirmar="Apagar este registo?">
          <?= csrf_campo() ?>
          <?php foreach ($pk as $c): ?><input type="hidden" name="k[<?= h($c) ?>]" value="<?= h($r[$c]) ?>"><?php endforeach; ?>
          <button class="link perigo">Apagar</button>
        </form>
      </td>
    </tr>
  <?php endforeach; ?>
  </tbody>
</table>
</div>
<?php rodape();
