// Abertura: a tela inteira é um globo de neve. Agitar (balançar o celular, arrastar, tocar ou
// tentar rolar) junta energia; a neve cresce, toma a tela e, no branco,
// aparece o título. Só então a rolagem destrava.
import { balanco, aoBalancar, pedeSensor } from './balanco.js?v=10';
import { clamp, lista } from './base.js?v=10';

const NEVE = 2.3, TITULO = 1.5; // segundos

export function criarAbertura({ C, fala, letras, rolou }) {
  const raiz = document.documentElement, botao = document.getElementById('globo'), { V } = C;
  const flocos = lista(1500, () => ({ x: Math.random() - 0.5, y: Math.random() - 0.55, vx: 0, vy: 0, p: 0.6 + Math.random() * 0.8 }));
  flocos.n = 0;
  const g = { x: 0, y: 0, vx: 0, vy: 0, rot: 0, ax: 0, ay: 0 }; // mola que segura o globo
  let espalhou = false, avisou = false, fase, relogio, energia, agito, mao = null;

  let branco = 0; // ao voltar do fim, o branco do título se desfaz sobre o globo
  function recomeca(volta = false) {
    branco = volta ? 1 : 0;
    fase = 'globo'; relogio = 0; energia = 0; agito = 0.25;
    fala.i = fala.s = 0; fala.on = true;
    abertura.titulo = 0;
    raiz.classList.add('trancado');
    raiz.classList.remove('nevando');
    botao.disabled = false;
  }
  function libera() {
    fase = 'pronto'; fala.on = false; abertura.titulo = 1;
    raiz.classList.remove('trancado', 'nevando');
  }
  function agita(forca, dx = 0, dy = 0) {
    if (fase !== 'globo') return;
    agito = Math.min(1.6, agito + forca * 2.4);
    energia += forca;
    g.vx += dx; g.vy += dy;
    if (energia >= 1) {
      fase = 'neve'; relogio = 0; mao = null;
      raiz.classList.add('nevando');
      botao.disabled = true;
      navigator.vibrate?.(60);
    }
  }

  /* ── jeitos de agitar ── */
  const tranco = () => (Math.random() < 0.5 ? -1 : 1) * V.H * 1.1;
  botao.addEventListener('pointerdown', (e) => { mao = { x: e.clientX, y: e.clientY, x0: e.clientX, y0: e.clientY, andou: 0 }; try { botao.setPointerCapture(e.pointerId); } catch { /* ponteiro já solto */ } });
  botao.addEventListener('pointermove', (e) => {
    if (!mao) return;
    const dx = e.clientX - mao.x, dy = e.clientY - mao.y, d = Math.hypot(dx, dy);
    mao.x = e.clientX; mao.y = e.clientY; mao.andou += d;
    if (mao.andou > 12) agita((d / V.H) * 0.42);
  });
  for (const ev of ['pointerup', 'pointercancel']) botao.addEventListener(ev, () => { mao = null; });
  // clique e teclado: cada toque é um tranco
  botao.addEventListener('click', () => { pedeSensor(); agita(0.26, tranco(), -V.H * 0.5); });
  const rola = (forca) => { if (fase === 'globo') agita(forca, tranco() * 0.12); };
  addEventListener('wheel', (e) => rola(Math.min(0.06, Math.abs(e.deltaY) / 2500)), { passive: true });
  addEventListener('keydown', (e) => { if (['ArrowDown', 'PageDown'].includes(e.key)) rola(0.26); });
  aoBalancar((forca, dx, dy) => agita(forca, dx * V.H * 0.05, -dy * V.H * 0.05));

  function fisica(dt, t) {
    const { W, H } = V, R = Math.min(W, H) * 0.3, lado = W / H / 2 + 0.03;
    // a primeira medida da tela só chega aqui: espalha a neve na largura toda
    if (!espalhou) { espalhou = true; for (const f of flocos) f.x *= lado * 2; }
    const alvoX = mao ? clamp(mao.x - mao.x0, -R * 0.55, R * 0.55) : 0, alvoY = mao ? clamp(mao.y - mao.y0, -R * 0.45, R * 0.45) : 0;
    const rijo = mao ? 260 : 130, freio = mao ? 20 : 7;
    const ax = (alvoX - g.x) * rijo - g.vx * freio, ay = (alvoY - g.y) * rijo - g.vy * freio;
    g.vx += ax * dt; g.vy += ay * dt;
    g.x = clamp(g.x + g.vx * dt, -R * 0.7, R * 0.7); g.y = clamp(g.y + g.vy * dt, -R * 0.6, R * 0.6);
    g.rot = clamp((g.vx / H) * 0.03, -0.1, 0.1) + (g.x / R) * 0.05;
    agito *= Math.exp(-dt * 0.9);
    if (fase === 'globo') energia = Math.max(0, energia - dt * 0.02);
    flocos.n = Math.floor(330 + 1170 * clamp(energia));
    const fx = clamp((-ax / H) * 0.03, -5, 5), fy = clamp((-ay / H) * 0.03, -5, 5);
    for (let i = 0; i < flocos.n; i++) {
      const f = flocos[i], turb = agito * 1.7;
      f.vx += (fx * f.p + Math.sin(f.y * 7 + t * 3 + i) * (turb + 0.05) - f.y * agito * 2.2) * dt;
      f.vy += (fy * f.p + 0.2 * f.p + Math.cos(f.x * 7 - t * 2.6 + i * 1.7) * turb + f.x * agito * 2.2) * dt;
      const arrasto = Math.exp(-dt * 2);
      f.vx *= arrasto; f.vy *= arrasto;
      f.x += f.vx * dt; f.y += f.vy * dt;
      // bate nas paredes de vidro, que são as bordas da tela
      if (Math.abs(f.x) > lado) { f.x = Math.sign(f.x) * lado; f.vx *= -0.5; }
      if (f.y < -0.54) { f.y = -0.54; f.vy = Math.abs(f.vy) * 0.5; }
      const chao = C.chaoGlobo(f.x) + 0.012;
      if (f.y > chao) {
        f.y = chao; f.vy *= -0.2; f.vx *= 0.8;
        // com o globo calmo, a neve que assentou volta a cair do alto
        if (agito < 0.25 && Math.random() < dt * 0.5) { f.x = (Math.random() * 2 - 1) * lado; f.y = -0.54; f.vx = f.vy = 0; }
      }
    }
  }

  const abertura = {
    titulo: 0, // quanto do título já se formou
    recomeca,
    passa(dt, t, p) {
      if (fase === 'pronto') return;
      if (rolou() && p > 0.2) { libera(); return; } // página reaberta no meio, ou rolagem por leitor de tela
      relogio += dt;
      if (balanco.sente && !avisou) { avisou = true; document.getElementById('como').textContent = 'Balance o celular ou toque na tela'; }
      branco = Math.max(0, branco - dt / 1.2);
      fisica(dt, t);
      if (fase === 'globo') fala.i = clamp(relogio / 1.6);
      if (fase === 'neve') {
        fala.s = clamp(relogio / 1.1);
        if (relogio > NEVE) { fase = 'titulo'; relogio = 0; }
      } else if (fase === 'titulo') {
        abertura.titulo = clamp(relogio / TITULO);
        if (relogio > TITULO) libera();
      }
      if (fala.on) {
        letras(fala, 0);
        fala.el.style.transform = `translate(${g.x}px, ${g.y}px) rotate(${g.rot}rad)`;
      }
    },
    desenha(t, derrete) {
      if (fase === 'globo' || fase === 'neve') {
        const q = fase === 'neve' ? clamp(relogio / NEVE) : 0;
        C.globo(g, flocos);
        C.tempestade(q, t);
        if (fase === 'globo' && branco > 0) C.brancura(branco);
      } else C.degelo(derrete, t);
    },
  };
  recomeca();
  return abertura;
}
