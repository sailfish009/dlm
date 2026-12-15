#!/usr/bin/env python3
"""0468 [C]: 표면 특징으로 커널 수용 여부를 예측. 라벨은 커널이 준다. 문서 단위 홀드아웃."""
import numpy as np, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
rows = []
for line in open(R/"out/labels.tsv", encoding="utf-8"):
    d, j, lab, text = line.rstrip("\n").split("\t", 3)
    rows.append((d, text, 1 if lab == "ingested" else 0))
LEX = set("""alice bob carol can read report summary budget archive blocked is no one
someone if then unless write""".split())
def feats(text, use_tags=True):
    toks = text.split()
    low = [t.strip("<li/>.,;").lower() for t in toks]
    inlex = sum(1 for t in low if t in LEX) / max(1, len(low))
    f = [len(toks) / 10.0, inlex,
         1.0 if text[:1].isupper() else 0.0,
         1.0 if "." in text else 0.0,
         1.0 if "," in text else 0.0,
         1.0 if ";" in text else 0.0]
    if use_tags:
        f += [1.0 if "<" in text else 0.0, 1.0 if ">" in text else 0.0]
    return f
def train(X, y, epochs=4000, lr=0.5, l2=1e-3):
    w = np.zeros(X.shape[1]); b = 0.0
    for _ in range(epochs):
        p = 1/(1+np.exp(-(X@w+b)))
        g = X.T@(p-y)/len(y) + l2*w
        w -= lr*g; b -= lr*np.mean(p-y)
    return w, b
def acc(X, y, w, b):
    p = (X@w+b) > 0
    return float(np.mean(p == (y == 1)))
docs = sorted({r[0] for r in rows})
train_docs = {d for i, d in enumerate(docs) if i % 2 == 0}
te = [(t, y) for d, t, y in rows if d not in train_docs]
tr = [(t, y) for d, t, y in rows if d in train_docs]
def build(data, use_tags=True):
    X = np.array([feats(t, use_tags) for t, _ in data]); y = np.array([y for _, y in data], float)
    return X, y
Xtr, ytr = build(tr); Xte, yte = build(te)
w, b = train(Xtr, ytr)
a_full = acc(Xte, yte, w, b)
Xtr2, _ = build(tr, False); Xte2, _ = build(te, False)
w2, b2 = train(Xtr2, ytr)
a_abl = acc(Xte2, yte, w2, b2)
maj = max(yte.mean(), 1-yte.mean())
print(f"train docs {len(tr)} lines / test docs {len(te)} lines ({len(te)}줄)")
print(f"holdout acc = {a_full:.3f}   majority baseline = {maj:.3f}")
print(f"ablation(태그 특징 제거) acc = {a_abl:.3f}  (하락 {a_full-a_abl:+.3f})")
print(f"P1 acc>=0.85: {'SUPPORTED' if a_full>=0.85 else 'REJECTED'}")
print(f"P2 acc>=maj+0.15: {'SUPPORTED' if a_full>=maj+0.15 else 'REJECTED'}")
print(f"P3 ablation drop>=0.10: {'SUPPORTED' if (a_full-a_abl)>=0.10 else 'REJECTED'}")

# ---- 탐색(사후, 판정 아님): 유형 층화 분할 ----
ORDER = {"d00":"vocab","d01":"prose","d02":"html","d03":"semicolon","d04":"mixed","d05":"caps",
         "d06":"punct","d07":"rule","d08":"neg","d09":"guard","d10":"state","d11":"vocab2"}
strat_train = {"d00","d02","d04","d07","d09","d10"}   # 유형별 1개씩 교대
tr2 = [(t,y) for d,t,y in rows if d in strat_train]
te2 = [(t,y) for d,t,y in rows if d not in strat_train]
Xtr3,ytr3 = build(tr2); Xte3,yte3 = build(te2)
w3,b3 = train(Xtr3,ytr3)
a_s = acc(Xte3,yte3,w3,b3)
maj2 = max(yte3.mean(), 1-yte3.mean())
print(f"[탐색·사후] 층화 분할 acc = {a_s:.3f} (baseline {maj2:.3f}), 테스트 유형 = {sorted({ORDER[d] for d in set(docs)-strat_train})}")
