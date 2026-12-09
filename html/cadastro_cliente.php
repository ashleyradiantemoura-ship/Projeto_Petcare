
<?php

// Inicia a sessão
session_start();

// Conecta ao banco de dados
require_once __DIR__ . '/../php/conexao.php';


// Variável para exibir mensagens
$erro = '';
$sucesso = '';

// Verifica se o cadastro foi concluído
if (($_GET['sucesso'] ?? '') === 'cadastro') {
    $sucesso = 'Cadastro realizado com sucesso! Agora você já pode entrar na sua conta.';
}
// Verifica se o formulário foi enviado
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    // Recebe e trata os dados
    $nome = trim($_POST['nome'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $cpf = preg_replace('/\D/', '', $_POST['cpf'] ?? '');
    $nascimento = trim($_POST['nascimento'] ?? '');
    $senha = $_POST['senha'] ?? '';
    $confirmarSenha = $_POST['confirmar-senha'] ?? '';

    // Verifica se todos os campos foram preenchidos
    if (
        $nome === '' ||
        $email === '' ||
        $cpf === '' ||
        $nascimento === '' ||
        $senha === '' ||
        $confirmarSenha === ''
    ) {

        $erro = 'Preencha todos os campos.';

    } elseif (mb_strlen($nome) < 3) {

        $erro = 'Digite seu nome completo corretamente.';

    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {

        $erro = 'Digite um e-mail válido.';

    } elseif (strlen($cpf) !== 11) {

        $erro = 'Digite um CPF com 11 números.';

    } elseif (strlen($senha) < 8 || strlen($senha) > 72) {

        $erro = 'A senha deve ter entre 8 e 72 caracteres.';

    } elseif ($senha !== $confirmarSenha) {

        $erro = 'As senhas não coincidem.';

    } else {

        // Converte e valida a data de nascimento
        $data = DateTime::createFromFormat('!d/m/Y', $nascimento);
        $errosData = DateTime::getLastErrors();

        $dataValida = $data !== false &&
            (
                $errosData === false ||
                (
                    $errosData['warning_count'] === 0 &&
                    $errosData['error_count'] === 0
                )
            ) &&
            $data->format('d/m/Y') === $nascimento;

        if (!$dataValida) {

            $erro = 'Digite uma data válida no formato DD/MM/AAAA.';

        } elseif ($data > new DateTime('today')) {

            $erro = 'A data de nascimento não pode ser futura.';

        } else {

            $dataNascimento = $data->format('Y-m-d');

            try {

                // Verifica se o e-mail ou CPF já existem
                $sql = 'SELECT id_cliente
                        FROM clientes
                        WHERE email = :email OR cpf = :cpf
                        LIMIT 1';

                $consulta = $pdo->prepare($sql);

                $consulta->execute([
                    ':email' => $email,
                    ':cpf' => $cpf
                ]);

                if ($consulta->fetch()) {

                    $erro = 'Este e-mail ou CPF já está cadastrado.';

                } else {

                    // Gera o hash da senha
                    $senhaHash = password_hash(
                        $senha,
                        PASSWORD_DEFAULT
                    );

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

                    // Redireciona para o login após o cadastro
                    header('Location: login_cliente.php?sucesso=cadastro');
                    exit;
                }

            } catch (PDOException $e) {

                // Registra o erro técnico no servidor
                error_log($e->getMessage());

                $erro = 'Não foi possível realizar o cadastro. Tente novamente.';
            }
        }
    }
}

?>

<!DOCTYPE html>
<html lang="pt-br">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Cadastro - Cliente | PetCare</title>

    <link rel="stylesheet" href="../style/cadastros.css">
</head>

<body>

    <!-- NAVBAR -->
    <header>

        <div class="logotipo">
            <img src="../imagens/logo.navbar.png" alt="Logo PetCare">
        </div>

        <nav>
            <ul>
                <li><a href="../html/home.html">Início</a></li>
                <li><a href="../html/home.html#servicos">Serviços</a></li>
                <li><a href="../html/sobrenos.html">Sobre nós</a></li>
                <li><a href="../html/suporte.html">Suporte</a></li>
            </ul>
        </nav>

    </header>

    <!-- PÁGINA DE CADASTRO -->
    <main class="cadastro-pagina">

        <section class="cadastro-card">

            <!-- IMAGEM -->
            <div class="cadastro-imagem">
                <img
                    src="../imagens/cadastros.png"
                    alt="Cachorro e gato juntos"
                >
            </div>

            <!-- CONTEÚDO DO CADASTRO -->
            <div class="cadastro-conteudo">

                <div class="cadastro-logo">
                    <img
                        src="../imagens/logo.navbar.png"
                        alt="PetCare"
                    >
                </div>

                <div class="cadastro-cabecalho">
                    <h1>Crie A Sua Conta, Cliente!</h1>

                    <p>
                        Preencha os dados para criar a sua conta
                    </p>
                </div>

              <!-- MENSAGEM DE SUCESSO -->

<?php if ($sucesso !== ''): ?>

    <p class="mensagem-sucesso" role="status">
        <?= htmlspecialchars($sucesso, ENT_QUOTES, 'UTF-8') ?>
    </p>

<?php endif; ?>

                <!-- FORMULÁRIO -->
                <form
                    class="cadastro-formulario"
                    id="form-cadastro-cliente"
                    action=""
                    method="POST"
                >

                    <!-- NOME -->
                    <div class="cadastro-campo">

                        <label for="nome">Nome Completo</label>

                        <input
                            type="text"
                            id="nome"
                            name="nome"
                            placeholder="Digite seu nome"
                            autocomplete="name"
                            value="<?= htmlspecialchars($_POST['nome'] ?? '', ENT_QUOTES, 'UTF-8') ?>"
                            required
                        >

                    </div>

                    <!-- E-MAIL -->
                    <div class="cadastro-campo">

                        <label for="email">E-mail</label>

                        <input
                            type="email"
                            id="email"
                            name="email"
                            placeholder="Digite seu email"
                            autocomplete="email"
                            value="<?= htmlspecialchars($_POST['email'] ?? '', ENT_QUOTES, 'UTF-8') ?>"
                            required
                        >

                    </div>

                    <!-- CPF E DATA DE NASCIMENTO -->
                    <div class="cadastro-linha">

                        <div class="cadastro-campo">

                            <label for="cpf">CPF</label>

                            <input
                                type="text"
                                id="cpf"
                                name="cpf"
                                placeholder="000.000.000-00"
                                inputmode="numeric"
                                maxlength="14"
                                autocomplete="off"
                                value="<?= htmlspecialchars($_POST['cpf'] ?? '', ENT_QUOTES, 'UTF-8') ?>"
                                required
                            >

                        </div>

                        <div class="cadastro-campo">

                            <label for="nascimento">Data de Nascimento</label>

                            <input
                                type="text"
                                id="nascimento"
                                name="nascimento"
                                placeholder="DD/MM/AAAA"
                                inputmode="numeric"
                                maxlength="10"
                                autocomplete="bday"
                                value="<?= htmlspecialchars($_POST['nascimento'] ?? '', ENT_QUOTES, 'UTF-8') ?>"
                                required
                            >

                        </div>

                    </div>

                    <!-- SENHA E CONFIRMAÇÃO -->
                    <div class="cadastro-linha">

                        <!-- SENHA -->
                        <div class="cadastro-campo">

                            <label for="senha">Senha</label>

                            <div class="campo-senha">

                                <input
                                    type="password"
                                    id="senha"
                                    name="senha"
                                    placeholder="Digite sua senha"
                                    autocomplete="new-password"
                                    minlength="8"
                                    maxlength="72"
                                    required
                                >

                                <button
                                    type="button"
                                    class="mostrar-senha"
                                    data-alvo="senha"
                                    aria-label="Mostrar senha"
                                    aria-pressed="false"
                                >

                                    <svg
                                        xmlns="http://www.w3.org/2000/svg"
                                        width="16"
                                        height="16"
                                        viewBox="0 0 24 24"
                                        fill="none"
                                        stroke="currentColor"
                                        stroke-width="2"
                                        stroke-linecap="round"
                                        stroke-linejoin="round"
                                        aria-hidden="true"
                                    >
                                        <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/>
                                        <circle cx="12" cy="12" r="3"/>
                                        <line
                                            class="risco-olho"
                                            x1="3"
                                            y1="3"
                                            x2="21"
                                            y2="21"
                                        />
                                    </svg>

                                </button>

                            </div>

                        </div>

                        <!-- CONFIRMAÇÃO DA SENHA -->
                        <div class="cadastro-campo">

                            <label for="confirmar-senha">
                                Confirmação de Senha
                            </label>

                            <div class="campo-senha">

                                <input
                                    type="password"
                                    id="confirmar-senha"
                                    name="confirmar-senha"
                                    placeholder="Confirme sua senha"
                                    autocomplete="new-password"
                                    minlength="8"
                                    maxlength="72"
                                    required
                                >

                                <button
                                    type="button"
                                    class="mostrar-senha"
                                    data-alvo="confirmar-senha"
                                    aria-label="Mostrar confirmação de senha"
                                    aria-pressed="false"
                                >

                                    <svg
                                        xmlns="http://www.w3.org/2000/svg"
                                        width="16"
                                        height="16"
                                        viewBox="0 0 24 24"
                                        fill="none"
                                        stroke="currentColor"
                                        stroke-width="2"
                                        stroke-linecap="round"
                                        stroke-linejoin="round"
                                        aria-hidden="true"
                                    >
                                        <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/>
                                        <circle cx="12" cy="12" r="3"/>
                                        <line
                                            class="risco-olho"
                                            x1="3"
                                            y1="3"
                                            x2="21"
                                            y2="21"
                                        />
                                    </svg>

                                </button>

                            </div>

                        </div>

                    </div>

                    <!-- BOTÃO E LINK DE LOGIN -->
                    <div class="cadastro-acoes">

                        <button
                            type="submit"
                            class="cadastro-botao"
                        >
                            Cadastrar
                        </button>

                        <p class="cadastro-login">
                            Já possui conta?

                            <a href="login_cliente.php">
                                Faça o login
                            </a>
                        </p>

                    </div>

                </form>

            </div>

        </section>

    </main>

    <!-- FOOTER -->
    <footer>

        <div class="footer-logo">

            <img src="../imagens/logo_footer.png" alt="Logo PetCare">

            <p>
                Desde 2007 ajudando milhares de cachorros e gatos
                por todo o Brasil.
            </p>

        </div>

        <div class="footer-links">

            <h3>Páginas</h3>

            <a href="../html/home.html">Início</a>
            <a href="../html/home.html#servicos">Serviços</a>
            <a href="../html/sobrenos.html">Sobre nós</a>
            <a href="../html/suporte.html">Suporte</a>

        </div>

        <div class="footer-contato">

            <h3>Contato</h3>

            <span>
                <img src="../imagens/icon_whatsapp.png" alt="WhatsApp">
            </span>

                 <p>
    <a href="https://wa.me/5512991821912"
       target="_blank"
       rel="noopener noreferrer"
       style="color: inherit; text-decoration: none;">
        (12) 99182-1912
    </a>
<p>
    <a
        href="https://mail.google.com/mail/?view=cm&fs=1&to=petcareclinica18@gmail.com&su=Contato%20-%20PetCare"
        target="_blank"
        rel="noopener noreferrer"
        style="color: inherit; text-decoration: none;"
    >
        petcareclinica18@gmail.com
    </a>
</p>
            <p>Caçapava - SP</p>

        </div>

        <div class="premio">

            <span>
                <img src="../imagens/selo.png" alt="Selo">
            </span>

            <span>
                <img src="../imagens/melhor.png" alt="Melhores Planos Pet">
            </span>

            <p>
                Planos de saúde Pet<br>
                2025, 2023 e 2022
            </p>

        </div>

    </footer>

    <script src="../java/cadastros.js"></script>

</body>
</html>
