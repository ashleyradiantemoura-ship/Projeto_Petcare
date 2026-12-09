<?php
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}
require_once __DIR__ . '/../php/conexao.php';
if (!isset($pdo) || !($pdo instanceof PDO)) {
    http_response_code(500);
    exit('Conexão PDO indisponível. Verifique php/conexao.php.');
}
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

$idClienteSessao = (int) ($_SESSION['id_cliente'] ?? $_SESSION['cliente_id'] ?? 0);
$idFuncionarioSessao = (int) ($_SESSION['funcionario_id'] ?? $_SESSION['id_funcionario'] ?? 0);
$tipoSessao = strtolower(trim((string) ($_SESSION['tipo_usuario'] ?? $_SESSION['tipo_conta'] ?? $_SESSION['tipo'] ?? '')));

$ehFuncionario = $idFuncionarioSessao > 0 || in_array($tipoSessao, ['funcionario', 'funcionário', 'administrador', 'admin'], true);
$ehCliente = !$ehFuncionario && $idClienteSessao > 0;

if (!$ehCliente && !$ehFuncionario) {
    header('Location: login.html');
    exit;
}

$nome = (string) ($_SESSION['nome_cliente'] ?? $_SESSION['cliente_nome'] ?? $_SESSION['funcionario_nome'] ?? $_SESSION['nome'] ?? 'Usuário');
$cargo = $ehCliente ? 'Cliente' : (string) ($_SESSION['funcionario_cargo'] ?? $_SESSION['cargo'] ?? 'Funcionário');
$paginaInicial = $ehCliente ? 'dashboard_cliente.php' : 'dashboard_funcionario.php';
$paginaPets = $ehCliente ? 'meus_pets.php' : 'pets.php';
$paginaAgenda = $ehCliente ? 'agendamento_cliente.php' : 'agenda_funcionario.php';

function h($v): string
{
    return htmlspecialchars((string) ($v ?? ''), ENT_QUOTES, 'UTF-8');
}

function resolverFotoNavbarProntuario(?string $caminho): string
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

$fotoPerfilSessao = (string) ($_SESSION['foto_perfil'] ?? '');

try {
    if ($ehFuncionario && $idFuncionarioSessao > 0) {
        $temColunaFoto = (bool) $pdo
            ->query("SHOW COLUMNS FROM funcionarios LIKE 'foto'")
            ->fetch();

        if ($temColunaFoto) {
            $stmtFoto = $pdo->prepare('SELECT foto FROM funcionarios WHERE id_funcionario = :id LIMIT 1');
            $stmtFoto->execute([':id' => $idFuncionarioSessao]);
            $fotoBanco = $stmtFoto->fetchColumn();
            if (!empty($fotoBanco)) {
                $fotoPerfilSessao = (string) $fotoBanco;
                $_SESSION['foto_perfil'] = $fotoPerfilSessao;
            }
        }
    } elseif ($ehCliente && $idClienteSessao > 0) {
        $temColunaFoto = (bool) $pdo
            ->query("SHOW COLUMNS FROM clientes LIKE 'foto'")
            ->fetch();

        if ($temColunaFoto) {
            $stmtFoto = $pdo->prepare('SELECT foto FROM clientes WHERE id_cliente = :id LIMIT 1');
            $stmtFoto->execute([':id' => $idClienteSessao]);
            $fotoBanco = $stmtFoto->fetchColumn();
            if (!empty($fotoBanco)) {
                $fotoPerfilSessao = (string) $fotoBanco;
                $_SESSION['foto_perfil'] = $fotoPerfilSessao;
            }
        }
    }
} catch (Throwable $e) {
    // Mantém a foto da sessão ou o ícone padrão.
}

$fotoPerfilNavbar = resolverFotoNavbarProntuario($fotoPerfilSessao);
$temFotoPersonalizada = ($fotoPerfilNavbar !== '../imagens/icon_perfil.png');

function campo(array $r, array $nomes, $padrao = '')
{
    foreach ($nomes as $n) {
        if (isset($r[$n]) && $r[$n] !== '') {
            return $r[$n];
        }
    }
    return $padrao;
}

function dataBr($d): string
{
    if (!$d) {
        return 'Não informado';
    }
    try {
        return (new DateTimeImmutable((string) $d))->format('d/m/Y');
    } catch (Throwable $e) {
        return 'Não informado';
    }
}

function dataHoraBr($d): string
{
    if (!$d) {
        return 'Não informado';
    }
    try {
        return (new DateTimeImmutable((string) $d))->format('d/m/Y | H:i');
    } catch (Throwable $e) {
        return 'Não informado';
    }
}

function dia($d): string
{
    if (!$d) {
        return '';
    }
    try {
        return (new DateTimeImmutable((string) $d))->format('Y-m-d');
    } catch (Throwable $e) {
        return '';
    }
}

function hora($d): string
{
    if (!$d) {
        return '';
    }
    try {
        return (new DateTimeImmutable((string) $d))->format('H:i');
    } catch (Throwable $e) {
        return '';
    }
}

function listarPet(PDO $pdo, string $tabela, int $id): array
{
    // Tabelas conhecidas do projeto: consultas, prontuarios, vacinas e exames.
    try {
        $st = $pdo->prepare("SELECT * FROM `$tabela` WHERE id_pet = :pet");
        $st->execute(['pet' => $id]);
        return $st->fetchAll(PDO::FETCH_ASSOC);
    } catch (PDOException $e) {
        error_log("Prontuário - {$tabela}: " . $e->getMessage());
        return [];
    }
}

function ordenados(array $dados, array $campos): array
{
    usort($dados, function ($a, $b) use ($campos) {
        return strcmp((string) campo($b, $campos), (string) campo($a, $campos));
    });
    return $dados;
}

// Prazo administrativo estimado: 10 dias úteis, sem contar feriados.
function previsaoRetiradaExame($data, int $diasUteis = 10): ?string
{
    if (!$data) {
        return null;
    }
    try {
        $dt = (new DateTimeImmutable((string) $data))->setTime(0, 0);
        $contagem = 0;
        while ($contagem < $diasUteis) {
            $dt = $dt->modify('+1 day');
            if ((int) $dt->format('N') <= 5) {
                $contagem++;
            }
        }
        return $dt->format('d/m/Y');
    } catch (Throwable $e) {
        return null;
    }
}

// Estimativa simples baseada no nome da vacina; não depende de outros arquivos.
// Não substitui a orientação do veterinário ou a bula do produto.
function proximaDoseDisponivel(array $v, array $pet): ?string
{
    // Datas já registradas pela clínica têm prioridade.
    foreach (['data_proxima_dose', 'data_proxima_dose_sugerida'] as $coluna) {
        $valor = trim((string) ($v[$coluna] ?? ''));
        if ($valor !== '' && $valor !== '0000-00-00') {
            try {
                return (new DateTimeImmutable($valor))->format('d/m/Y');
            } catch (Throwable $e) {
            }
        }
    }
    $nome = mb_strtolower(trim((string) ($v['nome_vacina'] ?? '')), 'UTF-8');
    $nome = strtr($nome, ['á' => 'a', 'à' => 'a', 'â' => 'a', 'ã' => 'a', 'é' => 'e', 'ê' => 'e', 'í' => 'i', 'ó' => 'o', 'ô' => 'o', 'õ' => 'o', 'ú' => 'u', 'ç' => 'c']);
    $nome = (string) preg_replace('/[^a-z0-9]+/u', ' ', $nome);
    $nome = ' ' . trim($nome) . ' ';
    // Intervalos ilustrativos: múltiplas na série inicial (4 semanas),
   
    $dias = null;
    if (preg_match('/\b(antirrabica|anti rabica|raiva|rabies)\b/', $nome)) {
        $dias = 365;
    } elseif (preg_match('/\b(v8|v10|v3|v4|v5)\b/', $nome)) {
        $dias = 28;
    }
    if ($dias === null) {
        return null;
    }
    $aplicacao = campo($v, ['data_aplicacao', 'data']);
    if (!$aplicacao) {
        return null;
    }
    try {
        return (new DateTimeImmutable((string) $aplicacao))->modify('+' . $dias . ' days')->format('d/m/Y');
    } catch (Throwable $e) {
        return null;
    }
}

$idPet = filter_input(INPUT_GET, 'id_pet', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
if (!$idPet) {
    http_response_code(400);
    exit('Informe um pet válido na URL. Exemplo: prontuario.php?id_pet=1');
}

try {
    $st = $pdo->prepare('SELECT * FROM pets WHERE id_pet = :id LIMIT 1');
    $st->execute(['id' => $idPet]);
    $pet = $st->fetch(PDO::FETCH_ASSOC);
    if (!$pet) {
        http_response_code(404);
        exit('Pet não encontrado.');
    }

    $idTutorPrincipal = (int) ($pet['id_cliente'] ?? 0);
    $idTutorSecundario = (int) ($pet['id_tutor_secundario'] ?? 0);

    // Permite acesso tanto ao tutor principal quanto ao tutor secundário
    if ($ehCliente && (!$idClienteSessao || ($idTutorPrincipal !== $idClienteSessao && $idTutorSecundario !== $idClienteSessao))) {
        http_response_code(403);
        exit('Você não tem acesso a este prontuário.');
    }

    $tutor = [];
    if ($idTutorPrincipal > 0) {
        $st = $pdo->prepare('SELECT * FROM clientes WHERE id_cliente = :id LIMIT 1');
        $st->execute(['id' => $idTutorPrincipal]);
        $tutor = $st->fetch(PDO::FETCH_ASSOC) ?: [];
    }

    $tutorSecundario = [];
    if ($idTutorSecundario > 0) {
        $st2 = $pdo->prepare('SELECT * FROM clientes WHERE id_cliente = :id LIMIT 1');
        $st2->execute(['id' => $idTutorSecundario]);
        $tutorSecundario = $st2->fetch(PDO::FETCH_ASSOC) ?: [];
    }
} catch (PDOException $e) {
    error_log('Prontuário pet: ' . $e->getMessage());
    http_response_code(500);
    exit('Não foi possível carregar os dados do pet.');
}

// Busca os dados do pet. A aba Consultas inclui agendamentos e atendimentos realizados.
$consultasTodas = listarPet($pdo, 'consultas', $idPet);
$prontuarios = listarPet($pdo, 'prontuarios', $idPet);
$vacinasTodas = listarPet($pdo, 'vacinas', $idPet);
$examesTodos = listarPet($pdo, 'exames', $idPet);
$datasConsulta = ['data_consulta', 'data_agendamento', 'data_hora', 'data', 'data_atendimento', 'inicio', 'data_inicio'];
$agora = new DateTimeImmutable();

// A agenda guarda a data e a hora em colunas separadas.
function dataHoraConsulta(array $consulta): ?DateTimeImmutable
{
    $data = campo($consulta, ['data_consulta', 'data_agendamento', 'data_hora', 'data']);
    if (!$data) {
        return null;
    }
    $hora = campo($consulta, ['hora_consulta', 'hora_agendamento', 'hora'], '00:00:00');
    try {
        $texto = trim((string) $data);
        if (!preg_match('/\d{2}:\d{2}/', $texto)) {
            $texto .= ' ' . (string) $hora;
        }
        return new DateTimeImmutable($texto);
    } catch (Throwable $e) {
        return null;
    }
}

function statusConsulta(array $consulta): string
{
    return strtolower(trim((string) campo($consulta, ['status', 'situacao'])));
}

$proximas = [];
$consultas = [];
$idsConsultasRealizadas = [];

foreach ($consultasTodas as $c) {
    $status = statusConsulta($c);
    // A aba Consultas lista apenas consultas clínicas e retornos.
    // Vacinas e exames ficam exclusivamente nas respectivas abas.
    $tipoAtendimento = mb_strtolower(trim((string) campo($c, ['tipo_atendimento', 'tipo', 'servico', 'procedimento'], 'consulta')), 'UTF-8');
    $ehConsulta = $tipoAtendimento === ''
        || preg_match('/\b(consulta|retorno|atendimento clinico|atendimento clínico|rotina|avaliacao|avaliação)\b/u', $tipoAtendimento) === 1;
    if ($ehConsulta) {
        $consultas[] = $c;
    }
    if (in_array($status, ['realizada', 'realizado', 'concluida', 'concluída'], true)) {
        $idsConsultasRealizadas[(int) ($c['id_consulta'] ?? 0)] = true;
    }
    // A seção Próximas consultas mostra somente agendamentos futuros ativos.
    if ($ehConsulta && in_array($status, ['agendada', 'agendado', 'confirmada', 'confirmado', 'marcada', 'pendente'], true)) {
        $dt = dataHoraConsulta($c);
        if ($dt && $dt >= $agora) {
            $proximas[] = $c;
        }
    }
}

usort($proximas, static function ($a, $b) {
    return (dataHoraConsulta($a) ?? new DateTimeImmutable('9999-12-31')) <=> (dataHoraConsulta($b) ?? new DateTimeImmutable('9999-12-31'));
});

usort($consultas, static function ($a, $b) {
    return (dataHoraConsulta($b) ?? new DateTimeImmutable('1970-01-01')) <=> (dataHoraConsulta($a) ?? new DateTimeImmutable('1970-01-01'));
});

$proxima = $proximas[0] ?? null;

// Registros independentes são exibidos; os vinculados dependem da conclusão da consulta.
$registroConcluido = static function (array $registro) use ($idsConsultasRealizadas): bool {
    $idConsulta = (int) ($registro['id_consulta'] ?? 0);
    return $idConsulta === 0 || isset($idsConsultasRealizadas[$idConsulta]);
};

$vacinas = ordenados(array_values(array_filter($vacinasTodas, $registroConcluido)), ['data_aplicacao', 'data']);
$exames = ordenados(array_values(array_filter($examesTodos, static function ($e) use ($registroConcluido) {
    return $registroConcluido($e) && in_array(strtolower(trim((string) ($e['status'] ?? ''))), ['realizado', 'realizada', 'concluido', 'concluida', 'concluído', 'concluída'], true);
})), ['data_exame', 'data']);
$prontuarios = ordenados($prontuarios, ['data_atendimento', 'data_consulta', 'data']);

$alertas = [];
// Apenas o registro mais recente de cada vacina gera alerta.
$vacinasMaisRecentes = [];
foreach ($vacinas as $v) {
    $nomeVacina = trim((string) campo($v, ['nome_vacina'], 'Vacina'));
    $chave = mb_strtolower($nomeVacina, 'UTF-8');
    $aplicacao = campo($v, ['data_aplicacao', 'data']);
    if (!$aplicacao) {
        continue;
    }
    try {
        $dataAplicacao = new DateTimeImmutable((string) $aplicacao);
    } catch (Throwable $e) {
        continue;
    }
    if (!isset($vacinasMaisRecentes[$chave]) || $dataAplicacao > $vacinasMaisRecentes[$chave]['aplicacao']) {
        $vacinasMaisRecentes[$chave] = ['vacina' => $v, 'aplicacao' => $dataAplicacao];
    }
}

foreach ($vacinasMaisRecentes as $registro) {
    $v = $registro['vacina'];
    $nomeVacina = (string) campo($v, ['nome_vacina'], 'Vacina');
    $dataConfirmada = campo($v, ['data_proxima_dose', 'data_proxima_dose_sugerida']);
    if ($dataConfirmada === '0000-00-00') {
        $dataConfirmada = null;
    }
    $estimado = !$dataConfirmada || (empty($v['data_proxima_dose']) && !empty($v['data_proxima_dose_sugerida']));
    try {
        if ($dataConfirmada) {
            $dt = new DateTimeImmutable((string) $dataConfirmada);
        } else {
            $previsao = proximaDoseDisponivel($v, $pet);
            if ($previsao === null) {
                continue;
            }
            $dt = DateTimeImmutable::createFromFormat('!d/m/Y', $previsao);
            if (!$dt) {
                continue;
            }
        }
        $diasRestantes = (int) $agora->setTime(0, 0)->diff($dt->setTime(0, 0))->format('%r%a');
        if ($diasRestantes <= 30) {
            $alertas[] = [
                'titulo' => $nomeVacina,
                'data' => $dt->format('Y-m-d'),
                'dias' => $diasRestantes,
                'tipo' => 'vacina',
                'estimado' => $estimado,
            ];
        }
    } catch (Throwable $e) {
        error_log('Alerta de vacina: ' . $e->getMessage());
    }
}

$atividades = [];
foreach ($consultas as $c) {
    if (!in_array(statusConsulta($c), ['realizada', 'realizado', 'concluida', 'concluída'], true)) {
        continue;
    }
    $dt = dataHoraConsulta($c);
    if ($dt) {
        $atividades[] = ['data' => $dt->format('Y-m-d H:i:s'), 'tipo' => (string) campo($c, ['tipo_atendimento'], 'Consulta'), 'descricao' => campo($c, ['motivo', 'descricao'], 'Atendimento realizado'), 'responsavel' => ''];
    }
}
foreach ($prontuarios as $p) {
    if (!empty($p['id_consulta']) && isset($idsConsultasRealizadas[(int) $p['id_consulta']])) {
        continue;
    }
    $atividades[] = ['data' => campo($p, ['data_atendimento', 'data']), 'tipo' => 'Prontuário', 'descricao' => campo($p, ['diagnostico', 'queixa', 'tratamento'], 'Atendimento clínico'), 'responsavel' => ''];
}
foreach ($vacinas as $v) {
    $atividades[] = ['data' => campo($v, ['data_aplicacao', 'data']), 'tipo' => 'Vacina', 'descricao' => campo($v, ['nome_vacina'], 'Vacinação'), 'responsavel' => ''];
}
foreach ($exames as $e) {
    $atividades[] = ['data' => campo($e, ['data_exame', 'data']), 'tipo' => 'Exame', 'descricao' => campo($e, ['nome_exame'], 'Exame'), 'responsavel' => ''];
}
$atividades = array_values(array_filter($atividades, static fn($a) => dia($a['data'] ?? null) !== ''));
$atividades = ordenados($atividades, ['data']);

$nomePet = campo($pet, ['nome'], 'Pet');
require_once __DIR__ . '/../php/foto_pet.php';
$fotoOriginal = (string) ($pet['foto'] ?? '');
$fotoUrl = caminhoFotoPet($fotoOriginal);
$sexo = (string) campo($pet, ['sexo'], 'Não informado');
$nasc = campo($pet, ['data_nascimento']);
$idade = 'Não informada';
if ($nasc) {
    try {
        $dt = new DateTimeImmutable((string) $nasc);
        if ($dt <= $agora) {
            $diferenca = $dt->diff($agora);
            $anos = $diferenca->y;
            $meses = $diferenca->m;
            if ($anos == 0 && $meses == 0) {
                $idade = 'Menos de 1 mês';
            } elseif ($anos == 0) {
                $idade = $meses == 1
                    ? '1 mês'
                    : $meses . ' meses';
            } else {
                $idade = $anos == 1
                    ? '1 ano'
                    : $anos . ' anos';
            }
        }
    } catch (Throwable $e) {
        $idade = 'Não informada';
    }
}

$nomeTutorPrincipal = (string) campo($tutor, ['nome'], 'Não informado');
$nomeTutorSecundario = (string) campo($tutorSecundario, ['nome'], '');

$informacoesPet = [
    ['Data de nascimento', dataBr($nasc)],
    ['Cor (pelagem)', campo($pet, ['cor', 'pelagem'], 'Não informada')],
    ['Peso', campo($pet, ['peso']) !== '' ? str_replace('.', ',', (string) $pet['peso']) . ' kg' : 'Não informado'],
    ['Microchip / RGA', campo($pet, ['microchip_rga', 'microchip', 'rga'], 'Não informado')],
    ['Espécie', campo($pet, ['especie'], 'Não informada')],
    ['Raça', campo($pet, ['raca'], 'Não informada')],
    ['Sexo', $sexo],
    ['Idade', $idade],
    ['Tutor Principal', $nomeTutorPrincipal],
];

if ($nomeTutorSecundario !== '') {
    $informacoesPet[] = ['Tutor Secundário', $nomeTutorSecundario];
}

$observacoesPet = campo($pet, ['observacoes', 'observacao'], '');

// Vermífugos são opcionais: se a tabela não existir, a página continua funcionando.
$vermifugos = listarPet($pdo, 'vermifugos', $idPet);
foreach ($vermifugos as $v) {
    $d = campo($v, ['proxima_dose', 'data_proxima_dose', 'data_reforco']);
    if (!$d) {
        continue;
    }
    try {
        $dt = new DateTimeImmutable((string) $d);
        $diff = (int) $agora->setTime(0, 0)->diff($dt->setTime(0, 0))->format('%r%a');
        if ($diff <= 30) {
            $alertas[] = ['titulo' => 'Vermífugo: ' . campo($v, ['nome', 'nome_vermifugo'], 'Reforço'), 'data' => $dt->format('Y-m-d'), 'dias' => $diff, 'tipo' => 'vermifugo', 'estimado' => false];
        }
    } catch (Throwable $e) {
    }
}
foreach ($vermifugos as $v) {
    $d = campo($v, ['data_aplicacao', 'data_administracao', 'data']);
    if ($d) {
        $atividades[] = ['data' => $d, 'tipo' => 'Vermífugo', 'descricao' => campo($v, ['nome', 'nome_vermifugo'], 'Vermifugação'), 'responsavel' => ''];
    }
}
$atividades = ordenados($atividades, ['data']);
usort($alertas, static fn($a, $b) => strcmp((string) $a['data'], (string) $b['data']));

// Inclui outros dados que eventualmente existam na tabela pets.
$camposJaExibidos = ['id_pet', 'id_cliente', 'id_tutor_secundario', 'nome', 'foto', 'foto_pet', 'imagem', 'foto_path', 'especie', 'raca', 'sexo', 'data_nascimento', 'peso', 'cor', 'pelagem', 'microchip', 'microchip_rga', 'rga', 'observacoes', 'observacao'];
foreach ($pet as $chave => $valor) {
    if (in_array($chave, $camposJaExibidos, true) || $valor === null || trim((string) $valor) === '') {
        continue;
    }
    if (preg_match('/(^id_|_id$|senha|token|hash)/i', (string) $chave)) {
        continue;
    }
    $rotulo = ucfirst(str_replace('_', ' ', (string) $chave));
    $informacoesPet[] = [$rotulo, (string) $valor];
}
?>
<!doctype html>
<html lang="pt-BR">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Prontuário de <?= h($nomePet) ?> | PetCare</title>
    <link rel="stylesheet" href="../style/prontuario.css?v=20261029b">
    <link rel="stylesheet" href="../style/notificacoes_navbar.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
 <style>
  /* =========================================================
   CABEÇALHO DO PET NO PRONTUÁRIO — TRAÇOS MANTIDOS EXCETO 2º TUTOR
   ========================================================= */

.pet-cartao {
    overflow: visible;
}

.pet-topo {
    display: flex;
    align-items: center;
    gap: 18px;
    padding: 22px 22px 24px;
    min-height: 195px;
}

.pet-dados {
    min-width: 0;
    flex: 1 1 auto;
}

.pet-dados h1 {
    font-size: 20px;
    margin: 0 0 6px;
    font-weight: 700;
    overflow-wrap: anywhere;
}

.pet-dados p {
    font-size: 13px;
    margin: 0 0 14px;
    white-space: normal;
}

.pet-dados .pet-mini {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 8px 10px;
    font-size: 12px;
    white-space: normal;
    line-height: 1.3;
    max-width: 100%;
}

.pet-dados .pet-mini > span {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    margin: 0;
    min-width: 0;
    overflow-wrap: anywhere;
}

/* Mantém o traço verde nos 3 primeiros itens (Sexo | Idade | Tutor) */
.pet-dados .pet-mini > span + span {
    border-left: 2px solid #79c9c4;
    padding-left: 10px;
}

/* Remove o traço apenas do 4º item (2º Tutor) e o deixa em linha limpa */
.pet-dados .pet-mini > span:nth-child(4) {
    border-left: none;
    padding-left: 0;
    flex-basis: 100%;
}

/* Alinha perfeitamente o ícone do tutor com o ícone de gênero e calendário */
.pet-dados .pet-mini img,
.pet-dados .pet-mini .icone-detalhe {
    width: 15px !important;
    height: 15px !important;
    object-fit: contain !important;
    display: inline-block !important;
    flex-shrink: 0;
    vertical-align: middle;
    margin: 0 !important;
    transform: translateY(-0.5px);
}

.pet-dados .pet-mini strong {
    font-weight: 700;
    color: #262b2d;
}

.pet-info .info-grid div b {
    color: #344B48;
}

.pet-info .info-grid div span {
    color: #262b2d;
}

@media (max-width: 600px) {
    .pet-topo {
        align-items: flex-start;
        padding: 18px;
        gap: 14px;
    }

    .pet-dados .pet-mini {
        gap: 6px 8px;
        font-size: 11.5px;
    }

    .pet-dados .pet-mini > span + span {
        padding-left: 8px;
    }
}
</style>
</head>
<body>

<header class="navbar">
    <div class="lado-esquerdo">
        <button
            type="button"
            class="menu-btn"
            id="abrirMenu"
            aria-label="Abrir menu"
            aria-expanded="false"
            aria-controls="menuLateral"
        >☰</button>
        <span class="titulo-navbar">Prontuário</span>
    </div>

    <div class="usuario">
        <button
            type="button"
            class="botao-notificacao"
            aria-label="Notificações"
        >
            <img src="../imagens/icon_notifica.png" alt="">
        </button>

        <div class="dados-usuario">
            <img
                class="icone-perfil<?= $temFotoPersonalizada ? ' tem-foto' : '' ?>"
                src="<?= h($fotoPerfilNavbar) ?>"
                alt="Perfil"
                onerror="this.onerror=null;this.src='../imagens/icon_perfil.png';this.classList.remove('tem-foto');"
            >

            <div class="informacoes-usuario">
                <button
                    class="nome-usuario"
                    id="nomeUsuario"
                    type="button"
                    aria-expanded="false"
                    aria-controls="cargoUsuario"
                >
                    Olá, <?= h($nome) ?>
                </button>

                <span
                    class="cargo-usuario"
                    id="cargoUsuario"
                    hidden
                >
                    <?= h($cargo) ?>
                </span>
            </div>
        </div>
    </div>
</header>

<div class="fundo-menu" id="fundoMenu"></div>

<aside class="menu-lateral" id="menuLateral">
    <div class="menu-cabecalho">
        <a href="<?= h($paginaInicial) ?>" class="link-logo-menu">
            <img
                src="../imagens/logo.navbar.png"
                alt="PetCare"
                class="logo-menu"
            >
        </a>
        <button
            type="button"
            class="fechar-menu"
            id="fecharMenu"
            aria-label="Fechar menu"
        >
            <img src="../imagens/icon_fechar.png" alt="">
        </button>
    </div>

    <nav class="menu-navegacao">
        <a href="<?= h($paginaInicial) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_dashboard.png" alt="">
            </span>
            <span class="texto-menu">Dashboard</span>
        </a>

        <a href="<?= h($paginaAgenda) ?>" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_agenda.png" alt="">
            </span>
            <span class="texto-menu"><?= $ehCliente ? 'Minha agenda' : 'Agenda' ?></span>
        </a>

        <a href="<?= h($paginaPets) ?>" class="item-menu ativo">
            <span class="icone-menu">
                <img src="../imagens/icon_pets.png" alt="">
            </span>
            <span class="texto-menu"><?= $ehCliente ? 'Meus pets' : 'Pets' ?></span>
        </a>

        <a href="avisos.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_notifica.png" alt="">
            </span>
            <span class="texto-menu">Avisos</span>
        </a>

        <a href="../php/perfil.php" class="item-menu">
            <span class="icone-menu">
                <img src="../imagens/icon_perfil.png" alt="">
            </span>
            <span class="texto-menu">Meu perfil</span>
        </a>

        <a href="../php/sair.php" class="item-menu item-sair">
            <span class="icone-menu">
                <img src="../imagens/icon_sair.png" alt="">
            </span>
            <span class="texto-menu">Sair</span>
        </a>
    </nav>
</aside>

<main class="prontuario-layout">
  <aside class="cartao pet-cartao">
    <div class="pet-topo">
      <div class="foto-pet" aria-label="Foto do pet">
        <img src="<?= h($fotoUrl) ?>" alt="Foto de <?= h($nomePet) ?>" onerror="this.onerror=null;this.src='../imagens/icon_patanull.png';">
      </div>
      <div class="pet-dados">
        <h1><?= h($nomePet) ?></h1>
        <p><strong><?= h(campo($pet, ['especie'], 'Pet')) ?></strong><span class="ponto"><img src="../imagens/ponto_pet.png" alt="" class="icone-ponto"></span><?= h(campo($pet, ['raca'], 'Raça não informada')) ?></p>
        <div class="pet-mini">
          <span><img class="icone-detalhe" src="<?= h(in_array(strtolower($sexo), ['fêmea', 'femea'], true) ? '../imagens/icon_femea.png' : '../imagens/icon_macho.png') ?>" alt=""> <?= h($sexo) ?></span>
          <span><img class="icone-detalhe" src="../imagens/calendario_dash.jpeg" alt=""> <?= h($idade) ?></span>
          <span><img class="icone-detalhe" src="../imagens/icon_perfil.png" alt=""> <b>Tutor:</b> <?= h($nomeTutorPrincipal) ?></span>
          <?php if ($nomeTutorSecundario !== ''): ?>
            <span><img class="icone-detalhe" src="../imagens/icon_perfil.png" alt=""> <b>2º Tutor:</b> <?= h($nomeTutorSecundario) ?></span>
          <?php endif; ?>
        </div>
      </div>
    </div>
    <div class="pet-info">
      <h2>Informações do Pet</h2>
      <div class="info-grid">
        <?php foreach ($informacoesPet as [$titulo, $valor]): ?>
          <div><b><?= h($titulo) ?></b><span><?= h($valor) ?></span></div>
        <?php endforeach; ?>
      </div>
      <?php if ($observacoesPet !== ''): ?>
        <div class="pet-observacoes"><b>Observações</b><p><?= nl2br(h($observacoesPet)) ?></p></div>
      <?php endif; ?>
      <a class="btn-outline editar" href="<?= h($paginaPets) ?>">Voltar aos pets</a>
    </div>
  </aside>

  <section class="area-principal">
    <nav class="abas" role="tablist" aria-label="Seções do prontuário">
      <button class="aba-prontuario ativa" type="button" role="tab" aria-selected="true" data-aba="resumo">Resumo</button>
      <button class="aba-prontuario" type="button" role="tab" aria-selected="false" data-aba="consultas">Consultas</button>
      <button class="aba-prontuario" type="button" role="tab" aria-selected="false" data-aba="vacinas">Vacinas</button>
      <button class="aba-prontuario" type="button" role="tab" aria-selected="false" data-aba="exames">Exames</button>
    </nav>

    <div class="conteudo-aba ativa" id="aba-resumo" role="tabpanel">
      <section class="cartao painel-resumo">
        <div class="resumo-consulta">
          <h2>Próximas consultas</h2>
          <?php if ($proximas): ?>
            <?php foreach ($proximas as $agendamento): $dtAgendamento = dataHoraConsulta($agendamento); ?>
              <div class="mini-cartao">
                <div class="data-consulta">
                  <span class="consulta-data-texto">
                    <?= h($dtAgendamento ? $dtAgendamento->format('d/m/Y') : 'Data não informada') ?>
                  </span>
                  <?php if ($dtAgendamento): ?>
                    <span class="consulta-horario">
                      <?= h($dtAgendamento->format('H:i')) ?>
                    </span>
                  <?php endif; ?>
                </div>
                <p><?= h(campo($agendamento, ['tipo_atendimento'], 'Atendimento')) ?><?php if (campo($agendamento, ['motivo']) !== ''): ?> — <?= h(campo($agendamento, ['motivo'])) ?><?php endif; ?></p>
                <small>Status: <?= h(campo($agendamento, ['status'], 'Agendada')) ?></small>
                <a class="btn-outline ver-agenda" href="<?= h($paginaAgenda) ?>">Ver agenda</a>
              </div>
            <?php endforeach; ?>
          <?php else: ?>
            <div class="mini-cartao vazio">Nenhum atendimento futuro agendado.</div>
          <?php endif; ?>
        </div>

        <div class="resumo-alertas">
          <h2>Alertas</h2>
          <?php if ($alertas): ?>
            <?php foreach (array_slice($alertas, 0, 2) as $a): ?>
              <div class="alerta">
                <span class="alerta-icone">⚠</span>
                <div>
                  <b><?= h($a['titulo']) ?></b>
                  <small><?= !empty($a['estimado']) ? ($a['dias'] < 0 ? 'Estimativa ultrapassada: ' : ($a['dias'] === 0 ? 'Estimativa para hoje: ' : 'Próxima dose estimada: ')) : ($a['dias'] < 0 ? 'Dose atrasada desde ' : ($a['dias'] === 0 ? 'Dose prevista para hoje: ' : 'Próxima dose: ')) ?><?= h(dataBr($a['data'])) ?><?= !empty($a['estimado']) ? ' — confirmar com veterinário' : '' ?></small>
                </div>
              </div>
            <?php endforeach; ?>
          <?php else: ?>
            <div class="alerta">
              <span class="alerta-icone">✓</span>
              <div>
                <b>Sem alertas próximos</b>
                <small>Nenhuma dose de vacina ou vermífugo próxima ou vencida identificada nos registros disponíveis.</small>
              </div>
            </div>
          <?php endif; ?>
        </div>
      </section>

      <section class="cartao atividades">
        <h2>Últimas atividades</h2>
        <?php if ($atividades): ?>
          <div class="tabela-atividades">
            <?php foreach (array_slice($atividades, 0, 5) as $a): ?>
              <div class="linha-atividade">
                <b class="atividade-data"><?= h(dataBr($a['data'])) ?></b>
                <span class="atividade-conteudo">
                  <span class="atividade-servico"><?= h($a['tipo']) ?></span>
                  <span class="atividade-descricao"><?= h($a['descricao']) ?></span>
                </span>
                <small><?= h($a['responsavel']) ?></small>
              </div>
            <?php endforeach; ?>
          </div>
        <?php else: ?>
          <p class="vazio">Ainda não existem atividades registradas para este pet.</p>
        <?php endif; ?>
      </section>
    </div>

    <div class="conteudo-aba" id="aba-consultas" role="tabpanel">
      <section class="cartao painel-lista">
        <h2>Consultas de <?= h($nomePet) ?></h2>
        <?php if (!$consultas): ?>
          <p class="vazio">Nenhuma consulta encontrada.</p>
        <?php endif; ?>
        <?php foreach ($consultas as $c): ?>
          <article class="registro">
            <div class="registro-cabecalho">
              <b><?= h(campo($c, ['tipo_atendimento', 'motivo'], 'Consulta')) ?></b>
              <?php $dtRegistro = dataHoraConsulta($c); ?>
              <time class="registro-data-hora">
                <span class="registro-data"><?= h($dtRegistro ? $dtRegistro->format('d/m/Y') : 'Não informado') ?></span>
                <?php if ($dtRegistro): ?>
                  <span class="registro-horario"><?= h($dtRegistro->format('H:i')) ?></span>
                <?php endif; ?>
              </time>
            </div>
            <p><?= h(campo($c, ['motivo', 'descricao', 'observacoes'], 'Sem detalhes adicionais.')) ?></p>
            <small>Status: <?= h(campo($c, ['status', 'situacao'], 'Não informado')) ?></small>
          </article>
        <?php endforeach; ?>
      </section>
    </div>

    <div class="conteudo-aba" id="aba-vacinas" role="tabpanel">
      <section class="cartao painel-lista">
        <h2>Vacinas de <?= h($nomePet) ?></h2>
        <?php if (!$vacinas): ?>
          <p class="vazio">Nenhuma vacina registrada.</p>
        <?php endif; ?>
        <?php foreach ($vacinas as $v): ?>
          <article class="registro">
            <div class="registro-cabecalho">
              <b><?= h(campo($v, ['nome_vacina'], 'Vacina')) ?></b>
              <time class="registro-data-hora">
                <span class="registro-data"><?= h(dataBr(campo($v, ['data_aplicacao', 'data']))) ?></span>
              </time>
            </div>
            <p>Aplicação registrada</p>
            <?php $proximaDose = proximaDoseDisponivel($v, $pet); ?>
            <?php if ($proximaDose !== null): ?>
              <small>Próxima dose estimada: <?= h($proximaDose) ?></small>
            <?php endif; ?>
          </article>
        <?php endforeach; ?>
      </section>
    </div>

    <div class="conteudo-aba" id="aba-exames" role="tabpanel">
      <section class="cartao painel-lista">
        <h2>Exames de <?= h($nomePet) ?></h2>
        <?php if (!$exames): ?>
          <p class="vazio">Nenhum exame registrado.</p>
        <?php endif; ?>
        <?php foreach ($exames as $e): ?>
          <article class="registro">
            <div class="registro-cabecalho">
              <b><?= h(campo($e, ['nome_exame'], 'Exame')) ?></b>
              <time class="registro-data-hora">
                <span class="registro-data"><?= h(dataBr(campo($e, ['data_exame', 'data']))) ?></span>
              </time>
            </div>
            <p>Exame realizado</p>
            <?php $retirada = previsaoRetiradaExame(campo($e, ['data_exame', 'data'])); ?>
            <small>Previsão de retirada na clínica: <?= h($retirada ?? 'Não disponível') ?> (estimativa de 10 dias úteis, sem considerar feriados)</small>
          </article>
        <?php endforeach; ?>
      </section>
    </div>
  </section>
</main>

<footer>
    <div class="footer-logo">
        <img src="../imagens/logo_footer.png" alt="PetCare">
        <p>
            Desde 2007 ajudando milhares de cachorros e gatos
            por todo o Brasil.
        </p>
    </div>
    <div class="footer-links">
        <h3>Páginas</h3>
        <a href="../html/home.html">Início</a>
        <a href="home.html#servicos">Serviços</a>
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
        <p>Planos de saúde Pet<br>2025, 2023 e 2022</p>
    </div>
</footer>

<script src="../java/menu.js"></script>
<script src="../java/prontuario_pet.js"></script>
<script src="../java/notificacoes_navbar.js" defer></script>
</body>
</html>