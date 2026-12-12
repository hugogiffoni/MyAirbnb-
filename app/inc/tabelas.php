<?php
/**
 * Metadados das 14 tabelas para o CRUD genérico (tabelas.php / crud.php).
 * Os nomes de tabelas e colunas vêm SEMPRE desta lista (nunca do
 * utilizador), e os valores seguem como parâmetros, por isso o SQL
 * construído dinamicamente é seguro.
 *
 * Tipos de campo: id (auto-increment), text, email, tel, num, date,
 * enum (opcoes), fk (ref = SQL que devolve id/txt), textarea.
 */

const FK_PROPRIETARIO = "SELECT id_proprietario AS id, CONCAT(nome, ' (', nif, ')') AS txt FROM proprietario ORDER BY nome";
const FK_INQUILINO    = "SELECT id_inquilino AS id, CONCAT(nome, ' (', nif, ')') AS txt FROM inquilino ORDER BY nome";
const FK_IMOVEL       = "SELECT id_imovel AS id, CONCAT('#', id_imovel, ' ', titulo) AS txt FROM imovel ORDER BY id_imovel";
const FK_COMODIDADE   = "SELECT id_comodidade AS id, designacao AS txt FROM comodidade ORDER BY designacao";
const FK_RESERVA      = "SELECT r.id_reserva AS id, CONCAT('#', r.id_reserva, ' ', i.titulo, ' — ', q.nome, ' (', r.estado_reserva, ')') AS txt
                           FROM reserva r JOIN imovel i ON i.id_imovel = r.id_imovel JOIN inquilino q ON q.id_inquilino = r.id_inquilino
                          ORDER BY r.id_reserva";
const FK_CONTRATO     = "SELECT id_contrato AS id, CONCAT('Contrato #', id_contrato, ' — ', imovel, ' — ', COALESCE(titular, '?')) AS txt
                           FROM v_contratos ORDER BY id_contrato";
const FK_OBRIGACAO    = "SELECT id_obrigacao AS id, CONCAT('#', id_obrigacao, ' C', id_contrato, ' ', tipo, ' ', DATE_FORMAT(data_vencimento, '%d/%m/%Y'), ' (', valor_devido, ' €)') AS txt
                           FROM obrigacao ORDER BY id_contrato, data_vencimento";
const FK_PAGAMENTO    = "SELECT p.id_pagamento AS id, CONCAT('#', p.id_pagamento, ' ', q.nome, ' ', DATE_FORMAT(p.data_pagamento, '%d/%m/%Y'), ' (', p.valor, ' €)') AS txt
                           FROM pagamento p JOIN inquilino q ON q.id_inquilino = p.id_inquilino ORDER BY p.id_pagamento DESC";

function tabelas(): array
{
    return [
        'proprietario' => [
            'titulo' => 'Proprietários', 'pk' => ['id_proprietario'], 'ordem' => 'nome',
            'campos' => [
                'id_proprietario' => ['ID', 'id'],
                'nif'             => ['NIF', 'text', 'req' => true, 'pattern' => '[0-9]{9}', 'max' => 9],
                'nome'            => ['Nome', 'text', 'req' => true, 'max' => 100],
                'email'           => ['E-mail', 'email', 'req' => true, 'max' => 120],
                'telefone'        => ['Telefone', 'tel', 'max' => 20],
                'data_registo'    => ['Data de registo', 'date', 'req' => true, 'hoje' => true],
            ],
        ],
        'inquilino' => [
            'titulo' => 'Inquilinos', 'pk' => ['id_inquilino'], 'ordem' => 'nome',
            'campos' => [
                'id_inquilino' => ['ID', 'id'],
                'nif'          => ['NIF', 'text', 'req' => true, 'pattern' => '[0-9]{9}', 'max' => 9],
                'nome'         => ['Nome', 'text', 'req' => true, 'max' => 100],
                'email'        => ['E-mail', 'email', 'req' => true, 'max' => 120],
                'telefone'     => ['Telefone', 'tel', 'max' => 20],
                'data_registo' => ['Data de registo', 'date', 'req' => true, 'hoje' => true],
            ],
        ],
        'imovel' => [
            'titulo' => 'Imóveis', 'pk' => ['id_imovel'], 'ordem' => 'id_imovel',
            'campos' => [
                'id_imovel'       => ['ID', 'id'],
                'id_proprietario' => ['Proprietário', 'fk', 'req' => true, 'ref' => FK_PROPRIETARIO],
                'titulo'          => ['Título', 'text', 'req' => true, 'max' => 120],
                'morada'          => ['Morada', 'text', 'req' => true, 'max' => 200],
                'codigo_postal'   => ['Código postal', 'text', 'req' => true, 'pattern' => '[0-9]{4}-[0-9]{3}', 'max' => 8],
                'localidade'      => ['Localidade', 'text', 'req' => true, 'max' => 80],
                'tipologia'       => ['Tipologia', 'enum', 'req' => true, 'opcoes' => TIPOLOGIAS],
                'preco_anunciado' => ['Preço anunciado (€/mês)', 'num', 'req' => true],
                'estado'          => ['Estado', 'enum', 'req' => true, 'opcoes' => ESTADOS_IMOVEL],
            ],
        ],
        'historico_preco' => [
            'titulo' => 'Histórico de preços', 'pk' => ['id_historico'], 'ordem' => 'id_imovel, data_inicio',
            'nota' => 'Preenchido automaticamente por trigger sempre que o preço de um imóvel muda.',
            'campos' => [
                'id_historico'    => ['ID', 'id'],
                'id_imovel'       => ['Imóvel', 'fk', 'req' => true, 'ref' => FK_IMOVEL],
                'preco_anunciado' => ['Preço (€)', 'num', 'req' => true],
                'data_inicio'     => ['Início', 'date', 'req' => true],
                'data_fim'        => ['Fim', 'date'],
            ],
        ],
        'comodidade' => [
            'titulo' => 'Comodidades', 'pk' => ['id_comodidade'], 'ordem' => 'designacao',
            'campos' => [
                'id_comodidade' => ['ID', 'id'],
                'designacao'    => ['Designação', 'text', 'req' => true, 'max' => 60],
                'descricao'     => ['Descrição', 'text', 'max' => 255],
            ],
        ],
        'imovel_comodidade' => [
            'titulo' => 'Comodidades por imóvel', 'pk' => ['id_imovel', 'id_comodidade'], 'ordem' => 'id_imovel, id_comodidade',
            'campos' => [
                'id_imovel'     => ['Imóvel', 'fk', 'req' => true, 'ref' => FK_IMOVEL],
                'id_comodidade' => ['Comodidade', 'fk', 'req' => true, 'ref' => FK_COMODIDADE],
            ],
        ],
        'bloqueio_disponibilidade' => [
            'titulo' => 'Bloqueios de disponibilidade', 'pk' => ['id_bloqueio'], 'ordem' => 'data_inicio DESC',
            'campos' => [
                'id_bloqueio' => ['ID', 'id'],
                'id_imovel'   => ['Imóvel', 'fk', 'req' => true, 'ref' => FK_IMOVEL],
                'data_inicio' => ['Início', 'date', 'req' => true],
                'data_fim'    => ['Fim', 'date', 'req' => true],
                'motivo'      => ['Motivo', 'enum', 'req' => true, 'opcoes' => MOTIVOS],
                'observacoes' => ['Observações', 'text', 'max' => 255],
            ],
        ],
        'reserva' => [
            'titulo' => 'Reservas', 'pk' => ['id_reserva'], 'ordem' => 'id_reserva DESC',
            'campos' => [
                'id_reserva'       => ['ID', 'id'],
                'id_imovel'        => ['Imóvel', 'fk', 'req' => true, 'ref' => FK_IMOVEL],
                'id_inquilino'     => ['Inquilino', 'fk', 'req' => true, 'ref' => FK_INQUILINO],
                'data_solicitacao' => ['Pedido em', 'date', 'req' => true, 'hoje' => true],
                'data_check_in'    => ['Check-in', 'date', 'req' => true],
                'data_check_out'   => ['Check-out', 'date', 'req' => true],
                'preco_acordado'   => ['Preço acordado (€/mês)', 'num'],
                'estado_reserva'   => ['Estado', 'enum', 'req' => true, 'opcoes' => ESTADOS_RESERVA],
            ],
        ],
        'contrato' => [
            'titulo' => 'Contratos', 'pk' => ['id_contrato'], 'ordem' => 'id_contrato DESC',
            'nota' => 'Para criar contratos com titular e obrigações automáticas use a página Reservas.',
            'campos' => [
                'id_contrato'     => ['ID', 'id'],
                'id_reserva'      => ['Reserva de origem', 'fk', 'req' => true, 'ref' => FK_RESERVA],
                'data_inicio'     => ['Início', 'date', 'req' => true],
                'data_fim'        => ['Fim (período inicial)', 'date', 'req' => true],
                'valor_acordado'  => ['Valor acordado (€/mês)', 'num', 'req' => true],
                'estado_contrato' => ['Estado', 'enum', 'req' => true, 'opcoes' => ESTADOS_CONTRATO],
            ],
        ],
        'renovacao_contrato' => [
            'titulo' => 'Renovações de contrato', 'pk' => ['id_contrato', 'num_renovacao'], 'ordem' => 'id_contrato, num_renovacao',
            'nota' => 'Entidade fraca: identificada pelo contrato e pelo número da renovação.',
            'campos' => [
                'id_contrato'    => ['Contrato', 'fk', 'req' => true, 'ref' => FK_CONTRATO],
                'num_renovacao'  => ['N.º renovação', 'num', 'req' => true, 'step' => 1],
                'data_inicio'    => ['Início', 'date', 'req' => true],
                'data_fim'       => ['Fim', 'date', 'req' => true],
                'valor_acordado' => ['Valor acordado (€/mês)', 'num', 'req' => true],
            ],
        ],
        'contrato_inquilino' => [
            'titulo' => 'Intervenientes dos contratos', 'pk' => ['id_contrato', 'id_inquilino'], 'ordem' => 'id_contrato, papel DESC',
            'campos' => [
                'id_contrato'  => ['Contrato', 'fk', 'req' => true, 'ref' => FK_CONTRATO],
                'id_inquilino' => ['Inquilino', 'fk', 'req' => true, 'ref' => FK_INQUILINO],
                'papel'        => ['Papel', 'enum', 'req' => true, 'opcoes' => ['Titular', 'Ocupante']],
            ],
        ],
        'obrigacao' => [
            'titulo' => 'Obrigações', 'pk' => ['id_obrigacao'], 'ordem' => 'id_contrato, data_vencimento',
            'campos' => [
                'id_obrigacao'    => ['ID', 'id'],
                'id_contrato'     => ['Contrato', 'fk', 'req' => true, 'ref' => FK_CONTRATO],
                'tipo'            => ['Tipo', 'enum', 'req' => true, 'opcoes' => TIPOS_OBRIGACAO],
                'data_vencimento' => ['Vencimento', 'date', 'req' => true],
                'valor_devido'    => ['Valor devido (€)', 'num', 'req' => true],
            ],
        ],
        'pagamento' => [
            'titulo' => 'Pagamentos', 'pk' => ['id_pagamento'], 'ordem' => 'id_pagamento DESC',
            'campos' => [
                'id_pagamento'   => ['ID', 'id'],
                'id_inquilino'   => ['Inquilino', 'fk', 'req' => true, 'ref' => FK_INQUILINO],
                'data_pagamento' => ['Data', 'date', 'req' => true, 'hoje' => true],
                'valor'          => ['Valor (€)', 'num', 'req' => true],
                'metodo'         => ['Método', 'enum', 'req' => true, 'opcoes' => METODOS],
            ],
        ],
        'imputacao_pagamento' => [
            'titulo' => 'Imputações de pagamentos', 'pk' => ['id_pagamento', 'id_obrigacao'], 'ordem' => 'id_pagamento DESC',
            'campos' => [
                'id_pagamento'   => ['Pagamento', 'fk', 'req' => true, 'ref' => FK_PAGAMENTO],
                'id_obrigacao'   => ['Obrigação', 'fk', 'req' => true, 'ref' => FK_OBRIGACAO],
                'valor_imputado' => ['Valor imputado (€)', 'num', 'req' => true],
            ],
        ],
    ];
}

/** Devolve os metadados de uma tabela ou termina com erro 404. */
function tabela_ou_404(?string $nome): array
{
    $t = tabelas();
    if (!$nome || !isset($t[$nome])) {
        http_response_code(404);
        exit('Tabela desconhecida.');
    }
    return $t[$nome];
}
