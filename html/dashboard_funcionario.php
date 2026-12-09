<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../php/conexao.php';
require_once __DIR__ . '/../php/helpers.php';

/* ==========================================================
1. VERIFICAÇÃO DA SESSÃO
========================================================== */

if (
    empty($_SESSION['funcionario_id']) &&
    empty($_SESSION['id_funcionario'])
) {
    header('Location: login_funcionario.php');
    exit;
}

if (($_SESSION['tipo_usuario'] ?? '') !== 'funcionario') {
    header('Location: login_funcionario.php');
    exit;
}

$idFuncionario = (int) (
    $_SESSION['funcionario_id']
    ?? $_SESSION['id_funcionario']
);

/* ==========================================================
2. VARIÁVEIS INICIAIS
========================================================== */

$nome = $_SESSION['funcionario_nome']
    ?? $_SESSION['nome']
    ?? 'Funcionário';

$cargo = $_SESSION['funcionario_cargo']
    ?? $_SESSION['cargo']
    ?? 'Cargo não informado';

$nomeFuncionario = $nome;
$cargoFuncionario = $cargo;

$erroBanco = '';

$consultas = [];

$consultasHoje = 0;
$pacientesAtendidos = 0;
$atendimentos = 0;
$novosCadastros = 0;

/* ==========================================================
3. FUNÇÕES AUXILIARES
========================================================== */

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

/* ==========================================================
4. BUSCAR DADOS DO FUNCIONÁRIO
========================================================== */

try {

    $sqlFuncionario = "
        SELECT
            f.id_funcionario,
            f.nome,
            f.email,
            f.foto,
            f.ativo,
            c.nome AS cargo
        FROM funcionarios f
        LEFT JOIN cargos c
            ON c.id_cargo = f.id_cargo
        WHERE f.id_funcionario = :id
        LIMIT 1
    ";

    $stmtFuncionario = $pdo->prepare($sqlFuncionario);

    $stmtFuncionario->execute([
        ':id' => $idFuncionario
    ]);

    $funcionario = $stmtFuncionario->fetch(PDO::FETCH_ASSOC);

    if (
        !$funcionario ||
        (int) $funcionario['ativo'] !== 1
    ) {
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

        header('Location: login_funcionario.php');
        exit;
    }

    $nome = $funcionario['nome'] ?: 'Funcionário';

    $cargo = $funcionario['cargo']
        ?: 'Cargo não informado';

    $nomeFuncionario = $nome;
    $cargoFuncionario = $cargo;

    $_SESSION['funcionario_id'] =
        (int) $funcionario['id_funcionario'];

    $_SESSION['funcionario_nome'] = $nome;
    $_SESSION['funcionario_email'] = $funcionario['email'];
    $_SESSION['funcionario_cargo'] = $cargo;

    $_SESSION['id_funcionario'] = (int) $funcionario['id_funcionario'];
    $_SESSION['nome'] = $nome;
    $_SESSION['cargo'] = $cargo;
    $_SESSION['foto'] = $funcionario['foto'] ?? null;
    $_SESSION['foto_perfil'] = $funcionario['foto'] ?? null;

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar dados do funcionário: ' . $e->getMessage()
    );

    $erroBanco = 'Erro SQL ao carregar dados do funcionário: ' . $e->getMessage();
}

$nomeNavbar = 'Olá, ' . $nome;
$cargoNavbar = $cargo;

/* ==========================================================
5. DATA SELECIONADA NO CALENDÁRIO
========================================================== */

$dataSelecionada = $_GET['data'] ?? date('Y-m-d');

$dataObjeto = DateTime::createFromFormat(
    '!Y-m-d',
    $dataSelecionada
);

if (
    !$dataObjeto ||
    $dataObjeto->format('Y-m-d') !== $dataSelecionada
) {
    $dataSelecionada = date('Y-m-d');
}

$mesSelecionado = $_GET['mes']
    ?? substr($dataSelecionada, 0, 7);

$mesObjeto = DateTime::createFromFormat(
    '!Y-m',
    $mesSelecionado
);

if (
    !$mesObjeto ||
    $mesObjeto->format('Y-m') !== $mesSelecionado
) {
    $mesSelecionado = substr($dataSelecionada, 0, 7);
}

/* ==========================================================
6. INTERVALOS DE DATAS
========================================================== */

$inicioDia = $dataSelecionada;

$fimDia = date(
    'Y-m-d',
    strtotime($inicioDia . ' +1 day')
);

$inicioMes = $mesSelecionado . '-01';

$fimMes = date(
    'Y-m-d',
    strtotime($inicioMes . ' +1 month')
);

/* ==========================================================
7. INDICADORES DO DASHBOARD
========================================================== */

$consultasHoje = 0;
$pacientesAtendidos = 0;
$atendimentos = 0;
$novosCadastros = 0;

/* ----------------------------------------------------------
   7.1 CONSULTAS NÃO CANCELADAS
---------------------------------------------------------- */

try {

    $sqlConsultasAgendadas = "
        SELECT
            COUNT(*) AS total
        FROM consultas
        WHERE data_consulta >= :inicio
          AND data_consulta < :fim
          AND LOWER(TRIM(COALESCE(status, ''))) <> 'cancelada'
    ";

    $stmtConsultasAgendadas = $pdo->prepare(
        $sqlConsultasAgendadas
    );

    $stmtConsultasAgendadas->execute([
        ':inicio' => $inicioDia,
        ':fim' => $fimDia
    ]);

    $consultasHoje = (int) $stmtConsultasAgendadas->fetchColumn();

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar consultas agendadas: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar as consultas agendadas.';
}

/* ----------------------------------------------------------
   7.2 PACIENTES ATENDIDOS
---------------------------------------------------------- */

try {

    $sqlPacientes = "
        SELECT
            COUNT(DISTINCT id_pet) AS total
        FROM consultas
        WHERE data_consulta >= :inicio
          AND data_consulta < :fim
          AND LOWER(TRIM(COALESCE(status, ''))) = 'realizada'
    ";

    $stmtPacientes = $pdo->prepare($sqlPacientes);

    $stmtPacientes->execute([
        ':inicio' => $inicioDia,
        ':fim' => $fimDia
    ]);

    $pacientesAtendidos = (int) $stmtPacientes->fetchColumn();

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar pacientes atendidos: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar os pacientes atendidos.';
}

/* ----------------------------------------------------------
   7.3 ATENDIMENTOS REALIZADOS
---------------------------------------------------------- */

try {

    $sqlAtendimentos = "
        SELECT
            COUNT(*) AS total
        FROM consultas
        WHERE data_consulta >= :inicio
          AND data_consulta < :fim
          AND LOWER(TRIM(COALESCE(status, ''))) = 'realizada'
    ";

    $stmtAtendimentos = $pdo->prepare($sqlAtendimentos);

    $stmtAtendimentos->execute([
        ':inicio' => $inicioDia,
        ':fim' => $fimDia
    ]);

    $atendimentos = (int) $stmtAtendimentos->fetchColumn();

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar atendimentos realizados: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar os atendimentos realizados.';
}

/* ----------------------------------------------------------
   7.4 NOVOS CADASTROS DE PETS
---------------------------------------------------------- */

try {

    $sqlCadastros = "
        SELECT
            COUNT(*)
        FROM pets
        WHERE data_cadastro >= :inicio
          AND data_cadastro < :fim
    ";

    $stmtCadastros = $pdo->prepare($sqlCadastros);

    $stmtCadastros->execute([
        ':inicio' => $inicioMes,
        ':fim' => $fimMes
    ]);

    $novosCadastros = (int) $stmtCadastros->fetchColumn();

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar novos cadastros: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar os novos cadastros.';
}

/* ==========================================================
8. PRÓXIMAS CONSULTAS
========================================================== */

try {

    $sqlConsultas = "
        SELECT
            c.id_consulta,
            c.data_consulta,
            c.hora_consulta,
            c.tipo_atendimento,
            c.motivo,
            c.status,
            p.nome AS nome_pet,
            cl.nome AS nome_tutor
        FROM consultas c
        LEFT JOIN pets p
            ON p.id_pet = c.id_pet
        LEFT JOIN clientes cl
            ON cl.id_cliente = p.id_cliente
        WHERE c.data_consulta >= CURDATE()
          AND c.data_consulta <= DATE_ADD(
              CURDATE(),
              INTERVAL 7 DAY
          )
          AND LOWER(TRIM(COALESCE(c.status, ''))) <> 'cancelada'
        ORDER BY
            c.data_consulta ASC,
            c.hora_consulta ASC
        LIMIT 6
    ";

    $consultas = $pdo
        ->query($sqlConsultas)
        ->fetchAll(PDO::FETCH_ASSOC);

} catch (PDOException $e) {

    error_log(
        'Erro ao buscar próximas consultas: ' . $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar as próximas consultas.';
}

?>

<!DOCTYPE html>
<html lang="pt-BR">

<head>

    <meta charset="UTF-8">

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Dashboard - Funcionário | PetCare</title>

  <link rel="stylesheet" href="../style/dashboard_funcionario.css?v=7">

    <link rel="stylesheet" href="../style/grafico_consultas.css?v=4">

    <link
        rel="stylesheet"
        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"
    >

    <link rel="stylesheet" href="../style/notificacoes_navbar.css">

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

<body data-data-selecionada="<?= escapar($dataSelecionada) ?>">

<!-- NAVBAR-->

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

<!--  FUNDO E MENU LATERAL -->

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
            href="dashboard_funcionario.php"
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
            href="dashboard_funcionario.php"
            class="item-menu ativo"
            aria-current="page"
        >
            <span class="icone-menu">
                <img src="../imagens/icon_dashboard.png" alt="">
            </span>
            <span class="texto-menu">Dashboard</span>
        </a>

        <a href="agenda_funcionario.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_agenda.png" alt="">
            </span>
            <span class="texto-menu">Agenda</span>
        </a>

        <a href="pets.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_pets.png" alt="">
            </span>
            <span class="texto-menu">Pets</span>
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

        <p class="mensagem-erro">
            <?= escapar($erroBanco) ?>
        </p>

    <?php endif; ?>

    <!-- BUSCA E CALENDÁRIO -->

    <section class="dashboard-filtros">

        <div class="campo-busca busca-container">

            <i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>

            <input
                type="search"
                id="buscarPets"
                class="busca-input"
                placeholder="Buscar consultas, pets ou tutores..."
                aria-label="Buscar consultas"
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

                    <img src="../imagens/calendario_dash.jpeg" alt="">

                </span>

                <span id="textoData">
                    <?= escapar(dataBrasileira($dataSelecionada)) ?>
                </span>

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

    <!-- INDICADORES -->

    <section class="cards-informacoes">

        <article class="info-card">

            <div class="card-icone">

                <img src="../imagens/calendario_dash.jpeg" alt="">

            </div>

            <div class="card-informacao">

                <span class="card-titulo">Consultas hoje</span>

                <strong id="valorConsultas"><?= (int) $consultasHoje ?></strong>

                <small>Agendadas para o dia selecionado</small>

            </div>

        </article>

        <article class="info-card">

            <div class="card-icone">

                <img src="../imagens/icon_pata.png" alt="">

            </div>

            <div class="card-informacao">

                <span class="card-titulo">Pacientes atendidos</span>

                <strong id="valorPacientes">
                    <?= (int) $pacientesAtendidos ?>
                </strong>

                <small>Pets atendidos no dia selecionado</small>

            </div>

        </article>

        <article class="info-card">

            <div class="card-icone">

                <img src="../imagens/icon_atendimento.png" alt="">

            </div>

            <div class="card-informacao">

                <span class="card-titulo">Atendimentos</span>

                <strong id="valorAtendimentos">
                    <?= (int) $atendimentos ?>
                </strong>

                <small>Concluídos no dia selecionado</small>

            </div>

        </article>

        <article class="info-card">

            <div class="card-icone">

                <img src="../imagens/icon_cadastrados.png" alt="">

            </div>

            <div class="card-informacao">

                <span class="card-titulo">Novos cadastros</span>

                <strong id="valorCadastros">
                    <?= (int) $novosCadastros ?>
                </strong>

                <small>Pets cadastrados neste mês</small>

            </div>

        </article>

    </section>

    <!-- GRÁFICO DE SERVIÇOS -->

    <section class="grafico-consultas-card">

        <!-- CABEÇALHO -->

        <div class="card-servicos">

            <div>

                <h2 id="tituloServicos">Serviços realizados</h2>

            </div>

            <!-- FILTROS -->

            <div class="grafico-filtros">

                <select id="periodoGrafico">

                    <option value="6">Últimos 6 meses</option>

                    <option value="12">Últimos 12 meses</option>

                </select>

                <select id="filtroServicos">

                    <option value="todos">Todos os serviços</option>

                    <option value="Consulta">Consulta</option>

                    <option value="Atendimento de rotina">
                        Atendimento de rotina
                    </option>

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

        <p
            id="detalheGrafico"
            class="grafico-detalhe"
        >

            Selecione um ponto do gráfico para consultar os serviços daquele mês.

        </p>

        <!-- MENSAGENS -->

        <p
            id="mensagemGrafico"
            class="grafico-mensagem"
            role="status"
        ></p>

    </section>

    <!-- CONSULTAS E AVISOS -->

    <section class="dashboard-conteudo">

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
                            <th>Tutor</th>
                            <th>Serviço</th>

                        </tr>

                    </thead>

                    <tbody id="listaConsultas">

                        <?php if (empty($consultas)): ?>

                            <tr class="linha-sem-resultado">

                                <td colspan="4" class="consulta-vazia">

                                    Nenhuma consulta nos próximos 7 dias.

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

                                $horaConsulta = substr(
                                    (string) $consulta['hora_consulta'],
                                    0,
                                    5
                                );

                                $pet = $consulta['nome_pet']
                                    ?? 'Não informado';

                                $tutor = $consulta['nome_tutor']
                                    ?? 'Não informado';

                                $servico = $consulta['tipo_atendimento']
                                    ?: ($consulta['motivo'] ?: 'Consulta');

                                ?>

                                <tr>

                                    <td
                                        data-data="<?= escapar($dataConsulta) ?>"
                                        data-horario="<?= escapar($horaConsulta) ?>"
                                    >

                                        <span class="consulta-data">

                                            <?= escapar(dataBrasileira($dataConsulta)) ?>

                                        </span>

                                        <span class="consulta-horario">

                                            <?= escapar($horaConsulta) ?>

                                        </span>

                                    </td>

                                    <td><?= escapar($pet) ?></td>

                                    <td><?= escapar($tutor) ?></td>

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
                    onclick="window.location.href='../html/agenda_funcionario.php'"
                >

                    Ver todos

                </button>

            </div>

        </article>

        <!-- AVISOS IMPORTANTES -->

        <article class="card-dashboard card-avisos">

            <div class="card-cabecalho">

                <h2>Avisos Importantes</h2>

            </div>

            <div class="lista-avisos" id="listaAvisos"></div>

            <div class="card-rodape">

                <button
                    type="button"
                    id="btnVerAvisos"
                    class="btn-card"
                    onclick="window.location.href='../html/avisos.php'"
                >

                    Ver todos

                </button>

            </div>

        </article>

    </section>

</main>

<!-- RODAPÉ -->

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

        <a href="home.html#servicos">Serviços</a>

        <a href="../html/sobrenos.html">Sobre nós</a>

        <a href="../html/suporte.html">Suporte</a>

    </div>

    <div class="footer-contato">

        <h3>Contato</h3>

        <span>

            <img src="../imagens/icon_whatsapp.png" alt="WhatsApp">

        </span>

        <p>

            <a
                href="https://wa.me/5512991821912"
                target="_blank"
                rel="noopener noreferrer"
                style="color: inherit; text-decoration: none;"
            >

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

        <p>

            Planos de saúde Pet<br>
            2025, 2023 e 2022

        </p>

    </div>

</footer>

<!-- SCRIPTS -->

<script src="../java/dashboard_funcionario.js"></script>

<script src="../java/dashboard_avisos.js"></script>

<script src="../java/menu.js"></script>

<script src="../java/notificacoes_navbar.js" defer></script>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<script src="../java/grafico_consultas.js?v=3"></script>

</body>

</html>