<?php
session_start();

require_once __DIR__ . '/../php/conexao.php';
/* =========================================
   VALIDAR MÉTODO
========================================= */

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: meus_pets.php', true, 303);
    exit;
}

/* =========================================
   VALIDAR CLIENTE
========================================= */

$idCliente = (int)(
    $_SESSION['id_cliente']
    ?? $_SESSION['cliente_id']
    ?? 0
);

$tipo = strtolower((string)(
    $_SESSION['tipo_usuario']
    ?? $_SESSION['tipo']
    ?? ''
));

if ($idCliente <= 0 || ($tipo !== '' && $tipo !== 'cliente')) {
    header('Location: login_cliente.php');
    exit;
}

/* =========================================
   VALIDAR CSRF
========================================= */

$csrfSessao = $_SESSION['csrf_pet'] ?? '';
$csrfEnviado = $_POST['csrf'] ?? '';

if (
    !is_string($csrfEnviado) ||
    !is_string($csrfSessao) ||
    $csrfSessao === '' ||
    !hash_equals($csrfSessao, $csrfEnviado)
) {
    http_response_code(403);
    exit('Sessão de segurança inválida. Atualize a página e tente novamente.');
}

/* =========================================
   VALIDAR ID DO PET
========================================= */

$idPet = filter_var(
    $_POST['id_pet'] ?? null,
    FILTER_VALIDATE_INT
);

if (!$idPet || $idPet <= 0) {
    http_response_code(400);
    exit('Pet inválido.');
}

/* =========================================
   EXCLUIR SOMENTE O PET DO PROPRIETÁRIO PRINCIPAL
========================================= */

try {

    $stmt = $pdo->prepare("
        DELETE FROM pets
        WHERE id_pet = :id_pet
          AND id_cliente = :id_cliente
    ");

    $stmt->execute([
        ':id_pet' => $idPet,
        ':id_cliente' => $idCliente
    ]);

    if ($stmt->rowCount() === 0) {
        http_response_code(404);
        exit('Pet não encontrado ou apenas o tutor principal pode excluí-lo.');
    }

    header('Location: meus_pets.php?status=excluido', true, 303);
    exit;

} catch (PDOException $e) {

    error_log('Erro ao excluir pet do cliente: ' . $e->getMessage());

    http_response_code(500);
    exit('Não foi possível excluir o pet. Verifique se existem registros vinculados a ele.');
}