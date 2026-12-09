

document.addEventListener('DOMContentLoaded', function () {

    // Seleciona os botões de mostrar/ocultar senha
    const botoesSenha = document.querySelectorAll('.mostrar-senha');

    botoesSenha.forEach(function (botao) {

        // Encontra o campo de senha pelo data-alvo
        const campo = document.getElementById(botao.dataset.alvo);

        // Se não encontrar o campo, interrompe
        if (!campo) {
            return;
        }

        // Encontra o risco do ícone do olho
        const risco = botao.querySelector('.risco-olho');

        // Estado inicial: senha oculta
        campo.type = 'password';

        botao.setAttribute('aria-pressed', 'false');
        botao.setAttribute('aria-label', 'Mostrar senha');

        if (risco) {
            risco.style.display = 'block';
        }

        // Ação ao clicar no olho
        botao.addEventListener('click', function () {

            if (campo.type === 'password') {

                // Mostra a senha
                campo.type = 'text';

                // Retira o risco do olho
                if (risco) {
                    risco.style.display = 'none';
                }

                // Altera a cor e o estado do botão
                botao.setAttribute('aria-pressed', 'true');
                botao.setAttribute('aria-label', 'Ocultar senha');

            } else {

                // Oculta a senha
                campo.type = 'password';

                // Coloca novamente o risco no olho
                if (risco) {
                    risco.style.display = 'block';
                }

                // Retorna à cor e ao estado inicial
                botao.setAttribute('aria-pressed', 'false');
                botao.setAttribute('aria-label', 'Mostrar senha');

            }

        });

    });

});
