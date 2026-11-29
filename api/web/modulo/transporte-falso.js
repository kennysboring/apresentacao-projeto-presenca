// Transporte falso para testes: nada de USB.
// O teste "recebe" bytes como se viessem do ESP32 e confere o que foi escrito.

export class TransporteFalso {
  constructor() {
    this.aberto = false;
    this.aoReceber = () => {};
    this.aoFechar = () => {};
    /** Linhas escritas pelo app (sem o '\n'), em ordem. */
    this.escritas = [];
    /** Chamada a cada linha escrita; o teste pode responder por aqui. */
    this.aoEscreverLinha = null;
    this._decoder = new TextDecoder();
    this._resto = '';
  }

  async abrir() {
    this.aberto = true;
  }

  async fechar() {
    this.aberto = false;
  }

  async escrever(bytes) {
    if (!this.aberto) throw new Error('transporte fechado');
    const partes = (this._resto + this._decoder.decode(bytes, { stream: true })).split('\n');
    this._resto = partes.pop();
    for (const linha of partes) {
      this.escritas.push(linha);
      this.aoEscreverLinha?.(linha);
    }
  }

  /** Simula bytes chegando do ESP32. Aceita texto ou Uint8Array. */
  receber(dados) {
    this.aoReceber(typeof dados === 'string' ? new TextEncoder().encode(dados) : dados);
  }

  /** Simula o cabo saindo. */
  cair() {
    this.aberto = false;
    this.aoFechar('desconectado');
  }

  /** Linhas escritas que são JSON, já como objetos. */
  comandos() {
    return this.escritas.filter((l) => l.startsWith('{')).map((l) => JSON.parse(l));
  }
}
