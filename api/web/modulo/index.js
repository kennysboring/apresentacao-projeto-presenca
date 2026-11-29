// Módulo de comunicação com o leitor biométrico (ESP32-S3 + AS608).
// Transportes: Web Serial (Chrome no PC), Capacitor (app Android) e falso (testes).

export { LeitorBiometrico, ErroLeitor, MAX_LINHA } from './leitor.js';
export { DecodificadorLinhas } from './linhas.js';
export { TransporteWebSerial, FILTROS_PADRAO } from './transporte-webserial.js';
export { TransporteCapacitor, DISPOSITIVOS_PADRAO } from './transporte-capacitor.js';
export { TransporteFalso } from './transporte-falso.js';
