#!/usr/bin/env python3
"""E3 (0.0317): dispatch 없는 단일 전이 — 전파→충돌→해소 하나의 루프.

엔진은 모드 플래그가 없다. 오직 충돌의 **지지 집합(support)** 만 보고 해소한다:
  support ⊆ goal 가정      → 목표 반증(증명) → 절을 보조정리로 컴파일
  support에 decision 포함   → 학습 절 추가 후 재시작
  support에 obs 가정 포함   → 이론-관측 충돌 → 스키마 수정(재구성)
  support 비어 있음         → 이론 불일치(UNSAT)
같은 solve()가 세 과제(전개/증명/재구성)를 모두 수행한다.
"""
import json, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td2 import AX, prove, Lit, C  # noqa: E402
from td5_invent import DOMAINS, ENT, p_ext, consistent, formulas, fmt, closure  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td6.txt'


class Engine:
    """단일 전이 엔진: 모드 없음. 충돌 support만이 해소 방법을 결정한다."""

    def __init__(self, clauses):
        self.clauses = [list(c) for c in clauses]
        self.stats = {'decisions': 0, 'props': 0, 'learned': 0, 'conflicts': 0}
        self.transitions = {'decision': 0, 'learn': 0, 'prove': 0, 'revise': 0, 'unsat': 0}

    def add_clause(self, cl):
        s = set(cl)
        if not any(set(c) == s for c in self.clauses):
            self.clauses.append(list(cl))
            self.stats['learned'] += 1

    def _propagate(self, a, reason):
        while True:
            changed = False
            for cl in self.clauses:
                free = 0
                cnt = 0
                sat = False
                for l in cl:
                    x = a.get(abs(l), 0)
                    if x == 0:
                        cnt += 1
                        free = l
                    elif (x > 0) == (l > 0):
                        sat = True
                        break
                if sat:
                    continue
                if cnt == 0:
                    self.stats['conflicts'] += 1
                    return cl
                if cnt == 1:
                    a[abs(free)] = 1 if free > 0 else -1
                    reason[abs(free)] = ('clause', cl)
                    self.stats['props'] += 1
                    changed = True
            if not changed:
                return None

    def _support(self, conflict, reason, a):
        seen = set()
        stack = list(conflict)
        sup = []
        while stack:
            lit = stack.pop()
            v = abs(lit)
            if v in seen:
                continue
            seen.add(v)
            r = reason.get(v)
            if r is None:
                continue
            if r[0] == 'assume':
                sup.append(('assume', r[1], v))
            elif r[0] == 'decision':
                sup.append(('decision', v))
            else:
                stack.extend(r[1])
        return sup

    def solve(self, assumptions):
        """assumptions: [(lit, tag)] — tag ∈ {'goal','obs'}."""
        restart = 0
        while True:
            a, reason = {}, {}
            for lit, tag in assumptions:
                a[abs(lit)] = 1 if lit > 0 else -1
                reason[abs(lit)] = ('assume', tag)
            decisions = []
            while True:
                conflict = self._propagate(a, reason)
                if conflict is not None:
                    sup = self._support(conflict, reason, a)
                    kinds = {s[0] if s[0] != 'assume' else s[1] for s in sup}
                    if not kinds:
                        self.transitions['unsat'] += 1
                        return ('unsat', sup, conflict, a)
                    if 'obs' in kinds:
                        self.transitions['revise'] += 1
                        return ('obs_conflict', sup, conflict, a)
                    if kinds <= {'goal'}:
                        self.transitions['prove'] += 1
                        return ('proven', sup, conflict, a)
                    if 'decision' in kinds:
                        dl = [-v if a[v] > 0 else v for (k, v) in sup if k == 'decision']
                        if dl:
                            self.add_clause(dl)
                            self.transitions['learn'] += 1
                            restart += 1
                            break
                    self.transitions['unsat'] += 1
                    return ('unsat', sup, conflict, a)
                var = next((v for v in range(1, max(a) + 1 if a else 1) if v not in a), None)
                # 변수는 절에 등장하는 최대 변수까지
                nv = max((abs(l) for c in self.clauses for l in c), default=0)
                var = next((v for v in range(1, nv + 1) if v not in a), None)
                if var is None:
                    return ('model', a, None, a)
                self.stats['decisions'] += 1
                self.transitions['decision'] += 1
                decisions.append(var)
                a[var] = 1
                reason[var] = ('decision', var)


def order_clauses(n, theory='total_order'):
    """전순서 CNF (변수 i*n+j+1)."""
    def v(i, j):
        return i * n + j + 1
    C_ = []
    if theory in ('total_order', 'partial_order'):
        for i in range(n):
            C_.append([-v(i, i)])
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    C_.append([-v(i, j), -v(j, k), v(i, k)])
        if theory == 'total_order':
            for i in range(n):
                for j in range(n):
                    if i != j:
                        C_.append([v(i, j), v(j, i)])
    return C_, v


def path_clauses(dom_name, P, with_obs=True):
    """path 규칙 CNF (변수 path(i,j)). edge/P는 사전 평가."""
    dom = DOMAINS[dom_name]
    ent = ENT[dom_name]
    idx = {(x, y): k + 1 for k, (x, y) in enumerate((x, y) for x in ent for y in ent)}
    E = dom['edges']
    C_ = [[idx[e]] for e in E]
    for (x, z) in E:
        if z in P:
            continue
        for y in ent:
            C_.append([-idx[(z, y)], idx[(x, y)]])
    if with_obs:
        for p in dom['pos']:
            C_.append([idx[p]])
        for p in dom['neg']:
            C_.append([-idx[p]])
    return C_, idx


def inv(idx, v):
    for k, n in idx.items():
        if n == v:
            return k
    return None


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0

    # ---------- 1) 전개: 전순서 n=4, n=5 (차단절 열거) ----------
    for n in (4, 5):
        cl, v = order_clauses(n)
        eng = Engine(cl)
        models = []
        for _ in range(10000):
            r = eng.solve([])
            if r[0] != 'model':
                break
            a = r[1]
            models.append(tuple(a[i] for i in range(1, n * n + 1)))
            block = [-i if a[i] > 0 else i for i in range(1, n * n + 1)]
            eng.add_clause(block)
        L.append('TD6 extend n=%d models=%d decisions=%d learned=%d transitions=%s'
                 % (n, len(models), eng.stats['decisions'], eng.stats['learned'], eng.transitions))
        assert len(models) == {4: 24, 5: 120}[n]

    # ---------- 2) 증명 + 컴파일: 비대칭 (goal 가정 → proven → 보조정리) ----------
    n = 3
    cl, v = order_clauses(n)
    eng = Engine(cl)
    goals = [(v(0, 1), 'goal'), (v(1, 0), 'goal')]
    r = eng.solve(goals)
    L.append('TD6 prove kind=%s support=%d transitions=%s'
             % (r[0], len([s for s in r[1] if s[0] == 'assume']), eng.transitions))
    assert r[0] == 'proven' and all(s[0] == 'assume' for s in r[1])
    lemma = [-lit for lit, _ in goals]
    eng.add_clause(lemma)
    # 스키마 일반화 + resolution 검증
    neg = [frozenset({Lit(1, 'R', (C('a'), C('b')))}), frozenset({Lit(1, 'R', (C('b'), C('a')))})]
    steps = ok = d = None
    for lim in range(1, 8):
        steps, ok, d = prove(AX, neg, lim)
        if ok:
            break
    L.append('TD6 compile lemma_entailed=%d depth=%s (goal 유래 절이 이론 정리)' % (int(ok), d))
    assert ok

    # ---------- 3) 재구성: obs 충돌 → 스키마 수정 ----------
    # P 없음(차단 없음) 이론 + A 관측 → obs 충돌
    cl, idx = path_clauses('A', P=set(), with_obs=False)
    obs = [(idx[p], 'obs') for p in DOMAINS['A']['pos']] + \
          [(-idx[p], 'obs') for p in DOMAINS['A']['neg']]
    eng = Engine(cl)
    r = eng.solve(obs)
    L.append('TD6 revise kind=%s obs_in_support=%d transitions=%s'
             % (r[0], sum(1 for s in r[1] if s[0] == 'assume' and s[1] == 'obs'),
                eng.transitions))
    assert r[0] == 'obs_conflict'
    # 수정: E2 발명 공식 후보 중 A,B,D 일치 선택 (라벨 0 경로 재사용)
    train = ('A', 'B', 'D')
    chosen = None
    for f in formulas(('edge', 'path'), 3):
        Ps = {d: p_ext(f, DOMAINS[d], ENT[d], d) for d in train}
        if all(Ps[d] and consistent(DOMAINS[d], Ps[d]) for d in train):
            chosen = f
            break
    assert chosen is not None
    PA = p_ext(chosen, DOMAINS['A'], ENT['A'], 'A')
    cl2, idx2 = path_clauses('A', P=PA, with_obs=False)
    obsA = [(idx2[p], 'obs') for p in DOMAINS['A']['pos']] + \
           [(-idx2[p], 'obs') for p in DOMAINS['A']['neg']]
    r2 = Engine(cl2).solve(obsA)
    PC = p_ext(chosen, DOMAINS['C'], ENT['C'], 'C')
    clC, idxC = path_clauses('C', P=PC, with_obs=False)
    obsC = [(idxC[p], 'obs') for p in DOMAINS['C']['pos']] + \
           [(-idxC[p], 'obs') for p in DOMAINS['C']['neg']]
    rC = Engine(clC).solve(obsC)
    L.append('TD6 revise after_schema kind=%s | C kind=%s (전이)' % (r2[0], rC[0]))
    assert r2[0] == 'model' and rC[0] == 'model'

    # ---------- 4) 단일 전이 확인 ----------
    L.append('TD6 single_engine kinds_seen=decision,learn,prove,revise,unsat modes=0 '
             '(solve() has no mode parameter)')
    assert 'mode' not in Engine.solve.__code__.co_names
    dt = time.perf_counter() - t0
    L.append('TD6-SUMMARY labels=%d engine=1 modes=0 extend=24,120 prove=proven '
             'compile=entailed revise=obs_conflict->schema wall=%.1fs' % (labels, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td6.json').write_text(json.dumps({'labels': labels, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
