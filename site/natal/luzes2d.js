// Plano B das luzes para navegador sem WebGL: as mesmas formas e a mesma poeira,
// calculadas no processador, com menos pontos.
import { TAU, clamp, mix, sorteio, lista } from './base.js?v=10';
import { criarFormas } from './formas.js?v=10';
import { criarAmostra } from './escrita.js?v=10';

export function criarLuzes2d(velho) {
  const cv = velho.cloneNode(); // o original pode já estar preso ao WebGL
  velho.replaceWith(cv);
  const cx = cv.getContext('2d');
  const N = 3200, MAX = 1300;
  const { forma, ajusta } = criarFormas(N);
  const r1 = sorteio(77), R = lista(N, () => [r1(), r1(), r1(), r1()]);
  const pontosDe = criarAmostra();
  let W = 1, H = 1, asp = 1, dpr = 1;

  // um carimbo de luz por cor
  const carimbos = new Map();
  function carimbo(r, g, b, claro = true) {
    const id = (r << 16) | (g << 8) | b;
    if (carimbos.has(id)) return carimbos.get(id);
    const c = document.createElement('canvas');
    c.width = c.height = 32;
    const x = c.getContext('2d'), gr = x.createRadialGradient(16, 16, 0, 16, 16, 16);
    gr.addColorStop(0, claro ? '#fff' : `rgb(${r},${g},${b})`);
    gr.addColorStop(0.25, `rgba(${r},${g},${b},.95)`); gr.addColorStop(0.5, `rgba(${r},${g},${b},.35)`); gr.addColorStop(1, `rgba(${r},${g},${b},0)`);
    x.fillStyle = gr; x.fillRect(0, 0, 32, 32);
    carimbos.set(id, c);
    return c;
  }
  const NOITE = [[255, 205, 110], [255, 240, 208]], MANHA = [[23, 33, 77], [217, 128, 20], [217, 77, 77]];

  function rumo(est, q, sinal, x, y, em, r) {
    const ux = r[0] - 0.5, uy = r[1] - 0.5, g = r[2] * TAU;
    switch (est) {
      case 0: return [em * q * sinal * (3 + 7 * r[0]), em * q * (1.2 * Math.sin((x / em) * 1.5 + q * 5 + g * 0.3) - 1.5 * r[1])];
      case 1: { const a = q * (1.6 + 2.2 * r[0]) * sinal, k = 1 + q * (0.8 + 2.6 * r[1]), c = Math.cos(a), s = Math.sin(a); return [(x * c - y * s) * k + ux * em * q * 2 - x, (x * s + y * c) * k + uy * em * q * 2 - y]; }
      case 2: return [em * q * ux * 1.6, em * q * sinal * (2 + 6 * r[1])];
      case 3: { const a = x + ux * em * 3, b = y + uy * em * 3, d = Math.hypot(a, b) || 1, k = 2 + 8 * r[0]; return [((a / d) * k + ux * 2) * em * q, ((b / d) * k + uy * 2) * em * q]; }
      case 4: return [em * q * Math.sin(g + q * 5) * 0.8, -em * q * sinal * (1.5 + 5 * r[1])];
      case 5: return [em * q * sinal * 1.5 * r[0], em * q * 2.4 * Math.sin((x / em) * 1.1 + q * 5 + r[0] * 0.8)];
      default: { const k = em * q * 1.5 * (0.3 + r[0]); return [k * Math.cos(g), k * Math.sin(g)]; }
    }
  }
  const passo = (a, b, v) => { const t = clamp((v - a) / (b - a)); return t * t * (3 - 2 * t); };

  return {
    medir(w, h, hUtil, d) {
      W = w; H = hUtil; dpr = Math.min(d, 1.5); asp = w / hUtil;
      cv.width = Math.round(w * dpr); cv.height = Math.round(hUtil * dpr);
      cv.style.height = `${hUtil}px`;
      ajusta(asp);
    },
    esvazia() { ajusta(); },
    desenha(de, para, m, o, t) {
      cx.setTransform(dpr, 0, 0, dpr, 0, 0);
      cx.clearRect(0, 0, W, H);
      if (o.al <= 0.004) return;
      const A = forma(de), B = forma(para);
      const cy = Math.cos(o.ry), sy = Math.sin(o.ry), cX = Math.cos(o.rx), sX = Math.sin(o.rx), cz = Math.cos(o.rz), sz = Math.sin(o.rz);
      const px = Math.max(3.4, H / 210) * o.tam, { w, h, y: vy, f } = o.vao, empurra = f * o.abre, apaga = f * (1 - o.abre);
      cx.globalCompositeOperation = 'lighter';
      for (let i = 0; i < N; i++) {
        const r = R[i], j = i * 3;
        let e = clamp(m * 1.4 - r[0] * 0.4); e = e * e * (3 - 2 * e);
        const ax = A.p[j], ay = A.p[j + 1], az = A.p[j + 2], bx = B.p[j], by = B.p[j + 1], bz = B.p[j + 2];
        let x = mix(ax, bx, e), y = mix(ay, by, e), z = mix(az, bz, e);
        if (o.funil && Math.abs(ax - bx) + Math.abs(ay - by) + Math.abs(az - bz) > 0.02) {
          const u = (1 - e) * (1 - e), v = e * e;
          x = u * ax + v * bx; y = u * ay + v * by; z = u * az + v * bz;
          const vidro = Math.min(1, (0.02 + 0.37 * (Math.abs(y) / 0.68) ** 1.25) / Math.max(Math.hypot(x, z), 0.001));
          x *= vidro; z *= vidro;
        }
        const q = Math.sin(Math.PI * e) * o.caos * (0.35 + r[1]);
        if (q > 0.001) { const X = x, Y = y; x += q * Math.sin(r[2] * TAU + Y * 3 + e * 4); y += q * Math.cos(r[3] * TAU + X * 3 + e * 3); z += q * Math.sin(r[1] * TAU + e * 5); }
        if (o.onda) y += o.onda * (Math.sin(x * 3.1 + o.fase + y * 5) * 0.7 + Math.sin(x * 7.3 - o.fase * 1.7 + y * 9) * 0.3) * (1 - (0.55 * Math.abs(x)) / asp);
        x *= o.esc; y *= o.esc; z *= o.esc;
        const x1 = x * cz - y * sz, y1 = x * sz + y * cz, x2 = x1 * cy + z * sy, z2 = -x1 * sy + z * cy;
        const X = x2 + o.x, Y = y1 * cX - z2 * sX + o.y, Z = 3.2 - (y1 * sX + z2 * cX);
        if (Z < 0.2) continue;
        let nx = ((X / asp) * 3.2) / Z / w, ny = ((Y * 3.2) / Z - vy) / h;
        const l2 = Math.max(nx * nx + ny * ny, 0.0004), k = Math.sqrt((l2 + empurra * (o.onda > 0.01 ? 1 : 0.45 + 1.7 * r[0] * r[2])) / l2);
        nx *= k * w; ny = ny * k * h + vy;
        if (nx < -1.05 || nx > 1.05 || ny < -1.05 || ny > 1.05) continue;
        const al = o.al * (0.6 + 0.4 * Math.sin(t * (1 + r[3] * 2.5) + r[2] * 40)) * mix(1, 0.12 + 0.88 * passo(0.55, 1.7, l2), apaga);
        if (al < 0.02) continue;
        const c = e < 0.5 ? A.c : B.c, s = Math.min((px * (0.7 + r[1] ** 3 * 2) * 3.2) / Z, px * 9);
        cx.globalAlpha = Math.min(1, al);
        cx.drawImage(carimbo(Math.round(c[j] * 255), Math.round(c[j + 1] * 255), Math.round(c[j + 2] * 255)), ((nx + 1) / 2) * W - s / 2, ((1 - ny) / 2) * H - s / 2, s, s);
      }
      cx.globalCompositeOperation = 'source-over';
      cx.globalAlpha = 1;
    },
    escreve(falas) {
      for (const f of falas) {
        if (!f.on || !f.caixa || f.poeira == null || (f.i >= 1 && f.s <= 0) || f.s >= 1) continue;
        if (!f.n) {
          const todos = pontosDe(f.caixa);
          f.pts = todos.length <= MAX ? todos : lista(MAX, () => todos[Math.floor(Math.random() * todos.length)]);
          f.n = f.pts.length;
        }
        const { cx: ox, cy: oy, em } = f.caixa, sai = f.s > 0, est = f.poeira[sai ? 1 : 0], s0 = Math.max(3, em / 13);
        cx.globalCompositeOperation = f.dia ? 'source-over' : 'lighter';
        for (let i = 0; i < f.n; i++) {
          const [x, y, ordem] = f.pts[i], r = R[i];
          const e = clamp((sai ? f.s : f.i) * 1.6 - ordem * 0.6 - r[3] * 0.08);
          if (e <= 0 || e >= 1) continue;
          const q = sai ? e ** 1.5 : (1 - e) ** 2;
          const al = sai ? passo(0, 0.06, e) * (1 - e) ** 1.3 : passo(0, 0.3, e) * (1 - passo(0.72, 1, e));
          if (al < 0.02) continue;
          const [dx, dy] = rumo(est, q, sai ? 1 : -1, x, y, em, r);
          const c = f.dia ? MANHA[r[2] < 0.4 ? 0 : r[2] < 0.75 ? 1 : 2] : NOITE[r[2] < 0.5 ? 0 : 1], s = s0 * (0.7 + r[3] * r[3] * 1.6);
          cx.globalAlpha = al;
          cx.drawImage(carimbo(c[0], c[1], c[2], !f.dia), ox + x + dx - s / 2, oy + y + dy - s / 2, s, s);
        }
      }
      cx.globalCompositeOperation = 'source-over';
      cx.globalAlpha = 1;
    },
  };
}
