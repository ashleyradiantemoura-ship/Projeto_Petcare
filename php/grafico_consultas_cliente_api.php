
<?php

session_start();

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/conexao.php';

/* =========================================================
   VERIFICAÇÃO DE ACESSO DO CLIENTE
========================================================= */

if (
    ($_SESSION['tipo_usuario'] ?? '') !== 'cliente' ||
    (
        empty($_SESSION['cliente_id']) &&
        empty($_SESSION['id_cliente'])
    )
) {
    http_response_code(403);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Acesso não autorizado para esta conta.'
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

$idCliente = (int) (
    $_SESSION['cliente_id'] ??
    $_SESSION['id_cliente']
);

/* =========================================================
   SERVIÇOS DO GRÁFICO
========================================================= */

$servicos = [
    'Consulta',
    'Atendimento de rotina',
    'Vacina',
    'Exame',
    'Retorno'
];

/* =========================================================
   NORMALIZAR NOMES DOS SERVIÇOS
========================================================= */

function normalizarServico($nome)
{
    $nome = mb_strtolower(trim((string) $nome), 'UTF-8');

    $nomes = [
        'consulta' => 'Consulta',
        'consultas' => 'Consulta',
        'atendimento de rotina' => 'Atendimento de rotina',
        'vacina' => 'Vacina',
        'vacinas' => 'Vacina',
        'exame' => 'Exame',
        'exames' => 'Exame',
        'retorno' => 'Retorno',
        'retornos' => 'Retorno'
    ];

    return $nomes[$nome] ?? null;
}

/* =========================================================
   PERÍODO DO GRÁFICO
========================================================= */

$meses = isset($_GET['meses'])
    ? (int) $_GET['meses']
    : 6;

if (!in_array($meses, [6, 12], true)) {
    $meses = 6;
}

try {

    $dataAtual = new DateTime('first day of this month');

    $dataInicio = clone $dataAtual;
    $dataInicio->modify('-' . ($meses - 1) . ' months');

    $dataFim = clone $dataAtual;
    $dataFim->modify('+1 month');

    $inicio = $dataInicio->format('Y-m-d');
    $fim = $dataFim->format('Y-m-d');

    /* =====================================================
       CRIAR OS MESES COM VALOR INICIAL ZERO
    ===================================================== */

    $dados = [];

    $cursor = clone $dataInicio;

    while ($cursor < $dataFim) {

        $chaveMes = $cursor->format('Y-m');

        $dados[$chaveMes] = [
            'mes' => $chaveMes,
            'servicos' => []
        ];

        foreach ($servicos as $servico) {
            $dados[$chaveMes]['servicos'][$servico] = 0;
        }

        $cursor->modify('+1 month');
    }

    /* =====================================================
       CONSULTAR SERVIÇOS DOS PETS DO CLIENTE
    ===================================================== */

    $sql = "
        SELECT
            DATE_FORMAT(c.data_consulta, '%Y-%m') AS mes,
            TRIM(c.tipo_atendimento) AS servico,
            COUNT(*) AS quantidade

        FROM consultas c

        INNER JOIN pets p
            ON p.id_pet = c.id_pet

        WHERE p.id_cliente = :id_cliente
          AND c.data_consulta >= :inicio
          AND c.data_consulta < :fim
          AND c.tipo_atendimento IS NOT NULL
          AND TRIM(c.tipo_atendimento) <> ''

        GROUP BY
            DATE_FORMAT(c.data_consulta, '%Y-%m'),
            TRIM(c.tipo_atendimento)

        ORDER BY mes ASC
    ";

    $stmt = $pdo->prepare($sql);

    $stmt->execute([
        ':id_cliente' => $idCliente,
        ':inicio' => $inicio,
        ':fim' => $fim
    ]);

    $resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

    /* =====================================================
       DISTRIBUIR OS RESULTADOS
    ===================================================== */

    foreach ($resultados as $resultado) {

        $mes = $resultado['mes'];

        $nomeServico = normalizarServico(
            $resultado['servico']
        );

        $quantidade = (int) $resultado['quantidade'];

        if (
            !isset($dados[$mes]) ||
            $nomeServico === null
        ) {
            continue;
        }

        $dados[$mes]['servicos'][$nomeServico] += $quantidade;
    }

    /* =====================================================
       CALCULAR TOTAL GERAL
    ===================================================== */

    $total = 0;

    foreach ($dados as $mes) {

        foreach ($mes['servicos'] as $quantidade) {
            $total += $quantidade;
        }
    }

    /* =====================================================
       RETORNAR JSON
    ===================================================== */

    echo json_encode([
        'sucesso' => true,
        'dados' => array_values($dados),
        'total' => $total
    ], JSON_UNESCAPED_UNICODE);

} catch (PDOException $e) {

    error_log(
        'Erro no gráfico de serviços do cliente: ' .
        $e->getMessage()
    );

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Não foi possível consultar os serviços no banco de dados.'
    ], JSON_UNESCAPED_UNICODE);

} catch (Throwable $e) {

    error_log(
        'Erro ao processar gráfico do cliente: ' .
        $e->getMessage()
    );

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Ocorreu um erro ao processar os dados.'
    ], JSON_UNESCAPED_UNICODE);
}
