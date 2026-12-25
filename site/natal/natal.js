// Recado de Natal: tudo na tela é função da posição da rolagem.
// Cada ato tem cenário (cenarios.js), luzes em 3D (particulas.js) e jeito
// próprio de trazer o texto (FX, aqui). Os tempos saem do HTML.
import { TAU, clamp, mix, seg, suave, sai, entra, salta, cor } from './base.js?v=10';
import { criarCenarios } from './cenarios.js?v=10';
import { criarLuzes } from './particulas.js?v=10';
import { criarLuzes2d } from './luzes2d.js?v=10';
import { balanco, aoBalancar, pedeSensor } from './balanco.js?v=10';
import { criarAbertura } from './abertura.js?v=10';
import { POEIRA } from './escrita.js?v=10';
import { criarMusica } from './musica.js?v=10';

const $ = (id) => document.getElementById(id);
const aviso = $('aviso');
$('enviar').addEventListener('click', async () => {
  const url = location.origin + location.pathname;
  try {
    if (navigator.share) await navigator.share({ title: document.title, url });
    else {
      await navigator.clipboard.writeText(url);
      aviso.textContent = 'Link copiado.';
    }
  } catch (e) {
    if (e.name !== 'AbortError') aviso.textContent = 'Copie o link na barra de endereço para enviar.';
  }
});
if (document.documentElement.classList.contains('filme')) filme();

function filme() {
  /* ── tempos ── */
  const TELA = 0.52; // telas de rolagem por unidade; maior = mais devagar
  const T = {}; // ato -> { a, b, f: [falas] }
  const falas = [];
  let fim = 0;
  for (const ato of document.querySelectorAll('.ato')) {
    const A = (T[ato.id] = { a: fim, f: [], el: ato });
    fim += +ato.dataset.antes || 0;
    const itens = ato.matches('.c') ? [ato] : ato.querySelectorAll('.c');
    for (const el of itens) {
      fim += +el.dataset.antes || 0;
      const txt = el.textContent.trim().replace(/\s+/g, ' ');
      const dura = +el.dataset.dura || 0.46 + txt.split(' ').length * 0.055;
      const f = { el, txt, a: fim, b: fim + dura, fx: el.dataset.fx || ato.dataset.fx, y: +(el.dataset.y || ato.dataset.y || 50), dia: el.matches('.manha .c, .dia'), on: false, i: 0, s: 0 };
      fim = f.b;
      falas.push(f);
      A.f.push(f);
      dividir(f);
    }
    fim += +ato.dataset.depois || 0;
    A.b = fim;
  }
  // os votos finais usam a mesma poeira, sem saída
  document.querySelectorAll('.votos > *').forEach((el, n) => {
    const a = T.fim.a + 0.8 + n * 0.3;
    const f = { el, txt: el.textContent.trim(), a, b: a + 1.1, fx: 'final', dia: false, on: false, i: 0, s: 0 };
    dividir(f);
    f.fim = true;
    falas.push(f);
  });
  const FIM = T.fim.a + 1.7;
  const ini = (id) => T[id].a, ate = (id) => T[id].b;
  const em = (id, q) => mix(T[id].a, T[id].b, q);
  // presença de um ato: 0 fora, 1 dentro, com entrada e saída suaves
  const env = (p, id, e = 0.3, s = 0.3) => suave(seg(p, ini(id), ini(id) + e)) * (1 - suave(seg(p, ate(id) - s, ate(id))));

  // Texto inteiro para leitores de tela; letras soltas só para o olho.
  function dividir(f) {
    const sr = document.createElement('span');
    sr.className = 'sr';
    sr.textContent = f.txt;
    const v = document.createElement('span');
    v.className = 'v';
    v.setAttribute('aria-hidden', 'true');
    f.letras = [];
    for (const no of [...f.el.childNodes]) {
      if (no.nodeName === 'BR') { v.append(document.createElement('br')); continue; }
      for (const parte of no.textContent.split(/(\s+)/)) {
        if (!parte) continue;
        if (!parte.trim()) { v.append(' '); continue; }
        const p = document.createElement('span');
        p.className = 'p';
        for (const l of parte) {
          const s = document.createElement('span');
          s.className = 'l';
          s.textContent = l;
          p.append(s);
          f.letras.push(s);
        }
        v.append(p);
      }
    }
    f.v = v;
    f.fim = false;
    f.sorte = f.letras.map((_, i) => ((i * 7919 + f.txt.length * 31) % 101) / 101);
    f.el.replaceChildren(sr, v);
  }

  /* ── medidas ── */
  const cv = $('cena');
  const C = criarCenarios(cv.getContext('2d'));
  const { V, cx } = C;
  const luz = criarLuzes($('luzes')) || criarLuzes2d($('luzes'));
  const recado = $('recado');
  const passo = () => V.H * TELA;
  let dpr = 1, larg = 0;
  function medir() {
    if (innerWidth === larg && Math.abs(recado.clientHeight - V.H) < 2) return;
    const onde = larg ? scrollY / passo() : null;
    larg = innerWidth;
    V.W = cv.clientWidth; V.HL = cv.clientHeight; V.H = recado.clientHeight;
    V.k = V.H / 900; V.HY = V.H * 0.82;
    dpr = Math.min(devicePixelRatio || 1, 1.75);
    cv.width = Math.round(V.W * dpr); cv.height = Math.round(V.HL * dpr);
    luz?.medir(V.W, V.HL, V.H, dpr);
    for (const f of falas) f.el.style.top = `${f.y}%`;
    for (const f of [...falas, agite]) medirFala(f);
    $('trilho').style.height = `${FIM * passo() + V.H}px`;
    if (onde != null) scrollTo(0, onde * passo());
  }

  /* ── letras ──
     Cada fala entra letra a letra, junto com a poeira (escrita.js), e sai do
     mesmo jeito. ordem = quem vai primeiro; poeira = [chegada, partida];
     entra/sai recebem 1 -> 0 e 0 -> 1 e devolvem o transform da letra. */
  const P = POEIRA, SAIDA = 0.2, R1 = (r) => r - 0.5;
  // giro em volta do centro da frase; l.dx e l.dy = distância até ele, em em
  const roda = (l, q, voltas, cresce) => {
    const a = q * voltas, k = 1 + q * cresce;
    return `translate(${(l.dx * Math.cos(a) - l.dy * Math.sin(a)) * k - l.dx}em, ${(l.dx * Math.sin(a) + l.dy * Math.cos(a)) * k - l.dy}em) rotate(${a}rad)`;
  };
  const JEITO = {
    respira: { ordem: 'meio', poeira: [P.brasa, P.brasa],
      entra: (q, l) => `translate3d(${l.dx * q * 0.7}em, ${q * 0.5}em, ${-q * 5}em) rotateY(${q * 100}deg)`,
      sai: (q, l) => `translate3d(${l.dx * q * 0.5}em, ${-q * (1 + l.r * 2)}em, 0) rotateZ(${R1(l.r) * q * 70}deg) scale(${1 - q * 0.6})` },
    foco: { ordem: 'sorte', poeira: [P.nevoa, P.nevoa],
      entra: (q, l) => `translate3d(${R1(l.r) * q * 2}em, ${R1(l.r2) * q * 2}em, ${q * 6}em) rotateX(${R1(l.r) * q * 160}deg)`,
      sai: (q, l) => `translate3d(${R1(l.r2) * q * 3}em, ${R1(l.r) * q * 2}em, ${-q * 14}em) rotateY(${R1(l.r) * q * 200}deg)` },
    onda: { ordem: 'x', poeira: [P.onda, P.onda], vive: (t, l) => `translateY(${Math.sin(l.o * 7 - t * 8) * 0.07}em) rotate(${Math.cos(l.o * 7 - t * 8) * 1.4}deg)`,
      entra: (q, l) => `translateY(${Math.sin(l.o * 9 + q * 7) * q * 2.4}em) rotate(${Math.cos(l.o * 9 + q * 7) * q * 80}deg) scaleY(${1 + q * 1.6})`,
      sai: (q, l) => `translateY(${Math.sin(l.o * 9 - q * 7) * q * 2.8}em) rotate(${-Math.cos(l.o * 9 - q * 7) * q * 90}deg) scaleY(${1 + q})` },
    giro: { ordem: 'meio', poeira: [P.vortice, P.vortice],
      entra: (q, l) => `${roda(l, q, 3.4, 1.4)} scale(${1 - q * 0.6})`,
      sai: (q, l) => `${roda(l, q, 3.4, 1.8)} scale(${1 - q * 0.5})` },
    tunel: { ordem: 'meio', poeira: [P.explosao, P.explosao],
      entra: (q, l) => `translate3d(0, 0, ${-q * 60}em) rotateZ(${R1(l.r) * q * 120}deg)`,
      sai: (q, l) => `translate3d(${l.dx * q}em, ${R1(l.r) * q * 3}em, ${q * 9}em) rotateZ(${R1(l.r) * q * 60}deg)` },
    atravessa: { ordem: 'meio', poeira: [P.explosao, P.explosao],
      entra: (q, l) => `translate3d(0, 0, ${-q * 26}em) rotateY(${q * 180}deg)`,
      sai: (q, l) => `translate3d(${l.dx * q * 0.8}em, ${l.dy * q * 1.4}em, ${q * 8.5}em) rotateX(${R1(l.r) * q * 120}deg)` },
    brota: { ordem: 'sorte', poeira: [P.brasa, P.vento], mola: true,
      entra: (q, l) => `translateY(${q * 0.4}em) scale(${1 - q}) rotate(${q * (l.r < 0.5 ? -140 : 140)}deg)`,
      sai: (q, l) => `translate(${q * (3 + l.r * 5)}em, ${Math.sin(q * 6 + l.r * 6) * 0.7 + q * 1.5}em) rotate3d(1, ${l.r}, .5, ${q * 400}deg)` },
    nascente: { ordem: 'x', poeira: [P.brasa, P.areia],
      entra: (q) => `translateY(${q * 1.7}em) rotateX(${-q * 110}deg) scaleY(${1 + q * 0.8})`,
      sai: (q, l) => `translateY(${q * 1.9}em) rotateX(${q * 110}deg) skewX(${R1(l.r) * q * 40}deg)` },
    eco: { ordem: 'x', poeira: [P.vento, P.vento],
      entra: (q) => `rotateY(${q * 270}deg) scale(${1 - q * 0.4})`,
      sai: (q) => `rotateY(${-q * 270}deg) scale(${1 - q * 0.4})` },
    tomba: { ordem: 'x', poeira: [P.areia, P.areia], mola: true,
      entra: (q, l) => `translateY(${-q * 2.2}em) rotateX(${q * 170}deg) rotateZ(${R1(l.r) * q * 50}deg)`,
      sai: (q, l) => `translate(${q * 0.5}em, ${q * q * 3}em) rotateZ(${q * (90 + l.r * 60)}deg)` },
    areia: { ordem: 'sorte', poeira: [P.areia, P.areia],
      entra: (q, l) => `translateY(${-q * (1.5 + l.r * 3)}em) rotate(${R1(l.r2) * q * 200}deg) scale(${1 - q * 0.5})`,
      sai: (q, l) => `translate(${R1(l.r2) * q}em, ${q * (1.5 + l.r * 3)}em) rotate(${R1(l.r) * q * 260}deg) scale(${1 - q * 0.7})` },
    solta: { ordem: 'sorte', poeira: [P.vortice, P.explosao],
      entra: (q, l) => `${roda(l, q, 2, 1)} translate3d(${R1(l.r) * q * 5}em, ${R1(l.r2) * q * 5}em, ${-q * 6}em) rotate3d(${l.r}, ${l.r2}, .4, ${q * 260}deg)`,
      sai: (q, l) => `translate3d(${(l.dx * 1.2 + R1(l.r) * 6) * q}em, ${(l.dy * 2 + R1(l.r2) * 7) * q}em, ${q * 7}em) rotate3d(${l.r2}, ${l.r}, .6, ${q * 420}deg)` },
    explode: { ordem: 'meio', poeira: [P.explosao, P.explosao], mola: true,
      entra: (q, l) => `translate3d(${l.dx * q * 0.6}em, 0, ${q * 9}em) rotateZ(${R1(l.r) * q * 90}deg)`,
      sai: (q, l) => `translate3d(${l.dx * q * 1.3}em, ${(l.dy + R1(l.r)) * q * 3}em, 0) rotateZ(${R1(l.r) * q * 240}deg) scale(${1 - q * 0.5})` },
    sobe: { ordem: 'x', poeira: [P.brasa, P.vento], mola: true,
      entra: (q, l) => `translateY(${q * 2.4}em) rotateZ(${(l.j % 2 ? 1 : -1) * q * 100}deg) scale(${1 - q * 0.8})`,
      sai: (q, l) => `translate(${q * (2 + l.r * 4)}em, ${-q * (2 + l.r * 3)}em) rotate3d(.4, 1, .3, ${q * 330}deg)` },
    vira: { ordem: 'x', poeira: [P.nevoa, P.vento],
      entra: (q) => `rotateX(${q * 540}deg)`,
      sai: (q) => `rotateX(${-q * 540}deg) scale(${1 - q * 0.3})` },
    farol: { ordem: 'x', poeira: [P.nevoa, P.nevoa], parado: true,
      entra: () => 'none',
      sai: (q, l) => `translate3d(0, ${R1(l.r) * q}em, ${-q * 10}em)` },
    final: { ordem: 'x', poeira: [P.vortice, P.nevoa], mola: true,
      entra: (q, l) => `${roda(l, q, 1.6, 0.8)} translate3d(0, 0, ${-q * 8}em) rotateY(${q * 200}deg)`,
      sai: () => 'none' },
  };

  // Onde cada letra pousa. offset* ignora transforms, então serve a qualquer hora.
  function medirFala(f) {
    const jeito = JEITO[f.fx];
    if (!jeito) return;
    const cs = getComputedStyle(f.el), em = parseFloat(cs.fontSize), w = f.v.offsetWidth, h = f.v.offsetHeight;
    const g = f.v.getBoundingClientRect();
    let x0 = 1e9, x1 = -1e9;
    const itens = f.letras.map((s, j) => {
      const p = s.parentNode, x = p.offsetLeft + s.offsetLeft, y = p.offsetTop + s.offsetTop;
      x0 = Math.min(x0, x); x1 = Math.max(x1, x + s.offsetWidth);
      return { txt: s.textContent, x, y, w: s.offsetWidth, h: s.offsetHeight, j };
    });
    for (const l of itens) {
      const cxl = l.x + l.w / 2, u = (cxl - x0) / Math.max(1, x1 - x0);
      l.dx = (cxl - w / 2) / em; l.dy = (l.y + l.h / 2 - h / 2) / em;
      l.r = f.sorte[l.j]; l.r2 = (l.r * 57.31 + l.j * 0.37) % 1;
      l.o = u;
      l.ordem = jeito.ordem === 'x' ? u : jeito.ordem === 'meio' ? Math.min(1, Math.abs(u - 0.5) * 2) : l.r;
    }
    f.caixa = { w, h, em, itens, cx: g.left + w / 2, cy: g.top + h / 2, tw: x1 - x0, th: h, fonte: `${cs.fontStyle} 600 ${em}px "Cormorant Garamond", Georgia, serif` };
    f.poeira = jeito.poeira;
    f.n = 0;
  }

  const QUENTE = ['#ffcf5c', '#e0812a'];
  function letras(f, t) {
    const J = JEITO[f.fx], base = f.dia ? '#17204d' : '#fdf3dc', quente = QUENTE[f.dia ? 1 : 0];
    f.caixa.itens.forEach((l, j) => {
      const e = J.parado ? 1 : clamp(f.i * 1.6 - l.ordem * 0.6), z = clamp(f.s * 1.6 - l.ordem * 0.6), st = f.letras[j].style;
      if (z > 0) {
        st.opacity = 1 - suave(seg(z, 0.05, 0.62));
        st.transform = J.sai(z ** 1.7, l);
        st.color = cor(base, quente, seg(z, 0, 0.3));
      } else {
        st.opacity = suave(seg(e, 0.3, 0.8));
        const q = 1 - (J.mola ? salta(e) : sai(e));
        st.transform = e < 1 ? J.entra(q, l) : J.vive ? J.vive(t, l) : 'none';
        st.color = e < 1 ? cor(quente, base, seg(e, 0.6, 1)) : base;
      }
    });
  }

  function textos(p) {
    for (const f of falas) {
      if (f.fx === 'lista') {
        const dentro = p > ini('planos') && p < ate('planos'), i = seg(p, f.a, f.b - 0.1);
        f.el.style.visibility = dentro ? 'visible' : 'hidden';
        if (!dentro) continue;
        f.v.style.clipPath = `inset(-20% ${(1 - i) * 100}% -20% -5%)`;
        f.el.style.setProperty('--ok', salta(seg(i, 0.75, 1)));
        continue;
      }
      const dentro = p >= f.a && (f.fim || p < f.b + SAIDA);
      if (dentro !== f.on) { f.on = dentro; f.el.style.visibility = dentro ? 'visible' : 'hidden'; }
      if (!dentro) continue;
      if (f.fx === 'letreiro') { f.v.style.opacity = 0; continue; } // desenhado no cenário
      if (f.fx === 'luzes') { f.v.style.opacity = luz ? 0 : 1; continue; } // escrito pelas partículas
      const d = f.b - f.a, t = (p - f.a) / d;
      f.i = f.el.closest('#capa') ? abertura.titulo : seg(p, f.a, f.a + Math.min(d * 0.55, 0.42));
      f.s = f.fim ? 0 : seg(p, f.b - 0.1, f.b + SAIDA);
      letras(f, t);
      if (f.fx === 'farol') { // só aparece onde a luz passa
        const a = suave(seg(t, 0.32, 0.55)), x = mix(mix(-10, 110, suave(clamp(t / 0.5))), 50, a), r = mix(1.7, 9, a);
        f.v.style.webkitMaskImage = f.v.style.maskImage = f.s > 0 ? 'none' : `radial-gradient(circle ${r}em at ${x}% 50%, #000 35%, transparent)`;
        f.farol = { x, r };
      }
      if (f.fx === 'eco') {
        f.ecos ??= [1, 2, 3, 4, 5].map(() => {
          const e = f.v.cloneNode(true);
          e.classList.add('ecos');
          for (const l of e.querySelectorAll('.l')) l.removeAttribute('style');
          f.el.append(e);
          return e;
        });
        const abre = Math.sin(clamp(t * 1.1) * Math.PI);
        f.ecos.forEach((e, n) => {
          const q = (n >> 1) + 1, lado = n % 2 ? 1 : -1;
          e.style.opacity = (0.5 / q) * suave(seg(f.i, 0.6, 1)) * (1 - f.s);
          e.style.transform = `translateY(${lado * q * abre * 1.75}em) scale(${1 - q * 0.1 * abre}) rotate(${lado * q * (1 - abre) * 4}deg)`;
        });
      }
    }
    // folha de caderno
    const A = T.planos, papel = A.el, dentro = p > A.a && p < A.b;
    papel.style.visibility = dentro ? 'visible' : 'hidden';
    if (dentro) {
      const e = sai(seg(p, A.a, A.a + 0.45)), s = seg(p, A.b - 0.6, A.b);
      papel.style.transform = `perspective(1200px) translateY(${(1 - e) * V.H * 0.9 + entra(s) * V.H * 1.1}px) rotateX(${(1 - e) * -70 + s * 60}deg) rotateY(${s * 210}deg) rotateZ(${mix(18, -3, e) + s * 50}deg) scale(${1 - s * 0.6})`;
    }
    // botões finais
    const v = suave(seg(p, T.fim.a + 1.35, T.fim.a + 1.65)), vivo = v > 0.6, el = T.fim.el;
    el.querySelector('.acoes').style.opacity = v;
    if (vivo !== T.fim.on) { T.fim.on = vivo; el.inert = !vivo; el.classList.toggle('vivo', vivo); }
    const convite = $('sacuda');
    convite.textContent = balanco.sente ? 'Balance o celular' : 'Toque na árvore';
    convite.style.opacity = sacudiu ? 0 : env(p, 'estacoes', 0.5, 0.2) * (1 - seg(p, em('estacoes', 0.6), em('estacoes', 0.7)));
    $('dica').style.opacity = suave(seg(abertura.titulo, 0.8, 1)) * (1 - seg(p, 0.05, 0.3));
  }

  /* ── luzes em 3D: em que instante cada forma está pronta ──
     [instante, duração da troca, forma, ajustes] */
  const meio = { al: 1, x: 0, y: 0, esc: 1, tam: 1, abre: 1, rx: 0, ry: 0, rz: 0, onda: 0, fase: 0, funil: 0, caos: 0.25, spin: 0 };
  const F = (id, n) => T[id].f[n];
  const emPe = innerWidth < innerHeight;
  const ARV = emPe ? { y: 0.22, esc: 0.66 } : { y: 0.3, esc: 0.57 };
  const PAUTA = { y: -0.66, onda: 0.13, rx: -0.2, abre: 0 }; // as linhas de música correm embaixo, longe da frase
  const roteiro = [
    [0, 0.01, 'poeira', { al: 0 }],
    [ini('musica') + 0.15, 0.55, 'pauta', PAUTA],
    [ini('ciclo') - 0.1, 0.01, 'pauta', PAUTA],
    [ini('ciclo') + 0.35, 0.45, 'infinito', { rx: -0.5, caos: 0.5, ...(emPe ? {} : { esc: 0.7 }) }],
    [ini('anos') + 0.4, 0.6, 'explosao', { caos: 0.1, al: 0.35 }],
    [ini('estacoes') + 0.1, 0.3, 'explosao', { al: 0 }],
    [ini('conta') - 0.3, 0.1, 'poeira', { al: 0 }],
    [ini('conta') + 0.3, 0.6, 'pauta', PAUTA],
    [ini('letra') - 0.1, 0.01, 'pauta', PAUTA],
    [ini('letra') + 0.2, 0.3, 'poeira', { al: 0.25 }],
    [ini('salomao') + 0.4, 0.4, 'poeira', { al: 0.7 }],
    [ini('sol') + 0.2, 0.3, 'poeira', { al: 0 }],
    [ini('onatal') - 0.35, 0.2, 'estrela', { al: 0, esc: 0.12, y: 1 }],
    [ini('onatal') - 0.05, 0.3, 'estrela', { esc: 0.3, y: 0 }],
    [ini('onatal') + 0.6, 0.65, 'txt:o Natal.', { caos: 0.9 }],
    [ate('onatal') - 0.2, 0.01, 'txt:o Natal.', {}],
    [ini('galatas') + 0.55, 0.75, 'areia0', { abre: 0, esc: 1.2, ry: 0.4, caos: 0.6 }],
    [F('plenitude', 0).a, 0.01, 'areia0', { abre: 0, esc: 1.2, ry: 0.8 }],
    [F('plenitude', 1).b, F('plenitude', 1).b - F('plenitude', 0).a, 'areia1', { abre: 0, esc: 1.2, ry: 2.2, funil: 1, caos: 0 }],
    [F('plenitude', 2).b, 0.5, 'estrela', { abre: 0, esc: 1.35, ry: TAU / 2, caos: 0.6 }],
    [ate('plenitude'), 0.01, 'estrela', { esc: 1.5, ry: TAU / 2 }],
    [ini('presos') + 0.5, 0.6, 'gaiola', { ry: 4.5, rx: 0.5, caos: 0.4 }],
    [ate('presos') - 0.5, 0.01, 'gaiola', { ry: 9, rx: 1.4 }],
    [ate('presos') + 0.05, 0.5, 'explosao', { ry: 9.5, rx: 1.4, caos: 0.2 }],
    [ini('belem') + 0.45, 0.4, 'poeira', { al: 0 }],
    [ini('vencer') - 0.2, 0.1, 'poeira', { al: 0.1 }],
    [ini('vencer') + 0.45, 0.65, 'cruz', { abre: 0, y: 0.1, esc: 1.25, caos: 0.7, ry: -0.5 }],
    [F('vencer', 2).b - 0.15, 0.01, 'cruz', { abre: 0, y: 0.1, esc: 1.25, ry: 0.5 }],
    [F('vencer', 3).a + 0.45, 0.6, 'explosao', { caos: 0.8, ry: 1 }],
    [ini('apocalipse') + 0.35, 0.4, 'poeira', { al: 0.6 }],
    [F('novas', 1).a - 0.3, 0.3, 'poeira', { al: 0 }],
    [ini('esperanca') + 0.2, 0.1, 'poeira', { al: 0 }],
    [ini('esperanca') + 0.8, 0.5, 'estrela', { esc: 0.34, y: 0.5, caos: 0.5 }],
    [ini('encontro'), 0.01, 'estrela', { esc: 0.4, y: 0.5 }],
    [ate('encontro') - 0.15, 0.01, 'estrela', { esc: 7, y: 0, rz: 0.5 }],
    [ini('farol') + 0.2, 0.3, 'poeira', { al: 0.15 }],
    [ate('farol') - 0.1, 0.01, 'poeira', { al: 0.15 }],
    [ini('centro') + 0.7, 0.8, 'galaxia', { rx: 0.75, ry: 1, caos: 0.5 }],
    [ate('centro'), 0.01, 'galaxia', { rx: 1.15, ry: 4.5 }],
    [ini('virada') + 0.45, 0.55, 'txt:2026', { y: 0.3, caos: 0.4 }],
    [F('virada', 0).b - 0.1, 0.01, 'txt:2026', { y: 0.3 }],
    [F('virada', 1).a + 0.28, 0.4, 'fogos', { caos: 0.05 }],
    [F('virada', 2).a + 0.35, 0.5, 'txt:2027', { y: 0.3, caos: 0.3 }],
    [ate('virada') - 0.35, 0.01, 'txt:2027', { y: 0.3 }],
    [ate('virada') + 0.1, 0.4, 'fogos', { caos: 0.05, al: 0.9 }],
    [ini('pergunta') + 0.6, 0.45, 'pauta', PAUTA],
    [ate('pergunta'), 0.01, 'pauta', PAUTA],
    [ini('fim') + 0.95, 0.95, 'arvore', { ...ARV, tam: 1.35, ry: 5, rx: 0.12, caos: 0.8 }],
    [FIM + 1, 0.01, 'arvore', { ...ARV, tam: 1.35, ry: 7.5, rx: 0.12 }],
  ].map(([t, d, nome, o]) => ({ t, d, nome, o: { ...meio, ...o } }));

  const vao = { w: 0.5, h: 0.2, y: 0, f: 0 };
  const rato = { x: 0, y: 0, ax: 0, ay: 0 };
  if (matchMedia('(hover: hover)').matches) addEventListener('pointermove', (e) => { rato.ax = e.clientX / innerWidth - 0.5; rato.ay = e.clientY / innerHeight - 0.5; });

  function luzes(p, t, dt) {
    if (!luz) return;
    let n = roteiro.findIndex((k) => k.t > p);
    if (n < 0) n = roteiro.length - 1;
    const B = roteiro[n], A = roteiro[Math.max(0, n - 1)];
    const q = seg(p, A.t, B.t), m = seg(p, Math.max(A.t, B.t - B.d), B.t);
    const o = {};
    const qs = suave(q);
    for (const c in meio) o[c] = mix(A.o[c], B.o[c], c === 'esc' ? q * q : qs);
    o.funil = B.o.funil; o.caos = B.o.caos;
    o.fase = p * 5 + t * 1.3;
    o.ry += rato.x * 0.35; o.rx += rato.y * 0.25;
    if (p >= ini('fim')) o.ry += t * 0.25 * seg(p, ini('fim') + 0.9, FIM); // árvore gira sozinha no fim
    if (B.nome === 'infinito' || A.nome === 'infinito') o.ry += Math.sin(p * 2.4) * 0.5;
    // o vão acompanha o tamanho da frase, com folga e sem trancos
    const f = [...falas].reverse().find((g) => g.on && g.caixa && g.fx !== 'luzes' && g.fx !== 'final' && g.fx !== 'letreiro' && g.i > 0);
    const alvo = f ? suave(f.i) * (1 - suave(f.s)) : 0;
    const pega = 1 - Math.exp(-dt * 9);
    vao.f += (alvo - vao.f) * pega;
    if (f) {
      vao.w += ((f.caixa.tw * 0.62) / (V.W / 2) - vao.w) * pega;
      vao.h += ((f.caixa.th * 0.8) / (V.H / 2) - vao.h) * pega;
      vao.y += (1 - (2 * f.caixa.cy) / V.H - vao.y) * pega;
    }
    // a árvore do fim fica inteira
    o.vao = { ...vao, f: vao.f * seg(p, ini('musica'), ini('musica') + 0.5) * (1 - seg(p, ini('fim'), ini('fim') + 0.5)) };
    luz.desenha(A.nome, B.nome, m, o, t);
    luz.escreve?.([agite, ...falas], V.W, V.H, dpr, t);
  }

  /* ── céu ── */
  const NOITE = ['#040818', '#0a1746', '#22307a'], BREU = ['#02040d', '#050a22', '#0b1440'], DIA = ['#8fc3ee', '#fbdcb8', '#ffe9b8'], ALTO = ['#6fb2ea', '#a9d6f5', '#e2f2fb'];
  const TARDE = ['#1c1f5c', '#6b3a78', '#e08a5a'], VINHO = ['#0d0720', '#2a1144', '#5a1f4f'], FUNDO = ['#03060f', '#0b1030', '#241a52'];
  const ceus = [
    [0, NOITE], [ini('ciclo'), VINHO], [ini('anos') + 0.4, BREU], [ini('estacoes') - 0.1, BREU],
    [ini('estacoes') + 0.3, ['#241a4d', '#7a3f72', '#c9708a']], [em('estacoes', 0.22), ['#241a4d', '#7a3f72', '#c9708a']],
    [em('estacoes', 0.3), ['#06345c', '#11688f', '#4fae9a']], [em('estacoes', 0.46), ['#06345c', '#11688f', '#4fae9a']],
    [em('estacoes', 0.55), ['#3a1420', '#8a3b1c', '#d9832f']], [em('estacoes', 0.7), ['#3a1420', '#8a3b1c', '#d9832f']],
    [em('estacoes', 0.79), ['#0d1c42', '#2c4a80', '#7f9cc8']], [ate('estacoes'), ['#0d1c42', '#2c4a80', '#7f9cc8']],
    [ini('planos') + 0.5, ['#0b1c30', '#17405a', '#2f6d74']], [ate('planos') - 0.4, ['#0b1c30', '#17405a', '#2f6d74']],
    [ini('conta') + 0.2, NOITE], [ini('letra') + 0.3, ['#3d0a1c', '#7a1526', '#a5242c']], [ate('letra') - 0.3, ['#3d0a1c', '#7a1526', '#a5242c']],
    [ini('salomao') + 0.3, VINHO], [ini('sol'), VINHO], [ate('sol'), VINHO], [ini('mas'), NOITE], [ate('mas') - 0.3, NOITE], [ini('onatal'), BREU], [ate('onatal'), BREU],
    [ini('plenitude'), FUNDO], [ini('presos') + 0.4, VINHO], [ini('belem') + 0.4, NOITE], [ate('portal'), NOITE],
    [ini('vencer') + 0.2, BREU], [F('novas', 0).b, BREU], [F('novas', 0).b + 0.6, DIA], [ini('comeco') + 0.6, DIA], [ate('comeco'), ALTO], [em('calendario', 0.92), ALTO],
    [ate('calendario'), TARDE], [ini('esperanca') + 0.6, NOITE], [ini('encontro'), NOITE], [ini('farol'), BREU], [ate('farol'), BREU],
    [ini('centro') + 0.5, FUNDO], [ini('virada'), FUNDO], [ini('virada') + 0.6, NOITE], [ini('pergunta'), NOITE], [ini('fim') + 0.8, ['#040818', '#0c1f4a', '#1c4a5c']], [FIM + 2, ['#040818', '#0c1f4a', '#1c4a5c']],
  ];
  const ceuEm = (p) => {
    let n = ceus.findIndex((c) => c[0] > p);
    if (n < 0) n = ceus.length - 1;
    const [a, A] = ceus[Math.max(0, n - 1)], [b, B] = ceus[n];
    const q = suave(seg(p, a, b));
    return A.map((c, i) => cor(c, B[i], q));
  };

  /* ── quadro ── */
  function cena(p, t) {
    const { W, H, HL, k } = V;
    cx.setTransform(dpr, 0, 0, dpr, 0, 0);
    const abre = F('novas', 0).b, manha0 = abre + 0.6; // a manhã abre como uma íris
    const iris = seg(p, abre - 0.1, manha0);
    const dia = p > manha0 && p < ate('calendario');
    C.ceu(iris > 0 && iris < 1 ? BREU : ceuEm(p));

    // estrelas e neve da noite
    const noite = dia ? 0 : 1 - clamp(env(p, 'estacoes', 0.2, 0.2) + env(p, 'planos') + env(p, 'letra') + env(p, 'anos', 0.4, 0.2));
    const roda = seg(p, ini('ciclo'), ate('ciclo'));
    const mas = seg(p, ini('mas'), ate('mas'));
    C.estrelar(p * 0.05 + roda * 1.6 + suave(mas) * 1.2, Math.sin(roda * Math.PI) * 0.9 + Math.sin(clamp(mas * 1.4) * Math.PI) * 0.8, noite * (1 - 0.6 * env(p, 'centro')), t);
    C.neve(0.55 * (1 - seg(p, ini('ciclo'), ini('ciclo') + 0.4)) + 0.7 * seg(p, ini('pergunta'), ini('pergunta') + 0.5), p, t);

    // frase que roda em volta do infinito
    if (p > ini('ciclo') && p < ate('ciclo')) {
      const al = env(p, 'ciclo', 0.4, 0.3), r = Math.min(W * 0.43, H * 0.4);
      C.fraseEmAnel('um ciclo infinito de términos e recomeços   ', W / 2, H / 2, r, p * 1.6, al * 0.6, r * 0.105, '#ffd98a');
      C.fraseEmAnel('um ciclo infinito de términos e recomeços   ', W / 2, H / 2, r * 1.36, -p * 1.2, al * 0.16, r * 0.105, '#fdf3dc');
    }
    if (p > ini('anos') && p < ate('anos') + 0.2) C.tunel(seg(p, ini('anos'), ate('anos')), suave(seg(p, ini('anos'), ini('anos') + 0.4)) * (1 - seg(p, ate('anos') - 0.05, ate('anos') + 0.2)), t);
    if (p > ini('estacoes') && p < ate('estacoes')) C.estacoes(Math.min(3.999, seg(p, ini('estacoes') + 0.05, ate('estacoes') - 0.05) * 4), env(p, 'estacoes', 0.25, 0.2), t);
    if (p > ini('letra') && p < ate('letra')) {
      const linhas = W < H ? 9 : 5;
      for (const f of T.letra.f) if (p > f.a && p < f.b) C.letreiro(f.txt, seg(p, f.a, f.b), seg(p, f.a, f.a + 0.18) * (1 - seg(p, f.b - 0.18, f.b)), linhas);
    }
    if (p > ini('sol') && p < ate('sol')) {
      const n = T.sol.f.findIndex((f) => p < f.b), f = T.sol.f[n];
      C.sol(n + seg(p, f.a, f.b), env(p, 'sol', 0.2, 0.25), t);
    }

    // o anel freia, se rompe e vira horizonte
    if (p > ini('mas') - 0.2 && p < ini('belem') + 0.8) {
      const rompe = suave(seg(p, ate('mas') - 1.05, ate('mas') - 0.1));
      const al = suave(seg(p, ini('mas') - 0.2, ini('mas') + 0.3)) * (1 - seg(p, ini('onatal') + 0.4, ini('onatal') + 0.9));
      const R = Math.min(W * 0.45, H * 0.36);
      C.anel(rompe, 5 * sai(seg(p, ini('mas') - 0.2, ate('mas') - 1.1)), al, H / 2, R);
    }
    // clarão quando a luz vira "o Natal"
    const cl = seg(p, ini('onatal') - 0.1, ini('onatal') + 0.7);
    if (cl > 0 && cl < 1) C.brilho(W / 2, H / 2, H * (0.2 + sai(cl) * 0.9), '255,220,140', Math.sin(cl * Math.PI) * 0.8);

    // Belém e a entrada na luz
    if (p > ini('belem') && p < ini('vencer') + 0.6) {
      const chega = suave(seg(p, ini('belem'), em('belem', 0.92)));
      const z = seg(p, F('portal', 3).a + 0.25, ate('portal') - 0.1);
      const chegando = suave(seg(p, ini('portal'), F('portal', 3).a + 0.25));
      const zoom = mix(1.25, 1, chega) * (1 + 0.12 * chegando) * Math.exp(entra(z) * 3.9 + z * 0.25);
      // a estrela só acende quando a manjedoura entra na tela, e brilha inteira quando ela chega ao centro
      const cam = mix(-1500, 0, chega), acende = suave(seg(-cam * k, W * 0.42, W * 0.04));
      C.estrela(W / 2, H * mix(0.15, 0.21, acende) - entra(z) * H * 0.9, acende, t, mix(0.25, 1, acende));
      C.mundo({ sobe: seg(p, ini('belem'), ini('belem') + 0.8), cam, zoom, foco: suave(seg(z, 0.25, 0.85)) }, t);
      const branco = suave(seg(z, 0.55, 0.86));
      if (branco > 0) {
        cx.globalAlpha = branco * (1 - suave(seg(p, ini('vencer'), ini('vencer') + 0.55)));
        cx.fillStyle = '#fff4d2'; cx.fillRect(0, 0, W, HL); cx.globalAlpha = 1;
      }
    }
    if (p > ini('vencer') && p < ate('vencer')) C.brilho(W / 2, H * 0.33, H * 0.6, '255,196,96', 0.45 * env(p, 'vencer', 0.6, 0.4));

    // manhã
    if (iris > 0 && p < ate('comeco') + 0.3) {
      const raio = Math.hypot(W, HL) * 0.62 * suave(iris);
      cx.save();
      if (iris < 1) { cx.beginPath(); cx.arc(W / 2, H * 0.5, raio, 0, TAU); cx.clip(); }
      const vai = seg(p, abre, ini('comeco'));
      const sobe = 3.6 * suave(seg(p, ini('comeco'), ate('comeco'))) ;
      if (iris < 1) C.ceu(DIA);
      const s = 1 - seg(sobe, 0, 1);
      C.brilho(W / 2, H * (0.6 + sobe * 0.5), H * 0.62, '255,246,212', s);
      C.brilho(W / 2, H * (0.6 + sobe * 0.5), H * 0.14, '255,255,248', s);
      C.nuvens(sobe, seg(sobe, 0.1, 0.6), t);
      if (sobe < 1.6) C.mundo({ sobe: 1, cam: 500 + 2600 * suave(vai), dia: 1, brota: seg(p, abre + 0.25, F('novas', 2).b), dy: sobe * H }, t);
      C.ramo(sobe, seg(p, ini('comeco') - 0.1, ate('comeco')) * 4.5, 1 - seg(p, ate('comeco'), ate('comeco') + 0.3), t);
      cx.restore();
      if (iris < 1) { // borda de luz da íris
        cx.strokeStyle = 'rgba(255,240,196,.9)'; cx.lineWidth = 3 + 26 * (1 - iris);
        cx.beginPath(); cx.arc(W / 2, H * 0.5, raio, 0, TAU); cx.stroke();
        C.brilho(W / 2, H * 0.5, H * 0.5 * (0.4 + iris), '255,240,196', 1 - iris);
      }
    }
    if (p >= ate('comeco') && p < ate('calendario')) C.nuvens(3.6, 1 - seg(p, em('calendario', 0.8), ate('calendario')), t);
    // "os mesmos ciclos" roda e se desfaz
    const mc = F('mensagem', 2);
    if (p > mc.a && p < ate('mensagem') + 0.25) {
      const r = Math.min(W * 0.43, H * 0.37), sol = entra(seg(p, F('mensagem', 3).b - 0.28, ate('mensagem') + 0.25));
      C.fraseEmAnel('repetindo os mesmos ciclos   ', W / 2, H * 0.5, r, -p * 2.4, seg(p, mc.a, mc.a + 0.25) * 0.75 * (1 - sol), r * 0.11, '#17204d', sol);
    }
    if (p > ini('calendario') && p < ate('calendario')) {
      const q = seg(p, ini('calendario') + 0.35, ate('calendario'));
      C.calendario(q * 1.5 + q * q * 0.8, env(p, 'calendario', 0.25, 0.25), sai(seg(p, ini('calendario'), ini('calendario') + 0.5)) + entra(seg(p, ate('calendario') - 0.35, ate('calendario'))) * 1.6);
    }

    // Deus veio: a estrela chega até quem lê
    const vem = seg(p, ini('encontro'), ate('encontro') - 0.1);
    if (vem > 0 && p < ini('farol') + 0.4) C.brilho(W / 2, H * mix(0.25, 0.5, entra(vem)), H * (0.2 + entra(vem) * 1.6), '255,226,150', (0.3 + 0.6 * vem) * (1 - suave(seg(p, ate('encontro') - 0.25, ini('farol') + 0.3))));

    if (p > ini('farol') && p < ate('farol')) {
      const f = T.farol.f.find((g) => p < g.b);
      if (f?.farol) C.facho(W / 2 + ((f.farol.x - 50) / 100) * Math.min(W * 0.9, H * 0.8), H / 2, Math.min(f.farol.r, 4.2) * H * 0.045, 1 - seg(p, f.b - 0.12, f.b));
    }
    if (p > ini('centro') && p < ini('virada') + 0.4) C.brilho(W / 2, H * 0.5, H * 0.5, '255,206,120', 0.4 * suave(seg(p, ini('centro') + 0.3, ini('centro') + 0.9)) * (1 - seg(p, ate('centro') - 0.1, ini('virada') + 0.4)));
    // clarões dos fogos
    for (const [q, x, y, c] of [[F('virada', 1).a + 0.2, 0.3, 0.35, '255,120,90'], [F('virada', 1).a + 0.32, 0.72, 0.28, '140,180,255'], [ate('virada'), 0.5, 0.4, '255,210,110']]) {
      const e = seg(p, q - 0.12, q + 0.35);
      if (e > 0 && e < 1) C.brilho(W * x, H * y, H * 0.7, c, 0.5 * Math.sin(e * Math.PI));
    }
    // chão iluminado pela árvore
    const fa = suave(seg(p, ini('fim') + 0.3, ini('fim') + 1));
    if (fa > 0) { cx.save(); cx.translate(W / 2, H * (0.5 - ARV.y / 2 + ARV.esc * 0.4)); cx.scale(1, 0.16); C.brilho(0, 0, Math.min(W * 0.75, H * 0.6), '255,206,110', 0.5 * fa); cx.restore(); C.brilho(W / 2, H * 0.4, H * 0.5, '255,190,90', 0.25 * fa); }
  }

  /* ── laço ── */
  history.scrollRestoration = 'manual'; // recarregar sempre começa pelo globo
  const agite = { el: $('agite'), txt: 'Agite pra começar', a: -1, b: 0, fx: 'giro', dia: false, on: true, i: 0, s: 0 };
  dividir(agite);
  // Na árvore das estações, balançar o celular ou tocar sacode os galhos.
  const naArvore = () => atual > ini('estacoes') + 0.15 && atual < ate('estacoes') - 0.1;
  let sacudiu = false, toque = null;
  const sacode = (forca, lado) => { if (naArvore()) { sacudiu = true; C.sacode(forca, lado); } };
  aoBalancar((forca, dx) => sacode(forca, Math.sign(dx) || 1));
  addEventListener('pointerdown', (e) => { toque = e.target.closest?.('a, button') ? null : { x: e.clientX, y: e.clientY }; });
  addEventListener('pointercancel', () => { toque = null; }); // virou rolagem
  addEventListener('pointerup', (e) => {
    if (toque && Math.hypot(e.clientX - toque.x, e.clientY - toque.y) < 12) { pedeSensor(); sacode(0.36, e.clientX < V.W / 2 ? 1 : -1); }
    toque = null;
  });
  const abertura = criarAbertura({ C, fala: agite, letras, rolou: () => scrollY > V.H * 0.3 });
  medir();
  T.fim.el.inert = true;
  addEventListener('resize', medir);
  document.fonts.load('600 80px "Cormorant Garamond"', 'Natal2027').then(() => { luz?.esvazia(); for (const f of [...falas, agite]) medirFala(f); }, () => {});
  let atual = scrollY / passo(), antes = 0;
  function quadro(ms) {
    const alvo = clamp(scrollY / passo(), 0, FIM), t = ms / 1000;
    const dt = Math.min((ms - antes) / 1000, 0.1);
    antes = ms;
    atual += (alvo - atual) * (1 - Math.exp(-dt * 8));
    if (Math.abs(alvo - atual) < 0.0004) atual = alvo;
    rato.x += (rato.ax - rato.x) * 0.05; rato.y += (rato.ay - rato.y) * 0.05;
    abertura.passa(dt, t, atual);
    textos(atual);
    cena(atual, t);
    if (atual < ini('musica') + 0.5) abertura.desenha(t, seg(atual, 0.45, ini('musica') + 0.4));
    luzes(atual, t, dt);
    requestAnimationFrame(quadro);
  }
  requestAnimationFrame(quadro);

  // Rebobina: a história inteira passa de trás para a frente.
  let volta = 0;
  for (const ev of ['wheel', 'touchstart', 'keydown']) addEventListener(ev, () => { volta = 0; }, { passive: true });
  $('rever').addEventListener('click', () => {
    const de = scrollY, t0 = performance.now(), eu = (volta = t0);
    aviso.textContent = '';
    const anda = (agora) => {
      if (volta !== eu) return;
      const q = clamp((agora - t0) / 4000);
      scrollTo(0, de * (1 - suave(q)));
      if (q < 1) requestAnimationFrame(anda);
      else abertura.recomeca(true);
    };
    requestAnimationFrame(anda);
  });

  const musica = criarMusica();
  $('som').addEventListener('click', (e) => e.currentTarget.setAttribute('aria-pressed', String(musica.alterna())));
  window.__natal = { T, FIM, passo }; // usado para conferir cenas no navegador
}
