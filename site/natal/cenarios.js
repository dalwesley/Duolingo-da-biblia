// Cenários desenhados em 2D: céu, árvore das estações, sol, Belém, ramo, calendário.
import { TAU, clamp, mix, seg, suave, sai, entra, rgb, cor, sorteio, lista } from './base.js?v=10';

export function criarCenarios(cx) {
  const V = { W: 1, H: 1, HL: 1, k: 1, HY: 1 };
  const rnd = sorteio(25122026);
  const SERIF = '"Cormorant Garamond", Georgia, serif';
  const ESTACOES = ['#f3a0b5', '#ffc93c', '#e07b3f', '#a9d4ff']; // primavera, verão, outono, inverno
  const estrelas = lista(230, () => ({ r: Math.sqrt(rnd()) * 1.25, a: rnd() * TAU, s: 0.5 + rnd() ** 3 * 1.6, f: rnd() * TAU, c: rnd() }));
  const flocos = lista(70, () => ({ x: rnd(), y: rnd(), z: 0.35 + rnd() * 0.65, f: rnd() * TAU }));
  const casas = lista(46, (i) => ({ x: -2300 + i * 66 + rnd() * 26, w: 46 + rnd() * 46, h: 34 + rnd() * 62, cupula: rnd() < 0.24, j: lista(1 + Math.floor(rnd() * 3), () => [0.15 + rnd() * 0.6, 0.2 + rnd() * 0.4]) }));
  const flores = lista(320, () => ({ x: 560 + rnd() * 7200, h: 26 + rnd() * 74, y: rnd() * 54, r: 6 + rnd() * 9, c: ['#ffffff', '#f7bb01', '#e8604c', '#f3a0b5', '#fff0c2'][Math.floor(rnd() * 5)], t: rnd(), f: rnd() * TAU })).sort((a, b) => a.y - b.y);

  function brilho(x, y, r, c, al) {
    if (al <= 0.004 || r <= 0) return;
    const g = cx.createRadialGradient(x, y, 0, x, y, r);
    g.addColorStop(0, `rgba(${c},${al})`);
    g.addColorStop(0.3, `rgba(${c},${al * 0.38})`);
    g.addColorStop(1, `rgba(${c},0)`);
    cx.fillStyle = g;
    cx.fillRect(x - r, y - r, r * 2, r * 2);
  }

  function ceu([a, b, c]) {
    const g = cx.createLinearGradient(0, 0, 0, V.HL);
    g.addColorStop(0, a); g.addColorStop(0.5, b); g.addColorStop(0.9, c);
    cx.globalAlpha = 1;
    cx.fillStyle = g;
    cx.fillRect(0, 0, V.W, V.HL);
  }

  function estrelar(giro, rastro, al, t, sobeY = 0) {
    if (al <= 0.01) return;
    const { W, H, HL } = V;
    const raio = Math.hypot(W / 2, HL / 2);
    cx.lineCap = 'round';
    for (const e of estrelas) {
      const r = e.r * raio, a = e.a + giro;
      cx.globalAlpha = al * (0.6 + 0.4 * Math.sin(t * 1.4 + e.f)) * (0.3 + e.s * 0.3);
      cx.strokeStyle = e.c < 0.2 ? '#ffe2a1' : e.c < 0.4 ? '#a9c8ff' : '#ffffff';
      cx.lineWidth = e.s;
      cx.beginPath();
      cx.arc(W / 2, H / 2 + sobeY * e.s * 0.4, r, a - Math.max(rastro, 0.6 / Math.max(r, 1)), a);
      cx.stroke();
    }
    cx.globalAlpha = 1;
  }

  function anel(m, giro, al, RY, R) {
    const { W, H, HY, k } = V;
    if (al <= 0 ) return;
    const teta = Math.max(Math.PI * (1 - m), 0.0001);
    const comp = mix(TAU * R, W * 1.5, suave(m));
    const r = comp / (2 * teta);
    const base = mix(RY + R, HY, suave(m));
    const N = 160;
    const pt = (u) => [W / 2 + r * Math.sin(u * teta), base - r * (1 - Math.cos(u * teta))];
    cx.lineCap = 'butt';
    for (const [lw, a] of [[13, 0.09], [6, 0.2], [2.2, 1]]) {
      cx.lineWidth = lw * Math.max(k, 0.7);
      for (let i = 0; i < N; i++) {
        const u = -1 + (2 * i) / N;
        const [x1, y1] = pt(u);
        const [x2, y2] = pt(Math.min(u + 2 / N, 1));
        // cada quarto do anel é uma estação do Brasil, presa aos seus meses
        const q = ((((giro / TAU) * 4 - (u + 1) * 2 + 4 / 3) % 4) + 4) % 4;
        const iq = Math.floor(q);
        const c = cor(ESTACOES[iq], ESTACOES[(iq + 1) % 4], suave(seg(q - iq, 0.6, 1)));
        cx.globalAlpha = al * a * (m > 0 ? 1 - m : 1);
        cx.strokeStyle = c;
        cx.beginPath(); cx.moveTo(x1, y1); cx.lineTo(x2, y2); cx.stroke();
      }
      if (m > 0) { // ao abrir, tudo vira ouro
        cx.globalAlpha = al * a * m;
        cx.strokeStyle = '#ffdf8a';
        cx.beginPath();
        for (let i = 0; i <= N; i++) cx.lineTo(...pt(-1 + (2 * i) / N));
        cx.stroke();
      }
    }
    cx.globalAlpha = 1;
  }

  function neve(al, p, t) {
    if (al <= 0.01) return;
    cx.fillStyle = '#ffffff';
    for (const f of flocos) {
      const y = (((f.y + t * 0.03 * f.z + p * 0.3 * f.z) % 1) + 1) % 1;
      const x = (((f.x + Math.sin(t * 0.5 + f.f + p) * 0.03) % 1) + 1) % 1;
      cx.globalAlpha = al * f.z;
      cx.beginPath(); cx.arc(x * V.W, y * V.HL, 2.6 * f.z * Math.max(V.k, 0.75), 0, TAU); cx.fill();
    }
    cx.globalAlpha = 1;
  }

  // Frase escrita em volta de um círculo, repetida até fechar a volta.
  const medidas = new Map(); // largura das letras a 100px
  const largura = (l) => { if (!medidas.has(l)) { cx.save(); cx.font = `600 100px ${SERIF}`; medidas.set(l, cx.measureText(l).width / 100); cx.restore(); } return medidas.get(l); };
  function fraseEmAnel(txt, x, y, r, ang, al, tam, cor1, solta = 0) {
    if (al <= 0) return;
    cx.save();
    cx.font = `600 ${tam}px ${SERIF}`;
    cx.textAlign = 'center'; cx.textBaseline = 'middle';
    cx.fillStyle = cor1;
    cx.globalAlpha = al;
    const volta = TAU * r;
    const n = Math.max(1, Math.round(volta / [...txt].reduce((a, l) => a + largura(l) * tam, 0)));
    const todo = txt.repeat(n);
    const larg = [...todo].map((l) => largura(l) * tam);
    const soma = larg.reduce((a, b) => a + b, 0);
    let s = 0;
    [...todo].forEach((l, i) => {
      const a = ang + ((s + larg[i] / 2) / soma) * TAU;
      s += larg[i];
      const fora = solta * (0.6 + ((i * 7919) % 97) / 60);
      cx.save();
      cx.translate(x, y); cx.rotate(a);
      cx.translate(0, -r * (1 + fora * 1.6)); cx.rotate(fora * ((i % 5) - 2));
      cx.fillText(l, 0, 0);
      cx.restore();
    });
    cx.restore();
  }

  // Voo por dentro dos anos: cada número passa ao lado da câmera.
  function tunel(q, al, t) {
    if (al <= 0) return;
    const { W, H } = V, C = Math.max(W, H);
    cx.save();
    cx.translate(W / 2, H / 2);
    cx.lineCap = 'round';
    for (let i = 0; i < 120; i++) {
      const e = estrelas[i], z = 1 - ((e.c * 7 + e.r + q * 3.5) % 1);
      const r = (0.12 + e.r * 0.4) * C, a = e.a, z2 = z + 0.05 + 0.12 * Math.sin(q * Math.PI);
      cx.globalAlpha = al * (1 - z) * 0.8;
      cx.strokeStyle = e.c < 0.4 ? '#ffd98a' : '#cfe0ff';
      cx.lineWidth = e.s * (1.3 - z);
      cx.beginPath();
      cx.moveTo((Math.cos(a) * r) / (z * 2 + 0.08), (Math.sin(a) * r) / (z * 2 + 0.08));
      cx.lineTo((Math.cos(a) * r) / (z2 * 2 + 0.08), (Math.sin(a) * r) / (z2 * 2 + 0.08));
      cx.stroke();
    }
    cx.textAlign = 'center'; cx.textBaseline = 'middle'; cx.fillStyle = '#fdf3dc';
    const N = 17;
    for (let i = N - 1; i >= 0; i--) {
      const z = i * 0.34 + 1.2 - q * (N * 0.34 + 1.1);
      if (z < 0.09 || z > 3.6) continue;
      const a = i * 2.2 + q * 1.4, s = 1 / z;
      const x = Math.cos(a) * W * 0.36 * s, y = Math.sin(a) * H * 0.3 * s;
      const livre = Math.max(seg(Math.abs(y), H * 0.06, H * 0.13), seg(Math.abs(x), H * 0.42, H * 0.5)); // não passa por cima da frase
      cx.globalAlpha = al * livre * seg(z, 3.6, 1.8) * seg(z, 0.09, 0.45);
      cx.font = `600 ${Math.min(C * 0.085 * s, C)}px ${SERIF}`;
      cx.fillText(2010 + i, x, y);
    }
    cx.restore();
    cx.globalAlpha = 1;
  }

  /* ── árvore das quatro estações ── */
  const galhos = [], pontas = [];
  (function ramo(x, y, a, l, w, n) {
    const x2 = x + Math.cos(a) * l, y2 = y + Math.sin(a) * l;
    galhos.push([x, y, x2, y2, w]);
    if (n <= 3) for (let i = 0; i < 3; i++) pontas.push({ x: x2 + (rnd() - 0.5) * 34, y: y2 + (rnd() - 0.5) * 34, r: 6 + rnd() * 8, c: rnd(), f: rnd() * TAU, d: rnd() });
    if (!n) return;
    ramo(x2, y2, a - 0.28 - rnd() * 0.24, l * (0.74 + rnd() * 0.1), w * 0.68, n - 1);
    ramo(x2, y2, a + 0.26 + rnd() * 0.26, l * (0.74 + rnd() * 0.1), w * 0.68, n - 1);
  })(0, -190, -Math.PI / 2, 128, 27, 7);
  const COPA = [['#f7a8bf', '#ffd3df', '#ef7f9f'], ['#4fae5f', '#8fd06a', '#2f8a4d'], ['#e8792b', '#f2b233', '#c8432a'], ['#ffffff', '#dcebff', '#ffffff']];

  // Sacudir a árvore: ela enverga como mola, solta folhas e espanta os pássaros.
  const arv = { b: 0, v: 0, t: 0, solta: 0, susto: 0, bando: -9, caindo: [], aves: [] };
  function sacode(forca, lado) {
    arv.v += lado * forca * 2.3;
    arv.solta = Math.min(0.3, arv.solta + forca * 0.4);
    arv.susto += forca;
  }
  function moveArvore(t) {
    const passou = t - arv.t, dt = Math.min(passou, 0.05);
    arv.t = t;
    if (passou > 1) { arv.b = arv.v = arv.solta = arv.susto = 0; arv.caindo.length = arv.aves.length = 0; for (const p of pontas) p.foi = 0; }
    arv.v += (-arv.b * 55 - arv.v * 2.2) * dt;
    arv.b = clamp(arv.b + arv.v * dt, -0.13, 0.13);
    arv.susto = Math.max(0, arv.susto - dt * 0.15);
    if (arv.susto > 0.25 && t - arv.bando > 0.9 && arv.aves.length < 32) {
      arv.susto = 0; arv.bando = t;
      const n = 7 + Math.floor(Math.random() * 5);
      for (let i = 0; i < n; i++) {
        const p = pontas[Math.floor(Math.random() * pontas.length)], dir = Math.random() < 0.5 ? 1 : -1;
        arv.aves.push({ x: clamp(p.x, -150, 150) - dir * 40, y: Math.max(p.y, -640) + 40, dir, vx: dir * (20 + Math.random() * 70), vy: 90 + Math.random() * 190, tam: 13 + Math.random() * 13, f: Math.random() * TAU, bate: 19 + Math.random() * 9, nasce: t + Math.random() * 0.45 });
      }
    }
    for (const a of arv.aves) {
      if (t < a.nasce) continue;
      // mergulha para fora da copa, cruza o céu aberto e só então sobe
      a.vx += a.dir * 85 * dt; a.vy += (-150 + Math.sin(t * 2.4 + a.f) * 90) * dt;
      a.x += a.vx * dt; a.y += a.vy * dt;
    }
    const fora = (V.W / 2) / (V.H * 0.00136) + 80;
    arv.aves = arv.aves.filter((a) => Math.abs(a.x) < fora && a.y > -800);
    for (const f of arv.caindo) {
      if (f.y >= f.chao) { f.fim += dt; continue; } // pousou: fica um pouco e some
      f.vy += (f.peso - f.vy) * 1.8 * dt; f.vx *= Math.exp(-dt * 0.9);
      f.x += (f.vx + (f.bola ? 0 : Math.sin(t * 2.6 + f.f) * 75)) * dt; f.y += f.vy * dt;
    }
    arv.caindo = arv.caindo.filter((f) => f.fim < 2.5);
  }
  function ave(a, t) {
    const h = Math.sin(t * a.bate + a.f) * 0.95 + 0.2;
    cx.save();
    cx.translate(a.x, a.y); cx.scale(a.dir * a.tam, a.tam); cx.rotate(clamp(a.vy / 500, -0.5, 0.35));
    cx.beginPath();
    cx.moveTo(-1.15, -0.1); cx.quadraticCurveTo(-0.3, -0.16, 0.35, -0.17); cx.quadraticCurveTo(0.62, -0.27, 0.78, -0.12); cx.lineTo(1, -0.05); cx.lineTo(0.76, 0); cx.quadraticCurveTo(0.3, 0.2, -0.35, 0.08); cx.lineTo(-1.1, 0.14); cx.lineTo(-0.85, 0.01);
    cx.fill();
    for (const [dx, e] of [[0.14, 0.86], [0, 1]]) { // asa de trás e asa da frente, com a ponta afinada
      cx.beginPath(); cx.moveTo(0.36 + dx, -0.1); cx.quadraticCurveTo(0.42 + dx, -h * 1.15 * e, -0.5 + dx, -h * 2 * e); cx.quadraticCurveTo(-0.05 + dx, -h * 0.9 * e, -0.32 + dx, 0); cx.fill();
    }
    cx.restore();
  }

  function estacoes(q, al, t) { // q de 0 a 4
    if (al <= 0) return;
    moveArvore(t);
    const { W, H, HL, k } = V;
    const i = Math.min(3, Math.floor(q)), f = q - i;
    const troca = suave(seg(f, 0.72, 1)), prox = Math.min(3, i + 1);
    const solo = [['#4b2a50', '#0d4a52', '#4a2316', '#c9dcf2'][i], ['#4b2a50', '#0d4a52', '#4a2316', '#c9dcf2'][prox]];
    const x0 = W / 2, y0 = H * 0.9, s = H * 0.00136;
    brilho(x0, y0 - 480 * s, 640 * s, rgb(ESTACOES[i]).join(','), 0.5 * al);
    cx.globalAlpha = al;
    cx.fillStyle = cor(solo[0], solo[1], troca);
    cx.beginPath(); cx.ellipse(x0, y0 + HL * 0.3, W * 0.95 + 200, HL * 0.31, 0, 0, TAU); cx.fill();
    cx.save();
    cx.translate(x0, y0); cx.scale(s, s);
    const vento = Math.sin(t * 0.7) * 0.012, treme = clamp(Math.abs(arv.v) * 5 + Math.abs(arv.b) * 20, 0, 5);
    // quanto cada altura se desloca para o lado: a ponta enverga mais que o tronco
    const verga = (x, y) => -y * vento + (arv.b * y * y) / 600 + (y < -330 ? Math.sin(t * 19 + x * 0.05 + y * 0.03) * treme : 0);
    cx.lineCap = 'round';
    cx.strokeStyle = i === 3 ? '#1c2747' : '#2a1520';
    for (const [x, y, x2, y2, w] of galhos) { cx.lineWidth = w; cx.beginPath(); cx.moveTo(x + verga(x, y), y); cx.lineTo(x2 + verga(x2, y2), y2); cx.stroke(); }
    cx.fillStyle = cx.strokeStyle; // tronco alto: a copa fica acima da frase
    cx.beginPath(); cx.moveTo(-30, 8); cx.quadraticCurveTo(-13, -60, -13 + verga(0, -192), -195); cx.lineTo(13 + verga(0, -192), -195); cx.quadraticCurveTo(13, -60, 30, 8); cx.fill();
    const solta = arv.solta; arv.solta = 0;
    for (const p of pontas) {
      let c = COPA[i][Math.floor(p.c * 3)], r = p.r, x = p.x + verga(p.x, p.y), y = p.y, a = al, presa = true;
      const vai = seg(f, 0.66 + p.d * 0.2, 0.8 + p.d * 0.2);
      if (i === 0) { r *= sai(seg(f, p.d * 0.3, p.d * 0.3 + 0.25)); }
      if (i < 2) c = cor(c, COPA[prox][Math.floor(p.c * 3)], vai);
      if (i === 1) r *= 1.15;
      if (i === 2) { // cada folha cai no seu momento
        const q2 = seg(f, 0.16 + p.d * 0.5, 0.45 + p.d * 0.5);
        x += Math.sin(q2 * 7 + p.f) * 46 * q2 + q2 * 60; y = mix(y, -4 + p.c * 46, entra(q2) * 0.4 + q2 * 0.6);
        r *= 1.05 - q2 * 0.35; presa = q2 <= 0;
      }
      if (i === 3) { r *= 0.62 * sai(seg(f, p.d * 0.35, p.d * 0.35 + 0.2)); y -= 3; }
      if (p.foi) { // a folha que caiu volta a brotar
        const volta = seg(t - p.foi, 2.5, 4.2);
        if (volta >= 1) p.foi = 0; else if (presa) r *= sai(volta);
      }
      if (r < 0.3) continue;
      if (presa && !p.foi && r > 3 && solta && Math.random() < solta && arv.caindo.length < 420) {
        p.foi = t;
        arv.caindo.push({ x, y, vx: arv.v * 130 + (Math.random() - 0.5) * 130, vy: -Math.random() * 60, peso: (i === 3 ? 330 : 120) + Math.random() * 120, chao: -4 + p.c * 46, r, c, f: p.f, bola: i === 3, fim: 0 });
        continue;
      }
      cx.globalAlpha = a * 0.93;
      cx.fillStyle = c;
      cx.beginPath();
      if (i === 3) cx.arc(x, y, r, 0, TAU); else cx.ellipse(x, y, r, r * 0.62, p.f + (i === 2 ? t * 0.4 + y * 0.02 : 0), 0, TAU);
      cx.fill();
    }
    for (const f of arv.caindo) {
      cx.globalAlpha = al * 0.95 * (1 - seg(f.fim, 1.2, 2.5));
      cx.fillStyle = f.c;
      cx.beginPath();
      if (f.bola) cx.arc(f.x, f.y, f.r, 0, TAU); else cx.ellipse(f.x, f.y, f.r, f.r * (0.25 + 0.4 * Math.abs(Math.sin(f.y * 0.025 + f.f))), f.f + f.y * 0.012, 0, TAU);
      cx.fill();
    }
    cx.globalAlpha = al; cx.fillStyle = '#160d24';
    for (const b of arv.aves) if (t >= b.nasce) ave(b, t);
    cx.restore();
    if (i === 1) brilho(W * 0.82, H * 0.3, H * 0.26, '255,226,120', 0.8 * al * Math.sin(f * Math.PI));
    cx.globalAlpha = 1;
    neve(i === 3 ? al * seg(f, 0, 0.3) : i === 2 ? al * troca : 0, q, t);
  }

  // Letreiro gigante: linhas da mesma frase correndo em sentidos opostos.
  function letreiro(txt, q, al, linhas) {
    if (al <= 0) return;
    const { W, HL } = V;
    const f = (HL / linhas) * 0.98;
    cx.save();
    cx.font = `italic 600 ${f}px ${SERIF}`;
    cx.textBaseline = 'middle'; cx.textAlign = 'left';
    const frase = `${txt}   `, L = cx.measureText(frase).width;
    const meio = (linhas - 1) / 2;
    for (let i = 0; i < linhas; i++) {
      const y = (i + 0.5) * (HL / linhas), dir = i % 2 ? -1 : 1, forte = i === meio;
      // a linha do meio atravessa a tela uma vez, inteira, para ser lida
      let x = forte ? mix(W * 0.55, -(L - W * 0.6), q) : ((((dir * q * L * 0.7 + i * L * 0.37) % L) + L) % L) - L;
      cx.globalAlpha = al * (forte ? 1 : 0.3);
      if (forte) { cx.fillStyle = '#ffd25e'; cx.fillText(txt, x, y); continue; }
      cx.strokeStyle = '#fdf3dc'; cx.lineWidth = Math.max(1, f * 0.008);
      for (; x < W; x += L) cx.strokeText(frase, x, y);
    }
    cx.restore();
    cx.globalAlpha = 1;
  }

  // Debaixo do sol: um dia inteiro por fala. q inteiro = quantos dias já passaram.
  function sol(q, al, t) {
    if (al <= 0) return;
    const { W, H, HL, k } = V;
    const f = q - Math.floor(q), alt = Math.sin(f * Math.PI);
    const g = cx.createLinearGradient(0, 0, 0, H * 0.8);
    g.addColorStop(0, cor('#070a22', '#5b2140', alt)); g.addColorStop(0.6, cor('#1a1238', '#c2502c', alt)); g.addColorStop(1, cor('#3a1a3a', '#ffb347', alt));
    cx.globalAlpha = al; cx.fillStyle = g; cx.fillRect(0, 0, W, HL);
    const x = mix(-0.12, 1.12, f) * W, y = H * (0.86 - 0.66 * alt), r = H * 0.085;
    brilho(x, y, H * 0.6, '255,190,90', 0.75 * al * (0.3 + alt * 0.7));
    cx.globalAlpha = al; cx.fillStyle = cor('#ff7a3c', '#fff0c0', alt);
    cx.beginPath(); cx.arc(x, y, r, 0, TAU); cx.fill();
    const L = Math.max(W, 700);
    [[0.74, 0.035, 1.1, '#2b1230', '#8a3a2c'], [0.8, 0.05, 2.7, '#1c0c26', '#6b2a26'], [0.89, 0.04, 4.4, '#0f0718', '#3f1720']].forEach(([yy, am, fa, c1, c2], j) => {
      cx.fillStyle = cor(c1, c2, alt);
      cx.beginPath(); cx.moveTo(0, HL);
      for (let i = 0; i <= 60; i++) { const xx = (i / 60) * W; const u = (xx / L) * (3 + j) + fa + q * 0.22 * (j + 1); cx.lineTo(xx, H * (yy - am * (Math.sin(u) + 0.35 * Math.abs(Math.sin(u * 1.7))))); }
      cx.lineTo(W, HL); cx.fill();
    });
    cx.globalAlpha = 1;
  }

  /* ── Belém ── */
  const chao = (x) => -10 * Math.sin(x * 0.0042) * clamp((Math.abs(x) - 260) / 400) - 7 * Math.sin(x * 0.011 + 1) * clamp((Math.abs(x) - 300) / 300);

  function gente(x, h, o = {}) {
    const y = chao(x);
    cx.save();
    cx.translate(x, y + 3);
    if (o.vira) cx.scale(-1, 1);
    cx.beginPath(); // manto
    cx.moveTo(-h * 0.24, 0);
    cx.bezierCurveTo(-h * 0.2, -h * 0.35, -h * 0.19, -h * 0.62, -h * 0.06, -h * 0.78);
    cx.lineTo(h * 0.1, -h * 0.76);
    cx.bezierCurveTo(h * 0.2, -h * 0.6, h * 0.16, -h * 0.3, h * 0.25, 0);
    cx.fill();
    cx.beginPath(); // véu e cabeça
    cx.ellipse(h * 0.035, -h * 0.86, h * 0.105, h * 0.13, 0.15, 0, TAU);
    cx.fill();
    cx.beginPath(); // braço à frente
    cx.moveTo(h * 0.05, -h * 0.66);
    cx.quadraticCurveTo(h * 0.28, -h * 0.55, h * 0.36, -h * 0.47);
    cx.lineTo(h * 0.32, -h * 0.4);
    cx.quadraticCurveTo(h * 0.16, -h * 0.42, h * 0.04, -h * 0.45);
    cx.fill();
    cx.lineWidth = 3;
    if (o.cajado) {
      cx.beginPath(); cx.moveTo(h * 0.35, 0); cx.lineTo(h * 0.35, -h * 0.92);
      cx.arc(h * 0.28, -h * 0.92, h * 0.07, 0, Math.PI, true);
      cx.stroke();
    }
    if (o.coroa) {
      cx.beginPath();
      cx.moveTo(-h * 0.06, -h * 0.94); cx.lineTo(-h * 0.08, -h * 1.09); cx.lineTo(-h * 0.01, -h * 1.02);
      cx.lineTo(h * 0.04, -h * 1.12); cx.lineTo(h * 0.09, -h * 1.02); cx.lineTo(h * 0.16, -h * 1.08); cx.lineTo(h * 0.13, -h * 0.94);
      cx.fill();
      cx.fillRect(h * 0.3, -h * 0.57, h * 0.13, h * 0.12);
    }
    cx.restore();
  }
  function ovelha(x, s, vira) {
    cx.save();
    cx.translate(x, chao(x) + 2); cx.scale(vira ? -s : s, s);
    for (const [a, b, r] of [[-14, -20, 10], [-4, -24, 11], [8, -22, 10], [0, -16, 12], [-10, -15, 9]]) { cx.beginPath(); cx.arc(a, b, r, 0, TAU); cx.fill(); }
    cx.beginPath(); cx.ellipse(21, -25, 8, 5.5, 0.5, 0, TAU); cx.fill();
    for (const a of [-13, -7, 5, 10]) cx.fillRect(a, -10, 3, 12);
    cx.restore();
  }
  function palmeira(x, h, t) {
    cx.save();
    cx.translate(x, chao(x) + 4);
    cx.lineWidth = 8;
    cx.beginPath(); cx.moveTo(0, 0); cx.quadraticCurveTo(h * 0.1, -h * 0.5, h * 0.02, -h); cx.stroke();
    cx.translate(h * 0.02, -h);
    for (let i = 0; i < 9; i++) {
      const a = Math.PI * (1.02 + (i / 8) * 0.96) + Math.sin(t * 0.7 + i) * 0.03;
      const l = h * 0.42;
      const x2 = Math.cos(a) * l, y2 = Math.sin(a) * l * 0.55 + l * 0.32;
      cx.beginPath();
      cx.moveTo(0, 0);
      cx.quadraticCurveTo(x2 * 0.6, y2 - l * 0.52, x2, y2);
      cx.quadraticCurveTo(x2 * 0.5, y2 - l * 0.3, 0, 7);
      cx.fill();
    }
    cx.restore();
  }

  function mundo({ sobe = 1, cam = 0, zoom = 1, dia = 0, brota = 0, foco = 0, dy = 0 }, t) {
    const { W, H, HL, k, HY } = V;
    if (sobe <= 0) return;
    const desce = (1 - sai(sobe)) * H * 0.3;
    const camada = (par, f) => {
      const z = zoom ** par; // o longe cresce menos que o perto
      const meia = W / 2 / k / z + 120;
      cx.save();
      // foco = 1: a manjedoura vai para o centro da tela
      cx.translate(W / 2, mix(HY, H * 0.5 + 42 * k * z, foco * par) + desce * (1.4 - par * 0.4) + dy * (0.35 + 0.65 * par));
      cx.scale(k * z, k * z);
      cx.translate(-cam * par, 0);
      f(cam * par - meia, cam * par + meia, (HL - HY) / k / z + 400 + (HL * foco) / k / z);
      cx.restore();
    };
    const morro = (c, y, a1, f1, a2, f2, x0, x1, fundo) => {
      cx.fillStyle = c;
      cx.beginPath(); cx.moveTo(x0, fundo);
      for (let x = x0; x <= x1 + 20; x += 20) cx.lineTo(x, y - a1 * Math.sin(x * f1) - a2 * Math.sin(x * f2 + 2));
      cx.lineTo(x1 + 20, fundo); cx.fill();
    };
    cx.globalAlpha = seg(sobe, 0, 0.4);
    camada(0.12, (a, b, fundo) => morro(cor('#1b2968', '#dcb9b4', dia), -62, 26, 0.0045, 14, 0.011, a, b, fundo));
    camada(0.4, (a, b, fundo) => {
      const c = cor('#101a4a', '#c79a92', dia);
      const topo = (x) => -26 - 12 * Math.sin(x * 0.004);
      for (const h of casas) {
        if (h.x + h.w < a || h.x > b) continue;
        const y = topo(h.x);
        cx.fillStyle = c;
        cx.fillRect(h.x, y - h.h, h.w, h.h + 60);
        if (h.cupula) { cx.beginPath(); cx.arc(h.x + h.w / 2, y - h.h, h.w * 0.36, Math.PI, 0); cx.fill(); }
        else cx.fillRect(h.x - 2, y - h.h - 4, h.w + 4, 6);
        cx.fillStyle = `rgba(255,207,106,${0.9 * (1 - dia)})`;
        for (const [jx, jy] of h.j) cx.fillRect(h.x + h.w * jx, y - h.h * (1 - jy), 5, 8);
      }
      morro(c, -26, 12, 0.004, 0, 1, a, b, fundo);
    });
    camada(1, (a, b, fundo) => {
      const c = cor('#050a20', '#4f8a55', dia);
      const escuro = cor('#050a20', '#23452f', dia);
      // luz do estábulo
      if (a < 500 && b > -500) {
        brilho(0, -52, 330, '255,196,84', 0.85 * (1 - dia * 0.6));
        cx.fillStyle = cx.strokeStyle = escuro;
        cx.beginPath(); // telhado
        cx.moveTo(-158, -118); cx.lineTo(0, -192); cx.lineTo(158, -118); cx.lineTo(150, -106); cx.lineTo(0, -175); cx.lineTo(-150, -106); cx.fill();
        cx.fillRect(-130, -122, 9, 124); cx.fillRect(121, -122, 9, 124);
        cx.lineWidth = 6;
        cx.beginPath(); cx.moveTo(-126, -84); cx.lineTo(-92, -130); cx.moveTo(126, -84); cx.lineTo(92, -130); cx.stroke();
        gente(-62, 76); gente(66, 100, { vira: true, cajado: true });
        ovelha(-104, 0.75); ovelha(108, 0.7, true);
        cx.lineWidth = 5; // manjedoura
        cx.beginPath(); cx.moveTo(-22, 2); cx.lineTo(14, -24); cx.moveTo(22, 2); cx.lineTo(-14, -24); cx.stroke();
        cx.beginPath(); cx.moveTo(-31, -34); cx.lineTo(31, -34); cx.lineTo(21, -17); cx.lineTo(-21, -17); cx.fill();
        cx.fillStyle = '#fff3cf';
        cx.beginPath(); cx.ellipse(4, -37, 17, 6.5, 0, 0, TAU); cx.fill();
        cx.beginPath(); cx.arc(-15, -40, 7, 0, TAU); cx.fill();
        brilho(-6, -40, 62, '255,244,208', 0.8);
      }
      cx.fillStyle = cx.strokeStyle = escuro;
      for (const [x, h] of [[-1500, 190], [-1430, 150], [-640, 210], [-560, 160], [-262, 235], [292, 190], [345, 245], [980, 200]]) if (x > a - 120 && x < b + 120) palmeira(x, h, t);
      for (const [x, h, o] of [[-1180, 96, { cajado: true }], [-1090, 86, {}], [-870, 92, { cajado: true }], [430, 98, { vira: true, coroa: true }], [510, 104, { vira: true, coroa: true }], [594, 96, { vira: true, coroa: true }]]) if (x > a - 80 && x < b + 80) gente(x, h, o);
      for (const [x, s, v] of [[-1290, 1], [-1240, 0.8], [-1020, 1.05], [-960, 0.85, 1], [-800, 0.9], [-750, 0.7], [-460, 0.9], [-400, 0.7]]) if (x > a - 60 && x < b + 60) ovelha(x, s, v);
      cx.fillStyle = c;
      cx.beginPath(); cx.moveTo(a, fundo);
      for (let x = a; x <= b + 16; x += 16) cx.lineTo(x, chao(x));
      cx.lineTo(b + 16, fundo); cx.fill();
      if (brota > 0) {
        for (const f of flores) {
          if (f.x < a - 40 || f.x > b + 40) continue;
          const g = sai(seg(brota, f.t * 0.6, f.t * 0.6 + 0.4));
          if (g <= 0) continue;
          const y = chao(f.x) + f.y;
          const bx = Math.sin(t * 0.9 + f.f) * 5 * g;
          const ty = y - f.h * g;
          cx.strokeStyle = '#2c6a3f'; cx.lineWidth = 2.4;
          cx.beginPath(); cx.moveTo(f.x, y + 6); cx.quadraticCurveTo(f.x, y - f.h * g * 0.5, f.x + bx, ty); cx.stroke();
          cx.fillStyle = f.c;
          const r = f.r * g;
          for (let i = 0; i < 5; i++) { cx.beginPath(); cx.arc(f.x + bx + Math.cos(f.f + i * 1.257) * r * 0.75, ty + Math.sin(f.f + i * 1.257) * r * 0.75, r * 0.62, 0, TAU); cx.fill(); }
          cx.fillStyle = f.c === '#f7bb01' ? '#8a4b12' : '#f7bb01';
          cx.beginPath(); cx.arc(f.x + bx, ty, r * 0.42, 0, TAU); cx.fill();
        }
      }
    });
    cx.globalAlpha = 1;
  }

  function estrela(x, y, al, t, tam = 1) {
    const H = V.H * tam, k = V.k * tam, cruz = 0;
    if (al <= 0) return;
    const p = 1 + Math.sin(t * 2) * 0.05;
    brilho(x, y, H * mix(0.24, 0.32, cruz) * p, '255,214,120', 0.75 * al);
    brilho(x, y, H * 0.05, '255,255,255', al);
    cx.fillStyle = '#fff8e2';
    cx.globalAlpha = al;
    const raio = (ang, l, w) => {
      const c = Math.cos(ang), s = Math.sin(ang);
      const ponta = w * cruz * 0.8;
      cx.beginPath();
      cx.moveTo(x - s * w, y + c * w);
      cx.lineTo(x + c * l - s * ponta, y + s * l + c * ponta);
      cx.lineTo(x + c * l + s * ponta, y + s * l - c * ponta);
      cx.lineTo(x + s * w, y - c * w);
      cx.fill();
    };
    const w = mix(3.2, 3.8, cruz) * k;
    raio(-Math.PI / 2, H * mix(0.065, 0.055, cruz) * p, w);
    raio(Math.PI / 2, H * mix(0.1, 0.15, cruz) * (cruz ? 1 : p), w);
    raio(0, H * mix(0.045, 0.058, cruz), w);
    raio(Math.PI, H * mix(0.045, 0.058, cruz), w);
    cx.globalAlpha = al * (1 - cruz);
    for (let i = 0; i < 4; i++) raio(Math.PI / 4 + (i * Math.PI) / 2, H * 0.02, w * 0.8);
    cx.globalAlpha = 1;
  }

  // Ramo que sobe com a câmera. sobe = quantas telas já subimos.
  const eixo = (y) => Math.sin(y * 2.3) * 0.34 + Math.sin(y * 5.1 + 1) * 0.05;
  const brotos = lista(64, (i) => ({ y: 0.1 + i * 0.088 + rnd() * 0.03, l: i % 2 ? 1 : -1, s: 0.7 + rnd() * 0.6, flor: i % 4 === 2, c: ['#ffffff', '#f3a0b5', '#f7bb01', '#e8604c'][Math.floor(rnd() * 4)], f: rnd() }));
  function ramo(sobe, cresce, al, t) {
    if (al <= 0 || cresce <= 0) return;
    const { W, H } = V, base = V.HY + sobe * H, A = Math.min(W, H * 0.9), e = Math.max(V.k, 0.7);
    const px = (y) => W / 2 + eixo(y) * A + Math.sin(t * 0.8 + y * 3) * 4;
    cx.save();
    cx.globalAlpha = al;
    cx.lineCap = cx.lineJoin = 'round';
    cx.strokeStyle = '#2f7a4a';
    const de = Math.max(-0.1, sobe - 0.35), ate = Math.min(cresce, sobe + 1.1);
    for (let y = de; y < ate; y += 0.02) {
      cx.lineWidth = e * (2 + 9 * seg(cresce - y, 0, 1.6));
      cx.beginPath(); cx.moveTo(px(y), base - y * H); cx.lineTo(px(y + 0.021), base - (y + 0.021) * H); cx.stroke();
    }
    for (const b of brotos) {
      const g = sai(seg(cresce - b.y, 0.02, 0.32));
      if (g <= 0 || b.y < sobe - 0.4 || b.y > sobe + 1.2) continue;
      cx.save();
      cx.translate(px(b.y), base - b.y * H);
      cx.rotate(b.l * (1 - 0.5 * b.f) + Math.sin(t + b.f * 9) * 0.05);
      const l = 62 * b.s * g * e;
      if (b.flor) {
        cx.lineWidth = 3 * e; cx.beginPath(); cx.moveTo(0, 0); cx.lineTo(0, -l); cx.stroke();
        cx.translate(0, -l); cx.rotate(b.f * 6);
        cx.fillStyle = b.c;
        for (let i = 0; i < 6; i++) { cx.rotate(TAU / 6); cx.beginPath(); cx.ellipse(0, -l * 0.28, l * 0.15, l * 0.27, 0, 0, TAU); cx.fill(); }
        cx.fillStyle = b.c === '#f7bb01' ? '#8a4b12' : '#f7bb01';
        cx.beginPath(); cx.arc(0, 0, l * 0.13, 0, TAU); cx.fill();
      } else {
        cx.fillStyle = b.f < 0.5 ? '#3f9a58' : '#5cb56a';
        cx.beginPath(); cx.moveTo(0, 0); cx.quadraticCurveTo(-l * 0.5, -l * 0.6, 0, -l * 1.25); cx.quadraticCurveTo(l * 0.5, -l * 0.6, 0, 0); cx.fill();
      }
      cx.restore();
    }
    cx.restore();
  }

  const nuvem = lista(16, () => ({ x: rnd(), y: rnd() * 4.2, s: 0.6 + rnd() * 1.1, z: 0.5 + rnd() * 0.8 }));
  function nuvens(sobe, al, t) {
    if (al <= 0) return;
    const { W, H } = V;
    cx.fillStyle = '#ffffff';
    for (const n of nuvem) {
      const y = H * (0.3 - n.y) + sobe * H * n.z, x = ((n.x + t * 0.004 * n.z) % 1.4 - 0.2) * W, r = 34 * n.s * Math.max(V.k, 0.8);
      if (y < -120 || y > H + 160) continue;
      cx.globalAlpha = al * 0.62;
      cx.beginPath();
      for (const [a, b, c] of [[-1.9, 0.2, 0.75], [-0.8, -0.3, 1.1], [0.6, -0.12, 0.95], [1.7, 0.25, 0.7]]) { cx.moveTo(x + a * r + c * r, y + b * r); cx.arc(x + a * r, y + b * r, c * r, 0, TAU); }
      cx.fill();
    }
    cx.globalAlpha = 1;
  }

  // Folhas de calendário em órbita, dando a volta na frase. q = voltas.
  function calendario(q, al, abre) {
    if (al <= 0) return;
    const { W, H } = V, N = 14, rx = Math.min(W * 0.56, H * 0.74), ry = H * 0.3, w0 = Math.min(W * 0.24, H * 0.19);
    const folhas = lista(N, (i) => { const a = (i / N + q) * TAU; return { i, a, z: Math.sin(a) }; }).sort((a, b) => a.z - b.z);
    cx.save();
    cx.textAlign = 'center'; cx.textBaseline = 'middle';
    for (const f of folhas) {
      const e = (0.62 + 0.38 * f.z) * abre, w = w0 * e, h = w * 1.12;
      const gira = Math.cos(f.a * 2 + f.i); // cada folha também vira no próprio eixo
      cx.save();
      cx.globalAlpha = al * (0.45 + 0.55 * (f.z * 0.5 + 0.5));
      cx.translate(W / 2 + Math.cos(f.a) * rx * (0.4 + 0.6 * abre), H / 2 + f.z * ry * abre + Math.cos(f.a) * H * 0.07);
      cx.rotate(Math.cos(f.a) * 0.22);
      cx.transform(Math.max(0.12, Math.abs(gira)), gira * 0.16, 0, 1, 0, 0);
      cx.fillStyle = 'rgba(40,30,70,.16)'; cx.fillRect(-w / 2 + w * 0.05, -h / 2 + w * 0.07, w, h);
      cx.fillStyle = '#fffaf0'; cx.fillRect(-w / 2, -h / 2, w, h);
      cx.fillStyle = '#c8452f'; cx.fillRect(-w / 2, -h / 2, w, h * 0.22);
      cx.fillStyle = '#17204d'; cx.font = `600 ${w * 0.42}px ${SERIF}`; cx.fillText(2027 + f.i, 0, h * 0.08);
      cx.fillStyle = 'rgba(23,32,77,.2)';
      for (let i = 0; i < 12; i++) cx.fillRect(-w * 0.36 + (i % 6) * w * 0.128, h * 0.3 + Math.floor(i / 6) * h * 0.07, w * 0.08, h * 0.025);
      cx.restore();
    }
    cx.restore();
  }

  // Facho de luz vindo do alto até (x, y).
  function facho(x, y, r, al) {
    if (al <= 0) return;
    const g = cx.createLinearGradient(0, 0, 0, y + r);
    g.addColorStop(0, `rgba(255,232,170,${0.13 * al})`); g.addColorStop(1, 'rgba(255,232,170,0)');
    cx.fillStyle = g;
    for (let i = 1; i <= 6; i++) { // cones sobrepostos: borda macia
      const q = (r * i) / 6;
      cx.beginPath(); cx.moveTo(V.W / 2 - 2 * i, -10); cx.lineTo(V.W / 2 + 2 * i, -10); cx.lineTo(x + q, y + r); cx.lineTo(x - q, y + r); cx.fill();
    }
    brilho(x, y, r * 1.5, '255,226,150', 0.3 * al);
  }

  /* ── a tela inteira é o globo de neve ──
     g: { x, y, rot } balanço · flocos com x e y em alturas de tela a partir do centro */
  // altura da neve no chão (u: posição horizontal, também em alturas de tela)
  const chaoGlobo = (u) => 0.375 + Math.sin(u * 5 + 1) * 0.012 + Math.sin(u * 11) * 0.005;
  function globo(g, flocos) {
    const { W, H, HL } = V, U = Math.max(H / 800, 0.7), folga = W * 0.15;
    cx.save();
    cx.translate(W / 2 + g.x * 0.5, H / 2 + g.y * 0.5); cx.rotate(g.rot);
    const monte = (sobe, cor) => {
      cx.fillStyle = cor;
      cx.beginPath(); cx.moveTo(-W / 2 - folga, HL);
      for (let i = 0; i <= 40; i++) { const x = mix(-W / 2 - folga, W / 2 + folga, i / 40); cx.lineTo(x, (chaoGlobo(x / H + sobe * 30) - sobe) * H); }
      cx.lineTo(W / 2 + folga, HL); cx.fill();
    };
    monte(0.03, '#a9bfec'); monte(0, '#f7faff');
    cx.restore();
    cx.fillStyle = '#ffffff';
    for (let c = 0; c < 3; c++) { // um traço por distância; os de perto são maiores e balançam mais
      const r = U * [1.5, 2.7, 4.6][c], ox = W / 2 + g.x * (0.3 + c * 0.35), oy = H / 2 + g.y * (0.3 + c * 0.35);
      cx.globalAlpha = 0.6 + c * 0.17;
      cx.beginPath();
      for (let i = c; i < flocos.n; i += 3) { const f = flocos[i], x = ox + f.x * H, y = oy + f.y * H; cx.moveTo(x + r, y); cx.arc(x, y, r, 0, TAU); }
      cx.fill();
    }
    cx.globalAlpha = 1;
  }

  const nevasca = lista(1500, () => ({ a: rnd() * TAU, d: Math.sqrt(rnd()), v: 0.5 + rnd(), s: rnd(), f: rnd() * TAU }));
  // Os flocos se multiplicam, giram e crescem. q de 0 a 1; em 1 está tudo branco.
  function tempestade(q, t) {
    if (q <= 0) return;
    const { W, H, HL } = V, C = Math.hypot(W, HL) * 0.62, n = Math.floor(1500 * suave(seg(q, 0, 0.55)));
    if (q < 1) {
      cx.fillStyle = '#ffffff';
      for (let c = 0; c < 3; c++) {
        cx.globalAlpha = 0.7 + c * 0.15;
        cx.beginPath();
        for (let i = c; i < n; i += 3) {
          const f = nevasca[i], d = f.d * C * (1 + q * 0.15), a = f.a + q * 3.4 * (1.2 - f.d) + Math.sin(t * 2 + f.f) * 0.05;
          const r = (1.6 + f.s * 3) * (1 + entra(clamp(q * 1.25)) * 13) * Math.max(V.k, 0.8);
          const x = W / 2 + Math.cos(a) * d, y = H / 2 + Math.sin(a) * d;
          cx.moveTo(x + r, y); cx.arc(x, y, r, 0, TAU);
        }
        cx.fill();
      }
    }
    brancura(suave(seg(q, 0.6, 0.97)));
  }
  function brancura(al) {
    cx.globalAlpha = al; cx.fillStyle = '#f7faff'; cx.fillRect(0, 0, V.W, V.HL);
    cx.globalAlpha = 1;
  }

  // O branco escorre como neve do telhado e revela a noite. q de 0 a 1.
  function degelo(q, t) {
    if (q >= 1) return;
    const { W, HL, k } = V;
    const e = entra(q) * 0.5 + q * 0.5, topo = mix(-0.14, 1.12, e) * HL;
    cx.globalAlpha = 1;
    for (const [atraso, c] of [[0.07, 'rgba(190,212,250,.45)'], [0.035, 'rgba(222,234,255,.75)'], [0, '#f7faff']]) {
      const y = topo - atraso * HL * seg(q, 0, 0.2);
      cx.fillStyle = c;
      cx.beginPath(); cx.moveTo(0, HL);
      for (let i = 0; i <= 48; i++) { const u = (i / 48) * Math.max(1, W / 700) * 6 + atraso * 40; cx.lineTo((i / 48) * W, y + (Math.sin(u) * 26 + Math.sin(u * 2.7 + 1) * 13 + Math.sin(u * 0.6 + 2) * 40) * Math.max(k, 0.7)); }
      cx.lineTo(W, HL); cx.fill();
    }
    neve(0.9 * seg(q, 0, 0.1) * (1 - q), q * 6, t);
  }

  return { globo, chaoGlobo, tempestade, brancura, degelo, V, cx, brilho, ceu, estrelar, anel, neve, fraseEmAnel, tunel, estacoes, sacode, letreiro, sol, mundo, estrela, ramo, nuvens, calendario, facho };
}
