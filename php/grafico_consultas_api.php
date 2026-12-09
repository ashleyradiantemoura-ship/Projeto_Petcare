
<?php

session_start();

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/conexao.php';

/* ==========================================================
   VERIFICAÇÃO DE ACESSO
========================================================== */

if (
    empty($_SESSION['funcionario_id']) &&
    empty($_SESSION['id_funcionario'])
) {
    http_response_code(401);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Acesso não autorizado.'
    ]);

    exit;
}

if (($_SESSION['tipo_usuario'] ?? '') !== 'funcionario') {
    http_response_code(403);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Acesso permitido somente para funcionários.'
    ]);

    exit;
}

/* ==========================================================
   SERVIÇOS CADASTRADOS
========================================================== */

$servicos = [
    'Consulta',
    'Atendimento de rotina',
    'Vacina',
    'Exame',
    'Retorno'
];

/* ==========================================================
   PERÍODO
========================================================== */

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

    /* ======================================================
       CRIAR OS MESES COM VALOR INICIAL ZERO
    ====================================================== */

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

    /* ======================================================
       CONSULTAR SERVIÇOS NO BANCO
    ====================================================== */

    $sql = "
        SELECT
            DATE_FORMAT(data_consulta, '%Y-%m') AS mes,
            TRIM(tipo_atendimento) AS servico,
            COUNT(*) AS quantidade
        FROM consultas
        WHERE data_consulta >= :inicio
          AND data_consulta < :fim
          AND tipo_atendimento IS NOT NULL
          AND TRIM(tipo_atendimento) <> ''
        GROUP BY
            DATE_FORMAT(data_consulta, '%Y-%m'),
            TRIM(tipo_atendimento)
        ORDER BY mes ASC
    ";

    $stmt = $pdo->prepare($sql);

    $stmt->execute([
        ':inicio' => $inicio,
        ':fim' => $fim
    ]);

    $resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

    /* ======================================================
       DISTRIBUIR OS RESULTADOS
    ====================================================== */

    foreach ($resultados as $resultado) {

        $mes = $resultado['mes'];
        $nomeServico = trim($resultado['servico']);
        $quantidade = (int) $resultado['quantidade'];

        if (!isset($dados[$mes])) {
            continue;
        }

        foreach ($servicos as $servico) {

            if (
                mb_strtolower(rtrim($nomeServico, 'sS'), 'UTF-8') ===
                mb_strtolower(rtrim($servico, 'sS'), 'UTF-8')
            ) {
                $dados[$mes]['servicos'][$servico] += $quantidade;
                break;
            }
        }
    }

    /* ======================================================
       TOTAL GERAL
    ====================================================== */

    $total = 0;

    foreach ($dados as $mes) {

        foreach ($mes['servicos'] as $quantidade) {
            $total += $quantidade;
        }
    }

    /* ======================================================
       RETORNO JSON
    ====================================================== */

    echo json_encode([
        'sucesso' => true,
        'dados' => array_values($dados),
        'total' => $total
    ], JSON_UNESCAPED_UNICODE);

} catch (PDOException $e) {

    error_log('Erro no gráfico de serviços: ' . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Não foi possível consultar os serviços no banco de dados.'
    ], JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {

    error_log('Erro ao processar gráfico: ' . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Ocorreu um erro ao processar os dados.'
    ], JSON_UNESCAPED_UNICODE);
}
