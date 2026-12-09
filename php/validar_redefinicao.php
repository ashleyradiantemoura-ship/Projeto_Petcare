<?php
/**
 * Passo 2 da recuperação de senha: confere o código e grava a nova senha (password_hash),
 * compatível com o login atual (senha_helper.php / password_verify).
 *
 * - O código vale 15 min, só pode ser usado uma vez e aceita até 5 tentativas erradas.
 * - "tipo" é só uma dica de ordem; a conta é a que recebeu o código para aquele e-mail.
 */

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

require_once __DIR__ . '/api_helpers.php';

const PETCARE_MAX_TENTATIVAS = 5;

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responderJson(['status' => 'error', 'message' => 'Método não permitido.'], 405);
}

$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$codigo = trim((string) ($_POST['codigo'] ?? ''));
$novaSenha = (string) ($_POST['nova_senha'] ?? '');
$dica = strtolower(trim((string) ($_POST['tipo'] ?? '')));

if ($email === '' || strlen($email) > 254 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    responderJson(['status' => 'error', 'message' => 'Informe um e-mail válido.'], 422);
}

if (!preg_match('/^\d{6}$/', $codigo)) {
    responderJson(['status' => 'error', 'message' => 'Informe o código de seis dígitos recebido por e-mail.'], 422);
}

if (strlen($novaSenha) < 8) {
    responderJson(['status' => 'error', 'message' => 'A nova senha deve ter pelo menos 8 caracteres.'], 422);
}

// O bcrypt só considera os primeiros 72 bytes; recusar evita senhas "cortadas" sem aviso.
if (strlen($novaSenha) > 72) {
    responderJson(['status' => 'error', 'message' => 'A nova senha pode ter no máximo 72 caracteres.'], 422);
}

if (!in_array($dica, ['cliente', 'funcionario'], true)) {
    $dica = '';
}

$pdo = null;

try {
    require_once __DIR__ . '/conexao.php';

    if (!isset($pdo) || !($pdo instanceof PDO)) {
        throw new RuntimeException('Conexão PDO indisponível.');
    }

    $pdo->beginTransaction();

    // Códigos ainda válidos (não usados, não vencidos, com tentativas sobrando) deste e-mail.
    $candidatos = [];

    $consultas = [
        'cliente' => "SELECT tr.id_token, tr.id_cliente AS id_conta, tr.token_hash, tr.tentativas
                      FROM tokens_recuperacao tr
                      INNER JOIN clientes c ON c.id_cliente = tr.id_cliente
                      WHERE LOWER(TRIM(c.email)) = :email
                        AND tr.utilizado = 0
                        AND tr.expira_em > NOW()
                        AND tr.tentativas < :max
                      ORDER BY tr.id_token DESC
                      FOR UPDATE",
        'funcionario' => "SELECT tr.id_token, tr.id_funcionario AS id_conta, tr.token_hash, tr.tentativas
                          FROM tokens_recuperacao tr
                          INNER JOIN funcionarios f ON f.id_funcionario = tr.id_funcionario
                          WHERE LOWER(TRIM(f.email)) = :email
                            AND f.ativo = 1
                            AND tr.utilizado = 0
                            AND tr.expira_em > NOW()
                            AND tr.tentativas < :max
                          ORDER BY tr.id_token DESC
                          FOR UPDATE",
    ];

    $ordem = $dica === 'funcionario' ? ['funcionario', 'cliente'] : ['cliente', 'funcionario'];

    foreach ($ordem as $tipo) {
        $consulta = $pdo->prepare($consultas[$tipo]);
        $consulta->execute([':email' => $email, ':max' => PETCARE_MAX_TENTATIVAS]);

        foreach ($consulta->fetchAll(PDO::FETCH_ASSOC) as $registro) {
            $registro['tipo'] = $tipo;
            $candidatos[] = $registro;
        }
    }

    $valido = null;

    foreach ($candidatos as $registro) {
        if (password_verify($codigo, (string) $registro['token_hash'])) {
            $valido = $registro;
            break;
        }
    }

    if (!$valido) {
        $mensagem = 'Código incorreto ou expirado. Solicite um novo código.';

        // Conta a tentativa errada (e esta gravação precisa ser confirmada com commit).
        if ($candidatos) {
            $ids = array_map(static fn(array $r): int => (int) $r['id_token'], $candidatos);
            $marcadores = implode(',', array_fill(0, count($ids), '?'));

            $pdo->prepare("UPDATE tokens_recuperacao SET tentativas = tentativas + 1 WHERE id_token IN ($marcadores)")
                ->execute($ids);

            $maisAlta = max(array_map(static fn(array $r): int => (int) $r['tentativas'], $candidatos)) + 1;

            if ($maisAlta >= PETCARE_MAX_TENTATIVAS) {
                $mensagem = 'Muitas tentativas incorretas. Solicite um novo código.';
            }
        }

        $pdo->commit();

        responderJson(['status' => 'error', 'message' => $mensagem], 422);
    }

    $hashSenha = password_hash($novaSenha, PASSWORD_DEFAULT);

    if ($hashSenha === false) {
        throw new RuntimeException('Não foi possível proteger a nova senha.');
    }

    $idConta = (int) $valido['id_conta'];

    if ($valido['tipo'] === 'cliente') {
        $atualizar = $pdo->prepare('UPDATE clientes SET senha_hash = :senha WHERE id_cliente = :id');
        $colunaToken = 'id_cliente';
    } else {
        $atualizar = $pdo->prepare('UPDATE funcionarios SET senha_hash = :senha WHERE id_funcionario = :id AND ativo = 1');
        $colunaToken = 'id_funcionario';
    }

    $atualizar->execute([':senha' => $hashSenha, ':id' => $idConta]);

    // rowCount pode ser 0 se o hash fosse idêntico; como o salt é aleatório isso não ocorre na prática.
    if ($atualizar->rowCount() < 1) {
        throw new RuntimeException('A conta não foi atualizada (inexistente ou inativa).');
    }

    // Invalida este código e qualquer outro pendente da mesma conta.
    $pdo->prepare("UPDATE tokens_recuperacao SET utilizado = 1 WHERE $colunaToken = :id AND utilizado = 0")
        ->execute([':id' => $idConta]);

    $pdo->commit();

    responderJson([
        'status' => 'success',
        'message' => 'Senha atualizada com sucesso. Entre com sua nova senha.',
        'tipo' => $valido['tipo'],
    ]);
} catch (Throwable $erro) {
    if ($pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log('PetCare validar_redefinicao.php: ' . $erro->getMessage());

    responderJson([
        'status' => 'error',
        'message' => 'Não foi possível redefinir a senha agora. Tente novamente mais tarde.',
    ], 500);
}
