// A grade de frequência de uma turma (uma coluna por aula encerrada, uma
// linha por aluno), usada pelo professor e pela secretaria.
import { A, S, ic, esc, avatar, api, carregar, aguardando, dadoGuardado, barraFrequencia, baixarCsv, DIAS_CURTOS, dataCurta, dataBr, diaDaSemana } from './base.js';
import { botoesDeAlteracao } from './acoes-presenca.js';

S.ui.pwGrade = { periodo: 'ultimas' };

export const chaveDaGrade = (turmaId) => 'grade:' + turmaId;

/** O cartão da grade. turmas = [{id, nome}] para o seletor; rota = 'prof/relatorios' ou 'admin/relatorios'. */
export function cartaoDaGrade(turmaId, turmas, rota) {
  const c = carregar(chaveDaGrade(turmaId), () => api('GET', `/turmas/${turmaId}/grade`));
  const seletor = `<div class="field"><label for="g-t">Turma</label><select class="input" id="g-t" data-action-change="pw-grade-turma" data-rota="${rota}">${turmas.map((t) => `<option value="${t.id}" ${String(t.id) === String(turmaId) ? 'selected' : ''}>${esc(t.nome)}</option>`).join('')}</select></div>`;
  if (!c.dados) return `<section class="card"><div class="toolbar"><div class="filters">${seletor}</div></div></section>${aguardando(c)}`;
  const g = c.dados;

  // Período: últimas 14 aulas, todas, ou um mês
  const meses = [...new Set(g.aulas.map((a) => a.data.slice(0, 7)))];
  const per = S.ui.pwGrade.periodo;
  let indices = g.aulas.map((_, i) => i);
  if (per === 'ultimas') indices = indices.slice(-14);
  else if (per !== 'todas') indices = indices.filter((i) => g.aulas[i].data.startsWith(per));
  const nomeMes = (m) => new Date(m + '-15').toLocaleDateString('pt-BR', { month: 'long', year: 'numeric' });

  const cabecalho = indices.map((i) => { const a = g.aulas[i]; return `<th>${DIAS_CURTOS[diaDaSemana(a.data)]}<br>${dataCurta(a.data)}</th>`; }).join('');
  const linhas = g.alunos.map((l) => {
    const faltas = l.marcas.filter((m) => m.marca === 'F' || m.marca === 'J').length;
    const celulas = indices.map((i) => {
      const m = l.marcas[i];
      if (!m.marca) return '<td><span class="mk N">–</span></td>';
      return `<td><button class="mk ${m.marca}" style="border:0;cursor:pointer" title="${m.marca === 'J' ? esc(m.motivo) : 'Clique para justificar ou alterar'}"
        data-action="pw-marca" data-presenca="${m.presencaId}" data-marca="${m.marca}" data-nome="${esc(l.nome)}" data-data="${g.aulas[i].data}" data-motivo="${esc(m.motivo ?? '')}" data-volta="${chaveDaGrade(turmaId)}">${m.marca}</button></td>`;
    }).join('');
    return `<tr><td class="n"><span class="cell-user" style="min-width:0">${avatar(l.nome, 'sm')}<span>${esc(l.nome)}</span></span></td>${celulas}<td class="num"><b>${faltas}</b></td><td>${barraFrequencia(l.percentual)}</td></tr>`;
  }).join('');

  return `<section class="card">
    <div class="toolbar">
      <div class="filters">${seletor}
        <div class="field"><label for="g-p">Período</label><select class="input" id="g-p" data-action-change="pw-grade-periodo">
          <option value="ultimas" ${per === 'ultimas' ? 'selected' : ''}>Últimas 14 aulas</option>
          <option value="todas" ${per === 'todas' ? 'selected' : ''}>Todas as aulas (${g.aulas.length})</option>
          ${meses.map((m) => `<option value="${m}" ${per === m ? 'selected' : ''}>${nomeMes(m)}</option>`).join('')}</select></div>
      </div><span class="grow"></span>
      <div class="legend"><span><span class="mk P" style="width:22px;height:22px">P</span>Presente</span><span><span class="mk F" style="width:22px;height:22px">F</span>Falta</span><span><span class="mk J" style="width:22px;height:22px">J</span>Falta justificada</span></div>
      <button class="btn" data-action="pw-grade-csv" data-turma="${turmaId}">${ic('sheet')}Exportar planilha</button>
    </div>
    ${g.aulas.length
      ? `<div class="table-wrap"><table class="grade" style="width:100%"><thead><tr><th class="n">Aluno</th>${cabecalho}<th>Faltas</th><th>Frequência</th></tr></thead><tbody>${linhas}</tbody></table></div>
         <p class="muted" style="font-size:13.5px;margin:12px 4px 0">Só aulas com a chamada encerrada. Clique numa marca para justificar a falta ou alterar o registro (fica guardado com o motivo).</p>`
      : `<div class="card-b">${A.stateHTML('empty', 'Nenhuma aula encerrada', 'A grade aparece depois que a primeira chamada desta turma for encerrada.')}</div>`}
  </section>`;
}

A.actions['pw-grade-turma'] = (el) => A.go(`${el.dataset.rota}/${el.value}`);
A.actions['pw-grade-periodo'] = (el) => {
  S.ui.pwGrade.periodo = el.value;
  A.render();
};

A.actions['pw-marca'] = (el) => {
  const { presenca, marca, nome, data, motivo, volta } = el.dataset;
  const situacao = marca === 'P' ? 'PRESENTE' : 'AUSENTE';
  const titulo = { P: 'Presente', F: 'Falta', J: 'Falta justificada' }[marca];
  A.modal(`${A.modalHead(marca === 'P' ? 'checkC' : marca === 'J' ? 'fileCheck' : 'xC', `${esc(nome)}`, `${titulo} em ${dataBr(data)}`, marca === 'P' ? 'ok' : marca === 'J' ? 'just' : 'bad')}
    <div class="modal-b stack">${marca === 'J' ? `<div class="note">${ic('fileCheck', 'sm')}<div><b>Justificativa:</b> ${esc(motivo)}</div></div>` : ''}
      <div class="row wrap" style="gap:8px">${botoesDeAlteracao({ presencaId: presenca, situacao, justificada: marca === 'J', nome }, volta)}</div></div>
    <div class="modal-f"><button class="btn" data-action="close-modal">Fechar</button></div>`);
};

A.actions['pw-grade-csv'] = (el) => {
  const g = dadoGuardado(chaveDaGrade(el.dataset.turma));
  if (!g) return;
  const linhas = [['Aluno', 'Matrícula', ...g.aulas.map((a) => dataBr(a.data)), 'Frequência (%)']]
    .concat(g.alunos.map((l) => [l.nome, l.matricula, ...l.marcas.map((m) => m.marca ?? ''), l.percentual ?? '']));
  baixarCsv(`grade-${g.turma}-${g.disciplina}`.replace(/\s+/g, '-').toLowerCase(), linhas);
};
