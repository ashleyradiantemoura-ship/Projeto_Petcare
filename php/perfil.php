<?php
ini_set('display_errors', '1');
ini_set('display_startup_errors', '1');
error_reporting(E_ALL);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/conexao.php';
require_once __DIR__ . '/helpers.php';

$mensagem = '';
$erro = '';
$usuario = null;
$cargosDisponiveis = [];

// =====================================================
// 1. IDENTIFICAR O USUÁRIO LOGADO (CLIENTE X FUNCIONÁRIO)
// =====================================================

$idCliente = (int) (
    $_SESSION['id_cliente']
    ?? $_SESSION['cliente_id']
    ?? 0
);

$idFuncionario = (int) (
    $_SESSION['id_funcionario']
    ?? $_SESSION['funcionario_id']
    ?? 0
);

$tipoParametro = strtolower(trim((string) (
    $_POST['tipo']
    ?? $_GET['tipo']
    ?? ''
)));

$tipoSessao = strtolower(trim((string) (
    $_SESSION['tipo_usuario']
    ?? $_SESSION['tipo_conta']
    ?? ''
)));

if (in_array($tipoParametro, ['funcionario', 'funcionário'], true) && $idFuncionario > 0) {
    $ehCliente = false;
} elseif ($tipoParametro === 'cliente' && $idCliente > 0) {
    $ehCliente = true;
} elseif (in_array($tipoSessao, ['funcionario', 'funcionário'], true) && $idFuncionario > 0) {
    $ehCliente = false;
} elseif ($tipoSessao === 'cliente' && $idCliente > 0) {
    $ehCliente = true;
} elseif ($idFuncionario > 0 && $idCliente <= 0) {
    $ehCliente = false;
} elseif ($idCliente > 0 && $idFuncionario <= 0) {
    $ehCliente = true;
} else {
    header('Location: ../html/login.html');
    exit;
}

$tipoContaAtual = $ehCliente ? 'cliente' : 'funcionario';
$idConta = $ehCliente ? $idCliente : $idFuncionario;

if ($idConta <= 0) {
    header('Location: ../html/login.html');
    exit;
}

$tabelaConta = $ehCliente ? 'clientes' : 'funcionarios';
$colunaId = $ehCliente ? 'id_cliente' : 'id_funcionario';

// =====================================================
// 2. LINKS DE NAVEGAÇÃO
// =====================================================

if ($ehCliente) {
    $linkDashboard = '../html/dashboard_cliente.php';
    $linkAgenda = '../html/agendamento_cliente.php';
    $linkPets = '../html/meus_pets.php';
    $linkPerfil = 'perfil.php?tipo=cliente';
} else {
    $linkDashboard = '../html/dashboard_funcionario.php';
    $linkAgenda = '../html/agenda_funcionario.php';
    $linkPets = '../html/pets.php';
    $linkPerfil = 'perfil.php?tipo=funcionario';
}

$linkAvisos = '../html/avisos.php';
$linkSair = 'sair.php';

// =====================================================
// 3. FUNÇÕES DE SEGURANÇA
// =====================================================

if (!function_exists('perfilEscapar')) {
    function perfilEscapar($valor): string
    {
        return htmlspecialchars(
            (string) ($valor ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );
    }
}

if (!function_exists('escaparAvisos')) {
    function escaparAvisos($valor): string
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

// =====================================================
// 4. CONEXÃO COM O BANCO
// =====================================================

if (!isset($pdo) || !($pdo instanceof PDO)) {
    exit('Erro: conexao.php não disponibilizou a conexão PDO.');
}

// =====================================================
// 5. CONSULTA DO PERFIL (INCLUINDO id_cargo E ativo)
// =====================================================

if ($ehCliente) {
    $selectConta = "
        SELECT
            id_cliente AS id_usuario,
            nome,
            telefone,
            email,
            cpf,
            data_nascimento,
            foto AS foto_perfil,
            NULL AS id_cargo,
            1 AS ativo,
            'Cliente' AS cargo,
            NULL AS especialidade,
            NULL AS crmv,
            NULL AS unidade
        FROM clientes
        WHERE id_cliente = :id
        LIMIT 1
    ";
} else {
    $selectConta = "
        SELECT
            f.id_funcionario AS id_usuario,
            f.nome,
            f.telefone,
            f.email,
            f.cpf,
            f.data_nascimento,
            f.foto AS foto_perfil,
            f.id_cargo,
            f.ativo,
            c.nome AS cargo,
            f.especialidade,
            f.crmv,
            f.unidade
        FROM funcionarios f
        LEFT JOIN cargos c
            ON c.id_cargo = f.id_cargo
        WHERE f.id_funcionario = :id
        LIMIT 1
    ";
}

// =====================================================
// 6. CARREGAR USUÁRIO E CARGOS PERMITIDOS
// =====================================================

try {
    $stmt = $pdo->prepare($selectConta);
    $stmt->execute(['id' => $idConta]);

    $usuario = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$usuario) {
        $_SESSION = [];
        session_destroy();

        header('Location: ../html/login.html');
        exit;
    }

    // Verifica no banco se o usuário logado é realmente Administrador (id_cargo = 1)
    $ehAdminLogado = (
        !$ehCliente
        && (int) ($usuario['id_cargo'] ?? 0) === 1
        && (int) ($usuario['ativo'] ?? 0) === 1
    );

    if (!$ehCliente) {
        if ($ehAdminLogado) {
            // Admin vê todos os cargos ativos
            $stmtCargos = $pdo->query("
                SELECT id_cargo, nome
                FROM cargos
                WHERE ativo = 1
                ORDER BY nome
            ");
        } else {
            // Funcionário comum vê todos os outros cargos, EXCETO Administrador (id_cargo <> 1)
            $stmtCargos = $pdo->query("
                SELECT id_cargo, nome
                FROM cargos
                WHERE id_cargo <> 1
                  AND ativo = 1
                ORDER BY nome
            ");
        }

        $cargosDisponiveis = $stmtCargos->fetchAll(
            PDO::FETCH_ASSOC
        );
    }
} catch (Throwable $e) {
    error_log('Erro ao carregar perfil: ' . $e->getMessage());

    http_response_code(500);
    exit(
        'Não foi possível carregar o perfil. ' .
        'Verifique a conexão e as tabelas do banco PetCare.'
    );
}

// =====================================================
// 7. PROCESSAR EDIÇÃO DO PERFIL
// =====================================================

if (
    $_SERVER['REQUEST_METHOD'] === 'POST'
    && isset($_POST['remover_foto'])
) {
    try {
        $fotoAtual = trim(
            (string) ($usuario['foto_perfil'] ?? '')
        );

        $stmtRemover = $pdo->prepare(
            "UPDATE {$tabelaConta}
             SET foto = NULL
             WHERE {$colunaId} = :id"
        );

        $stmtRemover->execute([
            'id' => $idConta
        ]);

        $pastaPerfis = realpath(
            __DIR__ . '/../imagens/perfis'
        );

        if ($pastaPerfis && $fotoAtual !== '') {
            $nomeArquivo = basename(
                str_replace('\\', '/', $fotoAtual)
            );

            $arquivoFoto = $pastaPerfis
                . DIRECTORY_SEPARATOR
                . $nomeArquivo;

            if (is_file($arquivoFoto)) {
                unlink($arquivoFoto);
            }
        }

        $usuario['foto_perfil'] = null;
        $mensagem = 'Foto de perfil removida com sucesso!';

    } catch (Throwable $e) {
        error_log(
            'Erro ao remover foto de perfil: '
            . $e->getMessage()
        );

        $erro = 'Não foi possível remover a foto. Tente novamente.';
    }

} elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nome = trim($_POST['nome'] ?? '');
    $telefone = trim($_POST['telefone'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $cpf = trim($_POST['cpf'] ?? '');
    $dataNascimento = trim($_POST['data_nascimento'] ?? '');

    $especialidade = trim($_POST['especialidade'] ?? '');
    $crmv = trim($_POST['crmv'] ?? '');
    $unidade = trim($_POST['unidade'] ?? '');

    $idCargoNovo = null;

    if ($dataNascimento !== '') {
        if (preg_match('/^\d{2}\/\d{2}\/\d{4}$/', $dataNascimento)) {
            $dataObjeto = DateTime::createFromFormat(
                '!d/m/Y',
                $dataNascimento
            );

            if (
                !$dataObjeto ||
                $dataObjeto->format('d/m/Y') !== $dataNascimento
            ) {
                $erro = 'Informe uma data de nascimento válida.';
            } else {
                $dataNascimento = $dataObjeto->format('Y-m-d');
            }
        } elseif (preg_match('/^\d{4}-\d{2}-\d{2}$/', $dataNascimento)) {
            $dataObjeto = DateTime::createFromFormat(
                '!Y-m-d',
                $dataNascimento
            );

            if (
                !$dataObjeto ||
                $dataObjeto->format('Y-m-d') !== $dataNascimento
            ) {
                $erro = 'Informe uma data de nascimento válida.';
            }
        } else {
            $erro = 'Use o formato DD/MM/AAAA para a data.';
        }
    } else {
        $dataNascimento = null;
    }

    if ($erro === '' && ($nome === '' || $email === '')) {
        $erro = 'Preencha pelo menos o nome e o e-mail.';
    }

    if (
        $erro === '' &&
        !filter_var($email, FILTER_VALIDATE_EMAIL)
    ) {
        $erro = 'Digite um endereço de e-mail válido.';
    }

    $destinoFisico = null;
    $caminhoBanco = null;
    $fotoAnterior = trim((string) ($usuario['foto_perfil'] ?? ''));

    if (
        $erro === '' &&
        isset($_FILES['foto']) &&
        $_FILES['foto']['error'] !== UPLOAD_ERR_NO_FILE
    ) {
        if ($_FILES['foto']['error'] !== UPLOAD_ERR_OK) {
            $erro = 'Não foi possível enviar a imagem.';
        } elseif ($_FILES['foto']['size'] > 5 * 1024 * 1024) {
            $erro = 'A imagem deve ter no máximo 5 MB.';
        } else {
            $tiposPermitidos = [
                'image/jpeg' => 'jpg',
                'image/png' => 'png'
            ];

            $finfo = new finfo(FILEINFO_MIME_TYPE);
            $tipo = $finfo->file($_FILES['foto']['tmp_name']);

            if (!isset($tiposPermitidos[$tipo])) {
                $erro = 'Envie uma imagem JPG ou PNG.';
            } else {
                $pasta = __DIR__ . '/../imagens/perfis/';

                if (
                    !is_dir($pasta) &&
                    !mkdir($pasta, 0755, true) &&
                    !is_dir($pasta)
                ) {
                    $erro = 'Não foi possível criar a pasta das fotos.';
                } else {
                    $nomeArquivo = 'perfil_'
                        . $tipoContaAtual
                        . '_'
                        . $idConta
                        . '_'
                        . bin2hex(random_bytes(8))
                        . '.'
                        . $tiposPermitidos[$tipo];

                    $destinoFisico = $pasta . $nomeArquivo;
                    $caminhoBanco = '../imagens/perfis/' . $nomeArquivo;
                }
            }
        }
    }

    // =====================================================
    // VALIDAÇÃO DO CARGO (BLOQUEIA ADMIN PARA NÃO-ADMINS)
    // =====================================================
    if (
        $erro === '' &&
        !$ehCliente &&
        isset($_POST['id_cargo']) &&
        $_POST['id_cargo'] !== ''
    ) {
        $cargoRecebido = filter_var(
            $_POST['id_cargo'],
            FILTER_VALIDATE_INT
        );

        if (!$cargoRecebido || $cargoRecebido <= 0) {
            $erro = 'Selecione um cargo válido.';
        } elseif (!$ehAdminLogado && $cargoRecebido === 1) {
            // Bloqueia tentativa de promoção para Administrador por usuário não autorizado
            $erro = 'Acesso negado: apenas administradores podem atribuir o perfil de Administrador.';
        } else {
            $sqlCargo = $ehAdminLogado
                ? 'SELECT id_cargo, nome FROM cargos WHERE id_cargo = :id AND ativo = 1 LIMIT 1'
                : 'SELECT id_cargo, nome FROM cargos WHERE id_cargo = :id AND id_cargo <> 1 AND ativo = 1 LIMIT 1';

            $stmtCargo = $pdo->prepare($sqlCargo);
            $stmtCargo->execute(['id' => $cargoRecebido]);
            $cargoEncontrado = $stmtCargo->fetch(PDO::FETCH_ASSOC);

            if (!$cargoEncontrado) {
                $erro = 'O cargo selecionado não está disponível.';
            } else {
                $idCargoNovo = (int) $cargoRecebido;
            }
        }
    }

    if ($erro === '') {
        try {
            $pdo->beginTransaction();

            // BLOQUEAR REBAIXAMENTO DO ÚLTIMO ADMINISTRADOR ATIVO
            if (
                !$ehCliente
                && $idCargoNovo !== null
                && (int) $usuario['id_cargo'] === 1
                && $idCargoNovo !== 1
            ) {
                $stmtAdmins = $pdo->query("
                    SELECT COUNT(*)
                    FROM funcionarios
                    WHERE id_cargo = 1 AND ativo = 1
                    FOR UPDATE
                ");
                $totalAdminsAtivos = (int) $stmtAdmins->fetchColumn();

                if ($totalAdminsAtivos <= 1) {
                    throw new DomainException(
                        'Operação bloqueada: o sistema precisa manter pelo menos um Administrador ativo.'
                    );
                }
            }

            if ($ehCliente) {
                $sql = "
                    UPDATE clientes
                    SET
                        nome = :nome,
                        telefone = :telefone,
                        email = :email,
                        cpf = :cpf,
                        data_nascimento = :data_nascimento
                    WHERE id_cliente = :id_usuario
                ";

                $parametros = [
                    'nome' => $nome,
                    'telefone' => $telefone,
                    'email' => $email,
                    'cpf' => $cpf !== '' ? $cpf : null,
                    'data_nascimento' => $dataNascimento,
                    'id_usuario' => $idConta
                ];
            } else {
                $sql = "
                    UPDATE funcionarios
                    SET
                        nome = :nome,
                        telefone = :telefone,
                        email = :email,
                        cpf = :cpf,
                        data_nascimento = :data_nascimento,
                        especialidade = :especialidade,
                        crmv = :crmv,
                        unidade = :unidade
                        " . (
                            $idCargoNovo !== null
                                ? ', id_cargo = :id_cargo'
                                : ''
                        ) . "
                    WHERE id_funcionario = :id_usuario
                ";

                $parametros = [
                    'nome' => $nome,
                    'telefone' => $telefone,
                    'email' => $email,
                    'cpf' => $cpf !== '' ? $cpf : null,
                    'data_nascimento' => $dataNascimento,
                    'especialidade' => $especialidade !== ''
                        ? $especialidade
                        : null,
                    'crmv' => $crmv !== '' ? $crmv : null,
                    'unidade' => $unidade !== ''
                        ? $unidade
                        : null,
                    'id_usuario' => $idConta
                ];

                if ($idCargoNovo !== null) {
                    $parametros['id_cargo'] = $idCargoNovo;
                }
            }

            $stmtAtualizar = $pdo->prepare($sql);
            $stmtAtualizar->execute($parametros);

            if ($destinoFisico !== null && $caminhoBanco !== null) {
                if (!move_uploaded_file(
                    $_FILES['foto']['tmp_name'],
                    $destinoFisico
                )) {
                    throw new RuntimeException(
                        'Não foi possível salvar a foto no servidor.'
                    );
                }

                $stmtFoto = $pdo->prepare(
                    "UPDATE {$tabelaConta}
                     SET foto = :foto
                     WHERE {$colunaId} = :id_usuario"
                );

                $stmtFoto->execute([
                    'foto' => $caminhoBanco,
                    'id_usuario' => $idConta
                ]);
            }

            $pdo->commit();

            if (
                $destinoFisico !== null &&
                $fotoAnterior !== ''
            ) {
                $pastaPerfis = realpath(__DIR__ . '/../imagens/perfis');

                if ($pastaPerfis) {
                    $arquivoAntigo = $pastaPerfis
                        . DIRECTORY_SEPARATOR
                        . basename(str_replace('\\', '/', $fotoAnterior));

                    if (is_file($arquivoAntigo)) {
                        unlink($arquivoAntigo);
                    }
                }
            }

            $mensagem = 'Alterações realizadas com sucesso!';
        } catch (DomainException $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            $erro = $e->getMessage();
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            if (
                $destinoFisico !== null &&
                is_file($destinoFisico)
            ) {
                unlink($destinoFisico);
            }

            error_log('Erro ao atualizar perfil: ' . $e->getMessage());

            $erro = 'Não foi possível salvar as alterações. Verifique os dados e tente novamente.';
        }
    }
}

// =====================================================
// 8. RECARREGAR DADOS ATUALIZADOS
// =====================================================

try {
    $stmt = $pdo->prepare($selectConta);
    $stmt->execute(['id' => $idConta]);

    $usuarioAtualizado = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$usuarioAtualizado) {
        $_SESSION = [];
        session_destroy();

        header('Location: ../html/login.html');
        exit;
    }

    $usuario = $usuarioAtualizado;
    $ehAdminLogado = (
        !$ehCliente
        && (int) ($usuario['id_cargo'] ?? 0) === 1
        && (int) ($usuario['ativo'] ?? 0) === 1
    );

    if (!$ehCliente) {
        $stmtCargos = $ehAdminLogado
            ? $pdo->query("SELECT id_cargo, nome FROM cargos WHERE ativo = 1 ORDER BY nome")
            : $pdo->query("SELECT id_cargo, nome FROM cargos WHERE id_cargo <> 1 AND ativo = 1 ORDER BY nome");

        $cargosDisponiveis = $stmtCargos->fetchAll(PDO::FETCH_ASSOC);
    }
} catch (Throwable $e) {
    error_log('Erro ao atualizar dados do perfil: ' . $e->getMessage());

    if ($erro === '') {
        $erro = 'Não foi possível atualizar os dados exibidos.';
    }
}

// =====================================================
// 9. RESOLVER FOTO E DADOS DA NAVBAR / SESSÃO
// =====================================================

$fotoPerfil = trim((string) ($usuario['foto_perfil'] ?? ''));
$fotoExibicao = '../imagens/icon_perfil.png';

if ($fotoPerfil !== '') {
    $nomeArquivoFoto = basename(str_replace('\\', '/', $fotoPerfil));
    $caminhoFisicoFoto = __DIR__ . '/../imagens/perfis/' . $nomeArquivoFoto;

    if (is_file($caminhoFisicoFoto)) {
        $fotoExibicao = '../imagens/perfis/' . $nomeArquivoFoto;
    } else {
        $fotoPerfil = '';
    }
}

$nomeUsuario = trim((string) ($usuario['nome'] ?? ''));

if ($nomeUsuario === '') {
    $nomeUsuario = $ehCliente ? 'Cliente' : 'Funcionário';
}

$cargoUsuario = $ehCliente
    ? 'Cliente'
    : trim((string) ($usuario['cargo'] ?? ''));

if ($cargoUsuario === '') {
    $cargoUsuario = 'Funcionário';
}

$nomeNavbar = 'Olá, ' . $nomeUsuario;
$cargoNavbar = $cargoUsuario;

$_SESSION['nome'] = $nomeUsuario;
$_SESSION['cargo'] = $cargoUsuario;
$_SESSION['tipo_usuario'] = $tipoContaAtual;

if ($ehCliente) {
    $_SESSION['cliente_nome'] = $nomeUsuario;
    $_SESSION['nome_cliente'] = $nomeUsuario;
    $_SESSION['id_cliente'] = $idConta;
    $_SESSION['cliente_id'] = $idConta;
    $_SESSION['cliente_foto'] = $fotoPerfil !== '' ? $fotoExibicao : null;
} else {
    $_SESSION['funcionario_nome'] = $nomeUsuario;
    $_SESSION['funcionario_cargo'] = $cargoUsuario;
    $_SESSION['id_cargo'] = (int) ($usuario['id_cargo'] ?? 0);
    $_SESSION['funcionario_id'] = $idConta;
    $_SESSION['id_funcionario'] = $idConta;
    $_SESSION['funcionario_email'] = $usuario['email'] ?? '';
    $_SESSION['funcionario_foto'] = $fotoPerfil !== '' ? $fotoExibicao : null;
}

// =====================================================
// 10. DADOS DO FORMULÁRIO
// =====================================================

$dataNascimentoTela = '';

if (!empty($usuario['data_nascimento'])) {
    $dataObjeto = DateTime::createFromFormat(
        '!Y-m-d',
        $usuario['data_nascimento']
    );

    $dataNascimentoTela = $dataObjeto
        ? $dataObjeto->format('d/m/Y')
        : $usuario['data_nascimento'];
}

?>
<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Meu perfil | PetCare</title>

    <link rel="stylesheet" href="../style/perfil.css">
    <link rel="stylesheet" href="../style/notificacoes_navbar.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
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

        <span class="titulo-navbar">Meu perfil</span>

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
                src="<?= perfilEscapar($fotoExibicao) ?>"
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

        <a href="<?= escaparNavbar($linkDashboard) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_dashboard.png" alt="">
            </span>
            <span class="texto-menu">Dashboard</span>
        </a>

        <a href="<?= escaparNavbar($linkAgenda) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_agenda.png" alt="">
            </span>
            <span class="texto-menu">Agenda</span>
        </a>

        <a href="<?= escaparNavbar($linkPets) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_pets.png" alt="">
            </span>
            <span class="texto-menu">
                <?= $ehCliente ? 'Meus pets' : 'Pets' ?>
            </span>
        </a>

        <a href="<?= escaparNavbar($linkAvisos) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_notifica.png" alt="">
            </span>
            <span class="texto-menu">Avisos</span>
        </a>

        <a
            href="<?= escaparNavbar($linkPerfil) ?>"
            class="item-menu ativo"
            aria-current="page"
        >
            <span class="icone-menu">
                <img src="../imagens/icon_perfil.png" alt="">
            </span>
            <span class="texto-menu">Meu perfil</span>
        </a>

        <a href="<?= escaparNavbar($linkSair) ?>" class="item-menu item-sair">
            <span class="icone-menu">
                <img src="../imagens/icon_sair.png" alt="">
            </span>
            <span class="texto-menu">Sair</span>
        </a>

    </nav>

</aside>

<!-- =====================================================
     CONTEÚDO DO PERFIL
===================================================== -->

<main class="pagina-perfil">

    <section class="cartao-perfil">

        <?php if ($mensagem !== ''): ?>
            <div class="mensagem sucesso" role="status">
                <?= perfilEscapar($mensagem) ?>
            </div>
        <?php endif; ?>

        <?php if ($erro !== ''): ?>
            <div class="mensagem erro" role="alert">
                <?= perfilEscapar($erro) ?>
            </div>
        <?php endif; ?>

        <form
            method="POST"
            action="<?= escaparNavbar($linkPerfil) ?>"
            enctype="multipart/form-data"
            id="formPerfil"
            class="modo-visualizacao"
        >
            <input type="hidden" name="tipo" value="<?= escaparNavbar($tipoContaAtual) ?>">

            <aside class="area-foto">

                <div class="foto-container">

                    <?php if ($fotoPerfil !== ''): ?>

                        <img
                            id="previewFoto"
                            class="foto-perfil"
                            src="<?= perfilEscapar($fotoExibicao) ?>"
                            alt="Foto de perfil"
                        >

                    <?php else: ?>

                        <div id="previewVazio" class="foto-vazia">
                            <img
                                src="../imagens/iconefoto.png"
                                alt="Ícone de foto de perfil"
                            >
                        </div>

                    <?php endif; ?>

                </div>

                <h2><?= perfilEscapar($usuario['nome']) ?></h2>

                <p>
                    <?= perfilEscapar($cargoUsuario) ?>
                </p>

                <label for="foto" class="botao-foto">
                    Alterar foto
                </label>

                <input
                    type="file"
                    id="foto"
                    name="foto"
                    accept=".jpg,.jpeg,.png,image/jpeg,image/png"
                    hidden
                >

                <small>PNG e JPG — máximo 5 MB</small>

                <?php if ($fotoPerfil !== ''): ?>
                    <button
                        type="submit"
                        name="remover_foto"
                        value="1"
                        class="botao-remover-foto acao-edicao"
                        onclick="return confirm('Deseja realmente remover sua foto de perfil?')"
                    >
                        Remover foto
                    </button>
                <?php endif; ?>

            </aside>

            <div class="dados-perfil">

                <h1>Informações pessoais</h1>

                <input type="hidden" name="acao" value="salvar">

                <div class="grid-campos">

                    <div class="campo">
                        <label for="nome">Nome</label>
                        <input
                            type="text"
                            id="nome"
                            name="nome"
                            maxlength="150"
                            value="<?= perfilEscapar($usuario['nome']) ?>"
                            required
                        >
                    </div>

                    <div class="campo">
                        <label for="email">E-mail</label>
                        <input
                            type="email"
                            id="email"
                            name="email"
                            maxlength="150"
                            value="<?= perfilEscapar($usuario['email']) ?>"
                            required
                        >
                    </div>

                    <div class="campo">
                        <label for="telefone">Telefone</label>
                        <input
                            type="text"
                            id="telefone"
                            name="telefone"
                            maxlength="20"
                            value="<?= perfilEscapar($usuario['telefone']) ?>"
                        >
                    </div>

                    <div class="campo">
                        <label for="cpf">CPF</label>
                        <input
                            type="text"
                            id="cpf"
                            name="cpf"
                            maxlength="14"
                            value="<?= perfilEscapar($usuario['cpf']) ?>"
                        >
                    </div>

                    <div class="campo campo-data">
                        <label for="data_nascimento">Data de nascimento</label>
                        <input
                            type="text"
                            id="data_nascimento"
                            name="data_nascimento"
                            placeholder="DD/MM/AAAA"
                            maxlength="10"
                            value="<?= perfilEscapar($dataNascimentoTela) ?>"
                        >
                    </div>

                </div>

                <?php if (!$ehCliente): ?>

                    <h1 class="titulo-profissional">
                        Informações profissionais
                    </h1>

                    <div class="grid-campos">

                        <div class="campo">
                            <label for="id_cargo">Cargo</label>

                            <select id="id_cargo" name="id_cargo" data-cargo-original="<?= (int) $usuario['id_cargo'] ?>">

                                <?php foreach ($cargosDisponiveis as $cargoOpcao): ?>

                                    <option
                                        value="<?= (int) $cargoOpcao['id_cargo'] ?>"
                                        <?= (
                                            (int) ($usuario['id_cargo'] ?? 0)
                                            === (int) $cargoOpcao['id_cargo']
                                        ) ? 'selected' : '' ?>
                                    >
                                        <?= perfilEscapar($cargoOpcao['nome']) ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>
                        </div>

                        <div class="campo">
                            <label for="crmv">CRMV</label>
                            <input
                                type="text"
                                id="crmv"
                                name="crmv"
                                value="<?= perfilEscapar($usuario['crmv']) ?>"
                            >
                        </div>

                        <div class="campo">
                            <label for="especialidade">Especialidade</label>
                            <input
                                type="text"
                                id="especialidade"
                                name="especialidade"
                                value="<?= perfilEscapar($usuario['especialidade']) ?>"
                            >
                        </div>

                        <div class="campo">
                            <label for="unidade">Unidade</label>
                            <input
                                type="text"
                                id="unidade"
                                name="unidade"
                                value="<?= perfilEscapar($usuario['unidade']) ?>"
                            >
                        </div>

                    </div>

                <?php endif; ?>

                <div class="acoes">

                    <button
                        type="button"
                        class="botao-editar"
                        id="botaoEditar"
                    >
                        Editar informações
                    </button>

                    <button
                        type="button"
                        class="botao-cancelar"
                        id="botaoCancelar"
                        hidden
                    >
                        Cancelar
                    </button>

                    <button
                        type="submit"
                        class="botao-salvar"
                        id="botaoSalvar"
                        hidden
                    >
                        Salvar
                    </button>

                </div>

            </div>

        </form>

    </section>

</main>

<!-- =====================================================
     RODAPÉ
===================================================== -->

<footer>

    <div class="footer-logo">
        <img src="../imagens/logo_footer.png" alt="Logo PetCare">

        <p>
            Desde 2007 ajudando milhares de cachorros e gatos por todo o Brasil.
        </p>
    </div>

    <div class="footer-links">
        <h3>Páginas</h3>
        <a href="../html/home.html">Início</a>
        <a href="../html/servicos.html">Serviços</a>
        <a href="../html/sobrenos.html">Sobre nós</a>
        <a href="../html/suporte.html">Suporte</a>
    </div>

    <div class="footer-contato">
        <h3>Contato</h3>

        <span>
            <img src="../imagens/icon_whatsapp.png" alt="WhatsApp">
        </span>

        <p>(12) 91982-1912</p>
        <p>petcareclinica@gmail.com</p>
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
            Planos de saúde Pet <br>
            2025, 2023 e 2022
        </p>
    </div>

</footer>

<script>
(() => {
    "use strict";

    const form = document.getElementById("formPerfil");

    if (!form) return;

    const botaoEditar = document.getElementById("botaoEditar");
    const botaoCancelar = document.getElementById("botaoCancelar");
    const botaoSalvar = document.getElementById("botaoSalvar");
    const inputFoto = document.getElementById("foto");
    const containerFoto = document.querySelector(".foto-container");
    const selectCargo = document.getElementById("id_cargo");

    const campos = [
        ...form.querySelectorAll(
            'input:not([type="hidden"]):not([type="file"]), select'
        )
    ];

    const previewInicial = document.getElementById("previewFoto");
    const fotoOriginal = previewInicial ? previewInicial.src : null;

    const valoresOriginais = new Map(
        campos.map(campo => [campo, campo.value])
    );

    function definirEdicao(editar) {
        document.body.classList.toggle("editando", editar);
        form.classList.toggle("modo-visualizacao", !editar);

        campos.forEach(campo => {
            campo.disabled = !editar;
        });

        if (inputFoto) {
            inputFoto.disabled = !editar;
        }

        if (botaoEditar) {
            botaoEditar.hidden = editar;
        }

        if (botaoCancelar) {
            botaoCancelar.hidden = !editar;
        }

        if (botaoSalvar) {
            botaoSalvar.hidden = !editar;
        }
    }

    function mostrarFoto(origem) {
        if (!containerFoto) return;

        let imagem = document.getElementById("previewFoto");

        if (!imagem) {
            imagem = document.createElement("img");
            imagem.id = "previewFoto";
            imagem.className = "foto-perfil";
            imagem.alt = "Foto de perfil";
            containerFoto.appendChild(imagem);
        }

        imagem.src = origem;
        imagem.hidden = false;

        const previewVazio = document.getElementById("previewVazio");

        if (previewVazio) {
            previewVazio.hidden = true;
        }
    }

    function restaurarFotoOriginal() {
        const previewVazio = document.getElementById("previewVazio");
        const imagem = document.getElementById("previewFoto");

        if (fotoOriginal) {
            mostrarFoto(fotoOriginal);
        } else {
            if (imagem) {
                imagem.remove();
            }

            if (previewVazio) {
                previewVazio.hidden = false;
            }
        }
    }

    if (botaoEditar) {
        botaoEditar.addEventListener("click", function () {
            definirEdicao(true);
        });
    }

    if (botaoCancelar) {
        botaoCancelar.addEventListener("click", function () {
            valoresOriginais.forEach((valor, campo) => {
                campo.value = valor;
            });

            if (inputFoto) {
                inputFoto.value = "";
            }

            restaurarFotoOriginal();
            definirEdicao(false);
        });
    }

    // CONFIRMAÇÃO ANTES DE ALTERAR CARGO
    form.addEventListener("submit", function (evento) {
        if (selectCargo && !selectCargo.disabled) {
            const cargoOriginal = selectCargo.dataset.cargoOriginal;
            const cargoNovo = selectCargo.value;

            if (cargoOriginal && cargoNovo && cargoOriginal !== cargoNovo) {
                const nomeCargoNovo = selectCargo.selectedOptions[0]?.text?.trim() || "novo cargo";
                const confirmar = confirm(
                    `Deseja confirmar a alteração do cargo para "${nomeCargoNovo}"?`
                );

                if (!confirmar) {
                    evento.preventDefault();
                }
            }
        }
    });

    if (inputFoto) {
        inputFoto.addEventListener("change", function () {
            const arquivo = this.files && this.files[0];

            if (!arquivo) return;

            if (!["image/jpeg", "image/png"].includes(arquivo.type)) {
                alert("Selecione uma imagem PNG ou JPG.");
                this.value = "";
                return;
            }

            if (arquivo.size > 5 * 1024 * 1024) {
                alert("A foto deve ter no máximo 5 MB.");
                this.value = "";
                return;
            }

            const leitor = new FileReader();

            leitor.onload = function (evento) {
                mostrarFoto(evento.target.result);
            };

            leitor.readAsDataURL(arquivo);
        });
    }

    definirEdicao(false);
})();
</script>
<script src="../java/menu.js"></script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>
</html>