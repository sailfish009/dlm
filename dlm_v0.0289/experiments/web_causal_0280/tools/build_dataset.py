#!/usr/bin/env python3
"""0.0281: 웹 문서 → 인과 공리 데이터셋 (추출 정밀도 수정 + 증거 해시 + 문서 단위 seed/target).

리뷰 반영:
  F3 추출 정밀도: 단어 경계·토큰 상한·stopword 배제·`due to`는 쉼표 필수
  F4 페이지 해시: manifest의 sha256을 게이트가 대조(여기서는 재계산해 다시 기록)
  F5 hedge: cue 주변 ±40자 창에서만 판정
  F7 산출물 이름/수치 정직: causal.jsonl(인과), test_docs.jsonl(문서별 cause/effect)
"""
import re, json, hashlib, random
from pathlib import Path
from html.parser import HTMLParser

ROOT = Path(__file__).resolve().parent.parent
PAGES = ROOT / 'corpus' / 'pages'
OUT = ROOT / 'corpus'
MANIFEST = OUT / 'manifest.tsv'

STOP = set('''the a an and or but of to in on for with by from as at is are was were be been being
that this these those it its their his her they we he she you i not no nor if then than so such
which who whom whose what when where why how all any both each few more most other some only own
same too very can will just should now also may might could would must into over under about'''.split())
HEDGE_WORDS = {'may', 'can', 'could', 'might', 'often', 'sometimes', 'typically', 'usually'}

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

def html_sentences(text):
    p = Text(); p.feed(text)
    t = re.sub(r'\[\d+\]', '', ''.join(p.chunks))
    t = re.sub(r'\s+', ' ', t)
    return [s.strip() for s in re.split(r'(?<=[.!?])\s+', t) if 40 <= len(s) <= 400]

NP = r"[a-z][a-z0-9\-]*(?: [a-z][a-z0-9\-]*){0,3}"
FWD = re.compile(rf"\b({NP})\s+(?:causes?|leads to|results in|triggers|induces|produces|contributes to)\s+({NP})\b")
REV = re.compile(rf"\b({NP})\s+(?:is|are)\s+caused by\s+({NP})\b")
DUE = re.compile(r"\bdue to\s+([^,;.]{4,60}?),\s*([^,;.]{4,60}?)(?:[.;]|$)")

def clean(np):
    toks = [t for t in np.strip().split() if t]
    while toks and toks[0] in STOP: toks.pop(0)
    while toks and toks[-1] in STOP: toks.pop()
    if not toks or len(toks) > 4: return None
    term = ' '.join(toks)
    if len(term) < 3: return None
    if all(t in STOP for t in toks): return None
    return term

def hedge_local(sentence, pos):
    lo, hi = max(0, pos - 40), min(len(sentence), pos + 40)
    return 0 if any(w in HEDGE_WORDS for w in re.findall(r"[a-z]+", sentence[lo:hi])) else 1

def extract(sentence):
    s = sentence.lower()
    for rx, kind in ((FWD, 'fwd'), (REV, 'rev'), (DUE, 'due')):
        m = rx.search(s)
        if not m: continue
        if kind == 'rev': cause, effect = clean(m.group(2)), clean(m.group(1))
        else:             cause, effect = clean(m.group(1)), clean(m.group(2))
        if not cause or not effect or cause == effect: continue
        if cause in effect or effect in cause: continue
        return {'cause': cause, 'effect': effect, 'cue': kind,
                'strict': hedge_local(s, m.start())}
    return None

def main():
    rows = [l.split('\t') for l in MANIFEST.read_text().strip().split('\n') if l.strip()]
    pages = []
    for url, sha, size, ts in rows:
        name = url.rsplit('/', 1)[-1]
        path = PAGES / f'{name}.html'
        if not path.exists(): continue
        data = path.read_bytes()
        pages.append({'url': url, 'name': name, 'sha': sha, 'actual': hashlib.sha256(data).hexdigest(),
                      'text': data.decode('utf-8', errors='ignore')})
    bad = [p['name'] for p in pages if p['sha'] != p['actual']]
    urls = sorted(p['url'] for p in pages)
    rnd = random.Random(7); test_urls = set(rnd.sample(urls, max(1, len(urls) // 4)))

    causal, axioms, docs = [], {}, {}
    stats = {'pages': len(pages), 'sentences': 0, 'causal': 0, 'strict': 0, 'hedged': 0}
    for p in pages:
        u = p['url']
        for i, sent in enumerate(html_sentences(p['text'])):
            stats['sentences'] += 1
            ex = extract(sent)
            if not ex: continue
            stats['causal'] += 1; stats['strict' if ex['strict'] else 'hedged'] += 1
            sid = hashlib.sha256(f'{u}#{i}'.encode()).hexdigest()[:12]
            causal.append({'sid': sid, 'url': u, 'sentence': sent, **ex})
            if u in test_urls:
                d = docs.setdefault(u, {'url': u, 'causes': set(), 'effects': set()})
                d['causes'].add(ex['cause']); d['effects'].add(ex['effect'])
            else:
                a = axioms.setdefault((ex['cause'], ex['effect']),
                                      {'strict': 0, 'hedged': 0, 'urls': set()})
                a['strict' if ex['strict'] else 'hedged'] += 1
                a['urls'].add(u)

    ax_out = [{'axiom_id': f'ax{i:04d}', 'cause': c, 'effect': e,
               'strict': int(v['strict'] >= v['hedged']),
               'strict_votes': v['strict'], 'hedged_votes': v['hedged'],
               'support_urls': sorted(v['urls'])}
              for i, ((c, e), v) in enumerate(sorted(axioms.items()))]
    docs_out = [{'url': u, 'causes': sorted(d['causes']), 'effects': sorted(d['effects'])}
                for u, d in sorted(docs.items())]

    # F3 census: 의심 항
    def suspicious(t):
        toks = t.split()
        return (len(t) < 5 or len(toks) > 4 or all(x in STOP for x in toks)
                or re.fullmatch(r'[a-z]{1,4}', t) is not None)
    sus = [a for a in ax_out if suspicious(a['cause']) or suspicious(a['effect'])]
    (OUT/'causal.jsonl').write_text('\n'.join(json.dumps(r, sort_keys=True) for r in causal) + '\n')
    (OUT/'axioms.jsonl').write_text('\n'.join(json.dumps(a, sort_keys=True) for a in ax_out) + '\n')
    (OUT/'test_docs.jsonl').write_text('\n'.join(json.dumps(d, sort_keys=True) for d in docs_out) + '\n')
    (OUT/'census.txt').write_text(
        f"SUSPICIOUS {len(sus)}/{len(ax_out)}\n" +
        '\n'.join(f"  {a['cause']!r} -> {a['effect']!r}" for a in sus[:10]) + '\n')
    rev = sum(1 for a in ax_out if any((b['cause'], b['effect']) == (a['effect'], a['cause']) for b in ax_out))
    (OUT/'adequacy.txt').write_text('\n'.join([
        f"PAGES {stats['pages']} url_train={len(urls)-len(test_urls)} url_test={len(test_urls)} hash_mismatch={len(bad)}",
        f"SENTENCES {stats['sentences']} causal={stats['causal']} strict={stats['strict']} hedged={stats['hedged']}",
        f"AXIOMS {len(ax_out)} support_gt1={sum(1 for a in ax_out if len(a['support_urls'])>1)} reverse_pairs={rev}",
        f"TEST_DOCS {len(docs_out)} causes={sum(len(d['causes']) for d in docs_out)} effects={sum(len(d['effects']) for d in docs_out)}",
        f"HASH mismatch={len(bad)} list={bad[:3]}",
    ]) + '\n')
    print((OUT/'adequacy.txt').read_text(), end='')
    print((OUT/'census.txt').read_text(), end='')

if __name__ == '__main__':
    main()
