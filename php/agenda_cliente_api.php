<?php
declare(strict_types=1);

session_start();

date_default_timezone_set('America/Sao_Paulo');
require_once __DIR__ . '/conexao.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate');

function responder(array $dados, int $codigo = 200): never
{
    http_response_code($codigo);
    echo json_encode(
        $dados,
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    );
    exit;
}

function dataValida(string $data): bool
{
    $objeto = DateTime::createFromFormat('!Y-m-d', $data);

    return $objeto !== false
        && $objeto->format('Y-m-d') === $data;
}

function horaValida(string $hora): bool
{
    return preg_match('/^(?:[01]\d|2[0-3]):[0-5]\d$/', $hora) === 1;
}

function obterIdCliente(): int
{
    if (($_SESSION['tipo_usuario'] ?? '') !== 'cliente') {
        return 0;
    }

    return (int) (
        $_SESSION['cliente_id']
        ?? $_SESSION['id_cliente']
        ?? 0
    );
}

function minutos(string $hora): int
{
    $partes = explode(':', substr($hora, 0, 5));

    return ((int) $partes[0] * 60) + (int) $partes[1];
}

function horarioExiste(PDO $pdo, string $data, string $hora): bool
{
    $diaSemana = (int) date('N', strtotime($data));

    if ($diaSemana < 1 || $diaSemana > 6) {
        return false;
    }

    $minutoConsulta = minutos($hora);

    $sql = "
        SELECT hf.hora_inicio, hf.hora_fim, hf.intervalo_minutos
        FROM horarios_funcionarios hf
        INNER JOIN funcionarios f
            ON f.id_funcionario = hf.id_funcionario
        WHERE hf.dia_semana = :dia
          AND hf.ativo = 1
          AND f.ativo = 1
    ";

    $stmt = $pdo->prepare($sql);
    $stmt->execute([':dia' => $diaSemana]);

    foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $horario) {
        $inicio = minutos((string) $horario['hora_inicio']);
        $fim = minutos((string) $horario['hora_fim']);
        $intervalo = max(1, (int) $horario['intervalo_minutos']);

        if (
            $minutoConsulta >= $inicio
            && $minutoConsulta < $fim
            && (($minutoConsulta - $inicio) % $intervalo === 0)
        ) {
            return true;
        }
    }

    return false;
}

function obterHorarios(PDO $pdo, string $data): array
{
    $diaSemana = (int) date('N', strtotime($data));

    if ($diaSemana < 1 || $diaSemana > 6) {
        return [];
    }

    $stmt = $pdo->prepare("
        SELECT hf.hora_inicio, hf.hora_fim, hf.intervalo_minutos
        FROM horarios_funcionarios hf
        INNER JOIN funcionarios f
            ON f.id_funcionario = hf.id_funcionario
        WHERE hf.dia_semana = :dia
          AND hf.ativo = 1
          AND f.ativo = 1
        ORDER BY hf.hora_inicio
    ");

    $stmt->execute([':dia' => $diaSemana]);

    $horarios = [];

    foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $registro) {
        $inicio = minutos((string) $registro['hora_inicio']);
        $fim = minutos((string) $registro['hora_fim']);
        $intervalo = max(1, (int) $registro['intervalo_minutos']);

        for ($m = $inicio; $m < $fim; $m += $intervalo) {
            $hora = sprintf('%02d:%02d', intdiv($m, 60), $m % 60);
            $horarios[$hora] = $hora;
        }
    }

    $lista = array_values($horarios);
    sort($lista);

    return $lista;
}

function horarioOcupado(PDO $pdo, string $data, string $hora): bool
{
    $stmt = $pdo->prepare("
        SELECT COUNT(*)
        FROM consultas
        WHERE data_consulta = :data
          AND hora_consulta = :hora
          AND status <> 'Cancelada'
    ");

    $stmt->execute([
        ':data' => $data,
        ':hora' => $hora . ':00'
    ]);

    return (int) $stmt->fetchColumn() > 0;
}

function veterinarioDisponivel(
    PDO $pdo,
    string $data,
    string $hora
): ?int {
    $diaSemana = (int) date('N', strtotime($data));
    $minutoConsulta = minutos($hora);

    $stmt = $pdo->prepare("
        SELECT
            hf.id_funcionario,
            hf.hora_inicio,
            hf.hora_fim,
            hf.intervalo_minutos
        FROM horarios_funcionarios hf
        INNER JOIN funcionarios f
            ON f.id_funcionario = hf.id_funcionario
        INNER JOIN cargos c
            ON c.id_cargo = f.id_cargo
        WHERE hf.dia_semana = :dia
          AND hf.ativo = 1
          AND f.ativo = 1
          AND (
              LOWER(c.nome) LIKE '%veterin%'
              OR LOWER(c.nome) LIKE '%médico%'
              OR LOWER(c.nome) LIKE '%medico%'
          )
        ORDER BY hf.hora_inicio, hf.id_funcionario
    ");

    $stmt->execute([':dia' => $diaSemana]);

    foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $registro) {
        $inicio = minutos((string) $registro['hora_inicio']);
        $fim = minutos((string) $registro['hora_fim']);
        $intervalo = max(1, (int) $registro['intervalo_minutos']);

        if (
            $minutoConsulta < $inicio
            || $minutoConsulta >= $fim
            || (($minutoConsulta - $inicio) % $intervalo !== 0)
        ) {
            continue;
        }

        $verificar = $pdo->prepare("
            SELECT COUNT(*)
            FROM consultas
            WHERE id_funcionario = :funcionario
              AND data_consulta = :data
              AND hora_consulta = :hora
              AND status <> 'Cancelada'
        ");

        $verificar->execute([
            ':funcionario' => (int) $registro['id_funcionario'],
            ':data' => $data,
            ':hora' => $hora . ':00'
        ]);

        if ((int) $verificar->fetchColumn() === 0) {
            return (int) $registro['id_funcionario'];
        }
    }

    return null;
}

$idCliente = obterIdCliente();

if ($idCliente <= 0) {
    responder([
        'sucesso' => false,
        'erro' => 'Sua sessão expirou. Entre novamente na área do cliente.'
    ], 401);
}

try {
    $metodo = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($metodo === 'GET') {
        $data = (string) ($_GET['data'] ?? date('Y-m-d'));

        if (!dataValida($data)) {
            responder([
                'sucesso' => false,
                'erro' => 'A data informada é inválida.'
            ], 400);
        }

        $stmtPets = $pdo->prepare("
            SELECT id_pet, nome
            FROM pets
            WHERE id_cliente = :cliente
            ORDER BY nome
        ");

        $stmtPets->execute([':cliente' => $idCliente]);
        $pets = $stmtPets->fetchAll(PDO::FETCH_ASSOC);

        $horarios = obterHorarios($pdo, $data);

        $stmtOcupados = $pdo->prepare("
            SELECT DISTINCT hora_consulta
            FROM consultas
            WHERE data_consulta = :data
              AND status <> 'Cancelada'
        ");

        $stmtOcupados->execute([':data' => $data]);

        $ocupados = array_map(
            static fn(array $item): string =>
                substr((string) $item['hora_consulta'], 0, 5),
            $stmtOcupados->fetchAll(PDO::FETCH_ASSOC)
        );

        $stmtMeus = $pdo->prepare("
            SELECT
                c.id_consulta,
                c.data_consulta,
                c.hora_consulta,
                c.tipo_atendimento,
                c.status,
                p.nome AS nome_pet
            FROM consultas c
            INNER JOIN pets p ON p.id_pet = c.id_pet
            WHERE p.id_cliente = :cliente
              AND c.data_consulta = :data
              AND c.status <> 'Cancelada'
            ORDER BY c.hora_consulta
        ");

        $stmtMeus->execute([
            ':cliente' => $idCliente,
            ':data' => $data
        ]);

        responder([
            'sucesso' => true,
            'pets' => $pets,
            'horarios' => $horarios,
            'ocupados' => $ocupados,
            'meus_agendamentos' => $stmtMeus->fetchAll(PDO::FETCH_ASSOC)
        ]);
    }

    if ($metodo !== 'POST') {
        responder([
            'sucesso' => false,
            'erro' => 'Método não permitido.'
        ], 405);
    }

    $entrada = json_decode(
        file_get_contents('php://input'),
        true
    );

    if (!is_array($entrada) || ($entrada['acao'] ?? '') !== 'criar') {
        responder([
            'sucesso' => false,
            'erro' => 'Dados do agendamento inválidos.'
        ], 400);
    }

    $idPet = (int) ($entrada['id_pet'] ?? 0);
    $data = trim((string) ($entrada['data'] ?? ''));
    $hora = trim((string) ($entrada['horario'] ?? ''));
    $tipo = trim((string) ($entrada['tipo'] ?? 'Consulta'));
    $motivo = trim((string) ($entrada['motivo'] ?? ''));
    $observacoes = trim((string) ($entrada['observacoes'] ?? ''));

    $tiposPermitidos = [
        'Consulta',
        'Atendimento de rotina',
        'Exame',
        'Vacina',
        'Retorno'
    ];

    if (
        $idPet <= 0
        || !dataValida($data)
        || !horaValida($hora)
        || !in_array($tipo, $tiposPermitidos, true)
    ) {
        responder([
            'sucesso' => false,
            'erro' => 'Confira o pet, a data, o horário e o tipo de atendimento.'
        ], 400);
    }

    if ($data < date('Y-m-d')) {
        responder([
            'sucesso' => false,
            'erro' => 'Não é possível agendar em uma data passada.'
        ], 400);
    }

    if ($data === date('Y-m-d') && $hora <= date('H:i')) {
        responder([
            'sucesso' => false,
            'erro' => 'Esse horário já passou.'
        ], 400);
    }

    $stmtPet = $pdo->prepare("
        SELECT id_pet
        FROM pets
        WHERE id_pet = :pet
          AND id_cliente = :cliente
        LIMIT 1
    ");

    $stmtPet->execute([
        ':pet' => $idPet,
        ':cliente' => $idCliente
    ]);

    if (!$stmtPet->fetchColumn()) {
        responder([
            'sucesso' => false,
            'erro' => 'O pet selecionado não pertence à sua conta.'
        ], 403);
    }

    if (!horarioExiste($pdo, $data, $hora)) {
        responder([
            'sucesso' => false,
            'erro' => 'Esse horário não está na agenda dos funcionários.'
        ], 409);
    }

    $pdo->beginTransaction();

    if (horarioOcupado($pdo, $data, $hora)) {
        $pdo->rollBack();

        responder([
            'sucesso' => false,
            'erro' => 'Esse horário acabou de ser ocupado. Escolha outro.'
        ], 409);
    }

    $idVeterinario = veterinarioDisponivel($pdo, $data, $hora);

    if (!$idVeterinario) {
        $pdo->rollBack();

        responder([
            'sucesso' => false,
            'erro' => 'Não há veterinário disponível nesse horário.'
        ], 409);
    }

    $stmtInsert = $pdo->prepare("
        INSERT INTO consultas (
            id_pet,
            id_funcionario,
            id_cliente_criador,
            id_funcionario_criador,
            data_consulta,
            hora_consulta,
            tipo_atendimento,
            motivo,
            observacoes,
            status
        ) VALUES (
            :pet,
            :funcionario,
            :cliente,
            NULL,
            :data,
            :hora,
            :tipo,
            :motivo,
            :observacoes,
            'Agendada'
        )
    ");

    $stmtInsert->execute([
        ':pet' => $idPet,
        ':funcionario' => $idVeterinario,
        ':cliente' => $idCliente,
        ':data' => $data,
        ':hora' => $hora . ':00',
        ':tipo' => $tipo,
        ':motivo' => $motivo !== '' ? $motivo : null,
        ':observacoes' => $observacoes !== '' ? $observacoes : null
    ]);

    $pdo->commit();

    responder([
        'sucesso' => true,
        'mensagem' => 'Agendamento realizado com sucesso!',
        'id_consulta' => (int) $pdo->lastInsertId()
    ], 201);

} catch (Throwable $erro) {
    if (isset($pdo) && $pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log('Erro na agenda do cliente: ' . $erro->getMessage());

    responder([
        'sucesso' => false,
        'erro' => 'Não foi possível processar o agendamento. Verifique os dados e tente novamente.'
    ], 500);
}