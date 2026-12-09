<?php

/* SESSÃO, CONEXÃO E FUNÇÕES DE SEGURANÇA*/

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../php/conexao.php';

if (!function_exists('escaparNavbar')) {
    function escaparNavbar($valor): string
    {
        return htmlspecialchars(
            (string) ($valor ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );
    }
}

if (!function_exists('resolverFotoNavbarAvisos')) {
    function resolverFotoNavbarAvisos(?string $caminho): string
    {
        $caminho = trim((string) $caminho);

        if ($caminho === '') {
            return '../imagens/icon_perfil.png';
        }

        if (
            preg_match('#^(https?:)?//#i', $caminho) ||
            str_starts_with($caminho, 'data:')
        ) {
            return $caminho;
        }

        if (
            str_starts_with($caminho, '../') ||
            str_starts_with($caminho, './') ||
            str_starts_with($caminho, '/')
        ) {
            return $caminho;
        }

        return '../' . ltrim($caminho, '/');
    }
}

/*  IDENTIFICAR O USUÁRIO */

$idCliente = $_SESSION['cliente_id']
    ?? $_SESSION['id_cliente']
    ?? null;

$idFuncionario = $_SESSION['funcionario_id']
    ?? $_SESSION['id_funcionario']
    ?? null;

$tipoSessao = strtolower(trim((string) (
    $_SESSION['tipo_usuario']
    ?? $_SESSION['tipo_conta']
    ?? ''
)));

if ($tipoSessao === '') {
    if (!empty($idFuncionario)) {
        $tipoSessao = 'funcionario';
    } elseif (!empty($idCliente)) {
        $tipoSessao = 'cliente';
    }
}

$ehFuncionario = in_array(
    $tipoSessao,
    ['funcionario', 'funcionário', 'administrador', 'admin'],
    true
);

$ehCliente = ($tipoSessao === 'cliente');

/*  CONFIGURAR LINKS E DADOS INICIAIS */

$fotoPerfilSessao = (string) ($_SESSION['foto_perfil'] ?? '');

if ($ehFuncionario) {
    $idUsuario = $idFuncionario;

    $linkDashboard = 'dashboard_funcionario.php';
    $linkAgenda = 'agenda_funcionario.php';
    $linkPets = 'pets.php';
    $linkPerfil = '../php/perfil.php';

    $nomeUsuario = $_SESSION['funcionario_nome']
        ?? $_SESSION['nome']
        ?? 'Funcionário';

    $cargoUsuario = $_SESSION['funcionario_cargo']
        ?? $_SESSION['cargo']
        ?? 'Funcionário';

} elseif ($ehCliente) {
    $idUsuario = $idCliente;

    $linkDashboard = 'dashboard_cliente.php';
    $linkAgenda = 'agendamento_cliente.php';
    $linkPets = 'meus_pets.php';
    $linkPerfil = '../php/perfil.php';

    $nomeUsuario = $_SESSION['cliente_nome']
        ?? $_SESSION['nome']
        ?? 'Cliente';

    $cargoUsuario = 'Cliente';

} else {
    header('Location: login.html');
    exit;
}

$linkAvisos = 'avisos.php';

/* VALIDAR IDENTIFICAÇÃO */

if (empty($idUsuario)) {
    header('Location: login.html');
    exit;
}

/*  BUSCAR USUÁRIO NO BANCO*/

try {
    if ($ehFuncionario) {
        $temColunaFoto = (bool) $pdo
            ->query("SHOW COLUMNS FROM funcionarios LIKE 'foto_perfil'")
            ->fetch();

        $campoFoto = $temColunaFoto ? ', f.foto_perfil' : '';

        $sql = "
            SELECT
                f.id_funcionario,
                f.nome,
                f.email,
                f.ativo,
                c.nome AS cargo
                {$campoFoto}
            FROM funcionarios f
            LEFT JOIN cargos c
                ON c.id_cargo = f.id_cargo
            WHERE f.id_funcionario = :id
            LIMIT 1
        ";

        $stmt = $pdo->prepare($sql);
        $stmt->execute([
            'id' => (int) $idUsuario
        ]);

        $usuarioBanco = $stmt->fetch(PDO::FETCH_ASSOC);

        if (
            !$usuarioBanco ||
            (
                isset($usuarioBanco['ativo']) &&
                (int) $usuarioBanco['ativo'] !== 1
            )
        ) {
            session_unset();
            session_destroy();

            header('Location: login.html');
            exit;
        }

        $nomeUsuario = $usuarioBanco['nome']
            ?: 'Funcionário';

        $cargoUsuario = $usuarioBanco['cargo']
            ?: 'Funcionário';

        if (!empty($usuarioBanco['foto_perfil'])) {
            $fotoPerfilSessao = (string) $usuarioBanco['foto_perfil'];
            $_SESSION['foto_perfil'] = $fotoPerfilSessao;
        }

        $_SESSION['funcionario_id'] =
            (int) $usuarioBanco['id_funcionario'];

        $_SESSION['funcionario_nome'] = $nomeUsuario;
        $_SESSION['funcionario_email'] = $usuarioBanco['email'];
        $_SESSION['funcionario_cargo'] = $cargoUsuario;
        $_SESSION['tipo_usuario'] = 'funcionario';

    } else {
        $temColunaFoto = (bool) $pdo
            ->query("SHOW COLUMNS FROM clientes LIKE 'foto_perfil'")
            ->fetch();

        $campoFoto = $temColunaFoto ? ', foto_perfil' : '';

        $sql = "
            SELECT id_cliente, nome{$campoFoto}
            FROM clientes
            WHERE id_cliente = :id
            LIMIT 1
        ";

        $stmt = $pdo->prepare($sql);
        $stmt->execute([
            'id' => (int) $idUsuario
        ]);

        $usuarioBanco = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$usuarioBanco) {
            session_unset();
            session_destroy();

            header('Location: login.html');
            exit;
        }

        $nomeUsuario = $usuarioBanco['nome']
            ?: 'Cliente';

        $cargoUsuario = 'Cliente';

        if (!empty($usuarioBanco['foto_perfil'])) {
            $fotoPerfilSessao = (string) $usuarioBanco['foto_perfil'];
            $_SESSION['foto_perfil'] = $fotoPerfilSessao;
        }

        $_SESSION['cliente_id'] =
            (int) $usuarioBanco['id_cliente'];

        $_SESSION['cliente_nome'] = $nomeUsuario;
        $_SESSION['tipo_usuario'] = 'cliente';
    }

} catch (PDOException $e) {
    error_log(
        'Erro ao carregar usuário na página de avisos: '
        . $e->getMessage()
    );
}

/* GARANTIR VALORES PARA A PÁGINA*/

$nomeUsuario = $nomeUsuario ?: 'Usuário';
$fotoPerfilNavbar = resolverFotoNavbarAvisos($fotoPerfilSessao);
$temFotoPersonalizada = ($fotoPerfilNavbar !== '../imagens/icon_perfil.png');

if (!$ehFuncionario) {
    $cargoUsuario = 'Cliente';
} else {
    $cargoUsuario = $cargoUsuario ?: 'Funcionário';
}
?>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Avisos | PetCare Clínica</title>

    <link rel="stylesheet" href="../style/avisos.css">
    <link rel="stylesheet" href="../style/notificacoes_navbar.css">
    <link
        rel="stylesheet"
        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"
    >
    <style>
        .icone-perfil.tem-foto {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            object-fit: cover;
            object-position: center;
        }
    </style>
</head>

<body>

    <!-- NAVBAR -->

<header class="navbar">

    <div class="lado-esquerdo">

        <button
            type="button"
            class="menu-btn"
            id="abrirMenu"
            aria-label="Abrir menu"
            aria-expanded="false"
            aria-controls="menuLateral"
        >☰</button>

        <span class="titulo-navbar">Avisos</span>

    </div>

    <div class="usuario">

        <button
            type="button"
            class="botao-notificacao"
            aria-label="Notificações"
        >
            <img src="../imagens/icon_notifica.png" alt="">
        </button>

        <div class="dados-usuario">

            <img
                class="icone-perfil<?= $temFotoPersonalizada ? ' tem-foto' : '' ?>"
                src="<?= escaparNavbar($fotoPerfilNavbar) ?>"
                alt="Perfil"
                onerror="this.onerror=null;this.src='../imagens/icon_perfil.png';this.classList.remove('tem-foto');"
            >

            <div class="informacoes-usuario">

                <span
                    id="nomeUsuario"
                    class="nome-usuario"
                    role="button"
                    tabindex="0"
                    aria-expanded="false"
                    aria-controls="cargoUsuario"
                >Olá, <?= escaparNavbar($nomeUsuario) ?></span>

                <div
                    id="cargoUsuario"
                    class="cargo-usuario"
                    hidden
                >
                    <?= escaparNavbar($cargoUsuario) ?>
                </div>

            </div>

        </div>

    </div>

</header>

    <!-- FUNDO E MENU LATERAL -->

    <div
        class="fundo-menu"
        id="fundoMenu"
        aria-hidden="true"
    ></div>

    <aside
        class="menu-lateral"
        id="menuLateral"
        aria-hidden="true"
    >

        <div class="menu-cabecalho">

            <a
                href="<?= escaparNavbar($linkDashboard) ?>"
                class="link-logo-menu"
            >
                <img
                    src="../imagens/logo.navbar.png"
                    alt="PetCare"
                    class="logo-menu"
                >
            </a>

            <button
                type="button"
                class="fechar-menu"
                id="fecharMenu"
                aria-label="Fechar menu"
            >
                <img src="../imagens/icon_fechar.png" alt="">
            </button>

        </div>

        <nav class="menu-navegacao" aria-label="Menu principal">

            <a
                href="<?= escaparNavbar($linkDashboard) ?>"
                class="item-menu"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_dashboard.png" alt="">
                </span>
                <span class="texto-menu">Dashboard</span>
            </a>

            <a
                href="<?= escaparNavbar($linkAgenda) ?>"
                class="item-menu"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_agenda.png" alt="">
                </span>
                <span class="texto-menu"><?= $ehCliente ? 'Minha agenda' : 'Agenda' ?></span>
            </a>

            <a
                href="<?= escaparNavbar($linkPets) ?>"
                class="item-menu"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_pets.png" alt="">
                </span>
                <span class="texto-menu">
                    <?= $ehCliente ? 'Meus pets' : 'Pets' ?>
                </span>
            </a>

            <a
                href="<?= escaparNavbar($linkAvisos) ?>"
                class="item-menu ativo"
                aria-current="page"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_notifica.png" alt="">
                </span>
                <span class="texto-menu">Avisos</span>
            </a>

            <a
                href="<?= escaparNavbar($linkPerfil) ?>"
                class="item-menu"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_perfil.png" alt="">
                </span>
                <span class="texto-menu">Meu perfil</span>
            </a>

            <a
                href="../php/sair.php"
                class="item-menu item-sair"
            >
                <span class="icone-menu">
                    <img src="../imagens/icon_sair.png" alt="">
                </span>
                <span class="texto-menu">Sair</span>
            </a>

        </nav>

    </aside>

    <!-- CONTEÚDO PRINCIPAL -->

    <main class="conteudo">

        <div class="topo-acoes">

            <div class="busca-container">
                <i class="fa-solid fa-magnifying-glass"></i>

                <input
                    type="search"
                    id="campoBusca"
                    class="busca-input"
                    placeholder="Buscar avisos..."
                    aria-label="Buscar avisos"
                >
            </div>

            <div class="grupo-botoes-topo">

                <button
                    type="button"
                    id="btnMarcarTodas"
                    class="btn-outline"
                >
                    Marcar todas como lidas
                </button>

                <?php if ($ehFuncionario): ?>
                    <button
                        type="button"
                        id="btnCriarAviso"
                        class="btn-primary"
                    >
                        <i class="fa-solid fa-plus"></i>
                        Criar aviso
                    </button>
                <?php endif; ?>

            </div>

        </div>

        <div class="abas-container">

            <button
                type="button"
                class="aba ativa"
                id="abaTodos"
                data-aba="todos"
            >
                Todos
            </button>

            <button
                type="button"
                class="aba"
                id="abaNaoLidos"
                data-aba="nao-lidos"
            >
                Não lidos
                (<span id="contadorNaoLidos">0</span>)
            </button>

        </div>

        <section class="card-avisos">

            <h2>Central de avisos</h2>

            <div
                class="lista-avisos"
                id="containerListaAvisos"
            >
                <p class="lista-vazia">Carregando avisos...</p>
            </div>

        </section>

    </main>

    <!-- MODAL DE CRIAÇÃO: SOMENTE FUNCIONÁRIOS -->

    <?php if ($ehFuncionario): ?>

        <div
            class="modal-overlay"
            id="modalAviso"
            aria-hidden="true"
        >

            <div
                class="modal-card"
                role="dialog"
                aria-modal="true"
                aria-labelledby="tituloModalAviso"
            >

                <div class="modal-cabecalho">

                    <h3 id="tituloModalAviso">Criar aviso</h3>

                    <button
                        type="button"
                        class="fechar-modal"
                        id="fecharModalAviso"
                        aria-label="Fechar modal"
                    >
                        <i class="fa-solid fa-xmark"></i>
                    </button>

                </div>

                <form id="formCriarAviso">

                    <div class="campo-form">
                        <label for="tipoAviso">Tipo de aviso</label>

                        <select id="tipoAviso" name="tipo" required>
                            <option value="informativo">Informativo</option>
                            <option value="importante">Importante</option>
                            <option value="urgente">Urgente</option>
                        </select>
                    </div>

                    <div class="campo-form">
                        <label for="categoriaAviso">Categoria do aviso</label>
                        <select id="categoriaAviso" name="categoria" required>
                            <option value="personalizado">Aviso personalizado</option>
                            <option value="sistema">Aviso do sistema (estoque e rotinas)</option>
                            <option value="pet">Aviso sobre um pet específico</option>
                        </select>
                    </div>

                    <div class="campo-form" id="campoDestino">
                        <label for="destinoAviso">Enviar para</label>
                        <select id="destinoAviso" name="destino">
                            <option value="funcionarios">Todos os funcionários</option>
                            <option value="clientes">Todos os tutores (clientes)</option>
                            <option value="todos">Todos (funcionários e clientes)</option>
                            <option value="funcionario_especifico">Um funcionário específico</option>
                            <option value="cliente_especifico">Um tutor específico</option>
                        </select>
                    </div>

                    <div class="campo-form" id="campoDestinatarioEspecifico" hidden>
                        <label for="destinatarioEspecifico">Destinatário específico</label>
                        <select id="destinatarioEspecifico"></select>
                    </div>

                    <div class="campo-form" id="campoPetAviso" hidden>
                        <label for="petAviso">Pet relacionado</label>
                        <select id="petAviso"></select>
                        <small>O aviso será encaminhado somente ao tutor cadastrado desse pet.</small>
                    </div>

                    <div class="campo-form">
                        <label for="tituloAviso">Título</label>

                        <input
                            type="text"
                            id="tituloAviso"
                            name="titulo"
                            maxlength="150"
                            required
                        >
                    </div>

                    <div class="campo-form">
                        <label for="mensagemAviso">Mensagem</label>

                        <textarea
                            id="mensagemAviso"
                            name="mensagem"
                            rows="5"
                            required
                        ></textarea>
                    </div>

                    <div class="modal-rodapé">

                        <button
                            type="button"
                            id="cancelarModalAviso"
                            class="btn-outline"
                        >
                            Cancelar
                        </button>

                        <button
                            type="submit"
                            id="salvarAviso"
                            class="btn-primary"
                        >
                            Publicar aviso
                        </button>

                    </div>

                </form>

            </div>

        </div>

    <?php endif; ?>

    <!-- FOOTER PADRONIZADO (MODELO HOME) -->

    <footer>

        <div class="footer-logo">

            <img src="../imagens/logo_footer.png"
                 alt="Logo PetCare">

            <p>
                Desde 2007 ajudando milhares de
                cachorros e gatos por todo o Brasil.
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
                <img src="../imagens/icon_whatsapp.png"
                     alt="WhatsApp">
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
                <img src="../imagens/selo.png"
                     alt="Selo">
            </span>

            <span>
                <img src="../imagens/melhor.png"
                     alt="Melhores Planos Pet">
            </span>

            <p>
                Planos de saúde Pet <br>
                2025, 2023 e 2022
            </p>

        </div>

    </footer>

    <!-- JAVASCRIPT -->

    <script src="../java/menu.js"></script>
    <script src="../java/avisos.js" defer></script>

    <script>
    document.addEventListener('DOMContentLoaded', function () {
        const botaoNome = document.getElementById('nomeUsuario');
        const cargo = document.getElementById('cargoUsuario');

        if (botaoNome && cargo) {
            botaoNome.addEventListener('click', function () {
                const estaAberto =
                    botaoNome.getAttribute('aria-expanded') === 'true';

                botaoNome.setAttribute(
                    'aria-expanded',
                    String(!estaAberto)
                );

                cargo.hidden = estaAberto;
            });

            document.addEventListener('click', function (evento) {
                if (
                    !botaoNome.contains(evento.target) &&
                    !cargo.contains(evento.target)
                ) {
                    cargo.hidden = true;
                    botaoNome.setAttribute('aria-expanded', 'false');
                }
            });
        }
    });
    </script>

    <script src="../java/notificacoes_navbar.js" defer></script>
    <script src="../java/alertas_petcare.js"></script>
</body>
</html>