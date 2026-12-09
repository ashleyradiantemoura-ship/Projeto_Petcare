<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../php/conexao.php';

/* ==========================================================
   SESSÃO
   ========================================================== */

$idFuncionario = $_SESSION['funcionario_id']
    ?? $_SESSION['id_funcionario']
    ?? null;

$nome = $_SESSION['funcionario_nome']
    ?? $_SESSION['nome']
    ?? null;

$cargo = $_SESSION['funcionario_cargo']
    ?? $_SESSION['cargo']
    ?? null;

if (
    empty($idFuncionario) ||
    empty($nome) ||
    empty($cargo)
) {
    header('Location: login.html');
    exit;
}

$_SESSION['funcionario_id'] = $idFuncionario;
$_SESSION['funcionario_nome'] = $nome;
$_SESSION['funcionario_cargo'] = $cargo;

$_SESSION['id_funcionario'] = $idFuncionario;
$_SESSION['nome'] = $nome;
$_SESSION['cargo'] = $cargo;

/* ==========================================================
   FUNÇÕES
   ========================================================== */

function escapar($valor)
{
    return htmlspecialchars(
        (string) ($valor ?? ''),
        ENT_QUOTES,
        'UTF-8'
    );
}

function resolverFotoNavbarPets(?string $caminho): string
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

/* ==========================================================
   FOTO DO PERFIL NA NAVBAR
   ========================================================== */

$fotoPerfilSessao = (string) ($_SESSION['foto_perfil'] ?? '');

try {
    $temColunaFoto = (bool) $pdo
        ->query("SHOW COLUMNS FROM funcionarios LIKE 'foto'")
        ->fetch();

    if ($temColunaFoto) {
        $stmtFoto = $pdo->prepare(
            'SELECT foto FROM funcionarios WHERE id_funcionario = :id LIMIT 1'
        );
        $stmtFoto->execute([':id' => (int) $idFuncionario]);
        $fotoBanco = $stmtFoto->fetchColumn();

        if (!empty($fotoBanco)) {
            $fotoPerfilSessao = (string) $fotoBanco;
            $_SESSION['foto_perfil'] = $fotoPerfilSessao;
        }
    }
} catch (Throwable $e) {
    // Mantém a foto da sessão ou o ícone padrão.
}

$fotoPerfilNavbar = resolverFotoNavbarPets($fotoPerfilSessao);
$temFotoPersonalizada = ($fotoPerfilNavbar !== '../imagens/icon_perfil.png');

/* ==========================================================
   TOKEN CSRF
   ========================================================== */

if (empty($_SESSION['csrf_pet'])) {
    $_SESSION['csrf_pet'] = bin2hex(
        random_bytes(32)
    );
}

$csrf = $_SESSION['csrf_pet'];

/* ==========================================================
   ESPÉCIE
   ========================================================== */

function formatarEspecie($especie)
{
    $especie = trim((string) $especie);

    $chave = mb_strtolower(
        $especie,
        'UTF-8'
    );

    $especies = [
        'cao' => 'Cão',
        'cão' => 'Cão',
        'cachorro' => 'Cão',
        'cachorros' => 'Cão',

        'gato' => 'Gato',
        'gatos' => 'Gato',

        'ave' => 'Ave',
        'aves' => 'Ave',

        'coelho' => 'Coelho',

        'roedor' => 'Roedor',

        'outro' => 'Outro'
    ];

    return $especies[$chave]
        ?? ($especie ?: 'Não informada');
}

/* ==========================================================
   SEXO
   ========================================================== */

function formatarSexo($sexo)
{
    $sexo = trim((string) $sexo);

    $chave = mb_strtolower(
        $sexo,
        'UTF-8'
    );

    if (
        in_array(
            $chave,
            ['m', 'macho', 'masculino'],
            true
        )
    ) {
        return 'Macho';
    }

    if (
        in_array(
            $chave,
            [
                'f',
                'fêmea',
                'femea',
                'feminino'
            ],
            true
        )
    ) {
        return 'Fêmea';
    }

    return $sexo !== ''
        ? ucfirst($sexo)
        : 'Não informado';
}

/* ==========================================================
   IDADE
   ========================================================== */

function calcularIdade($dataNascimento)
{
    if (
        empty($dataNascimento) ||
        $dataNascimento === '0000-00-00'
    ) {
        return 'Idade não informada';
    }

    try {
        $nascimento = new DateTime(
            $dataNascimento
        );

        $hoje = new DateTime();

        if ($nascimento > $hoje) {
            return 'Data inválida';
        }

        $idade = $nascimento->diff($hoje);

        if ($idade->y > 0) {
            return $idade->y .
                (
                    $idade->y === 1
                        ? ' ano'
                        : ' anos'
                );
        }

        if ($idade->m > 0) {
            return $idade->m .
                (
                    $idade->m === 1
                        ? ' mês'
                        : ' meses'
                );
        }

        return $idade->d .
            (
                $idade->d === 1
                    ? ' dia'
                    : ' dias'
            );
    } catch (Exception $e) {
        return 'Idade não informada';
    }
}

function caminhoFotoPet($foto, $nomePet = '')
{
    $foto = trim((string) $foto);

    if ($foto === '') {
        return '../imagens/icon_patanull.png';
    }

    if (
        preg_match(
            '~^(https?://|/|\.\./|\./)~i',
            $foto
        )
    ) {
        return $foto;
    }

    // Se estiver guardado apenas com o nome do ficheiro, adiciona o caminho da pasta
    return '../imagens/' . $foto;
}

/* ==========================================================
   FILTROS
   ========================================================== */

$pesquisa = trim(
    $_GET['pesquisa'] ?? ''
);

$especieFiltro = trim(
    $_GET['especie'] ?? ''
);

$pets = [];
$clientes = [];
$erroBanco = '';

/* ==========================================================
   BUSCAR CLIENTES
   ========================================================== */

try {
    $sqlClientes = "
        SELECT
            id_cliente,
            nome
        FROM clientes
        ORDER BY nome ASC
    ";

    $consultaClientes = $pdo->query($sqlClientes);

    $clientes = $consultaClientes->fetchAll(
        PDO::FETCH_ASSOC
    );
} catch (PDOException $e) {
    error_log(
        'Erro ao buscar clientes: ' .
        $e->getMessage()
    );
}

/* ==========================================================
   BUSCAR PETS
   ========================================================== */

try {
    $sql = "
        SELECT
            p.id_pet,
            p.id_cliente,
            p.id_tutor_secundario,
            p.nome,
            p.especie,
            p.raca,
            p.sexo,
            p.data_nascimento,
            p.foto,
            c.nome AS tutor,
            c2.nome AS tutor_secundario
        FROM pets p
        LEFT JOIN clientes c
            ON c.id_cliente = p.id_cliente
        LEFT JOIN clientes c2
            ON c2.id_cliente = p.id_tutor_secundario
        WHERE 1 = 1
    ";

    $parametros = [];

    /* BUSCA */
    if ($pesquisa !== '') {
        $sql .= "
            AND (
                p.nome LIKE :nome
                OR p.raca LIKE :raca
                OR c.nome LIKE :tutor
                OR c2.nome LIKE :tutor_sec
            )
        ";

        $termo = '%' . $pesquisa . '%';

        $parametros[':nome'] = $termo;
        $parametros[':raca'] = $termo;
        $parametros[':tutor'] = $termo;
        $parametros[':tutor_sec'] = $termo;
    }

    /* FILTRO ESPÉCIE */
    if ($especieFiltro !== '') {
        $chaveEspecie = mb_strtolower(
            $especieFiltro,
            'UTF-8'
        );

        if (
            in_array(
                $chaveEspecie,
                ['cão', 'cao'],
                true
            )
        ) {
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
                AND LOWER(p.especie)
                = LOWER(:especie)
            ";

            $parametros[':especie'] = $especieFiltro;
        }
    }

    $sql .= "
        ORDER BY p.nome ASC
    ";

    $consulta = $pdo->prepare($sql);
    $consulta->execute($parametros);

    $pets = $consulta->fetchAll(
        PDO::FETCH_ASSOC
    );
} catch (PDOException $e) {
    $pets = [];

    error_log(
        'Erro na página pets.php: ' .
        $e->getMessage()
    );

    $erroBanco = 'Não foi possível carregar os pets. Verifique a conexão com o banco.';
}

?>

<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pets - PetCare</title>

    <link rel="stylesheet" href="../style/pets.css?v=20261211">
    <link rel="stylesheet" href="../style/notificacoes_navbar.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <style>
        .icone-perfil.tem-foto {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            object-fit: cover;
            object-position: center;
        }

        .detalhes-pet .tutor-pet {
            flex-wrap: wrap;
            white-space: normal;
        }

        /* Organização limpa do modal Editar Pet com 2 tutores */
        #modalEditarPet .modal-pet.modal-editar {
            max-width: 560px;
            max-height: 92vh;
            overflow-y: auto;
        }

        #modalEditarPet .form-grid-modal {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px 14px;
            align-items: start;
        }

        #modalEditarPet .campo-modal.campo-largo {
            grid-column: 1 / -1;
        }

        #modalEditarPet .campo-modal label {
            display: block;
            margin-bottom: 5px;
            font-size: 12px;
            font-weight: 600;
            color: #315e5c;
        }

        #modalEditarPet .campo-modal input,
        #modalEditarPet .campo-modal select {
            width: 100%;
            height: 38px;
            box-sizing: border-box;
        }

        #modalEditarPet .campo-foto-modal {
            margin-top: 12px;
        }

        @media (max-width: 540px) {
            #modalEditarPet .form-grid-modal {
                grid-template-columns: 1fr;
            }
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

        <span class="titulo-navbar">Pets</span>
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
                >
                    <?= escapar($cargo) ?>
                </span>

            </div>

        </div>

    </div>

</header>

<div class="fundo-menu" id="fundoMenu"></div>

<aside class="menu-lateral" id="menuLateral">

    <div class="menu-cabecalho">

        <a href="dashboard_funcionario.php" class="link-logo-menu">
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

        <a href="dashboard_funcionario.php" class="item-menu">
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

        <a href="../html/pets.php" class="item-menu ativo">
            <span class="icone-menu">
                <img src="../imagens/icon_pets.png" alt="">
            </span>
            <span class="texto-menu">Pets</span>
        </a>

        <a href="../html/avisos.php" class="item-menu">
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

<!-- ==========================================================
     CONTEÚDO
     ========================================================== -->

<main class="conteudo-pets">

    <section class="secao-pets">

        <!-- ==================================================
             TOPO
             ================================================== -->

        <div class="topo-pets">

            <a
                href="cad_pet.php"
                class="botao-novo"
            >
                + Novo Pet
            </a>

        </div>

        <section class="dashboard-filtros">

            <!-- ==================================================
                 FILTROS
                 ================================================== -->

            <form
                class="filtros"
                method="GET"
                action="pets.php"
            >

                <div class="campo-busca">
                    <input
                        type="search"
                        name="pesquisa"
                        id="buscarPets"
                        placeholder="Buscar pets..."
                        aria-label="Buscar pets ou tutores"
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
                                    : ''
                                ?>
                            >
                                <?= escapar($especie) ?>
                            </option>

                        <?php endforeach; ?>

                    </select>

                </div>

                <?php if ($pesquisa !== '' || $especieFiltro !== ''): ?>

                    <a
                        href="pets.php"
                        class="limpar-filtro"
                    >
                        Limpar
                    </a>

                <?php endif; ?>

            </form>

            <!-- ==================================================
                 ERRO
                 ================================================== -->

            <?php if ($erroBanco !== ''): ?>

                <div class="mensagem-erro">
                    <?= escapar($erroBanco) ?>
                </div>

            <?php endif; ?>

            <!-- ==================================================
                 LISTA DE PETS
                 ================================================== -->

            <div class="lista-pets">

                <?php if (count($pets) > 0): ?>

                    <?php foreach ($pets as $pet): ?>

                        <?php
                        $foto = caminhoFotoPet(
                            $pet['foto'] ?? '',
                            $pet['nome'] ?? ''
                        );

                        $nomePet = $pet['nome'] ?? 'Pet sem nome';

                        $especie = formatarEspecie(
                            $pet['especie'] ?? ''
                        );

                        $raca = trim(
                            (string) ($pet['raca'] ?? '')
                        );

                        $sexo = formatarSexo(
                            $pet['sexo'] ?? ''
                        );

                        $idade = calcularIdade(
                            $pet['data_nascimento'] ?? null
                        );

                        $tutor = trim(
                            (string) ($pet['tutor'] ?? '')
                        );

                        if ($tutor === '') {
                            $tutor = 'Tutor não informado';
                        }

                        $tutorSecundario = trim(
                            (string) ($pet['tutor_secundario'] ?? '')
                        );
                        ?>

                        <article class="card-pet">

                            <!-- FOTO -->

                            <div class="foto-pet-quadrado">

                                <img
                                    src="<?= escapar($foto) ?>"
                                    alt="Foto de <?= escapar($nomePet) ?>"
                                    class="foto-pet"
                                    onerror="this.onerror=null;this.src='../imagens/icon_pets.png';"
                                >

                            </div>

                            <!-- INFORMAÇÕES -->

                            <div class="informacoes-pet">

                                <h2 class="nome-pet">
                                    <?= escapar($nomePet) ?>
                                </h2>

                                <div class="especie-raca">

                                    <span>
                                        <?= escapar($especie) ?>
                                    </span>

                                    <span class="ponto-especie">
                                        <img src="../imagens/ponto_pet.png" alt="">
                                    </span>

                                    <span>
                                        <?= escapar(
                                            $raca !== ''
                                                ? $raca
                                                : 'Raça não informada'
                                        ) ?>
                                    </span>

                                </div>

                                <div class="detalhes-pet">

                                    <!-- SEXO: ÍCONE AUTOMÁTICO -->
                                    <span class="detalhe-com-icone">
                                        <img
                                            src="<?= mb_strtolower($sexo, 'UTF-8') === 'fêmea'
                                                ? '../imagens/icon_femea.png'
                                                : '../imagens/icon_macho.png' ?>"
                                            alt=""
                                        >
                                        <?= escapar($sexo) ?>
                                    </span>

                                    <span class="separador-pet">|</span>

                                    <!-- IDADE: ÍCONE FIXO -->
                                    <span class="detalhe-com-icone">
                                        <img src="../imagens/calendario_dash.jpeg" alt="">
                                        <?= escapar($idade) ?>
                                    </span>

                                    <span class="separador-pet">|</span>

                                    <!-- TUTOR -->
                                    <span class="tutor-pet">
                                        <img src="../imagens/icon_perfil.png" alt="">
                                        <strong>Tutor:</strong>
                                        <?= escapar($tutor) ?>
                                        <?php if ($tutorSecundario !== ''): ?>
                                            <span class="separador-pet">|</span>
                                            <strong>2º Tutor:</strong>
                                            <?= escapar($tutorSecundario) ?>
                                        <?php endif; ?>
                                    </span>

                                </div>

                            </div>

                            <!-- ==================================================
                                 AÇÕES
                                 ================================================== -->

                            <div class="acoes-card-pet">

                                <a
                                    href="prontuario.php?id_pet=<?= (int) $pet['id_pet'] ?>"
                                    class="botao-prontuario"
                                >
                                    Prontuário
                                </a>

                                <div class="icones-acoes-pet">

                                    <!-- EDITAR -->
                                    <button
                                        type="button"
                                        class="icone-acao-pet botao-editar-pet"
                                        data-id="<?= (int) $pet['id_pet'] ?>"
                                        data-nome="<?= escapar($nomePet) ?>"
                                        data-especie="<?= escapar($especie) ?>"
                                        data-raca="<?= escapar($raca) ?>"
                                        data-sexo="<?= escapar($sexo) ?>"
                                        data-nascimento="<?= escapar($pet['data_nascimento'] ?? '') ?>"
                                        data-id-cliente="<?= (int) $pet['id_cliente'] ?>"
                                        data-id-secundario="<?= (int) ($pet['id_tutor_secundario'] ?? 0) ?: '' ?>"
                                        title="Editar pet"
                                    >
                                        <img
                                            src="../imagens/icon_editar.png"
                                            alt="Editar"
                                        >
                                    </button>

                                    <!-- EXCLUIR -->
                                    <button
                                        type="button"
                                        class="icone-acao-pet botao-excluir-pet"
                                        data-id="<?= (int) $pet['id_pet'] ?>"
                                        data-nome="<?= escapar($nomePet) ?>"
                                        title="Excluir pet"
                                    >
                                        <img
                                            src="../imagens/icon_excluir.png"
                                            alt="Excluir"
                                        >
                                    </button>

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

                        <h3>
                            Nenhum pet encontrado
                        </h3>

                        <p>
                            Ainda não há pets cadastrados
                            ou nenhum pet corresponde à pesquisa.
                        </p>

                        <a
                            href="cad_pet.php"
                            class="botao-novo"
                        >
                            Novo Pet
                        </a>

                    </div>

                <?php endif; ?>

            </div>

        </section>

    </section>

</main>

<!-- ==========================================================
     MODAL EDITAR PET
     ========================================================== -->

<div
    class="modal-overlay"
    id="modalEditarPet"
    aria-hidden="true"
>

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
                <h2 id="tituloModalEditar">
                    Editar Pet
                </h2>

                <p>
                    Atualize as informações do pet.
                </p>
            </div>

        </div>

        <form
            action="editar-pet.php"
            method="POST"
            enctype="multipart/form-data"
        >

            <input
                type="hidden"
                name="csrf"
                value="<?= escapar($csrf) ?>"
            >

            <input
                type="hidden"
                name="id_pet"
                id="editar_id_pet"
            >

            <div class="form-grid-modal">

                <!-- NOME -->
                <div class="campo-modal campo-largo">
                    <label for="editar_nome">
                        Nome do pet
                    </label>

                    <input
                        type="text"
                        name="nome"
                        id="editar_nome"
                        maxlength="100"
                        required
                    >
                </div>

                <!-- ESPÉCIE -->
                <div class="campo-modal">
                    <label for="editar_especie">
                        Espécie
                    </label>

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

                <!-- RAÇA -->
                <div class="campo-modal">
                    <label for="editar_raca">
                        Raça
                    </label>

                    <input
                        type="text"
                        name="raca"
                        id="editar_raca"
                        maxlength="100"
                    >
                </div>

                <!-- SEXO -->
                <div class="campo-modal">
                    <label for="editar_sexo">
                        Sexo
                    </label>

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

                <!-- DATA NASCIMENTO -->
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

                <!-- TUTOR PRINCIPAL -->
                <div class="campo-modal">
                    <label for="editar_id_cliente">
                        Tutor Principal
                    </label>

                    <select
                        name="id_cliente"
                        id="editar_id_cliente"
                        required
                    >
                        <option value="">Selecione o tutor</option>

                        <?php foreach ($clientes as $cliente): ?>
                            <option value="<?= (int) $cliente['id_cliente'] ?>">
                                <?= escapar($cliente['nome']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <!-- TUTOR SECUNDÁRIO -->
                <div class="campo-modal">
                    <label for="editar_id_secundario">
                        Tutor Secundário (opcional)
                    </label>

                    <select
                        name="id_tutor_secundario"
                        id="editar_id_secundario"
                    >
                        <option value="">Nenhum</option>

                        <?php foreach ($clientes as $cliente): ?>
                            <option value="<?= (int) $cliente['id_cliente'] ?>">
                                <?= escapar($cliente['nome']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

            </div>

            <!-- FOTO -->
            <div class="campo-modal campo-foto-modal">
                <label for="editar_foto">
                    Alterar foto
                </label>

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

            <!-- BOTÕES -->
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

<div
    class="modal-overlay"
    id="modalExcluirPet"
    aria-hidden="true"
>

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

            <h2 id="tituloModalExcluir">
                Excluir pet?
            </h2>

            <p>
                Tem certeza que deseja excluir o pet
                <strong id="nomePetExcluir"></strong>?
            </p>

            <span class="aviso-exclusao">
                Essa ação não poderá ser desfeita.
            </span>

        </div>

        <form
            action="excluir-pet.php"
            method="POST"
        >

            <input
                type="hidden"
                name="csrf"
                value="<?= escapar($csrf) ?>"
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

<script src="../java/menu.js"></script>
<script src="../java/pets.js"></script>
<script>
(() => {
    const selectPrincipal = document.getElementById('editar_id_cliente');
    const selectSecundario = document.getElementById('editar_id_secundario');
    const formEditar = document.querySelector('#modalEditarPet form');

    // Garante preenchimento do 2º tutor ao abrir o modal
    document.querySelectorAll('.botao-editar-pet').forEach((btn) => {
        btn.addEventListener('click', () => {
            if (!selectSecundario) return;
            const idSec = btn.dataset.idSecundario || '';
            setTimeout(() => {
                selectSecundario.value = idSec;
                validarTutoresDistintos();
            }, 0);
        });
    });

    // Impede que Tutor Principal e Tutor Secundário sejam a mesma pessoa
    function validarTutoresDistintos() {
        if (!selectPrincipal || !selectSecundario) return true;
        if (
            selectPrincipal.value !== '' &&
            selectSecundario.value !== '' &&
            selectPrincipal.value === selectSecundario.value
        ) {
            selectSecundario.setCustomValidity('O tutor secundário deve ser diferente do tutor principal.');
            return false;
        }
        selectSecundario.setCustomValidity('');
        return true;
    }

    if (selectPrincipal && selectSecundario) {
        selectPrincipal.addEventListener('change', validarTutoresDistintos);
        selectSecundario.addEventListener('change', validarTutoresDistintos);
    }

    if (formEditar) {
        formEditar.addEventListener('submit', (e) => {
            if (!validarTutoresDistintos()) {
                e.preventDefault();
                selectSecundario.reportValidity();
            }
        });
    }
})();
</script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>

</html>