
document.addEventListener('DOMContentLoaded', () => {

    const abas = [
        ...document.querySelectorAll('.aba-prontuario')
    ];

    const conteudos = [
        ...document.querySelectorAll('.conteudo-aba')
    ];

    /* ========================================
       SELECIONAR ABA
    ======================================== */

    function selecionar(aba) {

        const nome = aba.dataset.aba;

        abas.forEach(item => {

            const ativa = item === aba;

            item.classList.toggle('ativa', ativa);

            item.setAttribute(
                'aria-selected',
                String(ativa)
            );

            item.tabIndex = ativa ? 0 : -1;

        });

        conteudos.forEach(item => {

            item.classList.toggle(
                'ativa',
                item.id === 'aba-' + nome
            );

        });
    }

    /* ========================================
       EVENTOS DAS ABAS
    ======================================== */

    abas.forEach((aba, i) => {

        aba.addEventListener('click', () => {
            selecionar(aba);
        });

        aba.addEventListener('keydown', evento => {

            if (
                ![
                    'ArrowLeft',
                    'ArrowRight',
                    'Home',
                    'End'
                ].includes(evento.key)
            ) {
                return;
            }

            evento.preventDefault();

            const prox =
                evento.key === 'Home'
                    ? 0
                    : evento.key === 'End'
                        ? abas.length - 1
                        : (
                            i +
                            (
                                evento.key === 'ArrowRight'
                                    ? 1
                                    : -1
                            ) +
                            abas.length
                        ) % abas.length;

            abas[prox].focus();

            selecionar(abas[prox]);

        });

    });

});
