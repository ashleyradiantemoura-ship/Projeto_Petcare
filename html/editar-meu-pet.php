<?php
session_start();

require_once __DIR__ . '/../php/conexao.php';
function falharEdicaoCliente(string $mensagem, int $codigo = 400): never
{
    http_response_code($codigo);
    exit($mensagem);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: meus_pets.php', true, 303);
    exit;
}

/* =========================================
   VALIDAR CLIENTE
========================================= */

$idCliente = (int)(
    $_SESSION['id_cliente']
    ?? $_SESSION['cliente_id']
    ?? 0
);

$tipo = strtolower((string)(
    $_SESSION['tipo_usuario']
    ?? $_SESSION['tipo']
    ?? ''
));

if ($idCliente <= 0 || ($tipo !== '' && $tipo !== 'cliente')) {
    header('Location: login_cliente.php');
    exit;
}

/* =========================================
   VALIDAR CSRF
========================================= */

$csrfSessao = $_SESSION['csrf_pet'] ?? '';
$csrfEnviado = $_POST['csrf'] ?? '';

if (
    !is_string($csrfEnviado) ||
    !is_string($csrfSessao) ||
    $csrfSessao === '' ||
    !hash_equals($csrfSessao, $csrfEnviado)
) {
    falharEdicaoCliente('Sessão de segurança inválida. Atualize a página e tente novamente.', 403);
}

/* =========================================
   VALIDAR ID
========================================= */

$idPet = filter_var(
    $_POST['id_pet'] ?? null,
    FILTER_VALIDATE_INT
);

if (!$idPet || $idPet <= 0) {
    falharEdicaoCliente('Pet inválido.');
}

/* =========================================
   RECEBER DADOS
========================================= */

$nome = trim((string)($_POST['nome'] ?? ''));
$especie = trim((string)($_POST['especie'] ?? ''));
$raca = trim((string)($_POST['raca'] ?? ''));
$sexo = trim((string)($_POST['sexo'] ?? ''));
$dataNascimento = trim((string)($_POST['data_nascimento'] ?? ''));

if ($nome === '' || $especie === '' || $sexo === '') {
    falharEdicaoCliente('Preencha os campos obrigatórios.');
}

if (
    mb_strlen($nome, 'UTF-8') > 100 ||
    mb_strlen($especie, 'UTF-8') > 50 ||
    mb_strlen($raca, 'UTF-8') > 100
) {
    falharEdicaoCliente('Um dos campos ultrapassou o limite permitido.');
}

if (!in_array($sexo, ['Macho', 'Fêmea'], true)) {
    falharEdicaoCliente('Sexo inválido.');
}

/* =========================================
   VALIDAR DATA
========================================= */

if ($dataNascimento !== '') {

    $data = DateTime::createFromFormat('Y-m-d', $dataNascimento);

    if (
        !$data ||
        $data->format('Y-m-d') !== $dataNascimento ||
        $data > new DateTime('today')
    ) {
        falharEdicaoCliente('Data de nascimento inválida.');
    }

} else {
    $dataNascimento = null;
}

/* =========================================
   VERIFICAR PROPRIEDADE OU TUTORIA SECUNDÁRIA
========================================= */

try {

    $stmt = $pdo->prepare("
        SELECT id_pet, id_cliente, id_tutor_secundario, foto
        FROM pets
        WHERE id_pet = :id_pet
          AND (id_cliente = :id_cliente1 OR id_tutor_secundario = :id_cliente2)
        LIMIT 1
    ");

    $stmt->execute([
        ':id_pet' => $idPet,
        ':id_cliente1' => $idCliente,
        ':id_cliente2' => $idCliente
    ]);

    $pet = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$pet) {
        falharEdicaoCliente('Pet não encontrado ou não pertence à sua conta.', 404);
    }

    $ehProprietarioPrincipal = ((int)$pet['id_cliente'] === $idCliente);
    $idSecundarioFinal = $pet['id_tutor_secundario'] !== null ? (int)$pet['id_tutor_secundario'] : null;

    // Apenas o proprietário principal pode alterar/vincular/remover o tutor secundário
    if ($ehProprietarioPrincipal && array_key_exists('tutor_secundario_busca', $_POST)) {
        $buscaSec = trim((string)$_POST['tutor_secundario_busca']);
        if ($buscaSec === '') {
            $idSecundarioFinal = null;
        } else {
            $cpfLimpo = preg_replace('/\D+/', '', $buscaSec);
            $stmtSec = $pdo->prepare("
                SELECT id_cliente
                FROM clientes
                WHERE email = :email OR REPLACE(REPLACE(cpf, '.', ''), '-', '') = :cpf
                LIMIT 1
            ");
            $stmtSec->execute([
                ':email' => $buscaSec,
                ':cpf'   => $cpfLimpo !== '' ? $cpfLimpo : '__invalido__'
            ]);
            $idEncontrado = (int)$stmtSec->fetchColumn();
            if ($idEncontrado <= 0) {
                falharEdicaoCliente('Tutor secundário não encontrado. Verifique o e-mail ou CPF informado.');
            }
            if ($idEncontrado === (int)$pet['id_cliente']) {
                falharEdicaoCliente('O tutor secundário não pode ser o mesmo que o proprietário principal.');
            }
            $idSecundarioFinal = $idEncontrado;
        }
    }

    $fotoAtual = $pet['foto'] ?? null;

    /* =========================================
       FOTO
    ========================================= */

    $fotoNova = $fotoAtual;
    $arquivoTemporario = null;

    if (
        isset($_FILES['foto']) &&
        $_FILES['foto']['error'] !== UPLOAD_ERR_NO_FILE
    ) {

        if ($_FILES['foto']['error'] !== UPLOAD_ERR_OK) {
            falharEdicaoCliente('Erro ao enviar a foto.');
        }

        if ($_FILES['foto']['size'] > 5 * 1024 * 1024) {
            falharEdicaoCliente('A foto deve ter no máximo 5 MB.');
        }

        $tmp = $_FILES['foto']['tmp_name'];

        $mime = (new finfo(FILEINFO_MIME_TYPE))->file($tmp);

        $extensoes = [
            'image/jpeg' => 'jpg',
            'image/png' => 'png',
            'image/webp' => 'webp'
        ];

        if (!isset($extensoes[$mime])) {
            falharEdicaoCliente('Formato de imagem não permitido. Utilize JPG, PNG ou WEBP.');
        }

        $pastaFotos = __DIR__ . '/../imagens/pets/';

        if (
            !is_dir($pastaFotos) &&
            !mkdir($pastaFotos, 0755, true)
        ) {
            falharEdicaoCliente('Não foi possível preparar a pasta de fotos.');
        }

        $nomeArquivo = 'pet_' . $idPet . '_' . bin2hex(random_bytes(8))
            . '.' . $extensoes[$mime];

        $destino = $pastaFotos . $nomeArquivo;

        if (!move_uploaded_file($tmp, $destino)) {
            falharEdicaoCliente('Não foi possível salvar a foto.');
        }

        $arquivoTemporario = $destino;
        $fotoNova = 'pets/' . $nomeArquivo;
    }

    /* =========================================
       ATUALIZAR PET
    ========================================= */

    $stmt = $pdo->prepare("
        UPDATE pets
        SET
            nome = :nome,
            especie = :especie,
            raca = :raca,
            sexo = :sexo,
            data_nascimento = :data_nascimento,
            id_tutor_secundario = :id_tutor_secundario,
            foto = :foto
        WHERE id_pet = :id_pet
          AND (id_cliente = :id_cliente1 OR id_tutor_secundario = :id_cliente2)
    ");

    $stmt->execute([
        ':nome' => $nome,
        ':especie' => $especie,
        ':raca' => $raca,
        ':sexo' => $sexo,
        ':data_nascimento' => $dataNascimento,
        ':id_tutor_secundario' => $idSecundarioFinal,
        ':foto' => $fotoNova,
        ':id_pet' => $idPet,
        ':id_cliente1' => $idCliente,
        ':id_cliente2' => $idCliente
    ]);

    header('Location: meus_pets.php?status=editado', true, 303);
    exit;

} catch (PDOException $e) {

    if (!empty($arquivoTemporario) && file_exists($arquivoTemporario)) {
        unlink($arquivoTemporario);
    }

    error_log('Erro ao editar pet do cliente: ' . $e->getMessage());

    falharEdicaoCliente('Não foi possível atualizar o pet.', 500);
}