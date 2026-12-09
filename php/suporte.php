<?php
/**
 * Formulário de Suporte: valida, registra o chamado no banco (chamados_suporte)
 * e envia por SMTP (mesma camada config_email.php / smtp.php da recuperação de senha).
 */

header('Content-Type: application/json; charset=UTF-8');
header('Cache-Control: no-store');

require_once __DIR__ . '/api_helpers.php';
require_once __DIR__ . '/smtp.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responderJson(['status' => 'error', 'message' => 'Método não permitido.'], 405);
}

$nome = trim((string) ($_POST['nome'] ?? ''));
$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$assunto = trim((string) ($_POST['assunto'] ?? ''));
$mensagem = trim((string) ($_POST['mensagem'] ?? ''));

// Nome e assunto são campos de uma linha só: quebras viram espaço (também evita injeção em cabeçalhos).
$nome = trim((string) preg_replace('/\s+/u', ' ', $nome));
$assunto = trim((string) preg_replace('/\s+/u', ' ', $assunto));

if (
    $nome === '' || $email === '' || $assunto === '' || $mensagem === '' ||
    !filter_var($email, FILTER_VALIDATE_EMAIL) ||
    preg_match('/[\x00-\x08\x0B\x0C\x0E-\x1F]/', $nome . $assunto . $mensagem) === 1
) {
    responderJson(['status' => 'error', 'message' => 'Preencha todos os campos com informações válidas.'], 422);
}

if (
    petcareLength($nome) > 150 ||
    petcareLength($email) > 150 ||
    petcareLength($assunto) > 180 ||
    petcareLength($mensagem) > 10000
) {
    responderJson(['status' => 'error', 'message' => 'Algum campo ultrapassou o limite permitido.'], 422);
}

$destino = SUPORTE_EMAIL;

if (!filter_var($destino, FILTER_VALIDATE_EMAIL)) {
    error_log('PetCare suporte.php: SUPORTE_EMAIL inválido em config_email.php.');

    responderJson(['status' => 'error', 'message' => 'O e-mail de destino do suporte está inválido.'], 500);
}

// Registro no banco. Se a consulta falhar (ex.: tabela ainda não migrada), o e-mail ainda é enviado.
$pdo = null;
$idChamado = null;
$ip = petcareIpCliente();

try {
    require_once __DIR__ . '/conexao.php';

    if (isset($pdo) && $pdo instanceof PDO) {
        $uso = $pdo->prepare(
            'SELECT COUNT(*) FROM chamados_suporte WHERE ip = :ip AND data_criacao >= (NOW() - INTERVAL 10 MINUTE)'
        );
        $uso->execute([':ip' => $ip]);

        if ((int) $uso->fetchColumn() >= 5) {
            responderJson([
                'status' => 'error',
                'message' => 'Você enviou muitas mensagens em pouco tempo. Aguarde alguns minutos e tente novamente.',
            ], 429);
        }

        $pdo->prepare(
            'INSERT INTO chamados_suporte (nome, email, assunto, mensagem, ip, status_envio)
             VALUES (:nome, :email, :assunto, :mensagem, :ip, \'pendente\')'
        )->execute([
            ':nome' => $nome,
            ':email' => $email,
            ':assunto' => $assunto,
            ':mensagem' => $mensagem,
            ':ip' => $ip,
        ]);

        $idChamado = (int) $pdo->lastInsertId();
    }
} catch (Throwable $erro) {
    error_log('PetCare suporte.php (registro do chamado): ' . $erro->getMessage());
    $idChamado = null;
}

$protocolo = $idChamado ? '#' . $idChamado . ' ' : '';

$html =
    '<h2>Nova mensagem pelo suporte PetCare</h2>' .
    ($idChamado ? '<p><strong>Chamado:</strong> #' . $idChamado . '</p>' : '') .
    '<p><strong>Nome:</strong> ' . textoSeguro($nome) . '</p>' .
    '<p><strong>E-mail para resposta:</strong> ' . textoSeguro($email) . '</p>' .
    '<p><strong>Assunto:</strong> ' . textoSeguro($assunto) . '</p>' .
    '<p><strong>Mensagem:</strong><br>' . nl2br(textoSeguro($mensagem)) . '</p>';

$texto =
    "Nova mensagem pelo suporte PetCare\n\n" .
    ($idChamado ? "Chamado: #{$idChamado}\n" : '') .
    "Nome: {$nome}\n" .
    "E-mail para resposta: {$email}\n" .
    "Assunto: {$assunto}\n\n" .
    "Mensagem:\n{$mensagem}";

[$enviado, $retorno] = enviarEmailSmtp(
    $destino,
    '[PetCare Suporte] ' . $protocolo . $assunto,
    $html,
    $texto,
    $email
);

if ($pdo instanceof PDO && $idChamado) {
    try {
        $pdo->prepare(
            'UPDATE chamados_suporte
             SET status_envio = :status, erro_envio = :erro' . ($enviado ? ', data_envio = NOW()' : '') . '
             WHERE id_chamado = :id'
        )->execute([
            ':status' => $enviado ? 'enviado' : 'falha',
            ':erro' => $enviado ? null : substr((string) $retorno, 0, 255),
            ':id' => $idChamado,
        ]);
    } catch (Throwable $erro) {
        error_log('PetCare suporte.php (atualização do chamado): ' . $erro->getMessage());
    }
}

if (!$enviado) {
    responderJson([
        'status' => 'error',
        'message' => 'Não foi possível enviar a mensagem agora. Tente novamente em alguns minutos '
            . 'ou fale conosco pelo WhatsApp (12) 99182-1912.',
    ], 502);
}

responderJson([
    'status' => 'success',
    'message' => 'Mensagem enviada com sucesso! Nossa equipe entrará em contato pelo e-mail informado.',
]);
