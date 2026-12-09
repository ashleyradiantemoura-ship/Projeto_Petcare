
"use strict";

document.addEventListener("DOMContentLoaded", () => {

    // ======================================================
    // ELEMENTOS
    // ======================================================

    const canvas = document.getElementById("graficoConsultas");
    const filtroPeriodo = document.getElementById("periodoGrafico");
    const filtroServicos = document.getElementById("filtroServicos");

    const totalElemento = document.getElementById("totalConsultasGrafico");
    const detalheElemento = document.getElementById("detalheGrafico");
    const mensagemElemento = document.getElementById("mensagemGrafico");

    if (
        !canvas ||
        !filtroPeriodo ||
        !filtroServicos ||
        !totalElemento ||
        !detalheElemento ||
        !mensagemElemento ||
        typeof Chart === "undefined"
    ) {
        console.error("Elementos do gráfico ou Chart.js não encontrados.");
        return;
    }

    // ======================================================
    // SERVIÇOS E CORES
    // ======================================================

    const servicos = [
        { nome: "Consulta", cor: "#078C83" },
        { nome: "Atendimento de rotina", cor: "#0D5850" },
        { nome: "Vacina", cor: "#43A9A0" },
        { nome: "Exame", cor: "#69BDB5" },
        { nome: "Retorno", cor: "#83DCD7" }
    ];

    let grafico = null;
    let dadosAtuais = [];

    // ======================================================
    // FUNDO BRANCO
    // ======================================================

    const fundoBranco = {
        id: "fundoBranco",

        beforeDraw(chart) {
            const ctx = chart.ctx;

            ctx.save();
            ctx.globalCompositeOperation = "destination-over";
            ctx.fillStyle = "#FFFFFF";
            ctx.fillRect(0, 0, chart.width, chart.height);
            ctx.restore();
        }
    };

    // ======================================================
    // FORMATAR MÊS
    // ======================================================

    function formatarMes(mes) {

        const [ano, numeroMes] = mes.split("-");

        const data = new Date(
            Number(ano),
            Number(numeroMes) - 1,
            1
        );

        return data.toLocaleDateString("pt-BR", {
            month: "short",
            year: "2-digit"
        }).replace(".", "");
    }

    // ======================================================
    // FORMATAR NÚMEROS
    // ======================================================

    function formatarNumero(valor) {
        return Number(valor || 0).toLocaleString("pt-BR");
    }

    // ======================================================
    // SERVIÇOS SELECIONADOS
    // ======================================================

    function obterServicosSelecionados() {

        const selecionado = filtroServicos.value;

        if (selecionado === "todos") {
            return servicos;
        }

        return servicos.filter(servico => {
            return servico.nome === selecionado;
        });
    }

    // ======================================================
    // CALCULAR TOTAL
    // ======================================================

    function calcularTotal() {

        let total = 0;

        const servicosSelecionados = obterServicosSelecionados();

        dadosAtuais.forEach(item => {

            servicosSelecionados.forEach(servico => {

                total += Number(
                    item.servicos?.[servico.nome] || 0
                );

            });

        });

        return total;
    }

    // ======================================================
    // ATUALIZAR TOTAL
    // ======================================================

    function atualizarTotal() {

        totalElemento.textContent = formatarNumero(
            calcularTotal()
        );

    }

    // ======================================================
    // CRIAR GRÁFICO
    // ======================================================

    function montarGrafico() {

        const labels = dadosAtuais.map(item => {
            return formatarMes(item.mes);
        });

        const servicosSelecionados = obterServicosSelecionados();

        // Exibe todos os serviços selecionados na legenda e na evolução,
        // inclusive Retorno quando algum mês não possui registros.
        const servicosComRegistros = servicosSelecionados;

        // ==================================================
        // CRIAR LINHAS
        // ==================================================

        const datasets = servicosComRegistros.map(servico => {

            return {

                label: servico.nome,

                data: dadosAtuais.map(item => {

                    return Number(
                        item.servicos?.[servico.nome] || 0
                    );

                }),

                borderColor: servico.cor,
                backgroundColor: servico.cor,

                borderWidth: 2.5,

                pointRadius: 5,
                pointHoverRadius: 7,

                pointBackgroundColor: servico.cor,
                pointBorderColor: "#FFFFFF",
                pointBorderWidth: 2,

                tension: 0.3,

                fill: false,

                clip: false

            };

        });

        // ==================================================
        // DESTRUIR GRÁFICO ANTERIOR
        // ==================================================

        if (grafico) {
            grafico.destroy();
            grafico = null;
        }

        // ==================================================
        // LIMITE DO EIXO Y
        // ==================================================

        const maiorValor = Math.max(
            0,
            ...datasets.flatMap(dataset => dataset.data)
        );

        const limiteY = Math.max(
            50,
            Math.ceil(maiorValor / 10) * 10
        );

        // ==================================================
        // CRIAR NOVO GRÁFICO
        // ==================================================

        grafico = new Chart(canvas, {

            type: "line",

            plugins: [fundoBranco],

            data: {
                labels: labels,
                datasets: datasets
            },

            options: {

                responsive: true,
                maintainAspectRatio: false,

                layout: {
                    padding: {
                        top: 12,
                        right: 24,
                        bottom: 4,
                        left: 24
                    }
                },

                interaction: {
                    mode: "index",
                    intersect: false
                },

                // ==========================================
                // LEGENDA
                // ==========================================

                plugins: {

                    legend: {

                        display: datasets.length > 0,

                        position: "bottom",

                        labels: {

                            usePointStyle: true,
                            pointStyle: "circle",

                            boxWidth: 8,
                            boxHeight: 8,

                            padding: 18,

                            color: "#555B5A",

                            font: {
                                family: "Inter, sans-serif",
                                size: 11,
                                weight: "500"
                            }

                        }

                    },

                    // ======================================
                    // TOOLTIP
                    // ======================================

                    tooltip: {

                        backgroundColor: "#FFFFFF",

                        titleColor: "#285253",
                        bodyColor: "#333333",

                        borderColor: "#AFE4E3",
                        borderWidth: 1,

                        padding: 12,

                        callbacks: {

                            title(context) {
                                return context[0].label;
                            },

                            label(context) {

                                return (
                                    context.dataset.label +
                                    ": " +
                                    formatarNumero(context.parsed.y) +
                                    " serviço(s)"
                                );

                            }

                        }

                    }

                },

                // ==========================================
                // EIXOS
                // ==========================================

                scales: {

                    x: {

                        offset: true,

                        grid: {
                            display: false
                        },

                        border: {
                            display: false
                        },

                        ticks: {

                            color: "#555B5A",
                            padding: 8,

                            font: {
                                family: "Inter, sans-serif",
                                size: 11,
                                weight: "500"
                            }

                        }

                    },

                    y: {

                        beginAtZero: true,
                        min: 0,
                        max: limiteY,

                        ticks: {

                            stepSize: 10,

                            color: "#555B5A",
                            padding: 10,

                            font: {
                                family: "Inter, sans-serif",
                                size: 11
                            },

                            callback(valor) {
                                return valor;
                            }

                        },

                        grid: {

                            color: "#DCECEA",
                            lineWidth: 1,

                            drawTicks: false

                        },

                        border: {
                            display: false
                        }

                    }

                },

                // ==========================================
                // CLIQUE NOS PONTOS
                // ==========================================

                onClick(evento, elementos) {

                    if (!elementos.length) {
                        return;
                    }

                    const indice = elementos[0].index;
                    const item = dadosAtuais[indice];

                    if (!item || !item.mes) {
                        return;
                    }

                    const mes = formatarMes(item.mes);

                    // Envia o mês selecionado para o dashboard.
                    document.dispatchEvent(
                        new CustomEvent("dashboard:mesSelecionado", {
                            detail: {
                                mes: item.mes
                            }
                        })
                    );

                    // ======================================
                    // DETALHES DOS SERVIÇOS
                    // ======================================

                    const linhas = [];

                    const selecionados = obterServicosSelecionados();

                    selecionados.forEach(servico => {

                        const quantidade = Number(
                            item.servicos?.[servico.nome] || 0
                        );

                        if (quantidade > 0) {

                            linhas.push(
                                `${servico.nome}: ${formatarNumero(quantidade)}`
                            );

                        }

                    });

                    let totalMes = 0;

                    selecionados.forEach(servico => {

                        totalMes += Number(
                            item.servicos?.[servico.nome] || 0
                        );

                    });

                    detalheElemento.textContent =
                        `${mes} — ${
                            linhas.length
                                ? linhas.join(" | ")
                                : "Nenhum serviço registrado"
                        } | Total: ${formatarNumero(totalMes)}`;

                }

            }

        });

        // ==================================================
        // ATUALIZAR TOTAL E MENSAGEM
        // ==================================================

        atualizarTotal();

        if (datasets.length === 0) {

            mensagemElemento.textContent =
                "Não existem serviços registrados para este filtro no período selecionado.";

        } else {

            mensagemElemento.textContent = "";

        }

    }

    // ======================================================
    // BUSCAR DADOS DO BANCO
    // ======================================================

    async function carregarGrafico() {

        const quantidadeMeses = filtroPeriodo.value;

        mensagemElemento.textContent = "Carregando gráfico...";

        try {

            const resposta = await fetch(
                `../php/grafico_consultas_api.php?meses=${encodeURIComponent(quantidadeMeses)}`,
                {
                    method: "GET",

                    headers: {
                        "Accept": "application/json"
                    },

                    cache: "no-store"
                }
            );

            const resultado = await resposta.json();

            if (!resposta.ok || !resultado.sucesso) {

                throw new Error(
                    resultado.mensagem ||
                    "Não foi possível carregar os dados."
                );

            }

            dadosAtuais = Array.isArray(resultado.dados)
                ? resultado.dados
                : [];

            montarGrafico();

            detalheElemento.textContent =
                "Selecione um ponto do gráfico para consultar os serviços daquele mês.";

        } catch (erro) {

            console.error("Erro ao carregar gráfico:", erro);

            mensagemElemento.textContent =
                erro.message || "Erro ao carregar o gráfico.";

            totalElemento.textContent = "0";

            if (grafico) {
                grafico.destroy();
                grafico = null;
            }

        }

    }

    // ======================================================
    // FILTRO DE PERÍODO
    // ======================================================

    filtroPeriodo.addEventListener("change", () => {

        detalheElemento.textContent =
            "Selecione um ponto do gráfico para consultar os serviços daquele mês.";

        carregarGrafico();

    });

    // ======================================================
    // FILTRO DE SERVIÇOS
    // ======================================================

    filtroServicos.addEventListener("change", () => {

        detalheElemento.textContent =
            "Selecione um ponto do gráfico para consultar os serviços daquele mês.";

        montarGrafico();

    });

    // ======================================================
    // INICIALIZAÇÃO
    // ======================================================

    carregarGrafico();

});
