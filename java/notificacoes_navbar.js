/* PetCare - dropdown de avisos. Reutiliza avisos_api.php. */
(() => {
  'use strict';
  function iniciar() {
    const botoes = [...document.querySelectorAll('.botao-notificacao')];
    if (!botoes.length) return;
    const api = new URL('../php/avisos_api.php', document.currentScript?.src || location.href).href;
    const paginaAvisos = new URL('../html/avisos.php', document.currentScript?.src || location.href).href;
    const formatarData = valor => {
      if (!valor) return '';
      const d = new Date(String(valor).replace(' ', 'T'));
      return isNaN(d.getTime()) ? String(valor) : d.toLocaleString('pt-BR', {day:'2-digit',month:'2-digit',year:'numeric',hour:'2-digit',minute:'2-digit'});
    };
    const icones = { urgente: 'fa-triangle-exclamation', importante: 'fa-circle-exclamation', informativo: 'fa-bell' };
    const fechado = () => document.querySelectorAll('.notificacoes-dropdown').forEach(p => { p.hidden = true; p.previousElementSibling?.setAttribute('aria-expanded', 'false'); });
    botoes.forEach((botao, indice) => {
      if (botao.dataset.notificacoesIniciado) return;
      botao.dataset.notificacoesIniciado = '1';
      const pai = document.createElement('div');
      pai.className = 'notificacoes-ancora';
      botao.parentNode.insertBefore(pai, botao);
      pai.appendChild(botao);
      botao.setAttribute('aria-haspopup', 'dialog');
      botao.setAttribute('aria-expanded', 'false');
      const painel = document.createElement('section');
      painel.className = 'notificacoes-dropdown';
      painel.id = `notificacoes-painel-${indice}`;
      painel.hidden = true;
      painel.setAttribute('aria-label', 'Avisos recentes');
      botao.setAttribute('aria-controls', painel.id);
      pai.appendChild(painel);
      const topo = document.createElement('div'); topo.className = 'notificacoes-topo';
      const titulo = document.createElement('strong'); titulo.textContent = 'Notificações';
      const contagem = document.createElement('span'); contagem.className = 'notificacoes-contagem';
      topo.append(titulo, contagem);
      const lista = document.createElement('div'); lista.className = 'notificacoes-lista';
      const rodape = document.createElement('a'); rodape.className = 'notificacoes-ver-todos'; rodape.href = paginaAvisos; rodape.textContent = 'Ver todos os avisos';
      painel.append(topo, lista, rodape);
      const mensagem = txt => { lista.replaceChildren(); const p = document.createElement('p'); p.className = 'notificacoes-vazio'; p.textContent = txt; lista.appendChild(p); };
      async function carregar() {
        mensagem('Carregando avisos...');
        try {
          const resposta = await fetch(api, {credentials:'same-origin', cache:'no-store', headers:{Accept:'application/json'}});
          const dados = await resposta.json();
          if (!resposta.ok || dados.status !== 'sucesso') throw new Error(dados.mensagem || 'Não foi possível carregar os avisos.');
          const avisos = Array.isArray(dados.avisos) ? dados.avisos : [];
          avisos.sort((a,b) => String(b.data_criacao || b.data || '').localeCompare(String(a.data_criacao || a.data || '')));
          // Quantidade de avisos exibidos no dropdown (máximo de 3).
          contagem.textContent = String(Math.min(avisos.length, 3));
          lista.replaceChildren();
          if (!avisos.length) { mensagem('Nenhum aviso disponível.'); return; }
          avisos.slice(0,3).forEach(aviso => {
            const tipo = String(aviso.tipo || 'informativo').toLowerCase();
            const lido = Number(aviso.lido) === 1 || aviso.lido === true;
            const item = document.createElement('article'); item.className = `notificacoes-item ${lido ? 'lido' : 'nao-lido'}`;
            const icone = document.createElement('span'); icone.className = 'notificacoes-icone';
            const i = document.createElement('i'); i.className = `fa-solid ${icones[tipo] || icones.informativo}`; i.setAttribute('aria-hidden','true'); icone.append(i);
            const corpo = document.createElement('div'); corpo.className = 'notificacoes-info';
            const nome = document.createElement('strong'); nome.textContent = aviso.titulo || 'Aviso';
            const msg = document.createElement('p'); msg.textContent = aviso.mensagem || '';
            const meta = document.createElement('small'); meta.textContent = `${formatarData(aviso.data_criacao || aviso.data)} · ${tipo === 'urgente' ? 'Urgente' : tipo === 'importante' ? 'Importante' : 'Informativo'}`;
            corpo.append(nome,msg,meta);
            item.append(icone,corpo);
            if (!lido) { const bolinha = document.createElement('span'); bolinha.className = 'notificacoes-nao-lido'; bolinha.setAttribute('aria-label','Não lido'); item.append(bolinha); }
            lista.append(item);
          });
        } catch (erro) { mensagem(erro.message || 'Erro ao carregar avisos.'); }
      }
      botao.addEventListener('click', async e => {
        e.stopPropagation();
        const abrir = painel.hidden;
        fechado();
        if (abrir) { painel.hidden = false; botao.setAttribute('aria-expanded','true'); await carregar(); }
      });
      painel.addEventListener('click', e => e.stopPropagation());
    });
    document.addEventListener('click', fechado);
    document.addEventListener('keydown', e => { if (e.key === 'Escape') fechado(); });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar);
  else iniciar();
})();
