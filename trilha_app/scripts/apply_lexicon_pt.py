#!/usr/bin/env python3
"""Troca as definições do léxico Strong pela tradução revisada em português.

Fonte principal: "A soma da Palavra" (somadapalavra.com.br), tradução do
léxico do STEPBible (TBESH/TBESG) para PT, organizada pelo Strong estendido
(H1121G, H5869A…). Licença CC BY 4.0: uso comercial ok, com crédito.
  https://github.com/somadapalavra-ops/biblioteca  (lexico/pt/lexico.json)

Ela substitui a tradução automática do Google em todo verbete que cobre
(~91% das palavras da Bíblia). O resto vem de scripts/lexicon_defs_pt.json
(traduzido à mão, chave = Strong base). O gloss curto não muda: é ele que
alinha as palavras com o texto da TB.

Precisa do banco já corrigido por fix_lexicon_homonyms.py (homônimo pelo uso).

  python3 scripts/apply_lexicon_pt.py --dump   # lista o que falta (→ .lexicon_defs_todo.json)
  python3 scripts/apply_lexicon_pt.py          # aplica e regrava o .gz
"""

from __future__ import annotations

import gzip
import html
import json
import re
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import build_bible_study_db as build  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
GZ = ROOT / "assets" / "data" / "bible_study.sqlite.gz"
DB = ROOT / "assets" / "data" / "bible_study.sqlite"
MANUAL = ROOT / "scripts" / "lexicon_defs_pt.json"
DUMP = ROOT / "scripts" / ".lexicon_defs_todo.json"
SOMA_URL = (
    "https://raw.githubusercontent.com/somadapalavra-ops/biblioteca/main/"
    "lexico/pt/lexico.json"
)
ATTRIBUTION = (
    "Léxico e texto etiquetado: STEPBible / Tyndale House Cambridge (CC BY 4.0). "
    "Tradução do léxico: A soma da Palavra (somadapalavra.com.br), CC BY 4.0. "
    "Referências cruzadas: openbible.info (CC BY)."
)

# Nome próprio: só as primeiras linhas (significado + quem é). O resto é a
# árvore genealógica do STEP, longa demais para a folha.
PROPER_MAX = 320


def soma_text(raw: str) -> str:
    t = re.sub(r"<br\s*/?>", "\n", raw, flags=re.I)
    t = re.sub(r"<ref=[^>]*>(.*?)</ref>", r"\1", t, flags=re.S)
    t = re.sub(r"<[^>]+>", "", t)
    t = html.unescape(t)
    t = re.sub(r"[ \t]+", " ", t)
    t = re.sub(r" *\n *", "\n", t)
    t = re.sub(r"\s*\(AS\)\s*$", "", t)
    t = re.sub(r"\s*†\s*$", "", t)
    t = t.strip()
    if len(t) > 600:
        t = t[:597].rstrip() + "…"
    return t


def short_proper(en: str) -> str:
    """Primeiras linhas da entrada de nome próprio, até PROPER_MAX."""
    out: list[str] = []
    size = 0
    for line in en.split("\n"):
        line = line.strip()
        if not line:
            continue
        if out and size + len(line) > PROPER_MAX:
            break
        out.append(line)
        size += len(line)
    return "\n".join(out)


def main() -> None:
    keys = ("tbesh", "tbesg", "tahot1", "tahot2", "tahot3", "tahot4", "tagnt1", "tagnt2")
    paths = {k: build.download(k, build.FILES[k]) for k in keys}
    soma_path = build.download("soma_lexico_pt.json", SOMA_URL)
    soma = {v["strong"]: v for v in json.loads(soma_path.read_text(encoding="utf-8"))["verbetes"]}
    print(f"   A soma da Palavra: {len(soma)} verbetes")

    usage = build.count_extended_usage(paths)
    DB.write_bytes(gzip.decompress(GZ.read_bytes()))
    con = sqlite3.connect(DB)
    cur = con.cursor()
    pick = cur.execute("SELECT value FROM meta WHERE key='lexicon_pick'").fetchone()
    if not pick or pick[0] != "usage":
        con.close()
        DB.unlink()
        raise SystemExit("Rode antes scripts/fix_lexicon_homonyms.py (homônimo pelo uso).")

    present = {r[0] for r in cur.execute("SELECT id FROM lexicon")}
    manual = json.loads(MANUAL.read_text(encoding="utf-8")) if MANUAL.exists() else {}

    updates: list[tuple[str, str]] = []
    todo: dict[str, dict] = {}
    from_soma = from_manual = 0
    for name, lang in (("tbesh", "H"), ("tbesg", "G")):
        for key, entries in build.lexicon_entries(paths[name]).items():
            if key not in present:
                continue
            chosen = build.pick_entry(entries, usage)
            ext = build.ext_strong(chosen[1].split("=")[0]) or key
            hit = soma.get(ext) or (soma.get(key) if len(entries) == 1 else None)
            if hit and hit.get("definicao_html"):
                updates.append((soma_text(hit["definicao_html"]), key))
                from_soma += 1
                continue
            if key in manual:
                updates.append((manual[key], key))
                from_manual += 1
                continue
            cur_def = cur.execute(
                "SELECT definition FROM lexicon WHERE id=?", (key,)
            ).fetchone()[0]
            if not cur_def:
                en = build.entry_row(key, lang, chosen)[6]
                proper = "-P" in chosen[5].upper() or chosen[5].upper().endswith("P")
                todo[key] = {
                    "gloss": chosen[6].split("/")[0].strip(),
                    "proper": proper,
                    "en": short_proper(en) if proper else en,
                }

    if "--dump" in sys.argv:
        DUMP.write_text(json.dumps(todo, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"   faltam {len(todo)} → {DUMP}")
        con.close()
        DB.unlink()
        return

    cur.executemany("UPDATE lexicon SET definition=? WHERE id=?", updates)
    cur.execute("INSERT OR REPLACE INTO meta(key,value) VALUES ('attribution', ?)", (ATTRIBUTION,))
    cur.execute("INSERT OR REPLACE INTO meta(key,value) VALUES ('lexicon_defs','somadapalavra')")
    con.commit()
    cur.execute("VACUUM")
    con.close()
    with DB.open("rb") as src, gzip.open(GZ, "wb", compresslevel=9) as dst:
        dst.write(src.read())
    DB.unlink()
    print(
        f"   {from_soma} da A soma da Palavra · {from_manual} manuais · "
        f"{len(todo)} ainda sem definição"
    )
    print(f"Pronto: {GZ} ({GZ.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
