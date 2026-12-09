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

$idCliente = (int) $idCliente;
$nomeCliente = (string) $nomeCliente;

$_SESSION['id_cliente'] = $idCliente;
$_SESSION['cliente_id'] = $idCliente;
$_SESSION['cliente_nome'] = $nomeCliente;
$_SESSION['nome_cliente'] = $nomeCliente;
$_SESSION['nome'] = $nomeCliente;
$_SESSION['tipo_usuario'] = 'cliente';

$nomeNavbar = 'Olá, ' . $nomeCliente;
$cargoNavbar = 'Cliente';

/* ==========================================================
   FUNÇÕES DOS PETS
   ========================================================== */

function idadePet($data): string
{
    if (empty($data) || $data === '0000-00-00') {
        return 'Idade não informada';
    }

    try {
        $nascimento = new DateTimeImmutable((string)$data);
        $hoje = new DateTimeImmutable('today');

        if ($nascimento > $hoje) {
            return 'Idade não informada';
        }

        $dif = $nascimento->diff($hoje);

        if ($dif->y > 0) {
            return $dif->y . ($dif->y === 1 ? ' ano' : ' anos');
        }

        if ($dif->m > 0) {
            return $dif->m . ($dif->m === 1 ? ' mês' : ' meses');
        }

        return $dif->d . ($dif->d === 1 ? ' dia' : ' dias');

    } catch (Exception $e) {
        return 'Idade não informada';
    }
}

function fotoPet($foto, $nome = ''): string
{
    $padrao = '../imagens/icon_patanull.png';

    $foto = trim(str_replace('\\', '/', (string)($foto ?? '')));

    if ($foto === '') {
        return $padrao;
    }

    if (preg_match('~^https?://~i', $foto)) {
        return $foto;
    }

    $foto = preg_replace('~^(?:\.\./|\./)+~', '', $foto);
    $foto = ltrim($foto, '/');

    if (strpos($foto, 'imagens/') === 0) {
        return '../' . $foto;
    }

    if (strpos($foto, 'pets/') === 0) {
        return '../imagens/' . $foto;
    }

    return '../imagens/pets/' . basename($foto);
}

/* ==========================================================
   TOKEN CSRF
   ========================================================== */

if (empty($_SESSION['csrf_pet'])) {
    $_SESSION['csrf_pet'] = bin2hex(random_bytes(32));
}

$csrfPet = $_SESSION['csrf_pet'];

/* ==========================================================
   CONEXÃO
   ========================================================== */

if (!isset($pdo) || !($pdo instanceof PDO)) {
    http_response_code(500);
    exit('Conexão com o banco indisponível.');
}

/* ==========================================================
   FILTROS
   ========================================================== */

$pesquisa = trim((string)($_GET['pesquisa'] ?? ''));
$especieFiltro = trim((string)($_GET['especie'] ?? ''));

$erro = null;
$pets = [];

/* ==========================================================
   BUSCAR PETS ONDE O CLIENTE É TUTOR PRINCIPAL OU SECUNDÁRIO
   ========================================================== */

try {

    $sql = "
        SELECT
            p.id_pet,
            p.nome,
            p.especie,
            p.raca,
            p.sexo,
            p.data_nascimento,
            p.foto,
            p.id_cliente,
            p.id_tutor_secundario,
            c.nome AS tutor_principal,
            c2.nome AS tutor_secundario,
            c2.email AS tutor_secundario_email

        FROM pets p

        LEFT JOIN clientes c
            ON c.id_cliente = p.id_cliente

        LEFT JOIN clientes c2
            ON c2.id_cliente = p.id_tutor_secundario

        WHERE (p.id_cliente = :id_cliente1 OR p.id_tutor_secundario = :id_cliente2)
    ";

    $parametros = [
        ':id_cliente1' => $idCliente,
        ':id_cliente2' => $idCliente
    ];

    if ($pesquisa !== '') {

        $sql .= "
            AND (
                p.nome LIKE :nome
                OR p.raca LIKE :raca
            )
        ";

        $termo = '%' . $pesquisa . '%';

        $parametros[':nome'] = $termo;
        $parametros[':raca'] = $termo;
    }

    if ($especieFiltro !== '') {

        $chaveEspecie = mb_strtolower(
            $especieFiltro,
            'UTF-8'
        );

        if (in_array($chaveEspecie, ['cão', 'cao'], true)) {

            $sql .= "
                AND LOWER(p.especie)
                IN (
                    'cao',
                    'cão',
                    'cachorro',
                    'cachorros'
                )
            ";

        } else {

            $sql .= "
                AND LOWER(p.especie) = LOWER(:especie)
            ";

            $parametros[':especie'] = $especieFiltro;
        }
    }

    $sql .= " ORDER BY p.nome ASC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($parametros);

    $pets = $stmt->fetchAll(PDO::FETCH_ASSOC);

} catch (PDOException $e) {
    error_log('Meus Pets: ' . $e->getMessage());
    $erro = 'Não foi possível carregar seus pets. Tente novamente.';
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Meus Pets | PetCare</title>
    <link rel="stylesheet" href="../style/pets.css?v=20261208">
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

        .detalhes-pet .tutor-pet {
            flex-wrap: wrap;
            white-space: normal;
        }

        .linha-tutor-secundario-modal {
            display: flex;
            gap: 8px;
            align-items: center;
            width: 100%;
        }

        .linha-tutor-secundario-modal input {
            flex: 1 1 auto;
            min-width: 0;
            height: 38px;
        }

        /* Botão Remover idêntico ao botão "Remover foto" */
        #modalEditarPet .btn-remover-tutor-sec {
            height: 38px;
            padding: 0 16px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            background-color: #FFFFFF;
            color: #9b632e;
            border: 1px solid #b57b45;
            border-radius: 8px;
            font-family: "Inter", sans-serif;
            font-size: 12px;
            font-weight: 400;
            white-space: nowrap;
            cursor: pointer;
            transition: background-color 0.2s ease, border-color 0.2s ease, color 0.2s ease;
        }

        #modalEditarPet .btn-remover-tutor-sec:hover {
            background-color: #fdf8f3;
            border-color: #9b632e;
            color: #7d4e22;
        }

        #modalEditarPet .btn-remover-tutor-sec[hidden] {
            display: none !important;
        }

        #modalEditarPet #status_tutor_secundario {
            display: block;
            margin-top: 2px;
            font-size: 11px;
            line-height: 1.4;
            color: #647875 !important;
        }

        @media (max-width: 480px) {
            .linha-tutor-secundario-modal {
                flex-direction: column;
                align-items: stretch;
            }

            #modalEditarPet .btn-remover-tutor-sec {
                width: 100%;
            }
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

        <span class="titulo-navbar">Meus Pets</span>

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

        <a href="agendamento_cliente.php" class="item-menu">
            <span class="icone-menu"><img src="../imagens/icon_agenda.png" alt=""></span>
            <span class="texto-menu">Agenda</span>
        </a>

        <a href="meus_pets.php" class="item-menu ativo" aria-current="page">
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

<!-- ==========================================================
     CONTEÚDO
     ========================================================== -->

<main class="conteudo-pets">

    <section class="secao-pets">

        <!-- TOPO -->
        <div class="topo-pets">
            <a
                href="cad_pet.php"
                class="botao-novo"
            >
                + Novo Pet
            </a>
        </div>

        <!-- BUSCA E FILTROS -->
        <section class="dashboard-filtros">

            <form
                class="filtros"
                id="formFiltrosPets"
                method="GET"
                action="meus_pets.php"
            >

                <div class="campo-busca">
                    <input
                        type="search"
                        name="pesquisa"
                        id="buscarPets"
                        placeholder="Buscar pets..."
                        aria-label="Buscar pets"
                        value="<?= escapar($pesquisa) ?>"
                    >
                </div>

                <div class="campo-filtro">
                    <img
                        src="../imagens/icon_filtro.png"
                        alt=""
                    >

                    <select
                        name="especie"
                        onchange="this.form.submit()"
                        aria-label="Filtrar por espécie"
                    >
                        <option value="">
                            Todos os pets
                        </option>

                        <?php
                        $especies = [
                            'Cão',
                            'Gato',
                            'Ave',
                            'Coelho',
                            'Roedor',
                            'Outro'
                        ];
                        ?>

                        <?php foreach ($especies as $especie): ?>
                            <option
                                value="<?= escapar($especie) ?>"
                                <?= mb_strtolower($especieFiltro, 'UTF-8') === mb_strtolower($especie, 'UTF-8')
                                    ? 'selected'
                                    : '' ?>
                            >
                                <?= escapar($especie) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <?php if ($pesquisa !== '' || $especieFiltro !== ''): ?>
                    <a
                        href="meus_pets.php"
                        class="limpar-filtro"
                    >
                        Limpar
                    </a>
                <?php endif; ?>

            </form>

            <!-- ERRO -->
            <?php if ($erro !== null): ?>
                <div
                    class="mensagem-erro"
                    role="alert"
                >
                    <?= escapar($erro) ?>
                </div>
            <?php endif; ?>

            <!-- LISTA DE PETS -->
            <div class="lista-pets">

                <?php if (count($pets) > 0): ?>

                    <?php foreach ($pets as $pet): ?>

                        <?php
                        $nomePet = (string)($pet['nome'] ?? '');
                        $especiePet = (string)($pet['especie'] ?? '');
                        $racaPet = (string)($pet['raca'] ?? '');
                        $sexoPet = (string)($pet['sexo'] ?? '');
                        $nascimentoPet = (string)($pet['data_nascimento'] ?? '');
                        $ehProprietarioPrincipal = ((int)($pet['id_cliente'] ?? 0) === $idCliente);
                        $nomeTutorPrincipal = trim((string)($pet['tutor_principal'] ?? '')) ?: $nomeCliente;
                        $nomeTutorSecundario = trim((string)($pet['tutor_secundario'] ?? ''));
                        $emailTutorSecundario = trim((string)($pet['tutor_secundario_email'] ?? ''));

                        $sexoNormalizado = mb_strtolower(
                            trim($sexoPet),
                            'UTF-8'
                        );

                        $iconeSexo = in_array(
                            $sexoNormalizado,
                            ['fêmea', 'femea', 'f'],
                            true
                        )
                            ? '../imagens/icon_femea.png'
                            : '../imagens/icon_macho.png';
                        ?>

                        <article class="card-pet">

                            <!-- FOTO -->
                            <div class="foto-pet-quadrado">
                                <img
                                    src="<?= escapar(fotoPet($pet['foto'], $nomePet)) ?>"
                                    alt="Foto de <?= escapar($nomePet) ?>"
                                    class="foto-pet"
                                    onerror="this.onerror=null;this.src='../imagens/icon_patanull.png';"
                                >
                            </div>

                            <!-- INFORMAÇÕES -->
                            <div class="informacoes-pet">

                                <h2 class="nome-pet">
                                    <?= escapar($nomePet) ?>
                                </h2>

                                <div class="especie-raca">
                                    <span>
                                        <?= escapar($especiePet ?: 'Não informada') ?>
                                    </span>

                                    <span class="ponto-especie">
                                        <img
                                            src="../imagens/ponto_pet.png"
                                            alt=""
                                        >
                                    </span>

                                    <span>
                                        <?= escapar($racaPet ?: 'Raça não informada') ?>
                                    </span>
                                </div>

                                <div class="detalhes-pet">

                                    <span class="detalhe-com-icone">
                                        <img
                                            src="<?= escapar($iconeSexo) ?>"
                                            alt=""
                                        >
                                        <?= escapar($sexoPet ?: 'Não informado') ?>
                                    </span>

                                    <span class="separador-pet">|</span>

                                    <span class="detalhe-com-icone">
                                        <img
                                            src="../imagens/calendario_dash.jpeg"
                                            alt=""
                                        >
                                        <?= escapar(idadePet($nascimentoPet)) ?>
                                    </span>

                                    <span class="separador-pet">|</span>

                                    <span class="tutor-pet">
                                        <img
                                            src="../imagens/icon_perfil.png"
                                            alt=""
                                        >
                                        <strong>Tutor:</strong>
                                        <?= escapar($nomeTutorPrincipal) ?>
                                        <?php if ($nomeTutorSecundario !== ''): ?>
                                            <span class="separador-pet">|</span>
                                            <strong>2º Tutor:</strong>
                                            <?= escapar($nomeTutorSecundario) ?>
                                        <?php endif; ?>
                                    </span>

                                </div>

                            </div>

                            <!-- AÇÕES DO PET -->
                            <div class="acoes-card-pet">

                                <a
                                    href="prontuario.php?id_pet=<?= (int)$pet['id_pet'] ?>"
                                    class="botao-prontuario"
                                    title="Visualizar prontuário do pet"
                                >
                                    Prontuário
                                </a>

                                <div class="icones-acoes-pet">

                                    <button
                                        type="button"
                                        class="icone-acao-pet botao-editar-pet"
                                        data-id="<?= (int)$pet['id_pet'] ?>"
                                        data-nome="<?= escapar($nomePet) ?>"
                                        data-especie="<?= escapar($especiePet) ?>"
                                        data-raca="<?= escapar($racaPet) ?>"
                                        data-sexo="<?= escapar($sexoPet) ?>"
                                        data-nascimento="<?= escapar($nascimentoPet) ?>"
                                        data-id-cliente="<?= (int)$pet['id_cliente'] ?>"
                                        data-eh-principal="<?= $ehProprietarioPrincipal ? '1' : '0' ?>"
                                        data-tutor-secundario-nome="<?= escapar($nomeTutorSecundario) ?>"
                                        data-tutor-secundario-email="<?= escapar($emailTutorSecundario) ?>"
                                        title="Editar pet"
                                        aria-label="Editar <?= escapar($nomePet) ?>"
                                    >
                                        <img
                                            src="../imagens/icon_editar.png"
                                            alt="Editar"
                                        >
                                    </button>

                                    <?php if ($ehProprietarioPrincipal): ?>
                                        <button
                                            type="button"
                                            class="icone-acao-pet botao-excluir-pet"
                                            data-id="<?= (int)$pet['id_pet'] ?>"
                                            data-nome="<?= escapar($nomePet) ?>"
                                            title="Excluir pet"
                                            aria-label="Excluir <?= escapar($nomePet) ?>"
                                        >
                                            <img
                                                src="../imagens/icon_excluir.png"
                                                alt="Excluir"
                                            >
                                        </button>
                                    <?php endif; ?>

                                </div>

                            </div>

                        </article>

                    <?php endforeach; ?>

                <?php else: ?>

                    <div class="vazio">
                        <img
                            src="../imagens/icon_pets.png"
                            alt=""
                        >

                        <h3>Nenhum pet encontrado</h3>

                        <p>
                            <?php if ($pesquisa !== '' || $especieFiltro !== ''): ?>
                                Nenhum dos seus pets corresponde à pesquisa ou ao filtro selecionado.
                            <?php else: ?>
                                Você ainda não possui animais vinculados à sua conta.
                            <?php endif; ?>
                        </p>
                    </div>

                <?php endif; ?>

            </div>

        </section>

    </section>

</main>

<!-- ==========================================================
     MODAL EDITAR PET
     ========================================================== -->

<div class="modal-overlay" id="modalEditarPet" aria-hidden="true">

    <div
        class="modal-pet modal-editar"
        role="dialog"
        aria-modal="true"
        aria-labelledby="tituloModalEditar"
    >

        <button
            type="button"
            class="modal-fechar"
            data-fechar-modal="modalEditarPet"
            aria-label="Fechar"
        >
            &times;
        </button>

        <div class="modal-cabecalho">
            <div class="modal-icone editar">
                <img
                    src="../imagens/icon_editar.png"
                    alt=""
                >
            </div>

            <div>
                <h2 id="tituloModalEditar">Editar Pet</h2>
                <p>Atualize as informações do pet.</p>
            </div>
        </div>

        <form
            action="editar-meu-pet.php"
            method="POST"
            enctype="multipart/form-data"
        >

            <input
                type="hidden"
                name="csrf"
                value="<?= escapar($csrfPet) ?>"
            >

            <input
                type="hidden"
                name="id_pet"
                id="editar_id_pet"
            >

            <div class="form-grid-modal">

                <div class="campo-modal campo-largo">
                    <label for="editar_nome">Nome do pet</label>
                    <input
                        type="text"
                        name="nome"
                        id="editar_nome"
                        maxlength="100"
                        required
                    >
                </div>

                <div class="campo-modal">
                    <label for="editar_especie">Espécie</label>
                    <select
                        name="especie"
                        id="editar_especie"
                        required
                    >
                        <option value="">Selecione</option>
                        <option value="Cão">Cão</option>
                        <option value="Gato">Gato</option>
                        <option value="Ave">Ave</option>
                        <option value="Coelho">Coelho</option>
                        <option value="Roedor">Roedor</option>
                        <option value="Outro">Outro</option>
                    </select>
                </div>

                <div class="campo-modal">
                    <label for="editar_raca">Raça</label>
                    <input
                        type="text"
                        name="raca"
                        id="editar_raca"
                        maxlength="100"
                    >
                </div>

                <div class="campo-modal">
                    <label for="editar_sexo">Sexo</label>
                    <select
                        name="sexo"
                        id="editar_sexo"
                        required
                    >
                        <option value="">Selecione</option>
                        <option value="Macho">Macho</option>
                        <option value="Fêmea">Fêmea</option>
                    </select>
                </div>

                <div class="campo-modal">
                    <label for="editar_data_nascimento">
                        Data de nascimento
                    </label>
                    <input
                        type="date"
                        name="data_nascimento"
                        id="editar_data_nascimento"
                    >
                </div>

                <div class="campo-modal campo-largo" id="grupo_editar_tutor_secundario">
                    <label for="editar_tutor_secundario">
                        Tutor secundário (E-mail ou CPF)
                    </label>
                    <div class="linha-tutor-secundario-modal">
                        <input
                            type="text"
                            name="tutor_secundario_busca"
                            id="editar_tutor_secundario"
                            placeholder="E-mail ou CPF do 2º tutor"
                        >
                        <button
                            type="button"
                            id="btnRemoverTutorSecundario"
                            class="btn-remover-tutor-sec"
                            title="Remover tutor secundário"
                            hidden
                        >
                            Remover
                        </button>
                    </div>
                    <small id="status_tutor_secundario" style="color: #666; font-size: 0.8rem;"></small>
                </div>

            </div>

            <div class="campo-modal campo-foto-modal">
                <label for="editar_foto">Alterar foto</label>
                <input
                    type="file"
                    name="foto"
                    id="editar_foto"
                    accept="image/png,image/jpeg,image/webp"
                >
                <small>
                    Deixe vazio para manter a foto atual.
                </small>
            </div>

            <div class="modal-acoes">
                <button
                    type="button"
                    class="btn-modal cancelar"
                    data-fechar-modal="modalEditarPet"
                >
                    Cancelar
                </button>

                <button
                    type="submit"
                    class="btn-modal salvar"
                >
                    Salvar alterações
                </button>
            </div>

        </form>

    </div>

</div>

<!-- ==========================================================
     MODAL EXCLUIR PET
     ========================================================== -->

<div class="modal-overlay" id="modalExcluirPet" aria-hidden="true">

    <div
        class="modal-pet modal-excluir"
        role="dialog"
        aria-modal="true"
        aria-labelledby="tituloModalExcluir"
    >

        <button
            type="button"
            class="modal-fechar"
            data-fechar-modal="modalExcluirPet"
            aria-label="Fechar"
        >
            &times;
        </button>

        <div class="excluir-conteudo">

            <div class="modal-icone excluir">
                <img
                    src="../imagens/icon_excluir.png"
                    alt=""
                >
            </div>

            <h2 id="tituloModalExcluir">Excluir pet?</h2>

            <p>
                Tem certeza que deseja excluir o pet
                <strong id="nomePetExcluir"></strong>?
            </p>

            <span class="aviso-exclusao">
                Essa ação não poderá ser desfeita.
            </span>

        </div>

        <form
            action="excluir-meu-pet.php"
            method="POST"
        >

            <input
                type="hidden"
                name="csrf"
                value="<?= escapar($csrfPet) ?>"
            >

            <input
                type="hidden"
                name="id_pet"
                id="excluir_id_pet"
            >

            <div class="modal-acoes">
                <button
                    type="button"
                    class="btn-modal cancelar"
                    data-fechar-modal="modalExcluirPet"
                >
                    Cancelar
                </button>

                <button
                    type="submit"
                    class="btn-modal excluir-confirmar"
                >
                    Excluir pet
                </button>
            </div>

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
<script src="../java/pets.js?v=20261209" defer></script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>
</html> 