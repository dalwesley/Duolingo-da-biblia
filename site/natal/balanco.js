// Balanço do celular, compartilhado pela abertura e pela árvore das estações.
// Avisa (forca, dx, dy) a cada tranco; dx e dy em m/s².
const ouvintes = [];
let ant = null, ultimo = 0;
export const balanco = { sente: false }; // vira true quando o sensor responde
export const aoBalancar = (f) => ouvintes.push(f);

// O iPhone só libera o sensor se a pessoa permitir, e o pedido precisa nascer de um toque.
let pediu = false;
export function pedeSensor() {
  if (pediu || balanco.sente) return;
  pediu = true;
  try { globalThis.DeviceMotionEvent?.requestPermission?.().catch(() => {}); } catch { /* sem sensor: o toque continua valendo */ }
}

addEventListener('devicemotion', (e) => {
  const a = e.accelerationIncludingGravity;
  if (!a || a.x == null) return;
  balanco.sente = true;
  if (ant) {
    const dx = a.x - ant.x, dy = a.y - ant.y, d = Math.hypot(dx, dy, a.z - ant.z);
    if (d > 7 && e.timeStamp - ultimo > 60) { ultimo = e.timeStamp; for (const f of ouvintes) f(Math.min(0.12, d / 220), dx, dy); }
  }
  ant = { x: a.x, y: a.y, z: a.z };
});
