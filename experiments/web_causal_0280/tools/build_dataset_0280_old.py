#!/usr/bin/env python3
"""0.0280: 다양한 웹 문서 → 인과 문장 추출 → 기저공리(인과) 데이터셋 구성.

원칙:
  - LLM 없음, 패턴 기반. 각 사실/공리에 URL provenance.
  - 방향 단서를 보존: "A causes B" vs "B is caused by A" vs "due to A, B".
  - 단정/개연 구분: "may/can/could" → defeasible.
  - train/test는 **URL 단위로 분리**(같은 문서 문장 누출 금지).
출력(결정적, 정렬):
  corpus/sentences.jsonl, corpus/axioms.jsonl, corpus/facts_test.jsonl, corpus/adequacy.txt
"""
import re, json, hashlib, random
from pathlib import Path
from html.parser import HTMLParser

ROOT = Path(__file__).resolve().parent.parent
PAGES = ROOT / 'corpus' / 'pages'
OUT = ROOT / 'corpus'

# ---------- HTML → 문장 ----------
class Text(HTMLParser):
    def __init__(self):
        super().__init__(); self.skip = 0; self.chunks = []
    def handle_starttag(self, tag, attrs):
        if tag in ('script', 'style', 'sup', 'table', 'ref'): self.skip += 1
        if tag in ('p', 'li', 'h2', 'h3'): self.chunks.append('\n')
    def handle_endtag(self, tag):
        if tag in ('script', 'style', 'sup', 'table', 'ref') and self.skip: self.skip -= 1
    def handle_data(self, d):
        if not self.skip: self.chunks.append(d)

def html_sentences(path):
    p = Text(); p.feed(path.read_text(errors='ignore'))
    text = re.sub(r'\[\d+\]', '', ''.join(p.chunks))
    text = re.sub(r'\s+', ' ', text)
    out = []
    for s in re.split(r'(?<=[.!?])\s+', text):
        s = s.strip()
        if 40 <= len(s) <= 400: out.append(s)
    return out

# ---------- 인과 패턴 ----------
CAUSE = r'([a-z][a-z0-9\- ]{2,60})'
EFFECT = r'([a-z][a-z0-9\- ]{2,60})'
PATTERNS = [
    ('fwd',  re.compile(rf'{CAUSE}\s+(?:\w+\s+)?(?:causes|leads to|results in|gives rise to|triggers|induces|produces)\s+{EFFECT}')),
    ('rev',  re.compile(rf'{EFFECT}\s+(?:is|are)\s+(?:\w+\s+)?caused by\s+{CAUSE}')),
    ('due',  re.compile(rf'(?:due to|because of)\s+{CAUSE}\s*,?\s*{EFFECT}')),
    ('contrib', re.compile(rf'{CAUSE}\s+(?:\w+\s+)?contributes to\s+{EFFECT}')),
]
HEDGE = re.compile(r'\b(may|can|could|might|often|sometimes|typically|usually)\b')

def clean(x):
    x = re.sub(r'^(?:the|a|an)\s+', '', x.strip().lower())
    x = re.sub(r'[^a-z0-9\- ]+', ' ', x)
    x = re.sub(r'\s+', ' ', x).strip()
    return x[:60]

def extract(sentence):
    s = sentence.lower()
    strict = 0 if HEDGE.search(s) else 1
    for kind, rx in PATTERNS:
        m = rx.search(s)
        if not m: continue
        if kind == 'rev': cause, effect = clean(m.group(2)), clean(m.group(1))
        else:             cause, effect = clean(m.group(1)), clean(m.group(2))
        if not cause or not effect or cause == effect: continue
        if len(cause.split()) > 6 or len(effect.split()) > 6: continue
        return {'cause': cause, 'effect': effect, 'cue': kind, 'strict': strict}
    return None

def main():
    manifest = [l.split('\t') for l in (ROOT/'corpus'/'manifest.tsv').read_text().strip().split('\n')]
    urls = sorted({m[0] for m in manifest if len(m) >= 2})
    rm = random.Random(7); test_urls = set(rm.sample(urls, max(1, len(urls)//4)))
    train_urls = [u for u in urls if u not in test_urls]

    sentences, axioms, facts_test = [], {}, []
    stats = {'pages': 0, 'sentences': 0, 'causal': 0, 'strict': 0, 'hedged': 0}
    for url in urls:
        name = url.rsplit('/', 1)[-1]
        path = PAGES / f'{name}.html'
        if not path.exists(): continue
        stats['pages'] += 1
        for i, s in enumerate(html_sentences(path)):
            stats['sentences'] += 1
            ex = extract(s)
            if not ex: continue
            stats['causal'] += 1
            stats[( 'strict' if ex['strict'] else 'hedged')] += 1
            sid = hashlib.sha256(f'{url}#{i}'.encode()).hexdigest()[:12]
            rec = {'sid': sid, 'url': url, 'sentence': s, **ex}
            sentences.append(rec)
            key = (ex['cause'], ex['effect'])
            if url in train_urls:
                a = axioms.setdefault(key, {'cause': ex['cause'], 'effect': ex['effect'],
                                            'strict_votes': 0, 'hedged_votes': 0, 'urls': set()})
                a['strict_votes' if ex['strict'] else 'hedged_votes'] += 1
                a['urls'].add(url)
            else:
                facts_test.append(rec)

    # axioms: 중복 제거 + 지지 URL 수 + strict 판정(단정 우세)
    ax_out = []
    for i, ((c, e), a) in enumerate(sorted(axioms.items())):
        ax_out.append({'axiom_id': f'ax{i:04d}', 'cause': c, 'effect': e,
                       'strict': int(a['strict_votes'] >= a['hedged_votes']),
                       'support_urls': sorted(a['urls']),
                       'strict_votes': a['strict_votes'], 'hedged_votes': a['hedged_votes']})
    # ---- 적합성(adequacy) ----
    from collections import Counter
    cause_out = Counter(a['cause'] for a in ax_out)
    redundancy = sum(1 for a in ax_out if len(a['support_urls']) > 1)
    reverse_pairs = sum(1 for a in ax_out if any((b['cause'], b['effect']) == (a['effect'], a['cause']) for b in ax_out))
    multi_effect = sum(1 for c, n in cause_out.items() if n > 1)
    dom = Counter(u.split('/wiki/')[1].split('_')[0] for u in urls)
    (OUT/'sentences.jsonl').write_text('\n'.join(json.dumps(r, sort_keys=True) for r in sentences) + '\n')
    (OUT/'axioms.jsonl').write_text('\n'.join(json.dumps(a, sort_keys=True) for a in ax_out) + '\n')
    (OUT/'facts_test.jsonl').write_text('\n'.join(json.dumps(r, sort_keys=True) for r in facts_test) + '\n')
    lines = [
        f"PAGES {stats['pages']} url_train={len(train_urls)} url_test={len(test_urls)}",
        f"SENTENCES {stats['sentences']} causal={stats['causal']} strict={stats['strict']} hedged={stats['hedged']}",
        f"AXIOMS {len(ax_out)} support_gt1={redundancy} reverse_pairs={reverse_pairs} causes_with_multiple_effects={multi_effect}",
        f"TEST_FACTS {len(facts_test)} distinct_urls={len({r['url'] for r in facts_test})}",
        f"DOMAINS {len(dom)} top={dom.most_common(5)}",
    ]
    (OUT/'adequacy.txt').write_text('\n'.join(lines) + '\n')
    print('\n'.join(lines))

if __name__ == '__main__':
    main()
