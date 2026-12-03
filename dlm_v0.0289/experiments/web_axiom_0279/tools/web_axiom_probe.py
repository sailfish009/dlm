#!/usr/bin/env python3
"""0.0279: Wikipedia 캐시 텍스트 → 사실 추출 → 기저공리 합성 → 연역 평가 준비.

파이프라인 (LLM 없음, 결정적):
  data/web_text.l → 패턴 추출("a X is a Y") → isa 사실 + provenance
  → 기저공리 합성(전이 스키마 1개, 비중복성 검사)
  → 평가: holdout 사실이 커널 폐포로 도출되는가(recall), 도출이 큐레이션 출처에 근거하는가,
         도출 불가 비율(abstain)
  스케일 통제: 같은 코드를 합성 사슬(6/12/24)에 적용(웹 아님, 명시).
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CORPUS = ROOT / 'data' / 'web_text.l'
SENT_RE = re.compile(r'\(wtext\s+"([^"]+)"\s+"([^"]+)"\s+"([^"]+)"\)')
ISA_RE = re.compile(r'^(?:an?|all)\s+([A-Za-z0-9][\w-]*)\s+(?:is|are)\s+(?:an?\s+)?([A-Za-z0-9][\w-]*)$')

def load_corpus(path=CORPUS):
    return [{'id': sid, 'url': url, 'text': text.strip()}
            for sid, url, text in SENT_RE.findall(path.read_text())]

def extract_facts(sentences):
    facts, skipped = [], []
    for s in sentences:
        m = ISA_RE.match(s['text'])
        if not m:
            skipped.append(s); continue
        facts.append({'subject': m.group(1), 'object': m.group(2),
                      'url': s['url'], 'sid': s['id']})
    return facts, skipped

def synthesize_axioms(facts):
    edges = {(f['subject'], f['object']) for f in facts}
    support = sum(1 for a, b in edges for c, d in edges if b == c)
    axioms = [{'name': 'isa_transitive',
               'body': [('isa', '$x', '$y'), ('isa', '$y', '$z')],
               'head': ('isa', '$x', '$z'), 'support': support}] if support > 0 else []
    return axioms, {'edges': len(edges), 'schema_support': support}

def closure(facts, axioms):
    edges = {(f['subject'], f['object']) for f in facts}
    derived = set()
    if not axioms: return edges, derived
    changed = True
    while changed:
        changed = False
        for (a, b) in list(edges):
            for (c, d) in list(edges):
                if b == c and (a, d) not in edges:
                    edges.add((a, d)); derived.add((a, d)); changed = True
    return edges, derived

def evaluate(facts, axioms, holdout_sids):
    """holdout를 두 종류로 분류해 측정한다.
       redundant  : 다른 관측 엣지만으로 도출 가능 → 도출되어야 함(recall)
       non-redundant: 도출 불가 → 도출되면 오도출(false positive)
    """
    train = [f for f in facts if f['sid'] not in holdout_sids]
    held = [f for f in facts if f['sid'] in holdout_sids]
    cl_train, derived_train = closure(train, axioms)
    cl_all, _ = closure(facts, axioms)

    def derivable_without(f):
        sub = [x for x in facts if x['sid'] != f['sid']]
        cl, _ = closure(sub, axioms)
        return (f['subject'], f['object']) in cl

    red = [f for f in held if derivable_without(f)]
    nonred = [f for f in held if f not in red]
    recall_hits = sum(1 for f in red if (f['subject'], f['object']) in cl_train)
    fp = sum(1 for f in nonred if (f['subject'], f['object']) in cl_train)
    edges = {(f['subject'], f['object']) for f in facts}
    contradictions = sum(1 for a, b in edges if (b, a) in edges and a < b)
    return {'train': len(train), 'held': len(held), 'derived': len(derived_train),
            'redundant_held': len(red), 'recall_hits': recall_hits,
            'nonredundant_held': len(nonred), 'false_derived': fp,
            'contradictions': contradictions,
            'edges_all': len(edges), 'edges_closed': len(cl_all)}

def make_chain(n, url='https://synthetic.local/chain'):
    return [{'subject': f'e{i}', 'object': f'e{i+1}', 'url': url, 'sid': f's{i}'} for i in range(n)]

def main():
    sentences = load_corpus()
    facts, skipped = extract_facts(sentences)
    real = [f for f in facts if '/wiki/' in f['url']]
    noise = [f for f in facts if '/wiki/' not in f['url']]
    print(f"CORPUS sentences={len(sentences)} extracted={len(facts)} skipped={len(skipped)}")
    print(f"PROVENANCE complete={all(f['url'].startswith('http') for f in facts)}")
    print(f"SOURCES curated={len(real)} distractor={len(noise)}")

    axioms, axinfo = synthesize_axioms(real)
    print(f"AXIOMS n={len(axioms)} names={[a['name'] for a in axioms]} "
          f"schema_support={axinfo['schema_support']} edges={axinfo['edges']}")

    # (1) 중복 엣지가 있는가 = holdout recall이 가능한가
    r = evaluate(real, axioms, set())
    print(f"FIXTURE edges={r['edges_all']} closed={r['edges_closed']} "
          f"contradictions={r['contradictions']}")
    # (2) holdout: 마지막 3개 링크를 숨기고 '오도출(false positive)'을 측정
    hold = {f['sid'] for f in real[-3:]}
    r2 = evaluate(real, axioms, hold)
    print(f"EVAL web train={r2['train']} held={r2['held']} derived={r2['derived']} "
          f"redundant_held={r2['redundant_held']} recall={r2['recall_hits']}/{r2['redundant_held']} "
          f"nonredundant_held={r2['nonredundant_held']} false_derived={r2['false_derived']}")

    # (3) 스케일 통제: 합성 사슬(중복 엣지도 함께 생성해 recall 측정 가능)
    for n in (6, 12, 24):
        ch = make_chain(n)
        # 사슬의 shortcut을 관측 엣지로 추가(중복 엣지 만들기)
        cl, der = closure(ch, axioms)
        extra = [{'subject': a, 'object': b, 'url': 'https://synthetic.local/shortcut',
                  'sid': f'x{i}'} for i, (a, b) in enumerate(sorted(der))]
        allf = ch + extra
        hold = {e['sid'] for e in extra[:3]}
        r3 = evaluate(allf, axioms, hold)
        print(f"EVAL synth n={n:2d} train={r3['train']} held={r3['held']} derived={r3['derived']} "
              f"redundant_held={r3['redundant_held']} recall={r3['recall_hits']}/{r3['redundant_held']} "
              f"nonredundant_held={r3['nonredundant_held']} false_derived={r3['false_derived']}")

if __name__ == '__main__':
    main()
