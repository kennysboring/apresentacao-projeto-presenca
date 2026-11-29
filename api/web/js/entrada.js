// Login, saída e menus de cada perfil.
import { A, S, ic, esc, toast, api, guardarSessao, lerSessao, quandoASessaoExpirar, esquecerTudo, dadoGuardado } from './base.js';

const PERFIS = { ADMINISTRADOR: 'admin', PROFESSOR: 'professor', ALUNO: 'aluno' };

function entrarCom(resposta) {
  const perfil = PERFIS[resposta.usuario.perfil];
  const usuario = {
    id: resposta.usuario.id,
    nome: resposta.usuario.nome,
    perfil,
    // A casca das telas dela lê estes campos (só para o subtítulo); não vêm da API.
    classe: '2A',
    matricula: '',
    cargo: 'Secretaria',
  };
  guardarSessao({ token: resposta.token, usuario });
  S.user = usuario;
  esquecerTudo();
  A.go(A.HOME[perfil]);
}

export function sair(motivo) {
  guardarSessao(null);
  S.user = null;
  esquecerTudo();
  location.hash = '#/login';
  if (motivo) toast(motivo, '', 'warn');
}

quandoASessaoExpirar(() => sair('Sua sessão expirou. Entre de novo.'));

async function login(usuario, senha) {
  const caixa = document.getElementById('lg-err');
  try {
    entrarCom(await api('POST', '/auth/login', { login: usuario, senha }));
  } catch (e) {
    if (caixa) caixa.innerHTML = `<div class="note bad" role="alert">${ic('alertC')}<div>${esc(e.message)}</div></div>`;
  }
}

A.doLogin = (form) => {
  const usuario = form.user.value.trim();
  const senha = form.pass.value;
  if (!usuario || !senha) {
    document.getElementById('lg-err').innerHTML = `<div class="note bad" role="alert">${ic('alertC')}<div>Informe o e-mail ou a matrícula e a senha para entrar.</div></div>`;
    return;
  }
  login(usuario, senha);
};

// Botões de acesso rápido da tela de login: usuários do banco de testes.
const ACESSO_RAPIDO = { admin: 'ADM-0001', professor: 'PRF-0001', aluno: '20260214' };
A.actions['demo-login'] = (el) => login(ACESSO_RAPIDO[el.dataset.p], 'demo123');
A.actions.switch = () => {};
A.actions.logout = () => sair('Sessão encerrada');

// Tira da tela de login o que leva às partes simuladas do protótipo.
const verLogin = A.viewLogin;
A.viewLogin = () =>
  verLogin()
    .replace(/<button type="button" class="btn ghost" style="width:100%;margin-top:12px" data-action="goto" data-r="terminal">[\s\S]*?<\/button>/, '')
    .replace(/<button type="button" class="btn ghost sm" style="width:100%;margin-top:6px" data-action="goto" data-r="hub">[\s\S]*?<\/button>/, '')
    .replace('Credenciais de teste: senha <b>demo123</b> para qualquer usuário ativo.', 'Protótipo ligado à API. Usuários do banco de testes, senha <b>demo123</b>.');

// Menus (mesmos itens das telas dela)
A.MENUS.admin.splice(0, Infinity,
  { t: 'Visão geral', items: [{ r: 'admin/dashboard', l: 'Painel', i: 'grid' }] },
  { t: 'Gestão', items: [
    { r: 'admin/usuarios', l: 'Usuários', i: 'users' },
    { r: 'admin/biometria', l: 'Cadastro biométrico', i: 'finger' },
    { r: 'admin/disciplinas', l: 'Disciplinas', i: 'book' },
    { r: 'admin/turmas', l: 'Turmas', i: 'cap' },
  ] },
  { t: 'Acompanhamento', items: [{ r: 'admin/relatorios', l: 'Relatórios', i: 'chart' }] });
A.MENUS.professor.splice(0, Infinity,
  { t: 'Visão geral', items: [{ r: 'prof/inicio', l: 'Início', i: 'grid' }] },
  { t: 'Aulas', items: [
    { r: 'prof/turmas', l: 'Minhas turmas', i: 'cap' },
    { r: 'prof/chamada', l: 'Painel de chamada', i: 'clip', live: () => Boolean(dadoGuardado('turmas')?.some((t) => t.aulaAbertaId)) },
    { r: 'prof/relatorios', l: 'Relatórios', i: 'chart' },
  ] });
A.MENUS.aluno.splice(0, Infinity,
  { t: 'Minha frequência', items: [
    { r: 'aluno/inicio', l: 'Início', i: 'grid' },
    { r: 'aluno/disciplinas', l: 'Minhas disciplinas', i: 'book' },
    { r: 'aluno/historico', l: 'Histórico de presenças', i: 'history' },
  ] });
A.HOME.admin = 'admin/dashboard';
A.HOME.professor = 'prof/inicio';
A.HOME.aluno = 'aluno/inicio';

// As telas simuladas do protótipo saem; as nossas entram (professor.js, secretaria.js...).
for (const chave of Object.keys(A.views)) if (/^(admin|prof|aluno)\//.test(chave)) delete A.views[chave];
const paraOInicio = () => {
  location.hash = S.user ? '#/' + A.HOME[S.user.perfil] : '#/login';
  return '';
};
A.views.terminal = paraOInicio;
A.views.hub = paraOInicio;
A.views.apresentacao = paraOInicio;

/** Chamado por último (presente-web.js): volta a sessão desta aba e sai das partes simuladas. */
export function iniciar() {
  const sessao = lerSessao();
  if (sessao) S.user = sessao.usuario;
  const rota = A.route().split('/')[0];
  if (!S.user || ['apresentacao', 'hub', 'terminal', 'login', ''].includes(rota)) {
    location.hash = S.user ? '#/' + A.HOME[S.user.perfil] : '#/login';
  }
  A.render();
}
