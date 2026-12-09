
<?php
/**
 * Envio SMTP sem dependências externas.
 * Suporta texto, HTML e imagens incorporadas (CID).
 *
 * Uso normal:
 * enviarEmailSmtp($para, $assunto, $html, $texto, $replyTo);
 *
 * Uso com imagem incorporada:
 * enviarEmailSmtp(
 *     $para,
 *     $assunto,
 *     $html,
 *     $texto,
 *     null,
 *     ['petcare-logo' => '/caminho/imagens/logo.navbar.png']
 * );
 */

require_once __DIR__ . '/config_email.php';

function smtp_ler($socket): string
{
    $resposta = '';

    do {
        $linha = fgets($socket, 515);

        if ($linha === false) {
            $meta = stream_get_meta_data($socket);

            throw new RuntimeException(
                !empty($meta['timed_out'])
                    ? 'Tempo esgotado aguardando resposta do servidor SMTP.'
                    : 'Conexão SMTP encerrada inesperadamente.'
            );
        }

        $resposta .= $linha;

    } while (isset($linha[3]) && $linha[3] === '-');

    return $resposta;
}

function smtp_esperar($socket, array $codigos): string
{
    $resposta = smtp_ler($socket);
    $codigo = (int) substr($resposta, 0, 3);

    if (!in_array($codigo, $codigos, true)) {
        throw new RuntimeException(
            'Resposta SMTP inesperada: ' . trim($resposta)
        );
    }

    return $resposta;
}

function smtp_comando($socket, string $comando, array $codigos): string
{
    if (@fwrite($socket, $comando . "\r\n") === false) {
        throw new RuntimeException(
            'Falha ao enviar comando ao servidor SMTP.'
        );
    }

    return smtp_esperar($socket, $codigos);
}

function smtp_limpar_cabecalho(string $valor): string
{
    return trim(
        (string) preg_replace('/[\r\n\0]+/', ' ', $valor)
    );
}

function smtp_codificar_cabecalho(string $valor): string
{
    $valor = smtp_limpar_cabecalho($valor);

    if (
        $valor === '' ||
        preg_match('/^[\x20-\x7E]+$/', $valor) === 1
    ) {
        return $valor;
    }

    if (function_exists('mb_encode_mimeheader')) {
        return mb_encode_mimeheader(
            $valor,
            'UTF-8',
            'B',
            "\r\n"
        );
    }

    return '=?UTF-8?B?' . base64_encode($valor) . '?=';
}

function smtp_corpo_base64(string $conteudo): string
{
    return chunk_split(
        base64_encode($conteudo),
        76,
        "\r\n"
    );
}

/**
 * Identifica o tipo MIME de uma imagem.
 */
function smtp_tipo_imagem(string $caminho): string
{
    if (!is_file($caminho) || !is_readable($caminho)) {
        throw new RuntimeException(
            'Imagem inline não encontrada ou sem permissão de leitura: ' . $caminho
        );
    }

    if (function_exists('finfo_open')) {
        $finfo = finfo_open(FILEINFO_MIME_TYPE);

        if ($finfo) {
            $tipo = finfo_file($finfo, $caminho);
            finfo_close($finfo);

            if (is_string($tipo) && strpos($tipo, 'image/') === 0) {
                return $tipo;
            }
        }
    }

    $informacoes = @getimagesize($caminho);

    if (
        is_array($informacoes) &&
        isset($informacoes['mime']) &&
        strpos($informacoes['mime'], 'image/') === 0
    ) {
        return $informacoes['mime'];
    }

    throw new RuntimeException(
        'Não foi possível identificar o formato da imagem inline.'
    );
}

/**
 * Monta a mensagem MIME.
 *
 * Quando existem imagens inline:
 * multipart/related
 *   ├── multipart/alternative
 *   │   ├── texto
 *   │   └── HTML
 *   └── imagem incorporada
 *
 * @param array<string,string> $imagensInline
 */
function smtp_montar_mensagem(
    string $destinatario,
    string $assunto,
    string $html,
    string $texto,
    ?string $replyTo,
    array $imagensInline = []
): string {

    $dominio = substr(
        strrchr(SMTP_FROM_EMAIL, '@') ?: '@localhost',
        1
    );

    $limiteAlternativo = 'pc_alt_' . bin2hex(random_bytes(12));
    $limiteRelacionado = 'pc_rel_' . bin2hex(random_bytes(12));

    $nomeRemetente = smtp_codificar_cabecalho(
        SMTP_FROM_NAME
    );

    if (preg_match('/^[\x20-\x7E]+$/', $nomeRemetente) === 1) {
        $nomeRemetente = '"' .
            str_replace(
                ['\\', '"'],
                ['\\\\', '\\"'],
                $nomeRemetente
            ) .
            '"';
    }

    $cabecalhos = [
        'Date: ' . date('r'),
        'From: ' . $nomeRemetente .
            ' <' . smtp_limpar_cabecalho(SMTP_FROM_EMAIL) . '>',
        'To: <' . smtp_limpar_cabecalho($destinatario) . '>',
        'Subject: ' . smtp_codificar_cabecalho($assunto),
        'Message-ID: <' .
            bin2hex(random_bytes(12)) .
            '@' . $dominio . '>',
        'MIME-Version: 1.0',
    ];

    if (
        $replyTo !== null &&
        filter_var($replyTo, FILTER_VALIDATE_EMAIL)
    ) {
        $cabecalhos[] = 'Reply-To: <' .
            smtp_limpar_cabecalho($replyTo) . '>';
    }

    /*
     * Primeira parte: texto simples.
     */
    $corpoAlternativo =
        '--' . $limiteAlternativo . "\r\n" .
        "Content-Type: text/plain; charset=UTF-8\r\n" .
        "Content-Transfer-Encoding: base64\r\n\r\n" .
        smtp_corpo_base64($texto);

    /*
     * Segunda parte: HTML.
     */
    $corpoAlternativo .=
        '--' . $limiteAlternativo . "\r\n" .
        "Content-Type: text/html; charset=UTF-8\r\n" .
        "Content-Transfer-Encoding: base64\r\n\r\n" .
        smtp_corpo_base64($html);

    $corpoAlternativo .=
        '--' . $limiteAlternativo . "--\r\n";

    /*
     * Sem imagens: mantém o envio tradicional.
     */
    if (empty($imagensInline)) {

        $cabecalhos[] =
            'Content-Type: multipart/alternative; boundary="' .
            $limiteAlternativo . '"';

        $corpo = $corpoAlternativo;

    } else {

        /*
         * Com imagens: usa multipart/related.
         * Isso permite que o HTML encontre a imagem pelo CID.
         */
        $cabecalhos[] =
            'Content-Type: multipart/related; boundary="' .
            $limiteRelacionado . '"; type="multipart/alternative"';

        $corpo =
            '--' . $limiteRelacionado . "\r\n" .
            'Content-Type: multipart/alternative; boundary="' .
            $limiteAlternativo . '"' . "\r\n\r\n" .
            $corpoAlternativo;

        /*
         * Adiciona cada imagem incorporada.
         *
         * Exemplo:
         * ['petcare-logo' => '/imagens/logo.navbar.png']
         *
         * No HTML:
         * <img src="cid:petcare-logo">
         */
        foreach ($imagensInline as $cid => $caminho) {

            $cid = (string) $cid;
            $caminho = (string) $caminho;

            if (
                !preg_match('/^[a-zA-Z0-9._-]+$/', $cid)
            ) {
                throw new RuntimeException(
                    'Identificador CID inválido.'
                );
            }

            $tipoImagem = smtp_tipo_imagem($caminho);

            $conteudoImagem = @file_get_contents($caminho);

            if ($conteudoImagem === false) {
                throw new RuntimeException(
                    'Não foi possível ler a imagem inline.'
                );
            }

            $nomeArquivo = basename($caminho);

            $nomeArquivo = preg_replace(
                '/[^a-zA-Z0-9._-]/',
                '_',
                $nomeArquivo
            );

            $corpo .=
                '--' . $limiteRelacionado . "\r\n" .
                'Content-Type: ' . $tipoImagem .
                    '; name="' . $nomeArquivo . '"' . "\r\n" .
                "Content-Transfer-Encoding: base64\r\n" .
                'Content-ID: <' . $cid . ">\r\n" .
                'Content-Disposition: inline; filename="' .
                    $nomeArquivo . '"' . "\r\n\r\n" .
                smtp_corpo_base64($conteudoImagem);
        }

        $corpo .=
            '--' . $limiteRelacionado . "--\r\n";
    }

    $mensagem =
        implode("\r\n", $cabecalhos) .
        "\r\n\r\n" .
        $corpo;

    // Dot-stuffing (RFC 5321).
    return (string) preg_replace(
        '/^\./m',
        '..',
        $mensagem
    );
}

/**
 * Envia e-mail via SMTP.
 *
 * @param array<string,string> $imagensInline
 * @return array{0: bool, 1: string}
 */
function enviarEmailSmtp(
    string $destinatario,
    string $assunto,
    string $html,
    string $texto = '',
    ?string $replyTo = null,
    array $imagensInline = []
): array {

    $mensagemPadrao =
        'Não foi possível enviar o e-mail agora. Tente novamente em instantes.';

    $socket = null;

    try {

        $destinatario = trim($destinatario);

        if (!filter_var($destinatario, FILTER_VALIDATE_EMAIL)) {
            return [
                false,
                'O endereço de e-mail informado é inválido.'
            ];
        }

        if (
            SMTP_HOST === '' ||
            SMTP_FROM_EMAIL === '' ||
            !filter_var(SMTP_FROM_EMAIL, FILTER_VALIDATE_EMAIL)
        ) {
            error_log(
                'PetCare SMTP: host ou remetente não configurado.'
            );

            return [
                false,
                'O serviço de e-mail não está configurado corretamente.'
            ];
        }

        $criptografia = SMTP_ENCRYPTION;

        if (!in_array(
            $criptografia,
            ['tls', 'ssl', 'none'],
            true
        )) {
            error_log(
                'PetCare SMTP: SMTP_ENCRYPTION inválido.'
            );

            return [
                false,
                'O serviço de e-mail não está configurado corretamente.'
            ];
        }

        if (
            $criptografia !== 'none' &&
            !extension_loaded('openssl')
        ) {
            error_log(
                'PetCare SMTP: extensão OpenSSL não habilitada.'
            );

            return [
                false,
                'O serviço de e-mail não está disponível neste servidor.'
            ];
        }

        if ($texto === '') {
            $texto = trim(
                html_entity_decode(
                    strip_tags($html),
                    ENT_QUOTES,
                    'UTF-8'
                )
            );
        }

        /*
         * Monta o e-mail incluindo as imagens inline.
         */
        $dados = smtp_montar_mensagem(
            $destinatario,
            $assunto,
            $html,
            $texto,
            $replyTo,
            $imagensInline
        );

        $contexto = stream_context_create([
            'ssl' => [
                'verify_peer' => true,
                'verify_peer_name' => true,
                'peer_name' => SMTP_HOST,
                'SNI_enabled' => true,
            ],
        ]);

        $prefixo = $criptografia === 'ssl'
            ? 'ssl://'
            : 'tcp://';

        $socket = @stream_socket_client(
            $prefixo . SMTP_HOST . ':' . SMTP_PORT,
            $codigoErro,
            $textoErro,
            15,
            STREAM_CLIENT_CONNECT,
            $contexto
        );

        if (!$socket) {
            throw new RuntimeException(
                'Não foi possível conectar ao servidor SMTP: ' .
                $codigoErro . ' ' . $textoErro
            );
        }

        stream_set_timeout($socket, 20);

        $hostLocal = preg_replace(
            '/[^a-zA-Z0-9.\-]/',
            '',
            (string) ($_SERVER['SERVER_NAME'] ?? '')
        ) ?: 'localhost';

        smtp_esperar($socket, [220]);

        smtp_comando(
            $socket,
            'EHLO ' . $hostLocal,
            [250]
        );

        if ($criptografia === 'tls') {

            smtp_comando(
                $socket,
                'STARTTLS',
                [220]
            );

            $metodos = STREAM_CRYPTO_METHOD_TLSv1_2_CLIENT;

            if (defined('STREAM_CRYPTO_METHOD_TLSv1_3_CLIENT')) {
                $metodos |= STREAM_CRYPTO_METHOD_TLSv1_3_CLIENT;
            }

            if (!@stream_socket_enable_crypto(
                $socket,
                true,
                $metodos
            )) {
                throw new RuntimeException(
                    'Não foi possível iniciar a conexão TLS.'
                );
            }

            smtp_comando(
                $socket,
                'EHLO ' . $hostLocal,
                [250]
            );
        }

        if (SMTP_USERNAME !== '') {

            smtp_comando(
                $socket,
                'AUTH LOGIN',
                [334]
            );

            smtp_comando(
                $socket,
                base64_encode(SMTP_USERNAME),
                [334]
            );

            smtp_comando(
                $socket,
                base64_encode(
                    str_replace(' ', '', SMTP_PASSWORD)
                ),
                [235]
            );
        }

        smtp_comando(
            $socket,
            'MAIL FROM:<' .
                smtp_limpar_cabecalho(SMTP_FROM_EMAIL) . '>',
            [250]
        );

        smtp_comando(
            $socket,
            'RCPT TO:<' .
                smtp_limpar_cabecalho($destinatario) . '>',
            [250, 251]
        );

        smtp_comando(
            $socket,
            'DATA',
            [354]
        );

        if (@fwrite(
            $socket,
            $dados . "\r\n.\r\n"
        ) === false) {
            throw new RuntimeException(
                'Falha ao transmitir o conteúdo da mensagem.'
            );
        }

        smtp_esperar($socket, [250]);

        try {
            smtp_comando(
                $socket,
                'QUIT',
                [221]
            );
        } catch (Throwable $ignorado) {
            // O servidor já aceitou a mensagem.
        }

        return [
            true,
            'E-mail enviado.'
        ];

    } catch (Throwable $erro) {

        error_log(
            'PetCare SMTP: ' . $erro->getMessage()
        );

        return [
            false,
            $mensagemPadrao
        ];

    } finally {

        if (is_resource($socket)) {
            @fclose($socket);
        }
    }
}
