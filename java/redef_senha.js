
document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('formRedefinir');
    const codigo = document.getElementById('codigo');
    const senha = document.getElementById('novaSenha');
    const confirmar = document.getElementById('confirmarSenha');
    const feedback = document.getElementById('mensagemFeedback');
    const botao = document.getElementById('btnRedefinir');

    const parametros = new URLSearchParams(window.location.search);

    const tipoUrl = parametros.get('tipo');
    const tipoSalvo = localStorage.getItem('tipoRecuperacao');

    // Dica opcional; o servidor identifica a conta pelo e-mail que recebeu o código.
    let tipo = ['cliente', 'funcionario'].includes(tipoUrl)
        ? tipoUrl
        : (['cliente', 'funcionario'].includes(tipoSalvo) ? tipoSalvo : '');

    if (!form || !codigo || !senha || !confirmar || !feedback || !botao) {
        console.error('Não foi possível localizar os elementos do formulário.');
        return;
    }

    codigo.addEventListener('input', () => {
        codigo.value = codigo.value.replace(/\D/g, '').slice(0, 6);
    });

    form.addEventListener('submit', async (evento) => {
        evento.preventDefault();

        feedback.className = 'feedback-msg';
        feedback.textContent = '';

        const codigoDigitado = codigo.value.trim();
        const novaSenha = senha.value;
        const confirmarSenha = confirmar.value;

        if (!/^\d{6}$/.test(codigoDigitado)) {
            feedback.classList.add('error');
            feedback.textContent = 'Digite o código de 6 números.';
            codigo.focus();
            return;
        }

        if (novaSenha.length < 8) {
            feedback.classList.add('error');
            feedback.textContent =
                'A senha deve ter pelo menos 8 caracteres.';
            senha.focus();
            return;
        }

        if (novaSenha !== confirmarSenha) {
            feedback.classList.add('error');
            feedback.textContent = 'As senhas não são iguais.';
            confirmar.focus();
            return;
        }

        const email = localStorage.getItem('emailRecuperacao');

        if (!email) {
            feedback.classList.add('error');
            feedback.textContent =
                'E-mail de recuperação não encontrado. Solicite um novo código.';
            return;
        }

        botao.disabled = true;
        botao.textContent = 'Salvando...';

        try {
            const dados = new FormData();

            dados.append('email', email);
            dados.append('codigo', codigoDigitado);
            dados.append('nova_senha', novaSenha);
            dados.append('tipo', tipo);

            const resposta = await fetch('../php/validar_redefinicao.php', {
                method: 'POST',
                body: dados
            });

            const texto = await resposta.text();
            let resultado;

            try {
                resultado = JSON.parse(texto);
            } catch {
                console.error('Resposta recebida do PHP:', texto);
                throw new Error(
                    'Resposta inválida do servidor. Confira o PHP.'
                );
            }

            if (!resposta.ok || resultado.status !== 'success') {
                throw new Error(
                    resultado.message || 'Não foi possível redefinir a senha.'
                );
            }

            if (['cliente', 'funcionario'].includes(resultado.tipo)) {
                tipo = resultado.tipo;
            }

            localStorage.removeItem('emailRecuperacao');
            localStorage.removeItem('tipoRecuperacao');

            feedback.classList.add('success');
            feedback.textContent =
                resultado.message || 'Senha alterada com sucesso.';

            form.reset();

            setTimeout(() => {
                if (tipo === 'cliente') {
                    window.location.href = 'login_cliente.php';
                } else {
                    window.location.href = 'login_funcionario.php';
                }
            }, 1800);

        } catch (erro) {
            feedback.classList.add('error');
            feedback.textContent =
                erro.message || 'Erro ao redefinir a senha.';
        } finally {
            botao.disabled = false;
            botao.textContent = 'Redefinir senha';
        }
    });
});
