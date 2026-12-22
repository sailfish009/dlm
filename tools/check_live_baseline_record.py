#!/usr/bin/env python3
"""Offline verifier for the recorded live web + live LLM-DLM REPL baseline."""
import json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
j = json.loads((ROOT / "out/live_baseline.json").read_text())
web_raw = (ROOT / j["web"]["raw"]).read_text()
llm_raw = (ROOT / j["llm"]["raw"]).read_text()
ok = all(j["gate"].values())
ok = ok and j["web"]["prov"] >= 2 and j["web"]["obs"] >= 2
ok = ok and len(j["web"]["answers"]) >= 2
ok = ok and web_raw.count("https-open host simple.wikipedia.org") >= 2
ok = ok and "open simple.wikipedia.org" in web_raw
ok = ok and "ROUND-PARSE" in llm_raw and "ROUND-VERDICT" in llm_raw
ok = ok and "ASK-REPLY" in llm_raw and "@@READ " in llm_raw
ok = ok and "stale" in llm_raw and str(j["llm"]["model"]).strip("'\"") != "unknown"
print("LIVE-BASELINE-RECORD model=%s web=%s llm=%s" % (
    j["llm"]["model"], j["web"]["gate"], j["llm"]["gate"]))
print("LIVE-BASELINE-RECORD", "PASS" if ok else "FAIL")
if not ok:
    sys.exit(1)
