<?php

session_start();

require_once __DIR__ . '/../php/conexao.php';

$erro = '';
$sucesso = '';

/* Se o funcionário já estiver autenticado, abre o dashboard */
if (
    isset($_SESSION['tipo_usuario'], $_SESSION['funcionario_id']) &&
    $_SESSION['tipo_usuario'] === 'funcionario'
) {
    header('Location: ../html/dashboard_funcionario.php');
    exit;
}

/* Mensagem de cadastro */
if (($_GET['sucesso'] ?? '') === 'cadastro') {
    $sucesso = 'Cadastro realizado com sucesso! Entre com seus dados.';
}

/* Processar o formulário */
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $email = $_POST['email'] ?? '';
    $senha = $_POST['senha'] ?? '';

    if (!is_string($email) || !is_string($senha)) {

        $erro = 'E-mail ou senha inválidos.';

    } elseif (
        trim($email) === '' ||
        $senha === '' ||
        strlen($email) > 150 ||
        strlen($senha) > 72 ||
        !filter_var(trim($email), FILTER_VALIDATE_EMAIL)
    ) {

        $erro = 'E-mail ou senha inválidos.';

    } else {

        try {

            /*
             * Busca o funcionário pelo e-mail.
             * O nome do cargo vem da tabela cargos.
             */
            $sql = "
                SELECT
                    f.id_funcionario,
                    f.nome,
                    f.email,
                    f.senha_hash,
                    f.id_cargo,
                    c.nome AS cargo
                FROM funcionarios f
                LEFT JOIN cargos c
                    ON c.id_cargo = f.id_cargo
                WHERE f.email = :email
                LIMIT 1
            ";

            $stmt = $pdo->prepare($sql);

            $stmt->execute([
                ':email' => trim($email)
            ]);

            $funcionario = $stmt->fetch(PDO::FETCH_ASSOC);

            /* Validar a senha usando o hash do banco */
            if (
                $funcionario &&
                isset($funcionario['senha_hash']) &&
                password_verify($senha, $funcionario['senha_hash'])
            ) {

                /* Criar uma nova sessão autenticada */
                session_regenerate_id(true);

                $idFuncionario = (int) $funcionario['id_funcionario'];
                $idCargo = (int) ($funcionario['id_cargo'] ?? 0);

                $_SESSION['funcionario_id'] = $idFuncionario;
                $_SESSION['id_funcionario'] = $idFuncionario;

                $_SESSION['funcionario_nome'] = $funcionario['nome'];
                $_SESSION['nome'] = $funcionario['nome'];

                $_SESSION['funcionario_email'] = $funcionario['email'];

                $_SESSION['id_cargo'] = $idCargo;
                $_SESSION['funcionario_id_cargo'] = $idCargo;

                $_SESSION['funcionario_cargo'] =
                    $funcionario['cargo'] ?? 'Funcionário';
                $_SESSION['cargo'] =
                    $funcionario['cargo'] ?? 'Funcionário';

                $_SESSION['tipo_usuario'] = 'funcionario';

                /* Ir para o dashboard dentro da pasta html */
                header('Location: ../html/dashboard_funcionario.php');
                exit;

            } else {

                $erro = 'E-mail ou senha inválidos.';
            }

        } catch (PDOException $e) {

            error_log('Erro no login do funcionário: ' . $e->getMessage());

            $erro = 'Não foi possível realizar o login. Verifique a estrutura das tabelas do banco.';
        }
    }
}
?>


<!DOCTYPE html>
<html lang="pt-BR">

<head>

    <meta charset="UTF-8">

    <meta
        name="viewport"
        content="width=device-width, initial-scale=1.0"
    >

    <title>Login - Funcionário | PetCare</title>

    <!-- CSS COMPARTILHADO -->
    <link rel="stylesheet" href="../style/cadastros.css">

    <!-- CSS EXCLUSIVO DO LOGIN -->
    <link rel="stylesheet" href="../style/logins.css">

</head>

<body>

    <!-- NAVBAR -->
    <header>

        <div class="logotipo">

            <img
                src="../imagens/logo.navbar.png"
                alt="Logo PetCare"
            >

        </div>

        <nav>

            <ul>

                <li>
                    <a href="../html/home.html">Início</a>
                </li>

                <li>
                    <a href="../html/home.html#servicos">
                        Serviços
                    </a>
                </li>

                <li>
                    <a href="../html/sobrenos.html">
                        Sobre nós
                    </a>
                </li>

                <li>
                    <a href="../html/suporte.html">
                        Suporte
                    </a>
                </li>

            </ul>

        </nav>

    </header>

    <!-- PÁGINA DE LOGIN DO FUNCIONÁRIO -->
    <main class="cadastro-pagina">

        <section class="cadastro-card">

            <!-- IMAGEM -->
            <div class="cadastro-imagem">

                <img
                    src="../imagens/logins.png"
                    alt="Cachorro e gato juntos"
                >

            </div>

            <!-- CONTEÚDO DO LOGIN -->
            <div class="cadastro-conteudo login-conteudo">

                <!-- LOGO -->
                <div class="cadastro-logo">

                    <img
                        src="../imagens/logo.navbar.png"
                        alt="PetCare"
                    >

                </div>

                <!-- TÍTULO -->
                <div class="cadastro-cabecalho">

                    <h1>
                        Entre Na Sua Conta, Funcionário!
                    </h1>

                    <p>
                        Faça o login para conseguir acessar
                        a sua conta.
                    </p>

                </div>

                <!-- MENSAGEM DE SUCESSO -->
                <?php if ($sucesso !== ''): ?>

                    <p class="mensagem-sucesso" role="status">

                        <?= htmlspecialchars(
                            $sucesso,
                            ENT_QUOTES,
                            'UTF-8'
                        ) ?>

                    </p>

                <?php endif; ?>

                <!-- MENSAGEM DE ERRO -->
                <?php if ($erro !== ''): ?>

                    <p class="mensagem-erro" role="alert">

                        <?= htmlspecialchars(
                            $erro,
                            ENT_QUOTES,
                            'UTF-8'
                        ) ?>

                    </p>

                <?php endif; ?>

                <!-- FORMULÁRIO DE LOGIN -->
                <form
                    class="cadastro-formulario login-formulario"
                    id="form-login-funcionario"
                    action="login_funcionario.php"
                    method="post"
                >

                    <!-- E-MAIL -->
                    <div class="cadastro-campo">

                        <label for="email">
                            E-mail
                        </label>

                        <input
                            type="email"
                            id="email"
                            name="email"
                            placeholder="Digite seu e-mail"
                            autocomplete="email"
                            maxlength="150"
                            value="<?= htmlspecialchars(
                                $_POST['email'] ?? '',
                                ENT_QUOTES,
                                'UTF-8'
                            ) ?>"
                            required
                        >

                    </div>

                    <!-- SENHA COM OPÇÃO DE MOSTRAR E OCULTAR -->
                    <div class="cadastro-campo">

                        <label for="senha">
                            Senha
                        </label>

                        <div class="campo-senha">

                            <input
                                type="password"
                                id="senha"
                                name="senha"
                                placeholder="Digite sua senha"
                                autocomplete="current-password"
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

                    <!-- ESQUECI MINHA SENHA -->
                    <div class="login-esqueci">

                        <a href="recup_senha.html?tipo=funcionario">Esqueci minha senha</a>

                    </div>

                    <!-- BOTÃO ENTRAR E LINK DE CADASTRO -->
                    <div class="cadastro-acoes login-acoes">

                        <button
                            type="submit"
                            class="cadastro-botao"
                        >
                            Entrar
                        </button>

                        <p class="cadastro-login">

                            Não possui conta?

                            <a href="cadastro_funcionario.php">
                                Cadastre-se
                            </a>

                        </p>

                    </div>

                </form>

            </div>

        </section>

    </main>

    <!-- FOOTER -->
    <footer>

        <!-- LOGO -->
        <div class="footer-logo">

            <img
                src="../imagens/logo_footer.png"
                alt="Logo PetCare"
            >

            <p>
                Desde 2007 ajudando milhares de
                cachorros e gatos por todo o Brasil.
            </p>

        </div>

        <!-- LINKS -->
        <div class="footer-links">

            <h3>Páginas</h3>

            <a href="../html/home.html">
                Início
            </a>

            <a href="../html/home.html#servicos">
                Serviços
            </a>

            <a href="../html/sobrenos.html">
                Sobre nós
            </a>

            <a href="../html/suporte.html">
                Suporte
            </a>

        </div>

        <!-- CONTATO -->
        <div class="footer-contato">

            <h3>Contato</h3>

            <span>

                <img
                    src="../imagens/icon_whatsapp.png"
                    alt="WhatsApp"
                >

            </span>

            <p>
                <a href="https://wa.me/5512991821912"
                   target="_blank"
                   rel="noopener noreferrer"
                   style="color: inherit; text-decoration: none;">
                    (12) 99182-1912
                </a>
            </p>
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

        <!-- PRÊMIO -->
        <div class="premio">

            <span>

                <img
                    src="../imagens/selo.png"
                    alt="Selo"
                >

            </span>

            <span>

                <img
                    src="../imagens/melhor.png"
                    alt="Melhores Planos Pet"
                >

            </span>

            <p>
                Planos de saúde Pet<br>
                2025, 2023 e 2022
            </p>

        </div>

    </footer>

    <!-- JAVASCRIPT DO LOGIN -->
    <script src="../java/logins.js"></script>

</body>

</html>