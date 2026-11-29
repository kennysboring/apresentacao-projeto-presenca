// Transporte pelo plugin nativo `UsbSerial` (app Android com Capacitor).
//
// No Android não existe a Web Serial do Chrome: quem abre a USB é um plugin
// em Java (biblioteca usb-serial-for-android), no projeto Android do app
// (ver leitor/prova-android/). Este arquivo é só a ponte JS ↔ plugin. Os
// bytes atravessam a fronteira em base64.
//
// Mesmo contrato do TransporteWebSerial: abrir(), escrever(bytes), fechar(),
// aoReceber(bytes), aoFechar(motivo). O núcleo (leitor.js) não muda.

// Chips da porta UART/COM das placas ESP32-S3. A USB nativa (0x303A) fica de
// fora: é a porta dos logs, não a do protocolo.
export const DISPOSITIVOS_PADRAO = [
  { vendorId: 0x1a86 }, // WCH: CH343, CH340, CH9102
  { vendorId: 0x10c4 }, // Silicon Labs: CP210x
];

function bytesParaBase64(bytes) {
  let s = '';
  for (let i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
  return btoa(s);
}

function base64ParaBytes(texto) {
  const s = atob(texto);
  const bytes = new Uint8Array(s.length);
  for (let i = 0; i < s.length; i++) bytes[i] = s.charCodeAt(i);
  return bytes;
}

export class TransporteCapacitor {
  /**
   * @param {object} [opcoes]
   * @param {object} [opcoes.plugin] o plugin (padrão: Capacitor.registerPlugin('UsbSerial'))
   * @param {number} [opcoes.baudRate=115200]
   * @param {object[]} [opcoes.dispositivos] {vendorId, productId?} aceitos
   */
  constructor({ plugin, baudRate = 115200, dispositivos = DISPOSITIVOS_PADRAO } = {}) {
    this.plugin = plugin ?? globalThis.Capacitor?.registerPlugin?.('UsbSerial');
    this.baudRate = baudRate;
    this.dispositivos = dispositivos;
    this.aoReceber = () => {};
    this.aoFechar = () => {};
    this._ouvintes = [];
    this._fechando = false;
  }

  /** true dentro do app Android (Capacitor nativo). */
  static suportado() {
    return Boolean(globalThis.Capacitor?.isNativePlatform?.());
  }

  async abrir() {
    if (!this.plugin) throw new Error('plugin UsbSerial indisponível (fora do app Android?)');
    this._fechando = false;
    this._ouvintes = [
      await this.plugin.addListener('dados', (e) => this.aoReceber(base64ParaBytes(e.dados))),
      await this.plugin.addListener('desconectado', (e) => {
        if (!this._fechando) this.aoFechar(e?.motivo ?? 'desconectado');
      }),
    ];
    // Pede a permissão de USB (na 1ª vez) e abre com DTR/RTS desligados,
    // para o ESP32 não reiniciar.
    await this.plugin.abrir({ dispositivos: this.dispositivos, baudRate: this.baudRate });
  }

  escrever(bytes) {
    return this.plugin.escrever({ dados: bytesParaBase64(bytes) });
  }

  async fechar() {
    this._fechando = true;
    try {
      await this.plugin.fechar();
    } finally {
      for (const o of this._ouvintes) await o.remove();
      this._ouvintes = [];
    }
  }
}
