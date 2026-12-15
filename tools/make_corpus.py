#!/usr/bin/env python3
"""결정적 합성 코퍼스: 문서 단위 12개, 각 ~10줄. 사람 라벨 없음(라벨은 커널이 준다)."""
import random, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
OUT = R / "data/corpus"
OUT.mkdir(parents=True, exist_ok=True)
USERS = ["alice", "bob", "carol"]
ACTS = ["read"]
RES = ["report", "summary", "budget", "archive"]
def R_(rng): return rng.choice(RES)
def U_(rng): return rng.choice(USERS)
PROSE = [
 "The quarterly review process requires stakeholder alignment before the roadmap is finalized",
 "Teams working across time zones often discover that asynchronous communication reduces misunderstanding",
 "A curriculum that rewards explicit reasoning tends to produce better transfer across tasks",
 "Reviewers who disagree should record the disagreement rather than average it away silently",
 "Distribution shift makes offline metrics optimistic in ways that surprise operators later",
]
def doc_vocab(rng):
    return [f"{U_(rng)} can {rng.choice(ACTS)} {R_(rng)}" for _ in range(10)]
def doc_prose(rng):
    return [rng.choice(PROSE) for _ in range(10)]
def doc_html(rng):
    return [f'<li>{U_(rng)} can {rng.choice(ACTS)} {R_(rng)}</li>' for _ in range(10)]
def doc_semicolon(rng):
    return ["; ".join(f"{U_(rng)} can {rng.choice(ACTS)} {R_(rng)}" for _ in range(4)) for _ in range(10)]
def doc_mixed(rng):
    out = []
    for i in range(10):
        out.append(f"{U_(rng)} can {rng.choice(ACTS)} {R_(rng)}" if i % 2 == 0 else rng.choice(PROSE))
    return out
def doc_caps(rng):
    return [f"{U_(rng).capitalize()} can {rng.choice(ACTS)} {R_(rng)}." for _ in range(10)]
def doc_punct(rng):
    return [f"{U_(rng)} can {rng.choice(ACTS)} {R_(rng)}," for _ in range(10)]
def doc_rule(rng):
    return [f"if someone can read {R_(rng)} then someone can read {R_(rng)}" for _ in range(10)]
def doc_neg(rng):
    return ["no one can write report" for _ in range(10)]
def doc_guard(rng):
    return [f"someone can read {R_(rng)} unless someone is blocked" for _ in range(10)]
def doc_state(rng):
    return [f"{U_(rng)} is blocked" for _ in range(10)]
GENS = [doc_vocab, doc_prose, doc_html, doc_semicolon, doc_mixed, doc_caps,
        doc_punct, doc_rule, doc_neg, doc_guard, doc_state, doc_vocab]
rows = []
for i, g in enumerate(GENS):
    rng = random.Random(1000 + i)
    for j, line in enumerate(g(rng)):
        rows.append((f"d{i:02d}", j, line))
with open(OUT / "lines.tsv", "w", encoding="utf-8") as f:
    for d, j, line in rows:
        f.write(f"{d}\t{j}\t{line}\n")
print(f"{len(rows)} lines, {len(GENS)} docs -> {OUT/'lines.tsv'}")
