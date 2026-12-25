// Formas que as luzes desenham: cada uma devolve a posição e a cor de N pontos.
import { TAU, sorteio, rgb } from './base.js?v=10';

export function criarFormas(N) {
  let asp = 1;
  let cache = {};
  const OURO = rgb('#ffc84a'), CLARO = rgb('#fff1cc'), AZUL = rgb('#8fb8ff'), ROSA = rgb('#ff9fb4'), VERM = rgb('#ff5340'), VERDE = rgb('#3fbf78');
  const paleta = (r) => (r < 0.55 ? OURO : r < 0.85 ? CLARO : AZUL);

  function letras(txt, fonte = '600') {
    const c = document.createElement('canvas');
    const L = 900, A = 340;
    c.width = L; c.height = A;
    const x = c.getContext('2d', { willReadFrequently: true });
    let f = 300;
    x.font = `${fonte} ${f}px "Cormorant Garamond", Georgia, serif`;
    f = Math.min(300, (f * (L - 40)) / x.measureText(txt).width);
    x.font = `${fonte} ${f}px "Cormorant Garamond", Georgia, serif`;
    x.textAlign = 'center'; x.textBaseline = 'middle';
    x.fillText(txt, L / 2, A / 2);
    const d = x.getImageData(0, 0, L, A).data;
    const ok = [];
    for (let j = 0; j < A; j += 2) for (let i = 0; i < L; i += 2) if (d[(j * L + i) * 4 + 3] > 120) ok.push(i, j);
    const larg = Math.min(asp * 1.86, 2.6); // largura na tela
    return (r) => {
      const k = Math.floor(r() * (ok.length / 2)) * 2;
      return [((ok[k] + r() * 2) / L - 0.5) * larg, (0.5 - (ok[k + 1] + r() * 2) / A) * larg * (A / L), (r() - 0.5) * 0.05];
    };
  }
  const esfera = (r, raio) => {
    const u = r() * 2 - 1, a = r() * TAU, s = Math.sqrt(1 - u * u);
    return [Math.cos(a) * s * raio, u * raio, Math.sin(a) * s * raio];
  };
  // raio que cabe na tela, em pé ou deitada
  const cabe = (m) => Math.min(m, asp * m * 1.35);

  const formas = {
    poeira: () => (r) => [[(r() - 0.5) * 5 * Math.max(asp, 0.8), (r() - 0.5) * 4, (r() - 0.5) * 4 - 0.5], paleta(r())],
    anel: () => { const R = cabe(0.62); return (r) => { const a = r() * TAU, g = r() ** 3 * 0.09, h = r() * TAU; const q = R + Math.cos(h) * g; return [[Math.cos(a) * q, Math.sin(a) * q, Math.sin(h) * g], paleta(r())]; }; },
    pauta: () => (r) => { const k = Math.floor(r() * 5); return [[(r() - 0.5) * 3 * asp, (k - 2) * 0.1 + (r() - 0.5) * 0.006, (k - 2) * 0.05], paleta(r())]; },
    infinito: () => { const R = Math.min(asp * 0.86, 1.05); return (r) => { const a = r() * TAU, d = 1 + Math.sin(a) ** 2, g = () => (r() - 0.5) * (r() < 0.3 ? 0.16 : 0.045); return [[(R * Math.cos(a)) / d + g(), (R * 1.15 * Math.sin(a) * Math.cos(a)) / d + g(), Math.sin(a) * 0.35 + g()], a < Math.PI ? OURO : r() < 0.4 ? CLARO : AZUL]; }; },
    explosao: () => (r) => [esfera(r, 1.6 + r() * 2.6), paleta(r())],
    gaiola: () => { const R = cabe(0.74); return (r) => { const k = Math.floor(r() * 4), a = r() * TAU, i = (k * Math.PI) / 4; const x = Math.cos(a) * R, y = Math.sin(a) * R; return [[x * Math.cos(i), y, x * Math.sin(i) + (r() - 0.5) * 0.02], k % 2 ? AZUL : OURO]; }; },
    estrela: () => (r) => {
      if (r() < 0.3) { const p = esfera(r, r() ** 2 * 0.14); return [p, CLARO]; }
      const k = Math.floor(r() * 8), a = (k * Math.PI) / 4, L = k % 2 ? 0.17 : k === 6 ? 0.68 : 0.42, u = r() ** 1.7;
      const w = (r() - 0.5) * 0.05 * (1 - u);
      return [[Math.cos(a) * u * L - Math.sin(a) * w, Math.sin(a) * u * L + Math.cos(a) * w, (r() - 0.5) * 0.03], u < 0.4 ? CLARO : OURO];
    },
    cruz: () => (r) => { const v = r() < 0.66; const g = () => (r() - 0.5) * 0.055; return [v ? [g(), 0.62 - r() * 1.25, g()] : [(r() - 0.5) * 0.72, 0.26 + g(), g()], r() < 0.6 ? CLARO : OURO]; },
    galaxia: () => (r) => {
      if (r() < 0.16) return [esfera(r, r() ** 1.5 * 0.13), CLARO];
      const u = r() ** 0.75, k = Math.floor(r() * 3), a = (k * TAU) / 3 + u * 4.6 + (r() - 0.5) * 0.55, R = 0.12 + u * 1.25;
      return [[Math.cos(a) * R, (r() - 0.5) * 0.09 * (1.2 - u), Math.sin(a) * R], u < 0.35 ? CLARO : u < 0.7 ? OURO : r() < 0.5 ? AZUL : ROSA];
    },
    fogos: () => {
      const r1 = sorteio(9);
      const B = Array.from({ length: 7 }, (_, i) => ({
        x: ((((i * 3) % 7) + 0.5) / 7 - 0.5) * 1.75 * Math.min(asp, 1.7), y: -0.42 + ((i * 5) % 7) * 0.2, z: -r1() * 0.5,
        R: cabe(0.24 + r1() * 0.16), c: [OURO, VERM, AZUL, CLARO, ROSA, VERDE, OURO][i],
        raios: Array.from({ length: 46 }, () => esfera(r1, 1)),
      }));
      return (r) => { // cada estouro é um feixe de raios, mais denso na ponta
        const b = B[Math.floor(r() * 7)], d = b.raios[Math.floor(r() * 46)], u = Math.sqrt(r()) * b.R;
        return [[d[0] * u + b.x, d[1] * u + b.y - 0.35 * u * u, d[2] * u + b.z], u < b.R * 0.4 ? CLARO : b.c];
      };
    },
    arvore: () => (r) => {
      const q = r();
      if (q < 0.08) { // estrela no topo
        // girada em torno do eixo, para brilhar de qualquer lado
        const a = r() * TAU, w = Math.cos(a * 2.5) ** 2, R = (0.04 + 0.11 * w ** 3) * Math.sqrt(r()), g = Math.floor(r() * 4) * (Math.PI / 4);
        return [[Math.sin(a) * R * Math.cos(g), 0.92 + Math.cos(a) * R, Math.sin(a) * R * Math.sin(g)], CLARO];
      }
      const h = 1 - Math.sqrt(r()), R = (1 - h) * 0.6 + 0.015, y = -0.78 + h * 1.6;
      if (q < 0.55) { const a = h * TAU * 7.5; const j = (r() - 0.5) * 0.035; return [[Math.cos(a) * (R + j), y + (r() - 0.5) * 0.028, Math.sin(a) * (R + j)], r() < 0.7 ? OURO : CLARO]; }
      const a = r() * TAU, dentro = Math.sqrt(r());
      if (q < 0.62) { const s = Math.floor(r() * 40); const hh = 1 - Math.sqrt((s + 0.5) / 40), RR = (1 - hh) * 0.62, aa = s * 2.4; const p = esfera(r, 0.026); return [[Math.cos(aa) * RR + p[0], -0.78 + hh * 1.6 + p[1], Math.sin(aa) * RR + p[2]], s % 3 ? VERM : AZUL]; }
      return [[Math.cos(a) * R * dentro, y - (1 - dentro) * 0.02, Math.sin(a) * R * dentro], VERDE];
    },
  };
  // Ampulheta: os mesmos pontos de vidro nas duas versões; só a areia muda de lado.
  const vidro = (r) => { const y = r() * 2 - 1, a = r() * TAU, R = 0.045 + 0.4 * Math.abs(y) ** 1.25 * (1 - 0.25 * Math.abs(y) ** 6); return [Math.cos(a) * R, y * 0.68, Math.sin(a) * R]; };
  const ampulheta = (cheia) => () => (r) => {
    const q = r();
    if (q < 0.36) return [vidro(r), AZUL];
    if (q < 0.44) { const a = r() * TAU, R = 0.36 * Math.sqrt(r()), s = r() < 0.5 ? 1 : -1; return [[Math.cos(a) * R, 0.7 * s, Math.sin(a) * R], OURO]; }
    const u = r(), a = r() * TAU, v = Math.sqrt(r());
    const alto = 0.09 + 0.43 * Math.cbrt(u); // cone de cima
    const Ra = (0.03 + 0.36 * (alto / 0.68) ** 1.25) * v;
    const hb = 1 - Math.cbrt(u), Rb = 0.33 * (1 - hb) * v;
    const p = cheia ? [Math.cos(a) * Rb, -0.66 + hb * 0.4, Math.sin(a) * Rb] : [Math.cos(a) * Ra, alto, Math.sin(a) * Ra];
    return [p, r() < 0.7 ? OURO : CLARO];
  };
  formas.areia0 = ampulheta(false);
  formas.areia1 = ampulheta(true);

  function forma(nome) {
    if (cache[nome]) return cache[nome];
    const r = sorteio(4242);
    let gera;
    if (nome.startsWith('txt:')) { const l = letras(nome.slice(4)); gera = (q) => [l(q), q() < 0.6 ? CLARO : OURO]; }
    else gera = formas[nome]();
    const p = new Float32Array(N * 3), c = new Float32Array(N * 3);
    for (let i = 0; i < N; i++) {
      const [q, k] = gera(r);
      p.set(q, i * 3);
      c[i * 3] = k[0] / 255; c[i * 3 + 1] = k[1] / 255; c[i * 3 + 2] = k[2] / 255;
    }
    return (cache[nome] = { p, c });
  }

  // chamada sem valor só refaz as formas (as letras dependem da fonte carregada)
  return { forma, ajusta(a = asp) { asp = a; cache = {}; } };
}
