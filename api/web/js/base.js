// Peças comuns a todas as telas: conversa com a API, dados guardados
// (cache), a "casca" da página e formatações.
//
// As telas são da colega do grupo (telas-presente/). Elas guardam tudo em
// window.APP: aqui chamado de A. Usamos dela os desenhos prontos (ícones,
// avatar, anel de frequência, modal, toast) e trocamos os dados simulados
// pelos da API.

export const A = window.APP;
export const { S, ic, esc, toast, avatar, pct, fcls, freqPill, ring } = A;

// =====================================================================
// Sessão (o token do login fica só nesta aba do navegador)
// =====================================================================
const CHAVE_SESSAO = 'presente.web.sessao';

export function lerSessao() {
  try {
    return JSON.parse(sessionStorage.getItem(CHAVE_SESSAO));
  } catch {
    return null;
  }
}

let sessao = lerSessao();

export function guardarSessao(nova) {
  sessao = nova;
  if (nova) sessionStorage.setItem(CHAVE_SESSAO, JSON.stringify(nova));
  else sessionStorage.removeItem(CHAVE_SESSAO);
}

let aoExpirar = () => {};
/** Quem cuida do login diz o que fazer quando o token vence (entrada.js). */
export function quandoASessaoExpirar(fn) {
  aoExpirar = fn;
}

// =====================================================================
// API (mesmo endereço da página: a API entrega o /web/)
// =====================================================================
export async function api(metodo, rota, corpo) {
  const cabecalhos = {};
  if (corpo !== undefined) cabecalhos['Content-Type'] = 'application/json';
  if (sessao) cabecalhos.Authorization = 'Bearer ' + sessao.token;
  let resposta;
  try {
    resposta = await fetch(rota, { method: metodo, headers: cabecalhos, body: corpo !== undefined ? JSON.stringify(corpo) : undefined });
  } catch {
    throw Object.assign(new Error('Sem conexão com a API. Ela está ligada?'), { codigo: 'sem_rede' });
  }
  const dados = resposta.status === 204 ? null : await resposta.json().catch(() => null);
  if (resposta.status === 401 && sessao && rota !== '/auth/login') aoExpirar();
  if (!resposta.ok) {
    throw Object.assign(new Error(dados?.mensagem ?? `Erro ${resposta.status}`), { codigo: dados?.erro, status: resposta.status });
  }
  return dados;
}

// =====================================================================
// Dados guardados
// As telas são funções que devolvem HTML na hora. Quando o dado ainda não
// chegou, a tela mostra "Carregando…" e a página é redesenhada quando ele
// chega. Cada dado tem uma chave (ex.: 'turmas', 'painel:12').
// =====================================================================
const cache = new Map();

/** Devolve {dados, erro, carregando}; na 1ª vez, começa a buscar. */
export function carregar(chave, buscar) {
  let c = cache.get(chave);
  if (!c) {
    c = { carregando: false, buscar };
    cache.set(chave, c);
    atualizar(chave, buscar);
  }
  return c;
}

/** Busca de novo, mantendo o dado antigo na tela enquanto isso. Redesenha se mudou. */
export async function atualizar(chave, buscar) {
  const c = cache.get(chave) ?? { carregando: false };
  c.buscar = buscar ?? c.buscar;
  cache.set(chave, c);
  if (c.carregando || !c.buscar) return;
  c.carregando = true;
  const antes = JSON.stringify(c.dados);
  try {
    c.dados = await c.buscar();
    c.erro = null;
  } catch (e) {
    c.erro = e;
  } finally {
    c.carregando = false;
  }
  if (JSON.stringify(c.dados) !== antes || c.erro) A.render();
}

/** Esquece os dados cujas chaves começam com o prefixo (serão buscados de novo). */
export function esquecer(...prefixos) {
  for (const k of [...cache.keys()]) if (prefixos.some((p) => k.startsWith(p))) cache.delete(k);
}

export function esquecerTudo() {
  cache.clear();
}

export function dadoGuardado(chave) {
  return cache.get(chave)?.dados;
}

// =====================================================================
// Casca da página e estados
// =====================================================================

/** A casca dela (menu lateral + topo), sem os botões das partes simuladas. */
export function tela(rota, titulo, trilha, corpo) {
  return A.shell(rota, titulo, trilha, corpo)
    .replace(/<div class="side-help"[\s\S]*?<\/button><\/div>/, '')
    .replace(/<button class="cmdk"[\s\S]*?<\/button>/, '')
    .replace(/<div class="demo-switch"[\s\S]*?<\/div>/, '')
    .replace(/<button class="icon-btn[^"]*" data-action="wf-toggle"[\s\S]*?<\/button>/, '')
    .replace(/<button class="icon-btn" data-action="bell"[\s\S]*?<\/button>/, '');
}

/** O que mostrar enquanto o dado não chega (ou se deu erro). */
export function aguardando(c, texto = 'Carregando…') {
  if (c?.erro) {
    return `<section class="card">${A.stateHTML('error', 'Não foi possível carregar', esc(c.erro.message), '<button class="btn" data-action="pw-recarregar">Tentar de novo</button>')}</section>`;
  }
  return `<section class="card"><div class="card-b muted" style="padding:40px;text-align:center">${texto}</div></section>`;
}

A.actions['pw-recarregar'] = () => {
  esquecerTudo();
  A.render();
};

/** Mostra o erro da API num lugar da tela (ex.: dentro de um formulário). */
export function mostrarErro(idCaixa, mensagem) {
  const caixa = document.getElementById(idCaixa);
  if (caixa) caixa.innerHTML = `<div class="note bad" role="alert">${ic('alertC', 'sm')}<div>${esc(mensagem)}</div></div>`;
  else toast(mensagem, '', 'bad');
}

/** Lê um formulário como objeto {nomeDoCampo: valor}. */
export function lerFormulario(form) {
  return Object.fromEntries(new FormData(form).entries());
}

// =====================================================================
// Formatações
// =====================================================================
export const DIAS = ['', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];
export const DIAS_CURTOS = ['', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

/** "2026-11-26T18:27:41Z" -> "15:27" (hora do navegador) */
export const hora = (iso) => (iso ? new Date(iso).toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }) : '');
/** "10:20:00" -> "10:20" */
export const horaCurta = (hhmmss) => (hhmmss ? hhmmss.slice(0, 5) : '');
/** "2026-11-26" -> "26/11/2026" */
export const dataBr = (iso) => (iso ? iso.slice(0, 10).split('-').reverse().join('/') : '');
/** "2026-11-26" -> "26/11" */
export const dataCurta = (iso) => (iso ? iso.slice(5, 10).split('-').reverse().join('/') : '');
/** "2026-11-26T..." -> "26/11 às 15:27" */
export const dataHora = (iso) => (iso ? `${new Date(iso).toLocaleDateString('pt-BR', { day: '2-digit', month: '2-digit' })} às ${hora(iso)}` : '');
/** Dia da semana (1 = segunda) de uma data "2026-11-26". */
export const diaDaSemana = (iso) => {
  const d = new Date(iso + 'T12:00:00').getDay();
  return d === 0 ? 7 : d;
};
/**
 * A grade em texto curto, juntando os dias com o mesmo horário:
 * "Seg e Qua 10:20–11:10", "Todos os dias 00:00–23:59".
 */
export function grade(horarios) {
  const porHorario = new Map();
  for (const h of horarios ?? []) {
    const faixa = `${horaCurta(h.horaInicio)}–${horaCurta(h.horaFim)}`;
    porHorario.set(faixa, [...(porHorario.get(faixa) ?? []), h.diaSemana]);
  }
  return [...porHorario].map(([faixa, dias]) => {
    const nomes = dias.sort().map((d) => DIAS_CURTOS[d]);
    const quais = dias.length === 7 ? 'Todos os dias' : nomes.length > 1 ? `${nomes.slice(0, -1).join(', ')} e ${nomes.at(-1)}` : nomes[0];
    return `${quais} ${faixa}`;
  }).join('; ');
}

/** Barrinha de frequência (desenho dela). null = sem aulas ainda. */
export function barraFrequencia(f, largura = 130) {
  if (f == null) return '<span class="muted">sem aulas</span>';
  return `<div class="mini-bar" style="min-width:${largura}px"><div class="bar-track"><div class="bar-fill ${fcls(f) === 'ok' ? '' : fcls(f)}" style="width:${f}%"></div></div><b>${pct(f)}</b></div>`;
}

export const pilulaFrequencia = (f) => (f == null ? '<span class="pill pend">Sem aulas</span>' : freqPill(f, true));

/** Planilha .csv (abre no Excel), como a exportação do protótipo. */
export function baixarCsv(nome, linhas) {
  const csv = '﻿' + linhas.map((l) => l.map((c) => `"${String(c ?? '').replace(/"/g, '""')}"`).join(';')).join('\n');
  const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8' }));
  const link = Object.assign(document.createElement('a'), { href: url, download: nome + '.csv' });
  document.body.appendChild(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  toast('Planilha exportada', nome + '.csv (abre no Excel ou Google Planilhas)');
}

/** Ação de botão com "trava" (evita clique duplo) e erro em toast. */
export async function comBotao(el, fn, tituloDoErro = 'Não foi possível concluir') {
  if (el) el.disabled = true;
  try {
    return await fn();
  } catch (e) {
    toast(tituloDoErro, e.message, 'bad');
  } finally {
    if (el?.isConnected) el.disabled = false;
  }
}
