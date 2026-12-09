<?php
declare(strict_types=1);
session_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: pets.php', true, 303);
    exit;
}

function falharExclusao(string $mensagem, int $codigo = 400): never
{
    http_response_code($codigo);
    header('Content-Type: text/html; charset=UTF-8');
    echo '<!doctype html><html lang="pt-br"><meta charset="utf-8"><title>Erro ao excluir pet</title>';
    echo '<body style="font:16px Arial,sans-serif;padding:32px"><h2>Não foi possível excluir o pet</h2><p>';
    echo htmlspecialchars($mensagem, ENT_QUOTES, 'UTF-8');
    echo '</p><p><a href="pets.php">Voltar para Pets</a></p></body></html>';
    exit;
}

if (empty($_SESSION['funcionario_id']) && empty($_SESSION['id_funcionario'])) {
    header('Location: ../php/login_teste.php', true, 303);
    exit;
}

if (!isset($_POST['csrf'], $_SESSION['csrf_pet']) ||
    !is_string($_POST['csrf']) ||
    !hash_equals((string)$_SESSION['csrf_pet'], $_POST['csrf'])) {
    falharExclusao('Sessão ou token de segurança inválido. Atualize a página e tente novamente.', 403);
}

$id = filter_var($_POST['id_pet'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
if (!$id) {
    falharExclusao('Identificador do pet inválido.');
}

try {
    require_once __DIR__ . '/../php/conexao.php';
    if (!isset($pdo) || !($pdo instanceof PDO)) {
        throw new RuntimeException('A conexão PDO não está disponível.');
    }
    // Não apaga a imagem física: pode ser compartilhada com outros registros.
    $stmt = $pdo->prepare('DELETE FROM pets WHERE id_pet = :id');
    $stmt->execute([':id' => $id]);
    if ($stmt->rowCount() === 0) {
        falharExclusao('Pet não encontrado.', 404);
    }
    header('Location: pets.php?status=excluido', true, 303);
    exit;
} catch (PDOException $erro) {
    error_log('Erro ao excluir pet: ' . $erro->getMessage());
    if ($erro->getCode() === '23000') {
        falharExclusao('Este pet possui registros vinculados (por exemplo, consultas ou prontuários). Não é possível excluí-lo sem tratar esses vínculos.', 409);
    }
    falharExclusao('Ocorreu um erro no banco de dados. Verifique a conexão e os vínculos do pet.', 500);
} catch (Throwable $erro) {
    error_log('Erro em excluir-pet.php: ' . $erro->getMessage());
    falharExclusao('Ocorreu um erro ao excluir o pet.', 500);
}