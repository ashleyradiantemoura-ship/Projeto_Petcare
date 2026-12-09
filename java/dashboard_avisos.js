
"use strict";

/* ======================================================
   PETCARE - AVISOS DO DASHBOARD
   Compatível com cliente e funcionário
====================================================== */

document.addEventListener("DOMContentLoaded", function () {
    carregarAvisosDashboard();
});

/* ======================================================
   CONFIGURAÇÕES
====================================================== */

const API_AVISOS_DASHBOARD = "../php/avisos_api.php";
const LIMITE_AVISOS_DASHBOARD = 3;

/* ======================================================
   MENSAGENS DO CARD
====================================================== */

function mostrarMensagemAvisosDashboard(container, texto) {
    if (!container) return;

    container.replaceChildren();

    const mensagem = document.createElement("div");
    mensagem.className = "sem-dados";
    mensagem.textContent = texto;

    container.appendChild(mensagem);
}

/* ======================================================
   BUSCAR AVISOS NA API
====================================================== */

async function carregarAvisosDashboard() {
    const listaAvisos = document.getElementById("listaAvisos");

    if (!listaAvisos) {
        console.warn(
            "PetCare: elemento #listaAvisos não encontrado."
        );
        return;
    }

    mostrarMensagemAvisosDashboard(
        listaAvisos,
        "Carregando avisos..."
    );

    try {
        const resposta = await fetch(API_AVISOS_DASHBOARD, {
            method: "GET",
            headers: {
                Accept: "application/json"
            },
            credentials: "same-origin",
            cache: "no-store"
        });

        if (!resposta.ok) {
            throw new Error(
                "Erro HTTP " + resposta.status
            );
        }

        const dados = await resposta.json();

        if (dados.status !== "sucesso") {
            throw new Error(
                dados.mensagem ||
                "Não foi possível carregar os avisos."
            );
        }

        const avisos = Array.isArray(dados.avisos)
            ? dados.avisos
            : [];

        /* ==============================================
           FILTRAR TIPOS DE AVISOS
        ============================================== */

        const avisosValidos = avisos.filter(function (aviso) {
            if (!aviso || typeof aviso !== "object") {
                return false;
            }

            const tipo = String(
                aviso.tipo || "informativo"
            ).trim().toLowerCase();

            return [
                "informativo",
                "importante",
                "urgente"
            ].includes(tipo);
        });

        /* ==============================================
           ORDENAR MAIS RECENTES PRIMEIRO
        ============================================== */

        avisosValidos.sort(function (a, b) {
            const dataA = String(
                a.data_criacao || a.data || ""
            );

            const dataB = String(
                b.data_criacao || b.data || ""
            );

            return dataB.localeCompare(dataA);
        });

        /* ==============================================
           LIMITAR A TRÊS AVISOS
        ============================================== */

        const avisosDashboard = avisosValidos.slice(
            0,
            LIMITE_AVISOS_DASHBOARD
        );

        renderizarAvisosDashboard(
            listaAvisos,
            avisosDashboard
        );

    } catch (erro) {
        console.error(
            "PetCare - Erro ao carregar avisos:",
            erro
        );

        mostrarMensagemAvisosDashboard(
            listaAvisos,
            "Não foi possível carregar os avisos."
        );
    }
}

/* ======================================================
   RENDERIZAR AVISOS
   Mantém as classes do CSS original
====================================================== */

function renderizarAvisosDashboard(container, avisos) {
    if (!container) return;

    container.replaceChildren();

    if (!Array.isArray(avisos) || avisos.length === 0) {
        mostrarMensagemAvisosDashboard(
            container,
            "Nenhum aviso disponível no momento."
        );
        return;
    }

    avisos.slice(0, LIMITE_AVISOS_DASHBOARD).forEach(
        function (aviso) {

            const tipo = String(
                aviso.tipo || "informativo"
            ).trim().toLowerCase();

            const urgente = tipo === "urgente";

            /* ==========================================
               CARD DO AVISO
            ========================================== */

            const item = document.createElement("div");

            item.className = urgente
                ? "item-aviso aviso-urgente"
                : "item-aviso aviso-importante";

            /* ==========================================
               ÁREA DO ÍCONE
            ========================================== */

            const areaIcone = document.createElement("div");

            areaIcone.className = "icone-tipo-aviso";

            areaIcone.setAttribute(
                "aria-label",
                urgente
                    ? "Aviso urgente"
                    : tipo === "importante"
                    ? "Aviso importante"
                    : "Aviso informativo"
            );

            const icone = document.createElement("i");

            if (urgente) {
                icone.className =
                    "fa-solid fa-triangle-exclamation";
            } else if (tipo === "importante") {
                icone.className =
                    "fa-solid fa-circle-exclamation";
            } else {
                icone.className = "fa-solid fa-bell";
            }

            icone.setAttribute("aria-hidden", "true");

            areaIcone.appendChild(icone);

            /* ==========================================
               CONTEÚDO DO AVISO
            ========================================== */

            const conteudo = document.createElement("div");

            conteudo.className = "aviso-conteudo";

            /* TÍTULO */

            const titulo = document.createElement("h3");

            titulo.className = "aviso-titulo";

            titulo.textContent =
                aviso.titulo || "Aviso sem título";

            /* MENSAGEM */

            const mensagem = document.createElement("p");

            mensagem.className = "aviso-mensagem";

            mensagem.textContent = aviso.mensagem || "";

            /* DATA */

            const data = document.createElement("small");

            data.className = "aviso-data";

            data.textContent = formatarDataAviso(
                aviso.data_criacao || aviso.data
            );

            /* MONTAGEM */

            conteudo.appendChild(titulo);
            conteudo.appendChild(mensagem);
            conteudo.appendChild(data);

            item.appendChild(areaIcone);
            item.appendChild(conteudo);

            container.appendChild(item);
        }
    );
}

/* ======================================================
   FORMATAR DATA DO AVISO
====================================================== */

function formatarDataAviso(valor) {
    if (!valor) {
        return "Data não informada";
    }

    const texto = String(valor).trim();

    const resultado = texto.match(
        /^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2}))?/
    );

    if (!resultado) {
        return texto;
    }

    const [, ano, mes, dia, hora, minuto] = resultado;

    if (hora !== undefined && minuto !== undefined) {
        return `${dia}/${mes}/${ano} às ${hora}:${minuto}`;
    }

    return `${dia}/${mes}/${ano}`;
}
