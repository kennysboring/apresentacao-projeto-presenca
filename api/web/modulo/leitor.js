// Núcleo da comunicação com o leitor (ESP32-S3 + AS608).
// Protocolo: leitor/docs/protocolo.md (JSON, uma mensagem por linha).
//
// Não sabe nada de USB: fala com um "transporte" (WebSerial no Chrome,
// Capacitor no tablet, falso nos testes) que só abre, escreve bytes e avisa
// quando chegam bytes ou quando a conexão cai.
//
// Uso:
//   const leitor = new LeitorBiometrico(new TransporteWebSerial());
//   leitor.on('lendo', () => mostrar('Lendo digital…'));
//   leitor.on('leitura', (e) => console.log('slot', e.slot));
//   await leitor.conectar();               // abre e faz o handshake
//   await leitor.modo('leitura');
//   const dados = await leitor.exportar(12);

import { DecodificadorLinhas } from './linhas.js';

/** Tamanho máximo de linha aceito pelo firmware (bytes, sem o '\n'). */
export const MAX_LINHA = 2048;

/** Erro de um comando: código do protocolo (`slot_vazio`, ...) ou local. */
export class ErroLeitor extends Error {
  /**
   * @param {string} codigo ex.: 'slot_ocupado', 'sem_resposta', 'desconectado'
   * @param {object} [evento] o evento `erro` recebido, quando houver
   */
  constructor(codigo, evento = null) {
    super(evento?.cmd ? `${evento.cmd}: ${codigo}` : codigo);
    this.name = 'ErroLeitor';
    this.codigo = codigo;
    this.evento = evento;
  }
}

// Eventos que encerram um comando (a "resposta final").
const FINAIS = new Set(['pong', 'info', 'ok', 'template', 'erro']);

export class LeitorBiometrico {
  /**
   * @param {object} transporte  { abrir(), escrever(Uint8Array), fechar(), aoReceber, aoFechar }
   * @param {object} [opcoes]
   * @param {number} [opcoes.intervaloHandshakeMs=1000] entre os `info` do handshake
   * @param {number} [opcoes.limiteHandshakeMs=10000]   desiste do handshake
   * @param {number} [opcoes.limiteComandoMs=5000]      resposta de um comando
   * @param {number} [opcoes.limiteCadastroMs=110000]   cadastro inteiro (5 etapas de até 20 s)
   */
  constructor(transporte, opcoes = {}) {
    this.transporte = transporte;
    this.opcoes = {
      intervaloHandshakeMs: 1000,
      limiteHandshakeMs: 10000,
      limiteComandoMs: 5000,
      limiteCadastroMs: 110000,
      ...opcoes,
    };
    this._ouvintes = new Map();
    this._pendentes = new Map(); // id -> { cmd, resolve, reject, timer, aoEtapa }
    this._proximoId = 1;
    this._linhas = new DecodificadorLinhas();
    this._encoder = new TextEncoder();
    this._handshake = null;
    /** true depois do handshake, até desconectar. */
    this.pronto = false;
    /** Último `pronto`/`info` recebido. */
    this.estado = null;
  }

  // ---------------------------------------------------------------- eventos

  /**
   * Escuta um evento. Nomes: os `evt` do protocolo ('lendo', 'leitura', 'cadastro',
   * 'erro', 'sensor_voltou', ...), mais:
   *   'evento'          todo evento recebido
   *   'reiniciou'       chegou `pronto` depois do handshake (o leitor reiniciou)
   *   'desconectado'    a conexão caiu
   *   'linha_ignorada'  linha que não é evento JSON (ex.: texto de boot do ESP32)
   *   'enviado'         linha enviada (para depuração)
   * @returns {() => void} função que para de escutar
   */
  on(nome, fn) {
    if (!this._ouvintes.has(nome)) this._ouvintes.set(nome, new Set());
    this._ouvintes.get(nome).add(fn);
    return () => this.off(nome, fn);
  }

  off(nome, fn) {
    this._ouvintes.get(nome)?.delete(fn);
  }

  _emitir(nome, dados) {
    for (const fn of this._ouvintes.get(nome) ?? []) {
      try {
        fn(dados);
      } catch (e) {
        console.error(`[leitor] erro num ouvinte de '${nome}':`, e);
      }
    }
  }

  // ---------------------------------------------------------------- conexão

  /**
   * Abre o transporte e faz o handshake: manda `info` a cada 1 s até chegar
   * `pronto` ou `info`.
   * @returns {Promise<object>} o estado do leitor (campos do `info`)
   */
  async conectar() {
    this._linhas.reiniciar();
    this.transporte.aoReceber = (bytes) => this._receber(bytes);
    this.transporte.aoFechar = (motivo) => this._caiu(motivo);
    await this.transporte.abrir();

    // O lixo que às vezes chega ao abrir a porta vira uma linha à parte.
    await this.transporte.escrever(this._encoder.encode('\n'));

    return new Promise((resolve, reject) => {
      const tentar = () => this._escreverLinha({ cmd: 'info' }).catch(() => {});
      const fim = (erro, estado) => {
        clearInterval(this._handshake.intervalo);
        clearTimeout(this._handshake.limite);
        this._handshake = null;
        if (erro) reject(erro);
        else resolve(estado);
      };
      this._handshake = {
        fim,
        intervalo: setInterval(tentar, this.opcoes.intervaloHandshakeMs),
        limite: setTimeout(() => fim(new ErroLeitor('sem_resposta')), this.opcoes.limiteHandshakeMs),
      };
      tentar();
    });
  }

  async desconectar() {
    this._encerrar(new ErroLeitor('desconectado'));
    await this.transporte.fechar();
  }

  _caiu(motivo) {
    this._encerrar(new ErroLeitor('desconectado'));
    this._emitir('desconectado', motivo);
  }

  _encerrar(erro) {
    this.pronto = false;
    if (this._handshake) this._handshake.fim(erro);
    this._rejeitarPendentes(erro);
  }

  _rejeitarPendentes(erro) {
    for (const [id, p] of this._pendentes) {
      clearTimeout(p.timer);
      this._pendentes.delete(id);
      p.reject(erro);
    }
  }

  // ---------------------------------------------------------------- recepção

  _receber(bytes) {
    for (const linha of this._linhas.alimentar(bytes)) {
      this._tratarLinha(linha);
    }
  }

  _tratarLinha(linha) {
    let evento;
    try {
      evento = JSON.parse(linha);
    } catch {
      this._emitir('linha_ignorada', linha);
      return;
    }
    if (evento === null || typeof evento !== 'object' || typeof evento.evt !== 'string') {
      this._emitir('linha_ignorada', linha);
      return;
    }

    if (evento.evt === 'pronto' || evento.evt === 'info') {
      this.estado = evento;
    }
    // `estado.sensor_ok` acompanha os avisos espontâneos do sensor.
    if (this.estado && evento.evt === 'erro' && evento.codigo === 'sensor_ausente' && evento.id === undefined) {
      this.estado = { ...this.estado, sensor_ok: false };
    }
    if (this.estado && evento.evt === 'sensor_voltou') {
      this.estado = { ...this.estado, sensor_ok: true };
    }
    if (evento.evt === 'pronto' && this.pronto) {
      // O ESP32 reiniciou: comandos em andamento se perderam.
      this._rejeitarPendentes(new ErroLeitor('reiniciou'));
      this._emitir('reiniciou', evento);
    }
    if (this._handshake && (evento.evt === 'pronto' || evento.evt === 'info')) {
      this.pronto = true;
      this._handshake.fim(null, evento);
    }

    this._resolverPendente(evento);
    this._emitir('evento', evento);
    this._emitir(evento.evt, evento);
  }

  _resolverPendente(evento) {
    if (typeof evento.id !== 'number') return;
    const p = this._pendentes.get(evento.id);
    if (!p) return;

    if (evento.evt === 'cadastro' && evento.etapa !== 'concluido') {
      p.aoEtapa?.(evento);
      return;
    }
    if (evento.evt !== 'cadastro' && !FINAIS.has(evento.evt)) return;

    clearTimeout(p.timer);
    this._pendentes.delete(evento.id);
    if (evento.evt === 'erro') p.reject(new ErroLeitor(evento.codigo, evento));
    else p.resolve(evento);
  }

  // ---------------------------------------------------------------- envio

  async _escreverLinha(objeto) {
    const texto = JSON.stringify(objeto);
    const bytes = this._encoder.encode(texto + '\n');
    if (bytes.length - 1 > MAX_LINHA) throw new ErroLeitor('linha_longa');
    await this.transporte.escrever(bytes);
    this._emitir('enviado', texto);
  }

  _novoId() {
    const id = this._proximoId;
    this._proximoId = id >= 0x7fffffff ? 1 : id + 1;
    return id;
  }

  /**
   * Manda um comando e espera a resposta final.
   * @param {string} cmd
   * @param {object} [campos]
   * @param {object} [extra] { limiteMs, aoEtapa }
   * @returns {Promise<object>} o evento de resposta; rejeita com ErroLeitor
   */
  enviarComando(cmd, campos = {}, { limiteMs = this.opcoes.limiteComandoMs, aoEtapa } = {}) {
    if (!this.pronto) return Promise.reject(new ErroLeitor('desconectado'));
    const id = this._novoId();
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this._pendentes.delete(id);
        reject(new ErroLeitor('sem_resposta'));
      }, limiteMs);
      this._pendentes.set(id, { cmd, resolve, reject, timer, aoEtapa });
      this._escreverLinha({ cmd, ...campos, id }).catch((e) => {
        clearTimeout(timer);
        this._pendentes.delete(id);
        reject(e instanceof ErroLeitor ? e : new ErroLeitor('falha_envio'));
      });
    });
  }

  /** Só para testes com o simulador (s12, n, d...): manda o texto como está. */
  async enviarLinhaBruta(texto) {
    await this.transporte.escrever(this._encoder.encode(texto + '\n'));
    this._emitir('enviado', texto);
  }

  // ---------------------------------------------------------------- comandos

  ping() {
    return this.enviarComando('ping');
  }

  async info() {
    return this.enviarComando('info');
  }

  /** @param {'leitura'|'pausa'} valor */
  modo(valor) {
    return this.enviarComando('modo', { valor });
  }

  /** @param {'ok'|'falha'} valor */
  feedback(valor) {
    return this.enviarComando('feedback', { valor });
  }

  /**
   * Cadastra um dedo em 3 leituras: as duas primeiras formam o template e a
   * 3ª (`captura: 3`) é um teste de reconhecimento (leitor/docs/decisoes.md, D1).
   * `aoEtapa` recebe cada evento `cadastro` intermediário (coloque_dedo,
   * retire_dedo, leitura_ruim) para a tela orientar o aluno.
   * @returns {Promise<object>} o evento `cadastro` com etapa `concluido`
   */
  cadastrar(slot, { sobrescrever = false, aoEtapa } = {}) {
    const campos = sobrescrever ? { slot, sobrescrever: true } : { slot };
    return this.enviarComando('cadastrar', campos, { limiteMs: this.opcoes.limiteCadastroMs, aoEtapa });
  }

  cancelar() {
    return this.enviarComando('cancelar');
  }

  excluir(slot) {
    return this.enviarComando('excluir', { slot });
  }

  limpar() {
    return this.enviarComando('limpar');
  }

  /** @returns {Promise<string>} o template CIFRADO em base64 (1064 caracteres; o app não consegue abrir) */
  async exportar(slot) {
    const evento = await this.enviarComando('exportar', { slot });
    return evento.dados;
  }

  /** @param {string} dados template cifrado em base64, como veio do `exportar`/da API */
  importar(slot, dados) {
    return this.enviarComando('importar', { slot, dados });
  }
}
