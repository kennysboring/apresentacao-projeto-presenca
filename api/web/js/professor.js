// Telas do professor: Início, Minhas turmas, Painel de chamada e Relatórios.
import {
  A, S, ic, esc, toast, avatar, pct, ring, api, carregar, atualizar, dadoGuardado, tela, aguardando,
  hora, horaCurta, dataBr, grade, barraFrequencia, pilulaFrequencia, comBotao, DIAS,
} from './base.js';
import { botoesDeAlteracao } from './acoes-presenca.js';
import { cartaoDaGrade } from './relatorios.js';

const TRILHA = 'Professor / Aulas';
const buscarTurmas = () => api('GET', '/professor/turmas');
const turmas = () => carregar('turmas', buscarTurmas);

/** Dia da semana de hoje no formato da grade (1 = segunda ... 7 = domingo). */
const hojeIso = () => (new Date().getDay() === 0 ? 7 : new Date().getDay());
const minutos = (hhmm) => Number(hhmm.slice(0, 2)) * 60 + Number(hhmm.slice(3, 5));

// =====================================================================
// Início
// =====================================================================
A.views['prof/inicio'] = () => {
  const t = turmas();
  const alunos = carregar('relAlunos', () => api('GET', '/relatorios/alunos'));
  if (!t.dados || !alunos.dados) return tela('prof/inicio', 'Início', 'Professor', aguardando(t.erro ? t : alunos));
  const ts = t.dados;
  const atencao = alunos.dados.filter((a) => a.situacao !== 'REGULAR');
  const comFreq = ts.filter((x) => x.frequenciaMedia != null);
  const media = comFreq.length ? comFreq.reduce((s, x) => s + x.frequenciaMedia, 0) / comFreq.length : null;
  const disciplinas = [...new Set(ts.map((x) => x.disciplina))];
  const totalAlunos = ts.reduce((s, x) => s + x.alunos, 0);

  // Aulas de hoje, pela grade das turmas
  const agora = new Date().getHours() * 60 + new Date().getMinutes();
  const hoje = ts.flatMap((x) => x.horarios.filter((h) => h.diaSemana === hojeIso()).map((h) => ({ t: x, h })))
    .sort((a, b) => a.h.horaInicio.localeCompare(b.h.horaInicio));
  const estado = ({ h }) => (agora >= minutos(h.horaFim) ? 'past' : agora >= minutos(h.horaInicio) - 15 ? 'now' : 'next');
  const agenda = hoje.map((g) => {
    const st = estado(g);
    const direita = g.t.aulaAbertaId
      ? `<button class="btn sm primary" data-action="goto" data-r="prof/chamada/${g.t.aulaAbertaId}">${ic('clip', 'sm')}Chamada aberta</button>`
      : st === 'now' ? `<button class="btn sm accent" data-action="pw-iniciar" data-id="${g.t.id}">${ic('play', 'sm')}Iniciar chamada</button>`
      : st === 'past' ? `<span class="pill pend">${ic('check')}Horário encerrado</span>`
      : `<span class="pill sync">${ic('clock')}Próxima aula</span>`;
    return `<div class="ag-item ${st}"><div class="ag-t">${horaCurta(g.h.horaInicio)}<small>até ${horaCurta(g.h.horaFim)}</small></div><div><b style="font-size:16.5px">${esc(g.t.nome)} – ${esc(g.t.disciplina)}</b><div class="muted" style="font-size:14px">${esc(g.t.sala)} – ${g.t.alunos} alunos${st === 'now' ? ' – <b style="color:var(--warn)">em andamento</b>' : ''}</div></div>${direita}</div>`;
  }).join('');

  const corpo = `
    <div class="page-head"><div class="grow"><h2>Olá, ${esc(S.user.nome.split(' ')[0])}</h2><p>${DIAS[hojeIso()]}, ${new Date().toLocaleDateString('pt-BR', { day: 'numeric', month: 'long' })}. Você tem ${hoje.length} aula${hoje.length === 1 ? '' : 's'} hoje.</p></div>
      <button class="btn" data-action="goto" data-r="prof/relatorios">${ic('chart')}Relatórios</button></div>
    <div class="grid g-4">
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('cap')}</span>Minhas turmas</div><div class="k-val num">${ts.length}</div><div class="k-foot">${totalAlunos} matrículas no total</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('book')}</span>Disciplina${disciplinas.length === 1 ? '' : 's'}</div><div class="k-val" style="font-size:22px;margin-top:16px">${esc(disciplinas.join(', '))}</div><div class="k-foot">ano letivo 2026</div></div>
      <div class="card kpi feature"><div class="k-label"><span class="k-ico">${ic('activity')}</span>Frequência média</div><div class="k-val num">${media == null ? '–' : pct(media).replace('%', '')}<small>%</small></div><div class="k-foot">nas suas turmas, aulas encerradas</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico" style="background:var(--warn-bg);color:var(--warn)">${ic('alert')}</span>Alunos em atenção</div><div class="k-val num">${atencao.length}</div><div class="k-foot">${atencao.filter((a) => a.situacao === 'RISCO').length} abaixo de 75%</div></div>
    </div>
    <div class="grid g-main" style="margin-top:20px">
      <section class="card"><div class="card-h"><div class="grow"><h3>Aulas de hoje</h3><div class="sub">Pela grade de horários das suas turmas</div></div></div>
        <div class="card-b">${agenda ? `<div class="agenda">${agenda}</div>` : A.stateHTML('empty', 'Nenhuma aula hoje', 'Sua grade não tem aulas neste dia da semana.')}</div></section>
      <section class="card"><div class="card-h"><div class="grow"><h3>Frequência por turma</h3><div class="sub">Média dos alunos nas aulas encerradas. Marcas em 75% e 80%</div></div></div>
        <div class="card-b"><div class="bars">${ts.map((x) => barraDaTurma(`${x.nome} – ${x.disciplina}`, x.frequenciaMedia)).join('')}</div></div></section>
    </div>
    <section class="card" style="margin-top:20px"><div class="card-h"><div class="grow"><h3>Alunos com frequência em atenção</h3><div class="sub">Somente alunos das suas turmas (RNF05). Alerta abaixo de 80%, risco abaixo de 75%</div></div></div>
      <div class="table-wrap" style="margin-top:12px"><table class="t"><thead><tr><th>Aluno</th><th>Turma</th><th>Faltas</th><th>Frequência</th><th>Situação</th></tr></thead><tbody>
      ${atencao.slice(0, 8).map((a) => `<tr><td><div class="cell-user">${avatar(a.nome, 'sm')}<b>${esc(a.nome)}</b></div></td><td>${esc(a.turma)} – ${esc(a.disciplina)}</td><td class="num">${a.faltas} de ${a.aulas}</td><td>${barraFrequencia(a.percentual, 200)}</td><td>${pilulaFrequencia(a.percentual)}</td></tr>`).join('') || `<tr><td colspan="5">${A.stateHTML('success', 'Nenhum aluno em atenção', 'Todos estão com frequência acima de 80%.')}</td></tr>`}
      </tbody></table></div></section>`;
  return tela('prof/inicio', 'Início', 'Professor', corpo);
};

/** Uma barra horizontal de frequência (desenho dela: escala de 60% a 100%). */
export function barraDaTurma(nome, f) {
  if (f == null) return `<div class="bar-row"><span class="b-name">${esc(nome)}</span><div class="bar-track"></div><span class="b-val muted">sem aulas</span></div>`;
  const largura = Math.max(0, Math.min(100, ((f - 60) / 40) * 100));
  return `<div class="bar-row"><span class="b-name">${esc(nome)}</span><div class="bar-track" title="${pct(f)}"><span class="mark" style="left:37.5%"></span><span class="mark" style="left:50%"></span><div class="bar-fill ${f < 80 ? 'warn' : ''}" style="width:${largura}%"></div></div><span class="b-val">${pct(f)}</span></div>`;
}

// =====================================================================
// Minhas turmas
// =====================================================================
A.views['prof/turmas'] = () => {
  const c = turmas();
  if (!c.dados) return tela('prof/turmas', 'Minhas turmas', TRILHA, aguardando(c));
  const cartoes = c.dados.map((t) => `
    <section class="card"><div class="card-b stack">
      <div class="row">${t.frequenciaMedia == null ? `<span style="width:72px;height:72px;border-radius:50%;background:var(--lousa-50);color:var(--muted);display:grid;place-items:center;font-size:12px">sem aulas</span>` : ring(t.frequenciaMedia, 72, 8)}
        <div class="grow"><h3 style="font-size:18px">${esc(t.nome)}</h3><div class="muted" style="font-size:14px">${esc(t.disciplina)} – ${esc(t.sala)} – ${t.alunos} alunos</div>
          <div class="muted" style="font-size:13.5px;margin-top:2px">${ic('clock', 'sm')} ${esc(grade(t.horarios))}</div></div>
        ${t.aulaAbertaId ? `<span class="live-badge" style="background:var(--ok-bg);color:var(--ok)"><i></i>Chamada aberta</span>` : ''}</div>
      ${t.alunosEmAlerta ? `<div class="note warn" style="margin:0">${ic('alert', 'sm')}<div>${t.alunosEmAlerta} aluno${t.alunosEmAlerta === 1 ? '' : 's'} com frequência abaixo de 80%.</div></div>` : ''}
      <div class="row">${t.aulaAbertaId
        ? `<button class="btn primary" data-action="goto" data-r="prof/chamada/${t.aulaAbertaId}">${ic('clip', 'sm')}Abrir painel da chamada</button>`
        : `<button class="btn accent" data-action="pw-iniciar" data-id="${t.id}">${ic('play', 'sm')}Iniciar chamada</button>`}
        <button class="btn ghost" data-action="goto" data-r="prof/relatorios/${t.id}">${ic('chart', 'sm')}Relatório</button></div>
    </div></section>`).join('');
  const corpo = `<div class="page-head"><div class="grow"><h2>Minhas turmas</h2><p>Ao iniciar a chamada, o terminal biométrico da sala passa a aceitar as digitais na hora.</p></div></div>
    <div class="grid g-2">${cartoes || '<div class="empty">Nenhuma turma.</div>'}</div>`;
  return tela('prof/turmas', 'Minhas turmas', TRILHA, corpo);
};

A.actions['pw-iniciar'] = (el) => comBotao(el, async () => {
  const aula = await api('POST', '/aulas', { turmaId: Number(el.dataset.id) });
  toast('Chamada iniciada', `${aula.turma.nome} – o terminal da sala já aceita as digitais`);
  atualizar('turmas', buscarTurmas);
  A.go('prof/chamada/' + aula.aulaId);
}, 'Não foi possível iniciar a chamada');

// =====================================================================
// Painel de chamada (ao vivo)
// =====================================================================
const presentesVistos = new Map(); // aulaId -> alunos já vistos como presentes (para o aviso "fulano presente")
const chaveDoPainel = (aulaId) => 'painel:' + aulaId;
const buscarPainel = (aulaId) => () => api('GET', `/aulas/${aulaId}/presencas`);

A.views['prof/chamada'] = (arg) => {
  const titulo = 'Painel de chamada';
  if (!arg) {
    const c = turmas();
    const aberta = c.dados?.find((t) => t.aulaAbertaId)?.aulaAbertaId;
    if (aberta) {
      setTimeout(() => A.go('prof/chamada/' + aberta));
      return tela('prof/chamada', titulo, TRILHA, aguardando({}));
    }
    if (!c.dados) return tela('prof/chamada', titulo, TRILHA, aguardando(c));
    return tela('prof/chamada', titulo, TRILHA, `<section class="card">${A.stateHTML('empty', 'Nenhuma chamada aberta', 'Inicie a chamada de uma turma para acompanhar as presenças ao vivo.', '<button class="btn primary" data-action="goto" data-r="prof/turmas">Ir para minhas turmas</button>')}</section>`);
  }

  const aulaId = Number(arg);
  const chave = chaveDoPainel(aulaId);
  const c = carregar(chave, buscarPainel(aulaId));
  if (!c.dados) return tela('prof/chamada', titulo, TRILHA, aguardando(c));
  const p = c.dados;
  const aberta = p.situacao === 'ABERTA';
  avisarNovasPresencas(p);

  const t = p.totais;
  const cabeca = `<div class="call-head"><div><div class="row" style="gap:10px;margin-bottom:8px">${aberta
    ? `<span class="live-badge"><i></i>Chamada aberta</span><span style="color:#BCCBE0;font-size:14px">atualiza sozinha a cada 3 segundos</span>`
    : `<span class="live-badge off"><i></i>Chamada encerrada</span>`}</div>
      <h2>${esc(p.turma.nome)}</h2>
      <div class="meta"><span>${ic('cal', 'sm')}${dataBr(p.data)}</span><span>${ic('clock', 'sm')}${horaCurta(p.horaInicio)} às ${horaCurta(p.horaFim)}</span><span>${ic('tablet', 'sm')}Terminal da sala ${aberta ? 'liberado' : 'bloqueado'}</span></div></div>
    <div class="row no-print">${aberta ? `<button class="btn danger lg" data-action="pw-encerrar" data-id="${aulaId}">${ic('stop')}Encerrar chamada</button>` : `<button class="btn" style="background:rgba(255,255,255,.1);color:#fff;border-color:rgba(255,255,255,.2)" data-action="goto" data-r="prof/turmas">${ic('chevL', 'sm')}Minhas turmas</button>`}</div></div>`;

  const contadores = `<div class="counters">
      <div class="counter ok"><span class="ci">${ic('checkC', 'lg')}</span><div><b class="num">${t.presentes}</b><span>Presentes</span></div></div>
      <div class="counter bad"><span class="ci">${ic('xC', 'lg')}</span><div><b class="num">${t.ausentes}</b><span>Ausentes</span></div></div>
      <div class="counter pend"><span class="ci">${ic('clock', 'lg')}</span><div><b class="num">${t.semRegistro}</b><span>Pendentes</span></div></div>
      <div class="counter tot"><span class="ci">${ic('users', 'lg')}</span><div><b class="num">${t.matriculados}</b><span>Matriculados</span></div></div>
    </div>
    <div class="progress" style="margin-bottom:18px"><i style="width:${t.matriculados ? (t.presentes / t.matriculados) * 100 : 0}%;background:var(--ok)"></i><i style="width:${t.matriculados ? (t.ausentes / t.matriculados) * 100 : 0}%;background:var(--bad)"></i></div>`;

  const situacao = (a) => a.situacao === 'PRESENTE' ? `<span class="pill ok">${ic('check')}Presente</span>`
    : a.situacao === 'AUSENTE' ? `<span class="pill bad">${ic('x')}Ausente</span>${a.justificativa ? ` <span class="pill just" title="${esc(a.justificativa)}">${ic('fileCheck')}Justificada</span>` : ''}`
    : `<span class="pill pend">${ic('clock')}Pendente</span>`;
  const origem = (a) => a.origem === 'BIOMETRIA' ? `<span class="tag">${ic('finger')}${a.offline ? 'Biometria (offline)' : 'Biometria'}</span>`
    : a.origem === 'MANUAL' ? `<span class="tag">${ic('hand')}Manual (professor)</span>`
    : a.origem === 'ENCERRAMENTO' ? `<span class="tag">${ic('stop')}Encerramento</span>` : '<span class="muted">—</span>';
  const acoes = (a) => {
    if (aberta) return a.situacao === 'SEM_REGISTRO' ? `<button class="btn sm" data-action="pw-manual" data-aula="${aulaId}" data-aluno="${a.alunoId}" data-nome="${esc(a.nome)}">${ic('check', 'sm')}Marcar presente</button>` : '';
    return botoesDeAlteracao({ presencaId: a.presencaId, situacao: a.situacao, justificada: Boolean(a.justificativa), nome: a.nome }, chave);
  };
  const ordem = { PRESENTE: 0, SEM_REGISTRO: 1, AUSENTE: 2 };
  const linhas = [...p.alunos]
    .sort((x, y) => ordem[x.situacao] - ordem[y.situacao] || (y.registradoEm ?? '').localeCompare(x.registradoEm ?? '') || x.nome.localeCompare(y.nome, 'pt-BR'))
    .map((a) => `<tr><td><div class="row" style="gap:10px">${avatar(a.nome, 'sm')}<div><b style="font-weight:650">${esc(a.nome)}</b><div class="muted" style="font-size:13px">Matrícula ${esc(a.matricula)}</div></div></div></td>
      <td>${situacao(a)}</td><td>${origem(a)}</td><td class="num">${hora(a.registradoEm)}</td><td><div class="t-actions">${acoes(a)}</div></td></tr>`).join('');

  const tabela = `<section class="card"><div class="card-h"><div class="grow"><h3>Alunos da turma</h3><div class="sub">${aberta
    ? 'Quem encostar o dedo no terminal da sala aparece aqui. Aluno sem digital: marque à mão.'
    : 'Quem não registrou presença foi marcado como ausente no encerramento. Alterações exigem motivo (RN06).'}</div></div></div>
    <div class="table-wrap"><table class="t"><thead><tr><th>Aluno</th><th>Situação</th><th>Registro</th><th>Hora</th><th style="text-align:right">Ações</th></tr></thead><tbody>${linhas}</tbody></table></div></section>`;

  return tela('prof/chamada', titulo, TRILHA, cabeca + `<div style="margin-top:20px">${contadores}${tabela}</div>`);
};

function avisarNovasPresencas(p) {
  const presentes = new Set(p.alunos.filter((a) => a.situacao === 'PRESENTE').map((a) => a.alunoId));
  const vistos = presentesVistos.get(p.aulaId);
  if (vistos) {
    for (const a of p.alunos) {
      if (presentes.has(a.alunoId) && !vistos.has(a.alunoId) && a.origem === 'BIOMETRIA') {
        toast(`${a.nome} presente`, a.offline ? 'via biometria, sincronizado do modo offline' : 'via biometria, no terminal da sala');
      }
    }
  }
  presentesVistos.set(p.aulaId, presentes);
}

// O painel aberto se atualiza a cada 3 s (as leituras chegam pelo terminal).
setInterval(() => {
  const [p0, p1, id] = A.route().split('/');
  if (S.user?.perfil === 'professor' && p0 === 'prof' && p1 === 'chamada' && id && dadoGuardado(chaveDoPainel(id))?.situacao === 'ABERTA') {
    atualizar(chaveDoPainel(id), buscarPainel(id));
  }
}, 3000);

A.actions['pw-manual'] = (el) => comBotao(el, async () => {
  await api('POST', `/aulas/${el.dataset.aula}/presencas/manual`, { alunoId: Number(el.dataset.aluno) });
  toast('Presença marcada manualmente', el.dataset.nome);
  await atualizar(chaveDoPainel(el.dataset.aula));
}, 'Não foi possível marcar');

A.actions['pw-encerrar'] = (el) => {
  const p = dadoGuardado(chaveDoPainel(el.dataset.id));
  const pend = p?.totais.semRegistro ?? 0;
  A.modal(`${A.modalHead('stop', 'Encerrar a chamada?', esc(p?.turma.nome ?? ''), 'bad')}
    <div class="modal-b stack"><div class="note warn">${ic('alert', 'sm')}<div>${pend ? `<b>${pend} aluno${pend > 1 ? 's' : ''} sem registro ${pend > 1 ? 'serão marcados' : 'será marcado'} como ausente${pend > 1 ? 's' : ''}.</b> ` : ''}O terminal da sala deixa de aceitar leituras.</div></div></div>
    <div class="modal-f"><button class="btn" data-action="close-modal">Cancelar</button><button class="btn danger" data-action="pw-encerrar-sim" data-id="${el.dataset.id}">${ic('stop', 'sm')}Encerrar chamada</button></div>`);
};

A.actions['pw-encerrar-sim'] = (el) => comBotao(el, async () => {
  const final = await api('POST', `/aulas/${el.dataset.id}/encerrar`);
  A.closeModal();
  toast('Chamada encerrada', `${final.totais.presentes} presentes, ${final.totais.ausentes} ausentes`);
  await atualizar(chaveDoPainel(el.dataset.id));
  atualizar('turmas', buscarTurmas);
}, 'Não foi possível encerrar');

// =====================================================================
// Relatórios (grade da turma)
// =====================================================================
A.views['prof/relatorios'] = (arg) => {
  const c = turmas();
  if (!c.dados) return tela('prof/relatorios', 'Relatórios', TRILHA, aguardando(c));
  if (!c.dados.length) return tela('prof/relatorios', 'Relatórios', TRILHA, aguardando({ erro: new Error('Você não tem turmas.') }));
  const turmaId = arg && c.dados.some((t) => String(t.id) === arg) ? arg : c.dados[0].id;
  const corpo = `<div class="page-head"><div class="grow"><h2>Relatórios de frequência</h2><p>Grade completa de presença das suas turmas, aula por aula.</p></div></div>
    ${cartaoDaGrade(turmaId, c.dados.map((t) => ({ id: t.id, nome: `${t.nome} – ${t.disciplina}` })), 'prof/relatorios')}`;
  return tela('prof/relatorios', 'Relatórios', TRILHA, corpo);
};
