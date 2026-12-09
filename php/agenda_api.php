<?php

session_start();

header('Content-Type: application/json; charset=utf-8');

date_default_timezone_set('America/Sao_Paulo');
require_once __DIR__ . '/conexao.php';



function responder($dados, $status = 200)

{

    http_response_code($status);

    echo json_encode(

        $dados,

        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES

    );

    exit;

}



$idFuncionarioLogado =

    $_SESSION['id_funcionario']

    ?? $_SESSION['funcionario_id']

    ?? null;

$nomeLogado =

    $_SESSION['nome']

    ?? $_SESSION['funcionario_nome']

    ?? null;

$cargoLogado =

    $_SESSION['cargo']

    ?? $_SESSION['funcionario_cargo']

    ?? null;

if (

    empty($idFuncionarioLogado) ||

    empty($nomeLogado) ||

    empty($cargoLogado)

) {

    responder([

        'sucesso' => false,

        'mensagem' => 'Sua sessão expirou. Entre novamente no sistema.'

    ], 401);

}

$idFuncionarioLogado = (int) $idFuncionarioLogado;



function dataValida($data)

{

    if (!is_string($data)) {

        return false;

    }

    $objetoData = DateTime::createFromFormat('!Y-m-d', $data);

    return $objetoData !== false

        && $objetoData->format('Y-m-d') === $data;

}

function horaValida($hora)

{

    if (!is_string($hora)) {

        return false;

    }

    return preg_match(

        '/^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$/',

        $hora

    ) === 1;

}

function numeroDiaSemana($data)

{

    return (int) date('N', strtotime($data));

}

function textoValido($valor, $limite = 5000)

{

    if (!is_string($valor)) {

        return false;

    }

    return mb_strlen($valor, 'UTF-8') <= $limite;

}

function horarioPermitido(

    PDO $pdo,

    $idFuncionario,

    $data,

    $hora

) {

    $diaSemana = numeroDiaSemana($data);

    $sql = "

        SELECT hora_inicio, hora_fim, intervalo_minutos

        FROM horarios_funcionarios

        WHERE id_funcionario = ?

          AND dia_semana = ?

          AND ativo = 1

    ";

    $consulta = $pdo->prepare($sql);

    $consulta->execute([$idFuncionario, $diaSemana]);

    $horarios = $consulta->fetchAll();

    $horaMinutos = (

        ((int) substr($hora, 0, 2)) * 60

    ) + (int) substr($hora, 3, 2);

    foreach ($horarios as $horario) {

        $inicio = substr($horario['hora_inicio'], 0, 5);

        $fim = substr($horario['hora_fim'], 0, 5);

        $inicioMinutos = (

            ((int) substr($inicio, 0, 2)) * 60

        ) + (int) substr($inicio, 3, 2);

        $fimMinutos = (

            ((int) substr($fim, 0, 2)) * 60

        ) + (int) substr($fim, 3, 2);

        $intervalo = max(

            1,

            (int) $horario['intervalo_minutos']

        );


        if (

            $horaMinutos >= $inicioMinutos &&

            $horaMinutos < $fimMinutos &&

            (($horaMinutos - $inicioMinutos) % $intervalo === 0)

        ) {

            return true;

        }

    }

    return false;

}

function veterinarioExiste(PDO $pdo, $idFuncionario)

{

    $sql = "

        SELECT f.id_funcionario

        FROM funcionarios f

        INNER JOIN cargos c

            ON c.id_cargo = f.id_cargo

        WHERE f.id_funcionario = ?

          AND f.ativo = 1

          AND c.ativo = 1

          AND LOWER(c.nome) LIKE '%veterin%'

        LIMIT 1

    ";

    $consulta = $pdo->prepare($sql);

    $consulta->execute([$idFuncionario]);

    return (bool) $consulta->fetchColumn();

}

function petPertenceAoCliente(

    PDO $pdo,

    $idPet,

    $idCliente

) {

    $sql = "

        SELECT id_pet

        FROM pets

        WHERE id_pet = ?

          AND id_cliente = ?

        LIMIT 1

    ";

    $consulta = $pdo->prepare($sql);

    $consulta->execute([$idPet, $idCliente]);

    return (bool) $consulta->fetchColumn();

}



if ($_SERVER['REQUEST_METHOD'] === 'GET') {

    try {

        $data = $_GET['data'] ?? date('Y-m-d');

        if (!dataValida($data)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'A data informada é inválida.'

            ], 400);

        }

        $diaSemana = numeroDiaSemana($data);


        $sqlFuncionarios = "

            SELECT

                f.id_funcionario,

                f.nome

            FROM funcionarios f

            INNER JOIN cargos c

                ON c.id_cargo = f.id_cargo

            WHERE f.ativo = 1

              AND c.ativo = 1

              AND LOWER(c.nome) LIKE '%veterin%'

            ORDER BY f.nome

        ";

        $funcionarios = $pdo

            ->query($sqlFuncionarios)

            ->fetchAll();


        $sqlClientes = "

            SELECT id_cliente, nome

            FROM clientes

            ORDER BY nome

        ";

        $clientes = $pdo

            ->query($sqlClientes)

            ->fetchAll();


        $sqlPets = "

            SELECT

                p.id_pet,

                p.nome AS nome_pet,

                p.id_cliente,

                c.nome AS nome_tutor

            FROM pets p

            INNER JOIN clientes c

                ON c.id_cliente = p.id_cliente

            ORDER BY c.nome, p.nome

        ";

        $pets = $pdo

            ->query($sqlPets)

            ->fetchAll();


        $sqlHorarios = "

            SELECT

                h.id_horario,

                h.id_funcionario,

                h.dia_semana,

                h.hora_inicio,

                h.hora_fim,

                h.intervalo_minutos

            FROM horarios_funcionarios h

            INNER JOIN funcionarios f

                ON f.id_funcionario = h.id_funcionario

            INNER JOIN cargos c

                ON c.id_cargo = f.id_cargo

            WHERE h.dia_semana = ?

              AND h.ativo = 1

              AND f.ativo = 1

              AND c.ativo = 1

              AND LOWER(c.nome) LIKE '%veterin%'

            ORDER BY h.hora_inicio, f.nome

        ";

        $consultaHorarios = $pdo->prepare($sqlHorarios);

        $consultaHorarios->execute([$diaSemana]);

        $horarios = $consultaHorarios->fetchAll();


        $sqlConsultas = "

            SELECT

                co.id_consulta,

                co.id_pet,

                p.id_cliente,

                co.id_funcionario,

                DATE_FORMAT(

                    co.hora_consulta,

                    '%H:%i'

                ) AS horario,

                co.data_consulta,

                co.tipo_atendimento,

                co.motivo,

                co.observacoes,

                co.status,

                p.nome AS nome_pet,

                c.nome AS nome_tutor,

                f.nome AS nome_funcionario

            FROM consultas co

            INNER JOIN pets p

                ON p.id_pet = co.id_pet

            INNER JOIN clientes c

                ON c.id_cliente = p.id_cliente

            LEFT JOIN funcionarios f

                ON f.id_funcionario = co.id_funcionario

            WHERE co.data_consulta = ?

              AND co.status <> 'Cancelada'

              AND co.id_funcionario IN (

                  SELECT f2.id_funcionario

                  FROM funcionarios f2

                  INNER JOIN cargos c2

                      ON c2.id_cargo = f2.id_cargo

                  WHERE f2.ativo = 1

                    AND c2.ativo = 1

                    AND LOWER(c2.nome) LIKE '%veterin%'

              )

            ORDER BY co.hora_consulta, f.nome

        ";

        $consultaConsultas = $pdo->prepare($sqlConsultas);

        $consultaConsultas->execute([$data]);

        $consultas = $consultaConsultas->fetchAll();

        responder([

            'sucesso' => true,

            'data' => $data,

            'funcionarios' => $funcionarios,

            'clientes' => $clientes,

            'pets' => $pets,

            'horarios' => $horarios,

            'consultas' => $consultas

        ]);

    } catch (Throwable $e) {

        error_log(

            'Erro ao carregar agenda PetCare: ' . $e->getMessage()

        );

        responder([

            'sucesso' => false,

            'mensagem' => 'Não foi possível carregar a agenda.'

        ], 500);

    }

}



if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $dadosRecebidos = json_decode(

        file_get_contents('php://input'),

        true

    );

    if (!is_array($dadosRecebidos)) {

        responder([

            'sucesso' => false,

            'mensagem' => 'Os dados enviados são inválidos.'

        ], 400);

    }

    $acao = $dadosRecebidos['acao'] ?? '';

    try {




if ($acao === 'concluir') {

    $idConsulta = filter_var(

        $dadosRecebidos['id_consulta'] ?? null,

        FILTER_VALIDATE_INT

    );

    if (!$idConsulta || $idConsulta < 1) {

        responder([

            'sucesso' => false,

            'mensagem' => 'Atendimento inválido.'

        ], 400);

    }

    try {

        $pdo->beginTransaction();

        $buscar = $pdo->prepare("

            SELECT id_consulta, id_pet, id_funcionario,

                   tipo_atendimento, motivo, observacoes,

                   data_consulta, status

            FROM consultas

            WHERE id_consulta = ?

            FOR UPDATE

        ");

        $buscar->execute([$idConsulta]);

        $consulta = $buscar->fetch(PDO::FETCH_ASSOC);

        if (!$consulta) {

            $pdo->rollBack();

            responder([

                'sucesso' => false,

                'mensagem' => 'Atendimento não encontrado.'

            ], 404);

        }

        if ($consulta['status'] === 'Cancelada') {

            $pdo->rollBack();

            responder([

                'sucesso' => false,

                'mensagem' => 'Atendimento cancelado.'

            ], 409);

        }

        if ($consulta['status'] === 'Realizada') {

            $pdo->commit();

            responder([

                'sucesso' => true,

                'mensagem' => 'Atendimento já concluído.'

            ]);

        }

        if (!in_array(

            $consulta['status'],

            ['Agendada', 'Confirmada'],

            true

        )) {

            $pdo->rollBack();

            responder([

                'sucesso' => false,

                'mensagem' => 'Status não permite conclusão.'

            ], 409);

        }

        $tipo = $consulta['tipo_atendimento'];

        $idPet = (int) $consulta['id_pet'];

        $idFuncionario = $consulta['id_funcionario'];

        $motivo = trim((string) ($consulta['motivo'] ?? ''));

        $observacoes = $consulta['observacoes'];

        if ($tipo === 'Vacina') {

            if ($motivo === '') {

                throw new RuntimeException(

                    'Informe o nome da vacina no motivo do agendamento.'

                );

            }

            $verificar = $pdo->prepare("

                SELECT id_vacina

                FROM vacinas

                WHERE id_consulta = ?

                LIMIT 1

            ");

            $verificar->execute([$idConsulta]);

            if (!$verificar->fetchColumn()) {

                $inserir = $pdo->prepare("

                    INSERT INTO vacinas (

                        id_pet, id_consulta, id_funcionario,

                        nome_vacina, data_aplicacao, observacoes

                    ) VALUES (?, ?, ?, ?, CURDATE(), ?)

                ");

                $inserir->execute([

                    $idPet, $idConsulta, $idFuncionario,

                    $motivo, $observacoes

                ]);

            }

        }

        if ($tipo === 'Exame') {

            if ($motivo === '') {

                throw new RuntimeException(

                    'Informe o nome do exame no motivo do agendamento.'

                );

            }

            $verificar = $pdo->prepare("

                SELECT id_exame

                FROM exames

                WHERE id_consulta = ?

                LIMIT 1

            ");

            $verificar->execute([$idConsulta]);

            if (!$verificar->fetchColumn()) {

                $inserir = $pdo->prepare("

                    INSERT INTO exames (

                        id_pet, id_consulta, id_funcionario,

                        nome_exame, data_exame,

                        observacoes, status

                    ) VALUES (?, ?, ?, ?, CURDATE(), ?, 'Realizado')

                ");

                $inserir->execute([

                    $idPet, $idConsulta, $idFuncionario,

                    $motivo, $observacoes

                ]);

            }

        }

        $atualizar = $pdo->prepare("

            UPDATE consultas

            SET status = 'Realizada'

            WHERE id_consulta = ?

        ");

        $atualizar->execute([$idConsulta]);

        $pdo->commit();

        responder([

            'sucesso' => true,

            'mensagem' => 'Atendimento concluído e registrado!'

        ]);

    } catch (Throwable $e) {

        if ($pdo->inTransaction()) {

            $pdo->rollBack();

        }

        error_log('Erro ao concluir: ' . $e->getMessage());

        responder([

            'sucesso' => false,

            'mensagem' => 'Erro ao concluir: ' . $e->getMessage()

        ], 500);

    }

}

        if ($acao === 'cancelar') {

            $idConsulta = filter_var(

                $dadosRecebidos['id_consulta'] ?? null,

                FILTER_VALIDATE_INT

            );

            if (!$idConsulta || $idConsulta < 1) {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Consulta inválida.'

                ], 400);

            }

            $verificar = $pdo->prepare("

                SELECT id_consulta, status

                FROM consultas

                WHERE id_consulta = ?

                LIMIT 1

            ");

            $verificar->execute([$idConsulta]);

            $consultaExistente = $verificar->fetch();

            if (!$consultaExistente) {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Agendamento não encontrado.'

                ], 404);

            }

            if ($consultaExistente['status'] === 'Cancelada') {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Este agendamento já foi cancelado.'

                ], 409);

            }

            $cancelar = $pdo->prepare("

                UPDATE consultas

                SET status = 'Cancelada'

                WHERE id_consulta = ?

            ");

            $cancelar->execute([$idConsulta]);

            responder([

                'sucesso' => true,

                'mensagem' => 'Agendamento cancelado. O horário está livre.'

            ]);

        }


        if (!in_array($acao, ['criar', 'editar'], true)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'Ação não reconhecida.'

            ], 400);

        }

        $idConsulta = null;

        if ($acao === 'editar') {

            $idConsulta = filter_var(

                $dadosRecebidos['id_consulta'] ?? null,

                FILTER_VALIDATE_INT

            );

            if (!$idConsulta || $idConsulta < 1) {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Consulta inválida para edição.'

                ], 400);

            }

        }

        $idCliente = filter_var(

            $dadosRecebidos['id_cliente'] ?? null,

            FILTER_VALIDATE_INT

        );

        $idPet = filter_var(

            $dadosRecebidos['id_pet'] ?? null,

            FILTER_VALIDATE_INT

        );

        $idFuncionario = filter_var(

            $dadosRecebidos['id_funcionario'] ?? null,

            FILTER_VALIDATE_INT

        );

        $data = $dadosRecebidos['data_consulta'] ?? '';

        $hora = $dadosRecebidos['hora_consulta'] ?? '';

        $tipo = $dadosRecebidos['tipo_atendimento'] ?? 'Consulta';

        $motivo = $dadosRecebidos['motivo'] ?? '';

        $observacoes = $dadosRecebidos['observacoes'] ?? '';

        $tiposPermitidos = [

            'Consulta',

            'Atendimento de rotina',

            'Exame',

            'Vacina',

            'Retorno'

        ];

        if (

            !$idCliente || $idCliente < 1 ||

            !$idPet || $idPet < 1 ||

            !$idFuncionario || $idFuncionario < 1

        ) {

            responder([

                'sucesso' => false,

                'mensagem' => 'Selecione o tutor, o pet e o veterinário.'

            ], 400);

        }

        if (!dataValida($data) || !horaValida($hora)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'A data ou o horário é inválido.'

            ], 400);

        }

        if (!in_array($tipo, $tiposPermitidos, true)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'O tipo de atendimento é inválido.'

            ], 400);

        }

        if (

            !textoValido($motivo, 5000) ||

            !textoValido($observacoes, 5000)

        ) {

            responder([

                'sucesso' => false,

                'mensagem' => 'O motivo ou as observações são muito longos.'

            ], 400);

        }

        $horaBanco = strlen($hora) === 5

            ? $hora . ':00'

            : $hora;


        $dataHoraConsulta = strtotime(

            $data . ' ' . $horaBanco

        );

        if ($dataHoraConsulta === false ||

            $dataHoraConsulta < time()) {

            responder([

                'sucesso' => false,

                'mensagem' => 'Não é possível agendar para uma data ou horário passado.'

            ], 400);

        }


        $clienteExiste = $pdo->prepare("

            SELECT id_cliente

            FROM clientes

            WHERE id_cliente = ?

            LIMIT 1

        ");

        $clienteExiste->execute([$idCliente]);

        if (!$clienteExiste->fetchColumn()) {

            responder([

                'sucesso' => false,

                'mensagem' => 'O tutor selecionado não foi encontrado.'

            ], 404);

        }


        if (!petPertenceAoCliente($pdo, $idPet, $idCliente)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'O pet não pertence ao tutor selecionado.'

            ], 400);

        }


        if (!veterinarioExiste($pdo, $idFuncionario)) {

            responder([

                'sucesso' => false,

                'mensagem' => 'O veterinário selecionado não está disponível.'

            ], 400);

        }


        if (!horarioPermitido(

            $pdo,

            $idFuncionario,

            $data,

            $horaBanco

        )) {

            responder([

                'sucesso' => false,

                'mensagem' => 'Esse horário não pertence à escala do veterinário.'

            ], 400);

        }


        if ($acao === 'editar') {

            $verificar = $pdo->prepare("

                SELECT id_consulta, status

                FROM consultas

                WHERE id_consulta = ?

                LIMIT 1

            ");

            $verificar->execute([$idConsulta]);

            $consultaExistente = $verificar->fetch();

            if (!$consultaExistente) {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Agendamento não encontrado.'

                ], 404);

            }

            if ($consultaExistente['status'] === 'Cancelada') {

                responder([

                    'sucesso' => false,

                    'mensagem' => 'Não é possível editar uma consulta cancelada.'

                ], 409);

            }

        }


        $sqlConflito = "

            SELECT id_consulta

            FROM consultas

            WHERE id_funcionario = ?

              AND data_consulta = ?

              AND hora_consulta = ?

              AND status <> 'Cancelada'

        ";

        $parametrosConflito = [

            $idFuncionario,

            $data,

            $horaBanco

        ];

        if ($acao === 'editar') {

            $sqlConflito .= " AND id_consulta <> ?";

            $parametrosConflito[] = $idConsulta;

        }

        $sqlConflito .= " LIMIT 1";

        $verificarConflito = $pdo->prepare($sqlConflito);

        $verificarConflito->execute($parametrosConflito);

        if ($verificarConflito->fetch()) {

            responder([

                'sucesso' => false,

                'mensagem' => 'Esse veterinário já possui uma consulta nesse horário.'

            ], 409);

        }


        if ($acao === 'criar') {

            $sql = "

                INSERT INTO consultas (

                    id_pet,

                    id_funcionario,

                    id_cliente_criador,

                    id_funcionario_criador,

                    data_consulta,

                    hora_consulta,

                    tipo_atendimento,

                    motivo,

                    observacoes,

                    status

                ) VALUES (

                    ?, ?, NULL, ?, ?, ?, ?, ?, ?, 'Agendada'

                )

            ";

            $inserir = $pdo->prepare($sql);

            $inserir->execute([

                $idPet,

                $idFuncionario,

                $idFuncionarioLogado,

                $data,

                $horaBanco,

                $tipo,

                $motivo !== '' ? $motivo : null,

                $observacoes !== '' ? $observacoes : null

            ]);

            responder([

                'sucesso' => true,

                'mensagem' => 'Agendamento cadastrado com sucesso.',

                'id_consulta' => (int) $pdo->lastInsertId()

            ], 201);

        }


        $sql = "

            UPDATE consultas

            SET

                id_pet = ?,

                id_funcionario = ?,

                data_consulta = ?,

                hora_consulta = ?,

                tipo_atendimento = ?,

                motivo = ?,

                observacoes = ?

            WHERE id_consulta = ?

              AND status <> 'Cancelada'

        ";

        $atualizar = $pdo->prepare($sql);

        $atualizar->execute([

            $idPet,

            $idFuncionario,

            $data,

            $horaBanco,

            $tipo,

            $motivo !== '' ? $motivo : null,

            $observacoes !== '' ? $observacoes : null,

            $idConsulta

        ]);

        responder([

            'sucesso' => true,

            'mensagem' => 'Agendamento atualizado com sucesso.',

            'id_consulta' => (int) $idConsulta

        ]);

    } catch (Throwable $e) {

        error_log(

            'Erro na API da agenda PetCare: ' . $e->getMessage()

        );

        responder([

            'sucesso' => false,

            'mensagem' => 'Ocorreu um erro ao processar o agendamento. Confira o registro de erros do PHP.'

        ], 500);

    }

}



responder([

    'sucesso' => false,

    'mensagem' => 'Método de requisição não suportado.'

], 405);
