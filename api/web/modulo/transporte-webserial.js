// Transporte pela Web Serial API (Chrome/Edge no PC).
// Só funciona em página servida por http://localhost ou https, e a escolha
// da porta precisa vir de um clique do usuário.

// Chips da porta UART/COM das placas ESP32-S3. A USB nativa (0x303A) fica
// de fora de propósito: ela é a porta dos logs, não a do protocolo.
export const FILTROS_PADRAO = [
  { usbVendorId: 0x1a86 }, // WCH: CH343, CH340, CH9102
  { usbVendorId: 0x10c4 }, // Silicon Labs: CP210x
];

export class TransporteWebSerial {
  /**
   * @param {object} [opcoes]
   * @param {object[]} [opcoes.filtros] filtros do seletor de porta ([] = todas)
   * @param {number} [opcoes.baudRate=115200]
   */
  constructor({ filtros = FILTROS_PADRAO, baudRate = 115200 } = {}) {
    this.filtros = filtros;
    this.baudRate = baudRate;
    this.porta = null;
    this.aoReceber = () => {};
    this.aoFechar = () => {};
    this._leitor = null;
    this._fechando = false;
    this._filaEscrita = Promise.resolve();
  }

  static suportado() {
    return typeof navigator !== 'undefined' && 'serial' in navigator;
  }

  /** Abre o seletor de porta do Chrome (precisa de um clique do usuário). */
  async escolherPorta() {
    this.porta = await navigator.serial.requestPort({ filters: this.filtros });
    return this.porta;
  }

  async abrir() {
    if (!this.porta) await this.escolherPorta();
    this._fechando = false;
    await this.porta.open({ baudRate: this.baudRate, bufferSize: 4096 });
    // DTR/RTS ligam no EN/BOOT do ESP32: desligados, a placa não reinicia.
    await this.porta.setSignals({ dataTerminalReady: false, requestToSend: false });
    this._lerSempre();
  }

  async _lerSempre() {
    while (this.porta?.readable && !this._fechando) {
      this._leitor = this.porta.readable.getReader();
      try {
        for (;;) {
          const { value, done } = await this._leitor.read();
          if (done) break;
          if (value?.length) this.aoReceber(value);
        }
      } catch (e) {
        // Erro de leitura: em geral o cabo saiu. Sai do laço abaixo.
        if (!this._fechando) console.warn('[webserial] leitura falhou:', e);
        break;
      } finally {
        this._leitor.releaseLock();
        this._leitor = null;
      }
    }
    if (!this._fechando) this.aoFechar('desconectado');
  }

  /** Escritas em fila: a Web Serial não aceita dois escritores ao mesmo tempo. */
  escrever(bytes) {
    const tarefa = this._filaEscrita.then(async () => {
      const escritor = this.porta.writable.getWriter();
      try {
        await escritor.write(bytes);
      } finally {
        escritor.releaseLock();
      }
    });
    this._filaEscrita = tarefa.catch(() => {});
    return tarefa;
  }

  async fechar() {
    this._fechando = true;
    try {
      await this._leitor?.cancel();
    } catch {
      /* já fechado */
    }
    await this._filaEscrita;
    try {
      await this.porta?.close();
    } catch {
      /* já fechada */
    }
  }
}
