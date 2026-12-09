
"use strict";

document.addEventListener("DOMContentLoaded", () => {
    const API = "../php/avisos_api.php";
    const $ = (id) => document.getElementById(id);

    const lista = $("containerListaAvisos");
    const busca = $("campoBusca");
    const contador = $("contadorNaoLidos");
    const abaTodos = $("abaTodos");
    const abaNaoLidos = $("abaNaoLidos");

    const modal = $("modalAviso");
    const formulario = $("formCriarAviso");
    const botaoCriar = $("btnCriarAviso");
    const botaoFechar = $("fecharModalAviso");
    const botaoCancelar = $("cancelarModalAviso");
    const botaoSalvar = $("salvarAviso");
    const botaoMarcarTodas = $("btnMarcarTodas");
    const categoriaAviso = $("categoriaAviso");
    const destinoAviso = $("destinoAviso");
    const destinatarioEspecifico = $("destinatarioEspecifico");
    const campoDestino = $("campoDestino");
    const campoDestinatarioEspecifico = $("campoDestinatarioEspecifico");
    const campoPetAviso = $("campoPetAviso");
    const petAviso = $("petAviso");
    let opcoesDestinatarios = { funcionarios: [], clientes: [], pets: [] };

    // IDs iguais aos do HTML.
    const botaoMenu = $("abrirMenu");
    const menuLateral = $("menuLateral");
    const fundoMenu = $("fundoMenu");
    const fecharMenu = $("fecharMenu");

    const botaoDrop = $("botaoDrop");
    const cargoUsuario = $("cargoUsuario");

    let avisos = [];
    let usuario = null;
    let abaAtual = "todos";
    let carregando = false;

    function escaparHTML(valor) {
        return String(valor ?? "").replace(/[&<>"']/g, (caractere) => ({
            "&": "&amp;",
            "<": "&lt;",
            ">": "&gt;",
            '"': "&quot;",
            "'": "&#039;"
        })[caractere]);
    }

    function avisoEstaLido(aviso) {
        return Number(aviso.lido) === 1 || aviso.lido === true;
    }

    function formatarData(valor) {
        if (!valor) return "";

        const data = new Date(String(valor).replace(" ", "T"));

        if (Number.isNaN(data.getTime())) {
            return String(valor);
        }

        return data.toLocaleString("pt-BR", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

    function obterIcone(tipo) {
        switch (String(tipo || "").toLowerCase()) {
            case "urgente":
                return "fa-triangle-exclamation";
            case "importante":
                return "fa-circle-exclamation";
            default:
                return "fa-bell";
        }
    }

    function nomeTipo(tipo) {
        switch (String(tipo || "").toLowerCase()) {
            case "urgente":
                return "Urgente";
            case "importante":
                return "Importante";
            default:
                return "Informativo";
        }
    }

    async function chamarAPI(metodo = "GET", dados = null) {
        const opcoes = {
            method: metodo,
            credentials: "same-origin",
            cache: "no-store",
            headers: {
                Accept: "application/json"
            }
        };

        if (dados !== null) {
            opcoes.headers["Content-Type"] = "application/json";
            opcoes.body = JSON.stringify(dados);
        }

        const resposta = await fetch(API, opcoes);
        const texto = await resposta.text();

        let resultado;

        try {
            resultado = JSON.parse(texto);
        } catch {
            console.error("Resposta da API:", texto);
            throw new Error(
                "A API não retornou JSON válido. Confira os erros do PHP."
            );
        }

        if (!resposta.ok || resultado.status !== "sucesso") {
            throw new Error(
                resultado.mensagem || `Erro HTTP ${resposta.status}.`
            );
        }

        return resultado;
    }

    async function carregarAvisos() {
        if (carregando) return;

        carregando = true;

        if (lista && avisos.length === 0) {
            lista.innerHTML =
                '<p class="lista-vazia">Carregando avisos...</p>';
        }

        try {
            const resposta = await chamarAPI();

            avisos = Array.isArray(resposta.avisos)
                ? resposta.avisos
                : [];

            usuario = resposta.usuario || null;
            opcoesDestinatarios = resposta.opcoes || opcoesDestinatarios;
            preencherOpcoesDestinatarios();
            atualizarCamposDestino();

            atualizarUsuario();
            atualizarContador();
            renderizarAvisos();
        } catch (erro) {
            console.error("Erro ao carregar avisos:", erro);

            if (lista) {
                lista.replaceChildren();

                const mensagem = document.createElement("p");
                mensagem.className = "lista-vazia";
                mensagem.textContent = erro.message;

                const tentar = document.createElement("button");
                tentar.type = "button";
                tentar.className = "btn-outline";
                tentar.textContent = "Tentar novamente";
                tentar.addEventListener("click", carregarAvisos);

                lista.append(mensagem, tentar);
            }
        } finally {
            carregando = false;
        }
    }

    function atualizarUsuario() {
        if (!usuario) return;

        const nome = document.querySelector(".nome-usuario");

        if (nome && usuario.nome) {
            nome.textContent = `Olá, ${usuario.nome}`;
        }

        if (cargoUsuario && usuario.perfil) {
            cargoUsuario.textContent = usuario.perfil;
        }

        if (botaoCriar) {
            botaoCriar.hidden = usuario.tipo !== "funcionario";
        }

        if (usuario.tipo !== "funcionario") {
            fecharModal();
        }
    }

    function atualizarContador() {
        const quantidade = avisos.filter(
            (aviso) => !avisoEstaLido(aviso)
        ).length;

        if (contador) {
            contador.textContent = String(quantidade);
        }

        if (botaoMarcarTodas) {
            botaoMarcarTodas.disabled = quantidade === 0;
        }
    }

    function renderizarAvisos() {
        if (!lista) return;

        const termo = (busca?.value || "")
            .trim()
            .toLocaleLowerCase("pt-BR");

        const filtrados = avisos.filter((aviso) => {
            const texto = [
                aviso.titulo,
                aviso.mensagem,
                aviso.tipo,
                aviso.data_criacao
            ].join(" ").toLocaleLowerCase("pt-BR");

            const correspondeBusca = texto.includes(termo);
            const correspondeAba =
                abaAtual === "todos" || !avisoEstaLido(aviso);

            return correspondeBusca && correspondeAba;
        });

        lista.replaceChildren();

        if (filtrados.length === 0) {
            const vazio = document.createElement("div");
            vazio.className = "lista-vazia";
            vazio.textContent = abaAtual === "nao-lidos"
                ? "Não há avisos não lidos."
                : "Nenhum aviso encontrado.";

            lista.appendChild(vazio);
            return;
        }

        filtrados.forEach((aviso) => {
            const lido = avisoEstaLido(aviso);
            const tipo = String(aviso.tipo || "informativo").toLowerCase();
            const chave = aviso.chave || aviso.id || "";

            const card = document.createElement("article");
            card.className = `item-aviso ${lido ? "lido" : "nao-lido"}`;

            const icone = document.createElement("div");
            icone.className = "icone-aviso-box";

            const imagemIcone = document.createElement("i");
            imagemIcone.className = `fa-solid ${obterIcone(tipo)}`;
            icone.appendChild(imagemIcone);

            const informacoes = document.createElement("div");
            informacoes.className = "info-aviso";

            const titulo = document.createElement("h3");
            titulo.textContent = aviso.titulo || "Aviso";

            const texto = document.createElement("p");
            texto.textContent = aviso.mensagem || "";

            const meta = document.createElement("div");
            meta.className = "meta-aviso";

            const data = document.createElement("span");
            data.className = "tempo-aviso";
            data.textContent =
                `${formatarData(aviso.data_criacao || aviso.data)} · ${nomeTipo(tipo)}`;

            const indicador = document.createElement("span");
            indicador.className = "indicador-nao-lido";

            if (lido) {
                indicador.classList.add("oculto");
            }

            meta.append(data, indicador);
            informacoes.append(titulo, texto, meta);

            const botaoLeitura = document.createElement("button");
            botaoLeitura.type = "button";
            botaoLeitura.className = "acoes-aviso";
            botaoLeitura.title = lido
                ? "Marcar como não lido"
                : "Marcar como lido";
            botaoLeitura.setAttribute("aria-label", botaoLeitura.title);

            const iconeLeitura = document.createElement("i");
            iconeLeitura.className = lido
                ? "fa-solid fa-envelope-open"
                : "fa-solid fa-envelope";

            botaoLeitura.appendChild(iconeLeitura);

            botaoLeitura.addEventListener("click", async () => {
                botaoLeitura.disabled = true;

                try {
                    await chamarAPI("POST", {
                        acao: "marcar_lido",
                        chave,
                        lido: !lido
                    });

                    await carregarAvisos();
                } catch (erro) {
                    alert(erro.message);
                    botaoLeitura.disabled = false;
                }
            });

            card.append(icone, informacoes, botaoLeitura);
            lista.appendChild(card);
        });
    }

    function mudarAba(aba) {
        abaAtual = aba;

        abaTodos?.classList.toggle("ativa", aba === "todos");
        abaNaoLidos?.classList.toggle("ativa", aba === "nao-lidos");

        renderizarAvisos();
    }

    async function marcarTodasComoLidas() {
        const pendentes = avisos.filter(
            (aviso) => !avisoEstaLido(aviso)
        );

        if (pendentes.length === 0) return;

        botaoMarcarTodas.disabled = true;

        try {
            for (const aviso of pendentes) {
                await chamarAPI("POST", {
                    acao: "marcar_lido",
                    chave: aviso.chave || aviso.id,
                    lido: true
                });
            }

            await carregarAvisos();
        } catch (erro) {
            alert(erro.message);
            await carregarAvisos();
        } finally {
            botaoMarcarTodas.disabled = false;
        }
    }

    function preencherOpcoesDestinatarios() {
        if (destinatarioEspecifico) {
            const destino = destinoAviso?.value || "funcionarios";
            const listaPessoas = destino === "funcionario_especifico"
                ? opcoesDestinatarios.funcionarios
                : opcoesDestinatarios.clientes;
            destinatarioEspecifico.replaceChildren();
            listaPessoas.forEach((pessoa) => {
                const option = document.createElement("option");
                option.value = String(pessoa.id);
                option.textContent = pessoa.nome;
                destinatarioEspecifico.appendChild(option);
            });
        }
        if (petAviso) {
            const valorAnterior = petAviso.value;
            petAviso.replaceChildren();
            (opcoesDestinatarios.pets || []).forEach((pet) => {
                const option = document.createElement("option");
                option.value = String(pet.id);
                option.textContent = `${pet.nome} — tutor: ${pet.tutor}`;
                petAviso.appendChild(option);
            });
            if ([...petAviso.options].some((o) => o.value === valorAnterior)) petAviso.value = valorAnterior;
        }
    }

    function atualizarCamposDestino() {
        const categoria = categoriaAviso?.value || "personalizado";
        const destino = destinoAviso?.value || "funcionarios";
        if (campoDestino) campoDestino.hidden = categoria !== "personalizado";
        if (campoDestinatarioEspecifico) {
            campoDestinatarioEspecifico.hidden = categoria !== "personalizado" ||
                !["funcionario_especifico", "cliente_especifico"].includes(destino);
        }
        if (campoPetAviso) campoPetAviso.hidden = categoria !== "pet";
        if (destinoAviso) destinoAviso.required = categoria === "personalizado";
        if (destinatarioEspecifico) destinatarioEspecifico.required =
            categoria === "personalizado" && ["funcionario_especifico", "cliente_especifico"].includes(destino);
        if (petAviso) petAviso.required = categoria === "pet";
    }

    function abrirModal() {
        if (!modal || usuario?.tipo !== "funcionario") return;

        modal.classList.add("ativo");
        modal.setAttribute("aria-hidden", "false");
        $("tituloAviso")?.focus();
    }

    function fecharModal() {
        if (!modal) return;

        modal.classList.remove("ativo");
        modal.setAttribute("aria-hidden", "true");
    }

    async function salvarAviso(evento) {
        evento.preventDefault();

        if (usuario?.tipo !== "funcionario") {
            alert("Somente funcionários podem criar avisos.");
            return;
        }

        const tipo = $("tipoAviso")?.value || "informativo";
        const titulo = $("tituloAviso")?.value.trim() || "";
        const mensagem = $("mensagemAviso")?.value.trim() || "";
        const categoria = categoriaAviso?.value || "personalizado";
        const destino = destinoAviso?.value || "funcionarios";
        const id_destino = destinatarioEspecifico?.value || "";
        const id_pet = petAviso?.value || "";

        if (!titulo || !mensagem) {
            alert("Preencha o título e a mensagem.");
            return;
        }

        botaoSalvar.disabled = true;
        botaoSalvar.textContent = "Publicando...";

        try {
            await chamarAPI("POST", {
                acao: "criar_aviso",
                tipo,
                categoria,
                destino,
                id_destino,
                id_pet,
                titulo,
                mensagem
            });

            formulario.reset();
            fecharModal();
            mudarAba("todos");

            await carregarAvisos();
            alert("Aviso publicado com sucesso.");
        } catch (erro) {
            alert(erro.message);
        } finally {
            botaoSalvar.disabled = false;
            botaoSalvar.textContent = "Publicar aviso";
        }
    }

    // MENU LATERAL
    function abrirMenu() {
        menuLateral?.classList.add("aberto");
        fundoMenu?.classList.add("aberto");

        menuLateral?.setAttribute("aria-hidden", "false");
        botaoMenu?.setAttribute("aria-expanded", "true");
        fundoMenu?.setAttribute("aria-hidden", "false");
    }

    function fecharMenuLateral() {
        menuLateral?.classList.remove("aberto");
        fundoMenu?.classList.remove("aberto");

        menuLateral?.setAttribute("aria-hidden", "true");
        botaoMenu?.setAttribute("aria-expanded", "false");
        fundoMenu?.setAttribute("aria-hidden", "true");
    }

    botaoMenu?.addEventListener("click", abrirMenu);
    fecharMenu?.addEventListener("click", fecharMenuLateral);
    fundoMenu?.addEventListener("click", fecharMenuLateral);

    // DROPDOWN DO CARGO
    botaoDrop?.addEventListener("click", () => {
        if (!cargoUsuario) return;

        const vaiAbrir = cargoUsuario.hidden;

        cargoUsuario.hidden = !vaiAbrir;
        cargoUsuario.classList.toggle("aberto", vaiAbrir);
        botaoDrop.classList.toggle("aberto", vaiAbrir);
        botaoDrop.setAttribute("aria-expanded", String(vaiAbrir));
    });

    // BUSCA E ABAS
    busca?.addEventListener("input", renderizarAvisos);
    abaTodos?.addEventListener("click", () => mudarAba("todos"));
    abaNaoLidos?.addEventListener("click", () => mudarAba("nao-lidos"));

    // BOTÕES DO MODAL
    botaoMarcarTodas?.addEventListener(
        "click",
        marcarTodasComoLidas
    );

    botaoCriar?.addEventListener("click", abrirModal);
    botaoFechar?.addEventListener("click", fecharModal);
    botaoCancelar?.addEventListener("click", fecharModal);
    formulario?.addEventListener("submit", salvarAviso);
    categoriaAviso?.addEventListener("change", atualizarCamposDestino);
    destinoAviso?.addEventListener("change", () => {
        preencherOpcoesDestinatarios();
        atualizarCamposDestino();
    });

    modal?.addEventListener("click", (evento) => {
        if (evento.target === modal) {
            fecharModal();
        }
    });

    document.addEventListener("keydown", (evento) => {
        if (evento.key === "Escape") {
            fecharModal();
            fecharMenuLateral();
        }
    });

    carregarAvisos();
});
