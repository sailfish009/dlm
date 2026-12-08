/* e4_covering — 비용 모델 v2: 가중 유도집합(covering set) 최소비용 오라클 + 교차검증.
 *
 * 0406 E3 의 참조값은 트리 비용 DP 였다(R1): 몸체가 같은 부분증명을 공유하면 그 비용을 두 번 센다.
 * 여기서는 v2 를 이렇게 정의한다.
 *
 *   costmodel=v2-covering
 *   유도집합 S = 서로 다른 규칙 인스턴스의 집합, 각 인스턴스는 1회만 센다.
 *   cost(S)     = Σ_{r∈S} cost(r)
 *   exact_min   = 목표 집합을 덮는 S 중 최소 cost (동률이면 fires 최소)
 *
 * 오라클 구현 두 가지(서로 독립):
 *   (A) bitset Dijkstra: 목표에서 역방향 relevant cone 으로 원자를 축소하고, 상태 = 유도된 원자 집합,
 *       간선 = 규칙 1발화(가중치 rule.cost). 목표가 상태에 포함되면 종료.
 *       cone 축소의 정확성: cone 밖 원자는 목표 유도에 참여할 수 없으므로 최소 유도집합에서 제외된다.
 *       (순방향 엔진 팔은 방해 사슬을 그대로 유지한다 — 축소는 오라클에만 적용.)
 *   (B) 전수 열거: 규칙 부분집합 S 를 모두 돌며 facts ∪ closure_S ⊇ goals 인 S 의 최소 비용.
 *       규칙 수 ≤ 12 에서만 사용(2^12 = 4096).
 *
 * 두 구현이 모든 점에서 일치해야 오라클로 인정한다(K1).
 * exact 등급 기준: relevant_atoms ≤ 18 (bitset 상태 2^18 = 262144 이내). 초과는 scaled-probe 로 표기하며
 * 이 파일은 그 경우 exact 라고 출력하지 않는다(K6).
 *
 * 사용:
 *   ./cover              : 내장 픽스처 6종(반례 + 2x2 격자) 오라클 교차검증
 *   ./cover --cmp        : v1-tree DP 와 v2 를 병기(0406 표 정정용)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define MAXA 64
#define MAXR 128
#define MAXG 8
#define BIG 1000000000

typedef struct { int head, b1, b2, cost; } Rule;

typedef struct {
    int na, nr, ng;
    uint64_t facts;          /* 초기 사실 마스크 */
    uint64_t goals;          /* 목표 마스크 */
    Rule r[MAXR];
    const char *name;
    uint64_t opt_mask;       /* 오라클 최소 유도집합(전수). exact 팔 전용 */
} Fx;

/* ---------------- 오라클 (B): 전수 열거 ---------------- */
static uint64_t closure_of(const Fx *f, uint64_t known, uint64_t ruleset) {
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int i = 0; i < f->nr; i++) {
            if (!(ruleset >> i & 1ULL)) continue;
            const Rule *r = &f->r[i];
            if (!(known >> r->b1 & 1ULL)) continue;
            if (r->b2 >= 0 && !(known >> r->b2 & 1ULL)) continue;
            if (!(known >> r->head & 1ULL)) { known |= 1ULL << r->head; changed = 1; }
        }
    }
    return known;
}

static int exhaustive(const Fx *f, int *min_cost, int *min_fires) {
    if (f->nr > 20) return 0;                    /* 전수 불가 */
    int best_c = BIG, best_f = BIG;
    uint64_t limit = 1ULL << f->nr;
    for (uint64_t S = 0; S < limit; S++) {
        int c = 0, n = 0;
        for (int i = 0; i < f->nr; i++) if (S >> i & 1ULL) { c += f->r[i].cost; n++; }
        if (c > best_c) continue;
        uint64_t k = closure_of(f, f->facts, S);
        if ((k & f->goals) == f->goals) {
            if (c < best_c || (c == best_c && n < best_f)) { best_c = c; best_f = n; }
        }
    }
    if (best_c >= BIG) return 0;
    *min_cost = best_c; *min_fires = best_f;
    return 1;
}

/* ---------------- 오라클 (A): relevant cone + bitset Dijkstra ----------------
 * cone 안의 원자만 남기고 재색인한 뒤 상태 공간을 2^{|cone|} 로 만든다. */
static int cmp_idx[MAXA];      /* 원자 -> 압축 인덱스 (-1 = cone 밖) */
static int n_cone;

static void build_cone(const Fx *f) {
    uint64_t rel = f->goals;
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int i = 0; i < f->nr; i++) {
            const Rule *r = &f->r[i];
            if (!(rel >> r->head & 1ULL)) continue;
            if (!(rel >> r->b1 & 1ULL)) { rel |= 1ULL << r->b1; changed = 1; }
            if (r->b2 >= 0 && !(rel >> r->b2 & 1ULL)) { rel |= 1ULL << r->b2; changed = 1; }
        }
    }
    n_cone = 0;
    for (int a = 0; a < MAXA; a++) cmp_idx[a] = -1;
    for (int a = 0; a < MAXA; a++) if (rel >> a & 1ULL) cmp_idx[a] = n_cone++;
}

/* 압축 상태에 대한 Dijkstra. weight_mode 0 = rule.cost, 1 = 1(발화 수) */
typedef struct { int cost; uint64_t state; } HeapItem;
typedef struct { HeapItem *h; int n, cap; } Heap;

static void hpush(Heap *H, int cost, uint64_t st) {
    if (H->n == H->cap) { H->cap = H->cap ? H->cap * 2 : 1024; H->h = realloc(H->h, sizeof(HeapItem) * H->cap); }
    int i = H->n++;
    H->h[i].cost = cost; H->h[i].state = st;
    while (i > 0) {
        int p = (i - 1) / 2;
        if (H->h[p].cost <= H->h[i].cost) break;
        HeapItem t = H->h[p]; H->h[p] = H->h[i]; H->h[i] = t; i = p;
    }
}
static HeapItem hpop(Heap *H) {
    HeapItem top = H->h[0];
    H->h[0] = H->h[--H->n];
    int i = 0;
    for (;;) {
        int l = 2 * i + 1, r = l + 1, m = i;
        if (l < H->n && H->h[l].cost < H->h[m].cost) m = l;
        if (r < H->n && H->h[r].cost < H->h[m].cost) m = r;
        if (m == i) break;
        HeapItem t = H->h[m]; H->h[m] = H->h[i]; H->h[i] = t; i = m;
    }
    return top;
}

static int dijkstra(const Fx *f, int weight_mode) {
    build_cone(f);
    int N = 1 << n_cone;
    int *dist = malloc(sizeof(int) * (size_t)N);
    for (int i = 0; i < N; i++) dist[i] = BIG;
    uint64_t start = 0;
    for (int a = 0; a < MAXA; a++)
        if (cmp_idx[a] >= 0 && (f->facts >> a & 1ULL)) start |= 1ULL << cmp_idx[a];
    uint64_t goal = 0;
    for (int a = 0; a < MAXA; a++) if (cmp_idx[a] >= 0 && (f->goals >> a & 1ULL)) goal |= 1ULL << cmp_idx[a];

    /* cone 안 규칙만 인덱스로 사전 변환 */
    int rh[MAXR], rb1[MAXR], rb2[MAXR], rc[MAXR], rn = 0;
    for (int i = 0; i < f->nr; i++) {
        const Rule *r = &f->r[i];
        if (cmp_idx[r->head] < 0) continue;
        if (cmp_idx[r->b1] < 0) continue;
        if (r->b2 >= 0 && cmp_idx[r->b2] < 0) continue;
        rh[rn] = cmp_idx[r->head]; rb1[rn] = cmp_idx[r->b1];
        rb2[rn] = r->b2 >= 0 ? cmp_idx[r->b2] : -1;
        rc[rn] = weight_mode ? 1 : r->cost;
        rn++;
    }

    Heap H = {0};
    dist[start] = 0;
    hpush(&H, 0, start);
    while (H.n) {
        HeapItem it = hpop(&H);
        if (it.cost != dist[it.state]) continue;
        if ((it.state & goal) == goal) { free(dist); free(H.h); return it.cost; }
        for (int i = 0; i < rn; i++) {
            if (!(it.state >> rb1[i] & 1ULL)) continue;
            if (rb2[i] >= 0 && !(it.state >> rb2[i] & 1ULL)) continue;
            if (it.state >> rh[i] & 1ULL) continue;              /* 이미 유도됨: 발화 불필요 */
            uint64_t nx = it.state | (1ULL << rh[i]);
            int nc = it.cost + rc[i];
            if (nc < dist[nx]) { dist[nx] = nc; hpush(&H, nc, nx); }
        }
    }
    free(dist); free(H.h);
    return BIG;
}

/* ---------------- v1(tree cost DP) — 철회된 정의, 병기용 ---------------- */
static int v1_tree_cost(const Fx *f) {
    int cost[MAXA];
    for (int a = 0; a < MAXA; a++) cost[a] = (f->facts >> a & 1ULL) ? 0 : BIG;
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int i = 0; i < f->nr; i++) {
            const Rule *r = &f->r[i];
            int c1 = cost[r->b1], c2 = r->b2 >= 0 ? cost[r->b2] : 0;
            if (c1 >= BIG || c2 >= BIG) continue;
            int cand = c1 + c2 + r->cost;
            if (cand < cost[r->head]) { cost[r->head] = cand; changed = 1; }
        }
    }
    int total = 0;
    uint64_t g = f->goals;
    while (g) {
        int a = __builtin_ctzll(g); g &= g - 1;
        total += cost[a] >= BIG ? BIG : cost[a];
    }
    return total;
}

/* ---------------- 픽스처 ---------------- */
static void fx_counterexample(Fx *f) {          /* R1 반례: tree 3 vs covering 2 */
    memset(f, 0, sizeof *f); f->name = "R1-counterexample";
    f->na = 8;
    f->facts = (1ULL << 0) | (1ULL << 1);                     /* a,b */
    f->r[f->nr++] = (Rule){5, 0, -1, 1};                      /* p :- a */
    f->r[f->nr++] = (Rule){6, 1, -1, 1};                      /* q :- b */
    f->r[f->nr++] = (Rule){2, 0, -1, 1};                      /* m :- a   (공유 중간) */
    f->r[f->nr++] = (Rule){3, 5, 6, 1};                       /* g :- p,q */
    f->r[f->nr++] = (Rule){3, 2, 2, 1};                       /* g :- m,m */
    f->goals = 1ULL << 3;
}

/* K2 기준점: 목표마다 유일 경로(대안 없음) → 어떤 순서든 발화집합이 같다 */
static void fx_unique(Fx *f, int K, const char *name) {
    memset(f, 0, sizeof *f); f->name = name;
    f->facts = 1ULL << 0;                                  /* r */
    int aid = 1;
    for (int i = 0; i < K; i++) {
        int c = aid++, g = aid++;
        f->r[f->nr++] = (Rule){c, 0, -1, 1};
        f->r[f->nr++] = (Rule){g, c, -1, 1};
        f->goals |= 1ULL << g;
    }
    f->na = aid;
}

/* 2x2 격자: Tree|Shared × Uniform|Weighted.
 * 공통 뼈대: 사실 a,b. 두 목표 g1,g2. Shared 조건은 두 목표가 lemma m 을 공유한다. */
static void fx_grid(Fx *f, int shared, int weighted, const char *name) {
    memset(f, 0, sizeof *f); f->name = name;
    f->na = 12;
    f->facts = (1ULL << 0) | (1ULL << 1);                      /* a,b */
    int c_unit = 1;
    int c_lemma = weighted ? 1 : c_unit;
    int c_branch = weighted ? 5 : c_unit;
    int c_goal = weighted ? 2 : c_unit;
    f->r[f->nr++] = (Rule){2, 0, -1, c_lemma};                 /* m :- a  (lemma, 공유 대상) */
    if (!shared) {
        /* Tree: 각 목표가 자기 경로만 쓴다. 중간 노드 공유 없음 */
        f->r[f->nr++] = (Rule){3, 0, -1, c_branch};            /* h1 :- a */
        f->r[f->nr++] = (Rule){4, 1, -1, c_branch};            /* h2 :- b */
        f->r[f->nr++] = (Rule){5, 3, -1, c_goal};              /* g1 :- h1 */
        f->r[f->nr++] = (Rule){6, 4, -1, c_goal};              /* g2 :- h2 */
    } else {
        /* Shared: 두 목표가 lemma m 을 공유한다 (m 은 1회 유도) */
        f->r[f->nr++] = (Rule){5, 2, 0, c_goal};               /* g1 :- m,a */
        f->r[f->nr++] = (Rule){6, 2, 1, c_goal};               /* g2 :- m,b */
    }
    f->goals = (1ULL << 5) | (1ULL << 6);
}


/* 최소 비용 covering set 마스크 (규칙 ≤ 20 전수). 오라클 순서 재생용. */
static int best_covering_mask(const Fx *f, int *out_cost, int *out_fires) {
    if (f->nr > 20) return -1;
    int best_c = BIG, best_f = BIG; uint64_t best = 0;
    for (uint64_t S = 0; S < (1ULL << f->nr); S++) {
        int c = 0, n = 0;
        for (int i = 0; i < f->nr; i++) if (S >> i & 1ULL) { c += f->r[i].cost; n++; }
        if (c > best_c) continue;
        uint64_t k = closure_of(f, f->facts, S);
        if ((k & f->goals) != f->goals) continue;
        if (c < best_c || (c == best_c && n < best_f)) { best_c = c; best_f = n; best = S; }
    }
    if (best_c >= BIG) return -1;
    *out_cost = best_c; *out_fires = best_f;
    return (int)best;
}

/* ================= 팔(arm) 평가: 순서 정책이 실제로 내는 비용 =================
 * 엔진: known 집합 위에서 적용 가능한 규칙 중 하나를 골라 1회 발화. 목표가 모두 덮이면 종료.
 *       각 규칙 인스턴스는 1회만 발화(이미 유도된 head 는 다시 발화하지 않는다) → fires == |S|,
 *       cost == Σ_{r∈S} cost(r). 즉 v2 정의와 같은 단위로 측정된다.
 * 우선순위(작을수록 먼저):
 *   DIST   : head 에서 가장 가까운 목표까지 홉 거리 (0406 E3 의 goal 엔진)
 *   COST   : tree DP 비용 (가중 정적 휴리스틱, v1 정의를 특징으로만 사용)
 *   SHARED : tree 비용 / (1 + downstream_share)  (downstream_share = head 를 몸체로 쓰는 규칙 수)
 *   RANDOM : 시드 난수
 *   EXACT  : 오라클이 고른 유도집합을 그대로 발화(하한 참조)
 * 동률 우선순위는 arm 별 시드로 섞는다(고정 tie-break 편향을 없애기 위해 DIST/RANDOM 은 여러 시드). */

enum { A_DIST, A_COST, A_SHARED, A_RANDOM, A_EXACT, A_N };
static const char *anames[A_N] = { "greedy-dist", "greedy-cost", "static-shared", "random", "exact-min" };

static long pre_ops = 0;

/* 헬퍼: 원자 -> 목표 홉 거리 (역방향 BFS). pre_ops 로 계산량을 센다. */
static void feat_dist(const Fx *f, int *dist) {
    for (int a = 0; a < MAXA; a++) dist[a] = BIG;
    int q[MAXA], qh = 0, qt = 0;
    uint64_t g = f->goals;
    while (g) { int a = __builtin_ctzll(g); g &= g - 1; dist[a] = 0; q[qt++] = a; }
    while (qh < qt) {
        int x = q[qh++];
        for (int i = 0; i < f->nr; i++) {
            pre_ops++;                                  /* 규칙 1건 검사 */
            if (f->r[i].head != x) continue;
            int b = f->r[i].b1;
            if (dist[b] > dist[x] + 1) { dist[b] = dist[x] + 1; q[qt++] = b; }
        }
    }
}

/* 헬퍼: tree DP 비용(v1 정의를 정적 특징으로만) + downstream_share */
static void feat_cost_share(const Fx *f, int *dpc, int *share) {
    for (int a = 0; a < MAXA; a++) { dpc[a] = (f->facts >> a & 1ULL) ? 0 : BIG; share[a] = 0; }
    int changed = 1, passes = 0;
    while (changed) {
        changed = 0; passes++;
        for (int i = 0; i < f->nr; i++) {
            pre_ops++;
            const Rule *r = &f->r[i];
            int c1 = dpc[r->b1], c2 = r->b2 >= 0 ? dpc[r->b2] : 0;
            if (c1 >= BIG || c2 >= BIG) continue;
            int cand = c1 + c2 + r->cost;
            if (cand < dpc[r->head]) { dpc[r->head] = cand; changed = 1; }
        }
        if (passes > 64) break;
    }
    for (int i = 0; i < f->nr; i++) { pre_ops++; share[f->r[i].b1]++; if (f->r[i].b2 >= 0) share[f->r[i].b2]++; }
}

typedef struct { int cost, fires; } ArmOut;

static uint64_t arng = 1;
static uint64_t arand(void) { arng ^= arng << 13; arng ^= arng >> 7; arng ^= arng << 17; return arng; }

/* 엔진 1회 실행. seed 는 동률 tie-break 섞기에 사용. */
static ArmOut run_arm(const Fx *f, int arm, int seed, const int *dist, const int *dpc, const int *share);
static int arm_det = 0;   /* 1 = 동률에서 첫 후보 선택(0406 E3 엔진과 동일 의미) */
static ArmOut run_arm(const Fx *f, int arm, int seed, const int *dist, const int *dpc, const int *share) {
    uint64_t known = f->facts;
    int fired[MAXR]; memset(fired, 0, sizeof fired);
    int cost = 0, fires = 0;
    arng = 0x9E3779B97F4A7C15ULL ^ (uint64_t)(seed * 2654435761u + arm * 97u);

    for (int step = 0; step < MAXR * 2; step++) {
        if ((known & f->goals) == f->goals) break;
        /* 적용 가능 후보 수집 */
        int cand[MAXR], nc = 0;
        for (int i = 0; i < f->nr; i++) {
            if (fired[i]) continue;
            const Rule *r = &f->r[i];
            if (known >> r->head & 1ULL) continue;
            if (!(known >> r->b1 & 1ULL)) continue;
            if (r->b2 >= 0 && !(known >> r->b2 & 1ULL)) continue;
            cand[nc++] = i;
        }
        if (!nc) break;
        /* 우선순위 */
        int pick = cand[0];
        if (arm == A_EXACT) {
            /* 오라클 유도집합에 속한 규칙만 발화(순서는 적용 가능한 것 중 임의) */
            int got = 0;
            for (int k = 0; k < nc; k++) if (f->opt_mask >> cand[k] & 1ULL) { pick = cand[k]; got = 1; break; }
            if (!got) {
                /* 최적 집합 밖 규칙은 발화하지 않는다 → 더 진행 불가 */
                break;
            }
        } else {
            double bp = 1e18;
            int ties[MAXR], nt = 0;
            for (int k = 0; k < nc; k++) {
                int i = cand[k];
                const Rule *r = &f->r[i];
                int bc = (dpc[r->b1] >= BIG ? 1000000 : dpc[r->b1]) +
                         (r->b2 >= 0 ? (dpc[r->b2] >= BIG ? 1000000 : dpc[r->b2]) : 0) + r->cost;
                double p;
                if (arm == A_DIST) p = (dist[r->head] >= BIG) ? 1e12 : (double)dist[r->head];
                else if (arm == A_COST) p = (double)bc;
                else if (arm == A_SHARED) {
                    int credit = share[r->b1] + (r->b2 >= 0 ? share[r->b2] : 0);
                    p = (double)bc / (1.0 + (double)credit);
                } else p = 0.0;                        /* RANDOM */
                if (p < bp - 1e-12) { bp = p; nt = 0; ties[nt++] = i; }
                else if (p < bp + 1e-12) { ties[nt++] = i; }
            }
            pick = (nt == 1 || arm_det) ? ties[0] : ties[(int)(arand() % (uint64_t)nt)];
        }
        fired[pick] = 1;
        known |= 1ULL << f->r[pick].head;
        cost += f->r[pick].cost;
        fires++;
    }
    ArmOut o = { cost, fires };
    return o;
}

/* 파라미터 격자: Tree(비공유, 경로별 비용 차이) vs Shared(lemma 공유), U/W */
static void fx_param(Fx *f, int shared, int weighted, int K, const char *name) {
    memset(f, 0, sizeof *f); f->name = name;
    int r0 = 0, b0 = 1;                                  /* 사실 r, b */
    f->facts = (1ULL << r0) | (1ULL << b0);
    int aid = 2;
    int c_lemma = 1, c_priv = weighted ? 5 : 1, c_goal = weighted ? 2 : 1;
    int lemma = -1;
    if (shared) { lemma = aid++; f->r[f->nr++] = (Rule){lemma, r0, -1, c_lemma}; }
    for (int i = 0; i < K; i++) {
        int g = aid++;
        int cheap = aid++, exp = aid++;
        if (shared) {
            /* 한 경로는 공유 lemma 사용(lemma 1회 유도로 모든 목표에 기여) */
            f->r[f->nr++] = (Rule){g, lemma, b0, c_goal};
            /* 다른 경로는 전용 사슬(비싸다) */
            f->r[f->nr++] = (Rule){exp, b0, -1, c_priv};
            f->r[f->nr++] = (Rule){g, exp, -1, c_goal};
        } else {
            /* 같은 깊이의 두 경로, 비용만 다르다(가중 조건에서 (i) 몫) */
            f->r[f->nr++] = (Rule){cheap, r0, -1, 1};
            f->r[f->nr++] = (Rule){exp, r0, -1, c_priv};
            f->r[f->nr++] = (Rule){g, cheap, -1, c_goal};
            f->r[f->nr++] = (Rule){g, exp, -1, c_goal};
        }
        f->goals |= 1ULL << g;
    }
    f->na = aid;
}

static void arm_table(const Fx *f, const char *label, int *shared_ge, int *shared_n, int *k2_viol, int *k2_n,
                      int *redun_ge, int *redun_n) {
    int dist[MAXA], dpc[MAXA], share[MAXA];
    pre_ops = 0; feat_dist(f, dist); long pre_dist = pre_ops;
    pre_ops = 0; feat_cost_share(f, dpc, share); long pre_cs = pre_ops;

    int exact_cost = dijkstra(f, 0), exact_fires = dijkstra(f, 1);
    printf("E4-ARM %s costmodel=v2-covering exact=(%d,%d) cone=%d\n", label, exact_cost, exact_fires, n_cone);

    const long pre[A_N] = { pre_dist, pre_cs, pre_cs, 0, 0 };
    for (int arm = 0; arm < A_N; arm++) {
        int best = BIG, worst = -1, sum = 0, runs = 0, bestf = 0;
        int seeds = 32;
        for (int s = 0; s < seeds; s++) {
            ArmOut o = run_arm(f, arm, s, dist, dpc, share);
            if (o.cost < best) { best = o.cost; bestf = o.fires; }
            if (o.cost > worst) worst = o.cost;
            sum += o.cost; runs++;
        }
        int mean = sum / runs;
        printf("E4-ARMROW %s arm=%-13s cost_min=%-4d cost_mean=%-4d cost_max=%-4d fires_at_min=%-3d "
               "pre_ops=%-4ld total_mean=%-5d gap_vs_exact=%+d runs=%d\n",
               label, anames[arm], best, mean, worst, bestf, pre[arm], (int)(pre[arm] + mean), mean - exact_cost, runs);
        if (arm == A_DIST) {
            const char *dash = strchr(label, '-');
            int shared = dash && !strncmp(dash + 1, "Shared", 6);
            if (shared) { (*shared_n)++; if (mean > exact_cost) (*shared_ge)++; }
            else if (!strncmp(label, "Unique-Tree", 11)) { (*k2_n)++; if (mean != exact_cost) (*k2_viol)++; }
            else if (!strncmp(label, "U-Tree", 6)) { (*redun_n)++; if (mean > exact_cost) (*redun_ge)++; }
        }
    }
}

/* ---------------- 실행 ---------------- */
static int check(const Fx *f, int verbose) {
    int ec = -1, ef = -1;
    int have_ex = exhaustive(f, &ec, &ef);
    int dc = dijkstra(f, 0), df = dijkstra(f, 1);
    int v1 = v1_tree_cost(f);
    build_cone(f);
    int states = 1 << n_cone;
    int tier_exact = (n_cone <= 18);
    const char *tier = tier_exact ? "exact" : "scaled-probe";

    printf("E4-FX name=%s atoms=%d rules=%d goals=%d cone=%d states=%d tier=%s\n",
           f->name, f->na, f->nr, __builtin_popcountll(f->goals), n_cone, states, tier);
    printf("E4-ORACLE name=%s costmodel=v2-covering exact_min_cost=%d exact_min_fires=%d "
           "v1_tree_cost=%d\n", f->name, dc, df, v1);
    if (have_ex) {
        printf("E4-CROSS name=%s dijkstra=(%d,%d) exhaustive=(%d,%d) %s\n", f->name,
               dc, df, ec, ef, (dc == ec && df == ef) ? "agree" : "DISAGREE");
    } else {
        printf("E4-CROSS name=%s dijkstra=(%d,%d) exhaustive=skipped(rules>20)\n", f->name, dc, df);
    }
    if (verbose && v1 != dc) printf("E4-V1-V2-GAP name=%s v1_tree=%d v2_covering=%d gap=+%d\n", f->name, v1, dc, v1 - dc);
    int ok = tier_exact ? (have_ex ? (dc == ec && df == ef) : 0) : 1;
    return ok;
}

static int run_arms(const char *filter) {
    int shared_ge = 0, shared_n = 0, k2_viol = 0, k2_n = 0, redun_ge = 0, redun_n = 0;

    /* K2 기준점: 유일 경로 세계에서는 greedy-dist 가 반드시 exact */
    for (int K = 2; K <= 4; K++) {
        char nm[32]; snprintf(nm, sizeof nm, "Unique-Tree-K%d", K);
        Fx f; fx_unique(&f, K, nm);
        int oc = -1, of = -1; f.opt_mask = (uint64_t)best_covering_mask(&f, &oc, &of);
        int ge = 0, n = 0;
        arm_table(&f, nm, &shared_ge, &shared_n, &k2_viol, &k2_n, &redun_ge, &redun_n);
        (void)ge; (void)n;
    }

    struct { int shared, weighted; const char *name; } grid[4] = {
        {0,0,"U-Tree"},{0,1,"W-Tree"},{1,0,"U-Shared"},{1,1,"W-Shared"}
    };
    for (int i = 0; i < 4; i++) {
        if (filter && strcmp(filter, grid[i].name)) continue;
        for (int K = 2; K <= 4; K++) {
            char nm[32]; snprintf(nm, sizeof nm, "%s-K%d", grid[i].name, K);
            Fx f; fx_param(&f, grid[i].shared, grid[i].weighted, K, nm);
            int oc = -1, of = -1; f.opt_mask = (uint64_t)best_covering_mask(&f, &oc, &of);
            arm_table(&f, nm, &shared_ge, &shared_n, &k2_viol, &k2_n, &redun_ge, &redun_n);
        }
    }
    printf("E4-K2 %s (Unique-Tree 기준점: greedy-dist == exact 인 점 %d/%d)\n",
           k2_viol ? "FAIL" : "PASS", k2_n - k2_viol, k2_n);
    printf("E4-FACTOR redundancy(U-Tree) greedy-dist>exact: %d/%d 점  |  sharing(Shared): %d/%d 점\n",
           redun_ge, redun_n, shared_ge, shared_n);
    int pct = shared_n ? (100 * shared_ge) / shared_n : 0;
    printf("E4-HEADROOM shared greedy-dist > exact: %d/%d 점 (%d%%)\n", shared_ge, shared_n, pct);
    printf("E4-K4 %s (게이트 30%%, 실제 %d%%)\n", pct >= 30 ? "PASS-0407B-ALLOWED" : "KILL-shared-cut-축-철회", pct);
    return 0;
}


/* ================= K5: 0406 E3 재측정 (v1 tree vs v2 covering) =================
 * E3 의 계층 세계를 그대로 재현한다(0406 e3_order/src/order.c 와 같은 규칙).
 * 목표 부분집합 모드(단일 목표 + 방해 사슬)로 cone 을 작게 유지하고,
 * 각 점에서 v1(tree) · v2(covering) · greedy-dist 를 함께 낸다.
 * K5: v1 == greedy 이면서 v2 < v1 인 점이 있으면 0406 의 "여지 0" 결론은 오라클 정의에 의존했다. */
static int e3_atom(int i, int j) { return i * 8 + j; }

static void e3_world(Fx *f, int W, int D, int Khop, const char *name) {
    memset(f, 0, sizeof *f); f->name = name;
    for (int j = 0; j < W; j++) f->facts |= 1ULL << e3_atom(0, j);
    for (int i = 0; i + 1 <= D; i++)
        for (int j = 0; j < W; j++)
            f->r[f->nr++] = (Rule){e3_atom(i + 1, j), e3_atom(i, j), e3_atom(i, (j + 1) % W), 1};
    for (int i = 0; i + 2 <= D; i++)
        for (int j = 0; j < W; j++)
            f->r[f->nr++] = (Rule){e3_atom(i + 2, j), e3_atom(i + 1, j), e3_atom(i, j), 1};
    int base = 56;   /* MAXA=64 안쪽: e3_atom 은 최대 6*8+5=53, 사슬은 56..62 */
    f->facts |= 1ULL << base;                          /* 방해 사슬: 목표와 무관 */
    for (int i = 0; i < Khop; i++) f->r[f->nr++] = (Rule){base + 1 + i, base + i, -1, 1};
    f->goals = 1ULL << e3_atom(D, 0);                  /* 목표는 하나(부분집합 모드) */
    f->na = base + Khop + 2;
}

/* 0406 e3_order/src/order.c 의 optimal_firings 를 그대로 옮긴 것(철회된 추정). */
static int best_rule_0406[MAXA];
static int optimal_firings_0406(const Fx *f) {
    int cost[MAXA];
    for (int a = 0; a < MAXA; a++) cost[a] = (f->facts >> a & 1ULL) ? 0 : BIG;
    int ch = 1;
    while (ch) { ch = 0;
        for (int i = 0; i < f->nr; i++) {
            const Rule *r = &f->r[i];
            int c1 = cost[r->b1], c2 = r->b2 >= 0 ? cost[r->b2] : 0;
            if (c1 >= BIG || c2 >= BIG) continue;
            int cand = c1 + c2 + r->cost;
            if (cand < cost[r->head]) { cost[r->head] = cand; ch = 1; }
        }
    }
    for (int a = 0; a < MAXA; a++) best_rule_0406[a] = -1;
    for (int i = 0; i < f->nr; i++) {
        const Rule *r = &f->r[i];
        int c1 = cost[r->b1], c2 = r->b2 >= 0 ? cost[r->b2] : 0;
        if (c1 >= BIG || c2 >= BIG) continue;
        if (c1 + c2 + r->cost == cost[r->head] && best_rule_0406[r->head] < 0) best_rule_0406[r->head] = i;
    }
    int mark[MAXA]; memset(mark, 0, sizeof mark);
    int stack[MAXA], sp = 0, cnt = 0;
    for (int a = 0; a < MAXA; a++) if ((f->goals >> a & 1ULL) && !mark[a]) { mark[a] = 1; stack[sp++] = a; }
    while (sp > 0) {
        int a = stack[--sp]; int r = best_rule_0406[a];
        if (r < 0) continue;
        cnt++;
        int b[2] = { f->r[r].b1, f->r[r].b2 };
        for (int k = 0; k < 2; k++) {
            int x = b[k];
            if (x < 0) continue;
            if (!mark[x] && cost[x] > 0) { mark[x] = 1; stack[sp++] = x; }
        }
    }
    return cnt;
}

static int run_e3(void) {
    int flips = 0, pts = 0, v1_over = 0, head_v2 = 0, skipped = 0;
    printf("E3V2-TABLE costmodel=v2-covering (0406 E3 재측정, 목표=부분집합, 방해 사슬 Khop=6)\n");
    for (int W = 3; W <= 5; W++) {
        for (int D = 3; D <= 6; D++) {
            char nm[32]; snprintf(nm, sizeof nm, "E3-W%d-D%d", W, D);
            Fx f; e3_world(&f, W, D, 6, nm);
            int oc = -1, of = -1;
            int mk = best_covering_mask(&f, &oc, &of);
            f.opt_mask = (mk >= 0) ? (uint64_t)mk : 0;   /* nr>20 이면 exact 팔 미사용 */
            build_cone(&f);
            if (n_cone > 18) { skipped++; printf("E3V2-SKIP %s cone=%d (>18, scaled-probe)\n", nm, n_cone); continue; }
            int v1 = v1_tree_cost(&f);
            int v2c = dijkstra(&f, 0);
            /* greedy-dist (0406 goal 엔진): 홉 거리 + 32 동률 시드 */
            int dist[MAXA], dpc[MAXA], share[MAXA];
            feat_dist(&f, dist); feat_cost_share(&f, dpc, share);
            /* 0406 E3 와 같은 결정적 엔진(동률=첫 후보) */
            arm_det = 1;
            ArmOut gdet = run_arm(&f, A_DIST, 0, dist, dpc, share);
            arm_det = 0;
            /* 32 시드 평균은 참고용(확률적 tie-break) */
            int sum = 0;
            for (int sd = 0; sd < 32; sd++) { ArmOut o = run_arm(&f, A_DIST, sd, dist, dpc, share); sum += o.cost; }
            int gmean = sum / 32;
            int o406 = optimal_firings_0406(&f);
            int hv1 = gdet.cost - o406, hv2 = gdet.cost - v2c;
            printf("E3V2 %-10s cone=%-2d tier=exact o406(rule-count)=%-3d v1_tree_cost=%-3d v2_covering=%-3d "
                   "greedy_det=%-3d greedy_mean32=%-3d headroom_o406=%+d headroom_v2=%+d\n",
                   nm, n_cone, o406, v1, v2c, gdet.cost, gmean, hv1, hv2);
            pts++;
            if (v1 > v2c) v1_over++;
            if (hv2 > 0) head_v2++;
            if (hv1 == 0 && hv2 > 0) flips++;
        }
    }
    printf("E3V2-SUMMARY points=%d skipped=%d v1_overestimates=%d headroom_v2_points=%d flips=%d\n",
           pts, skipped, v1_over, head_v2, flips);
    if (flips > 0)
        printf("E3V2-K5 FLIP: 0406 의 \"학습 여지 0\" 은 오라클 정의(v1)에 의존했다 — v2 로 정정 필요\n");
    else if (head_v2 > 0)
        printf("E3V2-K5 PARTIAL: v2 에서도 여지가 있는 점 %d/%d (0406 표 정정 대상)\n", head_v2, pts);
    else
        printf("E3V2-K5 NOFLIP: v2 에서도 전 점 여지 0 — 0406 결론은 정의를 고쳐도 유지\n");
    return 0;
}

int main(int argc, char **argv) {
    if (argc > 1 && !strcmp(argv[1], "--arms")) return run_arms(argc > 2 ? argv[2] : NULL);
    if (argc > 1 && !strcmp(argv[1], "--e3")) return run_e3();
    int cmp = (argc > 1 && !strcmp(argv[1], "--cmp"));
    Fx fx[8]; int n = 0;
    fx_counterexample(&fx[n++]);
    fx_grid(&fx[n++], 0, 0, "U-Tree");
    fx_grid(&fx[n++], 0, 1, "W-Tree");
    fx_grid(&fx[n++], 1, 0, "U-Shared");
    fx_grid(&fx[n++], 1, 1, "W-Shared");

    int all_ok = 1;
    for (int i = 0; i < n; i++) if (!check(&fx[i], cmp)) all_ok = 0;

    /* 반례 성질 명시: shared 조건에서 v1 이 v2 보다 크면 트리 이중계산이 실제로 발생한 것 */
    int ce = -1, cf = -1; exhaustive(&fx[0], &ce, &cf);
    printf("E4-R1-CHECK counterexample v2=%d v1=%d -> %s\n",
           dijkstra(&fx[0], 0), v1_tree_cost(&fx[0]),
           v1_tree_cost(&fx[0]) > dijkstra(&fx[0], 0) ? "V1-OVERESTIMATES-CONFIRMED" : "no-gap");
    printf(all_ok ? "E4-ORACLE-AGREE all exact-tier points: dijkstra == exhaustive\n"
                  : "E4-ORACLE-DISAGREE\n");
    return all_ok ? 0 : 1;
}