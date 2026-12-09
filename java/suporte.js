document.addEventListener('DOMContentLoaded', () => {
    const formulario = document.getElementById('formSuporte');
    const feedback = document.getElementById('mensagemFeedback');
    const botao = document.getElementById('btnEnviarSuporte');

    if (!formulario || !feedback || !botao) {
        console.error('Suporte: elementos do formulário não encontrados.');
        return;
    }

    formulario.addEventListener('submit', async (evento) => {
        evento.preventDefault();

        if (!formulario.reportValidity()) {
            return;
        }

        if (botao.disabled) {
            return;
        }

        const textoOriginal = botao.textContent;

        feedback.textContent = 'Enviando sua mensagem...';
        feedback.className = 'feedback-msg';
        botao.disabled = true;
        botao.textContent = 'Enviando...';

        try {
            const resposta = await fetch(formulario.action, {
                method: 'POST',
                body: new FormData(formulario),
                headers: {
                    Accept: 'application/json'
                }
            });

            const conteudo = await resposta.text();
            let dados;

            try {
                dados = JSON.parse(conteudo);
            } catch {
                console.error('Resposta recebida do PHP:', conteudo);
                throw new Error(
                    'O servidor retornou uma resposta inválida. Verifique suporte.php.'
                );
            }

            feedback.textContent = dados.message ||
                'Não foi possível processar sua mensagem.';

            if (resposta.ok && dados.status === 'success') {
                feedback.classList.add('feedback-sucesso');
                formulario.reset();
            } else {
                feedback.classList.add('feedback-erro');
            }
        } catch (erro) {
            console.error('Erro ao enviar formulário de suporte:', erro);

            feedback.textContent = erro.message ||
                'Não foi possível conectar ao servidor. Tente novamente.';

            feedback.classList.add('feedback-erro');
        } finally {
            botao.disabled = false;
            botao.textContent = textoOriginal;
        }
    });
});