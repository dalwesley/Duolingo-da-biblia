#!/usr/bin/env python3
"""Confere verbetes-chave do léxico Strong no asset do app.

Pega regressões do homônimo errado (Jesus→Josué, olho→primavera…).
Rodar depois de qualquer build/patch do bible_study.sqlite.gz:

  python3 scripts/check_lexicon.py
"""

from __future__ import annotations

import gzip
import sqlite3
import sys
import tempfile
from pathlib import Path

GZ = Path(__file__).resolve().parents[1] / "assets" / "data" / "bible_study.sqlite.gz"

# Strong → gloss PT esperado (igual, sem maiúsculas/minúsculas).
EXPECTED = {
    "G2424": "jesus",
    "G2962": "senhor: deus",
    "H0430": "deus",
    "H1121": "filho",
    "H1323": "filha",
    "H1471": "nação",
    "H3068": "senhor",
    "H3820": "coração",
    "H4714": "egito",
    "H5869": "olho",
    "H5892": "cidade",
    "H5971": "povo",
    "H5927": "subir",
    "H0001": "pai",
}

# Glosses que nunca podem aparecer (homônimo raro / tradução errada).
FORBIDDEN = {"josué", "primavera", "leb", "banho (shua)", "(gibeate)-elohim"}

# Strongs corrigidos na leitura pelo app (lib/utils/lexicon_pt_overrides.dart).
OVERRIDES_DART = Path(__file__).resolve().parents[1] / "lib" / "utils" / "lexicon_pt_overrides.dart"


def main() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        db = Path(tmp) / "s.sqlite"
        db.write_bytes(gzip.decompress(GZ.read_bytes()))
        con = sqlite3.connect(db)
        errors: list[str] = []
        for sid, want in EXPECTED.items():
            row = con.execute("SELECT gloss FROM lexicon WHERE id=?", (sid,)).fetchone()
            got = (row[0] if row else "").strip().lower()
            if got != want:
                errors.append(f"{sid}: gloss {got!r}, esperado {want!r}")
            tok = con.execute(
                "SELECT DISTINCT lower(gloss) FROM tokens WHERE strong=?", (sid,)
            ).fetchall()
            bad = [t[0] for t in tok if t[0] != want]
            if bad:
                errors.append(f"{sid}: tokens com gloss {bad[:3]}")
        import re

        overridden = set(re.findall(r"'([HG]\d{4,5})': LexiconPtOverride", OVERRIDES_DART.read_text()))
        for sid, g in con.execute("SELECT id, lower(gloss) FROM lexicon"):
            # H3091 = Josué de verdade.
            if g in FORBIDDEN and sid != "H3091" and sid not in overridden:
                errors.append(f"{sid}: gloss proibido {g!r}")
        con.close()
    if errors:
        print("\n".join(errors))
        return 1
    print(f"ok: {len(EXPECTED)} verbetes-chave")
    return 0


if __name__ == "__main__":
    sys.exit(main())
