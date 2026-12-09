
<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

ob_start();

ini_set('display_errors', '0');
ini_set('log_errors', '1');
error_reporting(E_ALL);

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate');

require_once __DIR__ . '/conexao.php';

function responderJson(array $dados, int $codigo = 200): void
{
    if (ob_get_level() > 0) {
        ob_clean();
    }

    http_response_code($codigo);

    echo json_encode(
        $dados,
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    );

    exit;
}

function garantirEstruturaAvisos(PDO $pdo): void
{
    // Compatibilidade com bancos existentes: cria somente o que estiver faltando.
    $colunas = $pdo->query('SHOW COLUMNS FROM avisos')->fetchAll(PDO::FETCH_COLUMN);
    if (!in_array('categoria', $colunas, true)) {
        $pdo->exec("ALTER TABLE avisos ADD COLUMN categoria ENUM('sistema','pet','personalizado') NOT NULL DEFAULT 'sistema'");
    }
    if (!in_array('id_pet', $colunas, true)) {
        $pdo->exec('ALTER TABLE avisos ADD COLUMN id_pet INT NULL DEFAULT NULL');
    }
    $pdo->exec("CREATE TABLE IF NOT EXISTS avisos_destinatarios (
        id_destinatario INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        id_aviso INT NOT NULL,
        tipo_destinatario ENUM('funcionario','cliente') NOT NULL,
        id_usuario INT NOT NULL,
        UNIQUE KEY uq_aviso_destinatario (id_aviso, tipo_destinatario, id_usuario),
        KEY idx_destinatario_usuario (tipo_destinatario, id_usuario),
        CONSTRAINT fk_aviso_destinatario_aviso FOREIGN KEY (id_aviso)
          REFERENCES avisos(id_aviso) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
}

function entradaJson(): array
{
    $conteudo = file_get_contents('php://input');
    $dados = json_decode($conteudo ?: '', true);

    return is_array($dados) ? $dados : [];
}

function obterUsuario(PDO $pdo): array
{
    $idCliente = $_SESSION['cliente_id']
        ?? $_SESSION['id_cliente']
        ?? null;

    $idFuncionario = $_SESSION['funcionario_id']
        ?? $_SESSION['id_funcionario']
        ?? null;

    $tipo = strtolower(trim((string) (
        $_SESSION['tipo_usuario']
        ?? $_SESSION['tipo_conta']
        ?? ''
    )));

    if ($tipo === '' && $idFuncionario) {
        $tipo = 'funcionario';
    } elseif ($tipo === '' && $idCliente) {
        $tipo = 'cliente';
    }

    if ($tipo === 'cliente' && $idCliente) {
        $stmt = $pdo->prepare(
            'SELECT id_cliente, nome
             FROM clientes
             WHERE id_cliente = :id
             LIMIT 1'
        );

        $stmt->execute(['id' => (int) $idCliente]);
        $registro = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$registro) {
            responderJson([
                'status' => 'erro',
                'mensagem' => 'Cliente não encontrado. Entre novamente.'
            ], 401);
        }

        return [
            'id' => (int) $registro['id_cliente'],
            'nome' => $registro['nome'],
            'tipo' => 'cliente',
            'perfil' => 'Cliente'
        ];
    }

    if (
        in_array($tipo, ['funcionario', 'funcionário'], true)
        && $idFuncionario
    ) {
        $stmt = $pdo->prepare(
            'SELECT
                f.id_funcionario,
                f.nome,
                c.nome AS cargo
             FROM funcionarios f
             LEFT JOIN cargos c
                ON c.id_cargo = f.id_cargo
             WHERE f.id_funcionario = :id
             LIMIT 1'
        );

        $stmt->execute(['id' => (int) $idFuncionario]);
        $registro = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$registro) {
            responderJson([
                'status' => 'erro',
                'mensagem' => 'Funcionário não encontrado. Entre novamente.'
            ], 401);
        }

        return [
            'id' => (int) $registro['id_funcionario'],
            'nome' => $registro['nome'],
            'tipo' => 'funcionario',
            'perfil' => $registro['cargo'] ?: 'Funcionário'
        ];
    }

    responderJson([
        'status' => 'erro',
        'mensagem' => 'Faça login para acessar os avisos.'
    ], 401);
}

function listarAvisos(PDO $pdo, array $usuario): array
{
    $tipoUsuario = $usuario['tipo'];
    $idUsuario = (int)$usuario['id'];
    $sql = "
        SELECT a.id_aviso, a.titulo, a.mensagem, a.tipo, a.categoria,
               a.id_pet, a.data_criacao,
               CASE WHEN l.id_aviso_lido IS NULL THEN 0 ELSE 1 END AS lido
        FROM avisos a
        LEFT JOIN avisos_lidos l
          ON l.id_aviso = a.id_aviso
         AND " . ($tipoUsuario === 'cliente' ? "l.id_cliente" : "l.id_funcionario") . " = :id_usuario
        WHERE a.ativo = 1
          AND (a.data_inicio IS NULL OR a.data_inicio <= NOW())
          AND (a.data_fim IS NULL OR a.data_fim >= NOW())
          AND (
            (a.categoria = 'sistema' AND :perfil_sistema = 'funcionario')
            OR
            (a.categoria = 'pet' AND :perfil_pet = 'cliente' AND EXISTS (
                SELECT 1 FROM pets p WHERE p.id_pet = a.id_pet AND p.id_cliente = :id_pet_cliente
            ))
            OR
            (EXISTS (
                SELECT 1 FROM avisos_destinatarios d
                WHERE d.id_aviso = a.id_aviso
                  AND d.tipo_destinatario = :tipo_destinatario
                  AND d.id_usuario = :id_destinatario
            ))
          )
        ORDER BY a.data_criacao DESC
    ";
    $stmt = $pdo->prepare($sql);
    $stmt->execute([
        'id_usuario' => $idUsuario,
        'perfil_sistema' => $tipoUsuario,
        'perfil_pet' => $tipoUsuario,
        'id_pet_cliente' => $idUsuario,
        'tipo_destinatario' => $tipoUsuario,
        'id_destinatario' => $idUsuario
    ]);
    $resultado = [];
    foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $linha) {
        $id = (int)$linha['id_aviso'];
        $chave = 'aviso:' . $id;
        $resultado[] = [
            'id' => $chave, 'chave' => $chave, 'id_aviso' => $id,
            'titulo' => $linha['titulo'], 'mensagem' => $linha['mensagem'],
            'tipo' => $linha['tipo'], 'categoria' => $linha['categoria'],
            'data' => $linha['data_criacao'], 'data_criacao' => $linha['data_criacao'],
            'lido' => (int)$linha['lido']
        ];
    }
    return $resultado;
}

function marcarAviso(PDO $pdo, array $usuario, array $entrada): void
{
    $chave = trim((string) (
        $entrada['chave'] ?? $entrada['id'] ?? ''
    ));

    if (!preg_match('/^(?:aviso:)?(\d+)$/', $chave, $partes)) {
        responderJson([
            'status' => 'erro',
            'mensagem' => 'Identificador do aviso inválido.'
        ], 400);
    }

    $idAviso = (int) $partes[1];

    $verificar = $pdo->prepare(
        'SELECT id_aviso
         FROM avisos
         WHERE id_aviso = :id
         LIMIT 1'
    );

    $verificar->execute(['id' => $idAviso]);

    if (!$verificar->fetchColumn()) {
        responderJson([
            'status' => 'erro',
            'mensagem' => 'Aviso não encontrado.'
        ], 404);
    }

    $lido = filter_var(
        $entrada['lido'] ?? true,
        FILTER_VALIDATE_BOOLEAN
    );

    $colunaUsuario = $usuario['tipo'] === 'cliente'
        ? 'id_cliente'
        : 'id_funcionario';

    if ($lido) {
        $checarLeitura = $pdo->prepare("SELECT id_aviso_lido FROM avisos_lidos WHERE id_aviso = :id_aviso AND {$colunaUsuario} = :id_usuario LIMIT 1");
        $checarLeitura->execute(['id_aviso' => $idAviso, 'id_usuario' => $usuario['id']]);
        if ($checarLeitura->fetchColumn()) {
            $atualizar = $pdo->prepare("UPDATE avisos_lidos SET data_leitura = NOW() WHERE id_aviso = :id_aviso AND {$colunaUsuario} = :id_usuario");
            $atualizar->execute(['id_aviso' => $idAviso, 'id_usuario' => $usuario['id']]);
            responderJson(['status' => 'sucesso', 'mensagem' => 'Aviso marcado como lido.']);
        }
        $sql = "INSERT INTO avisos_lidos (id_aviso, {$colunaUsuario}, data_leitura) VALUES (:id_aviso, :id_usuario, NOW())";
    } else {
        $sql = "
            DELETE FROM avisos_lidos
            WHERE id_aviso = :id_aviso
              AND {$colunaUsuario} = :id_usuario
        ";
    }

    $stmt = $pdo->prepare($sql);
    $stmt->execute([
        'id_aviso' => $idAviso,
        'id_usuario' => $usuario['id']
    ]);

    responderJson([
        'status' => 'sucesso',
        'mensagem' => $lido
            ? 'Aviso marcado como lido.'
            : 'Aviso marcado como não lido.'
    ]);
}

function criarAviso(PDO $pdo, array $usuario, array $entrada): void
{
    if ($usuario['tipo'] !== 'funcionario') {
        responderJson(['status'=>'erro','mensagem'=>'Somente funcionários podem criar avisos.'], 403);
    }
    $titulo = trim((string)($entrada['titulo'] ?? ''));
    $mensagem = trim((string)($entrada['mensagem'] ?? ''));
    $tipo = strtolower(trim((string)($entrada['tipo'] ?? 'informativo')));
    $categoria = strtolower(trim((string)($entrada['categoria'] ?? 'personalizado')));
    $destino = strtolower(trim((string)($entrada['destino'] ?? 'funcionarios')));
    $idDestino = filter_var($entrada['id_destino'] ?? null, FILTER_VALIDATE_INT);
    $idPet = filter_var($entrada['id_pet'] ?? null, FILTER_VALIDATE_INT);

    if ($titulo === '' || $mensagem === '') responderJson(['status'=>'erro','mensagem'=>'Preencha o título e a mensagem.'], 400);
    if (mb_strlen($titulo, 'UTF-8') > 150) responderJson(['status'=>'erro','mensagem'=>'O título deve ter até 150 caracteres.'], 400);
    if (!in_array($tipo, ['informativo','importante','urgente'], true)) responderJson(['status'=>'erro','mensagem'=>'Tipo de aviso inválido.'], 400);
    if (!in_array($categoria, ['sistema','pet','personalizado'], true)) responderJson(['status'=>'erro','mensagem'=>'Categoria de aviso inválida.'], 400);

    $pdo->beginTransaction();
    try {
        $destinatarios = [];
        if ($categoria === 'sistema') {
            // Avisos operacionais, como estoque, são sempre exclusivos de funcionários.
            $destinatarios = $pdo->query('SELECT id_funcionario AS id, "funcionario" AS tipo FROM funcionarios WHERE ativo = 1')->fetchAll(PDO::FETCH_ASSOC);
        } elseif ($categoria === 'pet') {
            if (!$idPet || $idPet < 1) throw new InvalidArgumentException('Selecione o pet relacionado ao aviso.');
            $petStmt = $pdo->prepare('SELECT id_pet, id_cliente FROM pets WHERE id_pet = :id');
            $petStmt->execute(['id'=>$idPet]);
            $pet = $petStmt->fetch(PDO::FETCH_ASSOC);
            if (!$pet) throw new InvalidArgumentException('O pet selecionado não foi encontrado.');
            $destinatarios[] = ['id'=>(int)$pet['id_cliente'], 'tipo'=>'cliente'];
        } else {
            switch ($destino) {
                case 'funcionarios':
                    $destinatarios = $pdo->query('SELECT id_funcionario AS id, "funcionario" AS tipo FROM funcionarios WHERE ativo = 1')->fetchAll(PDO::FETCH_ASSOC);
                    break;
                case 'clientes':
                    $destinatarios = $pdo->query('SELECT id_cliente AS id, "cliente" AS tipo FROM clientes')->fetchAll(PDO::FETCH_ASSOC);
                    break;
                case 'todos':
                    $destinatarios = array_merge(
                        $pdo->query('SELECT id_funcionario AS id, "funcionario" AS tipo FROM funcionarios WHERE ativo = 1')->fetchAll(PDO::FETCH_ASSOC),
                        $pdo->query('SELECT id_cliente AS id, "cliente" AS tipo FROM clientes')->fetchAll(PDO::FETCH_ASSOC)
                    );
                    break;
                case 'funcionario_especifico':
                    $q = $pdo->prepare('SELECT id_funcionario AS id, "funcionario" AS tipo FROM funcionarios WHERE id_funcionario = :id AND ativo = 1');
                    $q->execute(['id'=>$idDestino ?: 0]); $destinatarios = $q->fetchAll(PDO::FETCH_ASSOC);
                    break;
                case 'cliente_especifico':
                    $q = $pdo->prepare('SELECT id_cliente AS id, "cliente" AS tipo FROM clientes WHERE id_cliente = :id');
                    $q->execute(['id'=>$idDestino ?: 0]); $destinatarios = $q->fetchAll(PDO::FETCH_ASSOC);
                    break;
                default: throw new InvalidArgumentException('Selecione um destinatário válido.');
            }
            if (!$destinatarios) throw new InvalidArgumentException('Não foi possível encontrar o destinatário selecionado.');
        }

        $stmt = $pdo->prepare('INSERT INTO avisos (titulo,mensagem,tipo,id_funcionario_criador,data_inicio,ativo,categoria,id_pet) VALUES (:titulo,:mensagem,:tipo,:criador,NOW(),1,:categoria,:id_pet)');
        $stmt->execute([
            'titulo'=>$titulo, 'mensagem'=>$mensagem, 'tipo'=>ucfirst($tipo),
            'criador'=>$usuario['id'], 'categoria'=>$categoria,
            'id_pet'=>$categoria === 'pet' ? $idPet : null
        ]);
        $idAviso = (int)$pdo->lastInsertId();
        $ins = $pdo->prepare('INSERT IGNORE INTO avisos_destinatarios (id_aviso,tipo_destinatario,id_usuario) VALUES (:aviso,:tipo,:usuario)');
        foreach ($destinatarios as $d) {
            $ins->execute(['aviso'=>$idAviso, 'tipo'=>$d['tipo'], 'usuario'=>(int)$d['id']]);
        }
        $pdo->commit();
        responderJson(['status'=>'sucesso','mensagem'=>'Aviso publicado com sucesso.','id'=>$idAviso], 201);
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) $pdo->rollBack();
        if ($e instanceof InvalidArgumentException) responderJson(['status'=>'erro','mensagem'=>$e->getMessage()], 400);
        throw $e;
    }
}

try {
    if (!isset($pdo) || !($pdo instanceof PDO)) {
        throw new RuntimeException(
            'A conexão não disponibilizou a variável $pdo.'
        );
    }

    $pdo->setAttribute(
        PDO::ATTR_ERRMODE,
        PDO::ERRMODE_EXCEPTION
    );

    garantirEstruturaAvisos($pdo);
    $usuario = obterUsuario($pdo);
    $metodo = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');

    if ($metodo === 'GET') {
        $opcoes = ['funcionarios'=>[], 'clientes'=>[], 'pets'=>[]];
        if ($usuario['tipo'] === 'funcionario') {
            $opcoes['funcionarios'] = $pdo->query('SELECT id_funcionario AS id, nome FROM funcionarios WHERE ativo = 1 ORDER BY nome')->fetchAll(PDO::FETCH_ASSOC);
            $opcoes['clientes'] = $pdo->query('SELECT id_cliente AS id, nome FROM clientes ORDER BY nome')->fetchAll(PDO::FETCH_ASSOC);
            $opcoes['pets'] = $pdo->query('SELECT p.id_pet AS id, p.nome, c.nome AS tutor FROM pets p JOIN clientes c ON c.id_cliente=p.id_cliente ORDER BY p.nome')->fetchAll(PDO::FETCH_ASSOC);
        }
        responderJson([
            'status' => 'sucesso',
            'usuario' => $usuario,
            'avisos' => listarAvisos($pdo, $usuario),
            'opcoes' => $opcoes
        ]);
    }

    if ($metodo === 'POST') {
        $entrada = entradaJson();
        $acao = trim((string) ($entrada['acao'] ?? ''));

        if ($acao === 'marcar_lido') {
            marcarAviso($pdo, $usuario, $entrada);
        }

        if ($acao === 'criar_aviso') {
            criarAviso($pdo, $usuario, $entrada);
        }

        responderJson([
            'status' => 'erro',
            'mensagem' => 'Ação não reconhecida.'
        ], 400);
    }

    responderJson([
        'status' => 'erro',
        'mensagem' => 'Método não permitido.'
    ], 405);

} catch (Throwable $erro) {
    error_log(
        '[PetCare avisos_api.php] ' . $erro->getMessage()
    );

    responderJson([
        'status' => 'erro',
        'mensagem' => 'Erro ao processar avisos. Confira a estrutura das tabelas e os logs do PHP.'
    ], 500);
}
