

document.addEventListener('DOMContentLoaded', function () {

    // ========================================
    // 1. FORMATAÇÃO DO CPF
    // ========================================

    const camposCPF = document.querySelectorAll(
        'input[name="cpf"], input[id="cpf"]'
    );

    camposCPF.forEach(function (campo) {

        campo.addEventListener('input', function () {

            let cpf = this.value.replace(/\D/g, '');

            // Limita a 11 números
            cpf = cpf.substring(0, 11);

            // Formata: 000.000.000-00
            cpf = cpf.replace(/(\d{3})(\d)/, '$1.$2');
            cpf = cpf.replace(/(\d{3})(\d)/, '$1.$2');
            cpf = cpf.replace(/(\d{3})(\d{1,2})$/, '$1-$2');

            this.value = cpf;
        });

    });


    // ========================================
    // 2. FORMATAÇÃO DA DATA DE NASCIMENTO
    // ========================================

    const camposData = document.querySelectorAll(
        'input[name="nascimento"], input[name="data_nascimento"], input[id="nascimento"], input[id="data_nascimento"]'
    );

    camposData.forEach(function (campo) {

        campo.addEventListener('input', function () {

            let data = this.value.replace(/\D/g, '');

            // Limita a 8 números
            data = data.substring(0, 8);

            // Formata: DD/MM/AAAA
            if (data.length > 4) {
                data = data.replace(
                    /^(\d{2})(\d{2})(\d{1,4}).*/,
                    '$1/$2/$3'
                );
            } else if (data.length > 2) {
                data = data.replace(
                    /^(\d{2})(\d{1,2})/,
                    '$1/$2'
                );
            }

            this.value = data;
        });

    });


    // ========================================
    // 3. MOSTRAR E OCULTAR SENHA
    // ========================================

    const botoesSenha = document.querySelectorAll('.mostrar-senha');

    botoesSenha.forEach(function (botao) {

        const campo = document.getElementById(botao.dataset.alvo);

        if (!campo) {
            return;
        }

        const risco = botao.querySelector('.risco-olho');

        // Define o estado inicial: senha oculta
        campo.type = 'password';
        botao.setAttribute('aria-pressed', 'false');

        if (risco) {
            risco.style.display = 'block';
        }

        botao.addEventListener('click', function () {

            const senhaOculta = campo.type === 'password';

            if (senhaOculta) {

                // Mostra a senha
                campo.type = 'text';

                // Remove o risco do olho
                if (risco) {
                    risco.style.display = 'none';
                }

                botao.setAttribute('aria-pressed', 'true');
                botao.setAttribute('aria-label', 'Ocultar senha');

            } else {

                // Oculta a senha
                campo.type = 'password';

                // Mostra o risco do olho
                if (risco) {
                    risco.style.display = 'block';
                }

                botao.setAttribute('aria-pressed', 'false');

                if (botao.dataset.alvo === 'confirmar-senha') {
                    botao.setAttribute(
                        'aria-label',
                        'Mostrar confirmação de senha'
                    );
                } else {
                    botao.setAttribute('aria-label', 'Mostrar senha');
                }

            }

        });

    });


    // ========================================
    // 4. VALIDAÇÃO DA CONFIRMAÇÃO DA SENHA
    // ========================================

    const formularios = document.querySelectorAll('form');

    formularios.forEach(function (formulario) {

        formulario.addEventListener('submit', function (evento) {

            const senha = formulario.querySelector(
                'input[name="senha"], input[id="senha"]'
            );

            const confirmarSenha = formulario.querySelector(
                'input[name="confirmar-senha"], input[name="confirmar_senha"], input[id="confirmar-senha"], input[id="confirmar_senha"]'
            );

            // Só verifica se os dois campos existirem
            if (senha && confirmarSenha) {

                if (senha.value !== confirmarSenha.value) {

                    evento.preventDefault();

                    alert('As senhas não coincidem. Confira e tente novamente.');

                    confirmarSenha.focus();

                    return;
                }

            }

        });

    });

});
