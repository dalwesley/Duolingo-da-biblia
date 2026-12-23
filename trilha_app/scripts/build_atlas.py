#!/usr/bin/env python3
"""Gera assets/data/atlas.json: pessoas e lugares da Bíblia, offline no app.

Fontes (CC BY 4.0):
  - STEPBible / Tyndale House: TIPNR (nomes próprios individualizados,
    família, todas as referências, coordenadas de lugares via OpenBible.info)

Os textos em português (nome, frase curta, resumo) vêm de
scripts/atlas_pt.json, gerado por admin/scripts/translate_atlas.mjs a partir
de scripts/.atlas_todo.json, que este script escreve.

Uso:
  python3 scripts/build_atlas.py           # gera todo + atlas.json
  python3 scripts/build_atlas.py --check   # só confere nomes no texto JFAAL
"""

from __future__ import annotations

import json
import os
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "data" / "atlas.json"
PT = ROOT / "scripts" / "atlas_pt.json"
TODO = ROOT / "scripts" / ".atlas_todo.json"
ARTICLE_TODO = ROOT / "scripts" / ".atlas_article_todo.json"
# Artigo longo só para quem aparece bastante (o resto fica na frase curta).
ARTICLE_MIN_REFS = int(os.environ.get("ATLAS_ARTICLE_MIN_REFS", "10"))
BIBLE = ROOT / "assets" / "data" / "bible_jfaal.json"
CACHE = Path(os.environ.get("TRILHA_STUDY_SRC", "/tmp/trilha_bible_study_src"))

TIPNR_URL = (
    "https://raw.githubusercontent.com/STEPBible/STEPBible-Data/master/Proper%20Nouns/"
    "TIPNR%20-%20Translators%20Individualised%20Proper%20Names%20with%20all%20References"
    "%20-%20STEPBible.org%20CC%20BY.txt"
)

ATTRIBUTION = (
    "Pessoas e lugares: STEPBible / Tyndale House Cambridge, TIPNR (CC BY 4.0). "
    "Coordenadas: OpenBible.info (CC BY 4.0)."
)

# Ordem protestante = índice 0-based no app (igual a build_bible_study_db.py).
BOOKS = [
    "Gen", "Exo", "Lev", "Num", "Deu", "Jos", "Jdg", "Rut",
    "1Sa", "2Sa", "1Ki", "2Ki", "1Ch", "2Ch", "Ezr", "Neh", "Est",
    "Job", "Psa", "Pro", "Ecc", "Sng", "Isa", "Jer", "Lam", "Ezk", "Dan",
    "Hos", "Jol", "Amo", "Oba", "Jon", "Mic", "Nam", "Hab", "Zep", "Hag", "Zec", "Mal",
    "Mat", "Mrk", "Luk", "Jhn", "Act", "Rom", "1Co", "2Co", "Gal", "Eph",
    "Php", "Col", "1Th", "2Th", "1Ti", "2Ti", "Tit", "Phm", "Heb", "Jas",
    "1Pe", "2Pe", "1Jn", "2Jn", "3Jn", "Jud", "Rev",
]
BOOK_INDEX = {b: i for i, b in enumerate(BOOKS)}
BOOK_INDEX.update({"Joe": BOOK_INDEX["Jol"], "Nah": BOOK_INDEX["Nam"], "Jam": BOOK_INDEX["Jas"]})

REF = re.compile(r"^(?:LXX\s*)?([1-3]?[A-Z][a-z]{1,2})\.(\d+)\.(\d+)[a-z]?$")
STRONG = re.compile(r"^([HG]\d{4}[A-Za-z]?[A-Z]?)«")
GEO = re.compile(r"@(-?\d+\.\d+),(-?\d+\.\d+)")

PEOPLE_TYPES = {"Male": "m", "Female": "f"}

# Nomes com menos versículos (genealogias) ficam fora até terem tradução.
MIN_REFS = int(os.environ.get("ATLAS_MIN_REFS", "3"))


def fetch() -> Path:
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / "tipnr.txt"
    if not path.exists():
        print("Baixando TIPNR…")
        urllib.request.urlretrieve(TIPNR_URL, path)
    return path


def encode_ref(raw: str) -> int | None:
    """'Gen.12.4a' → livro*1_000_000 + cap*1000 + vers (livro 0-based)."""
    raw = raw.strip()
    if raw.startswith("LXX"):
        return None
    m = REF.match(raw)
    if not m:
        return None
    book = BOOK_INDEX.get(m.group(1))
    if book is None:
        return None
    return book * 1_000_000 + int(m.group(2)) * 1000 + int(m.group(3))


def clean(field: str) -> str:
    field = field.strip()
    return "" if field in (">", "") else field


def unique_list(field: str) -> list[str]:
    return [x.strip() for x in clean(field).split(",") if x.strip()]


def era_for(description: str, first_ref: int | None) -> str | None:
    d = description
    book = first_ref // 1_000_000 if first_ref is not None else None
    if "Patriarchs" in d:
        return "origins"
    if "Egypt and Wilderness" in d:
        return "exodus"
    if "Conquest" in d:
        return "conquest"
    if "United Monarchy" in d:
        return "united"
    if "Divided Monarchy" in d:
        return "divided"
    if "Exile and Return" in d:
        # Esdras, Neemias, Ageu, Zacarias, Malaquias = retorno.
        return "return" if book in (14, 15, 36, 37, 38) else "exile"
    if "New Testament" in d:
        return "gospels" if book is not None and 39 <= book <= 42 else "church"
    return None


def strip_refs(text: str) -> str:
    text = re.sub(r"\s*\(<ref=[^>]*>[^<]*</ref>\)?", "", text)
    text = re.sub(r"<ref=[^>]*>([^<]*)</ref>", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text)
    return re.sub(r"\s+", " ", text).strip()


def parse(path: Path) -> list[dict]:
    lines = path.read_text(encoding="utf-8").splitlines()
    records: list[dict] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.startswith("$=========="):
            i += 1
            continue
        section = line.split("\t")[0].replace("$==========", "").strip()
        i += 1
        if i >= len(lines) or "EXCLUDED" in section:
            continue
        head = lines[i].split("\t")
        if "=" not in head[0] or "@" not in head[0]:
            continue
        unique, _, uid = head[0].rpartition("=")
        hash_at = next((k for k, f in enumerate(head) if f.startswith("#")), None)
        if hash_at is None:
            continue
        kind = head[hash_at + 1].strip() if hash_at + 1 < len(head) else ""
        rec = {
            "section": section,
            "unique": unique.strip(),
            "id": uid.strip(),
            "type": kind,
            "head": head,
            "names": [],
            "strongs": [],
            "refs": [],
            "by_strong": {},
        }
        i += 1
        while i < len(lines) and not lines[i].startswith("$=="):
            sub = lines[i]
            if sub.startswith("– ") and not sub.startswith("– Total"):
                fields = sub.split("\t")
                at = next((k for k, f in enumerate(fields) if STRONG.match(f.strip())), None)
                if at is not None:
                    strong = STRONG.match(fields[at].strip()).group(1)
                    rec["strongs"].append(strong)
                    own = rec["by_strong"].setdefault(strong, [])
                    if at + 1 < len(fields):
                        name = fields[at + 1].split("=")[0].strip()
                        if name:
                            rec["names"].append(name)
                    for f in fields[at + 2:]:
                        for part in f.split(";"):
                            code = encode_ref(part)
                            if code is not None:
                                rec["refs"].append(code)
                                own.append(code)
            elif sub.startswith("@Brief="):
                rec["brief"] = sub.split("=", 1)[1].split("\t")[0].strip()
            elif sub.startswith("@Short="):
                rec["short"] = strip_refs(sub.split("=", 1)[1].split("\t")[0])
            elif sub.startswith("@Article="):
                body = sub.split("=", 1)[1].split("\t")[0]
                body = re.sub(r"<ref=[^>]*>([^<]*)</ref>", r"\1", body)
                body = re.sub(r"<BR>|<br>", "\n", body)
                body = re.sub(r"<[^>]+>", "", body)
                rec["article"] = "\n".join(
                    re.sub(r"[ \t]+", " ", p).strip() for p in body.split("\n") if p.strip()
                )
            i += 1
        rec["refs"] = sorted(set(rec["refs"]))
        records.append(rec)
    return records


def load_bible() -> list[list[list[str]]]:
    data = json.loads(BIBLE.read_text(encoding="utf-8"))
    return [b["chapters"] for b in data]


def verse_text(bible, code: int) -> str:
    b, rest = divmod(code, 1_000_000)
    c, v = divmod(rest, 1000)
    try:
        return bible[b][c - 1][v - 1]
    except (IndexError, TypeError):
        return ""


def fold(s: str) -> str:
    s = unicodedata.normalize("NFD", s.lower())
    return "".join(ch for ch in s if unicodedata.category(ch) != "Mn")


def name_in_text(name: str, texts: list[str]) -> bool:
    pat = re.compile(r"\b" + re.escape(fold(name)) + r"\b")
    return any(pat.search(fold(t)) for t in texts)


def build() -> None:
    records = parse(fetch())
    by_unique = {r["unique"]: r["id"] for r in records}
    bible = load_bible()
    pt = json.loads(PT.read_text(encoding="utf-8")) if PT.exists() else {}

    people, places, todo, missing_names = [], [], [], []
    article_todo = []
    for r in records:
        head = r["head"]
        is_place = r["type"] == "Place" or r["section"].startswith("PLACE")
        g = PEOPLE_TYPES.get(r["type"])
        if not is_place and g is None:
            continue
        if len(r["refs"]) < MIN_REFS:
            continue
        en = r["unique"].split("@")[0]
        # Versículos do nome principal primeiro, depois um de cada outra forma.
        main = r["by_strong"].get(r["id"], [])[:2]
        others = [refs[0] for k, refs in r["by_strong"].items() if k != r["id"] and refs]
        sample = [verse_text(bible, c) for c in (main + others)[:4]] or [
            verse_text(bible, c) for c in r["refs"][:3]
        ]
        tr = pt.get(r["id"], {})
        if not tr:
            todo.append({
                "id": r["id"],
                "kind": "place" if is_place else ("man" if g == "m" else "woman"),
                "en": en,
                "alt": sorted(set(r["names"]) - {en}),
                "brief": r.get("brief", ""),
                "short": r.get("short", ""),
                "verses": [t for t in sample if t],
            })
            continue
        name = tr.get("n") or en
        if sample and not name_in_text(name, sample) and not any(
            name_in_text(a, sample) for a in tr.get("a", [])
        ):
            missing_names.append(f"{r['id']} {name} ({en})")
        base = {
            "id": r["id"],
            "n": name,
            "b": tr.get("b", ""),
            "s": tr.get("s", ""),
            "r": r["refs"],
            # Inglês para o app em EN (ES cai no inglês até ter tradução).
            "en": en,
            "be": r.get("brief", ""),
            "se": r.get("short", ""),
        }
        if tr.get("a"):
            base["a"] = tr["a"]
        if tr.get("x"):
            base["x"] = tr["x"]
        elif r.get("article") and len(r["refs"]) >= ARTICLE_MIN_REFS:
            article_todo.append({
                "id": r["id"],
                "n": name,
                "a": tr.get("a", []),
                "en": en,
                "article": r["article"],
            })
        # Strong de cada forma do nome (nome no original, no app).
        base["st"] = sorted(set(r["strongs"]))
        if is_place:
            geo = GEO.search("\t".join(head[3:6]))
            if geo:
                base["lat"] = round(float(geo.group(1)), 4)
                base["lon"] = round(float(geo.group(2)), 4)
            linked = unique_list(head[2].replace("+", ",")) + unique_list(head[3])
            found_ids = [by_unique[n] for n in linked if n in by_unique]
            if found_ids:
                base["pp"] = list(dict.fromkeys(found_ids))
            places.append(base)
            continue
        parents = clean(head[2]).split("+")
        father = parents[0].strip() if parents else ""
        mother = parents[1].strip() if len(parents) > 1 else ""

        def ids(names: list[str]) -> list[str]:
            return [by_unique[n] for n in names if n in by_unique]

        base["g"] = g
        era = era_for(head[1], r["refs"][0])
        if era:
            base["e"] = era
        if father in by_unique:
            base["fa"] = by_unique[father]
        if mother in by_unique:
            base["mo"] = by_unique[mother]
        for key, col in (("sb", 3), ("sp", 4), ("ch", 5)):
            found = ids(unique_list(head[col]))
            if found:
                base[key] = found
        people.append(base)

    kept = {e["id"] for e in people + places}
    by_verse: dict[int, list[str]] = {}
    for e in people + places:
        for c in e["r"]:
            by_verse.setdefault(c, []).append(e["id"])
    for e in people + places:
        count: dict[str, int] = {}
        for c in e["r"]:
            for other in by_verse.get(c, []):
                if other != e["id"]:
                    count[other] = count.get(other, 0) + 1
        top = sorted(count.items(), key=lambda kv: -kv[1])
        co = [k for k, n in top if n >= 2][:10]
        if co:
            e["co"] = co
        if "pp" in e:
            e["pp"] = [i for i in e["pp"] if i in kept]
            if not e["pp"]:
                del e["pp"]

    TODO.write_text(json.dumps(todo, ensure_ascii=False, indent=1), encoding="utf-8")
    ARTICLE_TODO.write_text(
        json.dumps(article_todo, ensure_ascii=False, indent=1), encoding="utf-8"
    )
    print(f"artigos a traduzir {len(article_todo)}")
    out = {"v": 1, "attribution": ATTRIBUTION, "people": people, "places": places}
    OUT.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"pessoas {len(people)} · lugares {len(places)} · a traduzir {len(todo)}")
    print(f"atlas.json {OUT.stat().st_size // 1024} KB")
    if missing_names:
        print(f"{len(missing_names)} nomes não achados no texto JFAAL (ver acima):")
        for m in missing_names[:60]:
            print("  ", m)


if __name__ == "__main__":
    build()
    sys.exit(0)
