<?php
/**
 * Helpers do PetCare.
 * Compatível com as tabelas separadas clientes e funcionarios.
 */

function responderJson(array $dados, int $statusHttp = 200): void
{
    http_response_code($statusHttp);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');

    echo json_encode(
        $dados,
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    );
    exit;
}

function textoSeguro($valor): string
{
    return htmlspecialchars((string) $valor, ENT_QUOTES, 'UTF-8');
}

function petcareLower($valor): string
{
    $texto = (string) $valor;

    return function_exists('mb_strtolower')
        ? mb_strtolower($texto, 'UTF-8')
        : strtolower($texto);
}

function petcareLength($valor): int
{
    $texto = (string) $valor;

    return function_exists('mb_strlen')
        ? mb_strlen($texto, 'UTF-8')
        : strlen($texto);
}

function petcareSubstr(
    $valor,
    int $inicio,
    ?int $comprimento = null
): string {
    $texto = (string) $valor;

    if (function_exists('mb_substr')) {
        return $comprimento === null
            ? mb_substr($texto, $inicio, null, 'UTF-8')
            : mb_substr($texto, $inicio, $comprimento, 'UTF-8');
    }

    return $comprimento === null
        ? substr($texto, $inicio)
        : substr($texto, $inicio, $comprimento);
}

function normalizarCargo($cargo): string
{
    $texto = petcareLower(trim((string) $cargo));

    return strtr($texto, [
        'á' => 'a',
        'à' => 'a',
        'ã' => 'a',
        'â' => 'a',
        'é' => 'e',
        'ê' => 'e',
        'í' => 'i',
        'ó' => 'o',
        'ô' => 'o',
        'õ' => 'o',
        'ú' => 'u',
        'ü' => 'u',
        'ç' => 'c'
    ]);
}

function cargoEhCliente($cargo): bool
{
    return normalizarCargo($cargo) === 'cliente';
}

function cargoEhFuncionario($cargo): bool
{
    return !cargoEhCliente($cargo)
        && trim((string) $cargo) !== '';
}

/**
 * Resolve o tipo de conta ativo ('cliente', 'funcionario' ou '')
 * respeitando primeiro o tipo explícito na sessão e só depois os IDs.
 */
if (!function_exists('petcareResolverTipoConta')) {
    function petcareResolverTipoConta(?string $tipoForcado = null): string
    {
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

        $tipoBruto = petcareLower(trim((string) (
            $tipoForcado
            ?? $_SESSION['tipo_usuario']
            ?? $_SESSION['tipo_conta']
            ?? $_SESSION['perfil']
            ?? ''
        )));

        if (in_array($tipoBruto, ['funcionario', 'funcionário', 'employee', 'staff'], true)) {
            return 'funcionario';
        }

        if ($tipoBruto === 'cliente') {
            return 'cliente';
        }

        if ($idFuncionario > 0 && $idCliente <= 0) {
            return 'funcionario';
        }

        if ($idCliente > 0 && $idFuncionario <= 0) {
            return 'cliente';
        }

        if (!empty($_SESSION['cargo'])) {
            return cargoEhCliente($_SESSION['cargo'])
                ? 'cliente'
                : 'funcionario';
        }

        if ($idCliente > 0) {
            return 'cliente';
        }

        if ($idFuncionario > 0) {
            return 'funcionario';
        }

        return '';
    }
}

/**
 * Identifica o usuário autenticado pela sessão.
 */
function exigirUsuarioLogado(PDO $pdo): array
{
    if (session_status() === PHP_SESSION_NONE) {
        session_start();
    }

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

    $idGenerico = (int) ($_SESSION['id_usuario'] ?? 0);

    $tipo = petcareResolverTipoConta();

    if (
        $tipo === 'cliente'
        && ($idCliente > 0 || $idGenerico > 0)
    ) {
        $id = $idCliente ?: $idGenerico;

        $sql = "
            SELECT
                id_cliente AS id,
                nome,
                email,
                telefone,
                cpf,
                data_nascimento,
                foto,
                NULL AS especialidade,
                NULL AS crmv,
                NULL AS unidade,
                'Cliente' AS cargo
            FROM clientes
            WHERE id_cliente = :id
            LIMIT 1
        ";
    } elseif (
        $tipo === 'funcionario'
        && ($idFuncionario > 0 || $idGenerico > 0)
    ) {
        $id = $idFuncionario ?: $idGenerico;

        $sql = "
            SELECT
                f.id_funcionario AS id,
                f.nome,
                f.email,
                f.telefone,
                f.cpf,
                f.data_nascimento,
                f.foto,
                f.especialidade,
                f.crmv,
                f.unidade,
                c.nome AS cargo
            FROM funcionarios f
            JOIN cargos c ON c.id_cargo = f.id_cargo
            WHERE f.id_funcionario = :id
              AND f.ativo = 1
            LIMIT 1
        ";
    } elseif ($idGenerico > 0) {
        // Quando existe apenas id_usuario, tenta localizar o cliente.
        $sql = "
            SELECT
                id_cliente AS id,
                nome,
                email,
                telefone,
                cpf,
                data_nascimento,
                foto,
                NULL AS especialidade,
                NULL AS crmv,
                NULL AS unidade,
                'Cliente' AS cargo
            FROM clientes
            WHERE id_cliente = :id
            LIMIT 1
        ";

        $tipo = 'cliente';
        $id = $idGenerico;

        $consulta = $pdo->prepare($sql);
        $consulta->execute([':id' => $id]);
        $usuario = $consulta->fetch(PDO::FETCH_ASSOC);

        // Se não for cliente, tenta localizar um funcionário.
        if (!$usuario) {
            $sql = "
                SELECT
                    f.id_funcionario AS id,
                    f.nome,
                    f.email,
                    f.telefone,
                    f.cpf,
                    f.data_nascimento,
                    f.foto,
                    f.especialidade,
                    f.crmv,
                    f.unidade,
                    c.nome AS cargo
                FROM funcionarios f
                JOIN cargos c ON c.id_cargo = f.id_cargo
                WHERE f.id_funcionario = :id
                  AND f.ativo = 1
                LIMIT 1
            ";

            $consulta = $pdo->prepare($sql);
            $consulta->execute([':id' => $id]);
            $usuario = $consulta->fetch(PDO::FETCH_ASSOC);
            $tipo = 'funcionario';
        }

        if (!$usuario) {
            responderJson([
                'status' => 'error',
                'message' => 'Usuário não encontrado. Entre novamente.'
            ], 401);
        }

        $usuario['tipo'] = $tipo;

        $_SESSION['tipo_usuario'] = $tipo;
        $_SESSION['id_usuario'] = (int) $usuario['id'];
        $_SESSION[
            $tipo === 'cliente' ? 'id_cliente' : 'id_funcionario'
        ] = (int) $usuario['id'];
        $_SESSION['nome'] = $usuario['nome'];
        $_SESSION['cargo'] = $usuario['cargo'];

        return $usuario;
    } else {
        responderJson([
            'status' => 'error',
            'message' => 'Sua sessão expirou. Entre novamente no sistema.'
        ], 401);
    }

    $consulta = $pdo->prepare($sql);
    $consulta->execute([':id' => $id]);
    $usuario = $consulta->fetch(PDO::FETCH_ASSOC);

    if (!$usuario) {
        session_destroy();

        responderJson([
            'status' => 'error',
            'message' => 'Usuário não encontrado. Entre novamente.'
        ], 401);
    }

    $usuario['tipo'] = $tipo;

    $_SESSION['tipo_usuario'] = $tipo;
    $_SESSION['id_usuario'] = (int) $usuario['id'];
    $_SESSION[
        $tipo === 'cliente' ? 'id_cliente' : 'id_funcionario'
    ] = (int) $usuario['id'];
    $_SESSION['nome'] = $usuario['nome'];
    $_SESSION['cargo'] = $usuario['cargo'];

    return $usuario;
}


/**
 * Retorna o caminho da foto de perfil da conta autenticada.
 * O banco guarda o caminho, mas a URL é normalizada para funcionar
 * tanto nas páginas de /html quanto nas páginas de /php.
 */
if (!function_exists('petcareFotoPerfil')) {
    function petcareFotoPerfil(PDO $pdo, ?string $tipoForcado = null): string
    {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }

        $idCliente = (int) ($_SESSION['id_cliente'] ?? $_SESSION['cliente_id'] ?? 0);
        $idFuncionario = (int) ($_SESSION['id_funcionario'] ?? $_SESSION['funcionario_id'] ?? 0);
        $tipo = petcareResolverTipoConta($tipoForcado);

        try {
            if ($tipo === 'funcionario' && $idFuncionario > 0) {
                $stmt = $pdo->prepare('SELECT foto FROM funcionarios WHERE id_funcionario = :id LIMIT 1');
                $stmt->execute(['id' => $idFuncionario]);
            } elseif ($tipo === 'cliente' && $idCliente > 0) {
                $stmt = $pdo->prepare('SELECT foto FROM clientes WHERE id_cliente = :id LIMIT 1');
                $stmt->execute(['id' => $idCliente]);
            } elseif ($idFuncionario > 0 && $idCliente <= 0) {
                $stmt = $pdo->prepare('SELECT foto FROM funcionarios WHERE id_funcionario = :id LIMIT 1');
                $stmt->execute(['id' => $idFuncionario]);
            } elseif ($idCliente > 0 && $idFuncionario <= 0) {
                $stmt = $pdo->prepare('SELECT foto FROM clientes WHERE id_cliente = :id LIMIT 1');
                $stmt->execute(['id' => $idCliente]);
            } else {
                return '../imagens/icon_perfil.png';
            }

            $caminho = trim((string) ($stmt->fetchColumn() ?: ''));
            if ($caminho === '') {
                return '../imagens/icon_perfil.png';
            }

            // O banco pode conter caminhos relativos antigos; usamos apenas
            // o nome do arquivo e construímos a URL conhecida da pasta de perfis.
            $arquivo = basename(str_replace('\\', '/', $caminho));
            if ($arquivo === '' || $arquivo === '.' || $arquivo === '..') {
                return '../imagens/icon_perfil.png';
            }

            $arquivoFisico = __DIR__ . '/../imagens/perfis/' . $arquivo;
            if (!is_file($arquivoFisico)) {
                return '../imagens/icon_perfil.png';
            }

            // O timestamp evita que o navegador mantenha a foto anterior em cache.
            return '../imagens/perfis/' . rawurlencode($arquivo) . '?v=' . (string) filemtime($arquivoFisico);
        } catch (Throwable $e) {
            error_log('Erro ao carregar foto de perfil: ' . $e->getMessage());
            return '../imagens/icon_perfil.png';
        }
    }
}