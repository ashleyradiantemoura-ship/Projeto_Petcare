(() => {
    "use strict";

    /* ==========================================
       ELEMENTOS DO FORMULÁRIO
       ========================================== */

    const form = document.getElementById("formCadPet");
    const inputFoto = document.getElementById("fotoPet");
    const caixaUpload = document.getElementById("uploadBox");
    const preview = document.getElementById("previewFotoPet");
    const textoUpload = document.getElementById("textoUpload");
    const btnCancelar = document.getElementById("btnCancelarPet");
    const campoPeso = document.getElementById("peso");

    if (!form || !inputFoto || !caixaUpload || !preview) {
        return;
    }

    const tamanhoMaximo = 5 * 1024 * 1024;
    const iconeOriginal = "../imagens/iconefoto.png";

    let urlFotoAtual = null;

    /* ==========================================
       ABRIR SELETOR DE FOTO
       ========================================== */

    function abrirSeletor() {
        inputFoto.click();
    }

    caixaUpload.addEventListener("click", (evento) => {
        if (evento.target !== inputFoto) {
            abrirSeletor();
        }
    });

    caixaUpload.addEventListener("keydown", (evento) => {
        if (evento.key === "Enter" || evento.key === " ") {
            evento.preventDefault();
            abrirSeletor();
        }
    });

    /* ==========================================
       VALIDAR FOTO
       ========================================== */

    function validarFoto(arquivo) {
        if (!arquivo) {
            return false;
        }

        const formatosPermitidos = [
            "image/jpeg",
            "image/png"
        ];

        if (!formatosPermitidos.includes(arquivo.type)) {
            alert("Selecione uma imagem JPG ou PNG.");
            return false;
        }

        if (arquivo.size > tamanhoMaximo) {
            alert("A foto deve ter no máximo 5 MB.");
            return false;
        }

        if (arquivo.size === 0) {
            alert("A imagem selecionada está vazia.");
            return false;
        }

        return true;
    }

    /* ==========================================
       MOSTRAR PRÉ-VISUALIZAÇÃO
       ========================================== */

    function processarArquivo(arquivo) {
        if (!validarFoto(arquivo)) {
            inputFoto.value = "";
            restaurarFoto();
            return;
        }

        if (urlFotoAtual) {
            URL.revokeObjectURL(urlFotoAtual);
        }

        urlFotoAtual = URL.createObjectURL(arquivo);

        preview.src = urlFotoAtual;
        preview.alt = "Foto do pet selecionada";

        preview.style.width = "100%";
        preview.style.height = "100%";
        preview.style.objectFit = "cover";
        preview.style.objectPosition = "center";
        preview.style.display = "block";

        caixaUpload.classList.add("foto-selecionada");

        if (textoUpload) {
            textoUpload.style.display = "none";
        }
    }

    /* ==========================================
       SELECIONAR FOTO
       ========================================== */

    inputFoto.addEventListener("change", () => {
        const arquivo = inputFoto.files[0];

        if (arquivo) {
            processarArquivo(arquivo);
        }
    });

    /* ==========================================
       ARRASTAR FOTO
       ========================================== */

    ["dragenter", "dragover"].forEach((tipo) => {
        caixaUpload.addEventListener(tipo, (evento) => {
            evento.preventDefault();
            evento.stopPropagation();

            caixaUpload.classList.add("arrastando");
        });
    });

    ["dragleave", "drop"].forEach((tipo) => {
        caixaUpload.addEventListener(tipo, (evento) => {
            evento.preventDefault();
            evento.stopPropagation();

            caixaUpload.classList.remove("arrastando");
        });
    });

    caixaUpload.addEventListener("drop", (evento) => {
        const arquivos = evento.dataTransfer.files;
        const arquivo = arquivos[0];

        if (!arquivo) {
            return;
        }

        if (!validarFoto(arquivo)) {
            inputFoto.value = "";
            restaurarFoto();
            return;
        }

        try {
            const transferencia = new DataTransfer();
            transferencia.items.add(arquivo);
            inputFoto.files = transferencia.files;
        } catch (erro) {
            alert(
                "Não foi possível anexar a foto. " +
                "Selecione-a clicando no quadro."
            );
            return;
        }

        processarArquivo(arquivo);
    });

    /* ==========================================
       RESTAURAR FOTO ORIGINAL
       ========================================== */

    function restaurarFoto() {
        if (urlFotoAtual) {
            URL.revokeObjectURL(urlFotoAtual);
            urlFotoAtual = null;
        }

        preview.src = iconeOriginal;
        preview.alt = "Adicionar foto do pet";

        preview.removeAttribute("style");

        caixaUpload.classList.remove(
            "foto-selecionada",
            "arrastando"
        );

        if (textoUpload) {
            textoUpload.style.display = "block";
            textoUpload.innerHTML =
                "Clique para adicionar<br>ou arraste a foto aqui";
        }
    }

    /* ==========================================
       VALIDAR PESO
       ========================================== */

    function validarPeso() {
        if (!campoPeso) {
            return true;
        }

        const valor = campoPeso.value.trim();

        if (valor === "") {
            return true;
        }

        const formatoValido = /^\d+(?:[.,]\d{1,2})?$/;

        const pesoNumerico = Number(
            valor.replace(",", ".")
        );

        if (
            !formatoValido.test(valor) ||
            !Number.isFinite(pesoNumerico) ||
            pesoNumerico <= 0 ||
            pesoNumerico > 10000
        ) {
            alert(
                "Informe um peso válido, por exemplo 10,5."
            );

            campoPeso.focus();
            return false;
        }

        return true;
    }

    /* ==========================================
       TUTOR SECUNDÁRIO (EXPANSÍVEL)
       ========================================== */

    const btnToggleTutorSec = document.getElementById("btnToggleTutorSecundario");
    const grupoTutorSec = document.getElementById("grupoTutorSecundario");
    const campoTutorSec = document.getElementById("tutorSecundario");
    const campoTutorPrincipal = document.getElementById("tutor");

    if (btnToggleTutorSec && grupoTutorSec && campoTutorSec) {
        btnToggleTutorSec.addEventListener("click", () => {
            const estaOculto = grupoTutorSec.style.display === "none";
            if (estaOculto) {
                grupoTutorSec.style.display = "block";
                btnToggleTutorSec.textContent = "- Remover tutor secundário";
            } else {
                grupoTutorSec.style.display = "none";
                campoTutorSec.value = "";
                btnToggleTutorSec.textContent = "+ Adicionar tutor secundário";
            }
        });
    }

    /* ==========================================
       VALIDAR FORMULÁRIO
       ========================================== */

    form.addEventListener("submit", (evento) => {
        if (!validarPeso()) {
            evento.preventDefault();
            return;
        }

        if (
            campoTutorPrincipal &&
            campoTutorSec &&
            campoTutorSec.tagName === "SELECT" &&
            campoTutorSec.value !== "" &&
            campoTutorSec.value === campoTutorPrincipal.value
        ) {
            evento.preventDefault();
            alert("O tutor secundário não pode ser o mesmo que o tutor principal.");
            campoTutorSec.focus();
            return;
        }

        const arquivo = inputFoto.files[0];

        if (arquivo && !validarFoto(arquivo)) {
            evento.preventDefault();
            inputFoto.value = "";
            restaurarFoto();
            return;
        }
    });

    /* ==========================================
       BOTÃO CANCELAR
       ========================================== */

    form.addEventListener("reset", () => {
        setTimeout(() => {
            inputFoto.value = "";
            restaurarFoto();
            if (grupoTutorSec && campoTutorSec && btnToggleTutorSec) {
                grupoTutorSec.style.display = "none";
                campoTutorSec.value = "";
                btnToggleTutorSec.textContent = "+ Adicionar tutor secundário";
            }
        }, 0);
    });

    /* ==========================================
       LIBERAR MEMÓRIA DA FOTO
       ========================================== */

    window.addEventListener("pagehide", () => {
        if (urlFotoAtual) {
            URL.revokeObjectURL(urlFotoAtual);
            urlFotoAtual = null;
        }
    });

})();