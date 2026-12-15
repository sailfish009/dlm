#!/usr/bin/env python3
"""0488: 무접두 별칭의 토큰/문자 절감 측정(대표 코퍼스 12호출)."""
import re
from pathlib import Path
R = Path(__file__).resolve().parents[1]
TOK = re.compile(r'"(?:\\.|[^"\\])*"|[()\[\]]|[^\s()\[\]"]+')
# 대표 생성 코드: 결합자 12호출 (6종 x 2형태)
USES = [
    ("keep",    "(arc-keep [> _ 1] xs)",    "(keep [> _ 1] xs)"),
    ("keep",    "(arc-keep [equal _ 2] xs)", "(keep [equal _ 2] xs)"),
    ("rem",     "(arc-rem [> _ 1] xs)",     "(rem [> _ 1] xs)"),
    ("rem",     "(arc-rem [equal _ 2] xs)", "(rem [equal _ 2] xs)"),
    ("some",    "(arc-some [= _ 2] xs)",    "(some [= _ 2] xs)"),
    ("some",    "(arc-some [> _ 0] xs)",    "(some [> _ 0] xs)"),
    ("all",     "(arc-all [> _ 0] xs)",     "(all [> _ 0] xs)"),
    ("all",     "(arc-all [equal _ 9] xs)", "(all [equal _ 9] xs)"),
    ("dedup",   "(arc-dedup xs)",           "(dedup xs)"),
    ("dedup",   "(arc-dedup (list 1 2 1))", "(dedup (list 1 2 1))"),
    ("mappend", "(arc-mappend f xs)",       "(mappend f xs)"),
    ("mappend", "(arc-mappend (fn (x) (list x)) xs)", "(mappend (fn (x) (list x)) xs)"),
]
def tok(s): return len(TOK.findall(s))
old_c = sum(len(a) for _, a, _ in USES); new_c = sum(len(b) for _, _, b in USES)
old_t = sum(tok(a) for _, a, _ in USES); new_t = sum(tok(b) for _, _, b in USES)
print(f"calls={len(USES)}  chars {old_c} -> {new_c} ({new_c-old_c:+d})  tokens {old_t} -> {new_t} ({new_t-old_t:+d})")
per = sorted({len(a)-len(b) for _, a, b in USES})
print(f"per-call char delta set: {per}")
# 코어 실사용
core = list(Path(R/"src/dlm").glob("*.l")) + [Path(R/"src/agent/agent.l")] + list(Path(R/"src/lang").glob("*.l"))
hits = sum(p.read_text(errors="replace").count("arc-") for p in core if p.exists())
print(f"core arc-* occurrences: {hits}")
print(f"P2 chars == 4*uses: {'SUPPORTED' if (old_c-new_c)==4*len(USES) else 'REJECTED'} ({old_c-new_c} vs {4*len(USES)})")
print(f"P3 in-tree saving 0: {'SUPPORTED' if hits==0 else 'REJECTED'} (hits={hits})")
