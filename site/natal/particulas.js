// Milhares de pontos de luz em 3D que saem de uma forma e viram outra.
// A posição de cada ponto é calculada na placa de vídeo; as formas vêm de formas.js.
// Sem WebGL, luzes2d.js faz o mesmo papel com menos pontos.
import { sorteio } from './base.js?v=10';
import { criarFormas } from './formas.js?v=10';
import { criarEscrita } from './escrita.js?v=10';

const VS = `
attribute vec3 a, b, ca, cb; attribute vec4 r;
uniform float m, t, funil, caos, onda, fase, tam, px, asp, esc, al;
uniform vec2 pos; uniform mat3 rot;
uniform vec4 vao; uniform float vaoY; // a luz abre espaço para a frase
varying vec4 c;
void main() {
  float e = clamp(m * 1.4 - r.x * .4, 0., 1.);
  e = e * e * (3. - 2. * e);
  vec3 p = mix(a, b, e);
  float anda = step(.02, distance(a, b));
  p = mix(p, (1. - e) * (1. - e) * a + e * e * b, funil * anda);
  // a areia nunca sai do vidro
  float vidro = .02 + .37 * pow(abs(p.y) / .68, 1.25);
  p.xz *= mix(1., min(1., vidro / max(length(p.xz), .001)), funil * anda);
  float q = sin(3.14159 * e) * caos * (.35 + r.y);
  p += q * vec3(sin(r.z * 6.283 + p.y * 3. + e * 4.), cos(r.w * 6.283 + p.x * 3. + e * 3.), sin(r.y * 6.283 + e * 5.));
  p.y += onda * (sin(p.x * 3.1 + fase + p.y * 5.) * .7 + sin(p.x * 7.3 - fase * 1.7 + p.y * 9.) * .3) * (1. - .55 * abs(p.x) / asp);
  p += .006 * vec3(sin(t + r.x * 40.), cos(t * 1.2 + r.y * 40.), 0.);
  p = rot * (p * esc);
  p.xy += pos;
  float z = 3.2 - p.z;
  gl_Position = z < .15 ? vec4(9., 9., 9., 1.) : vec4(p.x / asp * 3.2 / z, p.y * 3.2 / z, 0., 1.);
  vec2 d = (gl_Position.xy - vec2(0., vaoY)) / vao.xy;
  float l2 = max(dot(d, d), .0004);
  float abre = vao.z * (onda > .01 ? 1. : .45 + 1.7 * r.x * r.z); // borda difusa, menos nas cordas
  if (z >= .15) gl_Position.xy = d * sqrt((l2 + abre) / l2) * vao.xy + vec2(0., vaoY);
  gl_PointSize = min(px * tam * (.55 + r.y * r.y * r.y * 2.4) * 3.2 / z, px * 14.);
  c = vec4(mix(ca, cb, e), al * (.6 + .4 * sin(t * (1. + r.w * 2.5) + r.z * 40.)) * smoothstep(.15, .9, z) * mix(1., .12 + .88 * smoothstep(.55, 1.7, l2), vao.w));
}`;
const FS = `
precision mediump float; varying vec4 c;
void main() {
  float d = length(gl_PointCoord - .5) * 2.;
  float f = (1. - smoothstep(0., 1., d)); f = f * f * .75 + (1. - smoothstep(.2, .42, d)) * .6;
  gl_FragColor = vec4(c.rgb * f * c.a, 0.);
}`;

export function criarLuzes(cv) {
  const gl = cv.getContext('webgl', { alpha: true, premultipliedAlpha: true, antialias: false });
  if (!gl) return null;
  const N = innerWidth * innerHeight > 500000 ? 15000 : 11000;
  function compila(vs, fs) {
    const prog = gl.createProgram();
    for (const [tipo, src] of [[gl.VERTEX_SHADER, vs], [gl.FRAGMENT_SHADER, fs]]) {
      const s = gl.createShader(tipo);
      gl.shaderSource(s, src);
      gl.compileShader(s);
      if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) { console.warn(gl.getShaderInfoLog(s)); return null; }
      gl.attachShader(prog, s);
    }
    gl.linkProgram(prog);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) { console.warn(gl.getProgramInfoLog(prog)); return null; }
    return prog;
  }
  const pr = compila(VS, FS);
  if (!pr) return null;
  gl.useProgram(pr);
  const U = {};
  for (const n of ['m', 't', 'funil', 'caos', 'onda', 'fase', 'tam', 'px', 'asp', 'esc', 'al', 'pos', 'rot', 'vao', 'vaoY']) U[n] = gl.getUniformLocation(pr, n);
  const ligar = []; // os dois programas dividem os mesmos encaixes
  const liga = (nome, tam) => {
    const buf = gl.createBuffer(), loc = gl.getAttribLocation(pr, nome);
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribPointer(loc, tam, gl.FLOAT, false, 0, 0);
    ligar.push(() => { gl.bindBuffer(gl.ARRAY_BUFFER, buf); gl.enableVertexAttribArray(loc); gl.vertexAttribPointer(loc, tam, gl.FLOAT, false, 0, 0); });
    return (dados, uso = gl.DYNAMIC_DRAW) => { gl.bindBuffer(gl.ARRAY_BUFFER, buf); gl.bufferData(gl.ARRAY_BUFFER, dados, uso); };
  };
  const envia = { a: liga('a', 3), b: liga('b', 3), ca: liga('ca', 3), cb: liga('cb', 3) };
  const r0 = sorteio(77);
  liga('r', 4)(Float32Array.from({ length: N * 4 }, r0), gl.STATIC_DRAW);
  gl.enable(gl.BLEND);
  const escreve = criarEscrita(gl, compila);

  const { forma, ajusta } = criarFormas(N);

  let par = '';
  return {
    medir(w, h, hUtil, dpr) {
      cv.width = Math.round(w * dpr); cv.height = Math.round(hUtil * dpr);
      cv.style.height = `${hUtil}px`;
      gl.viewport(0, 0, cv.width, cv.height);
      const asp = w / hUtil;
      ajusta(asp); par = '';
      gl.useProgram(pr);
      gl.uniform1f(U.asp, asp);
      gl.uniform1f(U.px, Math.max(2.1, hUtil / 330) * dpr);
    },
    esvazia() { ajusta(); par = ''; }, // as letras dependem da fonte carregada
    escreve,
    desenha(de, para, m, o, t) {
      gl.clearColor(0, 0, 0, 0);
      gl.clear(gl.COLOR_BUFFER_BIT);
      if (o.al <= 0.004) return;
      gl.useProgram(pr);
      gl.blendFunc(gl.ONE, gl.ONE); // alfa 0 + cor = luz somada ao que está atrás
      for (const f of ligar) f();
      if (par !== `${de}|${para}`) {
        const A = forma(de), B = forma(para);
        envia.a(A.p); envia.ca(A.c); envia.b(B.p); envia.cb(B.c);
        par = `${de}|${para}`;
      }
      const cy = Math.cos(o.ry), sy = Math.sin(o.ry), cX = Math.cos(o.rx), sX = Math.sin(o.rx), cz = Math.cos(o.rz), sz = Math.sin(o.rz);
      // Rx * Ry * Rz, por colunas
      gl.uniformMatrix3fv(U.rot, false, [
        cy * cz, cX * sz + sX * sy * cz, sX * sz - cX * sy * cz,
        -cy * sz, cX * cz - sX * sy * sz, sX * cz + cX * sy * sz,
        sy, -sX * cy, cX * cy,
      ]);
      gl.uniform2f(U.pos, o.x, o.y);
      gl.uniform4f(U.vao, o.vao.w, o.vao.h, o.vao.f * o.abre, o.vao.f * (1 - o.abre));
      gl.uniform1f(U.vaoY, o.vao.y);
      for (const n of ['funil', 'caos', 'onda', 'fase', 'tam', 'esc', 'al']) gl.uniform1f(U[n], o[n]);
      gl.uniform1f(U.m, m);
      gl.uniform1f(U.t, t);
      gl.drawArrays(gl.POINTS, 0, N);
    },
  };
}
