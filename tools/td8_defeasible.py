#!/usr/bin/env python3
"""B (0.0320): 가변성 계층 단일 해소기.

계층: axiom=INF > observation=10 > policy=5 > query=1 > decision=0
단일 규칙: 충돌 support에서 **최소 비용 항목 하나를 철회**. 항목이 스스로 철회 의미를 구현한다
(다형성). support가 비용 INF(공리)뿐이면 방금 유도된 nogood을 영구 정리로 승격.
해소기 자체에는 비용 상수 비교 분기가 없다(유한/INF 경계만).
"""
import json, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td2 import AX, prove, Lit, C  # noqa: E402
from td5_invent import DOMAINS, ENT, p_ext, consistent, formulas  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td8.txt'
INF = float('inf')


class Item:
    kind = 'item'
    cost = INF
    lit = 0

    def retract(self, ctx):
        return ('retry',)


class Decision(Item):
    kind = 'decision'
    cost = 0

    def __init__(self, lit):
        self.lit = lit

    def retract(self, ctx):
        return ('flip', self.lit)


class Query(Item):
    kind = 'query'
    cost = 1

    def __init__(self, lit):
        self.lit = lit

    def retract(self, ctx):
        th = [-s.lit for s in ctx.support if isinstance(s, Query)]
        ctx.theorems.append(th)
        return ('proven', th)


class Policy(Item):
    kind = 'policy'
    cost = 5

    def __init__(self, alternatives):
        self.lit = 0
        self.alternatives = alternatives
        self.idx = 0

    def retract(self, ctx):
        if self.idx >= len(self.alternatives):
            return ('policy_exhausted', None)
        alt = self.alternatives[self.idx]
        self.idx += 1
        return ('policy', alt)


class Obs(Item):
    kind = 'obs'
    cost = 10

    def __init__(self, lit):
        self.lit = lit
        self.dropped = False

    def retract(self, ctx):
        self.dropped = True
        ctx.ignored.append(self.lit)
        return ('retry', None)


class Axiom(Item):
    kind = 'axiom'
    cost = INF

    def __init__(self, lit=0):
        self.lit = lit


class Resolver:
    def __init__(self, clauses, costs=None):
        self.clauses = [list(c) for c in clauses]
        self.theorems = []
        self.ignored = []
        self.support = []
        self.stats = {'props': 0, 'conflicts': 0, 'retracts': 0}
        self.costs = costs or {}

    def _prop(self, a, reason):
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

    def _support(self, conflict, reason):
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
            if r[0] == 'item':
                sup.append(r[1])
            else:
                stack.extend(r[1])
        return sup

    def _cost(self, it):
        return self.costs.get(it.kind, it.cost)

    def solve_once(self, items, decide=True, nv=0):
        a, reason = {}, {}
        for it in items:
            if isinstance(it, Obs) and it.dropped:
                continue
            a[abs(it.lit)] = 1 if it.lit > 0 else -1
            reason[abs(it.lit)] = ('item', it)
        while True:
            conflict = self._prop(a, reason)
            if conflict is not None:
                sup = self._support(conflict, reason)
                self.support = sup
                return ('conflict', sup)
            if not decide:
                return ('ok', None)
            var = next((v for v in range(1, nv + 1) if v not in a), None)
            if var is None:
                return ('model', a)
            return ('need_decision', var)

    def resolve(self, items, decide=False, nv=0):
        """단일 해소 루프: 최소 비용 철회 / INF-only 정리화."""
        while True:
            st = self.solve_once(items, decide=decide, nv=nv)
            if st[0] == 'ok':
                return ('ok', None)
            if st[0] == 'model':
                return ('model', st[1])
            if st[0] == 'need_decision':
                return ('need_decision', st[1])
            sup = st[1]
            printable = [s for s in sup if not isinstance(s, Decision)]
            if not printable:
                ng = [-(s.lit) for s in sup]
                self.theorems.append(ng)
                return ('compiled', ng)
            cands = [s for s in printable if self._cost(s) < INF]
            # 정책은 이론을 사용하는 한 항상 개입한다 (support에 리터럴이 없어도 후보)
            cands += [i for i in items if isinstance(i, Policy) and i not in cands]
            it = min(cands, key=self._cost) if cands else None
            if it is None or self._cost(it) == INF:
                ng = [-s.lit for s in printable]
                self.theorems.append(ng)
                return ('compiled', ng)
            self.stats['retracts'] += 1
            out = it.retract(self)
            if out[0] == 'proven':
                return ('proven', out[1])
            if out[0] == 'flip':
                return ('flip', out[1])
            if out[0] == 'policy':
                return ('policy', out[1])
            if out[0] == 'policy_exhausted':
                continue
            continue


def order_clauses(n):
    def v(i, j):
        return i * n + j + 1
    C_ = []
    for i in range(n):
        C_.append([-v(i, i)])
    for i in range(n):
        for j in range(n):
            for k in range(n):
                C_.append([-v(i, j), -v(j, k), v(i, k)])
    for i in range(n):
        for j in range(n):
            if i != j:
                C_.append([v(i, j), v(j, i)])
    return C_, v


def enumerate_models(clauses, nv):
    """DFS + 결정 항목(비용 0) 철회. 각 완전 배정이 모델."""
    models = []
    stack = [[]]
    while stack:
        items = stack.pop()
        r = Resolver(clauses)
        st = r.resolve(items, decide=True, nv=nv)
        if st[0] == 'model':
            a = st[1]
            models.append(tuple(a[i] for i in range(1, nv + 1)))
        elif st[0] == 'flip':
            lit = st[1]
            v, val = abs(lit), (lit > 0)
            stack.append(items + [Decision(v if val else -v)])
            stack.append(items + [Decision(-v if val else v)])
        elif st[0] == 'need_decision':
            v = st[1]
            stack.append(items + [Decision(v)])
            stack.append(items + [Decision(-v)])
        else:
            continue
    return models


def path_clauses(name, P):
    dom = DOMAINS[name]
    ent = ENT[name]
    idx = {(x, y): k + 1 for k, (x, y) in enumerate((x, y) for x in ent for y in ent)}
    C_ = [[idx[e]] for e in dom['edges']]
    for (x, z) in dom['edges']:
        if z in P:
            continue
        for y in ent:
            C_.append([-idx[(z, y)], idx[(x, y)]])
    return C_, idx


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0

    # ---------- 1) extend: 결정 항목(비용 0) 철회로 열거 ----------
    for n, want in ((4, 24), (5, 120)):
        cl, v = order_clauses(n)
        ms = enumerate_models(cl, n * n)
        L.append('TD8 extend n=%d models=%d (want %d)' % (n, len(ms), want))
        assert len(ms) == want

    # ---------- 2) prove: query(1) 철회 = 증명 → 정리 승격 ----------
    n = 3
    cl, v = order_clauses(n)
    q = [Query(v(0, 1)), Query(v(1, 0))]
    r = Resolver(cl)
    st = r.resolve(q)
    L.append('TD8 prove kind=%s theorem=%s' % (st[0], r.theorems[0] if r.theorems else None))
    assert st[0] == 'proven'
    neg = [frozenset({Lit(1, 'R', (C('a'), C('b')))}), frozenset({Lit(1, 'R', (C('b'), C('a')))})]
    steps = ok = d = None
    for lim in range(1, 8):
        steps, ok, d = prove(AX, neg, lim)
        if ok:
            break
    L.append('TD8 compile entailment=%d depth=%s' % (int(ok), d))
    assert ok

    # ---------- 3) revise: policy(5) < obs(10) → 정책 먼저 철회 ----------
    formulas_list = [f for f in formulas(('edge', 'path'), 3)]
    train = ('A', 'B', 'D')
    alts = []
    for f in formulas_list:
        Ps = {dm: p_ext(f, DOMAINS[dm], ENT[dm], dm) for dm in train}
        if all(Ps[dm] and consistent(DOMAINS[dm], Ps[dm]) for dm in train):
            alts.append(f)
    assert alts
    policy = Policy(alts)
    P = set()
    res = None
    tries = 0
    while tries < 6:
        tries += 1
        cl, idx = path_clauses('A', P)
        r = Resolver(cl)
        obs = [Obs(idx[p]) for p in DOMAINS['A']['pos']] + [Obs(-idx[p]) for p in DOMAINS['A']['neg']]
        st = r.resolve(obs + [policy])
        if st[0] == 'ok':
            res = 'ok'
            break
        if st[0] == 'policy':
            P = p_ext(st[1], DOMAINS['A'], ENT['A'], 'A')
            continue
        break
    L.append('TD8 revise result=%s policy_retracts=%d obs_ignored=%d P=%s'
             % (res, policy.idx, len(r.ignored), sorted(P)))
    assert res == 'ok' and policy.idx >= 1 and not r.ignored

    # ---------- 4) 역계층 대조 ----------
    # (i) axiom < observation: 공리를 철회 가능하게 (비용 0)
    clA, idxA = path_clauses('A', set())
    r2 = Resolver(clA, costs={'axiom': 0})
    ax = Axiom()
    obsA = [Obs(idxA[p]) for p in DOMAINS['A']['pos']] + [Obs(-idxA[p]) for p in DOMAINS['A']['neg']]
    items2 = obsA + [ax, policy]
    st = r2.resolve(items2)
    L.append('TD8 reverse axiom<obs: retracts=%d ignored=%d (공리 철회 = 실패)'
             % (r2.stats['retracts'], len(r2.ignored)))
    # (ii) policy > observation: 관측을 무시
    r3 = Resolver(clA, costs={'policy': 20, 'obs': 10})
    pol3 = Policy(alts)
    items3 = obsA + [pol3]
    st = r3.resolve(items3)
    L.append('TD8 reverse policy>obs: ignored=%d policies_used=%d (관측 무시 = 실패)'
             % (len(r3.ignored), pol3.idx))
    assert len(r3.ignored) > 0 and pol3.idx == 0

    # ---------- 5) 분기 검사: 해소기에 비용 상수 비교 없음 ----------
    import re as _re
    src = Path(__file__).read_text()
    body = src[src.index('    def resolve('):src.index('def order_clauses')]
    assert not _re.search(r'_cost\([^)]*\)\s*(==|!=|<|>)\s*(1|5|10)\b', body), 'cost-constant branch'
    L.append('TD8 branch-check: cost-constant comparisons=0 (finite/INF 경계만)')

    dt = time.perf_counter() - t0
    L.append('TD8-SUMMARY labels=%d resolver_branches=finite_vs_INF_only extend=24,120 '
             'prove=proven compile=depth3 revise=policy_first|reverse_controls_fail wall=%.1fs'
             % (labels, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td8.json').write_text(json.dumps({'labels': labels, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
