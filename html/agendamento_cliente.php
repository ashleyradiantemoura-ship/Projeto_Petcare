<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../php/conexao.php';
require_once __DIR__ . '/../php/helpers.php';

if (!function_exists('escapar')) {
    function escapar($valor) {
        return htmlspecialchars(
            (string) ($valor ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );
    }
}

if (!function_exists('escaparNavbar')) {
    function escaparNavbar($valor): string {
        return htmlspecialchars(
            (string) ($valor ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );
    }
}

$idCliente = $_SESSION['id_cliente'] ?? $_SESSION['cliente_id'] ?? null;
$nomeCliente = $_SESSION['nome_cliente']
    ?? $_SESSION['cliente_nome']
    ?? $_SESSION['nome']
    ?? null;

if (empty($idCliente) || empty($nomeCliente)
    || ($_SESSION['tipo_usuario'] ?? '') !== 'cliente') {
    header('Location: login_cliente.php');
    exit;
}

$nomeCliente = (string) $nomeCliente;

$_SESSION['id_cliente'] = (int) $idCliente;
$_SESSION['cliente_id'] = (int) $idCliente;
$_SESSION['cliente_nome'] = $nomeCliente;
$_SESSION['nome_cliente'] = $nomeCliente;
$_SESSION['nome'] = $nomeCliente;
$_SESSION['tipo_usuario'] = 'cliente';

$nomeNavbar = 'Olá, ' . $nomeCliente;
$cargoNavbar = 'Cliente';
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Agenda do Cliente | PetCare</title>
    <link rel="stylesheet" href="../style/agenda_cliente.css">
    <link rel="stylesheet" href="../style/notificacoes_navbar.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        img.icone-perfil {
            width: 32px !important;
            height: 32px !important;
            border-radius: 50%;
            object-fit: cover;
            object-position: center;
            display: block;
            overflow: hidden;
        }

        img.icone-perfil[src*="icon_perfil.png"] {
            width: 27px !important;
            height: 27px !important;
            object-fit: contain;
            object-position: center;
            padding: 1px;
            box-sizing: border-box;
        }
    </style>
</head>
<body>

<!-- =====================================================
     NAVBAR
===================================================== -->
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

        <span class="titulo-navbar">Agendar atendimento</span>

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
                class="icone-perfil"
                src="<?= escaparNavbar(petcareFotoPerfil($pdo)) ?>"
                alt="Perfil"
            >

            <div class="informacoes-usuario">

                <span
                    id="nomeUsuario"
                    class="nome-usuario"
                    role="button"
                    tabindex="0"
                    aria-expanded="false"
                    aria-controls="cargoUsuario"
                ><?= escaparNavbar($nomeNavbar) ?></span>

                <div
                    id="cargoUsuario"
                    class="cargo-usuario"
                    hidden
                ><?= escaparNavbar($cargoNavbar) ?></div>

            </div>

        </div>

    </div>

</header>

<!-- =====================================================
     FUNDO E MENU LATERAL
===================================================== -->
<div id="fundoMenu" class="fundo-menu" aria-hidden="true"></div>

<aside id="menuLateral" class="menu-lateral" aria-hidden="true">
    <div class="menu-cabecalho">
        <a href="dashboard_cliente.php" class="link-logo-menu">
            <img src="../imagens/logo.navbar.png" alt="PetCare" class="logo-menu">
        </a>
        <button type="button" id="fecharMenu" class="fechar-menu"
            aria-label="Fechar menu">
            <img src="../imagens/icon_fechar.png" alt="">
        </button>
    </div>

    <nav class="menu-navegacao" aria-label="Menu principal">
        <a href="dashboard_cliente.php" class="item-menu">
            <span class="icone-menu"><img src="../imagens/icon_dashboard.png" alt=""></span>
            <span class="texto-menu">Dashboard</span>
        </a>

        <a href="agendamento_cliente.php" class="item-menu ativo" aria-current="page">
            <span class="icone-menu"><img src="../imagens/icon_agenda.png" alt=""></span>
            <span class="texto-menu">Agenda</span>
        </a>

        <a href="meus_pets.php" class="item-menu">
            <span class="icone-menu"><img src="../imagens/icon_pets.png" alt=""></span>
            <span class="texto-menu">Meus pets</span>
        </a>

        <a href="avisos.php" class="item-menu">
            <span class="icone-menu"><img src="../imagens/icon_notifica.png" alt=""></span>
            <span class="texto-menu">Avisos</span>
        </a>

        <a href="../php/perfil.php" class="item-menu">
            <span class="icone-menu"><img src="../imagens/icon_perfil.png" alt=""></span>
            <span class="texto-menu">Meu perfil</span>
        </a>

        <a href="../php/sair.php" class="item-menu item-sair">
            <span class="icone-menu"><img src="../imagens/icon_sair.png" alt=""></span>
            <span class="texto-menu">Sair</span>
        </a>
    </nav>
</aside>

<main class="conteudo">
    <section class="cabecalho-agenda">
        <div class="seletor-data">
            <button type="button" id="botaoData" class="botao-data"
                aria-expanded="false" aria-controls="calendario">
                <span class="icone-calendario">
                    <img src="../imagens/calendario_dash.jpeg" alt="">
                </span>
                <span id="textoData"></span>
                <span class="icone-drop">
                    <img src="../imagens/drop2.png" alt="">
                </span>
            </button>

            <div id="calendario" class="calendario">
                <div class="calendario-topo">
                    <button type="button" id="mesAnterior" class="seta-calendario"
                        aria-label="Mês anterior">‹</button>
                    <div class="mes-ano">
                        <strong id="mesAtual"></strong>
                        <span id="anoAtual"></span>
                    </div>
                    <button type="button" id="proximoMes" class="seta-calendario"
                        aria-label="Próximo mês">›</button>
                </div>

                <div class="dias-semana">
                    <span>Dom</span><span>Seg</span><span>Ter</span>
                    <span>Qua</span><span>Qui</span><span>Sex</span><span>Sáb</span>
                </div>
                <div id="diasCalendario" class="dias"></div>
            </div>
        </div>
    </section>

    <div id="mensagemAgenda" class="mensagem-agenda" role="status" aria-live="polite"></div>

    <div class="agenda-container">
        <table class="tabela-agenda">
            <thead>
                <tr>
                    <th class="coluna-horario">Horário</th>
                    <th>Disponibilidade</th>
                </tr>
            </thead>
            <tbody id="corpoAgenda">
                <tr><td colspan="2">Carregando agenda...</td></tr>
            </tbody>
        </table>
    </div>
</main>

<!-- MODAL DE AGENDAMENTO DO CLIENTE -->
<div id="fundoModal" class="fundo-modal" aria-hidden="true">
    <div class="modal" role="dialog" aria-modal="true" aria-labelledby="tituloModal">
        <button type="button" id="fecharModal" class="botao-fechar"
            aria-label="Fechar modal">×</button>

        <h2 id="tituloModal">Novo atendimento</h2>

        <div class="resumo-agendamento">
            <div><span>Data:</span><strong id="modalData">—</strong></div>
            <div><span>Horário:</span><strong id="modalHorario">—</strong></div>
        </div>

        <form id="formAgendamento">
            <div class="campo">
                <label for="pet">Pet</label>
                <select id="pet" name="id_pet" required>
                    <option value="">Carregando pets...</option>
                </select>
            </div>

            <div class="campo">
                <label for="tipoAtendimento">Tipo de atendimento</label>
                <select id="tipoAtendimento" name="tipo_atendimento" required>
                    <option value="">Selecione um tipo</option>
                    <option value="Consulta">Consulta</option>
                    <option value="Atendimento de rotina">Atendimento de rotina</option>
                    <option value="Vacina">Vacina</option>
                    <option value="Exame">Exame</option>
                    <option value="Retorno">Retorno</option>
                </select>
            </div>

            <div class="campo">
                <label for="motivo">Motivo</label>
                <input type="text" id="motivo" name="motivo" maxlength="255"
                    placeholder="Ex.: consulta de rotina" required>
            </div>

            <div class="campo">
                <label for="observacoes">Observações</label>
                <textarea id="observacoes" name="observacoes" maxlength="2000"
                    placeholder="Digite alguma observação (opcional)"></textarea>
            </div>

            <button type="submit" id="confirmarAgendamento" class="botao-confirmar">
                Confirmar agendamento
            </button>
        </form>
    </div>
</div>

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

<script src="../java/menu.js"></script>
<script src="../java/dashboard_avisos.js"></script>
<script src="../java/agenda_cliente.js?v=4"></script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>
</html>