
<?php
/**
 * Passo 1 da recuperação de senha:
 * gera um código de 6 dígitos e envia por SMTP.
 *
 * Funciona para clientes e funcionários.
 * A logo é incorporada ao e-mail usando CID.
 */

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

require_once __DIR__ . '/api_helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    responderJson([
        'status' => 'error',
        'message' => 'Método não permitido.'
    ], 405);
}

$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$dica = strtolower(trim((string) ($_POST['tipo'] ?? '')));

if (
    $email === '' ||
    strlen($email) > 254 ||
    !filter_var($email, FILTER_VALIDATE_EMAIL)
) {
    responderJson([
        'status' => 'error',
        'message' => 'Informe um e-mail válido.'
    ], 422);
}

if (!in_array($dica, ['cliente', 'funcionario'], true)) {
    $dica = '';
}

/**
 * Procura a conta pelo e-mail.
 *
 * @return array{id:int,nome:string,email:string,tipo:string}|null
 */
function petcareBuscarConta(PDO $pdo, string $email, string $dica): ?array
{
    $ordem = $dica === 'funcionario'
        ? ['funcionario', 'cliente']
        : ['cliente', 'funcionario'];

    foreach ($ordem as $tipo) {
        if ($tipo === 'cliente') {
            $sql = '
                SELECT
                    id_cliente AS id,
                    nome,
                    email
                FROM clientes
                WHERE LOWER(TRIM(email)) = :email
                LIMIT 1
            ';
        } else {
            $sql = '
                SELECT
                    id_funcionario AS id,
                    nome,
                    email
                FROM funcionarios
                WHERE LOWER(TRIM(email)) = :email
                  AND ativo = 1
                LIMIT 1
            ';
        }

        $consulta = $pdo->prepare($sql);
        $consulta->execute([':email' => $email]);

        $conta = $consulta->fetch(PDO::FETCH_ASSOC);

        if ($conta) {
            return [
                'id' => (int) $conta['id'],
                'nome' => (string) $conta['nome'],
                'email' => (string) $conta['email'],
                'tipo' => $tipo
            ];
        }
    }

    return null;
}

$pdo = null;

try {
    require_once __DIR__ . '/conexao.php';
    require_once __DIR__ . '/smtp.php';

    if (!isset($pdo) || !($pdo instanceof PDO)) {
        throw new RuntimeException('A conexão PDO não foi encontrada.');
    }

    /*
     * Caminho absoluto da logo.
     * Estrutura esperada:
     *
     * Projeto_Petcare/
     * ├── imagens/
     * │   └── logo.navbar.png
     * └── php/
     *     └── recup_senha.php
     */
    $logoPetCare = dirname(__DIR__) . '/imagens/logo.navbar.png';

    if (!is_file($logoPetCare) || !is_readable($logoPetCare)) {
        throw new RuntimeException(
            'A imagem imagens/logo.navbar.png não foi encontrada ou não pode ser lida.'
        );
    }

    // Remove códigos vencidos há mais de um dia.
    $pdo->exec(
        'DELETE FROM tokens_recuperacao
         WHERE expira_em < (NOW() - INTERVAL 1 DAY)'
    );

    $conta = petcareBuscarConta($pdo, $email, $dica);

    // Resposta neutra para não revelar se a conta existe.
    $respostaNeutra = [
        'status' => 'success',
        'message' => 'Se o e-mail estiver cadastrado, enviamos um código de 6 dígitos. Ele expira em 15 minutos.'
    ];

    if (!$conta) {
        responderJson($respostaNeutra);
    }

    $coluna = $conta['tipo'] === 'cliente'
        ? 'id_cliente'
        : 'id_funcionario';

    // Limite: 1 pedido por minuto e até 5 pedidos em 15 minutos.
    $limite = $pdo->prepare(
        "SELECT
            SUM(data_criacao >= (NOW() - INTERVAL 60 SECOND)) AS no_ultimo_minuto,
            COUNT(*) AS nos_ultimos_15
         FROM tokens_recuperacao
         WHERE $coluna = :id
           AND data_criacao >= (NOW() - INTERVAL 15 MINUTE)"
    );

    $limite->execute([':id' => $conta['id']]);

    $uso = $limite->fetch(PDO::FETCH_ASSOC) ?: [];

    if ((int) ($uso['no_ultimo_minuto'] ?? 0) > 0) {
        responderJson([
            'status' => 'error',
            'message' => 'Aguarde 1 minuto antes de pedir um novo código.'
        ], 429);
    }

    if ((int) ($uso['nos_ultimos_15'] ?? 0) >= 5) {
        responderJson([
            'status' => 'error',
            'message' => 'Muitos pedidos de código. Aguarde alguns minutos e tente novamente.'
        ], 429);
    }

    // Gera código de seis dígitos.
    $codigo = str_pad(
        (string) random_int(0, 999999),
        6,
        '0',
        STR_PAD_LEFT
    );

    // Armazena somente o hash do código.
    $hashCodigo = password_hash($codigo, PASSWORD_DEFAULT);

    // Grava o novo código e invalida os anteriores.
    $pdo->beginTransaction();

    $pdo->prepare(
        "UPDATE tokens_recuperacao
         SET utilizado = 1
         WHERE $coluna = :id
           AND utilizado = 0"
    )->execute([
        ':id' => $conta['id']
    ]);

    $pdo->prepare(
        'INSERT INTO tokens_recuperacao
            (id_cliente, id_funcionario, token_hash, expira_em, utilizado, tentativas)
         VALUES
            (:id_cliente, :id_funcionario, :token_hash,
             DATE_ADD(NOW(), INTERVAL 15 MINUTE), 0, 0)'
    )->execute([
        ':id_cliente' => $conta['tipo'] === 'cliente'
            ? $conta['id']
            : null,

        ':id_funcionario' => $conta['tipo'] === 'funcionario'
            ? $conta['id']
            : null,

        ':token_hash' => $hashCodigo
    ]);

    $idToken = (int) $pdo->lastInsertId();

    $pdo->commit();

    // Protege os dados inseridos no HTML.
    $nomeHtml = htmlspecialchars(
        $conta['nome'],
        ENT_QUOTES,
        'UTF-8'
    );

    $codigoHtml = htmlspecialchars(
        $codigo,
        ENT_QUOTES,
        'UTF-8'
    );

    // HTML do e-mail.
    $html = '
    <!DOCTYPE html>
    <html lang="pt-BR">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Recuperação de senha | PetCare Clínica</title>
    </head>

    <body style="
        margin:0;
        padding:30px 15px;
        background-color:#E3F6F5;
        font-family:Arial, Helvetica, sans-serif;
    ">

        <table
            width="100%"
            cellpadding="0"
            cellspacing="0"
            border="0"
            role="presentation"
            style="background-color:#E3F6F5;"
        >
            <tr>
                <td align="center">

                    <table
                        width="100%"
                        cellpadding="0"
                        cellspacing="0"
                        border="0"
                        role="presentation"
                        style="
                            max-width:520px;
                            background-color:#FFFFFF;
                            border-radius:12px;
                        "
                    >
                        <tr>
                            <td style="padding:35px 30px;">

                                <!-- Logo acima do título -->
                                <div style="
                                    text-align:center;
                                    margin-bottom:22px;
                                ">
                                    <img
                                        src="cid:petcare-logo"
                                        alt="PetCare Clínica"
                                        width="145"
                                        style="
                                            display:block;
                                            width:145px;
                                            max-width:100%;
                                            height:auto;
                                            margin:0 auto;
                                            border:0;
                                            outline:none;
                                            text-decoration:none;
                                        "
                                    >
                                </div>

                                <!-- Título -->
                                <h2 style="
                                    margin:0 0 25px;
                                    color:#263238;
                                    font-size:22px;
                                    font-weight:bold;
                                    text-align:center;
                                ">
                                    Recuperação de senha
                                </h2>

                                <!-- Saudação -->
                                <p style="
                                    margin:0 0 15px;
                                    color:#263238;
                                    font-size:14px;
                                    line-height:1.6;
                                ">
                                    Olá, ' . $nomeHtml . '!
                                </p>

                                <p style="
                                    margin:0 0 15px;
                                    color:#263238;
                                    font-size:14px;
                                    line-height:1.7;
                                ">
                                    Que bom ter você por aqui. Recebemos uma solicitação para redefinir a senha da sua conta no PetCare Clínica.
                                </p>

                                <!-- Instrução em negrito -->
                                <p style="
                                    margin:0 0 12px;
                                    color:#263238;
                                    font-size:14px;
                                    font-weight:bold;
                                    line-height:1.6;
                                ">
                                    Para continuar, utilize o código abaixo:
                                </p>

                                <!-- Código -->
                                <table
                                    width="100%"
                                    cellpadding="0"
                                    cellspacing="0"
                                    border="0"
                                    role="presentation"
                                >
                                    <tr>
                                        <td align="center" style="padding:12px 0 20px;">

                                            <p style="
                                                margin:0;
                                                color:#078C83;
                                                font-size:30px;
                                                font-weight:bold;
                                                letter-spacing:7px;
                                                line-height:1.4;
                                            ">
                                                ' . $codigoHtml . '
                                            </p>

                                        </td>
                                    </tr>
                                </table>

                                <!-- Validade -->
                                <p style="
                                    margin:0 0 15px;
                                    color:#263238;
                                    font-size:13px;
                                    line-height:1.7;
                                ">
                                    Este código é válido por 15 minutos e só pode ser utilizado uma vez.
                                </p>

                                <!-- Separador cinza -->
                                <hr style="
                                    border:0;
                                    border-top:1px solid #D9DEDE;
                                    margin:25px 0 18px;
                                ">

                                <!-- Aviso final em cinza -->
                                <p style="
                                    margin:0;
                                    color:#808B8B;
                                    font-size:12px;
                                    line-height:1.7;
                                ">
                                    Se você não solicitou a redefinição de senha, não se preocupe! Basta ignorar este e-mail. Sua senha atual continuará a mesma.
                                </p>

                            </td>
                        </tr>
                    </table>

                </td>
            </tr>
        </table>

    </body>
    </html>';

    // Versão em texto simples.
    $texto =
        "Recuperação de senha | PetCare Clínica\n\n" .
        "Olá, {$conta['nome']}!\n\n" .
        "Que bom ter você por aqui. Recebemos uma solicitação para redefinir a senha da sua conta no PetCare Clínica.\n\n" .
        "Para continuar, utilize o código abaixo:\n\n" .
        "Código: {$codigo}\n\n" .
        "Este código é válido por 15 minutos e só pode ser utilizado uma vez.\n\n" .
        "Se você não solicitou a redefinição de senha, não se preocupe! Basta ignorar este e-mail. Sua senha atual continuará a mesma.";

    /*
     * Envia o e-mail com a logo incorporada.
     *
     * O identificador petcare-logo precisa corresponder
     * ao CID utilizado no HTML: cid:petcare-logo.
     */
    [$enviado, $mensagemEnvio] = enviarEmailSmtp(
        $conta['email'],
        'Recuperação de senha | PetCare Clínica',
        $html,
        $texto,
        null,
        [
            'petcare-logo' => $logoPetCare
        ]
    );

    // Se o envio falhar, invalida o código recém-criado.
    if (!$enviado) {
        $pdo->prepare(
            'UPDATE tokens_recuperacao
             SET utilizado = 1
             WHERE id_token = :id'
        )->execute([
            ':id' => $idToken
        ]);

        error_log('Falha no envio SMTP: ' . $mensagemEnvio);

        responderJson([
            'status' => 'error',
            'message' => 'Não foi possível enviar o código por e-mail agora. Tente novamente em instantes.'
        ], 502);
    }

    responderJson($respostaNeutra);

} catch (Throwable $erro) {

    if ($pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log(
        'PetCare recup_senha.php: ' . $erro->getMessage()
    );

    responderJson([
        'status' => 'error',
        'message' => 'Não foi possível concluir a solicitação. Tente novamente mais tarde.'
    ], 500);
}
