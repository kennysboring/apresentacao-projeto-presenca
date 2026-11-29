// Telas da secretaria (administrador): Painel, Usuários, Disciplinas,
// Turmas e Relatórios. O Cadastro biométrico fica em biometria.js.
import {
  A, S, ic, esc, toast, avatar, pct, api, carregar, atualizar, esquecer, dadoGuardado, tela, aguardando,
  hora, dataHora, dataCurta, grade, barraFrequencia, pilulaFrequencia, baixarCsv, comBotao, mostrarErro,
  lerFormulario, DIAS, horaCurta,
} from './base.js';
import { barraDaTurma } from './professor.js';
import { cartaoDaGrade } from './relatorios.js';

const GESTAO = 'Administrador / Gestão';
const PERFIL_NOME = { ADMINISTRADOR: 'Administrador', PROFESSOR: 'Professor', ALUNO: 'Aluno' };
const PERFIL_COR = { ADMINISTRADOR: 'just', PROFESSOR: 'ok', ALUNO: 'sync' };

// =====================================================================
// Painel
// =====================================================================
const buscarPainel = () => api('GET', '/admin/painel');

A.views['admin/dashboard'] = () => {
  const c = carregar('adminPainel', buscarPainel);
  if (!c.dados) return tela('admin/dashboard', 'Painel administrativo', 'Administrador', aguardando(c));
  const d = c.dados;
  const t = d.totais;
  const b = d.biometrias;
  const emRisco = d.alunosEmAtencao.filter((a) => a.situacao === 'RISCO');

  const chamadas = d.chamadasAbertas.map((a) => `
    <div class="row" style="padding:10px 0;border-bottom:1px dashed var(--line-2)"><span class="live-badge" style="background:var(--ok-bg);color:var(--ok)"><i></i>${esc(a.sala)}</span>
      <div class="grow"><b style="font-weight:650">${esc(a.turma)} – ${esc(a.disciplina)}</b><div class="muted" style="font-size:13.5px">${esc(a.professor)}, aberta às ${hora(a.abertaEm)}</div></div>
      <div style="width:160px"><div class="progress" style="height:8px"><i style="width:${a.matriculados ? (a.presentes / a.matriculados) * 100 : 0}%;background:var(--ok)"></i></div><div class="muted num" style="font-size:13px;margin-top:4px">${a.presentes} de ${a.matriculados} presentes</div></div></div>`).join('');

  const terminais = d.terminais.map((x) => `
    <div style="border:1px solid var(--line);border-radius:12px;padding:10px 12px;background:${x.online ? '#fff' : 'var(--warn-bg)'}"><div class="row" style="gap:6px;font-weight:700">${ic(x.online ? 'wifi' : 'wifiOff', 'sm')}${esc(x.sala)}</div>
      <div style="font-size:12.5px;color:${x.online ? 'var(--ok)' : 'var(--warn)'};font-weight:600">${x.online ? 'Online' : x.ultimoContatoEm ? 'Offline desde ' + dataHora(x.ultimoContatoEm) : 'Nunca conectou'}</div>
      <div class="muted" style="font-size:12px">${esc(x.identificador)}</div></div>`).join('');

  const corpo = `
    <div class="page-head"><div class="grow"><h2>Olá, ${esc(S.user.nome.split(' ')[0])}</h2><p>Visão geral da frequência da escola em ${new Date().toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long' })}. Atualiza sozinho a cada 10 segundos.</p></div>
      <button class="btn" data-action="goto" data-r="admin/relatorios">${ic('chart')}Ver relatórios</button>
      <button class="btn primary" data-action="pw-novo-usuario">${ic('userPlus')}Novo usuário</button></div>
    <div class="grid g-4">
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('users')}</span>Alunos ativos</div><div class="k-val num">${t.alunosAtivos}</div><div class="k-foot">${b.cadastradas} com digital cadastrada</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('clip')}</span>Professores ativos</div><div class="k-val num">${t.professores}</div><div class="k-foot">responsáveis pelas turmas</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('cap')}</span>Turmas</div><div class="k-val num">${t.turmas}</div><div class="k-foot">${d.chamadasAbertas.length} chamada${d.chamadasAbertas.length === 1 ? '' : 's'} aberta${d.chamadasAbertas.length === 1 ? '' : 's'} agora</div></div>
      <div class="card kpi feature"><div class="k-label"><span class="k-ico">${ic('activity')}</span>Frequência média geral</div><div class="k-val num">${t.frequenciaMedia == null ? '–' : pct(t.frequenciaMedia).replace('%', '')}<small>%</small></div><div class="k-foot">média das turmas, aulas encerradas</div></div>
    </div>
    <div class="grid g-main" style="margin-top:20px">
      <section class="card"><div class="card-h"><div class="grow"><h3>Chamadas abertas agora</h3><div class="sub">Presenças chegando pelos terminais das salas</div></div></div>
        <div class="card-b">${chamadas || A.stateHTML('empty', 'Nenhuma chamada aberta', 'Quando um professor iniciar a chamada, ela aparece aqui com o placar ao vivo.')}</div></section>
      <section class="card"><div class="card-h"><div class="grow"><h3>Terminais das salas</h3><div class="sub">Online = falou com a API nos últimos 30 segundos</div></div></div>
        <div class="card-b"><div class="grid g-2" style="gap:10px">${terminais || '<div class="empty">Nenhum terminal ativo.</div>'}</div></div></section>
    </div>
    <div class="grid g-main" style="margin-top:20px">
      <section class="card"><div class="card-h"><div class="grow"><h3>Evolução semanal da frequência</h3><div class="sub">Presenças ÷ registros de cada semana (segunda a domingo). Linha tracejada: mínimo de 75%</div></div></div>
        <div class="card-b">${graficoSemanal(d.semanas)}</div></section>
      <section class="card"><div class="card-h"><div class="grow"><h3>Biometrias</h3><div class="sub">Situação dos alunos ativos</div></div></div>
        <div class="card-b"><div class="row wrap" style="gap:20px;align-items:center">${A.donut([{ v: b.cadastradas, c: '#2F6BFF', l: 'Cadastradas' }, { v: b.pendentes, c: '#E35BA0', l: 'Pendentes' }, { v: b.semConsentimento, c: '#C53A3A', l: 'Sem consentimento' }], (t.alunosAtivos ? Math.round((b.cadastradas / t.alunosAtivos) * 100) : 0) + '%', 'cadastradas')}
          <div class="stack" style="flex:1;min-width:140px;font-size:14.5px">
            <div class="row"><i style="width:10px;height:10px;border-radius:3px;background:#2F6BFF"></i>Cadastradas<span class="grow"></span><b class="num">${b.cadastradas}</b></div>
            <div class="row"><i style="width:10px;height:10px;border-radius:3px;background:#E35BA0"></i>Pendentes<span class="grow"></span><b class="num">${b.pendentes}</b></div>
            <div class="row"><i style="width:10px;height:10px;border-radius:3px;background:#C53A3A"></i>Sem consentimento<span class="grow"></span><b class="num">${b.semConsentimento}</b></div>
            <button class="btn sm" data-action="goto" data-r="admin/biometria">${ic('finger', 'sm')}Cadastro biométrico</button></div></div></div></section>
    </div>
    <div class="grid g-main" style="margin-top:20px">
      <section class="card"><div class="card-h"><div class="grow"><h3>Frequência por turma</h3><div class="sub">Média dos alunos. Marcas em 75% e 80%</div></div></div>
        <div class="card-b"><div class="bars">${d.turmas.map((x) => barraDaTurma(`${x.turma} – ${x.disciplina}`, x.frequenciaMedia)).join('')}</div></div></section>
      <section class="card"><div class="card-h"><div class="grow"><h3>Alertas de frequência</h3><div class="sub">Alerta abaixo de 80%, risco de reprovação abaixo de 75% (RN08)</div></div></div>
        <div class="card-b">
          <div class="grid g-2" style="gap:12px">
            <div class="alert-card warn" style="display:block"><div class="row" style="gap:10px"><span class="ai">${ic('alert')}</span><span class="num" style="font-size:34px;font-weight:750;line-height:1">${d.alunosEmAtencao.length}</span></div><p style="margin-top:10px"><b style="display:inline">Abaixo de 80%</b><br>aluno × disciplina</p></div>
            <div class="alert-card bad" style="display:block"><div class="row" style="gap:10px"><span class="ai">${ic('alertC')}</span><span class="num" style="font-size:34px;font-weight:750;line-height:1">${emRisco.length}</span></div><p style="margin-top:10px"><b style="display:inline">Abaixo de 75%</b><br>risco de reprovação</p></div>
          </div>
          <div style="margin-top:14px">${d.alunosEmAtencao.slice(0, 5).map((a) => `
            <div class="row" style="padding:9px 0;border-bottom:1px dashed var(--line-2)">${avatar(a.nome, 'sm')}<div class="grow"><b style="font-weight:650">${esc(a.nome)}</b><div class="muted" style="font-size:13.5px">${esc(a.turma)} – ${esc(a.disciplina)}</div></div>${pilulaFrequencia(a.percentual)}<b class="num" style="width:62px;text-align:right">${pct(a.percentual)}</b></div>`).join('')}</div>
          <button class="btn sm ghost" style="margin-top:10px" data-action="pw-rel-aba" data-v="aluno">Ver todos os alunos ${ic('chevR', 'sm')}</button></div></section>
    </div>
    <section class="card" style="margin-top:20px"><div class="card-h"><div class="grow"><h3>Últimas leituras nos terminais</h3><div class="sub">Presenças registradas pela biometria, em todas as salas</div></div></div>
      <div class="card-b"><div class="feed" style="max-height:none">${d.ultimasLeituras.map((x) => `
        <div class="feed-item"><span class="fi pill ${x.offline ? 'sync' : 'ok'}" style="padding:0;height:30px;justify-content:center">${ic(x.offline ? 'refresh' : 'finger', 'sm')}</span><div class="grow"><b style="font-weight:650">${esc(x.aluno)}</b> presente${x.offline ? ' (sincronizado do modo offline)' : ''}<div class="muted" style="font-size:14px">${esc(x.turma)} – ${esc(x.disciplina)} – ${esc(x.sala)}</div></div><span class="ft">${dataHora(x.registradoEm)}</span></div>`).join('') || '<div class="empty">Nenhuma leitura ainda.</div>'}</div></div></section>`;
  return tela('admin/dashboard', 'Painel administrativo', 'Administrador', corpo);
};

/** Colunas da frequência semanal, em SVG (escala de 50% a 100%). */
function graficoSemanal(semanas) {
  const L = 640, H = 180, base = 50, topo = 100;
  const larg = L / semanas.length;
  const y = (v) => H - ((v - base) / (topo - base)) * H;
  const colunas = semanas.map((s, i) => {
    if (s.frequencia == null) return '';
    const v = Math.max(base, s.frequencia);
    const cor = s.frequencia < 75 ? 'var(--bad)' : s.frequencia < 80 ? 'var(--lapis-600)' : 'var(--primaria)';
    return `<rect x="${i * larg + 6}" y="${y(v)}" width="${larg - 12}" height="${H - y(v)}" rx="5" fill="${cor}"><title>Semana de ${dataCurta(s.inicio)}: ${pct(s.frequencia)}</title></rect>`;
  }).join('');
  const rotulos = semanas.map((s, i) => (i % 2 ? '' : `<text x="${i * larg + larg / 2}" y="${H + 16}" text-anchor="middle" font-size="11" fill="var(--muted)">${dataCurta(s.inicio)}</text>`)).join('');
  return `<svg viewBox="0 -8 ${L} ${H + 28}" style="width:100%;height:auto" role="img" aria-label="Frequência por semana">
    ${[60, 80, 100].map((v) => `<line x1="0" x2="${L}" y1="${y(v)}" y2="${y(v)}" stroke="var(--line-2)"/><text x="${L}" y="${y(v) - 3}" text-anchor="end" font-size="10" fill="var(--muted)">${v}%</text>`).join('')}
    <line x1="0" x2="${L}" y1="${y(75)}" y2="${y(75)}" stroke="var(--bad)" stroke-dasharray="5 4"/>${colunas}${rotulos}</svg>`;
}

setInterval(() => {
  if (S.user?.perfil === 'admin' && A.route() === 'admin/dashboard') atualizar('adminPainel', buscarPainel);
}, 10000);

// =====================================================================
// Usuários
// =====================================================================
S.ui.pwUsu = { tab: 'todos', q: '', status: 'todos', page: 1 };
const buscarUsuarios = () => api('GET', '/usuarios');

A.views['admin/usuarios'] = () => {
  const c = carregar('usuarios', buscarUsuarios);
  if (!c.dados) return tela('admin/usuarios', 'Usuários', GESTAO, aguardando(c));
  const u = S.ui.pwUsu;
  const q = u.q.trim().toLowerCase();
  const lista = c.dados.filter((x) => (u.tab === 'todos' || x.perfil === u.tab) && (u.status === 'todos' || x.status === u.status)
    && (!q || x.nome.toLowerCase().includes(q) || x.email.toLowerCase().includes(q) || x.matricula.toLowerCase().includes(q)));
  const porPagina = 10;
  const paginas = Math.max(1, Math.ceil(lista.length / porPagina));
  if (u.page > paginas) u.page = paginas;
  const linhas = lista.slice((u.page - 1) * porPagina, u.page * porPagina);
  const conta = (p) => c.dados.filter((x) => p === 'todos' || x.perfil === p).length;
  const vinculo = (x) => (x.perfil === 'ALUNO' ? (x.turmas.length ? `${x.turmas.length} turma${x.turmas.length > 1 ? 's' : ''}` : 'Sem turma') : x.perfil === 'PROFESSOR' ? 'Professor' : 'Secretaria');
  const bio = (x) => (x.perfil !== 'ALUNO' ? '<span class="muted" title="Não se aplica">—</span>' : x.temBiometria ? `<span class="pill ok">${ic('finger')}Cadastrada</span>` : `<span class="pill warn">${ic('clock')}Pendente</span>`);
  const status = (x) => (x.status === 'ATIVO' ? `<span class="pill ok">${ic('check')}Ativo</span>` : `<span class="pill bad" title="${esc(x.motivoInativacao ?? '')}">${ic('ban')}Inativo</span>`);

  const corpo = `
    <div class="page-head"><div class="grow"><h2>Gestão de usuários</h2><p>Cadastre, edite e inative alunos, professores e administradores. Ninguém é apagado: o histórico fica (RN11).</p></div>
      <button class="btn primary" data-action="pw-novo-usuario">${ic('userPlus')}Novo usuário</button></div>
    <section class="card">
      <div class="toolbar">
        <div class="tabs" role="tablist">${[['todos', 'Todos'], ['ALUNO', 'Alunos'], ['PROFESSOR', 'Professores'], ['ADMINISTRADOR', 'Administradores']].map(([k, l]) => `<button role="tab" aria-selected="${u.tab === k}" class="${u.tab === k ? 'on' : ''}" data-action="ui" data-k="pwUsu.tab" data-v="${k}">${l}<span class="c">${conta(k)}</span></button>`).join('')}</div>
        <div class="search grow" style="min-width:240px">${ic('search')}<input class="input" id="q-pw-usu" data-bind="pwUsu.q" value="${esc(u.q)}" placeholder="Buscar por nome, matrícula ou e-mail"></div>
        <select class="input" style="width:170px" data-bind="pwUsu.status"><option value="todos">Todos os status</option><option value="ATIVO" ${u.status === 'ATIVO' ? 'selected' : ''}>Ativos</option><option value="INATIVO" ${u.status === 'INATIVO' ? 'selected' : ''}>Inativos</option></select>
      </div>
      <div class="table-wrap"><table class="t">
        <thead><tr><th>Usuário</th><th>Matrícula</th><th>Perfil</th><th>Vínculo</th><th>Biometria</th><th>Último acesso</th><th>Status</th><th style="text-align:right">Ações</th></tr></thead>
        <tbody>${linhas.map((x) => `
          <tr class="${x.status === 'INATIVO' ? 'inactive' : ''}">
            <td><div class="cell-user">${avatar(x.nome, 'sm')}<div><b>${esc(x.nome)}</b><small>${esc(x.email)}</small></div></div></td>
            <td class="num">${esc(x.matricula)}</td><td><span class="pill ${PERFIL_COR[x.perfil]}">${PERFIL_NOME[x.perfil]}</span></td><td title="${esc(x.turmas.join('\n'))}">${vinculo(x)}</td>
            <td>${bio(x)}</td><td class="muted" style="font-size:13.5px">${x.ultimoLoginEm ? dataHora(x.ultimoLoginEm) : 'nunca'}</td><td>${status(x)}</td>
            <td><div class="t-actions"><button class="btn sm" data-action="pw-editar-usuario" data-id="${x.id}">${ic('edit', 'sm')}Editar</button>
              <button class="btn sm ghost" data-action="pw-senha" data-id="${x.id}" title="Gerar nova senha provisória" aria-label="Nova senha">${ic('key', 'sm')}</button>
              ${x.status === 'ATIVO'
                ? `<button class="btn sm ghost" style="color:var(--bad)" data-action="pw-inativar" data-id="${x.id}" title="Inativar" aria-label="Inativar">${ic('ban', 'sm')}</button>`
                : `<button class="btn sm ghost" data-action="pw-reativar" data-id="${x.id}" title="Reativar" aria-label="Reativar">${ic('refresh', 'sm')}</button>`}</div></td>
          </tr>`).join('') || `<tr><td colspan="8">${A.stateHTML('empty', 'Nenhum usuário encontrado', 'Revise a busca ou os filtros.')}</td></tr>`}</tbody>
      </table></div>
      <div class="pager"><span>Mostrando ${linhas.length ? (u.page - 1) * porPagina + 1 : 0}–${(u.page - 1) * porPagina + linhas.length} de ${lista.length} usuários</span><span class="grow"></span>
        <button class="btn sm" data-action="ui" data-k="pwUsu.page" data-v="${u.page - 1}" ${u.page <= 1 ? 'disabled' : ''}>${ic('chevL', 'sm')}</button><span>Página ${u.page} de ${paginas}</span>
        <button class="btn sm" data-action="ui" data-k="pwUsu.page" data-v="${u.page + 1}" ${u.page >= paginas ? 'disabled' : ''}>${ic('chevR', 'sm')}</button></div>
    </section>`;
  return tela('admin/usuarios', 'Usuários', GESTAO, corpo);
};

function formularioDeUsuario(x) {
  const novo = !x;
  x = x ?? { nome: '', email: '', matricula: '', perfil: 'ALUNO' };
  A.modal(`${A.modalHead(novo ? 'userPlus' : 'edit', novo ? 'Cadastrar usuário' : 'Editar usuário', novo ? 'Uma senha provisória será gerada para a pessoa.' : esc(x.nome))}
    <form data-form="pw-usuario" data-id="${x.id ?? ''}" novalidate><div class="modal-b"><div class="form-grid">
      <div class="field full"><label for="u-nome">Nome completo</label><input class="input" id="u-nome" name="nome" value="${esc(x.nome)}" placeholder="Ex.: Maria Clara Fernandes"></div>
      <div class="field"><label for="u-email">E-mail</label><input class="input" id="u-email" name="email" type="email" value="${esc(x.email)}" placeholder="nome@ciat.edu.br"></div>
      <div class="field"><label for="u-mat">Matrícula</label><input class="input" id="u-mat" name="matricula" value="${esc(x.matricula)}" placeholder="2026XXXX"></div>
      <div class="field"><label for="u-perfil">Perfil de acesso</label><select class="input" id="u-perfil" name="perfil" ${novo ? '' : 'disabled'}>${Object.entries(PERFIL_NOME).map(([v, l]) => `<option value="${v}" ${x.perfil === v ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
      <div class="full" id="u-err" aria-live="assertive"></div>
      <div class="note full">${ic('lock', 'sm')}<div>${novo ? 'A pessoa troca a senha provisória no primeiro acesso (RN02). Aluno novo: depois, matricule-o em <b>Turmas</b> e cadastre a digital em <b>Cadastro biométrico</b>.' : 'O perfil não muda depois do cadastro. A senha não é exibida: use o botão da chave para gerar uma nova.'}</div></div>
    </div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn primary" type="submit">${ic('check', 'sm')}${novo ? 'Cadastrar usuário' : 'Salvar alterações'}</button></div></form>`, 'wide');
}

const usuario = (id) => dadoGuardado('usuarios')?.find((x) => String(x.id) === String(id));
A.actions['pw-novo-usuario'] = () => formularioDeUsuario(null);
A.actions['pw-editar-usuario'] = (el) => formularioDeUsuario(usuario(el.dataset.id));

A.forms['pw-usuario'] = async (f) => {
  const dados = lerFormulario(f);
  try {
    if (f.dataset.id) {
      await api('PUT', `/usuarios/${f.dataset.id}`, { ...dados, perfil: usuario(f.dataset.id).perfil });
      A.closeModal();
      toast('Usuário atualizado', dados.nome);
    } else {
      const r = await api('POST', '/usuarios', dados);
      mostrarSenha(r.usuario.nome, r.senhaProvisoria, 'Usuário cadastrado');
    }
    esquecer('usuarios', 'adminPainel', 'alunosBio');
    A.render();
  } catch (e) {
    mostrarErro('u-err', e.message);
  }
};

function mostrarSenha(nome, senha, titulo) {
  A.modal(`${A.modalHead('key', titulo, esc(nome), 'ok')}
    <div class="modal-b stack"><p>Entregue esta <b>senha provisória</b> à pessoa. Ela não será mostrada de novo.</p>
      <div style="font-family:var(--f-head);font-size:28px;font-weight:750;letter-spacing:.08em;text-align:center;padding:16px;border-radius:12px;background:var(--lousa-50)">${esc(senha)}</div>
      <div class="note">${ic('info', 'sm')}<div>Login com o e-mail ou a matrícula. A troca no primeiro acesso (RN02) ainda não está neste protótipo.</div></div></div>
    <div class="modal-f"><button class="btn primary" data-action="close-modal">Pronto</button></div>`);
}

A.actions['pw-senha'] = (el) => comBotao(el, async () => {
  const x = usuario(el.dataset.id);
  const r = await api('POST', `/usuarios/${el.dataset.id}/senha`);
  mostrarSenha(x.nome, r.senhaProvisoria, 'Nova senha provisória');
});

A.actions['pw-inativar'] = (el) => {
  const x = usuario(el.dataset.id);
  A.modal(`${A.modalHead('ban', 'Inativar usuário', esc(x.nome), 'bad')}
    <form data-form="pw-inativar" data-id="${x.id}"><div class="modal-b stack">
      <div class="note warn">${ic('alert', 'sm')}<div>O usuário não entra mais no sistema. O histórico fica guardado (RN11).${x.perfil === 'ALUNO' ? ' <b>A digital do aluno é apagada</b> (LGPD) e ele sai das próximas chamadas.' : ''}</div></div>
      <div class="field"><label for="i-m">Motivo</label><input class="input" id="i-m" name="motivo" placeholder="Ex.: transferido para outra escola"></div><div id="i-err"></div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn danger" type="submit">${ic('ban', 'sm')}Inativar</button></div></form>`);
};

A.forms['pw-inativar'] = async (f) => {
  try {
    await api('POST', `/usuarios/${f.dataset.id}/inativar`, { motivo: f.elements.motivo.value });
    A.closeModal();
    toast('Usuário inativado', '', 'warn');
    esquecer('usuarios', 'adminPainel', 'alunosBio');
    A.render();
  } catch (e) {
    mostrarErro('i-err', e.message);
  }
};

A.actions['pw-reativar'] = (el) => comBotao(el, async () => {
  await api('POST', `/usuarios/${el.dataset.id}/reativar`);
  toast('Usuário reativado');
  esquecer('usuarios', 'adminPainel', 'alunosBio');
  A.render();
});

// =====================================================================
// Disciplinas
// =====================================================================
S.ui.pwDisc = { q: '' };
const buscarDisciplinas = () => api('GET', '/disciplinas');

A.views['admin/disciplinas'] = () => {
  const c = carregar('disciplinas', buscarDisciplinas);
  if (!c.dados) return tela('admin/disciplinas', 'Disciplinas', GESTAO, aguardando(c));
  const q = S.ui.pwDisc.q.trim().toLowerCase();
  const lista = c.dados.filter((d) => !q || d.nome.toLowerCase().includes(q) || d.codigo.toLowerCase().includes(q));
  const corpo = `
    <div class="page-head"><div class="grow"><h2>Disciplinas</h2><p>Código, nome e carga horária. Só é possível remover disciplinas sem turmas vinculadas (RF20).</p></div>
      <button class="btn primary" data-action="pw-nova-disc">${ic('plus')}Nova disciplina</button></div>
    <section class="card">
      <div class="toolbar"><div class="search grow" style="max-width:420px">${ic('search')}<input class="input" id="q-pw-disc" data-bind="pwDisc.q" value="${esc(S.ui.pwDisc.q)}" placeholder="Buscar por código ou nome"></div><span class="grow"></span><span class="muted">${lista.length} disciplinas</span></div>
      <div class="table-wrap"><table class="t"><thead><tr><th>Código</th><th>Disciplina</th><th>Carga horária</th><th>Turmas vinculadas</th><th style="text-align:right">Ações</th></tr></thead>
      <tbody>${lista.map((d) => `<tr><td><span class="tag num">${esc(d.codigo)}</span></td><td><b style="font-weight:650">${esc(d.nome)}</b></td><td class="num">${d.cargaHoraria} h</td>
        <td>${d.turmas ? `<span class="pill sync">${ic('cap')}${d.turmas} turma${d.turmas > 1 ? 's' : ''}</span>` : '<span class="pill pend">Nenhuma</span>'}</td>
        <td><div class="t-actions"><button class="btn sm" data-action="pw-editar-disc" data-id="${d.id}">${ic('edit', 'sm')}Editar</button>
          <button class="btn sm ghost" style="color:var(--bad)" data-action="pw-remover-disc" data-id="${d.id}" ${d.turmas ? 'disabled title="Possui turmas vinculadas"' : ''}>${ic('trash', 'sm')}Remover</button></div></td></tr>`).join('')}</tbody></table></div>
    </section>`;
  return tela('admin/disciplinas', 'Disciplinas', GESTAO, corpo);
};

function formularioDeDisciplina(d) {
  const nova = !d;
  d = d ?? { codigo: '', nome: '', cargaHoraria: 80 };
  A.modal(`${A.modalHead('book', nova ? 'Nova disciplina' : 'Editar disciplina', nova ? 'Informe código, nome e carga horária.' : esc(d.nome))}
    <form data-form="pw-disciplina" data-id="${d.id ?? ''}" novalidate><div class="modal-b"><div class="form-grid">
      <div class="field"><label for="d-cod">Código</label><input class="input" id="d-cod" name="codigo" value="${esc(d.codigo)}" placeholder="Ex.: QUI301"></div>
      <div class="field"><label for="d-ch">Carga horária (horas)</label><input class="input" id="d-ch" name="cargaHoraria" type="number" min="1" value="${d.cargaHoraria}"></div>
      <div class="field full"><label for="d-nome">Nome da disciplina</label><input class="input" id="d-nome" name="nome" value="${esc(d.nome)}" placeholder="Ex.: Química Orgânica"></div>
      <div class="full" id="d-err"></div></div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn primary" type="submit">${ic('check', 'sm')}${nova ? 'Cadastrar disciplina' : 'Salvar alterações'}</button></div></form>`);
}

const disciplina = (id) => dadoGuardado('disciplinas')?.find((x) => String(x.id) === String(id));
A.actions['pw-nova-disc'] = () => formularioDeDisciplina(null);
A.actions['pw-editar-disc'] = (el) => formularioDeDisciplina(disciplina(el.dataset.id));

A.forms['pw-disciplina'] = async (f) => {
  const dados = { ...lerFormulario(f), cargaHoraria: Number(f.elements.cargaHoraria.value) };
  try {
    if (f.dataset.id) await api('PUT', `/disciplinas/${f.dataset.id}`, dados);
    else await api('POST', '/disciplinas', dados);
    A.closeModal();
    toast(f.dataset.id ? 'Disciplina atualizada' : 'Disciplina cadastrada', dados.nome);
    esquecer('disciplinas', 'opcoes');
    A.render();
  } catch (e) {
    mostrarErro('d-err', e.message);
  }
};

A.actions['pw-remover-disc'] = (el) => {
  const d = disciplina(el.dataset.id);
  A.modal(`${A.modalHead('trash', 'Remover disciplina?', esc(d.nome), 'bad')}
    <div class="modal-b"><p>A disciplina sai do cadastro. Isso só é possível porque nenhuma turma a usa.</p></div>
    <div class="modal-f"><button class="btn" data-action="close-modal">Cancelar</button><button class="btn danger" data-action="pw-remover-disc-sim" data-id="${d.id}">${ic('trash', 'sm')}Remover</button></div>`);
};

A.actions['pw-remover-disc-sim'] = (el) => comBotao(el, async () => {
  await api('DELETE', `/disciplinas/${el.dataset.id}`);
  A.closeModal();
  toast('Disciplina removida');
  esquecer('disciplinas', 'opcoes');
  A.render();
});

// =====================================================================
// Turmas
// =====================================================================
S.ui.pwTur = { q: '' };
const buscarTurmas = () => api('GET', '/turmas');
const buscarOpcoes = () => api('GET', '/opcoes');

A.views['admin/turmas'] = () => {
  const c = carregar('turmasAdm', buscarTurmas);
  carregar('opcoes', buscarOpcoes);
  if (!c.dados) return tela('admin/turmas', 'Turmas', GESTAO, aguardando(c));
  const q = S.ui.pwTur.q.trim().toLowerCase();
  const lista = c.dados.filter((t) => !q || [t.nome, t.codigo, t.disciplina.nome, t.professor.nome, t.sala.nome].some((s) => s.toLowerCase().includes(q)));
  const corpo = `
    <div class="page-head"><div class="grow"><h2>Turmas</h2><p>Cada turma liga uma disciplina, um professor, a sala (onde fica o terminal), a grade de horários e os alunos matriculados.</p></div>
      <button class="btn primary" data-action="pw-nova-turma">${ic('plus')}Nova turma</button></div>
    <section class="card">
      <div class="toolbar"><div class="search grow" style="min-width:240px">${ic('search')}<input class="input" id="q-pw-tur" data-bind="pwTur.q" value="${esc(S.ui.pwTur.q)}" placeholder="Buscar turma, código, disciplina, professor ou sala"></div><span class="grow"></span><span class="muted">${lista.length} turmas</span></div>
      <div class="table-wrap"><table class="t"><thead><tr><th>Turma</th><th>Disciplina</th><th>Professor</th><th>Sala</th><th>Horários</th><th>Alunos</th><th>Frequência</th><th style="text-align:right">Ações</th></tr></thead>
      <tbody>${lista.map((t) => `<tr><td style="min-width:150px"><b style="font-weight:650">${esc(t.nome)}</b><div class="muted num" style="font-size:13px;white-space:nowrap">${esc(t.codigo)}</div></td><td>${esc(t.disciplina.nome)}</td>
        <td><div class="cell-user" style="min-width:0">${avatar(t.professor.nome, 'sm')}<span>${esc(t.professor.nome)}</span></div></td><td><span class="tag">${ic('door')}${esc(t.sala.nome)}</span>${t.aulaAbertaId ? ' <span class="pill ok" style="margin-left:4px">Chamada aberta</span>' : ''}</td>
        <td style="font-size:13.5px;min-width:160px;max-width:220px;white-space:normal">${esc(grade(t.horarios)) || '<span class="muted">sem horário</span>'}</td><td class="num"><b>${t.alunos}</b></td><td>${barraFrequencia(t.frequenciaMedia)}</td>
        <td><div class="t-actions"><button class="btn sm" data-action="pw-turma-alunos" data-id="${t.id}">${ic('users', 'sm')}Alunos</button><button class="btn sm ghost" data-action="pw-editar-turma" data-id="${t.id}" aria-label="Editar">${ic('edit', 'sm')}</button><button class="btn sm ghost" data-action="goto" data-r="admin/relatorios/${t.id}" title="Grade de frequência" aria-label="Relatório">${ic('chart', 'sm')}</button></div></td></tr>`).join('') || `<tr><td colspan="8">${A.stateHTML('empty', 'Nenhuma turma encontrada', 'Revise a busca.')}</td></tr>`}</tbody></table></div>
    </section>`;
  return tela('admin/turmas', 'Turmas', GESTAO, corpo);
};

const linhaDeHorario = (h = { diaSemana: 1, horaInicio: '07:30', horaFim: '08:20' }) => `<div class="row pw-hor" style="gap:8px;margin-bottom:8px">
  <select class="input" name="dia" style="width:150px">${DIAS.slice(1).map((d, i) => `<option value="${i + 1}" ${h.diaSemana === i + 1 ? 'selected' : ''}>${d}</option>`).join('')}</select>
  <input class="input" name="ini" type="time" value="${horaCurta(h.horaInicio)}" style="width:130px"><span class="muted">até</span><input class="input" name="fim" type="time" value="${horaCurta(h.horaFim)}" style="width:130px">
  <button type="button" class="btn sm ghost" data-action="pw-hor-rem" aria-label="Remover horário">${ic('trash', 'sm')}</button></div>`;

async function formularioDeTurma(t) {
  const o = dadoGuardado('opcoes') ?? (await buscarOpcoes());
  const nova = !t;
  const sel = (nome, itens, atual) => `<select class="input" id="t-${nome}" name="${nome}">${itens.map((i) => `<option value="${i.id}" ${atual === i.id ? 'selected' : ''}>${esc(i.nome)}</option>`).join('')}</select>`;
  A.modal(`${A.modalHead('cap', nova ? 'Nova turma' : 'Editar turma', nova ? 'Depois de criar, use "Alunos" para matricular.' : esc(`${t.nome} – ${t.disciplina.nome}`))}
    <form data-form="pw-turma" data-id="${t?.id ?? ''}" novalidate><div class="modal-b"><div class="form-grid">
      <div class="field"><label for="t-cod">Código</label><input class="input" id="t-cod" name="codigo" value="${esc(t?.codigo ?? '')}" placeholder="Ex.: EM2A-HIS201-26"></div>
      <div class="field"><label for="t-nome">Nome (classe)</label><input class="input" id="t-nome" name="nome" value="${esc(t?.nome ?? '')}" placeholder="Ex.: 2º Ano A"></div>
      <div class="field"><label for="t-disciplinaId">Disciplina</label>${sel('disciplinaId', o.disciplinas, t?.disciplina.id)}</div>
      <div class="field"><label for="t-professorId">Professor responsável</label>${sel('professorId', o.professores, t?.professor.id)}</div>
      <div class="field"><label for="t-salaId">Sala (terminal)</label>${sel('salaId', o.salas, t?.sala.id)}</div>
      <div class="field full"><label>Horários da semana</label><div id="t-hor">${(t?.horarios?.length ? t.horarios : [undefined]).map((h) => linhaDeHorario(h)).join('')}</div>
        <button type="button" class="btn sm" data-action="pw-hor-add">${ic('plus', 'sm')}Mais um horário</button></div>
      <div class="full" id="t-err"></div>
      <div class="note full">${ic('info', 'sm')}<div>A chamada pode ser aberta até 15 minutos antes do horário. Fora dele, a aula dura 50 minutos a partir da abertura.</div></div>
    </div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn primary" type="submit">${ic('check', 'sm')}${nova ? 'Criar turma' : 'Salvar alterações'}</button></div></form>`, 'wide');
}

const turma = (id) => dadoGuardado('turmasAdm')?.find((x) => String(x.id) === String(id));
A.actions['pw-nova-turma'] = () => formularioDeTurma(null);
A.actions['pw-editar-turma'] = (el) => formularioDeTurma(turma(el.dataset.id));
A.actions['pw-hor-add'] = () => document.getElementById('t-hor').insertAdjacentHTML('beforeend', linhaDeHorario());
A.actions['pw-hor-rem'] = (el) => el.closest('.pw-hor').remove();

A.forms['pw-turma'] = async (f) => {
  const e = f.elements;
  const dados = {
    codigo: e.codigo.value, nome: e.nome.value,
    disciplinaId: Number(e.disciplinaId.value), professorId: Number(e.professorId.value), salaId: Number(e.salaId.value),
    horarios: [...f.querySelectorAll('.pw-hor')].map((l) => ({
      diaSemana: Number(l.querySelector('[name=dia]').value), horaInicio: l.querySelector('[name=ini]').value, horaFim: l.querySelector('[name=fim]').value,
    })),
  };
  try {
    if (f.dataset.id) await api('PUT', `/turmas/${f.dataset.id}`, dados);
    else await api('POST', '/turmas', dados);
    A.closeModal();
    toast(f.dataset.id ? 'Turma atualizada' : 'Turma criada', `${dados.nome} – ${dados.codigo}`);
    esquecer('turmasAdm', 'disciplinas', 'adminPainel', 'relTurmas');
    A.render();
  } catch (err) {
    mostrarErro('t-err', err.message);
  }
};

// Alunos da turma (matricular e remover), em duas listas
S.ui.pwMat = { q: '' };
async function alunosDaTurma(turmaId) {
  const t = turma(turmaId) ?? (await buscarTurmas()).find((x) => String(x.id) === String(turmaId));
  const [matriculados, todos] = await Promise.all([api('GET', `/turmas/${turmaId}/alunos`), dadoGuardado('usuarios') ?? api('GET', '/usuarios')]);
  const dentro = new Set(matriculados.map((a) => a.id));
  const q = S.ui.pwMat.q.trim().toLowerCase();
  const fora = todos.filter((u) => u.perfil === 'ALUNO' && u.status === 'ATIVO' && !dentro.has(u.id) && (!q || u.nome.toLowerCase().includes(q) || u.matricula.includes(q)));
  const item = (a, extra) => `<label class="row" style="gap:10px;padding:8px 6px;border-bottom:1px dashed var(--line-2)"><input type="checkbox" value="${a.id}">${avatar(a.nome, 'sm')}<div class="grow"><b style="font-weight:600">${esc(a.nome)}</b><div class="muted" style="font-size:13px">Matrícula ${esc(a.matricula)}</div></div>${extra}</label>`;
  A.modal(`${A.modalHead('users', 'Alunos da turma', esc(`${t.nome} – ${t.disciplina.nome}`))}
    <div class="modal-b"><div class="grid g-2" style="gap:16px">
      <div><h4 style="margin-bottom:8px">Matriculados (${matriculados.length})</h4><div id="m-in" style="max-height:360px;overflow:auto">${matriculados.map((a) => item(a, pilulaFrequencia(a.frequencia))).join('') || '<div class="empty">Nenhum aluno.</div>'}</div>
        <button class="btn sm" style="margin-top:10px;color:var(--bad)" data-action="pw-mat-remover" data-id="${turmaId}">${ic('x', 'sm')}Remover marcados</button></div>
      <div><h4 style="margin-bottom:8px">Disponíveis</h4><div class="search" style="margin-bottom:8px">${ic('search')}<input class="input" id="m-q" data-action-input="pw-mat-busca" data-id="${turmaId}" value="${esc(S.ui.pwMat.q)}" placeholder="Nome ou matrícula"></div>
        <div id="m-out" style="max-height:310px;overflow:auto">${fora.map((a) => item(a, '')).join('') || '<div class="empty">Nenhum aluno disponível.</div>'}</div>
        <button class="btn sm primary" style="margin-top:10px" data-action="pw-mat-incluir" data-id="${turmaId}">${ic('plus', 'sm')}Matricular marcados</button></div>
    </div><div class="note" style="margin-top:14px">${ic('info', 'sm')}<div>Remover não apaga nada: as presenças antigas do aluno nesta turma continuam no histórico.</div></div></div>
    <div class="modal-f"><button class="btn primary" data-action="close-modal">Pronto</button></div>`, 'wide');
}

A.actions['pw-turma-alunos'] = (el) => {
  S.ui.pwMat.q = '';
  alunosDaTurma(el.dataset.id).catch((e) => toast('Não foi possível abrir', e.message, 'bad'));
};
A.actions['pw-mat-busca'] = (el) => {
  S.ui.pwMat.q = el.value;
  alunosDaTurma(el.dataset.id).then(() => {
    const i = document.getElementById('m-q');
    i.focus();
    i.setSelectionRange(i.value.length, i.value.length);
  });
};
const marcados = (id) => [...document.querySelectorAll(`#${id} input:checked`)].map((i) => Number(i.value));
A.actions['pw-mat-incluir'] = (el) => comBotao(el, async () => {
  const ids = marcados('m-out');
  if (!ids.length) return toast('Marque ao menos um aluno', '', 'warn');
  await api('POST', `/turmas/${el.dataset.id}/alunos`, { alunoIds: ids });
  toast(`${ids.length} aluno${ids.length > 1 ? 's matriculados' : ' matriculado'}`);
  atualizar('turmasAdm', buscarTurmas);
  esquecer('usuarios', 'adminPainel', 'relTurmas', 'relAlunos');
  await alunosDaTurma(el.dataset.id);
  A.render();
});
A.actions['pw-mat-remover'] = (el) => comBotao(el, async () => {
  const ids = marcados('m-in');
  if (!ids.length) return toast('Marque ao menos um aluno', '', 'warn');
  for (const id of ids) await api('DELETE', `/turmas/${el.dataset.id}/alunos/${id}`);
  toast(`${ids.length} aluno${ids.length > 1 ? 's removidos' : ' removido'}`, 'O histórico de presença é preservado');
  atualizar('turmasAdm', buscarTurmas);
  esquecer('usuarios', 'adminPainel', 'relTurmas', 'relAlunos');
  await alunosDaTurma(el.dataset.id);
  A.render();
});

// =====================================================================
// Relatórios
// =====================================================================
S.ui.pwRel = { aba: 'turma', q: '', turma: 'todas', situacao: 'todas' };

A.actions['pw-rel-aba'] = (el) => {
  S.ui.pwRel.aba = el.dataset.v;
  A.go('admin/relatorios');
};

A.views['admin/relatorios'] = (arg) => {
  const r = S.ui.pwRel;
  if (arg) r.aba = 'grade';
  const turmas = carregar('relTurmas', () => api('GET', '/relatorios/turmas'));
  const abas = `<div class="tabs" role="tablist">${[['turma', 'Por turma'], ['aluno', 'Por aluno'], ['grade', 'Grade da turma']].map(([k, l]) => `<button role="tab" class="${r.aba === k ? 'on' : ''}" aria-selected="${r.aba === k}" data-action="pw-rel-aba" data-v="${k}">${l}</button>`).join('')}</div>`;
  const cabeca = `<div class="page-head"><div class="grow"><h2>Relatórios de frequência</h2><p>Só aulas com a chamada encerrada. Frequência = (presenças + faltas abonadas) ÷ aulas. Alerta abaixo de 80%, risco abaixo de 75%.</p></div></div>`;
  if (!turmas.dados) return tela('admin/relatorios', 'Relatórios', 'Administrador / Acompanhamento', cabeca + aguardando(turmas));

  let conteudo;
  if (r.aba === 'grade') {
    const ids = turmas.dados.map((t) => String(t.turmaId));
    const turmaId = arg && ids.includes(arg) ? arg : ids[0];
    conteudo = `<section class="card" style="margin-bottom:16px"><div class="toolbar">${abas}</div></section>` +
      cartaoDaGrade(turmaId, turmas.dados.map((t) => ({ id: t.turmaId, nome: `${t.turma} – ${t.disciplina}` })), 'admin/relatorios');
  } else if (r.aba === 'turma') {
    conteudo = `<section class="card"><div class="toolbar">${abas}<span class="grow"></span><button class="btn" data-action="pw-rel-csv">${ic('sheet')}Exportar planilha</button></div>
      <div class="table-wrap"><table class="t"><thead><tr><th>Turma</th><th>Professor</th><th>Sala</th><th>Alunos</th><th>Aulas dadas</th><th>Frequência média</th><th>Em alerta</th><th>Em risco</th><th></th></tr></thead>
      <tbody>${turmas.dados.map((t) => `<tr><td><b style="font-weight:650">${esc(t.turma)}</b><div class="muted" style="font-size:13px">${esc(t.disciplina)} – ${esc(t.codigo)}</div></td><td>${esc(t.professor)}</td><td>${esc(t.sala)}</td>
        <td class="num">${t.alunos}</td><td class="num">${t.aulasDadas}</td><td>${barraFrequencia(t.frequenciaMedia)}</td>
        <td class="num">${t.emAlerta ? `<span class="pill warn">${t.emAlerta}</span>` : '0'}</td><td class="num">${t.emRisco ? `<span class="pill bad">${t.emRisco}</span>` : '0'}</td>
        <td><button class="btn sm ghost" data-action="goto" data-r="admin/relatorios/${t.turmaId}">${ic('chart', 'sm')}Grade</button></td></tr>`).join('')}</tbody></table></div></section>`;
  } else {
    const alunos = carregar('relAlunos', () => api('GET', '/relatorios/alunos'));
    if (!alunos.dados) {
      conteudo = aguardando(alunos);
    } else {
      const q = r.q.trim().toLowerCase();
      const lista = alunos.dados.filter((a) => (r.turma === 'todas' || String(a.turmaId) === r.turma) && (r.situacao === 'todas' || a.situacao === r.situacao) && (!q || a.nome.toLowerCase().includes(q) || a.matricula.includes(q)));
      conteudo = `<section class="card"><div class="toolbar">${abas}
          <div class="search grow" style="min-width:200px">${ic('search')}<input class="input" id="q-pw-rel" data-bind="pwRel.q" value="${esc(r.q)}" placeholder="Aluno ou matrícula"></div>
          <select class="input" style="width:230px" data-bind="pwRel.turma"><option value="todas">Todas as turmas</option>${turmas.dados.map((t) => `<option value="${t.turmaId}" ${r.turma === String(t.turmaId) ? 'selected' : ''}>${esc(t.turma)} – ${esc(t.disciplina)}</option>`).join('')}</select>
          <select class="input" style="width:170px" data-bind="pwRel.situacao"><option value="todas">Todas as situações</option><option value="RISCO" ${r.situacao === 'RISCO' ? 'selected' : ''}>Risco (&lt; 75%)</option><option value="ALERTA" ${r.situacao === 'ALERTA' ? 'selected' : ''}>Alerta (&lt; 80%)</option><option value="REGULAR" ${r.situacao === 'REGULAR' ? 'selected' : ''}>Regular</option></select>
          <button class="btn" data-action="pw-rel-csv">${ic('sheet')}Exportar</button></div>
        <div class="table-wrap"><table class="t"><thead><tr><th>Aluno</th><th>Turma</th><th>Aulas</th><th>Presenças</th><th>Faltas</th><th>Justificadas</th><th>Frequência</th><th>Situação</th></tr></thead>
        <tbody>${lista.map((a) => `<tr><td><div class="cell-user">${avatar(a.nome, 'sm')}<div><b>${esc(a.nome)}</b><small>${esc(a.matricula)}</small></div></div></td><td>${esc(a.turma)} – ${esc(a.disciplina)}</td>
          <td class="num">${a.aulas}</td><td class="num">${a.presencas}</td><td class="num">${a.faltas}</td><td class="num">${a.faltasJustificadas}</td><td>${barraFrequencia(a.percentual)}</td><td>${pilulaFrequencia(a.percentual)}</td></tr>`).join('') || `<tr><td colspan="8">${A.stateHTML('empty', 'Nenhum aluno encontrado', 'Revise os filtros.')}</td></tr>`}</tbody></table></div>
        <div class="pager"><span>${lista.length} linha${lista.length === 1 ? '' : 's'} (aluno × disciplina), da menor frequência para a maior</span></div></section>`;
    }
  }
  return tela('admin/relatorios', 'Relatórios', 'Administrador / Acompanhamento', cabeca + conteudo);
};

A.actions['pw-rel-csv'] = () => {
  if (S.ui.pwRel.aba === 'turma') {
    const t = dadoGuardado('relTurmas') ?? [];
    baixarCsv('frequencia-por-turma', [['Turma', 'Disciplina', 'Código', 'Professor', 'Sala', 'Alunos', 'Aulas dadas', 'Frequência média (%)', 'Em alerta', 'Em risco']]
      .concat(t.map((x) => [x.turma, x.disciplina, x.codigo, x.professor, x.sala, x.alunos, x.aulasDadas, x.frequenciaMedia ?? '', x.emAlerta, x.emRisco])));
  } else {
    const a = dadoGuardado('relAlunos') ?? [];
    baixarCsv('frequencia-por-aluno', [['Aluno', 'Matrícula', 'Turma', 'Disciplina', 'Aulas', 'Presenças', 'Faltas', 'Justificadas', 'Frequência (%)', 'Situação']]
      .concat(a.map((x) => [x.nome, x.matricula, x.turma, x.disciplina, x.aulas, x.presencas, x.faltas, x.faltasJustificadas, x.percentual, x.situacao])));
  }
};
