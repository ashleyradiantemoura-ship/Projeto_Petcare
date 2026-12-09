
<?php
session_start();
require 'conexao.php';

function voltarLogin(): void
{
    $_SESSION['mensagem_login'] = 'E-mail ou senha inválidos.';
    header('Location: login_teste.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: login_teste.php');
    exit;
}

$email = trim($_POST['email'] ?? '');
$senha = $_POST['senha'] ?? '';

if (
    !is_string($email) ||
    !is_string($senha) ||
    !filter_var($email, FILTER_VALIDATE_EMAIL)
) {
    voltarLogin();
}

try {
    $consulta = $pdo->prepare(
        'SELECT f.id_funcionario, f.nome, f.senha_hash, c.nome AS cargo
         FROM funcionarios f
         INNER JOIN cargos c ON c.id_cargo = f.id_cargo
         WHERE f.email = ? AND f.ativo = 1 AND c.ativo = 1
         LIMIT 1'
    );

    $consulta->execute([$email]);
    $funcionario = $consulta->fetch();

    if (
        !$funcionario ||
        !password_verify($senha, $funcionario['senha_hash']) ||
        $funcionario['cargo'] !== 'Médico-veterinário'
    ) {
        voltarLogin();
    }

    session_regenerate_id(true);

    $_SESSION['id_funcionario'] = $funcionario['id_funcionario'];
    $_SESSION['nome'] = $funcionario['nome'];
    $_SESSION['cargo'] = $funcionario['cargo'];

    header('Location: ../html/agendamento.php');
    exit;

} catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    exit('Erro ao verificar o login.');
}
