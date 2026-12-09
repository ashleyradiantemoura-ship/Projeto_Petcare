"use strict";

document.addEventListener("DOMContentLoaded", function () {

    // ======================================================
    // CONFIGURAÇÕES
    // ======================================================

    const API = "../php/dashboard_funcionario_api.php";

    // ======================================================
    // MENU LATERAL
    // ======================================================

    const menuLateral = document.getElementById("menuLateral");
    const fundoMenu = document.getElementById("fundoMenu");
    const abrirMenu = document.getElementById("abrirMenu");
    const fecharMenu = document.getElementById("fecharMenu");

    function mostrarMenu() {
        if (!menuLateral || !fundoMenu) return;

        menuLateral.classList.add("aberto");
        fundoMenu.classList.add("aberto");
        document.body.style.overflow = "hidden";

        abrirMenu?.setAttribute("aria-expanded", "true");
    }

    function esconderMenu() {
        if (!menuLateral || !fundoMenu) return;

        menuLateral.classList.remove("aberto");
        fundoMenu.classList.remove("aberto");
        document.body.style.overflow = "";

        abrirMenu?.setAttribute("aria-expanded", "false");
    }

    abrirMenu?.addEventListener("click", mostrarMenu);
    fecharMenu?.addEventListener("click", esconderMenu);
    fundoMenu?.addEventListener("click", esconderMenu);

    // ======================================================
    // ELEMENTOS DO CALENDÁRIO
    // ======================================================

    const meses = [
        "Janeiro",
        "Fevereiro",
        "Março",
        "Abril",
        "Maio",
        "Junho",
        "Julho",
        "Agosto",
        "Setembro",
        "Outubro",
        "Novembro",
        "Dezembro"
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

    // ======================================================
    // FORMATAÇÃO DE DATAS
    // ======================================================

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

    function mesmaData(data1, data2) {
        return (
            data1.getDate() === data2.getDate() &&
            data1.getMonth() === data2.getMonth() &&
            data1.getFullYear() === data2.getFullYear()
        );
    }

    // ======================================================
    // ABRIR E FECHAR CALENDÁRIO
    // ======================================================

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

    botaoData?.addEventListener("click", function (evento) {
        evento.preventDefault();
        evento.stopPropagation();

        if (calendario?.classList.contains("aberto")) {
            fecharCalendario();
        } else {
            abrirCalendario();
        }
    });

    calendario?.addEventListener("click", function (evento) {
        evento.stopPropagation();
    });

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

    // ======================================================
    // CONSTRUIR CALENDÁRIO
    // ======================================================

    function criarCalendario() {
        if (!diasCalendario || !mesAtual || !anoAtual) return;

        diasCalendario.innerHTML = "";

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
            }

            dia.addEventListener("click", async function () {
                dataEscolhida = new Date(dataDia);
                dataVisualizada = new Date(dataDia);

                filtroDataAtivo = true;

                if (textoData) {
                    textoData.textContent = formatarData(dataEscolhida);
                }

                criarCalendario();
                fecharCalendario();

                await carregarConsultas(dataEscolhida);
            });

            diasCalendario.appendChild(dia);
        }

        // Completar a última semana visual do calendário.
        const totalCelulas = primeiroDia + ultimoDia;
        const celulasRestantes = (7 - (totalCelulas % 7)) % 7;

        for (let numero = 1; numero <= celulasRestantes; numero++) {
            const dia = document.createElement("span");

            dia.className = "dia outro-mes";
            dia.textContent = numero;

            diasCalendario.appendChild(dia);
        }
    }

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

    // ======================================================
    // MOSTRAR MENSAGEM NA TABELA
    // ======================================================

    function mostrarMensagemTabela(mensagem) {
        if (!listaConsultas) return;

        listaConsultas.innerHTML = "";

        const linha = document.createElement("tr");
        linha.className = "linha-sem-resultado";

        const celula = document.createElement("td");

        celula.colSpan = 4;
        celula.className = "consulta-vazia";
        celula.textContent = mensagem;

        linha.appendChild(celula);
        listaConsultas.appendChild(linha);
    }

    // ======================================================
    // FILTRAR CONSULTAS PELA BUSCA
    // ======================================================

    function filtrarConsultas() {
        if (!listaConsultas) return;

        const termo = (campoBusca?.value || "")
            .trim()
            .toLocaleLowerCase("pt-BR");

        const linhas = Array.from(
            listaConsultas.querySelectorAll("tr")
        ).filter(function (linha) {
            return (
                linha.querySelectorAll("td").length === 4 &&
                !linha.classList.contains("linha-sem-resultado")
            );
        });

        let encontradas = 0;

        linhas.forEach(function (linha) {
            const textoLinha = linha.textContent
                .toLocaleLowerCase("pt-BR");

            const mostrar = textoLinha.includes(termo);

            linha.hidden = !mostrar;

            if (mostrar) {
                encontradas++;
            }
        });

        let mensagem = listaConsultas.querySelector(
            ".linha-sem-resultado"
        );

        if (encontradas === 0) {
            if (!mensagem) {
                mensagem = document.createElement("tr");
                mensagem.className = "linha-sem-resultado";

                const celula = document.createElement("td");

                celula.colSpan = 4;
                celula.className = "consulta-vazia";

                mensagem.appendChild(celula);
                listaConsultas.appendChild(mensagem);
            }

            const celula = mensagem.querySelector("td");

            if (celula) {
                if (mensagemErroAPI) {
                    celula.textContent = mensagemErroAPI;
                } else if (carregandoConsultas) {
                    celula.textContent = "Carregando consultas...";
                } else if (filtroDataAtivo) {
                    celula.textContent =
                        "Nenhuma consulta encontrada para esta data.";
                } else if (termo !== "") {
                    celula.textContent =
                        "Nenhuma consulta corresponde à sua busca.";
                } else {
                    celula.textContent =
                        "Nenhuma consulta nos próximos 7 dias.";
                }
            }

            mensagem.hidden = false;

        } else {
            mensagem?.remove();
        }
    }

    // ======================================================
    // MONTAR LINHAS COM DADOS VINDOS DO PHP
    // ======================================================

    function renderizarConsultas(consultas) {
        if (!listaConsultas) return;

        listaConsultas.innerHTML = "";

        if (!Array.isArray(consultas) || consultas.length === 0) {
            mostrarMensagemTabela(
                filtroDataAtivo
                    ? "Nenhuma consulta encontrada para esta data."
                    : "Nenhuma consulta nos próximos 7 dias."
            );

            return;
        }

        consultas.forEach(function (consulta) {
            const linha = document.createElement("tr");

            const colunaData = document.createElement("td");

            colunaData.dataset.data = consulta.data_consulta || "";
            colunaData.dataset.horario = consulta.hora_consulta || "";

            colunaData.textContent =
                `${formatarDataDaAPI(consulta.data_consulta)} ` +
                `${consulta.hora_consulta || "--:--"}`;

            const colunaPet = document.createElement("td");
            colunaPet.textContent = consulta.nome_pet || "Não informado";

            const colunaTutor = document.createElement("td");
            colunaTutor.textContent =
                consulta.nome_tutor || "Não informado";

            const colunaServico = document.createElement("td");
            const destaque = document.createElement("span");

            destaque.className = "servico-destaque";
            destaque.textContent = consulta.servico || "Consulta";

            colunaServico.appendChild(destaque);

            linha.appendChild(colunaData);
            linha.appendChild(colunaPet);
            linha.appendChild(colunaTutor);
            linha.appendChild(colunaServico);

            listaConsultas.appendChild(linha);
        });

        filtrarConsultas();
    }

    function formatarDataDaAPI(data) {
        if (!data) return "--/--/----";

        const partes = String(data).substring(0, 10).split("-");

        if (partes.length !== 3) return "--/--/----";

        return `${partes[2]}/${partes[1]}/${partes[0]}`;
    }

    // ======================================================
    // BUSCAR CONSULTAS DA DATA SELECIONADA NA API PHP
    // ======================================================

    async function carregarConsultas(data) {
        if (!listaConsultas) return;

        const dataBanco = formatarDataBanco(data);

        carregandoConsultas = true;
        mensagemErroAPI = "";

        if (tituloConsultas) {
            tituloConsultas.textContent =
                `Consultas de ${formatarData(data)}`;
        }

        mostrarMensagemTabela("Carregando consultas...");

        try {
            const resposta = await fetch(
                `${API}?data=${encodeURIComponent(dataBanco)}`,
                {
                    method: "GET",
                    headers: {
                        "Accept": "application/json"
                    },
                    credentials: "same-origin"
                }
            );

            const resultado = await resposta.json();

            if (!resposta.ok || resultado.sucesso !== true) {
                if (resposta.status === 401) {
                    window.location.href = "login_funcionario.php";
                    return;
                }

                throw new Error(
                    resultado.mensagem ||
                    "Não foi possível carregar as consultas."
                );
            }

            // Atualiza somente os quatro cards; o gráfico é independente.
            if (resultado.indicadores) {
                const ids = {
                    valorConsultas: resultado.indicadores.consultas,
                    valorPacientes: resultado.indicadores.pacientes,
                    valorAtendimentos: resultado.indicadores.atendimentos,
                    valorCadastros: resultado.indicadores.cadastros
                };
                Object.entries(ids).forEach(([id, valor]) => {
                    const elemento = document.getElementById(id);
                    if (elemento && Number.isFinite(Number(valor))) {
                        elemento.textContent = String(Number(valor));
                    }
                });
            }
            renderizarConsultas(resultado.consultas);

        } catch (erro) {
            console.error("Erro ao carregar consultas:", erro);

            mensagemErroAPI =
                erro.message ||
                "Erro ao conectar com o servidor.";

            mostrarMensagemTabela(mensagemErroAPI);

        } finally {
            carregandoConsultas = false;
        }
    }

    // ======================================================
    // EVENTOS DE BUSCA
    // ======================================================

    campoBusca?.addEventListener("input", filtrarConsultas);

    // ======================================================
    // TECLA ESCAPE
    // ======================================================

    document.addEventListener("keydown", function (evento) {
        if (evento.key === "Escape") {
            esconderMenu();
            fecharCalendario();
        }
    });

    // ======================================================
    // INICIALIZAÇÃO
    // ======================================================

    if (textoData) {
        textoData.textContent = formatarData(dataEscolhida);
    }

    botaoData?.setAttribute("aria-expanded", "false");

    criarCalendario();

});
