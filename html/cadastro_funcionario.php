<?php
require_once __DIR__ . '/../php/conexao.php';

$erro = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    // RECEBER OS DADOS DO FORMULÁRIO
    $nome = is_string($_POST['nome'] ?? null)
        ? trim($_POST['nome'])
        : '';

    $email = is_string($_POST['email'] ?? null)
        ? trim($_POST['email'])
        : '';

    $cpfRecebido = is_string($_POST['cpf'] ?? null)
        ? $_POST['cpf']
        : '';

    $cpf = preg_replace('/\D/', '', $cpfRecebido);

    $nascimento = is_string($_POST['nascimento'] ?? null)
        ? trim($_POST['nascimento'])
        : '';

    $senha = is_string($_POST['senha'] ?? null)
        ? $_POST['senha']
        : '';

    $confirmarSenha = is_string($_POST['confirmar-senha'] ?? null)
        ? $_POST['confirmar-senha']
        : '';

    $idCargo = filter_input(
        INPUT_POST,
        'id_cargo',
        FILTER_VALIDATE_INT
    );

    // VALIDAR OS TIPOS DOS DADOS RECEBIDOS
    if (
        !is_string($_POST['nome'] ?? null) ||
        !is_string($_POST['email'] ?? null) ||
        !is_string($_POST['cpf'] ?? null) ||
        !is_string($_POST['nascimento'] ?? null) ||
        !is_string($_POST['senha'] ?? null) ||
        !is_string($_POST['confirmar-senha'] ?? null)
    ) {
        $erro = 'Dados inválidos. Confira os campos e tente novamente.';

    } elseif (
        $nome === '' ||
        mb_strlen($nome) > 150 ||
        !filter_var($email, FILTER_VALIDATE_EMAIL) ||
        strlen($email) > 150 ||
        strlen($cpf) !== 11
    ) {
        $erro = 'Confira o nome, e-mail e CPF informados.';

    } elseif (
        strlen($senha) < 8 ||
        strlen($senha) > 72
    ) {
        $erro = 'A senha deve ter entre 8 e 72 caracteres.';

    } elseif ($senha !== $confirmarSenha) {
        $erro = 'As senhas não coincidem.';

    } else {

        // VALIDAR A DATA DE NASCIMENTO
        $data = DateTime::createFromFormat(
            '!d/m/Y',
            $nascimento
        );

        $errosData = DateTime::getLastErrors();

        $dataValida = $data !== false
            && $data->format('d/m/Y') === $nascimento
            && (
                $errosData === false ||
                (
                    $errosData['warning_count'] === 0 &&
                    $errosData['error_count'] === 0
                )
            );

        if (!$dataValida) {
            $erro = 'Informe uma data de nascimento válida no formato DD/MM/AAAA.';

        } elseif ($data > new DateTime('today')) {
            $erro = 'A data de nascimento não pode estar no futuro.';

        } elseif (!$idCargo || $idCargo <= 1) {
            // Bloqueia id_cargo <= 0 e também id_cargo === 1 (Administrador)
            $erro = 'Selecione um cargo válido.';

        } else {

            try {

                // VERIFICAR SE O CARGO EXISTE, ESTÁ ATIVO E NÃO É ADMIN
                $consultaCargo = $pdo->prepare(
                    'SELECT id_cargo
                     FROM cargos
                     WHERE id_cargo = :id_cargo
                       AND id_cargo <> 1
                       AND ativo = 1'
                );

                $consultaCargo->execute([
                    ':id_cargo' => $idCargo
                ]);

                if (!$consultaCargo->fetch(PDO::FETCH_ASSOC)) {

                    $erro = 'O cargo selecionado não está disponível para cadastro.';

                } else {

                    // VERIFICAR SE O E-MAIL OU CPF JÁ EXISTEM
                    $consulta = $pdo->prepare(
                        'SELECT id_funcionario
                         FROM funcionarios
                         WHERE email = :email OR cpf = :cpf
                         LIMIT 1'
                    );

                    $consulta->execute([
                        ':email' => $email,
                        ':cpf' => $cpf
                    ]);

                    if ($consulta->fetch(PDO::FETCH_ASSOC)) {

                        $erro = 'Já existe um funcionário cadastrado com esse e-mail ou CPF.';

                    } else {

                        // GERAR O HASH DA SENHA
                        $senhaHash = password_hash(
                            $senha,
                            PASSWORD_DEFAULT
                        );

                        // CONVERTER A DATA PARA O FORMATO DO BANCO
                        $dataBanco = $data->format('Y-m-d');

                        // CADASTRAR O FUNCIONÁRIO
                        $sql = 'INSERT INTO funcionarios
                                (
                                    nome,
                                    email,
                                    cpf,
                                    data_nascimento,
                                    id_cargo,
                                    senha_hash
                                )
                                VALUES
                                (
                                    :nome,
                                    :email,
                                    :cpf,
                                    :nascimento,
                                    :id_cargo,
                                    :senha_hash
                                )';

                        $stmt = $pdo->prepare($sql);

                        $stmt->execute([
                            ':nome' => $nome,
                            ':email' => $email,
                            ':cpf' => $cpf,
                            ':nascimento' => $dataBanco,
                            ':id_cargo' => $idCargo,
                            ':senha_hash' => $senhaHash
                        ]);

                        // REDIRECIONAR APÓS O CADASTRO
                        header(
                            'Location: login_funcionario.php?sucesso=cadastro'
                        );
                        exit;
                    }
                }

            } catch (PDOException $e) {

                error_log($e->getMessage());

                $erro = 'Não foi possível realizar o cadastro. Confira os dados e tente novamente.';
            }
        }
    }
}

// BUSCAR APENAS OS CARGOS OPERACIONAIS (EXCLUI ADMINISTRADOR id_cargo = 1)
try {

    $consultaCargos = $pdo->query(
        'SELECT id_cargo, nome
         FROM cargos
         WHERE id_cargo <> 1
           AND ativo = 1
         ORDER BY nome'
    );

    $cargos = $consultaCargos->fetchAll(PDO::FETCH_ASSOC);

} catch (PDOException $e) {

    error_log($e->getMessage());

    $cargos = [];

    if ($erro === '') {
        $erro = 'Não foi possível carregar os cargos. Tente novamente mais tarde.';
    }
}
?>

<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Cadastro - Funcionário | PetCare</title>

    <link rel="stylesheet" href="../style/cadastros.css">
</head>

<body>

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

<main class="cadastro-pagina">

    <section class="cadastro-card">

        <div class="cadastro-imagem">
            <img src="../imagens/cadastros.png" alt="Cachorro e gato juntos">
        </div>

        <div class="cadastro-conteudo">

            <div class="cadastro-logo">
                <img src="../imagens/logo.navbar.png" alt="PetCare">
            </div>

            <div class="cadastro-cabecalho">
                <h1>Crie A Sua Conta, Funcionário!</h1>
                <p>Preencha os dados para criar a sua conta</p>
            </div>

            <?php if ($erro !== ''): ?>

                <p class="mensagem-erro" role="alert">
                    <?= htmlspecialchars($erro, ENT_QUOTES, 'UTF-8') ?>
                </p>

            <?php endif; ?>

            <form
                class="cadastro-formulario"
                id="form-funcionario"
                action="cadastro_funcionario.php"
                method="post"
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
                        maxlength="150"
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
                        placeholder="Digite seu e-mail"
                        autocomplete="email"
                        maxlength="150"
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
                            value="<?= htmlspecialchars($_POST['nascimento'] ?? '', ENT_QUOTES, 'UTF-8') ?>"
                            required
                        >

                    </div>

                </div>

                <!-- CARGO E SENHA -->
                <div class="cadastro-linha">

                    <div class="cadastro-campo">

                        <label for="cargo">Cargo</label>

                        <select id="cargo" name="id_cargo" required>

                            <option
                                value=""
                                disabled
                                <?= empty($_POST['id_cargo']) ? 'selected' : '' ?>
                            >
                                Selecione seu cargo
                            </option>

                            <?php foreach ($cargos as $cargo): ?>

                                <option
                                    value="<?= (int) $cargo['id_cargo'] ?>"
                                    <?= (string)($_POST['id_cargo'] ?? '') === (string)$cargo['id_cargo'] ? 'selected' : '' ?>
                                >
                                    <?= htmlspecialchars($cargo['nome'], ENT_QUOTES, 'UTF-8') ?>
                                </option>

                            <?php endforeach; ?>

                        </select>

                    </div>

                    <!-- SENHA COM BOTÃO MOSTRAR/OCULTAR -->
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

                </div>

                <!-- CONFIRMAÇÃO DE SENHA -->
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

                <!-- BOTÃO E LOGIN -->
                <div class="cadastro-acoes">

                    <button type="submit" class="cadastro-botao">
                        Cadastrar
                    </button>

                    <p class="cadastro-login">
                        Já possui conta?
                        <a href="login_funcionario.php">Faça o login</a>
                    </p>

                </div>

            </form>

        </div>

    </section>

</main>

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

    <div class="premio">

        <span>
            <img src="../imagens/selo.png" alt="Selo">
        </span>

        <span>
            <img src="../imagens/melhor.png" alt="Melhores Planos Pet">
        </span>

        <p>Planos de saúde Pet<br>2025, 2023 e 2022</p>

    </div>

</footer>

<script src="../java/cadastros.js"></script>

</body>
</html>