<?php

session_start();

require_once __DIR__ . '/../php/conexao.php';

// ========================================
// VALIDAÇÃO DA SESSÃO
// ========================================

if (
    ($_SESSION['tipo_usuario'] ?? '') !== 'cliente' ||
    (empty($_SESSION['cliente_id']) && empty($_SESSION['id_cliente']))
) {
    header('Location: login_cliente.php');
    exit;
}

$idCliente = (int) (
    $_SESSION['cliente_id']
    ?? $_SESSION['id_cliente']
);

$nome = $_SESSION['cliente_nome']
    ?? $_SESSION['nome']
    ?? 'Cliente';

$emailCliente = $_SESSION['cliente_email'] ?? '';

$erroBanco = '';

// ========================================
// INICIALIZAÇÃO DOS INDICADORES
// ========================================

$pets = 0;
$consultasAgendadas = 0;
$consultasRealizadas = 0;
$atualizacoesDados = 0;

$consultas = [];
$cliente = null;

// ========================================
// FUNÇÕES AUXILIARES
// ========================================

if (!function_exists('escapar')) {
    function escapar($valor): string
    {
        return htmlspecialchars(
            (string) ($valor ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );
    }
}

if (!function_exists('dataBrasileira')) {
    function dataBrasileira($data): string
    {
        if (!$data) {
            return '--/--/----';
        }

        $dataObjeto = DateTime::createFromFormat(
            '!Y-m-d',
            substr((string) $data, 0, 10)
        );

        return $dataObjeto
            ? $dataObjeto->format('d/m/Y')
            : '--/--/----';
    }
}

if (!function_exists('resolverFotoNavbarCliente')) {
    function resolverFotoNavbarCliente(?string $caminho): string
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

// ========================================
// BUSCAR DADOS DO CLIENTE
// ========================================

try {
    $sqlCliente = "
        SELECT
            id_cliente,
            nome,
            email,
            foto
        FROM clientes
        WHERE id_cliente = :id_cliente
        LIMIT 1
    ";

    $stmtCliente = $pdo->prepare($sqlCliente);

    $stmtCliente->execute([
        ':id_cliente' => $idCliente
    ]);

    $cliente = $stmtCliente->fetch(PDO::FETCH_ASSOC);

    if (!$cliente) {
        $_SESSION = [];

        if (ini_get('session.use_cookies')) {
            $parametros = session_get_cookie_params();

            setcookie(
                session_name(),
                '',
                time() - 42000,
                $parametros['path'],
                $parametros['domain'],
                $parametros['secure'],
                $parametros['httponly']
            );
        }

        session_destroy();

        header('Location: login_cliente.php');
        exit;
    }

    $nome = $cliente['nome'] ?: 'Cliente';
    $emailCliente = $cliente['email'] ?? '';

    $_SESSION['cliente_id'] = (int) $cliente['id_cliente'];
    $_SESSION['cliente_nome'] = $nome;
    $_SESSION['cliente_email'] = $emailCliente;

    if (!empty($cliente['foto'])) {
        $_SESSION['foto_perfil'] = (string) $cliente['foto'];
    }

    // Compatibilidade com outras páginas.
    $_SESSION['id_cliente'] = (int) $cliente['id_cliente'];
    $_SESSION['nome'] = $nome;

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar cliente no dashboard: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar os dados do cliente.';
}

$fotoPerfilSessao = (string) ($cliente['foto'] ?? $_SESSION['foto_perfil'] ?? '');
$fotoPerfilNavbar = resolverFotoNavbarCliente($fotoPerfilSessao);
$temFotoPersonalizada = ($fotoPerfilNavbar !== '../imagens/icon_perfil.png');

// ========================================
// INDICADORES DOS CARDS
// ========================================

if ($cliente) {

    // ------------------------------------
    // 1. MEUS PETS
    // ------------------------------------

    try {
        $sql = "
            SELECT COUNT(*)
            FROM pets
            WHERE id_cliente = :id_cliente
        ";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ':id_cliente' => $idCliente
        ]);

        $pets = (int) $stmt->fetchColumn();

    } catch (PDOException $e) {
        error_log('Erro ao contar pets: ' . $e->getMessage());
    }

    // ------------------------------------
    // 2. CONSULTAS AGENDADAS
    // ------------------------------------

    try {
        $sql = "
            SELECT COUNT(*)
            FROM consultas c
            INNER JOIN pets p
                ON p.id_pet = c.id_pet
            WHERE p.id_cliente = :id_cliente
              AND c.data_consulta >= CURDATE()
              AND c.status IN ('Agendada', 'Confirmada', 'Em atendimento')
        ";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ':id_cliente' => $idCliente
        ]);

        $consultasAgendadas = (int) $stmt->fetchColumn();

    } catch (PDOException $e) {
        error_log('Erro ao contar consultas agendadas: ' . $e->getMessage());
    }

    // ------------------------------------
    // 3. CONSULTAS REALIZADAS
    // ------------------------------------

    try {
        $sql = "
            SELECT COUNT(*)
            FROM consultas c
            INNER JOIN pets p
                ON p.id_pet = c.id_pet
            WHERE p.id_cliente = :id_cliente
              AND LOWER(TRIM(COALESCE(c.status, ''))) IN (
                  'realizada',
                  'realizado',
                  'concluida',
                  'concluido',
                  'concluída',
                  'concluído',
                  'finalizada',
                  'finalizado'
              )
        ";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ':id_cliente' => $idCliente
        ]);

        $consultasRealizadas = (int) $stmt->fetchColumn();

    } catch (PDOException $e) {
        error_log('Erro ao contar consultas realizadas: ' . $e->getMessage());
    }

    // ------------------------------------
    // 4. ATUALIZAÇÕES DE DADOS
    // ------------------------------------

    try {
        $sql = "
            SELECT
                (
                    SELECT COUNT(*)
                    FROM pets
                    WHERE id_cliente = :id_cliente_pets
                      AND data_cadastro >= DATE_SUB(
                          CURDATE(),
                          INTERVAL 30 DAY
                      )
                )
                +
                (
                    SELECT COUNT(*)
                    FROM consultas c
                    INNER JOIN pets p
                        ON p.id_pet = c.id_pet
                    WHERE p.id_cliente = :id_cliente_consultas
                      AND c.data_criacao >= DATE_SUB(
                          NOW(),
                          INTERVAL 30 DAY
                      )
                ) AS total
        ";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ':id_cliente_pets' => $idCliente,
            ':id_cliente_consultas' => $idCliente
        ]);

        $atualizacoesDados = (int) $stmt->fetchColumn();

    } catch (PDOException $e) {
        error_log('Erro ao contar atualizações de dados: ' . $e->getMessage());
    }
}

// ========================================
// PRÓXIMAS CONSULTAS
// ========================================

if ($cliente) {

    try {
        $sqlConsultas = "
            SELECT
                c.id_consulta,
                c.data_consulta,
                c.hora_consulta,
                c.tipo_atendimento,
                c.motivo,
                p.nome AS nome_pet
            FROM consultas c
            INNER JOIN pets p
                ON p.id_pet = c.id_pet
            WHERE p.id_cliente = :id_cliente
              AND c.data_consulta >= CURDATE()
              AND c.data_consulta <= DATE_ADD(
                  CURDATE(),
                  INTERVAL 7 DAY
              )
            ORDER BY
                c.data_consulta ASC,
                c.hora_consulta ASC
            LIMIT 6
        ";

        $stmtConsultas = $pdo->prepare($sqlConsultas);

        $stmtConsultas->execute([
            ':id_cliente' => $idCliente
        ]);

        $consultas = $stmtConsultas->fetchAll(PDO::FETCH_ASSOC);

    } catch (PDOException $e) {

        error_log(
            'Erro ao buscar próximas consultas do cliente: '
            . $e->getMessage()
        );

        $erroBanco = 'Não foi possível carregar as próximas consultas.';
    }
}

?>
<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Dashboard - Cliente | PetCare</title>

    <link rel="stylesheet" href="../style/dashboard_cliente.css?v=5">
    <link rel="stylesheet" href="../style/grafico_consultas_cliente.css?v=4">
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

        <span class="titulo-navbar">Dashboard</span>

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
                src="<?= escapar($fotoPerfilNavbar) ?>"
                alt="Perfil"
                onerror="this.onerror=null;this.src='../imagens/icon_perfil.png';this.classList.remove('tem-foto');"
            >

            <div class="informacoes-usuario">

                <button
                    class="nome-usuario"
                    id="nomeUsuario"
                    type="button"
                    aria-expanded="false"
                    aria-controls="cargoUsuario"
                >
                    Olá, <?= escapar($nome) ?>
                </button>

                <span
                    class="cargo-usuario"
                    id="cargoUsuario"
                    hidden
                >Cliente</span>

            </div>

        </div>

    </div>

</header>

<div class="fundo-menu" id="fundoMenu"></div>

<aside class="menu-lateral" id="menuLateral">

    <div class="menu-cabecalho">

        <a
            href="dashboard_cliente.php"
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

    <nav class="menu-navegacao">

        <a
            href="dashboard_cliente.php"
            class="item-menu ativo"
        >
            <span class="icone-menu">
                <img src="../imagens/icon_dashboard.png" alt="">
            </span>
            <span class="texto-menu">Dashboard</span>
        </a>

        <a href="agendamento_cliente.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_agenda.png" alt="">
            </span>
            <span class="texto-menu">Agenda</span>
        </a>

        <a href="meus_pets.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_pets.png" alt="">
            </span>
            <span class="texto-menu">Meus pets</span>
        </a>

        <a href="avisos.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_notifica.png" alt="">
            </span>
            <span class="texto-menu">Avisos</span>
        </a>

        <a href="../php/perfil.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_perfil.png" alt="">
            </span>
            <span class="texto-menu">Meu perfil</span>
        </a>

        <a href="../php/sair.php" class="item-menu item-sair">
            <span class="icone-menu">
                <img src="../imagens/icon_sair.png" alt="">
            </span>
            <span class="texto-menu">Sair</span>
        </a>

    </nav>

</aside>

<main class="dashboard">

    <?php if ($erroBanco !== ''): ?>
        <p class="mensagem-erro" role="alert">
            <?= escapar($erroBanco) ?>
        </p>
    <?php endif; ?>

    <!-- BUSCA E CALENDÁRIO -->
    <section class="dashboard-filtros">

        <div class="campo-busca busca-container">
            <input
                type="search"
                id="buscarPets"
                class="busca-input"
                placeholder="Buscar consultas ou pets..."
                aria-label="Buscar consultas ou pets"
            >
        </div>

        <div class="seletor-data">

            <button
                type="button"
                class="botao-data"
                id="botaoData"
                aria-expanded="false"
            >
                <span class="icone-calendario">
                    <img
                        src="../imagens/calendario_dash.jpeg"
                        alt=""
                    >
                </span>

                <span id="textoData"><?= date('d/m/Y') ?></span>

                <span class="icone-drop">
                    <img src="../imagens/drop2.png" alt="">
                </span>
            </button>

            <div class="calendario" id="calendario">

                <div class="calendario-topo">

                    <button
                        type="button"
                        class="seta-calendario"
                        id="mesAnterior"
                        aria-label="Mês anterior"
                    >‹</button>

                    <div class="mes-ano">
                        <strong id="mesAtual"></strong>
                        <span id="anoAtual"></span>
                    </div>

                    <button
                        type="button"
                        class="seta-calendario"
                        id="proximoMes"
                        aria-label="Próximo mês"
                    >›</button>

                </div>

                <div class="dias-semana">
                    <span>D</span>
                    <span>S</span>
                    <span>T</span>
                    <span>Q</span>
                    <span>Q</span>
                    <span>S</span>
                    <span>S</span>
                </div>

                <div class="dias" id="diasCalendario"></div>

            </div>

        </div>

    </section>

    <section class="cards-informacoes">

        <article class="info-card">
            <div class="card-icone">
                <img src="../imagens/icon_pets.png" alt="">
            </div>

            <div class="card-informacao">
                <span class="card-titulo">Meus pets</span>
                <strong id="valorPets"><?= (int) $pets ?></strong>
                <small>Pets cadastrados</small>
            </div>
        </article>

        <article class="info-card">
            <div class="card-icone">
                <img src="../imagens/calendario_dash.jpeg" alt="">
            </div>

            <div class="card-informacao">
                <span class="card-titulo">Consultas agendadas</span>
                <strong id="valorConsultasAgendadas"><?= (int) $consultasAgendadas ?></strong>
                <small>Consultas de hoje em diante</small>
            </div>
        </article>

        <article class="info-card">
            <div class="card-icone">
                <img src="../imagens/icon_atendimento.png" alt="">
            </div>

            <div class="card-informacao">
                <span class="card-titulo">Consultas realizadas</span>
                <strong id="valorConsultasRealizadas"><?= (int) $consultasRealizadas ?></strong>
                <small>Consultas com status realizada</small>
            </div>
        </article>

        <article class="info-card">
            <div class="card-icone">
                <img src="../imagens/icon_cadastrados.png" alt="">
            </div>

            <div class="card-informacao">
                <span class="card-titulo">Atualizações de dados</span>
                <strong id="valorAtualizacoes"><?= (int) $atualizacoesDados ?></strong>
                <small>Novos registros nos últimos 30 dias</small>
            </div>
        </article>

    </section>

    <!-- GRÁFICO DE SERVIÇOS REALIZADOS -->
    <section class="grafico-consultas-card">

        <!-- CABEÇALHO -->
        <div class="card-servicos">

            <div>
                <h2 id="tituloServicos">Serviços realizados</h2>
            </div>

            <!-- FILTROS -->
            <div class="grafico-filtros">

                <select id="periodoGrafico" aria-label="Período do gráfico">
                    <option value="6">Últimos 6 meses</option>
                    <option value="12">Últimos 12 meses</option>
                </select>

                <select id="filtroServicos" aria-label="Filtrar serviços">
                    <option value="todos">Todos os serviços</option>
                    <option value="Consulta">Consulta</option>
                    <option value="Atendimento de rotina">Atendimento de rotina</option>
                    <option value="Vacina">Vacina</option>
                    <option value="Exame">Exame</option>
                    <option value="Retorno">Retorno</option>
                </select>

            </div>

        </div>

        <!-- TOTAL -->
        <div class="grafico-resumo">
            <span>Total de serviços no período</span>
            <strong id="totalConsultasGrafico">--</strong>
        </div>

        <!-- GRÁFICO -->
        <div class="grafico-area">
            <canvas id="graficoConsultas"></canvas>
        </div>

        <!-- DETALHES -->
        <p id="detalheGrafico" class="grafico-detalhe">
            Selecione uma coluna do gráfico para consultar os serviços daquele mês.
        </p>

        <!-- MENSAGENS -->
        <p
            id="mensagemGrafico"
            class="grafico-mensagem"
            role="status"
        ></p>

    </section>

    <section class="dashboard-conteudo">

        <!-- PRÓXIMAS CONSULTAS -->
        <article class="card-dashboard card-consultas">

            <div class="card-cabecalho">
                <h2 id="tituloConsultas">Próximas Consultas</h2>
            </div>

            <div class="tabela-container">
                <table>
                    <thead>
                        <tr>
                            <th>Data / Horário</th>
                            <th>Pet</th>
                            <th>Serviço</th>
                        </tr>
                    </thead>

                    <tbody id="listaConsultas">

                        <?php if (empty($consultas)): ?>

                            <tr class="linha-sem-resultado">
                                <td colspan="3" class="consulta-vazia">
                                    Você não possui consultas nos próximos 7 dias.
                                </td>
                            </tr>

                        <?php else: ?>

                            <?php foreach ($consultas as $consulta): ?>

                                <?php
                                    $dataConsulta = substr(
                                        (string) $consulta['data_consulta'],
                                        0,
                                        10
                                    );

                                    $horaConsulta = !empty($consulta['hora_consulta'])
                                        ? substr(
                                            (string) $consulta['hora_consulta'],
                                            0,
                                            5
                                        )
                                        : '';

                                    $pet = $consulta['nome_pet'] ?? 'Não informado';

                                    $servico = !empty($consulta['tipo_atendimento'])
                                        ? $consulta['tipo_atendimento']
                                        : (
                                            !empty($consulta['motivo'])
                                                ? $consulta['motivo']
                                                : 'Consulta'
                                        );
                                ?>

                                <tr>
                                    <td class="consulta-data-horario"
                                        data-data="<?= escapar($dataConsulta) ?>"
                                        data-horario="<?= escapar($horaConsulta) ?>">

                                        <span class="consulta-data">
                                            <?= escapar(dataBrasileira($dataConsulta)) ?>
                                        </span>

                                        <span class="consulta-horario">
                                            <?= $horaConsulta !== ''
                                                ? escapar($horaConsulta)
                                                : 'A definir' ?>
                                        </span>
                                    </td>

                                    <td>
                                        <?= escapar($pet) ?>
                                    </td>

                                    <td>
                                        <span class="servico-destaque">
                                            <?= escapar($servico) ?>
                                        </span>
                                    </td>
                                </tr>

                            <?php endforeach; ?>

                        <?php endif; ?>

                    </tbody>
                </table>
            </div>

            <div class="card-rodape">
                <button
                    type="button"
                    id="btnVerConsultas"
                    onclick="window.location.href='agendamento_cliente.php'">
                    Ver todas
                </button>
            </div>

        </article>

        <!-- AVISOS -->
        <article class="card-dashboard card-avisos">

            <div class="card-cabecalho">
                <h2>Avisos Importantes</h2>
            </div>

            <div class="lista-avisos" id="listaAvisos">
                <div class="sem-dados">
                    Carregando avisos...
                </div>
            </div>

            <div class="card-rodape">
                <button
                    type="button"
                    id="btnVerAvisos"
                    onclick="window.location.href='avisos.php'"
                >
                    Ver todos
                </button>
            </div>

        </article>

    </section>

</main>

<footer>

    <div class="footer-logo">
        <img src="../imagens/logo_footer.png" alt="PetCare">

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

<script src="../java/dashboard_cliente.js"></script>
<script src="../java/dashboard_avisos.js"></script>
<script src="../java/menu.js"></script>
<script src="../java/notificacoes_navbar.js" defer></script>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="../java/grafico_consultas_cliente.js"></script>
</body>

</html>