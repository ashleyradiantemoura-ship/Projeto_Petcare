<?php
declare(strict_types=1);

if (session_status() !== PHP_SESSION_ACTIVE) session_start();
require_once __DIR__ . '/conexao.php';
require_once __DIR__ . '/helpers.php';

function voltarCadastro(string $mensagem, string $status = 'erro'): never {
    header('Location: ../html/cad_pet.php?' . http_build_query(['status' => $status, 'mensagem' => $mensagem]), true, 303);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit('Método não permitido.');
}

$caminhoFoto = null;
try {
    if (!isset($pdo) || !($pdo instanceof PDO)) throw new RuntimeException('Conexão PDO indisponível.');
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $usuario = exigirUsuarioLogado($pdo);
    $tipo = strtolower(trim((string)($usuario['tipo'] ?? '')));
    $ehCliente = $tipo === 'cliente';
    $ehFuncionario = in_array($tipo, ['funcionario', 'funcionário', 'administrador', 'admin'], true);
    if (!$ehCliente && !$ehFuncionario) voltarCadastro('Sem permissão para cadastrar pets.');

    $nome = trim((string)($_POST['nome'] ?? ''));
    $especie = trim((string)($_POST['especie'] ?? ''));
    $raca = trim((string)($_POST['raca'] ?? ''));
    $sexo = trim((string)($_POST['sexo'] ?? ''));
    $nascimento = trim((string)($_POST['data_nascimento'] ?? ''));
    $pesoTexto = str_replace(',', '.', trim((string)($_POST['peso'] ?? '')));
    $cor = trim((string)($_POST['cor'] ?? ''));
    $microchip = trim((string)($_POST['microchip'] ?? ''));
    $observacoes = trim((string)($_POST['observacoes'] ?? ''));

    if ($nome === '' || mb_strlen($nome) > 150) voltarCadastro('Informe um nome válido (até 150 caracteres).');
    if (!in_array($especie, ['Cão', 'Gato', 'Ave', 'Coelho', 'Roedor', 'Outro'], true)) voltarCadastro('Selecione uma espécie válida.');
    if ($sexo === 'Femea') $sexo = 'Fêmea';
    if (!in_array($sexo, ['Macho', 'Fêmea'], true)) voltarCadastro('Selecione o sexo do pet.');
    if ($nascimento !== '') {
        $data = DateTimeImmutable::createFromFormat('!Y-m-d', $nascimento);
        if (!$data || $data->format('Y-m-d') !== $nascimento || $data > new DateTimeImmutable('today')) voltarCadastro('Informe uma data de nascimento válida.');
    }
    if ($pesoTexto !== '' && (!is_numeric($pesoTexto) || (float)$pesoTexto <= 0 || (float)$pesoTexto > 9999.99)) voltarCadastro('Informe um peso válido.');

    if ($ehCliente) {
        // Não confiar no tutor_id enviado pelo navegador para contas de clientes.
        $idCliente = (int)($usuario['id_cliente'] ?? $_SESSION['id_cliente'] ?? $_SESSION['cliente_id'] ?? 0);
        if ($idCliente <= 0 && !empty($usuario['email'])) {
            $busca = $pdo->prepare('SELECT id_cliente FROM clientes WHERE email = :email LIMIT 1');
            $busca->execute(['email' => $usuario['email']]);
            $idCliente = (int)$busca->fetchColumn();
        }
        if ($idCliente <= 0) voltarCadastro('Não foi possível identificar o tutor.');
    } else {
        $idCliente = filter_var($_POST['tutor_id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if (!$idCliente) voltarCadastro('Selecione um tutor válido.');
    }
    $busca = $pdo->prepare('SELECT id_cliente FROM clientes WHERE id_cliente = :id LIMIT 1');
    $busca->execute(['id' => $idCliente]);
    if (!$busca->fetchColumn()) voltarCadastro('Tutor não encontrado.');

    // Resolver e validar Tutor Secundário (opcional)
    $idTutorSecundario = null;
    if ($ehCliente) {
        $buscaSec = trim((string)($_POST['tutor_secundario_busca'] ?? ''));
        if ($buscaSec !== '') {
            $cpfLimpo = preg_replace('/\D+/', '', $buscaSec);
            $stmtSec = $pdo->prepare(
                'SELECT id_cliente FROM clientes WHERE email = :email OR REPLACE(REPLACE(cpf, ".", ""), "-", "") = :cpf LIMIT 1'
            );
            $stmtSec->execute([
                ':email' => $buscaSec,
                ':cpf'   => $cpfLimpo !== '' ? $cpfLimpo : '__invalido__'
            ]);
            $idEncontrado = (int)$stmtSec->fetchColumn();
            if ($idEncontrado <= 0) {
                voltarCadastro('Tutor secundário não encontrado. Verifique o e-mail ou CPF informado.');
            }
            $idTutorSecundario = $idEncontrado;
        }
    } else {
        $idSecPost = filter_var($_POST['id_tutor_secundario'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if ($idSecPost) {
            $stmtSec = $pdo->prepare('SELECT id_cliente FROM clientes WHERE id_cliente = :id LIMIT 1');
            $stmtSec->execute([':id' => $idSecPost]);
            if (!$stmtSec->fetchColumn()) {
                voltarCadastro('Tutor secundário não encontrado.');
            }
            $idTutorSecundario = $idSecPost;
        }
    }

    // BLOQUEIO OBRIGATÓRIO: Proprietário e tutor secundário não podem ser o mesmo
    if ($idTutorSecundario !== null && $idTutorSecundario === $idCliente) {
        voltarCadastro('O tutor secundário não pode ser o mesmo que o proprietário principal.');
    }

    $colunas = $pdo->query('SHOW COLUMNS FROM pets')->fetchAll(PDO::FETCH_COLUMN);
    $campos = [
        'id_cliente' => $idCliente,
        'nome' => $nome,
        'especie' => $especie,
        'raca' => $raca,
        'sexo' => $sexo,
        'data_nascimento' => $nascimento !== '' ? $nascimento : null,
    ];
    if (in_array('id_tutor_secundario', $colunas, true)) {
        $campos['id_tutor_secundario'] = $idTutorSecundario;
    }

    $extras = [
        'peso' => $pesoTexto !== '' ? (float)$pesoTexto : null,
        'observacoes' => $observacoes !== '' ? $observacoes : null,
    ];
    if (in_array('cor_pelagem', $colunas, true)) $extras['cor_pelagem'] = $cor !== '' ? $cor : null;
    elseif (in_array('cor', $colunas, true)) $extras['cor'] = $cor !== '' ? $cor : null;
    elseif ($cor !== '') voltarCadastro('A tabela pets não possui coluna para cor da pelagem.');
    if (in_array('microchip_rga', $colunas, true)) $extras['microchip_rga'] = $microchip !== '' ? $microchip : null;
    elseif (in_array('microchip', $colunas, true)) $extras['microchip'] = $microchip !== '' ? $microchip : null;
    elseif ($microchip !== '') voltarCadastro('A tabela pets não possui coluna para microchip/RGA.');
    foreach ($extras as $coluna => $valor) {
        if (in_array($coluna, $colunas, true)) $campos[$coluna] = $valor;
    }

    $arquivo = $_FILES['foto_pet'] ?? null;
    if ($arquivo && ($arquivo['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE) {
        if (($arquivo['error'] ?? -1) !== UPLOAD_ERR_OK || !is_uploaded_file((string)($arquivo['tmp_name'] ?? ''))) voltarCadastro('Erro ao receber a foto. Tente novamente.');
        $tamanho = (int)($arquivo['size'] ?? 0);
        if ($tamanho <= 0 || $tamanho > 5 * 1024 * 1024) voltarCadastro('A foto deve ter até 5 MB.');
        $mime = (new finfo(FILEINFO_MIME_TYPE))->file($arquivo['tmp_name']);
        $extensoes = ['image/jpeg' => 'jpg', 'image/png' => 'png'];
        if (!isset($extensoes[$mime])) voltarCadastro('A foto deve ser JPG ou PNG.');
        if (!in_array('foto', $colunas, true)) voltarCadastro('A tabela pets não possui a coluna foto.');
        $pasta = __DIR__ . '/../imagens/pets/';
        if (!is_dir($pasta) && !mkdir($pasta, 0755, true) && !is_dir($pasta)) throw new RuntimeException('Não foi possível criar a pasta de fotos.');
        $nomeFoto = 'pet_' . bin2hex(random_bytes(16)) . '.' . $extensoes[$mime];
        $caminhoFoto = $pasta . $nomeFoto;
        if (!move_uploaded_file($arquivo['tmp_name'], $caminhoFoto)) throw new RuntimeException('Não foi possível salvar a foto.');
        $campos['foto'] = 'pets/' . $nomeFoto;
    } elseif (in_array('foto', $colunas, true)) {
        $campos['foto'] = null;
    }

    foreach (array_keys($campos) as $coluna) {
        if (!in_array($coluna, $colunas, true)) throw new RuntimeException('Coluna obrigatória ausente: ' . $coluna);
    }
    $nomes = array_keys($campos);
    $sql = 'INSERT INTO pets (`' . implode('`, `', $nomes) . '`) VALUES (:' . implode(', :', $nomes) . ')';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($campos);
    $novoIdPet = (int)$pdo->lastInsertId();
    if ($novoIdPet <= 0) throw new RuntimeException('INSERT executado, mas nenhum id_pet foi retornado.');

    // Confirma o registro e o vínculo com o tutor antes de redirecionar.
    $confere = $pdo->prepare('SELECT id_pet FROM pets WHERE id_pet = :id_pet AND id_cliente = :id_cliente LIMIT 1');
    $confere->execute(['id_pet' => $novoIdPet, 'id_cliente' => $idCliente]);
    if (!$confere->fetchColumn()) throw new RuntimeException('O pet não foi localizado após o cadastro.');

    // Cliente vê seus próprios pets; funcionário vê a lista geral.
    $paginaDestino = $ehCliente ? 'meus_pets.php' : 'pets.php';
    header('Location: ../html/' . $paginaDestino . '?' . http_build_query(['novo_pet' => $novoIdPet]), true, 303);
    exit;
} catch (Throwable $e) {
    if ($caminhoFoto !== null && is_file($caminhoFoto)) @unlink($caminhoFoto);
    error_log('Erro ao cadastrar pet: ' . $e->getMessage());
    // Em produção, não exiba mensagens SQL detalhadas ao usuário.
    voltarCadastro('Não foi possível cadastrar o pet. Consulte o log de erros do PHP/Apache.');
}