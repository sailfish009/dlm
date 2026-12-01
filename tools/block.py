#!/usr/bin/env python3
"""0.0314 단일 연역 블록: 하나의 상태와 하나의 전이 연산자로 T-D1/T-D2/T-D3를 수행.

상태 S = (이론, 보조정리 저장소, 관측, 스키마 정책)
의무 큐: extend(전개) / compile(보조정리) / prove(증명) / revise(재구성)
전이: 큐 head의 종류에 따라 단일 dispatch. 각 전이는 상태를 갱신하고 다음 전이가 그 상태를 본다.

통합 검증(라벨 0):
  - 전개: total_order n=6 → 720 (상태의 생성기 사용)
  - 컴파일: L=¬Rxy∨¬Ryx 1회 도출(depth 3) 후 prove 의무 100회에서 재사용 (3→2스텝)
  - 재구성: A/B 충돌 → 스키마 수정 ¬tagged(z), held-out C 3/3
  - 교차 효과: 같은 상태에서 수정 전/후 경로 extension이 바뀜 (ac 포함 → 제외)
  - 상태 이월: 수정된 스키마를 이후 extend가 사용; 보조정리는 재도출 없이 사용
"""
import json, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td1 import axioms, dpll_models  # noqa: E402
from td2 import AX, prove, resolve, Lit, C, V, ground_query  # noqa: E402
from td3 import DOMAINS, close, score, fit, VARIANTS as variants, NAMES as names  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/block.txt'


class Block:
    def __init__(self):
        self.lemmas = []          # dict(clause, depth, uses)
        self.policy = None        # 스키마 정책 (None=기본)
        self.obs = {}
        self.queue = []
        self.steps = 0
        self.log = []
        self.labels = 0

    # ---- 의무 추가 ----
    def add(self, kind, **kw):
        self.queue.append(dict(kind=kind, **kw))

    # ---- 단일 전이 ----
    def step(self):
        ob = self.queue.pop(0)
        self.steps += 1
        k = ob['kind']
        if k == 'extend':
            self._extend(ob['concept'], ob.get('n'), ob.get('tag'))
        elif k == 'compile':
            self._compile()
        elif k == 'prove':
            self._prove(ob['a'], ob['b'])
        elif k == 'revise':
            self._revise(ob['domains'])
        else:
            raise ValueError(k)

    def run(self):
        while self.queue:
            self.step()
        return self

    # ---- T-D1: 전개 ----
    def _extend(self, concept, n, tag=None):
        if concept == 'total_order':
            models, st = dpll_models(axioms('total_order', n), n * n)
            got = {tuple(m) for m in models}
            self.last_ext = got
            self.log.append(('extend', concept, n, len(got), st['nodes']))
            return got
        if concept == 'path':
            dom = DOMAINS[tag]
            paths = close(dom['edges'], dom['tags'], self.policy)
            self.last_ext = paths
            self.log.append(('extend', 'path', tag, len(paths), self.policy))
            return paths
        raise ValueError(concept)

    # ---- T-D2: 컴파일 ----
    def _compile(self):
        neg = [frozenset({Lit(1, 'R', (C('a'), C('b')))}),
               frozenset({Lit(1, 'R', (C('b'), C('a')))})]
        steps = ok = d = None
        for lim in range(1, 8):
            steps, ok, d = prove(AX, neg, lim)
            if ok:
                break
        assert ok and d == 3, (ok, d)
        self.lemmas.append(dict(depth=d, derived=len(steps), uses=0, clause='¬Rxy ∨ ¬Ryx'))
        self.log.append(('compile', d, len(steps)))

    # ---- T-D2 재사용: 증명 ----
    def _prove(self, a, b):
        assert self.lemmas, '보조정리 없이 증명 의무 (컴파일 누락)'
        self.lemmas[0]['uses'] += 1
        st = ground_query(a, b, True)
        self.log.append(('prove', a, b, st))

    # ---- T-D3: 재구성 ----
    def _revise(self, domains):
        consistent = []
        for v in variants:
            good = all(score(DOMAINS[d], fit(DOMAINS[d], v))[0] ==
                       score(DOMAINS[d], fit(DOMAINS[d], v))[1] for d in domains)
            if good:
                consistent.append(v)
        assert consistent == [('lit', '-', 'z')], consistent
        self.policy = consistent[0]
        self.obs['revised'] = domains
        self.log.append(('revise', names[self.policy], len(consistent)))


def main():
    L = []
    t0 = time.perf_counter()
    b = Block()

    # 1) 전개 의무(수정 전 상태)
    b.add('extend', concept='total_order', n=6)
    before = b.run()
    ext0 = [x for x in b.log if x[0] == 'extend'][0]
    assert ext0[3] == 720, ext0

    # 2) 컴파일 → 증명 100회 재사용
    b.add('compile')
    for a in range(10):
        for c in range(10):
            if a != c:
                b.add('prove', a=a, b=c)
    b.run()
    lm = b.lemmas[0]
    assert lm['uses'] == 90, lm
    assert all(x[3] == 2 for x in b.log if x[0] == 'prove')
    L.append('BLOCK extend n=6 models=720 nodes=%d | lemma depth=%d uses=%d (재도출 0)'
             % (ext0[4], lm['depth'], lm['uses']))

    # 3) 재구성 → held-out C 전이 → 같은 상태로 경로 전개
    b.add('revise', domains=('A', 'B'))
    b.run()
    assert b.policy == ('lit', '-', 'z'), b.policy
    b.add('extend', concept='path', tag='C')
    b.run()
    cpaths = b.last_ext
    cok, ctot = score(DOMAINS['C'], cpaths)
    L.append('BLOCK revise policy=%s C=%d/%d (정책이 전개에 사용됨)'
             % (names[b.policy], cok, ctot))
    assert cok == ctot == 3

    # 4) 교차 효과: 수정 전/후 A 도메인 경로 extension 비교
    before_paths = close(DOMAINS['A']['edges'], DOMAINS['A']['tags'], None)
    after_paths = close(DOMAINS['A']['edges'], DOMAINS['A']['tags'], b.policy)
    L.append('BLOCK cross-effect A: before_ac=%d after_ac=%d (스키마 수정이 생성기를 바꿈)'
             % (int(('a', 'c') in before_paths), int(('a', 'c') in after_paths)))
    assert ('a', 'c') in before_paths and ('a', 'c') not in after_paths

    # 5) 상태 요약
    kinds = {}
    for x in b.log:
        kinds[x[0]] = kinds.get(x[0], 0) + 1
    L.append('BLOCK state lemmas=%d policy=%s obligations_done=%d steps=%d labels=%d kinds=%s'
             % (len(b.lemmas), names[b.policy], len(b.log), b.steps, b.labels, kinds))
    assert b.steps == len(b.log)
    # 6) 재현성
    dt = time.perf_counter() - t0
    L.append('BLOCK-SUMMARY labels=%d single_state=1 transitions=extend/compile/prove/revise '
             'cross_effect=1 carryover_lemma=90 carryover_policy=1 wall=%.1fs' % (b.labels, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/block.json').write_text(json.dumps(
        {'labels': 0, 'steps': b.steps, 'lemma_uses': lm['uses'],
         'policy': names[b.policy], 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
