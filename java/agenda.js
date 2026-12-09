
document.addEventListener("DOMContentLoaded", () => {
    "use strict";

    // ==========================================
    // CONFIGURAÇÃO
    // ==========================================

    const API = "../php/agenda_api.php";

    const meses = [
        "Janeiro", "Fevereiro", "Março", "Abril",
        "Maio", "Junho", "Julho", "Agosto",
        "Setembro", "Outubro", "Novembro", "Dezembro"
    ];

    const diasSemana = [
        "Domingo", "Segunda-feira", "Terça-feira",
        "Quarta-feira", "Quinta-feira", "Sexta-feira",
        "Sábado"
    ];

    let funcionarios = [];
    let clientes = [];
    let pets = [];
    let consultas = [];
    let horariosFuncionarios = [];

    let dataEscolhida = new Date();
    dataEscolhida.setHours(0, 0, 0, 0);

    let dataVisualizada = new Date(dataEscolhida);

    let horarioSelecionado = null;
    let funcionarioSelecionado = null;
    let consultaEditando = null;
    let carregando = false;

    // ==========================================
    // ELEMENTOS DO HTML
    // ==========================================

    const botaoData = document.getElementById("botaoData");
    const calendario = document.getElementById("calendario");
    const textoData = document.getElementById("textoData");
    const mesAtual = document.getElementById("mesAtual");
    const anoAtual = document.getElementById("anoAtual");
    const diasCalendario = document.getElementById("diasCalendario");
    const mesAnterior = document.getElementById("mesAnterior");
    const proximoMes = document.getElementById("proximoMes");

    const corpoAgenda = document.getElementById("corpoAgenda");
    const mensagemAgenda = document.getElementById("mensagemAgenda");

    const fundoModal = document.getElementById("fundoModal");
    const fecharModal = document.getElementById("fecharModal");
    const tituloModal = document.getElementById("tituloModal");
    const informacaoHorario = document.getElementById("informacaoHorario");

    const campoPet = document.getElementById("pet");
    const campoTutor = document.getElementById("tutor");
    const campoTipo = document.getElementById("tipoAtendimento");
    const campoMotivo = document.getElementById("motivo");
    const campoObservacoes = document.getElementById("observacoes");
    const confirmarAgendamento =
        document.getElementById("confirmarAgendamento");

    const abrirMenu = document.getElementById("abrirMenu");
    const menuLateral = document.getElementById("menuLateral");
    const fecharMenu = document.getElementById("fecharMenu");
    const fundoMenu = document.getElementById("fundoMenu");

    const botaoDrop = document.getElementById("botaoDrop");
    const cargoUsuario = document.getElementById("cargoUsuario");
    const botaoSair = document.getElementById("btnSair");

    // ==========================================
    // DATAS
    // ==========================================

    function dataBanco(data) {
        const ano = data.getFullYear();
        const mes = String(data.getMonth() + 1).padStart(2, "0");
        const dia = String(data.getDate()).padStart(2, "0");

        return `${ano}-${mes}-${dia}`;
    }

    function formatarData(data) {
        const dia = String(data.getDate()).padStart(2, "0");
        const mes = String(data.getMonth() + 1).padStart(2, "0");

        return `${dia}/${mes}/${data.getFullYear()}`;
    }

    function mesmoDia(a, b) {
        return a.getFullYear() === b.getFullYear() &&
            a.getMonth() === b.getMonth() &&
            a.getDate() === b.getDate();
    }

    function minutosParaHora(minutos) {
        const hora = Math.floor(minutos / 60);
        const minuto = minutos % 60;

        return `${String(hora).padStart(2, "0")}:${String(minuto).padStart(2, "0")}`;
    }

    function horaParaMinutos(hora) {
        const partes = String(hora).substring(0, 5).split(":");

        return Number(partes[0]) * 60 + Number(partes[1]);
    }

    // ==========================================
    // MENSAGENS
    // ==========================================

    function mostrarMensagem(texto, tipo = "erro") {
        if (!mensagemAgenda) {
            alert(texto);
            return;
        }

        mensagemAgenda.textContent = texto;
        mensagemAgenda.classList.remove("erro", "sucesso");
        mensagemAgenda.classList.add(tipo);

        mensagemAgenda.style.display = "block";
    }

    function limparMensagem() {
        if (!mensagemAgenda) return;

        mensagemAgenda.textContent = "";
        mensagemAgenda.classList.remove("erro", "sucesso");
        mensagemAgenda.style.display = "none";
    }

    // ==========================================
    // COMUNICAÇÃO COM O PHP
    // ==========================================

    async function requisicao(url, opcoes = {}) {
        const resposta = await fetch(url, {
            ...opcoes,
            credentials: "same-origin",
            headers: {
                ...(opcoes.body ? {
                    "Content-Type": "application/json"
                } : {}),
                ...(opcoes.headers || {})
            }
        });

        let dados;

        try {
            dados = await resposta.json();
        } catch {
            throw new Error(
                "O PHP não retornou JSON válido. Confira agenda_api.php e conexao.php."
            );
        }

        if (resposta.status === 401) {
            window.location.href = "../php/login_teste.php";
            throw new Error("Sua sessão expirou. Entre novamente.");
        }

        if (!resposta.ok || dados.sucesso === false) {
            throw new Error(
                dados.mensagem ||
                "Não foi possível concluir a operação."
            );
        }

        return dados;
    }

    // ==========================================
    // CARREGAR A AGENDA
    // ==========================================

    async function carregarAgenda() {
        if (!corpoAgenda || carregando) return;

        carregando = true;
        limparMensagem();

        corpoAgenda.innerHTML = `
            <tr>
                <td colspan="100">Carregando agenda...</td>
            </tr>
        `;

        try {
            const dados = await requisicao(
                `${API}?data=${encodeURIComponent(dataBanco(dataEscolhida))}`
            );

            funcionarios = dados.funcionarios || [];
            clientes = dados.clientes || [];
            pets = dados.pets || [];
            consultas = dados.consultas || [];
            horariosFuncionarios = dados.horarios || [];

            carregarTutores();
            montarCabecalho();
            montarTabela();
            atualizarTextoData();

        } catch (erro) {
            console.error("Erro ao carregar a agenda:", erro);

            corpoAgenda.innerHTML = `
                <tr>
                    <td colspan="100">Não foi possível carregar a agenda.</td>
                </tr>
            `;

            mostrarMensagem(erro.message);
        } finally {
            carregando = false;
        }
    }

    // ==========================================
    // CABEÇALHO DOS VETERINÁRIOS
    // ==========================================

    function montarCabecalho() {
        const tabela = corpoAgenda?.closest("table");
        const cabecalho = tabela?.querySelector("thead tr");

        if (!cabecalho) return;

        cabecalho.replaceChildren();

        const thHorario = document.createElement("th");
        thHorario.className = "coluna-horario";
        thHorario.textContent = "Horário";
        cabecalho.appendChild(thHorario);

        funcionarios.forEach(funcionario => {
            const th = document.createElement("th");
            th.textContent = funcionario.nome;
            cabecalho.appendChild(th);
        });
    }

    // ==========================================
    // TUTORES E PETS
    // ==========================================

    function carregarTutores() {
        if (!campoTutor) return;

        const tutorAnterior = campoTutor.value;

        campoTutor.replaceChildren();

        const inicial = document.createElement("option");
        inicial.value = "";
        inicial.textContent = "Selecione o tutor";
        campoTutor.appendChild(inicial);

        clientes.forEach(cliente => {
            const opcao = document.createElement("option");

            opcao.value = cliente.id_cliente;
            opcao.textContent = cliente.nome;

            campoTutor.appendChild(opcao);
        });

        if (
            tutorAnterior &&
            clientes.some(cliente =>
                String(cliente.id_cliente) === String(tutorAnterior)
            )
        ) {
            campoTutor.value = tutorAnterior;
        }

        atualizarPetsDoTutor();
    }

    function atualizarPetsDoTutor() {
        if (!campoTutor || !campoPet) return;

        const idCliente = campoTutor.value;
        const petAnterior = campoPet.value;

        campoPet.replaceChildren();

        const inicial = document.createElement("option");
        inicial.value = "";

        if (!idCliente) {
            inicial.textContent = "Selecione primeiro o tutor";
            campoPet.appendChild(inicial);
            campoPet.disabled = true;
            return;
        }

        const petsDoTutor = pets.filter(pet =>
            String(pet.id_cliente) === String(idCliente)
        );

        inicial.textContent = petsDoTutor.length
            ? "Selecione o pet"
            : "Este tutor não possui pets cadastrados";

        campoPet.appendChild(inicial);

        petsDoTutor.forEach(pet => {
            const opcao = document.createElement("option");

            opcao.value = pet.id_pet;
            opcao.textContent = pet.nome_pet;

            campoPet.appendChild(opcao);
        });

        campoPet.disabled = petsDoTutor.length === 0;

        if (
            petAnterior &&
            petsDoTutor.some(pet =>
                String(pet.id_pet) === String(petAnterior)
            )
        ) {
            campoPet.value = petAnterior;
        }
    }

    campoTutor?.addEventListener("change", atualizarPetsDoTutor);

    // ==========================================
    // GERAR HORÁRIOS A PARTIR DA ESCALA
    // ==========================================

    function horariosDoFuncionario(idFuncionario) {
        const escala = horariosFuncionarios.filter(item =>
            String(item.id_funcionario) === String(idFuncionario)
        );

        const resultado = new Set();

        escala.forEach(item => {
            const inicio = horaParaMinutos(item.hora_inicio);
            const fim = horaParaMinutos(item.hora_fim);
            const intervalo = Number(item.intervalo_minutos);

            if (
                !Number.isFinite(inicio) ||
                !Number.isFinite(fim) ||
                !Number.isFinite(intervalo) ||
                intervalo <= 0 ||
                fim <= inicio
            ) {
                return;
            }

            for (
                let minuto = inicio;
                minuto < fim;
                minuto += intervalo
            ) {
                resultado.add(minutosParaHora(minuto));
            }
        });

        return resultado;
    }

    function todosOsHorarios() {
        const resultado = new Set();

        funcionarios.forEach(funcionario => {
            horariosDoFuncionario(funcionario.id_funcionario)
                .forEach(hora => resultado.add(hora));
        });

        return Array.from(resultado).sort(
            (a, b) => horaParaMinutos(a) - horaParaMinutos(b)
        );
    }

    function funcionarioTrabalhaNesseHorario(idFuncionario, horario) {
        return horariosDoFuncionario(idFuncionario).has(horario);
    }

    // ==========================================
    // MONTAR TABELA
    // ==========================================

    function montarTabela() {
        if (!corpoAgenda) return;

        corpoAgenda.replaceChildren();

        if (!funcionarios.length) {
            adicionarLinhaMensagem(
                "Nenhum veterinário ativo foi encontrado."
            );
            return;
        }

        const horarios = todosOsHorarios();

        if (!horarios.length) {
            adicionarLinhaMensagem(
                "Não existem horários de atendimento cadastrados para esta data."
            );
            return;
        }

        horarios.forEach(horario => {
            const linha = document.createElement("tr");

            const celulaHorario = document.createElement("td");
            celulaHorario.className = "coluna-horario";
            celulaHorario.textContent = horario;
            linha.appendChild(celulaHorario);

            funcionarios.forEach(funcionario => {
                const celula = document.createElement("td");

                const consulta = consultas.find(item =>
                    String(item.id_funcionario) ===
                        String(funcionario.id_funcionario) &&
                    String(item.horario || "").substring(0, 5) === horario
                );

                if (consulta) {
                    mostrarConsulta(celula, consulta);
                } else if (
                    funcionarioTrabalhaNesseHorario(
                        funcionario.id_funcionario,
                        horario
                    )
                ) {
                    mostrarHorarioLivre(
                        celula,
                        horario,
                        funcionario.id_funcionario
                    );
                } else {
                    celula.className = "horario-indisponivel";
                    celula.textContent = "—";
                }

                linha.appendChild(celula);
            });

            corpoAgenda.appendChild(linha);
        });
    }

    function adicionarLinhaMensagem(texto) {
        const linha = document.createElement("tr");
        const celula = document.createElement("td");

        celula.colSpan = funcionarios.length + 1;
        celula.textContent = texto;

        linha.appendChild(celula);
        corpoAgenda.appendChild(linha);
    }

    // ==========================================
    // HORÁRIO LIVRE
    // ==========================================

    function mostrarHorarioLivre(celula, horario, idFuncionario) {
        const botao = document.createElement("button");

        botao.type = "button";
        botao.className = "mais";
        botao.textContent = "+";
        botao.title = "Agendar consulta";
        botao.setAttribute("aria-label", `Agendar às ${horario}`);

        botao.addEventListener("click", () => {
            abrirModal(horario, idFuncionario);
        });

        celula.appendChild(botao);
    }

    // ==========================================
    // CONSULTA EXISTENTE
    // ==========================================

    function mostrarConsulta(celula, consulta) {
        const div = document.createElement("div");
        div.className = "consulta";

        const nomePet = document.createElement("strong");
        nomePet.textContent = consulta.nome_pet || "Pet";

        const nomeTutor = document.createElement("span");
        nomeTutor.textContent = consulta.nome_tutor || "Tutor";

        const tipo = document.createElement("span");
        tipo.textContent = consulta.tipo_atendimento || "";

        const motivo = document.createElement("span");
        motivo.textContent = consulta.motivo || "";

        const acoes = document.createElement("div");
        acoes.className = "acoes-consulta";

        const editar = document.createElement("button");
        editar.type = "button";
        editar.className = "editar-consulta";
        editar.textContent = "Editar";

        editar.addEventListener("click", evento => {
            evento.stopPropagation();

            abrirModal(
                String(consulta.horario).substring(0, 5),
                consulta.id_funcionario,
                consulta
            );
        });

        const cancelar = document.createElement("button");
        cancelar.type = "button";
        cancelar.className = "remover-consulta";
        cancelar.textContent = "Cancelar";

        cancelar.addEventListener("click", evento => {
            evento.stopPropagation();
            cancelarConsulta(consulta);
        });
        
const concluir = document.createElement("button");
concluir.type = "button";

if (consulta.status === "Realizada") {
    concluir.className = "concluir-consulta concluida";
    concluir.textContent = "Concluída";
    concluir.disabled = true;
} else {
    concluir.className = "concluir-consulta";
    concluir.textContent = "Concluir";

    concluir.addEventListener("click", async (evento) => {
        evento.stopPropagation();

        const confirmado = confirm(
            `Deseja concluir a consulta de ${consulta.nome_pet || "este pet"}?`
        );

        if (!confirmado) return;

        concluir.disabled = true;

        try {
            const resposta = await requisicao(API, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    acao: "concluir",
                    id_consulta: Number(consulta.id_consulta)
                })
            });

            alert(resposta.mensagem || "Consulta concluída!");

            await carregarAgenda();
        } catch (erro) {
            console.error("Erro ao concluir consulta:", erro);
            alert(erro.message || "Não foi possível concluir a consulta.");
            concluir.disabled = false;
        }
    });
}

// Mantenha os botões existentes e acrescente o novo.
acoes.append(editar, concluir, cancelar);

div.append(nomePet, nomeTutor, tipo, motivo, acoes);
celula.appendChild(div);

        acoes.append(editar, cancelar);
        div.append(nomePet, nomeTutor, tipo, motivo, acoes);

        celula.appendChild(div);
    }

    // ==========================================
    // ABRIR MODAL
    // ==========================================

    function abrirModal(horario, idFuncionario, consulta = null) {
        if (!fundoModal) return;

        horarioSelecionado = horario;
        funcionarioSelecionado = idFuncionario;
        consultaEditando = consulta;

        if (tituloModal) {
            tituloModal.textContent = consulta
                ? "Editar atendimento"
                : "Novo atendimento";
        }

        if (informacaoHorario) {
            const funcionario = funcionarios.find(item =>
                String(item.id_funcionario) === String(idFuncionario)
            );

            informacaoHorario.textContent =
                `${formatarData(dataEscolhida)} às ${horario}` +
                (funcionario ? ` — ${funcionario.nome}` : "");
        }

        if (campoTutor) {
            campoTutor.value = consulta
                ? String(consulta.id_cliente)
                : "";
        }

        atualizarPetsDoTutor();

        if (campoPet) {
            campoPet.value = consulta
                ? String(consulta.id_pet)
                : "";
        }

        if (campoTipo) {
            campoTipo.value = consulta?.tipo_atendimento || "";
        }

        if (campoMotivo) {
            campoMotivo.value = consulta?.motivo || "";
        }

        if (campoObservacoes) {
            campoObservacoes.value = consulta?.observacoes || "";
        }

        if (confirmarAgendamento) {
            confirmarAgendamento.disabled = false;
            confirmarAgendamento.textContent = consulta
                ? "Salvar alterações"
                : "Confirmar agendamento";
        }

        fundoModal.classList.add("aberto");
        fundoModal.setAttribute("aria-hidden", "false");
        document.body.classList.add("modal-aberto");
    }

    // ==========================================
    // FECHAR MODAL
    // ==========================================

    function fecharModalFuncao() {
        fundoModal?.classList.remove("aberto");
        fundoModal?.setAttribute("aria-hidden", "true");
        document.body.classList.remove("modal-aberto");

        horarioSelecionado = null;
        funcionarioSelecionado = null;
        consultaEditando = null;

        if (campoTutor) campoTutor.value = "";

        atualizarPetsDoTutor();

        if (campoTipo) campoTipo.value = "";
        if (campoMotivo) campoMotivo.value = "";
        if (campoObservacoes) campoObservacoes.value = "";

        if (confirmarAgendamento) {
            confirmarAgendamento.disabled = false;
            confirmarAgendamento.textContent = "Confirmar agendamento";
        }
    }

    fecharModal?.addEventListener("click", fecharModalFuncao);

    fundoModal?.addEventListener("click", evento => {
        if (evento.target === fundoModal) {
            fecharModalFuncao();
        }
    });

    // ==========================================
    // SALVAR OU EDITAR CONSULTA
    // ==========================================

    async function salvarConsulta() {
        limparMensagem();

        if (!campoTutor?.value) {
            alert("Selecione o tutor.");
            return;
        }

        if (!campoPet?.value) {
            alert("Selecione um pet do tutor escolhido.");
            return;
        }

        if (!campoTipo?.value) {
            alert("Selecione o tipo de atendimento.");
            return;
        }

        if (!campoMotivo?.value.trim()) {
            alert("Informe o motivo do atendimento.");
            return;
        }

        if (
            !horarioSelecionado ||
            !funcionarioSelecionado
        ) {
            alert("Selecione um horário e um veterinário.");
            return;
        }

        const dados = {
            acao: consultaEditando ? "editar" : "criar",
            id_cliente: Number(campoTutor.value),
            id_pet: Number(campoPet.value),
            id_funcionario: Number(funcionarioSelecionado),
            data_consulta: dataBanco(dataEscolhida),
            hora_consulta: horarioSelecionado,
            tipo_atendimento: campoTipo.value,
            motivo: campoMotivo.value.trim(),
            observacoes: campoObservacoes?.value.trim() || ""
        };

        if (consultaEditando) {
            dados.id_consulta = Number(consultaEditando.id_consulta);
        }

        confirmarAgendamento.disabled = true;

        try {
            const resposta = await requisicao(API, {
                method: "POST",
                body: JSON.stringify(dados)
            });

            fecharModalFuncao();

            mostrarMensagem(
                resposta.mensagem || "Agendamento salvo com sucesso.",
                "sucesso"
            );

            await carregarAgenda();

        } catch (erro) {
            console.error("Erro ao salvar consulta:", erro);
            alert(erro.message);
        } finally {
            if (confirmarAgendamento) {
                confirmarAgendamento.disabled = false;
            }
        }
    }

    confirmarAgendamento?.addEventListener("click", salvarConsulta);

    // ==========================================
    // CANCELAR CONSULTA
    // ==========================================

    async function cancelarConsulta(consulta) {
        const confirmado = confirm(
            `Deseja realmente cancelar a consulta de ${consulta.nome_pet || "este pet"}?`
        );

        if (!confirmado) return;

        try {
            const resposta = await requisicao(API, {
                method: "POST",
                body: JSON.stringify({
                    acao: "cancelar",
                    id_consulta: Number(consulta.id_consulta)
                })
            });

            mostrarMensagem(
                resposta.mensagem || "Consulta cancelada.",
                "sucesso"
            );

            await carregarAgenda();

        } catch (erro) {
            console.error("Erro ao cancelar consulta:", erro);
            alert(erro.message);
        }
    }

    // ==========================================
    // CALENDÁRIO
    // ==========================================

    function atualizarTextoData() {
        if (textoData) {
            textoData.textContent = formatarData(dataEscolhida);
        }

        if (mesAtual) {
            mesAtual.textContent = meses[dataVisualizada.getMonth()];
        }

        if (anoAtual) {
            anoAtual.textContent = dataVisualizada.getFullYear();
        }
    }

    function criarCalendario() {
        if (!diasCalendario) return;

        diasCalendario.replaceChildren();

        const ano = dataVisualizada.getFullYear();
        const mes = dataVisualizada.getMonth();

        const primeiroDia = new Date(ano, mes, 1).getDay();
        const ultimoDia = new Date(ano, mes + 1, 0).getDate();

        mesAtual.textContent = meses[mes];
        anoAtual.textContent = ano;

        // Espaços anteriores ao primeiro dia do mês.
        for (let i = 0; i < primeiroDia; i++) {
            const espaco = document.createElement("span");
            espaco.className = "dia outro-mes";
            espaco.setAttribute("aria-hidden", "true");

            diasCalendario.appendChild(espaco);
        }

        for (let numero = 1; numero <= ultimoDia; numero++) {
            const botao = document.createElement("button");

            botao.type = "button";
            botao.className = "dia";
            botao.textContent = numero;

            const dataDia = new Date(ano, mes, numero);

            if (mesmoDia(dataDia, new Date())) {
                botao.classList.add("hoje");
            }

            if (mesmoDia(dataDia, dataEscolhida)) {
                botao.classList.add("selecionado");
            }

            botao.addEventListener("click", async () => {
                dataEscolhida = new Date(dataDia);
                dataEscolhida.setHours(0, 0, 0, 0);
                dataVisualizada = new Date(dataEscolhida);

                fecharCalendario();
                criarCalendario();
                atualizarTextoData();

                await carregarAgenda();
            });

            diasCalendario.appendChild(botao);
        }

        atualizarTextoData();
    }

    function abrirCalendario() {
        calendario?.classList.add("aberto");
        botaoData?.classList.add("aberto");
        botaoData?.setAttribute("aria-expanded", "true");
    }

    function fecharCalendario() {
        calendario?.classList.remove("aberto");
        botaoData?.classList.remove("aberto");
        botaoData?.setAttribute("aria-expanded", "false");
    }

    botaoData?.addEventListener("click", evento => {
        evento.stopPropagation();

        if (calendario?.classList.contains("aberto")) {
            fecharCalendario();
        } else {
            abrirCalendario();
        }
    });

    calendario?.addEventListener("click", evento => {
        evento.stopPropagation();
    });

    mesAnterior?.addEventListener("click", evento => {
        evento.stopPropagation();

        dataVisualizada = new Date(
            dataVisualizada.getFullYear(),
            dataVisualizada.getMonth() - 1,
            1
        );

        criarCalendario();
    });

    proximoMes?.addEventListener("click", evento => {
        evento.stopPropagation();

        dataVisualizada = new Date(
            dataVisualizada.getFullYear(),
            dataVisualizada.getMonth() + 1,
            1
        );

        criarCalendario();
    });

    // ==========================================
    // MENU LATERAL
    // ==========================================

    function abrirMenuLateral() {
        menuLateral?.classList.add("aberto", "ativo");
        fundoMenu?.classList.add("aberto", "ativo");

        menuLateral?.setAttribute("aria-hidden", "false");
        abrirMenu?.setAttribute("aria-expanded", "true");

        document.body.style.overflow = "hidden";
    }

    function fecharMenuLateral() {
        menuLateral?.classList.remove("aberto", "ativo");
        fundoMenu?.classList.remove("aberto", "ativo");

        menuLateral?.setAttribute("aria-hidden", "true");
        abrirMenu?.setAttribute("aria-expanded", "false");

        document.body.style.overflow = "";
    }

    abrirMenu?.addEventListener("click", abrirMenuLateral);
    fecharMenu?.addEventListener("click", fecharMenuLateral);
    fundoMenu?.addEventListener("click", fecharMenuLateral);

    // ==========================================
    // DROPDOWN DO CARGO
    // ==========================================

    function alternarCargo() {
        if (!cargoUsuario || !botaoDrop) return;

        const abrir = cargoUsuario.hidden;

        cargoUsuario.hidden = !abrir;
        cargoUsuario.style.display = abrir ? "block" : "none";

        cargoUsuario.classList.toggle("aberto", abrir);
        botaoDrop.classList.toggle("aberto", abrir);

        botaoDrop.setAttribute("aria-expanded", String(abrir));
    }

    botaoDrop?.addEventListener("click", alternarCargo);

    // ==========================================
    // SAIR
    // ==========================================

    botaoSair?.addEventListener("click", evento => {
        evento.preventDefault();
        window.location.href = "../php/sair.php";
    });

    // ==========================================
    // CLIQUE FORA E TECLA ESC
    // ==========================================

    document.addEventListener("click", evento => {
        if (
            calendario &&
            !calendario.contains(evento.target) &&
            evento.target !== botaoData &&
            !botaoData?.contains(evento.target)
        ) {
            fecharCalendario();
        }

        if (
            cargoUsuario &&
            botaoDrop &&
            !cargoUsuario.contains(evento.target) &&
            !botaoDrop.contains(evento.target)
        ) {
            cargoUsuario.hidden = true;
            cargoUsuario.style.display = "none";
            cargoUsuario.classList.remove("aberto");
            botaoDrop.classList.remove("aberto");
            botaoDrop.setAttribute("aria-expanded", "false");
        }
    });

    document.addEventListener("keydown", evento => {
        if (evento.key === "Escape") {
            fecharModalFuncao();
            fecharMenuLateral();
            fecharCalendario();

            if (cargoUsuario && botaoDrop) {
                cargoUsuario.hidden = true;
                cargoUsuario.style.display = "none";
                cargoUsuario.classList.remove("aberto");
                botaoDrop.classList.remove("aberto");
                botaoDrop.setAttribute("aria-expanded", "false");
            }
        }
    });

    // ==========================================
    // INICIALIZAÇÃO
    // ==========================================

    if (cargoUsuario) {
        cargoUsuario.hidden = true;
        cargoUsuario.style.display = "none";
    }

    atualizarTextoData();
    criarCalendario();
    carregarAgenda();
});
