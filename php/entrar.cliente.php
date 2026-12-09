
<?php

session_start();

require_once __DIR__ . '/conexao.php';

// Aceita somente requisições POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ../html/login_cliente.html');
    exit;
}

$email = trim($_POST['email'] ?? '');
$senha = $_POST['senha'] ?? '';

// Confere os campos
if ($email === '' || $senha === '') {
    header('Location: ../html/login_cliente.html?erro=campos');
    exit;
}

try {
    // Busca o cliente pelo e-mail
    $sql = 'SELECT id_cliente, nome, email, senha_hash
            FROM clientes
            WHERE email = :email
            LIMIT 1';

    $consulta = $pdo->prepare($sql);

    $consulta->execute([
        ':email' => $email
    ]);

    $cliente = $consulta->fetch(PDO::FETCH_ASSOC);

    // Verifica a senha protegida
    if (
        !$cliente ||
        !password_verify($senha, $cliente['senha_hash'])
    ) {
        header('Location: ../html/login_cliente.html?erro=login');
        exit;
    }

    // Evita reutilização do identificador da sessão
    session_regenerate_id(true);

    // Guarda os dados necessários para identificar o cliente
    $_SESSION['id_cliente'] = $cliente['id_cliente'];
    $_SESSION['nome_cliente'] = $cliente['nome'];
    $_SESSION['tipo_usuario'] = 'cliente';

    // Redireciona para a área do cliente
    header('Location: ../html/dashboard_cliente.php');
    exit;

} catch (PDOException $e) {
    error_log($e->getMessage());

    header('Location: ../html/login_cliente.html?erro=banco');
    exit;
}
