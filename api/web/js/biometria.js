// Cadastro biométrico (secretaria): termo de consentimento + captura da
// digital no leitor USB, pelo Chrome (Web Serial), e envio à API.
import { LeitorBiometrico } from '../modulo/leitor.js';
import { TransporteWebSerial } from '../modulo/transporte-webserial.js';
import { A, S, ic, esc, toast, avatar, api, carregar, atualizar, esquecer, dadoGuardado, tela, aguardando } from './base.js';

// =====================================================================
// 1. Leitor biométrico pela USB (Web Serial, Chrome/Edge)
// =====================================================================
const L = { leitor: null, situacao: 'desconectado', firmware: '' };

async function conectarLeitor({ porta = null, manual = false } = {}) {
  if (!TransporteWebSerial.suportado() || L.situacao !== 'desconectado') return;
  const transporte = new TransporteWebSerial();
  if (porta) transporte.porta = porta;
  const leitor = new LeitorBiometrico(transporte);
  leitor.on('desconectado', () => {
    Object.assign(L, { leitor: null, situacao: 'desconectado' });
    if (S.bio.capturando) Object.assign(S.bio, { capturando: false, caps: 0, erro: 'O leitor foi desconectado.' });
    A.render();
  });
  L.situacao = 'conectando';
  A.render();
  try {
    const estado = await leitor.conectar(); // sem porta escolhida, abre o seletor do Chrome
    await leitor.modo('pausa'); // na secretaria o leitor só cadastra
    Object.assign(L, { leitor, situacao: 'conectado', firmware: estado.firmware });
    toast('Leitor biométrico conectado', `Firmware ${estado.firmware}`);
  } catch (e) {
    L.situacao = 'desconectado';
    if (manual && e.name !== 'NotFoundError') toast('Não conectou ao leitor', e.codigo ?? e.message, 'bad');
    try {
      await leitor.desconectar();
    } catch {}
  }
  A.render();
}

A.actions['pw-conectar'] = () => conectarLeitor({ manual: true });

// Se o Chrome já tem permissão para a porta (visita anterior), conecta sozinho.
async function reconectarLeitor() {
  if (!TransporteWebSerial.suportado() || L.situacao !== 'desconectado') return;
  const [porta] = await navigator.serial.getPorts();
  if (porta) conectarLeitor({ porta });
}

// =====================================================================
// 2. Cadastro biométrico
// =====================================================================
const PASSOS = ['Aluno', 'Consentimento', 'Captura', 'Confirmação'];
const PARENTESCO = { MAE: 'Mãe', PAI: 'Pai', RESPONSAVEL_LEGAL: 'Responsável legal' };
S.bio = { step: 1, alunoId: null, q: '', caps: 0 };

const buscarAlunos = () => api('GET', '/alunos');
const alunoAtual = () => dadoGuardado('alunosBio')?.find((a) => a.id === S.bio.alunoId) ?? null;

/**
 * Cada aluno usa sempre a mesma posição no leitor da secretaria (id % 300).
 * Assim, se o dedo já for de outro aluno, o leitor devolve a posição e
 * sabemos de quem é (erro dedo_ja_cadastrado).
 */
const slotDoAluno = (id) => id % 300;

function situacaoBio(a) {
  if (a.temBiometria) return `<span class="pill ok">${ic('finger')}Cadastrada</span>`;
  if (!a.temConsentimento) return `<span class="pill bad">${ic('fileCheck')}Sem consentimento</span>`;
  return `<span class="pill warn">${ic('clock')}Pendente</span>`;
}

function pilulaLeitor() {
  if (L.situacao === 'conectado') return `<span class="pill sync">${ic('usb')}Leitor conectado</span>`;
  if (L.situacao === 'conectando') return `<span class="pill warn">${ic('usb')}Conectando…</span>`;
  return `<span class="pill bad">${ic('usb')}Leitor desconectado</span>`;
}

A.views['admin/biometria'] = () => {
  const b = S.bio;
  const lista = carregar('alunosBio', buscarAlunos);
  if (!lista.dados) return tela('admin/biometria', 'Cadastro biométrico', 'Administrador / Gestão', aguardando(lista));
  const a = alunoAtual();
  if (b.step > 1 && !a) b.step = 1;

  const passos = `<div class="steps">${PASSOS.map((s, i) => `<div class="step ${i + 1 < b.step ? 'done' : i + 1 === b.step ? 'cur' : ''}"><span class="sn">${i + 1 < b.step ? ic('check', 'sm') : i + 1}</span>${s}</div>`).join('')}</div>`;
  const cabecaAluno = (tam) => `<div class="row" style="margin-bottom:16px">${avatar(a.nome, tam)}<div class="grow"><h3 style="font-size:${tam === 'lg' ? 21 : 17}px">${esc(a.nome)}</h3><div class="muted">${esc(a.turmas[0] ?? 'Sem turma')} – Matrícula ${esc(a.matricula)}</div></div>${situacaoBio(a)}</div>`;
  let principal = '';

  if (b.step === 1) {
    const q = b.q.trim().toLowerCase();
    const alunos = lista.dados
      .filter((x) => x.ativo && (!q || x.nome.toLowerCase().includes(q) || x.matricula.includes(q)))
      .sort((x, y) => x.temBiometria - y.temBiometria || x.nome.localeCompare(y.nome, 'pt-BR'));
    principal = `<h3 style="font-size:19px">Buscar aluno</h3><p class="muted" style="margin:4px 0 14px">O cadastro é presencial, na secretaria, e só é liberado com o termo de consentimento do responsável (RN03).</p>
      <div class="search" style="margin-bottom:14px">${ic('search')}<input class="input" id="q-bio" data-bind="bio.q" value="${esc(b.q)}" placeholder="Nome ou matrícula do aluno"></div>
      <div class="pick-list">${alunos.map((x) => `<button class="pick-item" data-action="pw-escolher" data-id="${x.id}">${avatar(x.nome, 'sm')}<div class="grow"><b style="font-weight:650">${esc(x.nome)}</b><div class="muted" style="font-size:13.5px">${esc(x.turmas[0] ?? 'Sem turma')} – Matrícula ${esc(x.matricula)}</div></div>${situacaoBio(x)}${ic('chevR', 'sm')}</button>`).join('') || '<div class="empty">Nenhum aluno ativo encontrado.</div>'}</div>`;
  } else if (b.step === 2) {
    const c = a.consentimento;
    principal = cabecaAluno('lg') + (a.temBiometria ? `<div class="note ok" style="margin-bottom:14px">${ic('checkC', 'sm')}<div>O aluno já tem digital cadastrada. Prosseguir substituirá a atual.</div></div>` : '') + (c
      ? `<h4 style="font-size:16px;margin-bottom:10px">Termo de consentimento do responsável</h4>
        <dl class="kv"><dt>Responsável legal</dt><dd>${esc(c.responsavel)} (${PARENTESCO[c.parentesco] ?? esc(c.parentesco)})</dd><dt>Data do aceite</dt><dd>${new Date(c.aceitoEm).toLocaleDateString('pt-BR')}</dd><dt>Versão do termo</dt><dd>${esc(c.versaoTermo)} – Tratamento de dados biométricos (LGPD art. 11 e 14)</dd><dt>Situação</dt><dd><span class="pill ok">${ic('fileCheck')}Concedido</span></dd></dl>
        <div class="row" style="margin-top:22px"><button class="btn" data-action="pw-passo" data-v="1">${ic('chevL', 'sm')}Voltar</button><span class="grow"></span><button class="btn primary lg" data-action="pw-passo" data-v="3">${ic('finger')}Prosseguir para a captura</button></div>`
      : `<div class="note warn" style="margin-bottom:16px">${ic('alert', 'sm')}<div><b>Não há termo de consentimento registrado.</b> A captura só é liberada após o registro do termo assinado por um dos pais ou responsável legal. Enquanto isso, a presença do aluno é feita por marcação manual do professor (RD04).</div></div>
        <form data-form="pw-consentimento" class="form-grid">
          <div class="field"><label for="c-resp">Nome do responsável</label><input class="input" id="c-resp" name="resp" placeholder="Nome completo"></div>
          <div class="field"><label for="c-par">Parentesco</label><select class="input" id="c-par" name="par">${Object.entries(PARENTESCO).map(([v, l]) => `<option value="${v}">${l}</option>`).join('')}</select></div>
          <div class="field"><label>Versão do termo</label><input class="input" value="v2.1 – vigente desde 01/02/2026" disabled></div>
          <div class="field"><label>Data do aceite</label><input class="input" value="${new Date().toLocaleDateString('pt-BR')}" disabled></div>
          <label class="check full"><input type="checkbox" name="ok"> Confirmo que o termo foi assinado e apresentado presencialmente na secretaria.</label>
          <div class="full" id="c-err"></div>
          <div class="full row"><button type="button" class="btn" data-action="pw-passo" data-v="1">${ic('chevL', 'sm')}Voltar</button><span class="grow"></span><button class="btn primary" type="submit">${ic('fileCheck', 'sm')}Registrar consentimento</button></div>
        </form>`);
  } else if (b.step === 3) {
    const r = 104;
    const volta = 2 * Math.PI * r;
    const titulo = b.msg ?? (b.caps >= 3 ? 'Captura concluída' : 'Pronto para iniciar a captura');
    const semSerial = !TransporteWebSerial.suportado();
    const botaoPrincipal = b.caps >= 3
      ? `<button class="btn primary lg" data-action="pw-salvar">${ic('check')}Confirmar cadastro</button>`
      : L.situacao !== 'conectado'
        ? `<button class="btn primary lg" data-action="pw-conectar" ${semSerial || L.situacao === 'conectando' ? 'disabled' : ''}>${ic('usb')}Conectar leitor</button>`
        : b.capturando
          ? `<button class="btn primary lg" disabled>${ic('finger')}Capturando…</button><button class="btn" data-action="pw-cancelar">${ic('x', 'sm')}Cancelar</button>`
          : `<button class="btn primary lg" data-action="pw-capturar">${ic('finger')}Iniciar captura</button>`;
    principal = `<div class="row" style="margin-bottom:6px">${avatar(a.nome, 'sm')}<div class="grow"><b>${esc(a.nome)}</b><div class="muted" style="font-size:14px">${esc(a.turmas[0] ?? '')}</div></div>${pilulaLeitor()}</div>
      <div style="text-align:center;padding:10px 0 4px">
        <div class="reader ${b.capturando ? 'active' : ''} ${b.caps >= 3 ? 'done' : ''}" aria-live="polite">
          <span class="rr"></span><span class="rr"></span><span class="rr"></span>
          <svg class="prog" width="240" height="240"><circle cx="120" cy="120" r="${r}" stroke="#1B8A4C" stroke-width="6" fill="none" stroke-linecap="round" stroke-dasharray="${volta}" stroke-dashoffset="${volta * (1 - b.caps / 3)}" style="transition:stroke-dashoffset .5s"/></svg>
          <div class="core">${ic(b.caps >= 3 ? 'check' : 'finger')}</div>
        </div>
        <h3 style="font-size:21px;margin-top:6px">${esc(titulo)}</h3>
        <div class="cap-dots">${[0, 1, 2].map((i) => `<span class="${i < b.caps ? 'on' : ''}"></span>`).join('')}</div>
        <p class="muted" style="margin:6px 0 0">Leitura ${Math.min(b.caps + (b.capturando ? 1 : 0), 3)} de 3: duas formam a digital e a terceira confere. Apoie o dedo reto, no centro do vidro.</p>
      </div>
      ${semSerial ? `<div class="note warn" style="margin-top:16px">${ic('alert', 'sm')}<div>Este navegador não acessa a USB. Abra o sistema no <b>Chrome</b> ou no <b>Edge</b> do computador da secretaria.</div></div>` : ''}
      ${b.erro ? `<div class="note bad" role="alert" style="margin-top:16px">${ic('alertC', 'sm')}<div>${esc(b.erro)}</div></div>` : ''}
      <div class="note" style="margin-top:16px">${ic('shield', 'sm')}<div>A digital vira um <b>template criptografado</b> já dentro do leitor. Nenhuma imagem da digital é exibida ou armazenada (RP05, RE01).</div></div>
      <div class="row" style="margin-top:18px"><button class="btn" data-action="pw-passo" data-v="2" ${b.capturando ? 'disabled' : ''}>${ic('chevL', 'sm')}Voltar</button><span class="grow"></span>${botaoPrincipal}</div>`;
  } else {
    principal = `<div style="text-align:center;padding:8px 0 18px"><div class="reader done" style="width:150px;height:150px"><div class="core" style="width:96px;height:96px">${ic('check')}</div></div>
        <h3 style="font-size:24px">Biometria cadastrada</h3><p class="muted" style="margin:6px 0 0">O aluno já pode registrar presença no terminal da sala.</p></div>
      <dl class="kv" style="max-width:560px;margin:0 auto"><dt>Aluno</dt><dd>${esc(a.nome)} – ${esc(a.matricula)}</dd><dt>Turma</dt><dd>${esc(a.turmas.join(', '))}</dd><dt>Cadastrado por</dt><dd>${esc(S.user.nome)} (administrador)</dd><dt>Armazenamento</dt><dd>Template criptografado, vinculado ao perfil do aluno</dd><dt>Consentimento</dt><dd>${esc(a.consentimento?.responsavel ?? '')}, termo ${esc(a.consentimento?.versaoTermo ?? '')}</dd></dl>
      <div class="row" style="margin-top:22px;justify-content:center"><button class="btn primary" data-action="pw-outro">${ic('finger', 'sm')}Cadastrar outro aluno</button></div>`;
  }

  const ativos = lista.dados.filter((x) => x.ativo);
  const cad = ativos.filter((x) => x.temBiometria).length;
  const sem = ativos.filter((x) => !x.temConsentimento).length;
  const pen = ativos.length - cad - sem;
  const pct = (n) => (ativos.length ? (n / ativos.length) * 100 : 0);
  const corpo = `
    <div class="page-head"><div class="grow"><h2>Cadastro biométrico</h2><p>Fluxo guiado de coleta presencial. Somente administradores podem cadastrar biometrias (RO07).</p></div></div>
    <div class="grid g-main-r">
      <section class="card"><div class="card-b" style="padding-top:22px">${passos}${principal}</div></section>
      <aside class="stack">
        <section class="card"><div class="card-h"><h3>Situação dos cadastros</h3></div><div class="card-b">
          <div class="progress" style="height:12px;margin-bottom:14px"><i style="width:${pct(cad)}%;background:var(--ok)"></i><i style="width:${pct(pen)}%;background:var(--lapis-600)"></i><i style="width:${pct(sem)}%;background:var(--bad)"></i></div>
          <div class="stack" style="--g:10px">
            <div class="row"><span class="pill ok">${ic('finger')}Cadastradas</span><span class="grow"></span><b class="num" style="font-size:20px">${cad}</b></div>
            <div class="row"><span class="pill warn">${ic('clock')}Pendentes</span><span class="grow"></span><b class="num" style="font-size:20px">${pen}</b></div>
            <div class="row"><span class="pill bad">${ic('fileCheck')}Sem consentimento</span><span class="grow"></span><b class="num" style="font-size:20px">${sem}</b></div>
          </div></div></section>
        <section class="card"><div class="card-h"><h3>Leitor da secretaria</h3></div><div class="card-b stack">${pilulaLeitor()}${L.firmware && L.situacao === 'conectado' ? `<div class="muted" style="font-size:13.5px">Firmware ${esc(L.firmware)}, ligado pela USB</div>` : '<div class="muted" style="font-size:13.5px">ESP32 + sensor AS608 na USB deste computador.</div>'}</div></section>
      </aside>
    </div>`;
  return tela('admin/biometria', 'Cadastro biométrico', 'Administrador / Gestão', corpo);
};

A.actions['pw-escolher'] = (el) => {
  Object.assign(S.bio, { alunoId: Number(el.dataset.id), step: 2, caps: 0, erro: null, msg: null, template: null });
  A.render();
};

A.actions['pw-passo'] = (el) => {
  Object.assign(S.bio, { step: Number(el.dataset.v), caps: 0, erro: null, msg: null, template: null });
  A.render();
};

A.actions['pw-outro'] = () => {
  S.bio = { step: 1, alunoId: null, q: '', caps: 0 };
  A.render();
};

A.forms['pw-consentimento'] = async (f) => {
  const caixa = document.getElementById('c-err');
  const erro = (m) => (caixa.innerHTML = `<div class="note bad" role="alert">${ic('alertC', 'sm')}<div>${esc(m)}</div></div>`);
  if (f.resp.value.trim().split(/\s+/).length < 2 || !f.ok.checked) {
    return erro('Informe o nome completo do responsável e confirme a apresentação do termo assinado.');
  }
  try {
    await api('POST', `/alunos/${S.bio.alunoId}/consentimento`, { responsavel: f.resp.value.trim(), parentesco: f.par.value, versaoTermo: 'v2.1' });
    toast('Consentimento registrado', 'Captura biométrica liberada');
    await atualizar('alunosBio', buscarAlunos);
    esquecer('usuarios', 'adminPainel');
  } catch (e) {
    erro(e.message);
  }
};

function textoEtapa(e) {
  if (e.etapa === 'coloque_dedo') {
    if (e.captura === 1) return 'Encoste o dedo no leitor';
    if (e.captura === 2) return 'Encoste o mesmo dedo de novo';
    return 'Encoste mais uma vez, para conferir';
  }
  if (e.etapa === 'retire_dedo') return 'Retire o dedo';
  if (e.etapa === 'leitura_ruim') return 'Leitura ruim: apoie o dedo reto, no centro do vidro';
  return S.bio.msg;
}

function textoErro(e) {
  switch (e.codigo) {
    case 'dedo_ja_cadastrado': {
      const dono = dadoGuardado('alunosBio')?.find((x) => slotDoAluno(x.id) === e.evento?.slot);
      return dono ? `Essa digital já está cadastrada para ${dono.nome}.` : 'Essa digital já está cadastrada para outro aluno.';
    }
    case 'digitais_diferentes':
      return 'As leituras não combinam: use o mesmo dedo nas 3 leituras.';
    case 'verificacao_falhou':
      return 'Não foi possível confirmar a digital na 3ª leitura. Tente de novo, com o dedo reto.';
    case 'tempo_esgotado':
      return 'Tempo esgotado (20 s sem pôr ou tirar o dedo).';
    case 'cancelado':
      return 'Captura cancelada.';
    case 'sensor_ausente':
      return 'O sensor não responde: confira os fios do leitor.';
    case 'desconectado':
      return 'O leitor foi desconectado.';
    default:
      return 'Falhou: ' + (e.codigo ?? e.message);
  }
}

A.actions['pw-capturar'] = async () => {
  const b = S.bio;
  const a = alunoAtual();
  if (!a || !L.leitor || b.capturando) return;
  const slot = slotDoAluno(a.id);
  Object.assign(b, { capturando: true, caps: 0, erro: null, msg: 'Preparando o leitor…', template: null });
  A.render();
  let captura = 0;
  try {
    // A posição do próprio aluno fica livre (recadastro), para o leitor não
    // achar que o dedo "já é de alguém".
    await L.leitor.excluir(slot).catch(() => {});
    await L.leitor.cadastrar(slot, {
      sobrescrever: true,
      aoEtapa: (e) => {
        if (e.etapa === 'coloque_dedo') {
          captura = e.captura;
          b.caps = e.captura - 1;
        } else if (e.etapa === 'retire_dedo') {
          b.caps = captura;
        }
        b.msg = textoEtapa(e);
        A.render();
      },
    });
    b.template = await L.leitor.exportar(slot);
    Object.assign(b, { caps: 3, msg: 'Captura concluída' });
    L.leitor.feedback('ok').catch(() => {});
  } catch (e) {
    Object.assign(b, { caps: 0, msg: null, erro: textoErro(e) });
    if (e.codigo !== 'cancelado') L.leitor?.feedback('falha').catch(() => {});
  } finally {
    b.capturando = false;
    A.render();
  }
};

A.actions['pw-cancelar'] = () => L.leitor?.cancelar().catch(() => {});

A.actions['pw-salvar'] = async (el) => {
  const b = S.bio;
  el.disabled = true;
  try {
    const r = await api('POST', `/alunos/${b.alunoId}/biometria`, { template: b.template });
    toast(r.substituiu ? 'Biometria substituída' : 'Biometria cadastrada', r.nome);
    await atualizar('alunosBio', buscarAlunos);
    esquecer('usuarios', 'adminPainel');
    Object.assign(b, { step: 4, template: null, msg: null });
    A.render();
  } catch (e) {
    b.erro = e.message;
    el.disabled = false;
    A.render();
  }
};

// Saiu da tela no meio da captura: cancela no leitor.
A.after.push((rota) => {
  if (S.bio.capturando && rota !== 'admin/biometria') L.leitor?.cancelar().catch(() => {});
  if (rota === 'admin/biometria') reconectarLeitor();
});

