
<?php

session_start();

require_once __DIR__ . '/conexao.php';

// Aceita somente o envio do formulário
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ../html/cadastro_cliente.html');
    exit;
}

// Recebe os dados do formulário
$nome = trim($_POST['nome'] ?? '');
$email = trim($_POST['email'] ?? '');
$cpf = preg_replace('/\D/', '', $_POST['cpf'] ?? '');
$nascimento = trim($_POST['nascimento'] ?? '');
$senha = $_POST['senha'] ?? '';
$confirmarSenha = $_POST['confirmar-senha'] ?? '';

// Confere se todos os campos foram preenchidos
if (
    $nome === '' ||
    $email === '' ||
    $cpf === '' ||
    $nascimento === '' ||
    $senha === '' ||
    $confirmarSenha === ''
) {
    header('Location: ../html/cadastro_cliente.html?erro=campos');
    exit;
}

// Valida o e-mail
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    header('Location: ../html/cadastro_cliente.html?erro=email');
    exit;
}

// Confere a quantidade de dígitos do CPF
if (strlen($cpf) !== 11) {
    header('Location: ../html/cadastro_cliente.html?erro=cpf');
    exit;
}

// Confere o tamanho da senha
if (strlen($senha) < 8 || strlen($senha) > 72) {
    header('Location: ../html/cadastro_cliente.html?erro=senha');
    exit;
}

// Confere se as senhas são iguais
if ($senha !== $confirmarSenha) {
    header('Location: ../html/cadastro_cliente.html?erro=confirmacao');
    exit;
}

// Converte a data para o formato do MySQL
$data = DateTime::createFromFormat('!d/m/Y', $nascimento);

if (!$data || $data->format('d/m/Y') !== $nascimento) {
    $data = DateTime::createFromFormat('!Y-m-d', $nascimento);
}

if (!$data) {
    header('Location: ../html/cadastro_cliente.html?erro=data');
    exit;
}

$dataNascimento = $data->format('Y-m-d');

try {
    // Verifica se o e-mail ou CPF já existem
    $consulta = $pdo->prepare(
        'SELECT id_cliente
         FROM clientes
         WHERE email = :email OR cpf = :cpf
         LIMIT 1'
    );

    $consulta->execute([
        ':email' => $email,
        ':cpf' => $cpf
    ]);

    if ($consulta->fetch()) {
        header('Location: ../html/cadastro_cliente.html?erro=duplicado');
        exit;
    }

    // Protege a senha antes de salvar
    $senhaHash = password_hash($senha, PASSWORD_DEFAULT);

    // Cadastra o cliente
    $sql = 'INSERT INTO clientes
            (nome, email, cpf, data_nascimento, senha_hash)
            VALUES
            (:nome, :email, :cpf, :nascimento, :senha_hash)';

    $inserir = $pdo->prepare($sql);

    $inserir->execute([
        ':nome' => $nome,
        ':email' => $email,
        ':cpf' => $cpf,
        ':nascimento' => $dataNascimento,
        ':senha_hash' => $senhaHash
    ]);

    // Cadastro concluído
    header('Location: ../html/login_cliente.html?sucesso=cadastro');
    exit;

} catch (PDOException $e) {
    // Registra o erro no log do servidor sem exibir detalhes ao usuário
    error_log($e->getMessage());

    header('Location: ../html/cadastro_cliente.html?erro=banco');
    exit;
}
