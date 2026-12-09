<?php
declare(strict_types=1);
session_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: pets.php', true, 303);
    exit;
}

function falharEdicao(string $mensagem, int $codigo = 400): never
{
    http_response_code($codigo);
    header('Content-Type: text/html; charset=UTF-8');
    echo '<!doctype html><html lang="pt-br"><meta charset="utf-8"><title>Erro ao editar pet</title>';
    echo '<body style="font:16px Arial,sans-serif;padding:32px"><h2>Não foi possível editar o pet</h2><p>';
    echo htmlspecialchars($mensagem, ENT_QUOTES, 'UTF-8');
    echo '</p><p><a href="pets.php">Voltar para Pets</a></p></body></html>';
    exit;
}

if (empty($_SESSION['funcionario_id']) && empty($_SESSION['id_funcionario'])) {
    header('Location: ../php/login_teste.php', true, 303);
    exit;
}

if (!isset($_POST['csrf'], $_SESSION['csrf_pet']) ||
    !is_string($_POST['csrf']) ||
    !hash_equals((string)$_SESSION['csrf_pet'], $_POST['csrf'])) {
    falharEdicao('Sessão ou token de segurança inválido. Atualize a página e tente novamente.', 403);
}

$id = filter_var($_POST['id_pet'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$nome = trim((string)($_POST['nome'] ?? ''));
$especie = trim((string)($_POST['especie'] ?? ''));
$raca = trim((string)($_POST['raca'] ?? ''));
$sexo = trim((string)($_POST['sexo'] ?? ''));
$nascimento = trim((string)($_POST['data_nascimento'] ?? ''));
$idCliente = filter_var($_POST['id_cliente'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);

$idSecundarioRaw = trim((string)($_POST['id_tutor_secundario'] ?? ''));
$idSecundario = null;
if ($idSecundarioRaw !== '') {
    $idSecundario = filter_var($idSecundarioRaw, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    if (!$idSecundario) {
        falharEdicao('Tutor secundário inválido.');
    }
}

if (!$id || !$idCliente || $nome === '' || mb_strlen($nome, 'UTF-8') > 100 || mb_strlen($raca, 'UTF-8') > 100) {
    falharEdicao('Verifique o pet, o tutor e os campos de nome e raça.');
}
if ($idSecundario !== null && $idSecundario === $idCliente) {
    falharEdicao('O tutor secundário não pode ser o mesmo que o proprietário principal.');
}
if (!in_array($especie, ['Cão', 'Gato', 'Ave', 'Coelho', 'Roedor', 'Outro'], true)) {
    falharEdicao('Selecione uma espécie válida.');
}
if (!in_array($sexo, ['Macho', 'Fêmea'], true)) {
    falharEdicao('Selecione Macho ou Fêmea.');
}
if ($nascimento !== '') {
    $data = DateTimeImmutable::createFromFormat('!Y-m-d', $nascimento);
    if (!$data || $data->format('Y-m-d') !== $nascimento || $data > new DateTimeImmutable('today')) {
        falharEdicao('Informe uma data de nascimento válida, que não seja futura.');
    }
}

try {
    require_once __DIR__ . '/../php/conexao.php';
    if (!isset($pdo) || !($pdo instanceof PDO)) {
        throw new RuntimeException('A conexão PDO não está disponível.');
    }

    $consulta = $pdo->prepare('SELECT id_pet, id_tutor_secundario FROM pets WHERE id_pet = :id LIMIT 1');
    $consulta->execute([':id' => $id]);
    $petAtual = $consulta->fetch(PDO::FETCH_ASSOC);
    if (!$petAtual) {
        falharEdicao('Pet não encontrado.', 404);
    }

    $consulta = $pdo->prepare('SELECT id_cliente FROM clientes WHERE id_cliente = :id LIMIT 1');
    $consulta->execute([':id' => $idCliente]);
    if (!$consulta->fetch(PDO::FETCH_ASSOC)) {
        falharEdicao('Tutor não encontrado.', 404);
    }

    // Se o formulário não enviar o campo id_tutor_secundario, preserva o atual (exceto se ficar igual ao novo titular)
    if (!array_key_exists('id_tutor_secundario', $_POST)) {
        $idSecundario = $petAtual['id_tutor_secundario'] !== null ? (int)$petAtual['id_tutor_secundario'] : null;
        if ($idSecundario === $idCliente) {
            $idSecundario = null;
        }
    } elseif ($idSecundario !== null) {
        $consultaSec = $pdo->prepare('SELECT id_cliente FROM clientes WHERE id_cliente = :id LIMIT 1');
        $consultaSec->execute([':id' => $idSecundario]);
        if (!$consultaSec->fetch(PDO::FETCH_ASSOC)) {
            falharEdicao('Tutor secundário não encontrado.', 404);
        }
    }

    $fotoNova = null;
    $arquivoCriado = null;
    $arquivo = $_FILES['foto'] ?? null;
    if ($arquivo !== null && ($arquivo['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
        if (!is_array($arquivo) || ($arquivo['error'] ?? -1) !== UPLOAD_ERR_OK || !is_uploaded_file((string)($arquivo['tmp_name'] ?? ''))) {
            falharEdicao('Não foi possível receber a nova foto.');
        }
        if (($arquivo['size'] ?? 0) > 5 * 1024 * 1024 || ($arquivo['size'] ?? 0) < 1) {
            falharEdicao('A foto deve ter até 5 MB.');
        }
        $tipo = (new finfo(FILEINFO_MIME_TYPE))->file((string)$arquivo['tmp_name']);
        $extensoes = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
        if (!isset($extensoes[$tipo]) || @getimagesize((string)$arquivo['tmp_name']) === false) {
            falharEdicao('Envie uma imagem JPG, PNG ou WEBP válida.');
        }
        $pasta = dirname(__DIR__) . '/imagens';
        if (!is_dir($pasta) || !is_writable($pasta)) {
            falharEdicao('A pasta de imagens não existe ou não permite gravação.');
        }
        $nomeArquivo = 'pet_' . $id . '_' . bin2hex(random_bytes(12)) . '.' . $extensoes[$tipo];
        $arquivoCriado = $pasta . '/' . $nomeArquivo;
        if (!move_uploaded_file((string)$arquivo['tmp_name'], $arquivoCriado)) {
            falharEdicao('Não foi possível salvar a nova foto.');
        }
        $fotoNova = $nomeArquivo;
    }

    try {
        $sql = 'UPDATE pets SET nome = :nome, especie = :especie, raca = :raca, sexo = :sexo, '
             . 'data_nascimento = :nascimento, id_cliente = :cliente, id_tutor_secundario = :secundario';
        $parametros = [
            ':nome' => $nome,
            ':especie' => $especie,
            ':raca' => $raca,
            ':sexo' => $sexo,
            ':nascimento' => $nascimento !== '' ? $nascimento : null,
            ':cliente' => $idCliente,
            ':secundario' => $idSecundario,
            ':id' => $id,
        ];
        if ($fotoNova !== null) {
            $sql .= ', foto = :foto';
            $parametros[':foto'] = $fotoNova;
        }
        $sql .= ' WHERE id_pet = :id';
        $stmt = $pdo->prepare($sql);
        $stmt->execute($parametros);
    } catch (Throwable $erro) {
        if ($arquivoCriado !== null && is_file($arquivoCriado)) {
            @unlink($arquivoCriado);
        }
        throw $erro;
    }

    header('Location: pets.php?status=editado', true, 303);
    exit;
} catch (Throwable $erro) {
    error_log('Erro em editar-pet.php: ' . $erro->getMessage());
    falharEdicao('Ocorreu um erro ao salvar. Verifique a conexão e a estrutura das tabelas.', 500);
}