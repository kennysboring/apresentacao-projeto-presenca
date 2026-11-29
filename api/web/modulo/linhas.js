// Junta os pedaços de bytes que chegam da serial em linhas de texto.
//
// - Decodifica UTF-8 em fluxo: um caractere partido entre dois pedaços
//   (ex.: o "ç", que tem 2 bytes) é montado certo.
// - Remove o '\r' antes do '\n' e ignora linhas vazias.
// - Uma "linha" sem '\n' que passa de `maxCaracteres` (lixo, ou porta no
//   baud errado) é descartada até o próximo '\n', para não crescer sem fim.

export class DecodificadorLinhas {
  /** @param {number} maxCaracteres */
  constructor(maxCaracteres = 4096) {
    this.maxCaracteres = maxCaracteres;
    this._decoder = new TextDecoder('utf-8');
    this._resto = '';
    this._descartando = false;
    /** Quantas linhas longas demais foram jogadas fora. */
    this.descartadas = 0;
  }

  /**
   * @param {Uint8Array} bytes pedaço recebido
   * @returns {string[]} linhas completas (sem '\r\n')
   */
  alimentar(bytes) {
    const texto = this._resto + this._decoder.decode(bytes, { stream: true });
    const partes = texto.split('\n');
    this._resto = partes.pop(); // o que vem depois do último '\n' (pode ser '')

    const linhas = [];
    for (let p of partes) {
      if (this._descartando) {
        this._descartando = false; // a linha longa terminou aqui
        continue;
      }
      if (p.endsWith('\r')) p = p.slice(0, -1);
      if (p.length > 0) linhas.push(p);
    }

    if (this._resto.length > this.maxCaracteres) {
      this._resto = '';
      if (!this._descartando) this.descartadas++;
      this._descartando = true;
    }
    return linhas;
  }

  /** Esquece o que estava pela metade (ex.: depois de reconectar). */
  reiniciar() {
    this._decoder = new TextDecoder('utf-8');
    this._resto = '';
    this._descartando = false;
  }
}
