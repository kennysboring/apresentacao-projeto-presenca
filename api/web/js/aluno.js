// Telas do aluno: Início, Minhas disciplinas e Histórico. Só consulta (RNF05).
import { A, S, ic, esc, pct, ring, api, carregar, tela, aguardando, hora, horaCurta, dataBr, diaDaSemana, DIAS_CURTOS, pilulaFrequencia } from './base.js';

const TRILHA = 'Aluno / Minha frequência';
const somenteConsulta = `<span class="readonly-note">${ic('lock', 'sm')}Somente consulta</span>`;
const frequencia = () => carregar('alunoFreq', () => api('GET', '/aluno/frequencia'));
const historico = () => carregar('alunoHist', () => api('GET', '/aluno/presencas'));
/** Só as disciplinas que já tiveram aula encerrada entram nas contas. */
const comAulas = (ds) => ds.filter((d) => d.aulas > 0);
const corDoAnel = (f) => (f < 75 ? '#F87171' : f < 80 ? '#E35BA0' : '#4ADE80');

// =====================================================================
// Início
// =====================================================================
A.views['aluno/inicio'] = () => {
  const f = frequencia();
  const h = historico();
  if (!f.dados || !h.dados) return tela('aluno/inicio', 'Início', 'Aluno', aguardando(f.erro ? f : h));
  const g = f.dados.geral;
  const ds = comAulas(f.dados.disciplinas);
  const alertas = ds.filter((d) => d.situacao !== 'REGULAR').sort((a, b) => a.percentual - b.percentual);
  const ultimos = h.dados.slice(0, 6);
  const situacao = (x) => (x.situacao === 'PRESENTE' ? ['ok', 'check', 'Presente'] : x.situacao === 'FALTA_JUSTIFICADA' ? ['just', 'fileCheck', 'Falta justificada'] : ['bad', 'x', 'Falta']);

  const corpo = `
    <div class="hello"><div><h2>Olá, ${esc(S.user.nome.split(' ').slice(0, 2).join(' '))}!</h2><p>Sua frequência geral no ano letivo está ${g.situacao === 'REGULAR' ? 'regular' : g.situacao === 'ALERTA' ? 'em atenção' : 'abaixo do mínimo'}.</p>
      <div class="row wrap" style="margin-top:18px;gap:10px"><span class="pill dark" style="background:rgba(255,255,255,.1)">${ic('cal')}Ano letivo 2026</span><span class="pill dark" style="background:rgba(255,255,255,.1)">${ic('book')}${f.dados.disciplinas.length} disciplinas</span></div></div>
      ${ring(g.percentual, 150, 14, corDoAnel(g.percentual), 'rgba(255,255,255,.12)')}</div>
    <div class="grid g-4" style="margin-top:20px">
      <div class="card kpi"><div class="k-label"><span class="k-ico">${ic('cal')}</span>Aulas realizadas</div><div class="k-val num">${g.aulas}</div><div class="k-foot">com a chamada encerrada</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico" style="background:var(--ok-bg);color:var(--ok)">${ic('checkC')}</span>Presenças</div><div class="k-val num">${g.presencas}</div><div class="k-foot">registradas no terminal da sala</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico" style="background:var(--bad-bg);color:var(--bad)">${ic('xC')}</span>Faltas</div><div class="k-val num">${g.faltas}</div><div class="k-foot">${g.faltasJustificadas} justificada${g.faltasJustificadas === 1 ? '' : 's'}</div></div>
      <div class="card kpi"><div class="k-label"><span class="k-ico" style="background:var(--warn-bg);color:var(--warn)">${ic('alert')}</span>Disciplinas em alerta</div><div class="k-val num">${alertas.length}</div><div class="k-foot">abaixo de 80% de frequência</div></div>
    </div>
    <div class="grid g-main" style="margin-top:20px">
      <section class="card"><div class="card-h"><div class="grow"><h3>Alertas de frequência</h3><div class="sub">Abaixo de 80% você recebe um alerta; abaixo de 75% há risco de reprovação por falta (LDB, art. 24).</div></div></div>
        <div class="card-b stack">${alertas.map((x) => `<div class="alert-card ${x.situacao === 'RISCO' ? 'bad' : 'warn'}"><span class="ai">${ic(x.situacao === 'RISCO' ? 'alertC' : 'alert')}</span><div class="grow"><b>${esc(x.disciplina)}: ${pct(x.percentual)} ${x.situacao === 'RISCO' ? '– risco de reprovação' : '– atenção'}</b><p>${x.faltas} falta${x.faltas === 1 ? '' : 's'} em ${x.aulas} aulas${x.faltasJustificadas ? `, ${x.faltasJustificadas} justificada${x.faltasJustificadas === 1 ? '' : 's'}` : ''}. Procure o professor ${esc(x.professor)} ou a secretaria.</p></div></div>`).join('')
          || `<div class="alert-card ok" style="display:flex"><span class="ai">${ic('checkC')}</span><div class="grow"><b>Tudo em dia</b><p>Sua frequência está acima de 80% em todas as disciplinas.</p></div></div>`}
          <div class="row"><span class="grow"></span>${somenteConsulta}</div></div></section>
      <section class="card"><div class="card-h"><div class="grow"><h3>Últimos registros</h3><div class="sub">Suas aulas mais recentes</div></div></div>
        <div class="card-b"><div class="feed" style="max-height:none">${ultimos.map((x) => { const [k, i, l] = situacao(x); return `<div class="feed-item"><span class="fi pill ${k}" style="padding:0;justify-content:center">${ic(i, 'sm')}</span><div class="grow"><b style="font-weight:650">${esc(x.disciplina)}</b> – ${l}<div class="muted" style="font-size:14px">${dataBr(x.data)}, ${horaCurta(x.horaInicio)}${x.situacao === 'PRESENTE' ? ` – ${x.origem === 'BIOMETRIA' ? 'biometria' : 'marcada pelo professor'} às ${hora(x.registradoEm)}` : ''}</div></div></div>`; }).join('') || '<div class="empty">Nenhuma aula ainda.</div>'}</div>
          <button class="btn sm ghost" style="margin-top:6px" data-action="goto" data-r="aluno/historico">Ver histórico completo ${ic('chevR', 'sm')}</button></div></section>
    </div>`;
  return tela('aluno/inicio', 'Início', 'Aluno', corpo);
};

// =====================================================================
// Minhas disciplinas
// =====================================================================
A.views['aluno/disciplinas'] = () => {
  const f = frequencia();
  if (!f.dados) return tela('aluno/disciplinas', 'Minhas disciplinas', TRILHA, aguardando(f));
  const ds = [...f.dados.disciplinas].sort((a, b) => (a.aulas ? a.percentual : 101) - (b.aulas ? b.percentual : 101));
  const corpo = `
    <div class="page-head"><div class="grow"><h2>Minhas disciplinas</h2><p>Frequência por disciplina. Frequência = presenças ÷ aulas realizadas × 100 (faltas abonadas contam como presença).</p></div>${somenteConsulta}</div>
    <div class="grid g-3">${ds.map((x) => `
      <section class="card disc-card">${x.aulas ? ring(x.percentual, 92, 9) : '<span style="width:92px;height:92px;border-radius:50%;background:var(--lousa-50);color:var(--muted);display:grid;place-items:center;font-size:12px;flex:none">sem aulas</span>'}<div><h3>${esc(x.disciplina)}</h3><div class="dc-meta">${esc(x.professor)} – ${esc(x.turma)}</div>
        <div class="dc-stats"><span><b>${x.aulas}</b> aulas</span><span><b>${x.faltas}</b> falta${x.faltas === 1 ? '' : 's'}</span>${x.faltasJustificadas ? `<span class="muted">${x.faltasJustificadas} justificada${x.faltasJustificadas === 1 ? '' : 's'}</span>` : ''}</div>
        <div style="margin-top:10px" class="row">${x.aulas ? pilulaFrequencia(x.percentual) : '<span class="pill pend">Sem aulas</span>'}<button class="btn sm ghost" data-action="pw-hist-turma" data-v="${x.turmaId}">Histórico ${ic('chevR', 'sm')}</button></div></div></section>`).join('')}</div>`;
  return tela('aluno/disciplinas', 'Minhas disciplinas', TRILHA, corpo);
};

// =====================================================================
// Histórico de presenças
// =====================================================================
S.ui.pwHist = { turma: null, mes: 'todos' };

A.actions['pw-hist-turma'] = (el) => {
  S.ui.pwHist = { turma: el.dataset.v, mes: 'todos' };
  A.go('aluno/historico');
};
A.actions['pw-hist-mes'] = (el) => {
  S.ui.pwHist.mes = el.dataset.v;
  A.render();
};

A.views['aluno/historico'] = () => {
  const f = frequencia();
  const h = historico();
  if (!f.dados || !h.dados) return tela('aluno/historico', 'Histórico de presenças', TRILHA, aguardando(f.erro ? f : h));
  const u = S.ui.pwHist;
  const ds = f.dados.disciplinas;
  const x = ds.find((d) => String(d.turmaId) === String(u.turma)) ?? ds[0];
  if (!x) return tela('aluno/historico', 'Histórico de presenças', TRILHA, aguardando({ erro: new Error('Você não está em nenhuma turma.') }));
  const daTurma = h.dados.filter((a) => a.turmaId === x.turmaId && a.encerrada);
  const meses = [...new Set(daTurma.map((a) => a.data.slice(0, 7)))];
  const linhas = daTurma.filter((a) => u.mes === 'todos' || a.data.startsWith(u.mes));
  const presentes = linhas.filter((a) => a.situacao === 'PRESENTE').length;
  const justificadas = linhas.filter((a) => a.situacao === 'FALTA_JUSTIFICADA').length;
  const nomeMes = (m, curto) => new Date(m + '-15').toLocaleDateString('pt-BR', curto ? { month: 'short' } : { month: 'long', year: 'numeric' });

  let grupo = '';
  const tabela = linhas.map((a) => {
    const mes = a.data.slice(0, 7);
    const cab = mes !== grupo ? `<tr class="hx-month"><td colspan="5">${nomeMes(mes)}</td></tr>` : '';
    grupo = mes;
    const st = a.situacao === 'PRESENTE' ? `<span class="pill ok">${ic('check')}Presente</span>`
      : a.situacao === 'FALTA_JUSTIFICADA' ? `<span class="pill just">${ic('fileCheck')}Falta justificada</span>` : `<span class="pill bad">${ic('x')}Ausente</span>`;
    const reg = a.situacao === 'PRESENTE'
      ? `<span class="tag">${ic(a.origem === 'MANUAL' ? 'hand' : 'finger')}${a.origem === 'MANUAL' ? 'Manual (professor)' : a.offline ? 'Biometria (offline)' : 'Biometria'}</span> <span class="muted">${hora(a.registradoEm)}</span>`
      : '<span class="muted">—</span>';
    return `${cab}<tr class="${a.situacao !== 'PRESENTE' ? 'hx-abs' : ''}"><td><b>${dataBr(a.data)}</b> <span class="muted">${DIAS_CURTOS[diaDaSemana(a.data)]}</span></td><td class="num">${horaCurta(a.horaInicio)} às ${horaCurta(a.horaFim)}</td><td>${st}</td><td>${reg}</td><td class="muted">${esc(a.motivoJustificativa ?? '')}</td></tr>`;
  }).join('');

  const corpo = `
    <div class="page-head"><div class="grow"><h2>Histórico de presenças</h2><p>Escolha a disciplina e o período para ver cada aula realizada.</p></div>${somenteConsulta}</div>
    <section class="card hx-card">
      <div class="hx-chips">${ds.map((d) => `<button class="hx-chip ${d.turmaId === x.turmaId ? 'on' : ''}" data-action="pw-hist-turma" data-v="${d.turmaId}"><span class="dot" style="background:${d.aulas ? corDoAnel(d.percentual) : 'var(--line)'}"></span>${esc(d.disciplina)}<em>${d.aulas ? Math.round(d.percentual) + '%' : '–'}</em></button>`).join('')}</div>
      <div class="hx-sum">
        <div class="hx-id">${x.aulas ? ring(x.percentual, 92, 9) : ''}<div><h3>${esc(x.disciplina)}</h3><span class="muted">${esc(x.professor)}</span><div style="margin-top:8px">${x.aulas ? pilulaFrequencia(x.percentual) : '<span class="pill pend">Sem aulas</span>'}</div></div></div>
        <div class="hx-tiles"><div><b>${linhas.length}</b><small>aulas no período</small></div><div class="ok"><b>${presentes}</b><small>presenças</small></div><div class="bad"><b>${linhas.length - presentes}</b><small>faltas</small></div><div class="just"><b>${justificadas}</b><small>justificadas</small></div></div>
        <div class="seg">${[['todos', 'Ano todo'], ...meses.map((m) => [m, nomeMes(m, true)])].map(([k, l]) => `<button class="${u.mes === k ? 'on' : ''}" data-action="pw-hist-mes" data-v="${k}">${esc(l)}</button>`).join('')}</div>
      </div>
    </section>
    <section class="card" style="margin-top:18px"><div class="table-wrap"><table class="t hx-table"><thead><tr><th>Data</th><th>Horário</th><th>Situação</th><th>Registro</th><th>Observação</th></tr></thead>
      <tbody>${tabela || `<tr><td colspan="5">${A.stateHTML('empty', 'Nenhuma aula neste período', 'Escolha outro mês ou o ano todo.')}</td></tr>`}</tbody></table></div></section>`;
  return tela('aluno/historico', 'Histórico de presenças', TRILHA, corpo);
};
