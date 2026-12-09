<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../php/conexao.php';
require_once __DIR__ . '/../php/helpers.php';

function ePet($valor): string
{
    return htmlspecialchars((string) ($valor ?? ''), ENT_QUOTES, 'UTF-8');
}

function resolverFotoNavbarCadPet(?string $caminho): string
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

try {
    $usuarioLogado = exigirUsuarioLogado($pdo);
} catch (Throwable $e) {
    header('Location: login.html');
    exit;
}

$tipo = strtolower(trim((string) ($usuarioLogado['tipo'] ?? '')));
$ehCliente = $tipo === 'cliente';
$ehFuncionario = in_array($tipo, ['funcionario', 'funcionário', 'administrador', 'admin'], true);

if (!$ehCliente && !$ehFuncionario) {
    http_response_code(403);
    exit('Seu tipo de conta não tem permissão para cadastrar pets.');
}

// Define dinamicamente para onde o botão "Cancelar" deve voltar conforme o tipo de conta
$urlCancelar = $ehCliente ? 'meus_pets.php' : 'pets.php';

$nomeUsuario = (string) ($usuarioLogado['nome'] ?? ($ehCliente
    ? ($_SESSION['cliente_nome'] ?? $_SESSION['nome_cliente'] ?? 'Cliente')
    : ($_SESSION['funcionario_nome'] ?? $_SESSION['nome'] ?? 'Funcionário')
));

$cargoUsuario = $ehCliente
    ? 'Cliente'
    : (string) ($usuarioLogado['cargo'] ?? $_SESSION['funcionario_cargo'] ?? $_SESSION['cargo'] ?? 'Funcionário');

$fotoPerfilSessao = (string) ($usuarioLogado['foto_perfil'] ?? $_SESSION['foto_perfil'] ?? '');

$idClienteLogado = null;
if ($ehCliente) {
    $idClienteLogado = (int) ($usuarioLogado['id_cliente'] ?? $_SESSION['id_cliente'] ?? $_SESSION['cliente_id'] ?? 0);

    if ($idClienteLogado <= 0 && !empty($usuarioLogado['email'])) {
        $buscaCliente = $pdo->prepare('SELECT id_cliente FROM clientes WHERE email = :email LIMIT 1');
        $buscaCliente->execute([':email' => $usuarioLogado['email']]);
        $idClienteLogado = (int) $buscaCliente->fetchColumn();
    }

    if ($idClienteLogado <= 0) {
        http_response_code(403);
        exit('Não foi possível identificar seu cadastro de tutor. Verifique o vínculo da sua conta.');
    }

    try {
        $temColunaFoto = (bool) $pdo
            ->query("SHOW COLUMNS FROM clientes LIKE 'foto_perfil'")
            ->fetch();

        if ($temColunaFoto) {
            $stmtFoto = $pdo->prepare('SELECT foto_perfil FROM clientes WHERE id_cliente = :id LIMIT 1');
            $stmtFoto->execute([':id' => $idClienteLogado]);
            $fotoBanco = $stmtFoto->fetchColumn();
            if (!empty($fotoBanco)) {
                $fotoPerfilSessao = (string) $fotoBanco;
                $_SESSION['foto_perfil'] = $fotoPerfilSessao;
            }
        }
    } catch (Throwable $e) {
        // Mantém foto da sessão ou ícone padrão.
    }
} else {
    $idFuncionarioLogado = (int) ($usuarioLogado['id_funcionario'] ?? $_SESSION['id_funcionario'] ?? $_SESSION['funcionario_id'] ?? 0);
    if ($idFuncionarioLogado > 0) {
        try {
            $temColunaFoto = (bool) $pdo
                ->query("SHOW COLUMNS FROM funcionarios LIKE 'foto_perfil'")
                ->fetch();

            if ($temColunaFoto) {
                $stmtFoto = $pdo->prepare('SELECT foto_perfil FROM funcionarios WHERE id_funcionario = :id LIMIT 1');
                $stmtFoto->execute([':id' => $idFuncionarioLogado]);
                $fotoBanco = $stmtFoto->fetchColumn();
                if (!empty($fotoBanco)) {
                    $fotoPerfilSessao = (string) $fotoBanco;
                    $_SESSION['foto_perfil'] = $fotoPerfilSessao;
                }
            }
        } catch (Throwable $e) {
            // Mantém foto da sessão ou ícone padrão.
        }
    }
}

$fotoPerfilNavbar = resolverFotoNavbarCadPet($fotoPerfilSessao);
$temFotoPersonalizada = ($fotoPerfilNavbar !== '../imagens/icon_perfil.png');

$clientes = [];
if ($ehFuncionario) {
    $stmtClientes = $pdo->query('SELECT id_cliente AS id, nome, email FROM clientes ORDER BY nome ASC');
    $clientes = $stmtClientes->fetchAll(PDO::FETCH_ASSOC);
}

$status = (string) ($_GET['status'] ?? '');
$mensagem = (string) ($_GET['mensagem'] ?? '');

?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cadastro Pet | PetCare Clínica</title>
  <link rel="stylesheet" href="../style/cad_pet.css?v=20261209">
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

    /* Correção para o preview da foto do pet ocupar perfeitamente a caixa de upload */
    .upload-box {
      position: relative;
      overflow: hidden;
    }
    
    .upload-box.foto-selecionada img.flaticon-icon {
      width: 100% !important;
      height: 100% !important;
      object-fit: cover !important;
      position: absolute;
      top: 0;
      left: 0;
      z-index: 2;
    }

    .upload-box.foto-selecionada p#textoUpload {
      display: none;
    }

    /* Botão + Adicionar tutor secundário idêntico ao botão Salvar */
    #btnToggleTutorSecundario {
      width: 100%;
      min-height: 42px;
      padding: 0 17px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      background-color: #078C83 !important;
      color: #FFFFFF !important;
      border: 2px solid #078C83 !important;
      border-radius: 8px;
      font-family: "Inter", sans-serif;
      font-size: 13px !important;
      font-weight: 700 !important;
      cursor: pointer;
      transition: background-color 0.2s ease, border-color 0.2s ease;
    }

    #btnToggleTutorSecundario:hover {
      background-color: #117d78 !important;
      border-color: #117d78 !important;
    }

    #btnToggleTutorSecundario:focus-visible {
      outline: 2px solid #078C83;
      outline-offset: 3px;
    }

    /* Caixa do campo Tutor Secundário */
    #grupoTutorSecundario {
      padding: 12px;
      background-color: #F7FBFA;
      border: 1px solid #C8DEDD;
      border-radius: 9px;
      gap: 6px;
    }

    #grupoTutorSecundario label {
      margin: 0 0 4px 4px;
      font-size: 12px;
      font-weight: 600;
      color: #315e5c;
    }

    #grupoTutorSecundario small {
      display: block;
      margin-top: 2px;
      margin-left: 4px;
      color: #647875 !important;
      font-size: 11px !important;
      line-height: 1.35;
    }
  </style>
</head>
<body>
<header class="navbar">
  <div class="lado-esquerdo">
    <button type="button" class="menu-btn" id="abrirMenu" aria-label="Abrir menu" aria-expanded="false" aria-controls="menuLateral">☰</button>
    <span class="titulo-navbar">Cadastro Pet</span>
  </div>
  <div class="usuario">
    <button type="button" class="botao-notificacao" aria-label="Notificações"><img src="../imagens/icon_notifica.png" alt=""></button>
    <div class="dados-usuario">
      <img
        class="icone-perfil<?= $temFotoPersonalizada ? ' tem-foto' : '' ?>"
        src="<?= ePet($fotoPerfilNavbar) ?>"
        alt="Perfil"
        onerror="this.onerror=null;this.src='../imagens/icon_perfil.png';this.classList.remove('tem-foto');"
      >
      <div class="informacoes-usuario">
        <button class="nome-usuario" id="nomeUsuario" type="button" aria-expanded="false" aria-controls="cargoUsuario">Olá, <?= ePet($nomeUsuario) ?></button>
        <span class="cargo-usuario" id="cargoUsuario" hidden><?= ePet($cargoUsuario) ?></span>
      </div>
    </div>
  </div>
</header>

<div class="fundo-menu" id="fundoMenu"></div>

<aside class="menu-lateral" id="menuLateral" aria-label="Menu de navegação" aria-hidden="true">
  <div class="menu-cabecalho">
    <a href="<?= $ehCliente ? 'dashboard_cliente.php' : 'dashboard_funcionario.php' ?>" class="link-logo-menu"><img src="../imagens/logo.navbar.png" alt="PetCare" class="logo-menu"></a>
    <button type="button" class="fechar-menu" id="fecharMenu" aria-label="Fechar menu"><img src="../imagens/icon_fechar.png" alt=""></button>
  </div>
  <nav class="menu-navegacao">
    <?php if ($ehCliente): ?>
      <a href="dashboard_cliente.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_dashboard.png" alt=""></span><span class="texto-menu">Dashboard</span></a>
      <a href="agendamento_cliente.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_agenda.png" alt=""></span><span class="texto-menu">Minha agenda</span></a>
      <a href="meus_pets.php" class="item-menu ativo"><span class="icone-menu"><img src="../imagens/icon_pets.png" alt=""></span><span class="texto-menu">Meus pets</span></a>
      <a href="avisos.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_notifica.png" alt=""></span><span class="texto-menu">Avisos</span></a>
      <a href="../php/perfil.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_perfil.png" alt=""></span><span class="texto-menu">Meu perfil</span></a>
    <?php else: ?>
      <a href="dashboard_funcionario.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_dashboard.png" alt=""></span><span class="texto-menu">Dashboard</span></a>
      <a href="agenda_funcionario.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_agenda.png" alt=""></span><span class="texto-menu">Agenda</span></a>
      <a href="pets.php" class="item-menu ativo"><span class="icone-menu"><img src="../imagens/icon_pets.png" alt=""></span><span class="texto-menu">Pets</span></a>
      <a href="avisos.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_notifica.png" alt=""></span><span class="texto-menu">Avisos</span></a>
      <a href="../php/perfil.php" class="item-menu"><span class="icone-menu"><img src="../imagens/icon_perfil.png" alt=""></span><span class="texto-menu">Meu perfil</span></a>
    <?php endif; ?>
    <a href="../php/sair.php" class="item-menu item-sair"><span class="icone-menu"><img src="../imagens/icon_sair.png" alt=""></span><span class="texto-menu">Sair</span></a>
  </nav>
</aside>

<main class="container">
  <?php if ($mensagem !== ''): ?>
    <p class="mensagem-cadastro <?= $status === 'sucesso' ? 'sucesso' : 'erro' ?>" role="status"><?= ePet($mensagem) ?></p>
  <?php endif; ?>

  <form class="card-form" action="../php/cadastrar_pet.php" method="POST" enctype="multipart/form-data" id="formCadPet">
    <div class="column-left">
      <div class="upload-box" id="uploadBox" tabindex="0" role="button" aria-label="Adicionar foto do pet">
        <input type="file" id="fotoPet" name="foto_pet" accept="image/png, image/jpeg" hidden>
        <img src="../imagens/iconefoto.png" alt="Foto" class="flaticon-icon" id="previewFotoPet">
        <p id="textoUpload">Clique para adicionar<br>ou arraste a foto aqui</p>
      </div>
      <span class="upload-hint">PNG e JPG (máximo 5 MB)</span>

      <div class="form-group">
        <label for="tutor">Tutor Principal</label>
        <?php if ($ehCliente): ?>
          <input type="hidden" name="tutor_id" value="<?= $idClienteLogado ?>">
          <select id="tutor" disabled aria-label="Tutor do pet"><option selected><?= ePet($nomeUsuario) ?></option></select>
        <?php else: ?>
          <select id="tutor" name="tutor_id" required>
            <option value="" disabled selected>Selecione tutor</option>
            <?php foreach ($clientes as $cliente): ?>
              <option value="<?= (int) $cliente['id'] ?>"><?= ePet($cliente['nome']) ?> — <?= ePet($cliente['email']) ?></option>
            <?php endforeach; ?>
          </select>
        <?php endif; ?>
      </div>

      <div class="form-group">
        <button type="button" id="btnToggleTutorSecundario" class="btn btn-primary">
          + Adicionar tutor secundário
        </button>
      </div>

      <div class="form-group" id="grupoTutorSecundario" style="display: none;">
        <label for="tutorSecundario">Tutor Secundário (opcional)</label>
        <?php if ($ehCliente): ?>
          <input type="text" id="tutorSecundario" name="tutor_secundario_busca" placeholder="E-mail ou CPF do 2º tutor">
          <small>O segundo tutor precisa já ter conta na clínica.</small>
        <?php else: ?>
          <select id="tutorSecundario" name="id_tutor_secundario">
            <option value="">Nenhum (opcional)</option>
            <?php foreach ($clientes as $cliente): ?>
              <option value="<?= (int) $cliente['id'] ?>"><?= ePet($cliente['nome']) ?> — <?= ePet($cliente['email']) ?></option>
            <?php endforeach; ?>
          </select>
        <?php endif; ?>
      </div>

      <div class="form-group">
        <label for="dataNascimento">Data de Nascimento</label>
        <input type="date" id="dataNascimento" name="data_nascimento" max="<?= date('Y-m-d') ?>">
      </div>
    </div>

    <div class="column-right">
      <div class="form-group full-width">
        <label for="nome">Nome</label>
        <input type="text" id="nome" name="nome" placeholder="Digite o nome do pet" maxlength="150" required>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label>Sexo</label>
          <div class="checkbox-group">
            <label class="custom-checkbox"><input type="radio" name="sexo" value="Femea" required><span class="checkmark"></span>Fêmea</label>
            <label class="custom-checkbox"><input type="radio" name="sexo" value="Macho" required><span class="checkmark"></span>Macho</label>
          </div>
        </div>
        <div class="form-group">
          <label for="peso">Peso (Kg)</label>
          <input type="text" id="peso" name="peso" placeholder="Ex. 10,5" inputmode="decimal">
        </div>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label for="especie">Espécie</label>
          <select id="especie" name="especie" required>
            <option value="" disabled selected>Selecione espécie</option>
            <option value="Cão">Cão</option>
            <option value="Gato">Gato</option>
            <option value="Ave">Ave</option>
            <option value="Coelho">Coelho</option>
            <option value="Roedor">Roedor</option>
            <option value="Outro">Outro</option>
          </select>
        </div>
        <div class="form-group">
          <label for="raca">Raça</label>
          <input type="text" id="raca" name="raca" placeholder="Ex. SRD">
        </div>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label for="cor">Cor (Pelagem)</label>
          <input type="text" id="cor" name="cor" placeholder="Ex. Dourado">
        </div>
        <div class="form-group">
          <label for="microchip">Microchip/RGA (opcional)</label>
          <input type="text" id="microchip" name="microchip" placeholder="Ex. 076098123456789">
        </div>
      </div>

      <div class="form-group full-width">
        <label for="observacoes">Observações</label>
        <textarea id="observacoes" name="observacoes" rows="3" placeholder="Informações adicionais sobre o pet..."></textarea>
      </div>

      <div class="form-actions">
        <button type="button" class="btn btn-outline" id="btnCancelarPet" onclick="window.location.href='<?= ePet($urlCancelar) ?>'">Cancelar</button>
        <button type="submit" class="btn btn-primary">Salvar</button>
      </div>
    </div>
  </form>
</main>

<footer>
  <div class="footer-logo">
    <img src="../imagens/logo_footer.png" alt="Logo PetCare">
    <p>Desde 2007 ajudando milhares de cachorros e gatos por todo o Brasil.</p>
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
    <p>Planos de saúde Pet 2025, 2023 e 2022</p>
  </div>
</footer>

<script src="../java/cad_pet.js"></script>
<script src="../java/menu.js"></script>
<script>
(() => {
  const botao = document.getElementById('nomeUsuario');
  const cargo = document.getElementById('cargoUsuario');
  if (!botao || !cargo) return;
  botao.addEventListener('click', () => {
    cargo.hidden = !cargo.hidden;
    botao.setAttribute('aria-expanded', String(!cargo.hidden));
  });
})();
</script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>
</html>