
"use strict";


document.addEventListener("DOMContentLoaded", function () {

    const API = "../php/dashboard_cliente_api.php";

    const meses = [
        "Janeiro", "Fevereiro", "Março", "Abril",
        "Maio", "Junho", "Julho", "Agosto",
        "Setembro", "Outubro", "Novembro", "Dezembro"
    ];

    const botaoData = document.getElementById("botaoData");
    const calendario = document.getElementById("calendario");
    const textoData = document.getElementById("textoData");
    const mesAtual = document.getElementById("mesAtual");
    const anoAtual = document.getElementById("anoAtual");
    const diasCalendario = document.getElementById("diasCalendario");
    const mesAnterior = document.getElementById("mesAnterior");
    const proximoMes = document.getElementById("proximoMes");

    const campoBusca = document.getElementById("buscarPets");
    const listaConsultas = document.getElementById("listaConsultas");
    const tituloConsultas = document.getElementById("tituloConsultas");

    const hoje = new Date();

    let dataEscolhida = new Date(
        hoje.getFullYear(),
        hoje.getMonth(),
        hoje.getDate()
    );

    let dataVisualizada = new Date(dataEscolhida);
    let filtroDataAtivo = false;
    let carregandoConsultas = false;
    let mensagemErroAPI = "";
    let consultasCarregadas = [];
    let numeroRequisicao = 0;

    /* =====================================================
       FORMATAÇÃO DE DATAS
       ===================================================== */

    function formatarData(data) {
        const dia = String(data.getDate()).padStart(2, "0");
        const mes = String(data.getMonth() + 1).padStart(2, "0");
        const ano = data.getFullYear();

        return `${dia}/${mes}/${ano}`;
    }

    function formatarDataBanco(data) {
        const ano = data.getFullYear();
        const mes = String(data.getMonth() + 1).padStart(2, "0");
        const dia = String(data.getDate()).padStart(2, "0");

        return `${ano}-${mes}-${dia}`;
    }

    function formatarDataDaAPI(valor) {
        if (!valor) return "--/--/----";

        const partes = String(valor)
            .substring(0, 10)
            .split("-");

        if (partes.length !== 3) {
            return "--/--/----";
        }

        return `${partes[2]}/${partes[1]}/${partes[0]}`;
    }

    function mesmaData(data1, data2) {
        return (
            data1.getDate() === data2.getDate() &&
            data1.getMonth() === data2.getMonth() &&
            data1.getFullYear() === data2.getFullYear()
        );
    }

    /* =====================================================
       ABRIR E FECHAR CALENDÁRIO
       ===================================================== */

    function abrirCalendario() {
        if (!calendario || !botaoData) return;

        calendario.classList.add("aberto");
        botaoData.classList.add("aberto");
        botaoData.setAttribute("aria-expanded", "true");
    }

    function fecharCalendario() {
        if (!calendario || !botaoData) return;

        calendario.classList.remove("aberto");
        botaoData.classList.remove("aberto");
        botaoData.setAttribute("aria-expanded", "false");
    }

    if (botaoData) {
        botaoData.addEventListener("click", function (evento) {
            evento.preventDefault();
            evento.stopPropagation();

            if (calendario?.classList.contains("aberto")) {
                fecharCalendario();
            } else {
                abrirCalendario();
            }
        });
    }

    if (calendario) {
        calendario.addEventListener("click", function (evento) {
            evento.stopPropagation();
        });
    }

    document.addEventListener("click", function (evento) {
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
       SELECIONAR DATA
       ===================================================== */

    function selecionarData(data) {

        dataEscolhida = new Date(
            data.getFullYear(),
            data.getMonth(),
            data.getDate()
        );

        dataVisualizada = new Date(dataEscolhida);
        filtroDataAtivo = true;

        if (textoData) {
            textoData.textContent = formatarData(dataEscolhida);
        }

        criarCalendario();
        fecharCalendario();

        carregarConsultas(dataEscolhida);
    }

    /* =====================================================
       CONSTRUIR CALENDÁRIO
       ===================================================== */

    function criarCalendario() {
        if (!diasCalendario || !mesAtual || !anoAtual) {
            return;
        }

        diasCalendario.replaceChildren();

        const ano = dataVisualizada.getFullYear();
        const mes = dataVisualizada.getMonth();

        mesAtual.textContent = meses[mes];
        anoAtual.textContent = ano;

        const primeiroDia = new Date(ano, mes, 1).getDay();
        const ultimoDia = new Date(ano, mes + 1, 0).getDate();
        const ultimoDiaAnterior = new Date(ano, mes, 0).getDate();

        // Dias do mês anterior.
        for (let i = primeiroDia - 1; i >= 0; i--) {
            const dia = document.createElement("span");

            dia.className = "dia outro-mes";
            dia.textContent = ultimoDiaAnterior - i;

            diasCalendario.appendChild(dia);
        }

        // Dias do mês atual.
        for (let numero = 1; numero <= ultimoDia; numero++) {
            const dia = document.createElement("button");

            dia.type = "button";
            dia.className = "dia";
            dia.textContent = numero;

            dia.setAttribute(
                "aria-label",
                `${numero} de ${meses[mes]} de ${ano}`
            );

            const dataDia = new Date(ano, mes, numero);

            if (mesmaData(dataDia, hoje)) {
                dia.classList.add("hoje");
            }

            if (mesmaData(dataDia, dataEscolhida)) {
                dia.classList.add("selecionado");
                dia.setAttribute("aria-pressed", "true");
            } else {
                dia.setAttribute("aria-pressed", "false");
            }

            dia.addEventListener("click", function (evento) {
                evento.preventDefault();
                evento.stopPropagation();

                selecionarData(dataDia);
            });

            diasCalendario.appendChild(dia);
        }

        // Completa a última semana.
        const totalCelulas = primeiroDia + ultimoDia;
        const restantes = (7 - (totalCelulas % 7)) % 7;

        for (let numero = 1; numero <= restantes; numero++) {
            const dia = document.createElement("span");

            dia.className = "dia outro-mes";
            dia.textContent = numero;

            diasCalendario.appendChild(dia);
        }
    }

    /* =====================================================
       NAVEGAÇÃO ENTRE MESES
       ===================================================== */

    mesAnterior?.addEventListener("click", function (evento) {
        evento.preventDefault();
        evento.stopPropagation();

        dataVisualizada = new Date(
            dataVisualizada.getFullYear(),
            dataVisualizada.getMonth() - 1,
            1
        );

        criarCalendario();
    });

    proximoMes?.addEventListener("click", function (evento) {
        evento.preventDefault();
        evento.stopPropagation();

        dataVisualizada = new Date(
            dataVisualizada.getFullYear(),
            dataVisualizada.getMonth() + 1,
            1
        );

        criarCalendario();
    });

    /* =====================================================
       MENSAGENS DA TABELA
       ===================================================== */

    function mostrarMensagemTabela(mensagem) {
        if (!listaConsultas) return;

        listaConsultas.replaceChildren();

        const linha = document.createElement("tr");
        linha.className = "linha-sem-resultado";

        const celula = document.createElement("td");
        celula.colSpan = 3;
        celula.className = "consulta-vazia";
        celula.textContent = mensagem;

        linha.appendChild(celula);
        listaConsultas.appendChild(linha);
    }

    /* =====================================================
       FILTRAR CONSULTAS
       ===================================================== */

    function filtrarConsultas() {
        if (!listaConsultas) return;

        if (mensagemErroAPI) {
            mostrarMensagemTabela(mensagemErroAPI);
            return;
        }

        if (carregandoConsultas) {
            mostrarMensagemTabela("Carregando consultas...");
            return;
        }

        const termo = (campoBusca?.value || "")
            .trim()
            .toLocaleLowerCase("pt-BR");

        const linhas = Array.from(
            listaConsultas.querySelectorAll("tr")
        ).filter(function (linha) {
            return (
                !linha.classList.contains("linha-sem-resultado") &&
                linha.querySelectorAll("td").length === 3
            );
        });

        let encontradas = 0;

        linhas.forEach(function (linha) {
            const texto = linha.textContent
                .toLocaleLowerCase("pt-BR");

            const mostrar = texto.includes(termo);

            linha.hidden = !mostrar;

            if (mostrar) {
                encontradas++;
            }
        });

        let linhaMensagem = listaConsultas.querySelector(
            ".linha-sem-resultado"
        );

        if (encontradas === 0) {
            if (!linhaMensagem) {
                linhaMensagem = document.createElement("tr");
                linhaMensagem.className = "linha-sem-resultado";

                const celula = document.createElement("td");
                celula.colSpan = 3;
                celula.className = "consulta-vazia";

                linhaMensagem.appendChild(celula);
                listaConsultas.appendChild(linhaMensagem);
            }

            const celula = linhaMensagem.querySelector("td");

            if (celula) {
                celula.textContent = termo
                    ? "Nenhuma consulta corresponde à sua busca."
                    : filtroDataAtivo
                    ? "Nenhuma consulta encontrada para esta data."
                    : "Nenhuma consulta encontrada.";
            }

            linhaMensagem.hidden = false;
        } else {
            linhaMensagem?.remove();
        }
    }

    /* =====================================================
       RENDERIZAR CONSULTAS DO CLIENTE
       ===================================================== */

    function renderizarConsultas(consultas) {
        if (!listaConsultas) return;

        listaConsultas.replaceChildren();

        consultasCarregadas = Array.isArray(consultas)
            ? consultas
            : [];

        if (consultasCarregadas.length === 0) {
            mostrarMensagemTabela(
                "Nenhuma consulta encontrada para esta data."
            );
            return;
        }

        consultasCarregadas.forEach(function (consulta) {
            const linha = document.createElement("tr");

            // COLUNA 1: DATA E HORÁRIO
            const colunaData = document.createElement("td");
            colunaData.className = "consulta-data-horario";

            colunaData.dataset.data =
                consulta.data_consulta || "";

            colunaData.dataset.horario =
                consulta.hora_consulta || "";

            const dataTexto = document.createElement("span");
            dataTexto.className = "consulta-data";

            dataTexto.textContent = formatarDataDaAPI(
                consulta.data_consulta
            );

            const horarioTexto = document.createElement("span");
            horarioTexto.className = "consulta-horario";

            horarioTexto.textContent =
                consulta.hora_consulta || "A definir";

            colunaData.appendChild(dataTexto);
            colunaData.appendChild(horarioTexto);

            // COLUNA 2: PET
            const colunaPet = document.createElement("td");

            colunaPet.textContent =
                consulta.nome_pet || "Não informado";

            // COLUNA 3: SERVIÇO
            const colunaServico = document.createElement("td");

            const destaque = document.createElement("span");
            destaque.className = "servico-destaque";

            destaque.textContent =
                consulta.servico ||
                consulta.tipo_atendimento ||
                consulta.motivo ||
                "Consulta";

            colunaServico.appendChild(destaque);

            linha.appendChild(colunaData);
            linha.appendChild(colunaPet);
            linha.appendChild(colunaServico);

            listaConsultas.appendChild(linha);
        });

        filtrarConsultas();
    }

    /* =====================================================
       ATUALIZAR INDICADORES DOS CARDS COM DADOS DA API
       ===================================================== */

    function atualizarIndicadores(indicadores) {
        if (!indicadores) return;

        const valores = {
            valorPets: indicadores.meus_pets,
            valorConsultasAgendadas: indicadores.consultas_agendadas,
            valorConsultasRealizadas: indicadores.consultas_realizadas,
            valorAtualizacoes: indicadores.atualizacoes_prontuarios
        };

        Object.entries(valores).forEach(([id, valor]) => {
            const elemento = document.getElementById(id);
            if (elemento && Number.isFinite(Number(valor))) {
                elemento.textContent = String(Number(valor));
            }
        });
    }

    /* =====================================================
       CARREGAR CONSULTAS DO CLIENTE
       ===================================================== */

    async function carregarConsultas(data) {
        if (!listaConsultas) return;

        const requisicaoAtual = ++numeroRequisicao;
        const dataBanco = formatarDataBanco(data);

        carregandoConsultas = true;
        mensagemErroAPI = "";

     if (tituloConsultas) {
    tituloConsultas.textContent = "Próximas Consultas";
    console.log("Título atualizado:", tituloConsultas.textContent);
}
        mostrarMensagemTabela("Carregando consultas...");

        try {
            const resposta = await fetch(
                `${API}?data=${encodeURIComponent(dataBanco)}`,
                {
                    method: "GET",
                    headers: {
                        Accept: "application/json"
                    },
                    credentials: "same-origin",
                    cache: "no-store",
                    redirect: "error"
                }
            );

            if (requisicaoAtual !== numeroRequisicao) {
                return;
            }

            if (resposta.status === 401) {
                throw new Error(
                    "Sua sessão de cliente não está ativa. " +
                    "Entre novamente na sua conta."
                );
            }

            if (!resposta.ok) {
                throw new Error(
                    `Erro ao carregar consultas (HTTP ${resposta.status}).`
                );
            }

            const resultado = await resposta.json();

            if (requisicaoAtual !== numeroRequisicao) {
                return;
            }

            if (resultado.sucesso !== true) {
                throw new Error(
                    resultado.mensagem ||
                    "Não foi possível carregar as consultas."
                );
            }

            carregandoConsultas = false;
            mensagemErroAPI = "";

            atualizarIndicadores(resultado.indicadores);
            renderizarConsultas(resultado.consultas);

        } catch (erro) {
            if (requisicaoAtual !== numeroRequisicao) {
                return;
            }

            console.error(
                "Erro ao carregar consultas do cliente:",
                erro
            );

            carregandoConsultas = false;

            mensagemErroAPI =
                erro.message || "Erro ao conectar com o servidor.";

            mostrarMensagemTabela(mensagemErroAPI);
        }
    }

    /* =====================================================
       CAMPO DE PESQUISA
       ===================================================== */

    campoBusca?.addEventListener("input", filtrarConsultas);

    /* =====================================================
       TECLA ESCAPE
       ===================================================== */

    document.addEventListener("keydown", function (evento) {
        if (evento.key === "Escape") {
            fecharCalendario();

            if (typeof esconderMenu === "function") {
                esconderMenu();
            }
        }
    });

    /* =====================================================
       INICIALIZAÇÃO
       ===================================================== */

    if (textoData) {
        textoData.textContent = formatarData(dataEscolhida);
    }

    botaoData?.setAttribute("aria-expanded", "false");

    criarCalendario();

    // Carrega as consultas do dia atual.
    carregarConsultas(dataEscolhida);

});
