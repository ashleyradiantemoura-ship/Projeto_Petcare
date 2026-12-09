
"use strict";

document.addEventListener("DOMContentLoaded", function () {
    // ======================================================
    // ELEMENTOS DO MENU
    // ======================================================

    const menuLateral = document.getElementById("menuLateral");
    const fundoMenu = document.getElementById("fundoMenu");
    const abrirMenu = document.getElementById("abrirMenu");
    const fecharMenu = document.getElementById("fecharMenu");

    // ======================================================
    // ABRIR MENU LATERAL
    // ======================================================

    function mostrarMenu() {
        if (!menuLateral || !fundoMenu) {
            return;
        }

        menuLateral.classList.add("aberto");
        fundoMenu.classList.add("aberto");

        menuLateral.setAttribute("aria-hidden", "false");
        fundoMenu.setAttribute("aria-hidden", "false");

        if (abrirMenu) {
            abrirMenu.setAttribute("aria-expanded", "true");
        }

        document.body.style.overflow = "hidden";
    }

    // ======================================================
    // FECHAR MENU LATERAL
    // ======================================================

    function esconderMenu() {
        if (!menuLateral || !fundoMenu) {
            return;
        }

        menuLateral.classList.remove("aberto");
        fundoMenu.classList.remove("aberto");

        menuLateral.setAttribute("aria-hidden", "true");
        fundoMenu.setAttribute("aria-hidden", "true");

        if (abrirMenu) {
            abrirMenu.setAttribute("aria-expanded", "false");
        }

        document.body.style.overflow = "";
    }

    // ======================================================
    // EVENTOS DO MENU
    // ======================================================

    if (abrirMenu) {
        abrirMenu.addEventListener("click", mostrarMenu);
    }

    if (fecharMenu) {
        fecharMenu.addEventListener("click", esconderMenu);
    }

    if (fundoMenu) {
        fundoMenu.addEventListener("click", esconderMenu);
    }

    // ======================================================
    // DROPDOWN DO NOME E CARGO
    // ======================================================

    const nomeUsuario = document.getElementById("nomeUsuario");
    const cargoUsuario = document.getElementById("cargoUsuario");

    function alternarCargo() {
        if (!nomeUsuario || !cargoUsuario) {
            return;
        }

        const aberto =
            nomeUsuario.getAttribute("aria-expanded") === "true";

        cargoUsuario.hidden = aberto;

        nomeUsuario.setAttribute(
            "aria-expanded",
            String(!aberto)
        );
    }

    if (nomeUsuario && cargoUsuario) {
        nomeUsuario.addEventListener("click", alternarCargo);

        nomeUsuario.addEventListener("keydown", function (evento) {
            if (evento.key === "Enter" || evento.key === " ") {
                evento.preventDefault();
                alternarCargo();
            }

            if (evento.key === "Escape") {
                cargoUsuario.hidden = true;
                nomeUsuario.setAttribute("aria-expanded", "false");
            }
        });
    }

    // ======================================================
    // FECHAR COM ESC
    // ======================================================

    document.addEventListener("keydown", function (evento) {
        if (evento.key === "Escape") {
            esconderMenu();
        }
    });
});
