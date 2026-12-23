#!/usr/bin/env python3
"""Gera assets/data/atlas_map.json: litoral, rios e lagos do mundo bíblico.

Fonte: Natural Earth (domínio público) — 50m coastline, 50m rivers,
10m lakes. Recorta para o retângulo do mundo bíblico, simplifica e grava
coordenadas como inteiros (graus × 100).

Uso:
  python3 scripts/build_atlas_map.py
"""

from __future__ import annotations

import json
import os
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "data" / "atlas_map.json"
CACHE = Path(os.environ.get("TRILHA_STUDY_SRC", "/tmp/trilha_bible_study_src"))
NE = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson"

# Da Espanha (Társis) à Pérsia (Susã), do Mar Negro à Etiópia (Cuxe).
WEST, EAST, SOUTH, NORTH = -10.0, 62.0, 10.0, 47.0
TOLERANCE = 0.03  # graus

RIVERS = {
    "Nile", "Damietta Branch", "Rosetta Branch", "El Bahr el Abyad", "El Bahr el Azraq",
    "Euphrates", "Al Furat", "Firat", "Tigris", "Dicle", "Shatt al Arab", "Jordan",
}
# Lagos naturais com nome bíblico ou que ajudam a ler o mapa; represas
# modernas ficam de fora.
LAKES = {"Dead Sea", "Sea of Galilee", "Lake Van", "Lake Urmia", "Lake Tuz"}


def fetch(name: str) -> dict:
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / f"{name}.geojson"
    if not path.exists():
        print(f"Baixando {name}…")
        urllib.request.urlretrieve(f"{NE}/{name}.geojson", path)
    return json.loads(path.read_text(encoding="utf-8"))


def inside(p) -> bool:
    return WEST <= p[0] <= EAST and SOUTH <= p[1] <= NORTH


def clip(line: list) -> list[list]:
    """Partes da linha dentro do retângulo (um ponto de folga em cada borda)."""
    parts, cur = [], []
    for i, p in enumerate(line):
        if inside(p):
            if not cur and i > 0:
                cur.append(line[i - 1])
            cur.append(p)
        elif cur:
            cur.append(p)
            parts.append(cur)
            cur = []
    if cur:
        parts.append(cur)
    return [c for c in parts if len(c) >= 2]


def simplify(points: list, tol: float) -> list:
    if len(points) < 3:
        return points
    (x1, y1), (x2, y2) = points[0], points[-1]
    dx, dy = x2 - x1, y2 - y1
    norm = (dx * dx + dy * dy) ** 0.5 or 1e-12
    best, idx = 0.0, 0
    for i in range(1, len(points) - 1):
        x, y = points[i]
        d = abs(dy * x - dx * y + x2 * y1 - y2 * x1) / norm
        if d > best:
            best, idx = d, i
    if best <= tol:
        return [points[0], points[-1]]
    return simplify(points[: idx + 1], tol)[:-1] + simplify(points[idx:], tol)


def clip_polygon(ring: list) -> list:
    """Sutherland–Hodgman contra o retângulo: o polígono continua fechado."""
    def cut(points, keep, cross):
        out = []
        for i, cur in enumerate(points):
            prev = points[i - 1]
            if keep(cur):
                if not keep(prev):
                    out.append(cross(prev, cur))
                out.append(cur)
            elif keep(prev):
                out.append(cross(prev, cur))
        return out

    def at_x(x):
        return lambda a, b: [x, a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0])]

    def at_y(y):
        return lambda a, b: [a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]), y]

    pts = ring[:-1] if ring and ring[0] == ring[-1] else ring
    for keep, cross in (
        (lambda p: p[0] >= WEST, at_x(WEST)),
        (lambda p: p[0] <= EAST, at_x(EAST)),
        (lambda p: p[1] >= SOUTH, at_y(SOUTH)),
        (lambda p: p[1] <= NORTH, at_y(NORTH)),
    ):
        if not pts:
            break
        pts = cut(pts, keep, cross)
    return pts


def simplify_ring(ring: list, tol: float) -> list:
    if len(ring) < 8:
        return ring
    half = len(ring) // 2
    return simplify(ring[: half + 1], tol)[:-1] + simplify(ring[half:] + [ring[0]], tol)[:-1]


def lines_of(geom: dict) -> list[list]:
    t = geom["type"]
    if t == "LineString":
        return [geom["coordinates"]]
    if t == "MultiLineString":
        return geom["coordinates"]
    if t == "Polygon":
        return [geom["coordinates"][0]]
    if t == "MultiPolygon":
        return [poly[0] for poly in geom["coordinates"]]
    return []


def pack(line: list) -> list[int]:
    out = []
    for lon, lat in line:
        out += [round(lon * 100), round(lat * 100)]
    return out


def build() -> None:
    coast, rivers, lakes, land = [], [], [], []
    for f in fetch("ne_50m_land")["features"]:
        for ring in lines_of(f["geometry"]):
            clipped = clip_polygon(ring)
            if len(clipped) < 3:
                continue
            s = simplify_ring(clipped, TOLERANCE)
            if len(s) >= 3:
                land.append(pack(s))
    for f in fetch("ne_50m_coastline")["features"]:
        for line in lines_of(f["geometry"]):
            for part in clip(line):
                s = simplify(part, TOLERANCE)
                if len(s) >= 2:
                    coast.append(pack(s))
    for f in fetch("ne_50m_rivers_lake_centerlines")["features"]:
        name = (f["properties"].get("name") or "").strip()
        if name not in RIVERS:
            continue
        for line in lines_of(f["geometry"]):
            for part in clip(line):
                s = simplify(part, TOLERANCE / 2)
                if len(s) >= 2:
                    rivers.append(pack(s))
    for f in fetch("ne_10m_lakes")["features"]:
        if not f.get("geometry") or f["properties"].get("name") not in LAKES:
            continue
        for ring in lines_of(f["geometry"]):
            if not all(inside(p) for p in ring):
                continue
            lons = [p[0] for p in ring]
            lats = [p[1] for p in ring]
            # Só lagos visíveis (Mar Morto, Mar da Galileia, Van…).
            if max(lons) - min(lons) < 0.08 and max(lats) - min(lats) < 0.08:
                continue
            # Anel fechado: simplifica cada metade (início = fim quebra o DP).
            half = len(ring) // 2
            s = simplify(ring[: half + 1], TOLERANCE / 3)[:-1] + simplify(ring[half:], TOLERANCE / 3)
            if len(s) >= 4:
                lakes.append(pack(s))
    out = {
        "v": 1,
        "attribution": "Mapa: Natural Earth (domínio público).",
        "bbox": [WEST, SOUTH, EAST, NORTH],
        "land": land,
        "coast": coast,
        "rivers": rivers,
        "lakes": lakes,
    }
    OUT.write_text(json.dumps(out, separators=(",", ":")), encoding="utf-8")
    pts = sum(len(c) for c in land + coast + rivers + lakes) // 2
    print(f"terra {len(land)} · litoral {len(coast)} · rios {len(rivers)} · lagos {len(lakes)} · {pts} pontos")
    print(f"atlas_map.json {OUT.stat().st_size // 1024} KB")


if __name__ == "__main__":
    build()
