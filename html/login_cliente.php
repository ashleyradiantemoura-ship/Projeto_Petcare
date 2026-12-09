
<?php

session_start();

// Conexão com o banco de dados.
require_once __DIR__ . '/../php/conexao.php';

// Variável para exibir mensagens de erro.
$erro = '';

// Verifica se o formulário foi enviado.
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    // Recebe os dados do formulário.
    $email = trim($_POST['email'] ?? '');
    $senha = $_POST['senha'] ?? '';

    // Verifica se os campos foram preenchidos.
    if ($email === '' || $senha === '') {

        $erro = 'Preencha todos os campos.';

    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {

        $erro = 'Digite um e-mail válido.';

    } else {

        try {

            // Procura o cliente no banco de dados.
            $sql = 'SELECT id_cliente, nome, email, senha_hash
                    FROM clientes
                    WHERE email = :email
                    LIMIT 1';

            $consulta = $pdo->prepare($sql);

            $consulta->execute([
                ':email' => $email
            ]);

            $cliente = $consulta->fetch(PDO::FETCH_ASSOC);

            // Verifica se o cliente existe e se a senha está correta.
            if (
                $cliente &&
                !empty($cliente['senha_hash']) &&
                password_verify($senha, $cliente['senha_hash'])
            ) {

                // Gera um novo identificador para a sessão.
                session_regenerate_id(true);

                // Armazena os dados do cliente conectado.
                $_SESSION['id_cliente'] = (int) $cliente['id_cliente'];
                $_SESSION['cliente_id'] = (int) $cliente['id_cliente'];

                $_SESSION['nome_cliente'] = $cliente['nome'];
                $_SESSION['cliente_nome'] = $cliente['nome'];
                $_SESSION['nome'] = $cliente['nome'];

                $_SESSION['email_cliente'] = $cliente['email'];
                $_SESSION['tipo_usuario'] = 'cliente';
                $_SESSION['cargo'] = 'Cliente';

                // Redireciona para o dashboard do cliente.
                header('Location: ../html/dashboard_cliente.php');
                exit;

            } else {

                // Mensagem genérica para dados incorretos.
                $erro = 'E-mail ou senha incorretos.';

            }

        } catch (PDOException $e) {

            // Registra o erro técnico no log do servidor.
            error_log($e->getMessage());

            $erro = 'Não foi possível realizar o login. Tente novamente.';

        }
    }
}

?>

<!DOCTYPE html>
<html lang="pt-br">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Login - Cliente | PetCare</title>

    <!-- CSS compartilhado -->
    <link rel="stylesheet" href="../style/cadastros.css">

    <!-- CSS exclusivo do login -->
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


    <!-- PÁGINA DE LOGIN DO CLIENTE -->

    <main class="cadastro-pagina">

        <section class="cadastro-card">

            <!-- IMAGEM ESQUERDA -->

            <div class="cadastro-imagem">

                <img
                    src="../imagens/logins.png"
                    alt="Cachorro e gato juntos"
                >

            </div>


            <!-- CONTEÚDO DIREITA -->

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
                        Entre Na Sua Conta, Cliente!
                    </h1>

                    <p>
                        Faça o login para conseguir acessar
                        a sua conta.
                    </p>

                </div>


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


                <!-- FORMULÁRIO -->

                <form
                    class="cadastro-formulario login-formulario"
                    id="form-login-cliente"
                    action=""
                    method="POST"
                >

                    <!-- EMAIL -->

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
                            value="<?= htmlspecialchars(
                                $_POST['email'] ?? '',
                                ENT_QUOTES,
                                'UTF-8'
                            ) ?>"
                            required
                        >

                    </div>


                    <!-- SENHA -->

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


                    <!-- ESQUECI A SENHA -->

                    <div class="login-esqueci">

                     
<a href="recup_senha.html?tipo=cliente">Esqueci minha senha</a>

                    </div>


                    <!-- BOTÃO ENTRAR E CADASTRO -->

                    <div class="cadastro-acoes login-acoes">

                        <button
                            type="submit"
                            class="cadastro-botao"
                        >
                            Entrar
                        </button>

                        <p class="cadastro-login">

                            Não possui conta?

                            <a href="cadastro_cliente.php">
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


        <!-- PRÊMIOS -->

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
                Planos de saúde Pet
                2025, 2023 e 2022
            </p>

        </div>

    </footer>

    <!-- JavaScript do login -->
    <script src="../java/logins.js"></script>

</body>
</html>
