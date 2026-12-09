"use strict";

document.addEventListener("DOMContentLoaded", () => {
    const API = "../php/agenda_cliente_api.php";
    const $ = (id) => document.getElementById(id);

    const meses = [
        "Janeiro", "Fevereiro", "Março", "Abril",
        "Maio", "Junho", "Julho", "Agosto",
        "Setembro", "Outubro", "Novembro", "Dezembro"
    ];

    const hoje = new Date();
    hoje.setHours(0, 0, 0, 0);

    let dataSelecionada = new Date(hoje);
    let dataCalendario = new Date(
        hoje.getFullYear(),
        hoje.getMonth(),
        1
    );

    let horarioSelecionado = null;
    let pets = [];
    let horariosDisponiveis = [];
    let horariosOcupados = [];

    function dataISO(data) {
        const ano = data.getFullYear();
        const mes = String(data.getMonth() + 1).padStart(2, "0");
        const dia = String(data.getDate()).padStart(2, "0");

        return `${ano}-${mes}-${dia}`;
    }

    // Formata a data como DD/MM/AA.
    function formatarData(data) {
        const dia = String(data.getDate()).padStart(2, "0");
        const mes = String(data.getMonth() + 1).padStart(2, "0");
        const ano = String(data.getFullYear()).slice(-2);

        return `${dia}/${mes}/${ano}`;
    }

    function mostrarMensagem(texto = "", tipo = "") {
        const elemento = $("mensagemAgenda");
        if (!elemento) return;

        elemento.textContent = texto;
        elemento.className = "mensagem-agenda";

        if (tipo) {
            elemento.classList.add(tipo);
        }
    }

    async function requisitarAPI(url, opcoes = {}) {
        let resposta;

        try {
            resposta = await fetch(url, {
                credentials: "same-origin",
                cache: "no-store",
                ...opcoes,
                headers: {
                    Accept: "application/json",
                    ...(opcoes.body
                        ? { "Content-Type": "application/json" }
                        : {}),
                    ...(opcoes.headers || {})
                }
            });
        } catch {
            throw new Error("Não foi possível conectar ao servidor.");
        }

        let dados;

        try {
            dados = await resposta.json();
        } catch {
            throw new Error(
                "O servidor não retornou JSON válido. Confira os erros do PHP."
            );
        }

        if (!resposta.ok || dados.sucesso === false) {
            if (resposta.status === 401) {
                window.location.href = "login_cliente.php";
                throw new Error("Sua sessão expirou.");
            }

            throw new Error(
                dados.erro || "Não foi possível concluir a operação."
            );
        }

        return dados;
    }

    /* =====================================================
       CALENDÁRIO
    ===================================================== */

    function renderizarCalendario() {
        const container = $("diasCalendario");
        if (!container) return;

        container.replaceChildren();

        if ($("mesAtual")) {
            $("mesAtual").textContent = meses[dataCalendario.getMonth()];
        }

        if ($("anoAtual")) {
            $("anoAtual").textContent = dataCalendario.getFullYear();
        }

        const ano = dataCalendario.getFullYear();
        const mes = dataCalendario.getMonth();
        const primeiroDia = new Date(ano, mes, 1).getDay();
        const quantidadeDias = new Date(ano, mes + 1, 0).getDate();

        for (let i = 0; i < primeiroDia; i++) {
            const vazio = document.createElement("span");
            vazio.className = "dia outro-mes";
            vazio.setAttribute("aria-hidden", "true");
            container.appendChild(vazio);
        }

        for (let dia = 1; dia <= quantidadeDias; dia++) {
            const data = new Date(ano, mes, dia);
            data.setHours(0, 0, 0, 0);

            const botao = document.createElement("button");
            botao.type = "button";
            botao.className = "dia";
            botao.textContent = dia;

            const iso = dataISO(data);

            if (iso === dataISO(hoje)) {
                botao.classList.add("hoje");
            }

            if (iso === dataISO(dataSelecionada)) {
                botao.classList.add("selecionado");
                botao.setAttribute("aria-pressed", "true");
            } else {
                botao.setAttribute("aria-pressed", "false");
            }

            if (iso < dataISO(hoje) || data.getDay() === 0) {
                botao.disabled = true;
                botao.classList.add("desabilitado");
            }

            botao.addEventListener("click", async () => {
                dataSelecionada = data;
                dataCalendario = new Date(ano, mes, 1);

                fecharCalendario();
                atualizarTextoData();
                renderizarCalendario();

                await carregarAgenda();
            });

            container.appendChild(botao);
        }
    }
function atualizarTextoData() {
    const textoData = document.getElementById("textoData");

    if (!textoData) return;

    const dia = String(dataSelecionada.getDate()).padStart(2, "0");
    const mes = String(dataSelecionada.getMonth() + 1).padStart(2, "0");
    const ano = String(dataSelecionada.getFullYear()).slice(-2);

    textoData.textContent = `${dia}/${mes}/${ano}`;
}

    function abrirCalendario() {
        if (!$("calendario")) return;

        $("calendario").classList.add("aberto");

        if ($("botaoData")) {
            $("botaoData").setAttribute("aria-expanded", "true");
        }
    }

    function fecharCalendario() {
        if ($("calendario")) {
            $("calendario").classList.remove("aberto");
        }

        if ($("botaoData")) {
            $("botaoData").setAttribute("aria-expanded", "false");
        }
    }

    $("botaoData")?.addEventListener("click", (evento) => {
        evento.preventDefault();
        evento.stopPropagation();

        if ($("calendario")?.classList.contains("aberto")) {
            fecharCalendario();
        } else {
            abrirCalendario();
        }
    });

    $("calendario")?.addEventListener("click", (evento) => {
        evento.stopPropagation();
    });

    $("mesAnterior")?.addEventListener("click", (evento) => {
        evento.preventDefault();

        dataCalendario.setMonth(dataCalendario.getMonth() - 1);
        renderizarCalendario();
    });

    $("proximoMes")?.addEventListener("click", (evento) => {
        evento.preventDefault();

        dataCalendario.setMonth(dataCalendario.getMonth() + 1);
        renderizarCalendario();
    });

    document.addEventListener("click", (evento) => {
        const calendario = $("calendario");
        const botaoData = $("botaoData");

        if (
            calendario &&
            botaoData &&
            !calendario.contains(evento.target) &&
            !botaoData.contains(evento.target)
        ) {
            fecharCalendario();
        }
    });

    /* =====================================================
       PETS DO CLIENTE
    ===================================================== */

    function preencherPets() {
        const select = $("pet");
        if (!select) return;

        select.replaceChildren();

        const inicial = document.createElement("option");
        inicial.value = "";
        inicial.textContent = pets.length
            ? "Selecione seu pet"
            : "Você ainda não possui pets cadastrados";

        select.appendChild(inicial);

        pets.forEach((animal) => {
            const opcao = document.createElement("option");
            opcao.value = animal.id_pet;
            opcao.textContent = animal.nome;
            select.appendChild(opcao);
        });

        select.disabled = pets.length === 0;
    }

    /* =====================================================
       CARREGAR AGENDA
    ===================================================== */

    async function carregarAgenda() {
        const corpo = $("corpoAgenda");
        if (!corpo) return;

        corpo.replaceChildren();

        const linhaCarregando = document.createElement("tr");
        const celulaCarregando = document.createElement("td");
        celulaCarregando.colSpan = 2;
        celulaCarregando.textContent = "Carregando agenda...";
        linhaCarregando.appendChild(celulaCarregando);
        corpo.appendChild(linhaCarregando);

        mostrarMensagem();

        try {
            const dados = await requisitarAPI(
                `${API}?data=${encodeURIComponent(dataISO(dataSelecionada))}`
            );

            pets = Array.isArray(dados.pets) ? dados.pets : [];

            horariosDisponiveis = Array.isArray(dados.horarios)
                ? dados.horarios
                : [];

            horariosOcupados = Array.isArray(dados.ocupados)
                ? dados.ocupados.map((hora) => String(hora).slice(0, 5))
                : [];

            preencherPets();
            renderizarAgenda();
        } catch (erro) {
            corpo.replaceChildren();

            const linha = document.createElement("tr");
            const celula = document.createElement("td");
            celula.colSpan = 2;
            celula.textContent = erro.message;

            linha.appendChild(celula);
            corpo.appendChild(linha);

            mostrarMensagem(erro.message, "erro");
        }
    }

    function renderizarAgenda() {
        const corpo = $("corpoAgenda");
        if (!corpo) return;

        corpo.replaceChildren();

        const horarios = [...new Set(
            horariosDisponiveis.map((hora) => String(hora).slice(0, 5))
        )].sort();

        if (horarios.length === 0) {
            const linha = document.createElement("tr");
            const celula = document.createElement("td");
            celula.colSpan = 2;
            celula.textContent =
                "Não há horários disponíveis para esta data.";

            linha.appendChild(celula);
            corpo.appendChild(linha);
            return;
        }

        horarios.forEach((hora) => {
            const linha = document.createElement("tr");

            const celulaHora = document.createElement("td");
            celulaHora.textContent = hora;

            const celulaDisponibilidade = document.createElement("td");
            const ocupado = horariosOcupados.includes(hora);

            const botao = document.createElement("button");
            botao.type = "button";

            if (ocupado) {
                botao.className = "botao-ocupado";
                botao.textContent = "Ocupado";
                botao.disabled = true;
                botao.setAttribute("aria-label", `Horário ${hora} ocupado`);
            } else {
                botao.className = "botao-disponivel";
                botao.textContent = "+";
                botao.setAttribute("aria-label", `Agendar para ${hora}`);

                botao.addEventListener("click", () => abrirModal(hora));
            }

            celulaDisponibilidade.appendChild(botao);
            linha.append(celulaHora, celulaDisponibilidade);
            corpo.appendChild(linha);
        });
    }

    /* =====================================================
       MODAL DE AGENDAMENTO
    ===================================================== */

    function abrirModal(hora) {
        if (!pets.length) {
            mostrarMensagem(
                "Cadastre um pet antes de realizar um agendamento.",
                "erro"
            );
            return;
        }

        horarioSelecionado = hora;

        $("formAgendamento")?.reset();
        preencherPets();

        if ($("modalData")) {
            $("modalData").textContent = formatarData(dataSelecionada);
        }

        if ($("modalHorario")) {
            $("modalHorario").textContent = hora;
        }

        $("fundoModal")?.classList.add("aberto");
        $("fundoModal")?.setAttribute("aria-hidden", "false");
        document.body.classList.add("modal-aberto");

        $("pet")?.focus();
    }

    function fecharModal() {
        $("fundoModal")?.classList.remove("aberto");
        $("fundoModal")?.setAttribute("aria-hidden", "true");
        document.body.classList.remove("modal-aberto");

        horarioSelecionado = null;
    }

    $("fecharModal")?.addEventListener("click", fecharModal);

    $("fundoModal")?.addEventListener("click", (evento) => {
        if (evento.target === $("fundoModal")) {
            fecharModal();
        }
    });

    $("formAgendamento")?.addEventListener("submit", async (evento) => {
        evento.preventDefault();

        if (!horarioSelecionado) {
            mostrarMensagem("Selecione um horário disponível.", "erro");
            return;
        }

        const idPet = Number($("pet")?.value || 0);

        if (!idPet) {
            mostrarMensagem("Selecione seu pet.", "erro");
            return;
        }

        const botao = $("confirmarAgendamento");
        const textoOriginal = botao?.textContent || "Confirmar agendamento";

        if (botao) {
            botao.disabled = true;
            botao.textContent = "Agendando...";
        }

        const dados = {
            acao: "criar",
            id_pet: idPet,
            data: dataISO(dataSelecionada),
            horario: horarioSelecionado,
            tipo: $("tipoAtendimento")?.value || "Consulta",
            motivo: $("motivo")?.value.trim() || "",
            observacoes: $("observacoes")?.value.trim() || ""
        };

        try {
            const resposta = await requisitarAPI(API, {
                method: "POST",
                body: JSON.stringify(dados)
            });

            fecharModal();

            mostrarMensagem(
                resposta.mensagem || "Agendamento realizado com sucesso!",
                "sucesso"
            );

            await carregarAgenda();
        } catch (erro) {
            mostrarMensagem(erro.message, "erro");

            // Atualiza a disponibilidade caso outra pessoa tenha
            // reservado o mesmo horário antes da confirmação.
            await carregarAgenda();
        } finally {
            if (botao) {
                botao.disabled = false;
                botao.textContent = textoOriginal;
            }
        }
    });

    /* =====================================================
       INICIALIZAÇÃO
    ===================================================== */

    atualizarTextoData();
    renderizarCalendario();
    carregarAgenda();
});
