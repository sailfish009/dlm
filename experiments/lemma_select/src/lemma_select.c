/* lemma_select.c — 탐색적 보조정리 채택 (dlm_v0.0402, nativeded 계보)
 *
 * 과제: N=64 노드, d=6 층 관계 B[1..d] (층마다 밀도 다름).
 *       질의 (a,b,k): "a 에서 층 1..k 를 순서대로 적용해 b 도달?"  k ∈ {d-2,d-1,d}.
 * 후보: 구간 곱 L(i,j) = B[i]∘...∘B[j] (1<=i<j<=d). materialize = (j-i) 조인.
 * 팔: none / greedy-formula / greedy-measured / random-budget / all(천장)
 * 예산: BUDGET ops (모든 선택 팔에 동일). 초과분은 채택하지 않는다.
 * 측정: ops 카운터. total = mat_ops + Σ held-out eval_ops (상각 포함).
 * 게이트: held-out 에서만 비용 판정, 채굴(train) 비용은 참고로만 출력.
 */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>

#define N 64
#define DMAX 8
#define QN 200
#define MAXC 64
static uint64_t BUDGET = 1200ULL;
static int SEED = 0;   /* 인스턴스 시드: 그래프·질의 시드를 함께 이동 */
static int PREFILTER_K = 5;   /* 정적 사전 필터로 남길 후보 수 (0 = 필터 없음) */
static int SAMPLE = QN;       /* 선택 시 후보 평가에 쓰는 훈련 질의 수 (서브샘플) */
#define MAXLIB 32

typedef uint64_t u64;

static u64 B[DMAX + 1][N];
static u64 Btrue[DMAX + 2][N];
static int d = 6;
static u64 ops = 0;
static u64 rs;

static u64 rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static void build_graph(u64 seed) {
    for (int k = 1; k <= DMAX; k++) {
        int deg = 2 + (k % 4);
        rs = seed + 0x9E3779B97F4A7C15ULL * (u64)k;
        for (int v = 0; v < N; v++) B[k][v] = 0;
        for (int v = 0; v < N; v++)
            for (int t = 0; t < deg; t++) {
                int w = (int)(((u64)v * 7 + (u64)t * 23 + rnd() % 31) % N);
                if (w != v) B[k][v] |= 1ULL << w;
            }
    }
}

static void join_tab(u64 *out, u64 *X, u64 *Y) {
    for (int v = 0; v < N; v++) {
        u64 acc = 0, m = X[v];
        while (m) { int u = __builtin_ctzll(m); m &= m - 1; acc |= Y[u]; ops++; }
        out[v] = acc;
    }
}

static void mat_interval(u64 *out, int i, int j) {
    static u64 tmp[2][N];
    u64 *cur = tmp[0], *nxt = tmp[1];
    memcpy(cur, B[i], sizeof tmp[0]);
    for (int k = i + 1; k <= j; k++) { join_tab(nxt, cur, B[k]); u64 *t = cur; cur = nxt; nxt = t; }
    memcpy(out, cur, sizeof tmp[0]);
}

typedef struct { int a, b, k, ans; } Q;
static Q tr[QN], ho[QN];

static void precompute_true(void) {
    for (int v = 0; v < N; v++) Btrue[1][v] = B[1][v];
    for (int k = 2; k <= DMAX; k++) join_tab(Btrue[k], Btrue[k - 1], B[k]);
    ops = 0;
}

static void gen_queries(Q *qs, u64 seed) {
    rs = seed;
    for (int i = 0; i < QN; i++) {
        qs[i].a = (int)(rnd() % N);
        qs[i].b = (int)(rnd() % N);
        int ch[3] = { d - 2, d - 1, d };
        qs[i].k = ch[rnd() % 3];
        qs[i].ans = (int)((Btrue[qs[i].k][qs[i].a] >> qs[i].b) & 1ULL);
    }
}

typedef struct { int si[MAXLIB], sj[MAXLIB], n; } Lib;



static int cover(int k, const Lib *L, int *ps, int *pe) {
    int dp[DMAX + 2], cs[DMAX + 2], ce[DMAX + 2];
    for (int t = 0; t <= k + 1; t++) { dp[t] = 1 << 20; cs[t] = ce[t] = 0; }
    dp[0] = 0;
    for (int t = 1; t <= k; t++) {
        if (dp[t - 1] + 1 < dp[t]) { dp[t] = dp[t - 1] + 1; cs[t] = t; ce[t] = t; }
        for (int c = 0; c < L->n; c++)
            if (L->sj[c] == t && dp[L->si[c] - 1] + 1 < dp[t]) { dp[t] = dp[L->si[c] - 1] + 1; cs[t] = L->si[c]; ce[t] = t; }
    }
    int np = dp[k], t = k, idx = np - 1;
    while (t > 0) { ps[idx] = cs[t]; pe[idx] = ce[t]; idx--; t = cs[t] - 1; }
    return np;
}

static u64 lemma[DMAX + 1][DMAX + 1][N];

static u64 eval_row(int a, const int *ps, const int *pe, int np, const Lib *L) {
    u64 r;
    int head = 0;
    for (int c = 0; c < L->n; c++) if (L->si[c] == ps[0] && L->sj[c] == pe[0]) head = 1;
    if (pe[0] > ps[0]) {
        if (!head) { fprintf(stderr, "LS-ERR missing head (%d,%d)\n", ps[0], pe[0]); exit(3); }
        r = lemma[ps[0]][pe[0]][a];
    } else r = B[ps[0]][a];
    for (int p = 1; p < np; p++) {
        u64 *T;
        if (pe[p] > ps[p]) {
            int found = 0;
            for (int c = 0; c < L->n; c++) if (L->si[c] == ps[p] && L->sj[c] == pe[p]) { found = 1; break; }
            if (!found) { fprintf(stderr, "LS-ERR missing piece (%d,%d)\n", ps[p], pe[p]); exit(3); }
            T = lemma[ps[p]][pe[p]];
        } else T = B[ps[p]];
        u64 nr = 0, m = r;
        while (m) { int u = __builtin_ctzll(m); m &= m - 1; nr |= T[u]; ops++; }
        r = nr;
    }
    return r;
}

/* 같은 held-out 시드에서 N개 질의를 스트리밍 생성하며 비용만 측정 (G16 손익분기 실행 확인) */
static long eval_scaled(const Lib *L, int nq) {
    u64 save = rs;
    u64 e0 = ops;
    rs = 0x5EEDULL + 15485863ULL * (uint64_t)SEED;
    for (int q = 0; q < nq; q++) {
        int a = (int)(rnd() % N), b = (int)(rnd() % N);
        int ch[3] = { d - 2, d - 1, d };
        int k = ch[rnd() % 3];
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(k, L, ps, pe);
        eval_row(a, ps, pe, np, L);
        (void)b;
    }
    long tot = (long)(ops - e0);
    rs = save;
    return tot;
}

static long eval_set_n(Q *qs, int nq, const Lib *L, long *pieces_sum, int *ok) {
    u64 e0 = ops; long psum = 0; int good = 0;
    for (int q = 0; q < nq; q++) {
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(qs[q].k, L, ps, pe);
        psum += np;
        u64 r = eval_row(qs[q].a, ps, pe, np, L);
        good += (int)(((r >> qs[q].b) & 1ULL) == (u64)qs[q].ans);
    }
    if (pieces_sum) *pieces_sum = psum;
    if (ok) *ok = good;
    return (long)(ops - e0);
}

static long eval_set(Q *qs, const Lib *L, long *pieces_sum, int *ok) {
    u64 e0 = ops; long psum = 0; int good = 0;
    for (int q = 0; q < QN; q++) {
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(qs[q].k, L, ps, pe);
        psum += np;
        u64 r = eval_row(qs[q].a, ps, pe, np, L);
        good += (int)(((r >> qs[q].b) & 1ULL) == (u64)qs[q].ans);
    }
    if (pieces_sum) *pieces_sum = psum;
    if (ok) *ok = good;
    return (long)(ops - e0);
}

static long g_total[14]; static int g_lib[14];
/* 선택된 라이브러리를 materialize 하고 held/train 비용 측정 */
static u64 g_select[14];
static void run_arm(const char *nm, Lib *L, int idx) {
    u64 m0 = ops;
    for (int c = 0; c < L->n; c++) mat_interval(lemma[L->si[c]][L->sj[c]], L->si[c], L->sj[c]);
    u64 mat = ops - m0;
    long hp, tp; int hok, tok;
    long hev = eval_set(ho, L, &hp, &hok);
    long tev = eval_set(tr, L, &tp, &tok);
    printf("LS-ARM name=%s labels=measured lib=%d mat_ops=%lu held_eval_ops=%ld select_ops=%lu learn_total=%lu total_ops=%lu "
           "held_pieces_avg=%.3f held_ok=%d/%d train_eval_ops=%ld train_pieces_avg=%.3f train_ok=%d/%d\n",
           nm, L->n, (unsigned long)mat, hev, (unsigned long)g_select[idx],
           (unsigned long)(mat + (u64)hev + g_select[idx]), (unsigned long)(mat + (u64)hev),
           (double)hp / QN, hok, QN, tev, (double)tp / QN, tok, QN);
    g_total[idx] = (long)(mat + (u64)hev); g_lib[idx] = L->n;
    for (int si = 0; si < 6; si++) {
        int nq = (int[]){200, 1000, 3000, 6000, 30000, 60000}[si];
        long ev = eval_scaled(L, nq);
        printf("LS-SCALED name=%s q=%d eval_ops=%ld learn_total=%lu\n",
               nm, nq, ev, (unsigned long)(mat + (u64)ev + g_select[idx]));
    }
    printf("LS-SELECT %s=", nm);
    for (int c = 0; c < L->n; c++) printf("(%d,%d)", L->si[c], L->sj[c]);
    printf(" mat=%lu\n", (unsigned long)mat);
}

static int want_emit = 0;
static const char *emit_path = NULL;

/* ---------- 픽스처 방출 (Maru 독립 검사기용) ---------- */
static void emit_fixture(const Lib *L) {
    FILE *f = fopen(emit_path, "w");
    if (!f) { fprintf(stderr, "LS-ERR emit open\n"); exit(4); }
    fprintf(f, ";; 자동 생성: lemma_select.c --emit (라벨: measured)\n");
    fprintf(f, "(define ls-n %d)\n(define ls-d %d)\n", N, d);
    fprintf(f, "(define ls-edges (list");
    for (int k = 1; k <= d; k++)
        for (int v = 0; v < N; v++) {
            u64 m = B[k][v];
            while (m) { int u = __builtin_ctzll(m); m &= m - 1; fprintf(f, " (list %d %d %d)", k, v, u); }
        }
    fprintf(f, "))\n");
    fprintf(f, "(define ls-lib (list");
    for (int c = 0; c < L->n; c++) fprintf(f, " (list %d %d)", L->si[c], L->sj[c]);
    fprintf(f, "))\n");
    fprintf(f, "(define ls-matops (list");
    {
        u64 msum = 0;
        for (int c = 0; c < L->n; c++) {
            u64 m0 = ops;
            mat_interval(lemma[L->si[c]][L->sj[c]], L->si[c], L->sj[c]);
            u64 mm = ops - m0; msum += mm;
            fprintf(f, " (list %d %d %lu)", L->si[c], L->sj[c], (unsigned long)mm);
        }
        fprintf(f, "))\n(define ls-matops-total %lu)\n", (unsigned long)msum);
    }
    fprintf(f, "(define ls-lemma (list");
    for (int c = 0; c < L->n; c++) {
        int i = L->si[c], j = L->sj[c];
        for (int v = 0; v < N; v++) {
            u64 m = lemma[i][j][v];
            while (m) { int u = __builtin_ctzll(m); m &= m - 1; fprintf(f, " (list %d %d %d %d)", i, j, v, u); }
        }
    }
    fprintf(f, "))\n");
    fprintf(f, "(define ls-q (list");
    for (int q = 0; q < QN; q++) fprintf(f, " (list %d %d %d %d)", ho[q].a, ho[q].b, ho[q].k, ho[q].ans);
    fprintf(f, "))\n");
    fprintf(f, "(define ls-deriv (list");
    for (int q = 0; q < QN; q++) {
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(ho[q].k, L, ps, pe);
        for (int p = 0; p < np; p++) fprintf(f, " (list %d %d %d)", q, ps[p], pe[p]);
    }
    fprintf(f, "))\n");
    /* 0.0402 G7: 질의별 op 수를 방출 → Maru 가 조각에서 독립 재계산해 대조한다 */
    fprintf(f, "(define ls-qops (list");
    u64 total_ops_q = 0;
    for (int q = 0; q < QN; q++) {
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(ho[q].k, L, ps, pe);
        u64 o0 = ops;
        eval_row(ho[q].a, ps, pe, np, L);
        u64 dq = ops - o0;
        total_ops_q += dq;
        fprintf(f, " (list %d %lu)", q, (unsigned long)dq);
    }
    fprintf(f, "))\n(define ls-qops-total %lu)\n(define ls-fixture-ready 0)\n", (unsigned long)total_ops_q);
    /* Maru 는 마지막 파일 값이 0 이 아니면 이후 파일을 건너뛴다: 픽스처 끝을 0 으로 고정 */
    fclose(f);
    printf("LS-EMIT path=%s lib=%d qops_total=%lu\n", emit_path, L->n, (unsigned long)total_ops_q);
}

int main(int argc, char **argv) {
    for (int a = 1; a < argc; a++) {
        if (strcmp(argv[a], "--emit") == 0 && a + 1 < argc) { want_emit = 1; emit_path = argv[++a]; }
        else if (strcmp(argv[a], "--d") == 0 && a + 1 < argc) { d = atoi(argv[++a]); }
        else if (strcmp(argv[a], "--budget") == 0 && a + 1 < argc) { BUDGET = (u64)atol(argv[++a]); }
        else if (strcmp(argv[a], "--seed") == 0 && a + 1 < argc) { SEED = atoi(argv[++a]); }
        else if (strcmp(argv[a], "--k") == 0 && a + 1 < argc) { PREFILTER_K = atoi(argv[++a]); }
        else if (strcmp(argv[a], "--sample") == 0 && a + 1 < argc) { SAMPLE = atoi(argv[++a]); }
    }
    if (d < 3 || d > DMAX) { fprintf(stderr, "LS-ERR bad d\n"); return 2; }
    build_graph(0x1234567ULL + 7919ULL * (uint64_t)SEED);
    precompute_true();
    gen_queries(tr, 0xABCDEFULL + 104729ULL * (uint64_t)SEED);
    gen_queries(ho, 0x5EEDULL + 15485863ULL * (uint64_t)SEED);

    int ncand = 0, ci[MAXC], cj[MAXC];
    u64 ccost[MAXC];
    static u64 scratch[N];
    for (int i = 1; i <= d; i++) for (int j = i + 1; j <= d; j++) {
        u64 m0 = ops; mat_interval(scratch, i, j);
        ci[ncand] = i; cj[ncand] = j; ccost[ncand] = ops - m0; ncand++;
    }
    /* formula benefit: 훈련 질의 중 k>=j 인 수 × (j-i) (조인 대체 수), 길이2는 1 */
    long benefit[MAXC];
    for (int c = 0; c < ncand; c++) {
        long cnt = 0;
        for (int q = 0; q < QN; q++) if (tr[q].k >= cj[c]) cnt++;
        long saved = (cj[c] - ci[c]) - 1; if (saved < 1) saved = 1;
        benefit[c] = cnt * saved;
    }
    printf("LS-CFG labels=measured d=%d N=%d cand=%d budget_ops=%llu\n", d, N, ncand, (unsigned long long)BUDGET);
    for (int c = 0; c < ncand; c++)
        printf("LS-CANDITEM i=%d j=%d mat_ops=%lu benefit_formula=%ld\n",
               ci[c], cj[c], (unsigned long)ccost[c], benefit[c]);

    /* --- arm none --- */
    { Lib L; L.n = 0; run_arm("none", &L, 0); }

    /* --- arm greedy-formula --- */
    {
        u64 s0 = ops;
        Lib L; L.n = 0; u64 used_b = 0; int used[MAXC]; memset(used, 0, sizeof used);
        while (L.n < MAXLIB) {
            int best = -1; double br = -1.0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                double r = (double)benefit[c] / (double)ccost[c];
                if (r > br) { br = r; best = c; }
            }
            if (best < 0) break;
            used[best] = 1; used_b += ccost[best];
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        g_select[1] = ops - s0;
        run_arm("greedy-formula", &L, 1);
        if (want_emit) emit_fixture(&L);
    }

    /* --- arm greedy-measured: 후보 추가 시 훈련 ops 절감을 실행 계측해 marginal 로 채택 --- */
    {
        u64 s0 = ops;
        Lib L; L.n = 0; u64 used_b = 0; int used[MAXC]; memset(used, 0, sizeof used);
        long base = eval_set(tr, &L, NULL, NULL);
        while (L.n < MAXLIB) {
            int best = -1; double br = -1.0; u64 bestcost = 0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                Lib T = L; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                u64 m0 = ops;
                for (int x = 0; x < T.n; x++) mat_interval(lemma[T.si[x]][T.sj[x]], T.si[x], T.sj[x]);
                u64 mc = ops - m0;
                long ev = eval_set(tr, &T, NULL, NULL);
                long save = base - (ev + (long)mc);
                double r = mc ? (double)save / (double)mc : 0.0;
                if (save > 0 && r > br) { br = r; best = c; bestcost = mc; }
            }
            if (best < 0) break;
            used[best] = 1; used_b += ccost[best]; base -= (long)bestcost;
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        g_select[2] = ops - s0;
        run_arm("greedy-measured", &L, 2);
    }

    /* --- arm random-budget (동일 예산, 시드 고정) --- */
    {
        Lib L; L.n = 0; u64 used_b = 0;
        rs = 0xF00DULL; int order[MAXC]; for (int c = 0; c < ncand; c++) order[c] = c;
        for (int c = ncand - 1; c > 0; c--) { int r = (int)(rnd() % (u64)(c + 1)); int t = order[c]; order[c] = order[r]; order[r] = t; }
        for (int c = 0; c < ncand && L.n < MAXLIB; c++) {
            int x = order[c];
            if (used_b + ccost[x] > BUDGET) continue;
            used_b += ccost[x]; L.si[L.n] = ci[x]; L.sj[L.n] = cj[x]; L.n++;
        }
        run_arm("random-budget", &L, 3);
    }

    /* --- arm greedy-marginal: 매 후보의 (신규 재료화 + eval 변화) 순증분을 실행 계측으로 계산.
     * 순증분 >= 0 이면 정지한다. greedy-measured 의 재료화 이중 계산을 제거한 팔. --- */
    {
        u64 s0 = ops;
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        long cur_ev = eval_set_n(tr, SAMPLE, &L, NULL, NULL);
        while (L.n < MAXLIB) {
            int best = -1; long best_delta = 0; u64 best_mc = 0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                u64 m0 = ops;
                mat_interval(lemma[ci[c]][cj[c]], ci[c], cj[c]);
                u64 mc = ops - m0;
                Lib T = L; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                long ev = eval_set_n(tr, SAMPLE, &T, NULL, NULL);
                long delta = (long)mc + (ev - cur_ev);
                if (best < 0 || delta < best_delta) { best = c; best_delta = delta; best_mc = mc; }
            }
            if (best < 0 || best_delta >= 0) break;   /* 순증분 이득 없음 → 정지 */
            used[best] = 1; used_b += ccost[best];
            cur_ev = cur_ev + (best_delta - (long)best_mc);
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        g_select[5] = ops - s0;
        run_arm("greedy-marginal", &L, 5);
    }

    /* --- arm greedy-structural: 순위를 '측정 없이' 구조 통계(support/길이)로만 정한다.
     * 예산 회계만 측정 비용을 쓴다(공정성). "원장(측정)이 필요한가"의 대조 팔. --- */
    {
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        while (L.n < MAXLIB) {
            int best = -1; double br = -1.0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                long support = 0;
                for (int q = 0; q < QN; q++) if (tr[q].k >= cj[c]) support++;
                double r = (double)support * (double)(cj[c] - ci[c]);   /* 구조량만: support x 길이(측정 없음) */
                if (r > br) { br = r; best = c; }
            }
            if (best < 0) break;
            used[best] = 1; used_b += ccost[best];
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        run_arm("greedy-structural", &L, 6);
    }

    /* --- arm greedy-prefilter: 정적 프록시(Π차수)로 상위 K 개만 남기고, 그 안에서 측정 marginal.
     * 선택 비용을 K/C 로 줄이는 대신 품질을 얼마나 잃는가. --- */
    if (PREFILTER_K > 0 && PREFILTER_K < ncand) {
        double degp[MAXC];
        for (int c = 0; c < ncand; c++) {
            double pr = 1.0;
            for (int k = ci[c]; k <= cj[c]; k++) {
                long e = 0;
                for (int v = 0; v < N; v++) e += __builtin_popcountll(B[k][v]);
                pr *= (double)e / (double)N;
            }
            degp[c] = pr;
        }
        int order[MAXC]; for (int c = 0; c < ncand; c++) order[c] = c;
        for (int i = 0; i < ncand; i++) for (int j = i + 1; j < ncand; j++) {
            long sup_i = 0, sup_j = 0;
            for (int q = 0; q < QN; q++) { if (tr[q].k >= cj[order[i]]) sup_i++; if (tr[q].k >= cj[order[j]]) sup_j++; }
            double ri = degp[order[i]] > 0 ? sup_i * (cj[order[i]] - ci[order[i]]) / degp[order[i]] : 0;
            double rj = degp[order[j]] > 0 ? sup_j * (cj[order[j]] - ci[order[j]]) / degp[order[j]] : 0;
            if (rj > ri) { int t = order[i]; order[i] = order[j]; order[j] = t; }
        }
        int keep[MAXC]; memset(keep, 0, sizeof keep);
        for (int i = 0; i < PREFILTER_K; i++) keep[order[i]] = 1;
        u64 s0 = ops;
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used); u64 used_b = 0;
        long cur_ev = eval_set(tr, &L, NULL, NULL);
        while (L.n < MAXLIB) {
            int best = -1; long best_delta = 0; u64 best_mc = 0;
            for (int c = 0; c < ncand; c++) {
                if (!keep[c] || used[c] || used_b + ccost[c] > BUDGET) continue;
                u64 m0 = ops;
                mat_interval(lemma[ci[c]][cj[c]], ci[c], cj[c]);
                u64 mc = ops - m0;
                Lib T = L; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                long ev = eval_set(tr, &T, NULL, NULL);
                long delta = (long)mc + (ev - cur_ev);
                if (best < 0 || delta < best_delta) { best = c; best_delta = delta; best_mc = mc; }
            }
            if (best < 0 || best_delta >= 0) break;
            used[best] = 1; used_b += ccost[best];
            cur_ev = cur_ev + (best_delta - (long)best_mc);
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        g_select[11] = ops - s0;
        run_arm("greedy-prefilter", &L, 11);
    }

    /* --- arm greedy-oracle: 순증분을 held-out 에서 재는 상한(배포 불가, regret 측정용) --- */
    {
        u64 s0 = ops;
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        long cur_ho = eval_set(ho, &L, NULL, NULL);
        while (L.n < MAXLIB) {
            int best = -1; long best_delta = 0; u64 best_mc = 0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                u64 m0 = ops;
                mat_interval(lemma[ci[c]][cj[c]], ci[c], cj[c]);
                u64 mc = ops - m0;
                Lib T = L; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                long ev = eval_set(ho, &T, NULL, NULL);       /* 오라클: held-out 사용 */
                long delta = (long)mc + (ev - cur_ho);
                if (best < 0 || delta < best_delta) { best = c; best_delta = delta; best_mc = mc; }
            }
            if (best < 0 || best_delta >= 0) break;
            used[best] = 1; used_b += ccost[best];
            cur_ho = cur_ho + (best_delta - (long)best_mc);
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        g_select[7] = ops - s0;
        run_arm("greedy-oracle", &L, 7);
    }

    /* --- arm greedy-static: 실행 없이 정적 비용(구간 간선 수)으로만 순위를 정한다.
     * "정적 구조로 충분한가"의 대조. 예산 회계만 측정 비용을 쓴다. --- */
    {
        long scost[MAXC];
        for (int c = 0; c < ncand; c++) {
            long s2 = 0;
            for (int k = ci[c]; k <= cj[c]; k++)
                for (int v = 0; v < N; v++) s2 += __builtin_popcountll(B[k][v]);
            scost[c] = s2;
        }
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        while (L.n < MAXLIB) {
            int best = -1; double br = -1.0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                long support = 0;
                for (int q = 0; q < QN; q++) if (tr[q].k >= cj[c]) support++;
                double gain = (double)support * (double)(cj[c] - ci[c]);
                double r = scost[c] ? gain / (double)scost[c] : 0.0;
                if (r > br) { br = r; best = c; }
            }
            if (best < 0) break;
            used[best] = 1; used_b += ccost[best];
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        run_arm("greedy-static", &L, 8);
    }

    /* --- arm greedy-static2: 정적 비용 프록시를 '곱셈 성장'으로 모델링(Π 평균차수).
     * 정적 모델을 제대로 쓰면 측정 없이도 되는가? --- */
    {
        double degp[MAXC];
        for (int c = 0; c < ncand; c++) {
            double pr = 1.0;
            for (int k = ci[c]; k <= cj[c]; k++) {
                long e = 0;
                for (int v = 0; v < N; v++) e += __builtin_popcountll(B[k][v]);
                pr *= (double)e / (double)N;
            }
            degp[c] = pr;
        }
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        while (L.n < MAXLIB) {
            int best = -1; double br = -1.0;
            for (int c = 0; c < ncand; c++) {
                if (used[c] || used_b + ccost[c] > BUDGET) continue;
                long support = 0;
                for (int q = 0; q < QN; q++) if (tr[q].k >= cj[c]) support++;
                double gain = (double)support * (double)(cj[c] - ci[c]);
                double r = degp[c] > 0 ? gain / degp[c] : 0.0;
                if (r > br) { br = r; best = c; }
            }
            if (best < 0) break;
            used[best] = 1; used_b += ccost[best];
            L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
        }
        run_arm("greedy-static2", &L, 9);
    }

    /* --- arm greedy-lookahead: beam(width 3) 탐색. train 총비용(재료화+eval)으로 평가.
     * 탐욕의 국소 최적(iteration 7 의 d=5 60.7% regret)을 겨냥한 처방. --- */
    {
        u64 s0 = ops;
        enum { BW = 3 };
        Lib beam[BW]; int nb = 1;
        u64 beam_cost[BW]; long beam_train[BW];
        beam[0].n = 0; beam_cost[0] = 0;
        beam_train[0] = eval_set(tr, &beam[0], NULL, NULL);
        Lib bestL = beam[0]; long bestTrain = beam_train[0];
        for (int round = 0; round < MAXLIB; round++) {
            Lib nb_lib[BW * MAXLIB]; long nb_train[BW * MAXLIB]; u64 nb_cost[BW * MAXLIB];
            int nn = 0;
            for (int b = 0; b < nb; b++) {
                int used_in[MAXC]; memset(used_in, 0, sizeof used_in);
                for (int x = 0; x < beam[b].n; x++)
                    for (int c = 0; c < ncand; c++)
                        if (ci[c] == beam[b].si[x] && cj[c] == beam[b].sj[x]) used_in[c] = 1;
                for (int c = 0; c < ncand; c++) {
                    if (used_in[c]) continue;
                    if (beam_cost[b] + ccost[c] > BUDGET) continue;
                    if (nn >= BW * MAXLIB) break;
                    Lib T = beam[b]; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                    u64 m0 = ops;
                    for (int x = 0; x < T.n; x++) mat_interval(lemma[T.si[x]][T.sj[x]], T.si[x], T.sj[x]);
                    u64 mc = ops - m0;
                    long ev = eval_set(tr, &T, NULL, NULL);
                    nb_lib[nn] = T; nb_cost[nn] = mc; nb_train[nn] = ev + (long)mc;
                    nn++;
                }
            }
            if (nn == 0) break;
            /* train 총비용 순 상위 BW 선택 */
            for (int i = 0; i < nn; i++)
                for (int j = i + 1; j < nn; j++)
                    if (nb_train[j] < nb_train[i]) {
                        long t = nb_train[i]; nb_train[i] = nb_train[j]; nb_train[j] = t;
                        Lib tl = nb_lib[i]; nb_lib[i] = nb_lib[j]; nb_lib[j] = tl;
                        u64 tc = nb_cost[i]; nb_cost[i] = nb_cost[j]; nb_cost[j] = tc;
                    }
            int keep = 0; long improved = 0;
            for (int i = 0; i < nn && keep < BW; i++) {
                beam[keep] = nb_lib[i]; beam_cost[keep] = nb_cost[i]; beam_train[keep] = nb_train[i];
                if (nb_train[i] < bestTrain) { bestTrain = nb_train[i]; bestL = nb_lib[i]; improved = 1; }
                keep++;
            }
            nb = keep;
            if (!improved) break;   /* train 총비용이 더 개선되지 않으면 정지 */
        }
        g_select[10] = ops - s0;
        run_arm("greedy-lookahead", &bestL, 10);
    }

    /* --- arm all (천장: 예산 무시) --- */
    {
        Lib L; L.n = 0;
        for (int c = 0; c < ncand; c++) { L.si[L.n] = ci[c]; L.sj[L.n] = cj[c]; L.n++; }
        run_arm("all", &L, 4);
    }
    printf("LS-LADDER seed=%d d=%d budget=%llu lib_greedy=%d lib_random=%d held_none=%ld held_greedy=%ld held_measured=%ld held_marginal=%ld held_structural=%ld held_static=%ld held_static2=%ld held_g_oracle=%ld held_lookahead=%ld held_random=%ld reduction=%.3f random_reduction=%.3f measured_margin=%.3f marginal_margin=%.3f\n",
           SEED, d, (unsigned long long)BUDGET, g_lib[1], g_lib[3], g_total[0], g_total[1], g_total[2], g_total[5], g_total[6], g_total[8], g_total[9], g_total[7], g_total[10], g_total[3],
           g_total[0] ? 1.0 - (double)g_total[1] / (double)g_total[0] : 0.0,
           g_total[0] ? 1.0 - (double)g_total[3] / (double)g_total[0] : 0.0,
           g_total[3] ? 1.0 - (double)g_total[2] / (double)g_total[3] : 0.0,
           g_total[3] ? 1.0 - (double)g_total[5] / (double)g_total[3] : 0.0);
    printf("LS-DONE\n");
    return 0;
}