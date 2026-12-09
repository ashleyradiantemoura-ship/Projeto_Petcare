
<?php
declare(strict_types=1);

if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');

require_once __DIR__ . '/conexao.php';

if (!isset($pdo) || !($pdo instanceof PDO)) {
    http_response_code(500);
    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'A conexão precisa disponibilizar a variável PDO $pdo em php/conexao.php.'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);

function resposta(array $dados, int $status = 200): never
{
    http_response_code($status);
    echo json_encode(
        $dados,
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    );
    exit;
}

function entradaJson(): array
{
    $raw = file_get_contents('php://input');
    $dados = json_decode($raw ?: '[]', true);

    return is_array($dados) ? $dados : [];
}

function exigirCliente(): int
{
    $id = $_SESSION['id_cliente']
        ?? $_SESSION['cliente_id']
        ?? null;

    if (!$id || !is_numeric($id)) {
        resposta([
            'sucesso' => false,
            'mensagem' => 'Faça login como cliente para continuar.'
        ], 401);
    }

    return (int) $id;
}

function exigirFuncionario(): int
{
    $id = $_SESSION['id_funcionario']
        ?? $_SESSION['funcionario_id']
        ?? null;

    $tipo = $_SESSION['tipo_usuario'] ?? 'funcionario';

    if (!$id || !is_numeric($id) || $tipo !== 'funcionario') {
        resposta([
            'sucesso' => false,
            'mensagem' => 'Faça login como funcionário para continuar.'
        ], 401);
    }

    return (int) $id;
}

function dataValida(string $data): bool
{
    $d = DateTime::createFromFormat('!Y-m-d', $data);

    return $d && $d->format('Y-m-d') === $data;
}

function horariosPadrao(): array
{
    $horarios = [];

    for ($min = 8 * 60; $min <= 18 * 60; $min += 30) {
        $horarios[] = sprintf(
            '%02d:%02d',
            intdiv($min, 60),
            $min % 60
        );
    }

    return $horarios;
}

function veterinariosAtivos(PDO $pdo): array
{
    $sql = "SELECT
                f.id_funcionario,
                f.nome,
                c.nome AS cargo
            FROM funcionarios f
            INNER JOIN cargos c
                ON c.id_cargo = f.id_cargo
            WHERE f.ativo = 1
              AND c.ativo = 1
              AND (
                    LOWER(c.nome) LIKE '%veterin%'
                    OR LOWER(c.nome) LIKE '%vet%'
              )
            ORDER BY f.nome";

    return $pdo->query($sql)->fetchAll();
}

function bloquearVaga(PDO $pdo, string $data, string $hora): void
{
    $nome = 'pc_' . substr(
        hash('sha256', $data . '|' . substr($hora, 0, 5)),
        0,
        50
    );

    $stmt = $pdo->prepare('SELECT GET_LOCK(?, 5)');
    $stmt->execute([$nome]);

    if ((int) $stmt->fetchColumn() !== 1) {
        resposta([
            'sucesso' => false,
            'mensagem' => 'Este horário está sendo reservado. Atualize a agenda e tente novamente.'
        ], 409);
    }
}

function desbloquearVaga(PDO $pdo, string $data, string $hora): void
{
    $nome = 'pc_' . substr(
        hash('sha256', $data . '|' . substr($hora, 0, 5)),
        0,
        50
    );

    $stmt = $pdo->prepare('SELECT RELEASE_LOCK(?)');
    $stmt->execute([$nome]);
}

function consultaAtivaSql(): string
{
    return "status IN ('Agendada','Confirmada','Em atendimento')";
}
