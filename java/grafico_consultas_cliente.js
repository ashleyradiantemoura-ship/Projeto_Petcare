
document.addEventListener('DOMContentLoaded', () => {

    /* =====================================================
       ELEMENTOS HTML
    ===================================================== */

    const canvas = document.getElementById('graficoConsultas');
    const filtroPeriodo = document.getElementById('periodoGrafico');
    const filtroServicos = document.getElementById('filtroServicos');

    const totalElemento = document.getElementById('totalConsultasGrafico');
    const detalheElemento = document.getElementById('detalheGrafico');
    const mensagemElemento = document.getElementById('mensagemGrafico');

    if (
        !canvas ||
        !filtroPeriodo ||
        !filtroServicos ||
        !totalElemento ||
        !detalheElemento ||
        !mensagemElemento ||
        typeof Chart === 'undefined'
    ) {
        console.error('Elementos do gráfico ou Chart.js não encontrados.');
        return;
    }

    /* =====================================================
       SERVIÇOS E CORES
    ===================================================== */

    const servicos = [
        {
            nome: 'Consulta',
            legenda: 'Consultas',
            cor: '#078C83'
        },
        {
            nome: 'Atendimento de rotina',
            legenda: 'Atendimento de rotina',
            cor: '#0D5850'
        },
        {
            nome: 'Vacina',
            legenda: 'Vacina',
            cor: '#43A9A0'
        },
        {
            nome: 'Exame',
            legenda: 'Exame',
            cor: '#69BDB5'
        },
        {
            nome: 'Retorno',
            legenda: 'Retorno',
            cor: '#83DCD7'
        }
    ];

    let grafico = null;
    let dadosAtuais = [];

    /* =====================================================
       FUNDO BRANCO DO GRÁFICO
    ===================================================== */

    const fundoBranco = {
        id: 'fundoBrancoCliente',

        beforeDraw(chart) {

            const ctx = chart.ctx;

            ctx.save();
            ctx.globalCompositeOperation = 'destination-over';
            ctx.fillStyle = '#FFFFFF';

            ctx.fillRect(
                0,
                0,
                chart.width,
                chart.height
            );

            ctx.restore();
        }
    };

    /* =====================================================
       FORMATAR MÊS
    ===================================================== */

    function formatarMes(mes) {

        const [ano, numeroMes] = mes.split('-');

        const data = new Date(
            Number(ano),
            Number(numeroMes) - 1,
            1
        );

        return data.toLocaleDateString('pt-BR', {
            month: 'short',
            year: '2-digit'
        }).replace('.', '');
    }

    /* =====================================================
       FORMATAR NÚMEROS
    ===================================================== */

    function formatarNumero(valor) {

        return Number(valor || 0).toLocaleString('pt-BR');
    }

    /* =====================================================
       OBTER SERVIÇOS SELECIONADOS
    ===================================================== */

    function obterServicosSelecionados() {

        const selecionado = filtroServicos.value;

        if (selecionado === 'todos') {
            return servicos;
        }

        return servicos.filter(servico =>
            servico.nome === selecionado
        );
    }

    /* =====================================================
       CALCULAR TOTAL
    ===================================================== */

    function calcularTotal() {

        let total = 0;

        const selecionados = obterServicosSelecionados();

        dadosAtuais.forEach(item => {

            selecionados.forEach(servico => {

                total += Number(
                    item.servicos?.[servico.nome] || 0
                );

            });

        });

        return total;
    }

    /* =====================================================
       ATUALIZAR TOTAL
    ===================================================== */

    function atualizarTotal() {

        totalElemento.textContent = formatarNumero(
            calcularTotal()
        );
    }

    /* =====================================================
       MONTAR GRÁFICO DE COLUNAS EMPILHADAS
    ===================================================== */

    function montarGrafico() {

        const labels = dadosAtuais.map(item =>
            formatarMes(item.mes)
        );

        const selecionados = obterServicosSelecionados();

        /* ================================================
           CONFIGURAÇÃO DAS BARRAS
        ================================================ */

        const datasets = selecionados.map(servico => ({

            label: servico.legenda,

            data: dadosAtuais.map(item =>
                Number(item.servicos?.[servico.nome] || 0)
            ),

            backgroundColor: servico.cor,
            borderColor: '#FFFFFF',

            borderWidth: 1,
            borderRadius: 6,
            borderSkipped: false,
barThickness: 85,       // largura das colunas
maxBarThickness: 90,    // largura máxima
categoryPercentage: 0.98,
barPercentage: 0.98
        }));

        if (grafico) {
            grafico.destroy();
            grafico = null;
        }

        grafico = new Chart(canvas, {

            type: 'bar',

            plugins: [
                fundoBranco
            ],

            data: {
                labels,
                datasets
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
                    mode: 'index',
                    intersect: false
                },

                /* =========================================
                   PLUGINS
                ========================================= */

                plugins: {

                    legend: {

                        display: true,
                        position: 'bottom',

                        labels: {

                            usePointStyle: true,
                            pointStyle: 'circle',

                            boxWidth: 8,
                            boxHeight: 8,
                            padding: 18,

                            color: '#555B5A',

                            font: {
                                family: 'Inter, sans-serif',
                                size: 11,
                                weight: '500'
                            }

                        }

                    },

                    tooltip: {

                        backgroundColor: '#FFFFFF',
                        titleColor: '#285253',
                        bodyColor: '#333333',

                        borderColor: '#AFE4E3',
                        borderWidth: 1,

                        padding: 12,

                        callbacks: {

                            title(context) {
                                return context[0].label;
                            },

                            label(context) {

                                return (
                                    context.dataset.label +
                                    ': ' +
                                    formatarNumero(context.parsed.y) +
                                    ' serviço(s)'
                                );

                            },

                            footer(context) {

                                const total = context.reduce(
                                    (soma, item) =>
                                        soma + Number(item.parsed.y || 0),
                                    0
                                );

                                return 'Total do mês: ' +
                                    formatarNumero(total);

                            }

                        }

                    }

                },

                /* =========================================
                   EIXOS DO GRÁFICO
                ========================================= */

                scales: {

                    x: {

                        stacked: true,

                        grid: {
                            display: false
                        },

                        border: {
                            display: false
                        },

                        ticks: {

                            color: '#555B5A',
                            padding: 10,

                            font: {
                                family: 'Inter, sans-serif',
                                size: 11,
                                weight: '500'
                            }

                        }

                    },

                    y: {

                        stacked: true,

                        beginAtZero: true,
                        min: 0,
                        max: 50,

                        ticks: {

                            stepSize: 10,
                            precision: 0,

                            color: '#555B5A',
                            padding: 10,

                            font: {
                                family: 'Inter, sans-serif',
                                size: 11,
                                weight: '500'
                            }

                        },

                        grid: {

                            color: '#E8F1F0',
                            lineWidth: 1,
                            drawTicks: false

                        },

                        border: {
                            display: false
                        }

                    }

                },

                /* =========================================
                   CLIQUE NA COLUNA DO MÊS
                ========================================= */

                onClick(evento, elementos) {

                    if (!elementos.length) {
                        return;
                    }

                    const indice = elementos[0].index;
                    const item = dadosAtuais[indice];

                    if (!item) {
                        return;
                    }

                    const mes = formatarMes(item.mes);
                    const linhas = [];

                    let totalMes = 0;

                    selecionados.forEach(servico => {

                        const quantidade = Number(
                            item.servicos?.[servico.nome] || 0
                        );

                        totalMes += quantidade;

                        if (quantidade > 0) {

                            linhas.push(
                                `${servico.legenda}: ${formatarNumero(quantidade)}`
                            );

                        }

                    });

                    detalheElemento.textContent =
                        `${mes} — ${
                            linhas.length
                                ? linhas.join(' | ')
                                : 'Nenhum serviço registrado'
                        } | Total: ${formatarNumero(totalMes)}`;

                }

            }

        });

        atualizarTotal();

        mensagemElemento.textContent = dadosAtuais.length === 0
            ? 'Não existem serviços registrados para o período selecionado.'
            : '';

    }

    /* =====================================================
       CARREGAR DADOS DA API
    ===================================================== */

    async function carregarGrafico() {

        const quantidadeMeses = filtroPeriodo.value;

        mensagemElemento.textContent = 'Carregando gráfico...';

        try {

            const resposta = await fetch(
                `../php/grafico_consultas_cliente_api.php?meses=${quantidadeMeses}`,
                {
                    method: 'GET',

                    headers: {
                        'Accept': 'application/json'
                    },

                    cache: 'no-store'
                }
            );

            const textoResposta = await resposta.text();

            let resultado;

            try {

                resultado = JSON.parse(textoResposta);

            } catch (erroJSON) {

                console.error(
                    'Resposta recebida da API:',
                    textoResposta
                );

                throw new Error(
                    'A API não retornou JSON válido. Verifique o arquivo PHP e o caminho da requisição.'
                );

            }

            if (!resposta.ok || !resultado.sucesso) {

                throw new Error(
                    resultado.mensagem ||
                    'Não foi possível carregar os dados.'
                );

            }

            dadosAtuais = Array.isArray(resultado.dados)
                ? resultado.dados
                : [];

            montarGrafico();

            detalheElemento.textContent =
                'Selecione uma coluna do gráfico para consultar os serviços daquele mês.';

        } catch (erro) {

            console.error(
                'Erro ao carregar gráfico do cliente:',
                erro
            );

            mensagemElemento.textContent =
                erro.message || 'Erro ao carregar o gráfico.';

            totalElemento.textContent = '0';

            if (grafico) {
                grafico.destroy();
                grafico = null;
            }

        }

    }

    /* =====================================================
       EVENTOS DOS FILTROS
    ===================================================== */

    filtroPeriodo.addEventListener('change', () => {

        detalheElemento.textContent =
            'Selecione uma coluna do gráfico para consultar os serviços daquele mês.';

        carregarGrafico();

    });

    filtroServicos.addEventListener('change', () => {

        detalheElemento.textContent =
            'Selecione uma coluna do gráfico para consultar os serviços daquele mês.';

        montarGrafico();

    });

    /* =====================================================
       INICIAR GRÁFICO
    ===================================================== */

    carregarGrafico();

});
