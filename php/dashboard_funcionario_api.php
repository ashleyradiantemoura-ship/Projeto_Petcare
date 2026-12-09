
<?php

session_start();

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/conexao.php';

// ==========================================================
// 1. VALIDAR SESSÃO
// ==========================================================

$idFuncionario = (int) (
    $_SESSION['funcionario_id']
    ?? $_SESSION['id_funcionario']
    ?? 0
);

if (
    $idFuncionario <= 0 ||
    ($_SESSION['tipo_usuario'] ?? '') !== 'funcionario'
) {
    http_response_code(401);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Sua sessão expirou. Entre novamente no sistema.'
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

// ==========================================================
// 2. VALIDAR FUNCIONÁRIO
// ==========================================================

try {

    $stmt = $pdo->prepare("
        SELECT ativo
        FROM funcionarios
        WHERE id_funcionario = :id
        LIMIT 1
    ");

    $stmt->execute([
        ':id' => $idFuncionario
    ]);

    $ativo = $stmt->fetchColumn();

    if ($ativo === false || (int) $ativo !== 1) {
        http_response_code(401);

        echo json_encode([
            'sucesso' => false,
            'mensagem' => 'Funcionário inexistente ou inativo.'
        ], JSON_UNESCAPED_UNICODE);

        exit;
    }

} catch (PDOException $e) {

    error_log('Erro ao validar funcionário: ' . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Não foi possível validar o funcionário.'
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

// ==========================================================
// 3. VALIDAR DATA E MÊS SELECIONADOS
// ==========================================================

$data = $_GET['data'] ?? date('Y-m-d');
$mes = $_GET['mes'] ?? substr($data, 0, 7);

if (
    !preg_match('/^\d{4}-\d{2}-\d{2}$/', $data) ||
    !preg_match('/^\d{4}-\d{2}$/', $mes)
) {
    http_response_code(400);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Data ou mês inválido.'
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

$partesData = explode('-', $data);
$partesMes = explode('-', $mes);

if (
    !checkdate(
        (int) $partesData[1],
        (int) $partesData[2],
        (int) $partesData[0]
    ) ||
    !checkdate(
        (int) $partesMes[1],
        1,
        (int) $partesMes[0]
    )
) {
    http_response_code(400);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'A data ou o mês informado não existe.'
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

// ==========================================================
// 4. DEFINIR INTERVALO DO MÊS
// ==========================================================

$inicioMes = $mes . '-01';

$proximoMes = date(
    'Y-m-d',
    strtotime($inicioMes . ' +1 month')
);

// ==========================================================
// 5. CALCULAR INDICADORES
// ==========================================================

try {

    // CONSULTAS NA DATA SELECIONADA
    // Inclui todos os status, exceto Cancelada.

    $stmt = $pdo->prepare("
        SELECT COUNT(*)
        FROM consultas
        WHERE data_consulta = :data
          AND COALESCE(status, '') <> 'Cancelada'
    ");

    $stmt->execute([
        ':data' => $data
    ]);

    $consultasHoje = (int) $stmt->fetchColumn();


    // PACIENTES ATENDIDOS NA DATA SELECIONADA
    // Conta cada pet apenas uma vez.

    $stmt = $pdo->prepare("
        SELECT COUNT(DISTINCT id_pet)
        FROM consultas
        WHERE data_consulta = :data
          AND status = 'Realizada'
    ");

    $stmt->execute([
        ':data' => $data
    ]);

    $pacientesAtendidos = (int) $stmt->fetchColumn();


    // ATENDIMENTOS CONCLUÍDOS NA DATA SELECIONADA

    $stmt = $pdo->prepare("
        SELECT COUNT(*)
        FROM consultas
        WHERE data_consulta = :data
          AND status = 'Realizada'
    ");

    $stmt->execute([
        ':data' => $data
    ]);

    $atendimentos = (int) $stmt->fetchColumn();


    // NOVOS PETS CADASTRADOS NO MÊS SELECIONADO

    $stmt = $pdo->prepare("
        SELECT COUNT(*)
        FROM pets
        WHERE data_cadastro >= :inicio
          AND data_cadastro < :fim
    ");

    $stmt->execute([
        ':inicio' => $inicioMes,
        ':fim' => $proximoMes
    ]);

    $novosCadastros = (int) $stmt->fetchColumn();


    // ======================================================
    // 6. BUSCAR CONSULTAS DA DATA SELECIONADA
    // ======================================================

    $stmt = $pdo->prepare("
        SELECT
            c.id_consulta,
            c.data_consulta,
            c.hora_consulta,
            c.tipo_atendimento,
            c.motivo,
            c.status,
            p.nome AS nome_pet,
            cl.nome AS nome_tutor

        FROM consultas c

        LEFT JOIN pets p
            ON p.id_pet = c.id_pet

        LEFT JOIN clientes cl
            ON cl.id_cliente = p.id_cliente

        WHERE c.data_consulta = :data
          AND COALESCE(c.status, '') <> 'Cancelada'

        ORDER BY c.hora_consulta ASC
    ");

    $stmt->execute([
        ':data' => $data
    ]);

    $consultas = $stmt->fetchAll(PDO::FETCH_ASSOC);


    // ======================================================
    // 7. FORMATAR CONSULTAS
    // ======================================================

    foreach ($consultas as &$consulta) {

        $consulta['data_consulta'] = substr(
            (string) $consulta['data_consulta'],
            0,
            10
        );

        $consulta['hora_consulta'] = substr(
            (string) $consulta['hora_consulta'],
            0,
            5
        );

        $consulta['nome_pet'] =
            $consulta['nome_pet'] ?: 'Não informado';

        $consulta['nome_tutor'] =
            $consulta['nome_tutor'] ?: 'Não informado';

        $consulta['servico'] =
            $consulta['tipo_atendimento']
            ?: ($consulta['motivo'] ?: 'Consulta');
    }

    unset($consulta);


    // ======================================================
    // 8. RETORNAR DADOS PARA O JAVASCRIPT
    // ======================================================

    echo json_encode([

        'sucesso' => true,

        'data_selecionada' => $data,

        'mes_selecionado' => $mes,

        'indicadores' => [
            'consultas' => $consultasHoje,
            'pacientes' => $pacientesAtendidos,
            'atendimentos' => $atendimentos,
            'cadastros' => $novosCadastros
        ],

        'consultas' => $consultas

    ], JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);

} catch (PDOException $e) {

    error_log('Erro na API do dashboard: ' . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Não foi possível carregar os dados do dashboard.'
    ], JSON_UNESCAPED_UNICODE);

}
