#!/usr/bin/env python3
"""dlm 0.0528 — 웹 관측 코퍼스에서 기저 공리 유도 + 홀드아웃 평가.
자료: data/web/geo_0528.jsonl (Maru https-open 이 실제 위키피디아에서 가져온 관측).
사전 등록 규칙:
  * 사실 필터: 원자 첫 인자가 그 문서 제목(소문자)과 같은 것만 '그 문서에 대한 관측'으로 센다.
  * 대상 술어 P = country, 관계 B = in.
  * 후보 규칙 공간: country(X) :- in(X,Y), Q(Y)   (Q: 관측된 단항 술어)
                   country(X) :- in(X,Y)
                   country(X) :- Q(X)
  * 채택 조건(훈련): 훈련 양성 ≥2 커버, 훈련 오파생 0, Q 확장 크기 ≥2,
    선택은 훈련 커버 최대 → 몸체 리터럴 최소 → 사전순.
  * 평가: 접힘 집합 = in-대상이 관측된 대륙 술어(continent)인 픽스처 문서 제목
    (사전 지정: continent 술어 확장의 원소를 in-대상으로 가진 문서).
    각 접힘에서 해당 문서의 country 사실을 감춘 기저로 폐포를 계산해
    감춘 양성의 파생 여부(TP/FN)와, 전체 관측 country 사실에 없는 파생(FP)을 센다.
  * 정적 기준선: 빈 규칙, in-static (country(X) :- in(X,Y)), 신뢰도 기준선은 별도 보고.
"""
import json, sys, os

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "data/web/geo_0528.jsonl")
recs = [json.loads(l) for l in open(path)]
facts = []
for r in recs:
    t = r["title"].lower()
    for a in r["atoms"]:
        if a and a[1].lower() == t:
            facts.append((a[0], tuple(x.lower() for x in a[1:]), r["title"]))
titles = [r["title"] for r in recs]
allobs = {(p, a) for p, a, _ in facts}
P = "country"
unary = sorted({p for p, a, _ in facts if len(a) == 1})
binary = sorted({p for p, a, _ in facts if len(a) == 2})

def induce(base):
    out = []
    for Q in unary:
        if Q == P:
            continue
        ext = {a[0] for p, a in base if p == Q}
        if len(ext) < 2:
            continue
        cov, fal = set(), set()
        for p, a in base:
            if p == "in" and (Q, (a[1],)) in base:
                (cov if (P, (a[0],)) in base else fal).add(a[0])
        if len(cov) >= 2 and not fal:
            out.append((("q", Q), len(cov), 2))
    cov, fal = set(), set()
    for p, a in base:
        if p == "in":
            (cov if (P, (a[0],)) in base else fal).add(a[0])
    if len(cov) >= 2 and not fal:
        out.append((("exist",), len(cov), 1))
    for Q in unary:
        if Q == P:
            continue
        ext = {a[0] for p, a in base if p == Q}
        if len(ext) < 2:
            continue
        cov, fal = set(), set()
        for p, a in base:
            if p == Q:
                (cov if (P, (a[0],)) in base else fal).add(a[0])
        if len(cov) >= 2 and not fal:
            out.append((("u", Q), len(cov), 1))
    out.sort(key=lambda t: (-t[1], t[2], str(t[0])))
    return out

def derive(rule, base):
    preds = set()
    if rule[0] == "q":
        Q = rule[1]
        for p, a in base:
            if p == "in" and (Q, (a[1],)) in base:
                preds.add(a[0])
    elif rule[0] == "exist":
        for p, a in base:
            if p == "in":
                preds.add(a[0])
    else:
        Q = rule[1]
        for p, a in base:
            if p == Q:
                preds.add(a[0])
    return preds

# fold set (pre-registered): documents whose in-target is in the observed continent extension
cont_ext = {a[0] for p, a in allobs if p == "continent"}
folds = []
for t in titles:
    tl = t.lower()
    if any(p == "in" and a[0] == tl and a[1] in cont_ext for p, a, tt in facts if tt == t):
        folds.append(t)
obs_country = {a[0] for p, a in allobs if p == P}

def evaluate(rulefn):
    tp = fp = fn = 0
    per = {}
    for t in folds:
        base = {(p, a) for p, a, tt in facts if not (tt == t and p == P)}
        withheld = {a[0] for p, a, tt in facts if tt == t and p == P}
        preds = rulefn(base)
        tp += len(withheld & preds)
        fn += len(withheld - preds)
        fp += len(preds - obs_country)
        per[t] = {"derived": sorted(withheld & preds), "fp": sorted(preds - obs_country), "fn": sorted(withheld - preds)}
    return tp, fp, fn, per

# learned rule per fold (LOOCV: induce from all facts except fold document's country facts)
learned = {}
first = None
for t in folds:
    # 훈련: 접힘 문서의 모든 사실을 제외한 코퍼스에서 유도
    train = {(p, a) for p, a, tt in facts if tt != t}
    rules = induce(train)
    if not rules:
        continue
    r = rules[0][0]
    learned[t] = r
    if first is None:
        first = r
# evaluate using each fold's own induced rule
tp = fp = fn = 0
per = {}
for t in folds:
    if t not in learned:
        continue
    rule = learned[t]
    base = {(p, a) for p, a, tt in facts if not (tt == t and p == P)}
    withheld = {a[0] for p, a, tt in facts if tt == t and p == P}
    preds = derive(rule, base)
    tp += len(withheld & preds)
    fn += len(withheld - preds)
    fp += len(preds - obs_country)
    per[t] = {"rule": rule, "derived": sorted(withheld & preds), "fp": sorted(preds - obs_country),
              "fn": sorted(withheld - preds)}

# baselines
b_empty = evaluate(lambda base: set())
b_static = evaluate(lambda base: {a[0] for p, a in base if p == "in"})

res = {
    "facts": len(facts), "titles": len(titles), "folds": folds,
    "unary_predicates": len(unary), "binary_predicates": binary,
    "train_rule_first_fold": first,
    "learned": {"tp": tp, "fp": fp, "fn": fn, "per_fold": per},
    "baselines": {
        "empty": {"tp": b_empty[0], "fp": b_empty[1], "fn": b_empty[2]},
        "in_static": {"tp": b_static[0], "fp": b_static[1], "fn": b_static[2]},
    },
}
print(json.dumps(res, indent=1, ensure_ascii=False))
