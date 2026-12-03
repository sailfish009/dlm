#!/usr/bin/env python3
"""0.0281: 인과 공리를 held-out 문서에 적용 (지표 수정).

리뷰 F1: 이전 지표는 have=facts(cause∪effect)로 시드해 derived∩facts=∅가 구성상 성립했다.
수정: seeds = 문서가 관측한 **원인**만, targets = 문서가 관측한 **효과**.
  confirmed = closure(seeds, rules) ∩ targets
  unconfirmed = closure(seeds, rules) − seeds − targets   (예측, 반증 아님)
통제: reverse(화살표 반전) / shuffle(효과 재배열) / none
셀프테스트: 완전일치 픽스처에서 confirmed ≥ 1 이어야 한다(F1 회귀 방지).
"""
import json, random, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
C = ROOT / 'corpus'

def load(name):
    p = C / name
    return [json.loads(l) for l in p.read_text().strip().split('\n')] if p.exists() else []

def closure(seeds, rules, cap=4):
    have = set(seeds); derived = []
    for _ in range(cap):
        new = [e for c, e in rules if c in have and e not in have]
        if not new: break
        for e in new:
            have.add(e); derived.append(e)
    return have, derived

def measure(seeds, targets, rules, cap=4):
    have, der = closure(seeds, rules, cap)
    der = [d for d in der if d not in targets or True]     # 도출은 targets 포함 가능
    conf = [d for d in der if d in targets]
    unc = [d for d in der if d not in targets]
    return {'derived': len(der), 'confirmed': len(conf), 'unconfirmed': len(unc)}

def selftest():
    """완전일치 픽스처: 같은 인과를 train/test가 진술 → confirmed ≥ 1."""
    seeds, targets = {'a'}, {'b'}
    r = measure(seeds, targets, [('a', 'b')])
    ok = r['confirmed'] == 1 and r['derived'] == 1
    print(f"SELFTEST derived={r['derived']} confirmed={r['confirmed']} "
          f"{'PASS' if ok else 'FAIL'}")
    return ok

def main():
    axioms = load('axioms.jsonl'); docs = load('test_docs.jsonl')
    all_rules = [(a['cause'], a['effect']) for a in axioms]
    strict_rules = [(a['cause'], a['effect']) for a in axioms if a['strict']]
    rev_rules = [(e, c) for c, e in all_rules]
    rnd = random.Random(11)
    eff = [e for _, e in all_rules]; rnd.shuffle(eff)
    shuf_rules = [(c, e) for (c, _), e in zip(all_rules, eff)]

    rows = []
    for d in docs:
        seeds, targets = set(d['causes']), set(d['effects'])
        r = {name: measure(seeds, targets, rules)
             for name, rules in (('all', all_rules), ('strict', strict_rules),
                                 ('reverse', rev_rules), ('shuffle', shuf_rules),
                                 ('none', []))}
        rows.append((d['url'], len(seeds), len(targets), r))
    for url, ns, nt, r in rows:
        print(f"APPLY {url.rsplit('/',1)[-1][:20]:20s} seeds={ns:3d} targets={nt:3d} " +
              " ".join(f"{k}(d,c,u)=({v['derived']},{v['confirmed']},{v['unconfirmed']})" for k, v in r.items()))
    tot = {k: [sum(x[3][k][m] for x in rows) for m in ('derived', 'confirmed', 'unconfirmed')]
           for k in ('all', 'strict', 'reverse', 'shuffle', 'none')}
    print("TOTAL " + " ".join(f"{k}={v}" for k, v in tot.items()))
    # 어휘 중첩: 공리 cause가 held-out 문서의 cause 집합에 등장하는가
    axc = {a['cause'] for a in axioms}
    tc = {c for d in docs for c in d['causes']}
    fireable = sum(1 for a in axioms if a['cause'] in tc)
    print(f"VOCAB axiom_causes={len(axc)} test_causes={len(tc)} "
          f"overlap={len(axc & tc)} axioms_with_fireable_cause={fireable}/{len(axioms)}")
    ok = selftest()

if __name__ == '__main__':
    main()
