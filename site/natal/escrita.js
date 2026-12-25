// Poeira de luz que forma e desfaz as frases. Os pontos saem do desenho real
// das letras na tela, então pousam exatamente onde cada letra fica sólida.
import { sorteio } from './base.js?v=10';

const VS = `
attribute vec3 p; attribute vec4 r;
uniform vec2 centro, tela; uniform float i, s, t, em, px, dia, est;
varying vec4 c; varying float claro;
vec2 rumo(float q, float sinal) {
  vec2 u = r.xy - .5; float g = r.z * 6.283;
  if (est < .5) return em * q * vec2(sinal * (3. + 7. * r.x), 1.2 * sin(p.x / em * 1.5 + q * 5. + g * .3) - 1.5 * r.y); // vento
  if (est < 1.5) { // vortice
    float a = q * (1.6 + 2.2 * r.x) * sinal, k = 1. + q * (.8 + 2.6 * r.y);
    return mat2(cos(a), sin(a), -sin(a), cos(a)) * p.xy * k + u * em * q * 2. - p.xy;
  }
  if (est < 2.5) return em * q * vec2(u.x * 1.6, sinal * (2. + 6. * r.y)); // areia
  if (est < 3.5) return (normalize(p.xy + u * em * 3.) * (2. + 8. * r.x) + u * 2.) * em * q; // explosao
  if (est < 4.5) return em * q * vec2(sin(g + q * 5.) * .8, -sinal * (1.5 + 5. * r.y)); // brasa
  if (est < 5.5) return em * q * vec2(sinal * 1.5 * r.x, 2.4 * sin(p.x / em * 1.1 + q * 5. + r.x * .8)); // onda
  return em * q * 1.5 * vec2(cos(g), sin(g)) * (.3 + r.x); // nevoa
}
void main() {
  float e = clamp(i * 1.6 - p.z * .6 - r.w * .08, 0., 1.), z = clamp(s * 1.6 - p.z * .6 - r.w * .08, 0., 1.);
  float a; vec2 d;
  if (z > 0.) { d = rumo(pow(z, 1.5), 1.); a = smoothstep(0., .06, z) * pow(1. - z, 1.3); }
  else { float q = (1. - e) * (1. - e); d = rumo(q, -1.); a = smoothstep(0., .3, e) * (1. - smoothstep(.72, 1., e)); }
  vec2 pos = centro + p.xy + d;
  gl_Position = a < .01 ? vec4(9., 9., 9., 1.) : vec4(pos.x / tela.x * 2. - 1., 1. - pos.y / tela.y * 2., 0., 1.);
  gl_PointSize = px * (.7 + r.w * r.w * 2.2);
  vec3 noite = mix(vec3(1., .76, .3), vec3(1., .95, .82), r.z);
  vec3 manha = r.z < .4 ? vec3(.09, .13, .3) : r.z < .75 ? vec3(.85, .5, .08) : vec3(.85, .3, .3);
  claro = dia;
  c = vec4(mix(noite, manha, dia), a * (.7 + .3 * sin(t * 5. + r.z * 40.)));
}`;
const FS = `
precision mediump float; varying vec4 c; varying float claro;
void main() {
  float f = (1. - smoothstep(.1, 1., length(gl_PointCoord - .5) * 2.)) * c.a;
  gl_FragColor = vec4(c.rgb * f, f * claro);
}`;
export const POEIRA = { vento: 0, vortice: 1, areia: 2, explosao: 3, brasa: 4, onda: 5, nevoa: 6 };

// Lê os pontos cheios do desenho das letras: [x, y, ordem] a partir do centro.
export function criarAmostra() {
  const cv = document.createElement('canvas'), x = cv.getContext('2d', { willReadFrequently: true });

  // caixa: posição de cada letra (ver medirFala em natal.js)
  return ({ w, h, em, fonte, itens }) => {
    if (!(w > 0 && h > 0)) return [];
    cv.width = Math.ceil(w); cv.height = Math.ceil(h);
    x.font = fonte;
    x.textBaseline = 'alphabetic';
    const mt = x.measureText('x'), sobe = mt.fontBoundingBoxAscent, desce = mt.fontBoundingBoxDescent;
    for (const l of itens) x.fillText(l.txt, l.x, l.y + (l.h - sobe - desce) / 2 + sobe);
    const d = x.getImageData(0, 0, cv.width, cv.height).data;
    const pts = [];
    const passo = Math.max(1, Math.round(em / 34));
    for (const l of itens) {
      const x1 = Math.min(cv.width, Math.ceil(l.x + l.w)), y1 = Math.min(cv.height, Math.ceil(l.y + l.h));
      for (let b = Math.max(0, Math.floor(l.y)); b < y1; b += passo) for (let a = Math.max(0, Math.floor(l.x)); a < x1; a += passo) if (d[(b * cv.width + a) * 4 + 3] > 110) pts.push([a - w / 2, b - h / 2, l.ordem]);
    }
    return pts;
  };
}

export function criarEscrita(gl, compila) {
  const pr = compila(VS, FS);
  if (!pr) return null;
  const U = {};
  for (const n of ['centro', 'tela', 'i', 's', 't', 'em', 'px', 'dia', 'est']) U[n] = gl.getUniformLocation(pr, n);
  const aP = gl.getAttribLocation(pr, 'p'), aR = gl.getAttribLocation(pr, 'r');
  const MAX = 5200;
  const rnd = sorteio(31), sorte = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, sorte);
  gl.bufferData(gl.ARRAY_BUFFER, Float32Array.from({ length: MAX * 4 }, rnd), gl.STATIC_DRAW);
  const pontosDe = criarAmostra();

  function amostra(f) {
    const pts = pontosDe(f.caixa);
    const n = Math.min(MAX, pts.length), dados = new Float32Array(n * 3);
    for (let i = 0; i < n; i++) dados.set(pts[n === pts.length ? i : Math.floor(rnd() * pts.length)], i * 3);
    f.buf ??= gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, f.buf);
    gl.bufferData(gl.ARRAY_BUFFER, dados, gl.STATIC_DRAW);
    f.n = n;
  }

  return (falas, W, H, dpr, t) => {
    let ligado = false;
    for (const f of falas) {
      if (!f.on || !f.caixa || f.poeira == null || (f.i >= 1 && f.s <= 0) || f.s >= 1) continue;
      if (!f.n) amostra(f);
      if (!ligado) {
        ligado = true;
        gl.useProgram(pr);
        gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
        gl.uniform2f(U.tela, W, H);
        gl.uniform1f(U.t, t);
        gl.enableVertexAttribArray(aP); gl.enableVertexAttribArray(aR);
        gl.bindBuffer(gl.ARRAY_BUFFER, sorte);
        gl.vertexAttribPointer(aR, 4, gl.FLOAT, false, 0, 0);
      }
      gl.bindBuffer(gl.ARRAY_BUFFER, f.buf);
      gl.vertexAttribPointer(aP, 3, gl.FLOAT, false, 0, 0);
      gl.uniform2f(U.centro, f.caixa.cx, f.caixa.cy);
      gl.uniform1f(U.i, f.i); gl.uniform1f(U.s, f.s);
      gl.uniform1f(U.em, f.caixa.em);
      gl.uniform1f(U.px, Math.max(1.7, f.caixa.em / 30) * dpr);
      gl.uniform1f(U.dia, f.dia ? 1 : 0);
      gl.uniform1f(U.est, f.s > 0 ? f.poeira[1] : f.poeira[0]);
      gl.drawArrays(gl.POINTS, 0, f.n);
    }
  };
}
