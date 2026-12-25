// Matemática e sorteio usados por todas as camadas do recado de Natal.
export const TAU = Math.PI * 2;
export const clamp = (v, a = 0, b = 1) => (v < a ? a : v > b ? b : v);
export const mix = (a, b, t) => a + (b - a) * t;
export const seg = (v, a, b) => clamp((v - a) / (b - a));
export const suave = (t) => t * t * (3 - 2 * t);
export const sai = (t) => 1 - (1 - t) ** 3;
export const entra = (t) => t ** 3;
export const salta = (t) => 1 + 2.7 * (t - 1) ** 3 + 1.7 * (t - 1) ** 2;
export const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
export const cor = (a, b, t, al = 1) => {
  const x = rgb(a), y = rgb(b);
  return `rgba(${x.map((v, i) => Math.round(mix(v, y[i], t))).join(',')},${al})`;
};
export function sorteio(semente) {
  return () => ((semente = (semente * 16807) % 2147483647) - 1) / 2147483646;
}
export const lista = (n, f) => Array.from({ length: n }, (_, i) => f(i));
