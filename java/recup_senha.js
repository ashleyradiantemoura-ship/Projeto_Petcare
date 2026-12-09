
document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('formRecuperar');
    const emailInput = document.getElementById('email');
    const feedback = document.getElementById('mensagemFeedback');
    const botao = document.getElementById('btnEnviar');

    const parametros = new URLSearchParams(window.location.search);
    // O tipo (cliente/funcionario) é só uma dica; o servidor procura o e-mail nas duas áreas.
    const tipoUrl = parametros.get('tipo');
    const tipo = ['cliente', 'funcionario'].includes(tipoUrl) ? tipoUrl : '';

    if (!form || !emailInput || !feedback || !botao) {
        console.error('Não foi possível localizar os elementos do formulário.');
        return;
    }

    form.addEventListener('submit', async (evento) => {
        evento.preventDefault();

        const email = emailInput.value.trim().toLowerCase();

        feedback.className = 'feedback-msg';
        feedback.textContent = '';

        if (!email) {
            feedback.classList.add('error');
            feedback.textContent = 'Informe seu e-mail.';
            emailInput.focus();
            return;
        }

        botao.disabled = true;
        botao.textContent = 'Enviando...';

        try {
            const dados = new FormData();
            dados.append('email', email);
            dados.append('tipo', tipo);

            const controle = new AbortController();
            const limite = setTimeout(() => controle.abort(), 45000);

            const resposta = await fetch('../php/recup_senha.php', {
                method: 'POST',
                body: dados,
                signal: controle.signal
            }).finally(() => clearTimeout(limite));

            const texto = await resposta.text();
            let resultado;

            try {
                resultado = JSON.parse(texto);
            } catch {
                console.error('Resposta recebida do PHP:', texto);
                throw new Error(
                    'O servidor retornou uma resposta inválida. Confira o PHP.'
                );
            }

            if (!resposta.ok || resultado.status !== 'success') {
                throw new Error(
                    resultado.message || 'Não foi possível enviar o código.'
                );
            }

            localStorage.setItem('emailRecuperacao', email);
            localStorage.setItem('tipoRecuperacao', tipo);

            feedback.classList.add('success');
            feedback.textContent =
                resultado.message || 'Código enviado para seu e-mail.';

            setTimeout(() => {
                window.location.href = tipo
                    ? `redef_senha.html?tipo=${encodeURIComponent(tipo)}`
                    : 'redef_senha.html';
            }, 1400);

        } catch (erro) {
            feedback.classList.add('error');
            feedback.textContent = erro.name === 'AbortError'
                ? 'O servidor demorou para responder. Tente novamente.'
                : (erro.message || 'Erro ao solicitar recuperação de senha.');
        } finally {
            botao.disabled = false;
            botao.textContent = 'Enviar código';
        }
    });
});
