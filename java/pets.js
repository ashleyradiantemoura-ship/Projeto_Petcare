document.addEventListener("DOMContentLoaded", function () {
    const modalEditar = document.getElementById("modalEditarPet");
    const modalExcluir = document.getElementById("modalExcluirPet");

    // BUSCA AUTOMÁTICA
    const campoBusca = document.getElementById("buscarPets");
    const listaPets = document.querySelector(".lista-pets");
    const cards = Array.from(
        document.querySelectorAll(".lista-pets .card-pet")
    );

    function normalizar(texto) {
        return String(texto || "")
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
            .toLowerCase()
            .trim();
    }

    let mensagemVazia = null;

    if (listaPets && cards.length > 0) {
        mensagemVazia = document.createElement("p");
        mensagemVazia.className = "mensagem-busca-vazia";
        mensagemVazia.textContent =
            "Nenhum pet encontrado para esta pesquisa.";
        mensagemVazia.hidden = true;
        listaPets.appendChild(mensagemVazia);
    }

    function filtrarPets() {
        if (!campoBusca) return;

        const termo = normalizar(campoBusca.value);
        let encontrados = 0;

        cards.forEach(function (card) {
            const nome =
                card.querySelector(".nome-pet")?.textContent || "";

            const especieRaca =
                card.querySelector(".especie-raca")?.textContent || "";

            const tutor =
                card.querySelector(".tutor-pet")?.textContent || "";

            const corresponde = normalizar(
                nome + " " + especieRaca + " " + tutor
            ).includes(termo);

            card.hidden = !corresponde;
            card.style.display = corresponde ? "" : "none";

            if (corresponde) encontrados++;
        });

        if (mensagemVazia) {
            mensagemVazia.hidden = encontrados !== 0;
        }
    }

    if (campoBusca) {
        campoBusca.addEventListener("input", filtrarPets);

        campoBusca.addEventListener("keydown", function (evento) {
            if (evento.key === "Enter") {
                evento.preventDefault();
            }
        });

        const formulario = campoBusca.closest("form");

        if (formulario) {
            formulario.addEventListener("submit", function (evento) {
                evento.preventDefault();
            });
        }

        filtrarPets();
    }

    // BOTÃO REMOVER TUTOR SECUNDÁRIO NO MODAL DO CLIENTE
    const btnRemoverTutorSec = document.getElementById("btnRemoverTutorSecundario");
    const campoTutorSec = document.getElementById("editar_tutor_secundario");
    const statusTutorSec = document.getElementById("status_tutor_secundario");
    let nomeTutorSecAtual = "";

    if (btnRemoverTutorSec && campoTutorSec) {
        btnRemoverTutorSec.addEventListener("click", function (evento) {
            evento.preventDefault();
            const labelTutor = nomeTutorSecAtual ? nomeTutorSecAtual : "este 2º tutor";
            const confirmou = window.confirm(
                "Tem certeza que deseja remover " + labelTutor + " deste pet?"
            );

            if (!confirmou) {
                return;
            }

            campoTutorSec.value = "";
            nomeTutorSecAtual = "";
            btnRemoverTutorSec.hidden = true;

            if (statusTutorSec) {
                statusTutorSec.textContent = "Será removido ao salvar.";
                statusTutorSec.style.color = "#D93030";
            }
        });

        campoTutorSec.addEventListener("input", function () {
            const temValor = campoTutorSec.value.trim() !== "";
            btnRemoverTutorSec.hidden = !temValor;

            if (statusTutorSec) {
                statusTutorSec.textContent = temValor ? "" : "Nenhum 2º tutor vinculado.";
                statusTutorSec.style.color = "#647875";
            }
        });
    }

    // EDITAR PET
    document.querySelectorAll(".botao-editar-pet").forEach(function (botao) {
        botao.addEventListener("click", function () {
            const campos = {
                editar_id_pet: this.dataset.id,
                editar_nome: this.dataset.nome,
                editar_especie: this.dataset.especie,
                editar_raca: this.dataset.raca,
                editar_sexo: this.dataset.sexo,
                editar_data_nascimento: this.dataset.nascimento,
                editar_id_cliente: this.dataset.idCliente,
                editar_id_secundario: this.dataset.idSecundario
            };

            Object.entries(campos).forEach(function ([id, valor]) {
                const campo = document.getElementById(id);

                if (campo) {
                    campo.value = valor || "";
                }
            });

            // Controle do campo Tutor Secundário no modal do cliente (meus_pets.php)
            const grupoTutorSec = document.getElementById("grupo_editar_tutor_secundario");
            if (grupoTutorSec && campoTutorSec) {
                const ehPrincipal = this.dataset.ehPrincipal === "1";
                const emailSec = (this.dataset.tutorSecundarioEmail || "").trim();
                const nomeSec = (this.dataset.tutorSecundarioNome || "").trim();
                nomeTutorSecAtual = nomeSec;

                if (ehPrincipal) {
                    grupoTutorSec.style.display = "";
                    campoTutorSec.value = emailSec;

                    if (btnRemoverTutorSec) {
                        btnRemoverTutorSec.hidden = (emailSec === "");
                    }
                    if (statusTutorSec) {
                        statusTutorSec.style.color = "#647875";
                        statusTutorSec.textContent = emailSec !== ""
                            ? "Atual: " + nomeSec
                            : "Nenhum 2º tutor vinculado.";
                    }
                } else {
                    grupoTutorSec.style.display = "none";
                    campoTutorSec.value = "";
                    if (btnRemoverTutorSec) {
                        btnRemoverTutorSec.hidden = true;
                    }
                }
            }

            abrirModal(modalEditar);
        });
    });

    // EXCLUIR PET
    document.querySelectorAll(".botao-excluir-pet").forEach(function (botao) {
        botao.addEventListener("click", function () {
            const campoId = document.getElementById("excluir_id_pet");
            const campoNome = document.getElementById("nomePetExcluir");

            if (campoId) {
                campoId.value = this.dataset.id || "";
            }

            if (campoNome) {
                campoNome.textContent = this.dataset.nome || "";
            }

            abrirModal(modalExcluir);
        });
    });

    // FECHAR MODAIS PELOS BOTÕES
    document.querySelectorAll("[data-fechar-modal]").forEach(function (botao) {
        botao.addEventListener("click", function () {
            const modal = document.getElementById(
                this.dataset.fecharModal
            );

            fecharModal(modal);
        });
    });

    // FECHAR AO CLICAR NO FUNDO
    document.querySelectorAll(".modal-overlay").forEach(function (modal) {
        modal.addEventListener("click", function (evento) {
            if (evento.target === modal) {
                fecharModal(modal);
            }
        });
    });

    // ESC FECHA OS MODAIS
    document.addEventListener("keydown", function (evento) {
        if (evento.key === "Escape") {
            document.querySelectorAll(".modal-overlay.aberto")
                .forEach(function (modal) {
                    fecharModal(modal);
                });
        }
    });

    function abrirModal(modal) {
        if (!modal) return;

        modal.classList.add("aberto");
        modal.setAttribute("aria-hidden", "false");
        document.body.classList.add("modal-aberto");
    }

    function fecharModal(modal) {
        if (!modal) return;

        modal.classList.remove("aberto");
        modal.setAttribute("aria-hidden", "true");

        if (!document.querySelector(".modal-overlay.aberto")) {
            document.body.classList.remove("modal-aberto");
        }
    }
});