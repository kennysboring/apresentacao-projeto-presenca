// Justificar uma falta e alterar uma presença depois do encerramento.
// Usado no painel da chamada (professor.js) e na grade dos relatórios (relatorios.js).
// Os botões levam: data-presenca (id), data-nome (aluno) e data-volta (o dado a recarregar).
import { A, ic, esc, toast, api, esquecer, mostrarErro } from './base.js';

A.actions['pw-justificar'] = (el) => {
  const { presenca, nome, volta } = el.dataset;
  A.modal(`${A.modalHead('fileCheck', 'Justificar falta', esc(nome), 'just')}
    <form data-form="pw-justificativa" data-presenca="${presenca}" data-volta="${esc(volta)}"><div class="modal-b stack">
      <div class="note">${ic('info', 'sm')}<div>A ausência <b>continua no histórico</b>. A justificativa fica ao lado dela, com o seu nome (RN09, RN10).</div></div>
      <div class="field"><label for="j-m">Motivo</label><textarea class="input" id="j-m" name="motivo" placeholder="Ex.: atestado médico apresentado pelo responsável"></textarea></div>
      <label class="check"><input type="checkbox" name="abona"> Abonar a falta (conta como presença na frequência; só nos casos previstos em lei)</label>
      <div id="j-err"></div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn primary" type="submit">${ic('fileCheck', 'sm')}Registrar justificativa</button></div></form>`);
};

A.forms['pw-justificativa'] = async (f) => {
  try {
    await api('POST', `/presencas/${f.dataset.presenca}/justificativa`, { motivo: f.elements.motivo.value, abona: f.elements.abona.checked });
    A.closeModal();
    toast('Falta justificada', 'A ausência continua no histórico, com a justificativa');
    esquecer(f.dataset.volta);
    A.render();
  } catch (e) {
    mostrarErro('j-err', e.message);
  }
};

A.actions['pw-alterar'] = (el) => {
  const { presenca, nome, para, volta } = el.dataset;
  const texto = para === 'PRESENTE' ? 'presente' : 'ausente';
  A.modal(`${A.modalHead('pen', `Marcar como ${texto}`, esc(nome), 'warn')}
    <form data-form="pw-alteracao" data-presenca="${presenca}" data-para="${para}" data-volta="${esc(volta)}"><div class="modal-b stack">
      <div class="note warn">${ic('alert', 'sm')}<div>A chamada já foi encerrada. A alteração exige motivo e fica registrada com o valor anterior (RN06).</div></div>
      <div class="field"><label for="a-m">Motivo da alteração</label><textarea class="input" id="a-m" name="motivo" placeholder="Ex.: aluno chegou atrasado com autorização da coordenação"></textarea></div>
      <div id="a-err"></div></div>
    <div class="modal-f"><button type="button" class="btn" data-action="close-modal">Cancelar</button><button class="btn primary" type="submit">${ic('check', 'sm')}Salvar alteração</button></div></form>`);
};

A.forms['pw-alteracao'] = async (f) => {
  try {
    await api('POST', `/presencas/${f.dataset.presenca}/alteracao`, { situacao: f.dataset.para, motivo: f.elements.motivo.value });
    A.closeModal();
    toast('Registro alterado', 'O valor anterior ficou guardado no histórico de alterações');
    esquecer(f.dataset.volta);
    A.render();
  } catch (e) {
    mostrarErro('a-err', e.message);
  }
};

/** Os botões de ação para uma presença de chamada encerrada. */
export function botoesDeAlteracao({ presencaId, situacao, justificada, nome }, volta) {
  if (!presencaId) return '';
  const dados = `data-presenca="${presencaId}" data-nome="${esc(nome)}" data-volta="${esc(volta)}"`;
  if (situacao === 'PRESENTE') {
    return `<button class="btn sm ghost" data-action="pw-alterar" data-para="AUSENTE" ${dados}>${ic('x', 'sm')}Marcar ausente</button>`;
  }
  return `${justificada ? '' : `<button class="btn sm" data-action="pw-justificar" ${dados}>${ic('fileCheck', 'sm')}Justificar</button>`}<button class="btn sm ghost" data-action="pw-alterar" data-para="PRESENTE" ${dados}>${ic('check', 'sm')}Marcar presente</button>`;
}
