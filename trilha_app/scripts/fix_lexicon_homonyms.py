#!/usr/bin/env python3
"""Corrige o homônimo de cada verbete no SQLite de estudo já traduzido.

O build antigo ficava com a ÚLTIMA linha do TBESH/TBESG para cada Strong
(normalmente um nome de lugar ou sentido raro). Resultado: ~600 verbetes
errados — Jesus→Josué, olho→primavera, coração→Leb, cidade→excitação.

Este script:
1. escolhe o homônimo mais usado no texto (TAHOT/TAGNT), igual ao build novo;
2. só para os verbetes que mudam, traduz gloss + definição (Google, cacheado);
3. atualiza `lexicon` e o gloss dos `tokens` desse Strong;
4. regrava assets/data/bible_study.sqlite.gz.

Não mexe nos verbetes que já estavam certos (a tradução deles fica).

  python3 -m venv .venv-translate && .venv-translate/bin/pip install deep-translator
  python3 scripts/fix_lexicon_homonyms.py --dump     # lista o que falta traduzir
  python3 scripts/fix_lexicon_homonyms.py            # aplica (cache + lexicon_fix_pt.json)
  .venv-translate/bin/python scripts/fix_lexicon_homonyms.py --google  # completa via Google
"""

from __future__ import annotations

import gzip
import json
import re
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import build_bible_study_db as build  # noqa: E402
import translate_lexicon_pt as tr  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
GZ = ROOT / "assets" / "data" / "bible_study.sqlite.gz"
DB = ROOT / "assets" / "data" / "bible_study.sqlite"
MANUAL = ROOT / "scripts" / "lexicon_fix_pt.json"
DUMP = ROOT / "scripts" / ".lexicon_fix_todo.json"


def keep_or_strip_gloss(key: str, old: tuple, new: tuple, pt: str) -> str | None:
    """PT que dá para manter sem nova tradução, ou None.

    - Mesmo gloss EN (só a definição mudou: outro homônimo de nome próprio)
      → mantém a tradução atual (Abias, Aimeleque…).
    - Nome próprio que só perde o complemento ("(Gate of) Benjamin" →
      "Benjamin") → tira o complemento do PT atual em vez de passar o
      nome pelo tradutor (que faria Addar→"Adicionar").
    """
    if old[5] == new[5]:
        return pt
    if tr.is_proper_morph(new[4]) and new[5] and new[5] in old[5] and "(" in pt:
        stripped = re.sub(r"\s*\([^)]*\)\s*-?\s*", " ", pt).strip(" -")
        if stripped:
            return stripped
    return None


def main() -> None:
    dry = "--dry-run" in sys.argv
    keys = ("tbesh", "tbesg", "tahot1", "tahot2", "tahot3", "tahot4", "tagnt1", "tagnt2")
    paths = {k: build.download(k, build.FILES[k]) for k in keys}

    print("1) Uso dos Strongs estendidos no texto…")
    usage = build.count_extended_usage(paths)

    print("2) Comparando com o homônimo antigo (último da lista)…")
    changed: dict[str, tuple] = {}
    for name, lang in (("tbesh", "H"), ("tbesg", "G")):
        for key, entries in build.lexicon_entries(paths[name]).items():
            old = build.entry_row(key, lang, entries[-1])
            new = build.entry_row(key, lang, build.pick_entry(entries, usage))
            if old != new:
                changed[key] = (old, new)
    print(f"   {len(changed)} verbetes mudam")

    DB.write_bytes(gzip.decompress(GZ.read_bytes()))
    con = sqlite3.connect(DB)
    cur = con.cursor()
    done = cur.execute("SELECT value FROM meta WHERE key='lexicon_pick'").fetchone()
    if done and done[0] == "usage" and not dry and "--dump" not in sys.argv:
        # A comparação parte do banco antigo (último homônimo); rodar de novo
        # sobre o banco já corrigido apagaria os nomes ajustados.
        con.close()
        DB.unlink()
        raise SystemExit("Banco já corrigido (meta lexicon_pick=usage). Nada a fazer.")
    present = {r[0] for r in cur.execute("SELECT id FROM lexicon")}
    changed = {k: v for k, v in changed.items() if k in present}
    print(f"   {len(changed)} existem no SQLite")

    if dry:
        for k, v in list(changed.items())[:30]:
            cur_g = cur.execute("SELECT gloss FROM lexicon WHERE id=?", (k,)).fetchone()[0]
            print(f"   {k}: {cur_g!r} → EN {v[1][5]!r}")
        con.close()
        DB.unlink()
        return

    # Traduções EN→PT: cache do translate_lexicon_pt + arquivo revisado à mão
    # (scripts/lexicon_fix_pt.json). Com --google, o que faltar vai para o
    # Google (deep-translator). Definição sem tradução fica VAZIA: melhor a
    # tela não mostrar definição do que mostrar a de outro homônimo.
    cache = tr.load_cache()
    if MANUAL.exists():
        cache.update(json.loads(MANUAL.read_text(encoding="utf-8")))
    pt_now = {
        r[0]: r[1] or "" for r in cur.execute("SELECT id, gloss FROM lexicon")
    }
    glosses: set[str] = set()
    for key, (old, new) in changed.items():
        if new[5] and keep_or_strip_gloss(key, old, new, pt_now[key]) is None:
            glosses.add(new[5])
    defs = {
        tr.clean_def_for_display(new[6])
        for old, new in changed.values()
        if new[6] and new[6] != old[6]
    }
    if "--dump" in sys.argv:
        todo = {
            "glosses": sorted(g for g in glosses if g not in cache),
            "definitions": sorted(d for d in defs if d not in cache),
        }
        DUMP.write_text(json.dumps(todo, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"   pendentes → {DUMP}: {len(todo['glosses'])} glosses, {len(todo['definitions'])} definições")
        con.close()
        DB.unlink()
        return
    if "--google" in sys.argv:
        from deep_translator import GoogleTranslator

        translator = GoogleTranslator(source="en", target="pt")
        print("3) Traduzindo…")
        tr.translate_unique(translator, sorted(glosses), cache, tr.BATCH_GLOSS, "gloss")
        tr.translate_unique(translator, sorted(defs), cache, tr.BATCH_DEF, "def")

    print("4) Gravando…")
    lex_updates = []
    keep_def = []
    tok_updates = []
    for key, (old, new) in changed.items():
        _id, _lang, lemma, translit, morph, g, d = new
        kept = keep_or_strip_gloss(key, old, new, pt_now[key])
        g_pt = kept if kept is not None else tr.proper_gloss(key, g, morph, cache.get(g, g))
        if d == old[6]:
            d_pt = None  # mesma definição: mantém a tradução atual
        else:
            d_pt = cache.get(tr.clean_def_for_display(d), "")
        ov = tr.OVERRIDES.get(key)
        if ov and "definition" in ov:
            d_pt = ov["definition"]
        if d_pt is None:
            keep_def.append((lemma, translit, morph, g_pt, key))
        else:
            lex_updates.append((lemma, translit, morph, g_pt, d_pt, key))
        tok_updates.append((g_pt, key))
    cur.executemany(
        "UPDATE lexicon SET lemma=?, translit=?, morph=?, gloss=?, definition=? WHERE id=?",
        lex_updates,
    )
    cur.executemany(
        "UPDATE lexicon SET lemma=?, translit=?, morph=?, gloss=? WHERE id=?",
        keep_def,
    )
    cur.executemany("UPDATE tokens SET gloss=? WHERE strong=?", tok_updates)
    blank = sum(1 for u in lex_updates if not u[4])
    print(f"   {len(lex_updates) + len(keep_def)} verbetes · {blank} sem definição (falta tradução)")
    cur.execute("INSERT OR REPLACE INTO meta(key,value) VALUES ('lexicon_pick','usage')")
    con.commit()
    cur.execute("VACUUM")
    con.close()

    with DB.open("rb") as src, gzip.open(GZ, "wb", compresslevel=9) as dst:
        dst.write(src.read())
    DB.unlink()
    print(f"Pronto: {GZ} ({GZ.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
