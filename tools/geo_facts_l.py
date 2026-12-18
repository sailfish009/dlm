#!/usr/bin/env python3
"""Convert data/web/geo_0528.jsonl into a Maru-loadable fact list (data/web/geo_0528_facts.l).
Filter: atom's first arg (lowercased) equals document title lowercased (same as tools/geo_basis.py)."""
import json, pathlib
root = pathlib.Path(__file__).resolve().parents[1]
src = root / "data/web/geo_0528.jsonl"
dst = root / "data/web/geo_0528_facts.l"
facts = []
for line in open(src):
    r = json.loads(line)
    t = r["title"].lower()
    for a in r["atoms"]:
        if a and a[1].lower() == t:
            facts.append((r["title"], a[0].lower(), [x.lower() for x in a[1:]], r.get("provenance", "")))
def q(s): return '"' + s.replace('"', '\\"') + '"'
out = [";;; geo_0528_facts.l — generated from data/web/geo_0528.jsonl (65 title-filtered facts)", "(define GEO-FACTS (list"]
for title, pred, args, prov in facts:
    out.append("  (list " + q(title) + " '" + pred + " (list " + " ".join(q(x) for x in args) + ") " + q(prov) + ")")
out.append("))")
dst.write_text("\n".join(out) + "\n")
print("facts", len(facts), "->", dst)
