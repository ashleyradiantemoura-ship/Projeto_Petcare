
<?php

session_start();

require_once __DIR__ . '/conexao.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ../html/login_cliente.php');
    exit;
}

$email = $_POST['email'] ?? '';
$senha = $_POST['senha'] ?? '';

if (
    !is_string($email) ||
    !is_string($senha) ||
    trim($email) === '' ||
    $senha === '' ||
    strlen($email) > 254
) {
    header('Location: ../html/login_cliente.php?erro=1');
    exit;
}

$email = trim($email);

try {
    $sql = "SELECT id_cliente, nome, email, senha_hash
            FROM clientes
            WHERE email = :email
            LIMIT 1";

    $consulta = $pdo->prepare($sql);
    $consulta->execute(['email' => $email]);

    $cliente = $consulta->fetch();

    if (!$cliente || !password_verify($senha, $cliente['senha_hash'])) {
        header('Location: ../html/login_cliente.php?erro=1');
        exit;
    }

    // Cria um novo identificador de sessão após o login.
    session_regenerate_id(true);

    // Dados utilizados pelas páginas da área do cliente.
    $_SESSION['id_cliente'] = (int) $cliente['id_cliente'];
    $_SESSION['nome'] = $cliente['nome'];
    $_SESSION['email'] = $cliente['email'];
    $_SESSION['cargo'] = 'Cliente';

    header('Location: ../html/agendamento_cliente.php');
    exit;

} catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    exit('Não foi possível realizar o login neste momento.');
}
