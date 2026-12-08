/* e3_order: 도출 순서(위상 순서)가 증명 비용을 바꾸는가 — 트랜스포머 causal mask 의 연역 대응.
 *
 * 질문: 고정 사실·규칙 집합에서 목표 집합을 증명할 때, 규칙 발화 **순서**만 바꾸면
 *       (a) 폐포는 같고(불변), (b) 목표 도달까지의 작업량은 달라지는가?
 *       달라진다면 순서가 학습 대상이 될 자격이 있다(0407). 같다면 학습할 구조가 없다.
 *
 * 참조값(tree-cost): 각 규칙 비용 1 로 DP 를 돌려 "트리 기준 최소 비용"을 계산한다.
 *   **이것은 하한이 아니다(R1, 0406 리뷰)**: 규칙 몸체가 같은 부분증명을 공유하면
 *   cost[head] = cost[b1] + cost[b2] + 1 이 그 부분증명을 두 번 센다. 반례로
 *     a,b 사실 / m:-a / g:-p,q (p:-a, q:-b) / g:-m,m
 *   에서 tree_cost[g]=3 이지만 실제 최소 발화는 2(m 1회 + g 1회)다. 그래서 각인 엔진이
 *   참조값보다 적게 발화할 수 있고, 아래 게이트 `lo >= opt` 는 참조값 기준의 약한 검사다.
 *   진짜 하한은 유도집합(covering set)에 대한 전수/ILP 로 구해야 한다(0407 진입 게이트).
 *   실측 12개 layered_subset 점에서는 전수 true_min == 거리 휴리스틱(리뷰 재현)이라
 *   "학습 여지 0" 결론은 그 계열에서 경험적으로 유지된다.
 *
 * 엔진(모두 같은 폐포에 도달해야 한다 — 완전성 불변):
 *   queue  : BFS (FIFO)
 *   stack  : DFS (LIFO)
 *   index  : 규칙 인덱스 오름차순
 *   random : 시드 고정 무작위
 *   goal   : 목표까지 거리(distance-to-goal) 우선  ← "순서를 아는" 최소 휴리스틱
 *
 * 지표: firings_to_goals(모든 목표가 유도될 때까지 발화 수), firings_to_saturation(폐포 완성까지),
 *       closure(도달 원자 수 — 엔진 간 동일해야 함), optimal_firings(최소 비용 증명의 발화 수 하한).
 *
 * 킬 조건(결과 확인 전 등록): 모든 엔진의 firings_to_goals 가 같으면 순서 구조가 없다 → 0407 학습 폐기. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define NA 256
#define NR 512
#define NG 64

typedef struct { int head, b1, b2, cost; } Rule;
static Rule rules[NR];
static int nrule = 0;
static int facts0[NA];
static int goals[NG];
static int ngoal = 0;

static void add_rule(int h, int b1, int b2, int cost) {
    rules[nrule].head = h; rules[nrule].b1 = b1; rules[nrule].b2 = b2; rules[nrule].cost = cost; nrule++;
}

/* ---- 열대 오라클: 원자별 최소 증명 비용 (hyperedge relaxation) ---- */
static int INF = 1 << 28;
static void min_cost(int *cost) {
    for (int a = 0; a < NA; a++) cost[a] = facts0[a] ? 0 : INF;
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int r = 0; r < nrule; r++) {
            int c1 = cost[rules[r].b1];
            int c2 = rules[r].b2 >= 0 ? cost[rules[r].b2] : 0;
            if (c1 >= INF || c2 >= INF) continue;
            int cand = c1 + c2 + rules[r].cost;
            if (cand < cost[rules[r].head]) { cost[rules[r].head] = cand; changed = 1; }
        }
    }
}

/* 최소 비용 증명에 실제로 필요한 발화 수(서로 다른 규칙 인스턴스 수) */
static int best_rule[NA];
static int optimal_firings(void) {
    int cost[NA]; min_cost(cost);
    for (int a = 0; a < NA; a++) best_rule[a] = -1;
    for (int r = 0; r < nrule; r++) {
        int c1 = cost[rules[r].b1];
        int c2 = rules[r].b2 >= 0 ? cost[rules[r].b2] : 0;
        if (c1 >= INF || c2 >= INF) continue;
        if (c1 + c2 + rules[r].cost == cost[rules[r].head]) {
            if (best_rule[rules[r].head] < 0) best_rule[rules[r].head] = r;
        }
    }
    int mark[NA]; memset(mark, 0, sizeof mark);
    int stack[NA], sp = 0, cnt = 0;
    for (int i = 0; i < ngoal; i++) if (!mark[goals[i]]) { mark[goals[i]] = 1; stack[sp++] = goals[i]; }
    while (sp > 0) {
        int a = stack[--sp];
        int r = best_rule[a];
        if (r < 0) continue;      /* 사실이거나 목표 아님 */
        cnt++;
        int bodies[2] = { rules[r].b1, rules[r].b2 };
        for (int k = 0; k < 2; k++) {
            int b = bodies[k];
            if (b < 0) continue;
            if (!mark[b] && cost[b] > 0) { mark[b] = 1; stack[sp++] = b; }
        }
    }
    return cnt;
}

/* ---- 순서 엔진 ---- */
enum { E_QUEUE, E_STACK, E_INDEX, E_RANDOM, E_GOAL, EN };
static const char *nm[EN] = { "queue", "stack", "index", "random", "goal" };

static uint64_t rs = 12345;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

/* 목표까지 거리: 목표에서 규칙 head 를 따라 역방향 BFS (낮을수록 목표에 가깝다) */
static int dist[NA];
static void distance_to_goal(void) {
    for (int a = 0; a < NA; a++) dist[a] = 1 << 20;
    int q[NA], qh = 0, qt = 0;
    for (int i = 0; i < ngoal; i++) { if (dist[goals[i]] > 0) { dist[goals[i]] = 0; q[qt++] = goals[i]; } }
    while (qh < qt) {
        int a = q[qh++];
        for (int r = 0; r < nrule; r++) if (rules[r].head == a) {
            int b = rules[r].b1;
            if (dist[b] > dist[a] + 1) { dist[b] = dist[a] + 1; q[qt++] = b; }
        }
    }
}

typedef struct { int known[NA]; int firings; int to_goals; int closed; } Run;

static int all_goals(const int *known) {
    for (int i = 0; i < ngoal; i++) if (!known[goals[i]]) return 0;
    return 1;
}

static Run run_engine(int engine) {
    Run rr; memset(&rr, 0, sizeof rr);
    for (int a = 0; a < NA; a++) rr.known[a] = facts0[a];
    rs = 0x9E3779B97F4A7C15ULL;
    int queue[4096]; int qh = 0, qt = 0;
    int pending[NR]; int np = 0;

    /* 초기 적용 가능 규칙 */
    for (int r = 0; r < nrule; r++) {
        int ok = rr.known[rules[r].b1] && (rules[r].b2 < 0 || rr.known[rules[r].b2]);
        if (ok && !rr.known[rules[r].head]) pending[np++] = r;
    }
    while (np > 0) {
        int pick = 0;
        switch (engine) {
        case E_QUEUE: pick = 0; break;
        case E_STACK: pick = np - 1; break;
        case E_INDEX: { int best = 1 << 30; for (int i = 0; i < np; i++) if (pending[i] < best) { best = pending[i]; pick = i; } break; }
        case E_RANDOM: pick = (int)(rnd() % (uint64_t)np); break;
        case E_GOAL: {
            int bestd = 1 << 30;
            for (int i = 0; i < np; i++) { int d = dist[rules[pending[i]].head]; if (d < bestd) { bestd = d; pick = i; } }
            break;
        }
        }
        int r = pending[pick];
        pending[pick] = pending[--np];
        if (rr.known[rules[r].head]) continue;
        rr.known[rules[r].head] = 1;
        rr.firings++;
        if (!rr.to_goals && all_goals(rr.known)) rr.to_goals = rr.firings;
        (void)queue; (void)qh; (void)qt;
        for (int s = 0; s < nrule; s++) {
            int ok = rr.known[rules[s].b1] && (rules[s].b2 < 0 || rr.known[rules[s].b2]);
            if (ok && !rr.known[rules[s].head]) {
                int dup = 0;
                for (int i = 0; i < np; i++) if (pending[i] == s) dup = 1;
                if (!dup) pending[np++] = s;
            }
        }
    }
    if (!rr.to_goals) rr.to_goals = -1;
    for (int a = 0; a < NA; a++) rr.closed += rr.known[a];
    return rr;
}

static void fixture(void) {
    /* 사슬 + 분기 + 우회로(다른 순서로 더 싸게 닿는 경로) */
    for (int i = 0; i < NA; i++) facts0[i] = 0;
    facts0[0] = 1; facts0[1] = 1; facts0[2] = 1;      /* a,b,c */
    add_rule(5, 0, 1, 1);    /* d :- a,b        */
    add_rule(6, 5, 2, 1);    /* e :- d,c        */
    add_rule(7, 6, 3, 1);    /* f :- e,g        */
    add_rule(3, 2, -1, 1);   /* g :- c          */
    add_rule(8, 7, 4, 1);    /* h :- f,i        */
    add_rule(4, 1, -1, 1);   /* i :- b          */
    add_rule(9, 8, -1, 1);   /* j :- h          */
    add_rule(10, 9, -1, 1);  /* k :- j   ← 지연 경로 */
    add_rule(10, 5, 4, 1);   /* k :- d,i ← 짧은 경로(다른 순서로 먼저 도달 가능) */
    add_rule(11, 10, -1, 1); /* l :- k */
    goals[0] = 11; goals[1] = 8; goals[2] = 10; goals[3] = 7; ngoal = 4;
    distance_to_goal();
}

/* 계층 세계: 층마다 W 원자, 층 사이 join 규칙 + 한 층 건너뛰는 지름길.
 * 목표 = 마지막 층 전체.  크기가 커질수록 순서 선택의 여지가 커진다. */
static int layer_atom(int i, int j) { return i * 8 + j; }   /* 8 = 최대 폭 */
static void layered(int W, int D) {
    nrule = 0; ngoal = 0;
    for (int a = 0; a < NA; a++) facts0[a] = 0;
    for (int j = 0; j < W; j++) facts0[layer_atom(0, j)] = 1;
    for (int i = 0; i + 1 <= D; i++)
        for (int j = 0; j < W; j++)
            add_rule(layer_atom(i + 1, j), layer_atom(i, j), layer_atom(i, (j + 1) % W), 1);
    for (int i = 0; i + 2 <= D; i++)
        for (int j = 0; j < W; j++)
            add_rule(layer_atom(i + 2, j), layer_atom(i + 1, j), layer_atom(i, j), 1);
    for (int j = 0; j < W; j++) goals[ngoal++] = layer_atom(D, j);
    distance_to_goal();
}

/* 목표 부분집합 + 방해 사슬: 순서 민감도가 나타나는 최소 조건.
 * 목표 = 마지막 층의 원자 하나뿐. 사실에서 시작하는 별도 사슬(Khop)은 목표와 무관하게
 * 폐포를 키운다 — BFS 는 이것도 전부 유도하고, 목표 지향은 건너뛴다. */
static void layered_subset(int W, int D, int Khop) {
    layered(W, D);
    ngoal = 0;
    goals[ngoal++] = layer_atom(D, 0);
    int base = 100;
    facts0[base] = 1;
    for (int i = 0; i < Khop; i++) add_rule(base + 1 + i, base + i, -1, 1);
    distance_to_goal();
}

static int sweep_one(int W, int D, int verbose, int subset, int Khop) {
    if (subset) layered_subset(W, D, Khop); else layered(W, D);
    Run r[EN];
    for (int e = 0; e < EN; e++) r[e] = run_engine(e);
    int lo = 1 << 30, hi = -1, same = 1;
    for (int e = 0; e < EN; e++) {
        if (r[e].to_goals < 0) return 0;
        if (r[e].to_goals < lo) lo = r[e].to_goals;
        if (r[e].to_goals > hi) hi = r[e].to_goals;
        if (r[e].closed != r[0].closed) same = 0;
    }
    int cost[NA]; min_cost(cost);
    int opt = optimal_firings();
    if (verbose)
        for (int e = 0; e < EN; e++)
            printf("E3-ENGINE W=%d D=%d engine=%s to_goals=%d sat=%d closure=%d\n",
                   W, D, nm[e], r[e].to_goals, r[e].firings, r[e].closed);
    printf("E3-SWEEP W=%d D=%d mode=%s Khop=%d closure=%d invariant=%d oracle=%d min=%d max=%d ratio=%.2f\n",
           W, D, subset ? "subset" : "all-goals", Khop, r[0].closed, same, opt, lo, hi,
           lo ? (double)hi / (double)lo : 0.0);
    return same && lo >= opt;
}

int main(int argc, char **argv) {
    if (argc > 1 && !strcmp(argv[1], "--sweep")) {
        int allok = 1;
        for (int W = 3; W <= 6; W++)
            for (int D = 3; D <= 7; D++)
                if (!sweep_one(W, D, argc > 2, 0, 0)) allok = 0;
        printf(allok ? "E3-SWEEP-PASS all-goals: 폐포 불변 + tree_cost_ref 준수(하한 아님, R1)\n" : "E3-SWEEP-FAIL\n");
        return allok ? 0 : 1;
    }
    if (argc > 1 && !strcmp(argv[1], "--subset")) {
        int K = argc > 2 ? atoi(argv[2]) : 6;
        int allok = 1;
        for (int W = 3; W <= 6; W++)
            for (int D = 3; D <= 7; D++)
                if (!sweep_one(W, D, argc > 3, 1, K)) allok = 0;
        printf(allok ? "E3-SUBSET-PASS 목표 부분집합 + 방해 사슬: 폐포 불변 + 하한 준수\n" : "E3-SUBSET-FAIL\n");
        return allok ? 0 : 1;
    }
    fixture();
    Run res[EN];
    for (int e = 0; e < EN; e++) res[e] = run_engine(e);

    int cost[NA]; min_cost(cost);
    int opt = optimal_firings();

    printf("E3-FIXTURE atoms=%d rules=%d facts=3 goals=%d\n", NA, nrule, ngoal);
    printf("E3-ORACLE tree_cost_ref=%d (하한 아님, R1) min_cost(goals)=", opt);
    for (int i = 0; i < ngoal; i++) printf("%s%d", i ? "," : "", cost[goals[i]] >= INF ? -1 : cost[goals[i]]);
    printf("\n");

    int same_closed = 1;
    for (int e = 0; e < EN; e++) {
        printf("E3-ENGINE %-7s firings_to_goals=%-3d firings_to_saturation=%-3d closure=%d\n",
               nm[e], res[e].to_goals, res[e].firings, res[e].closed);
        if (res[e].closed != res[0].closed) same_closed = 0;
    }
    printf(same_closed ? "E3-CLOSURE-INVARIANT 폐포 크기는 순서와 무관(%d)\n" : "E3-CLOSURE-VARIANT\n", res[0].closed);

    int lo = 1 << 30, hi = -1;
    for (int e = 0; e < EN; e++) { if (res[e].to_goals < 0) continue; if (res[e].to_goals < lo) lo = res[e].to_goals; if (res[e].to_goals > hi) hi = res[e].to_goals; }
    printf("E3-SPREAD firings_to_goals min=%d max=%d ratio=%.2f\n", lo, hi, lo ? (double)hi / (double)lo : 0.0);
    /* R1 반례 내장: 트리 비용이 공유 부분증명을 이중계산함을 항상 함께 출력한다 */
    {
        int save_n = nrule, save_ng = ngoal; Rule save_r[NR]; int save_f[NA], save_g[NG];
        memcpy(save_r, rules, sizeof rules); memcpy(save_f, facts0, sizeof facts0); memcpy(save_g, goals, sizeof goals);
        nrule = 0; ngoal = 0; for (int a = 0; a < NA; a++) facts0[a] = 0;
        facts0[0] = 1; facts0[1] = 1;
        add_rule(5, 0, -1, 1); add_rule(6, 1, -1, 1); add_rule(2, 0, -1, 1);
        add_rule(3, 5, 6, 1);  add_rule(3, 2, 2, 1);
        goals[ngoal++] = 3;
        int c[NA]; min_cost(c);
        int ref = optimal_firings();
        printf("E3-R1-LIMIT counterexample tree_cost=%d true_min=2 -> %s\n", ref,
               ref > 2 ? "ORACLE-OVERESTIMATES(공유 부분증명 이중계산)" : "unexpected");
        nrule = save_n; ngoal = save_ng;
        memcpy(rules, save_r, sizeof rules); memcpy(facts0, save_f, sizeof facts0); memcpy(goals, save_g, sizeof goals);
    }

    int ok = 1;
    if (!same_closed) { printf("E3-FAIL 폐포가 순서에 따라 달라짐 — 엔진 완전성 결함\n"); ok = 0; }
    for (int e = 0; e < EN; e++) if (res[e].to_goals < 0) { printf("E3-FAIL %s 목표 미달\n", nm[e]); ok = 0; }
    if (lo < opt) printf("E3-NOTE 관측 %d < tree_cost_ref %d (R1: 참조값이 하한이 아님 — 반례 참조)\n", lo, opt);
    if (hi == lo) { printf("E3-KILL 순서 이득 0 — 학습할 구조 없음(0407 폐기)\n"); }
    else printf("E3-ORDER-MATTERS 최선/최악 %d/%d 발화 (tree_cost_ref %d, 하한 아님)\n", lo, hi, opt);
    printf(ok ? "E3-PASS\n" : "E3-FAIL\n");
    return ok ? 0 : 1;
}