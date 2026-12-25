// Caixinha de música: "Noite Feliz" (Gruber, 1818, domínio público), tocada na hora
// com osciladores. Só começa se a pessoa tocar no botão.
export function criarMusica() {
  // [nota MIDI (0 = pausa), tempos de colcheia] em 6/8
  const A = [[67, 3], [69, 1], [67, 2], [64, 6]];
  const MELODIA = [
    ...A, ...A, [74, 4], [74, 2], [71, 6], [72, 4], [72, 2], [67, 6],
    ...[0, 1].flatMap(() => [[69, 4], [69, 2], [72, 3], [71, 1], [69, 2], ...A]),
    [74, 4], [74, 2], [77, 3], [74, 1], [71, 2], [72, 6], [76, 6],
    [72, 3], [67, 1], [64, 2], [67, 3], [65, 1], [62, 2], [60, 12],
  ];
  const BAIXO = [48, 48, 48, 48, 43, 43, 48, 48, 53, 53, 48, 48, 53, 53, 48, 48, 43, 43, 48, 48, 48, 43, 48, 48];
  const TEMPO = 0.3;
  let ac, saida, ligado = false, timer = 0, proxima = 0, n = 0, compasso = 0, inicio = 0;

  function toca(midi, quando, vol, dura) {
    const f = 440 * 2 ** ((midi - 69) / 12);
    for (const [mult, v, d] of [[1, 1, dura], [2, 0.35, dura * 0.6], [5.4, 0.08, 0.25]]) {
      const o = ac.createOscillator(), g = ac.createGain();
      o.frequency.value = f * mult;
      g.gain.setValueAtTime(0, quando);
      g.gain.linearRampToValueAtTime(vol * v, quando + 0.008);
      g.gain.exponentialRampToValueAtTime(0.0001, quando + d);
      o.connect(g).connect(saida);
      o.start(quando); o.stop(quando + d + 0.05);
    }
  }
  function agenda() {
    while (proxima < ac.currentTime + 0.5) {
      if (n === MELODIA.length) { n = 0; compasso = 0; inicio = proxima; }
      const [m, d] = MELODIA[n++];
      if (m) toca(m + 12, proxima, 0.16, 2.2);
      proxima += d * TEMPO;
      while (compasso < BAIXO.length && inicio + compasso * 6 * TEMPO < proxima) {
        const q = inicio + compasso * 6 * TEMPO, b = BAIXO[compasso++];
        [0, 7, 12].forEach((s, i) => toca(b + 12 + s, q + i * 2 * TEMPO, 0.06, 1.8));
      }
    }
  }
  function criar() {
    ac = new (window.AudioContext || window.webkitAudioContext)();
    saida = ac.createGain();
    saida.gain.value = 0;
    const eco = ac.createDelay(1), volta = ac.createGain();
    eco.delayTime.value = 0.33; volta.gain.value = 0.32;
    saida.connect(ac.destination);
    saida.connect(eco); eco.connect(volta); volta.connect(eco); volta.connect(ac.destination);
    proxima = inicio = ac.currentTime + 0.1;
  }
  const aplica = () => {
    const toca1 = ligado && !document.hidden;
    clearInterval(timer);
    if (toca1) { ac.resume(); agenda(); timer = setInterval(agenda, 200); }
    saida.gain.setTargetAtTime(toca1 ? 0.8 : 0, ac.currentTime, 0.2);
    if (!toca1) setTimeout(() => { if (!ligado || document.hidden) ac.suspend(); }, 700);
  };
  document.addEventListener('visibilitychange', () => { if (ac) aplica(); });
  return {
    alterna() {
      if (!ac) criar();
      ligado = !ligado;
      aplica();
      return ligado;
    },
  };
}
