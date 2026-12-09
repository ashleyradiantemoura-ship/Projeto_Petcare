<?php
declare(strict_types=1);
session_start();

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');

require_once __DIR__ . '/conexao.php';

function responderCliente(int $codigo, array $dados): never
{
    http_response_code($codigo);
    echo json_encode(
        $dados,
        JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE
    );
    exit;
}

try {
    $tipoUsuario = $_SESSION['tipo_usuario'] ?? '';
    $idCliente = (int) (
        $_SESSION['cliente_id']
        ?? $_SESSION['id_cliente']
        ?? 0
    );

    if ($tipoUsuario !== 'cliente' || $idCliente <= 0) {
        responderCliente(401, [
            'sucesso' => false,
            'mensagem' => 'Sessão do cliente inválida. Entre novamente.'
        ]);
    }

    // Confirma que o cliente ainda existe no banco.
    $stmt = $pdo->prepare('SELECT id_cliente FROM clientes WHERE id_cliente = :id LIMIT 1');
    $stmt->execute([':id' => $idCliente]);
    if (!$stmt->fetchColumn()) {
        responderCliente(401, [
            'sucesso' => false,
            'mensagem' => 'Cliente não encontrado.'
        ]);
    }

    // Data selecionada no calendário: usada apenas nos indicadores temporais.
    $data = $_GET['data'] ?? date('Y-m-d');
    if (!is_string($data) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $data)) {
        responderCliente(400, ['sucesso' => false, 'mensagem' => 'Data inválida.']);
    }
    [$ano, $mes, $dia] = array_map('intval', explode('-', $data));
    if (!checkdate($mes, $dia, $ano)) {
        responderCliente(400, ['sucesso' => false, 'mensagem' => 'A data informada não existe.']);
    }

    // Meus pets é um total geral, não uma métrica diária.
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM pets WHERE id_cliente = :cliente');
    $stmt->execute([':cliente' => $idCliente]);
    $totalPets = (int) $stmt->fetchColumn();

    // Consultas agendadas para a data selecionada.
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM consultas c
        INNER JOIN pets p ON p.id_pet = c.id_pet
        WHERE p.id_cliente = :cliente AND c.data_consulta = :data
          AND c.status IN ('Agendada', 'Confirmada', 'Em atendimento')");
    $stmt->execute([':cliente' => $idCliente, ':data' => $data]);
    $totalAgendadas = (int) $stmt->fetchColumn();

    // Consultas efetivamente realizadas na data selecionada.
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM consultas c
        INNER JOIN pets p ON p.id_pet = c.id_pet
        WHERE p.id_cliente = :cliente AND c.data_consulta = :data
          AND c.status = 'Realizada'");
    $stmt->execute([':cliente' => $idCliente, ':data' => $data]);
    $totalRealizadas = (int) $stmt->fetchColumn();

    // Registros criados nos 30 dias até a data selecionada (inclusive).
    $stmt = $pdo->prepare("SELECT
        (SELECT COUNT(*) FROM pets WHERE id_cliente = :cliente_pets
          AND data_cadastro >= DATE_SUB(:inicio_pets, INTERVAL 29 DAY)
          AND data_cadastro < DATE_ADD(:fim_pets, INTERVAL 1 DAY))
        + (SELECT COUNT(*) FROM consultas c INNER JOIN pets p ON p.id_pet = c.id_pet
          WHERE p.id_cliente = :cliente_consultas
          AND c.data_criacao >= DATE_SUB(:inicio_consultas, INTERVAL 29 DAY)
          AND c.data_criacao < DATE_ADD(:fim_consultas, INTERVAL 1 DAY))");
    $stmt->execute([':cliente_pets' => $idCliente, ':cliente_consultas' => $idCliente,
        ':inicio_pets' => $data, ':fim_pets' => $data,
        ':inicio_consultas' => $data, ':fim_consultas' => $data]);
    $totalAtualizacoes = (int) $stmt->fetchColumn();

    // Consultas listadas para o dia selecionado (sem alterar a listagem).
    $stmt = $pdo->prepare("\n        SELECT\n            c.id_consulta,\n            c.data_consulta,\n            c.hora_consulta,\n            c.tipo_atendimento,\n            c.motivo,\n            c.status,\n            p.nome AS nome_pet\n        FROM consultas c\n        INNER JOIN pets p ON p.id_pet = c.id_pet\n        WHERE p.id_cliente = :cliente\n          AND c.data_consulta = :data\n          AND c.status <> 'Cancelada'\n        ORDER BY c.hora_consulta ASC\n    ");
    $stmt->execute([':cliente' => $idCliente, ':data' => $data]);
    $consultas = $stmt->fetchAll(PDO::FETCH_ASSOC);

    foreach ($consultas as &$consulta) {
        $consulta['data_consulta'] = substr((string) $consulta['data_consulta'], 0, 10);
        $consulta['hora_consulta'] = substr((string) $consulta['hora_consulta'], 0, 5);
        $consulta['nome_pet'] = $consulta['nome_pet'] ?: 'Não informado';
        $consulta['servico'] = $consulta['tipo_atendimento'] ?: ($consulta['motivo'] ?: 'Consulta');
    }
    unset($consulta);

    responderCliente(200, [
        'sucesso' => true,
        'data_selecionada' => $data,
        'indicadores' => [
            'meus_pets' => $totalPets,
            'consultas_agendadas' => $totalAgendadas,
            'consultas_realizadas' => $totalRealizadas,
            'atualizacoes_prontuarios' => $totalAtualizacoes
        ],
        'consultas' => $consultas
    ]);

} catch (Throwable $erro) {
    error_log('Erro dashboard cliente API: ' . $erro->getMessage());
    responderCliente(500, [
        'sucesso' => false,
        'mensagem' => 'Não foi possível carregar os dados do dashboard.'
    ]);
}
