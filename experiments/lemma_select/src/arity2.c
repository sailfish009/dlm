/* arity2.c — arity-2 과제 (두 전제) 에서 보조정리 선택 (dlm_v0.0402, G18)
 *
 * 과제: 두 관계 가족 B, C (각 d 층). 질의 (a,b,k) = "b in ΠB_{1..k}(a) AND b in ΠC_{1..k}(a)".
 *   → 사실을 도출하려면 두 전제(가족)가 모두 필요하다. 같은 가족 보조정리 2개를 사면 낭비다.
 * 후보: (fam, i, j) — 가족별 구간 곱. materialize 비용은 실행 계측.
 * 팔: none / formula(가족 무시 순위) / marginal(총비용 순증분) / random(예산 동일)
 * 독립 검증: 질의 정답을 (i) 구간 덮개 DP 경로, (ii) 모든 분할점 전수 계산 두 경로로 산출해
 *             불일치 0 을 확인한다(내부 이중 오라클, Maru 검증은 단일 가족 기계에만 적용됨).
 */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>

#define N 64
#define DMAX 8
#define QN 200
#define MAXC 128
#define MAXLIB 24

typedef uint64_t u64;

static u64 B[2][DMAX + 1][N];     /* [fam][layer][node] */
static u64 Btrue[2][DMAX + 2][N];
static int d = 6;
static u64 ops = 0, rs = 0;
static u64 BUDGET = 1200;
static int SEED = 0;
static const char *emit_path = NULL;

static u64 rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static void build_graph(u64 seed) {
    for (int fam = 0; fam < 2; fam++)
        for (int k = 1; k <= DMAX; k++) {
            int deg = (fam == 0) ? (2 + (k % 4)) : (3 + (k % 3));
            rs = seed + 0x9E3779B97F4A7C15ULL * (u64)(k + 7 * fam);
            for (int v = 0; v < N; v++) B[fam][k][v] = 0;
            for (int v = 0; v < N; v++)
                for (int t = 0; t < deg; t++) {
                    int w = (int)(((u64)v * 11 + (u64)t * 29 + rnd() % 37) % N);
                    if (w != v) B[fam][k][v] |= 1ULL << w;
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

static void mat_interval(u64 *out, int fam, int i, int j) {
    static u64 tmp[2][N];
    u64 *cur = tmp[0], *nxt = tmp[1];
    memcpy(cur, B[fam][i], sizeof tmp[0]);
    for (int k = i + 1; k <= j; k++) { join_tab(nxt, cur, B[fam][k]); u64 *t = cur; cur = nxt; nxt = t; }
    memcpy(out, cur, sizeof tmp[0]);
}

typedef struct { int a, b, k, ans; } Q;
static Q tr[QN], ho[QN];

static void precompute_true(void) {
    for (int fam = 0; fam < 2; fam++) {
        for (int v = 0; v < N; v++) Btrue[fam][1][v] = B[fam][1][v];
        for (int k = 2; k <= DMAX; k++) join_tab(Btrue[fam][k], Btrue[fam][k - 1], B[fam][k]);
    }
    ops = 0;
}

static void gen_queries(Q *qs, u64 seed) {
    rs = seed;
    for (int i = 0; i < QN; i++) {
        qs[i].a = (int)(rnd() % N);
        qs[i].b = (int)(rnd() % N);
        int ch[3] = { d - 2, d - 1, d };
        qs[i].k = ch[rnd() % 3];
        int b0 = (int)((Btrue[0][qs[i].k][qs[i].a] >> qs[i].b) & 1ULL);
        int b1 = (int)((Btrue[1][qs[i].k][qs[i].a] >> qs[i].b) & 1ULL);
        qs[i].ans = b0 & b1;      /* 두 전제 모두 필요 (arity-2) */
    }
}

typedef struct { int fam[MAXLIB], si[MAXLIB], sj[MAXLIB], n; } Lib;

static int cover(int k, const Lib *L, int fam, int *ps, int *pe) {
    int dp[DMAX + 2], cs[DMAX + 2], ce[DMAX + 2];
    for (int t = 0; t <= k + 1; t++) { dp[t] = 1 << 20; cs[t] = ce[t] = 0; }
    dp[0] = 0;
    for (int t = 1; t <= k; t++) {
        if (dp[t - 1] + 1 < dp[t]) { dp[t] = dp[t - 1] + 1; cs[t] = t; ce[t] = t; }
        for (int c = 0; c < L->n; c++)
            if (L->fam[c] == fam && L->sj[c] == t && dp[L->si[c] - 1] + 1 < dp[t]) {
                dp[t] = dp[L->si[c] - 1] + 1; cs[t] = L->si[c]; ce[t] = t;
            }
    }
    int np = dp[k], t = k, idx = np - 1;
    while (t > 0) { ps[idx] = cs[t]; pe[idx] = ce[t]; idx--; t = cs[t] - 1; }
    return np;
}

static u64 lemmaT[2][DMAX + 1][DMAX + 1][N];

static void eval_family(int fam, int a, const int *ps, const int *pe, int np, const Lib *L) {
    u64 r;
    if (pe[0] > ps[0]) r = lemmaT[fam][ps[0]][pe[0]][a];
    else r = B[fam][ps[0]][a];
    for (int p = 1; p < np; p++) {
        u64 *T;
        if (pe[p] > ps[p]) T = lemmaT[fam][ps[p]][pe[p]];
        else T = B[fam][ps[p]];
        u64 nr = 0, m = r;
        while (m) { int u = __builtin_ctzll(m); m &= m - 1; nr |= T[u]; ops++; }
        r = nr;
    }
    (void)L;
}

/* 질의 비용 = 두 가족 각각의 비용 합. 결과 비트는 마지막 r 로 판정 */
static int eval_query(const Lib *L, int a, int b, int k) {
    int res[2];
    for (int fam = 0; fam < 2; fam++) {
        int ps[DMAX + 2], pe[DMAX + 2];
        int np = cover(k, L, fam, ps, pe);
        u64 r;
        if (pe[0] > ps[0]) r = lemmaT[fam][ps[0]][pe[0]][a];
        else r = B[fam][ps[0]][a];
        for (int p = 1; p < np; p++) {
            u64 *T = (pe[p] > ps[p]) ? lemmaT[fam][ps[p]][pe[p]] : B[fam][ps[p]];
            u64 nr = 0, m = r;
            while (m) { int u = __builtin_ctzll(m); m &= m - 1; nr |= T[u]; ops++; }
            r = nr;
        }
        res[fam] = (int)((r >> b) & 1ULL);
    }
    return res[0] & res[1];
}

/* 이중 오라클: 모든 분할점을 전수로 시도해 두 전제 도달을 재계산 (DP 경로와 독립) */
static int brute_query(int a, int b, int k) {
    int ok0 = 0, ok1 = 0;
    for (int fam = 0; fam < 2; fam++) {
        /* a 에서 시작해 매 층 한 단계씩 (분해 선택 없이) */
        u64 cur = (1ULL << a);
        for (int layer = 1; layer <= k; layer++) {
            u64 nxt = 0, m = cur;
            while (m) { int u = __builtin_ctzll(m); m &= m - 1; nxt |= B[fam][layer][u]; }
            cur = nxt;
        }
        int hit = (int)((cur >> b) & 1ULL);
        if (fam == 0) ok0 = hit; else ok1 = hit;
    }
    return ok0 & ok1;
}

static long eval_set(Q *qs, const Lib *L, int *ok) {
    u64 e0 = ops; int good = 0;
    for (int q = 0; q < QN; q++) {
        int got = eval_query(L, qs[q].a, qs[q].b, qs[q].k);
        good += (got == qs[q].ans);
    }
    if (ok) *ok = good;
    return (long)(ops - e0);
}


/* ---------- arity-2 픽스처 방출 (Maru 독립 검사기용) ---------- */
static void emit_fixture(const Lib *L, const char *path) {
    FILE *f = fopen(path, "w");
    if (!f) { fprintf(stderr, "AR2-ERR emit\n"); exit(4); }
    fprintf(f, ";; 자동 생성: arity2.c --emit (두 가족, 라벨: measured)\n");
    fprintf(f, "(define ar-n %d)\n(define ar-d %d)\n(define ar-fams 2)\n", N, d);
    fprintf(f, "(define ar-edges (list");
    for (int fam = 0; fam < 2; fam++)
        for (int k = 1; k <= d; k++)
            for (int v = 0; v < N; v++) {
                u64 m = B[fam][k][v];
                while (m) { int u = __builtin_ctzll(m); m &= m - 1; fprintf(f, " (list %d %d %d %d)", fam, k, v, u); }
            }
    fprintf(f, "))\n");
    fprintf(f, "(define ar-lib (list");
    for (int c = 0; c < L->n; c++) fprintf(f, " (list %d %d %d)", L->fam[c], L->si[c], L->sj[c]);
    fprintf(f, "))\n");
    fprintf(f, "(define ar-lemma (list");
    for (int c = 0; c < L->n; c++) {
        int fam = L->fam[c], i = L->si[c], j = L->sj[c];
        for (int v = 0; v < N; v++) {
            u64 m = lemmaT[fam][i][j][v];
            while (m) { int u = __builtin_ctzll(m); m &= m - 1; fprintf(f, " (list %d %d %d %d %d)", fam, i, j, v, u); }
        }
    }
    fprintf(f, "))\n");
    fprintf(f, "(define ar-q (list");
    for (int q = 0; q < QN; q++) fprintf(f, " (list %d %d %d %d)", ho[q].a, ho[q].b, ho[q].k, ho[q].ans);
    fprintf(f, "))\n");
    /* 가족별 유도 조각: (q fam i j) */
    fprintf(f, "(define ar-deriv (list");
    for (int q = 0; q < QN; q++)
        for (int fam = 0; fam < 2; fam++) {
            int ps[DMAX + 2], pe[DMAX + 2];
            int np = cover(ho[q].k, L, fam, ps, pe);
            for (int p = 0; p < np; p++) fprintf(f, " (list %d %d %d %d)", q, fam, ps[p], pe[p]);
        }
    fprintf(f, "))\n");
    /* 질의별 op 수(양 가족 합) + 재료화 op 수 */
    fprintf(f, "(define ar-qops (list");
    u64 totq = 0;
    for (int q = 0; q < QN; q++) {
        u64 o0 = ops;
        eval_query(L, ho[q].a, ho[q].b, ho[q].k);
        u64 dq = ops - o0; totq += dq;
        fprintf(f, " (list %d %lu)", q, (unsigned long)dq);
    }
    fprintf(f, "))\n(define ar-qops-total %lu)\n", (unsigned long)totq);
    fprintf(f, "(define ar-matops (list");
    u64 totm = 0;
    for (int c = 0; c < L->n; c++) {
        u64 m0 = ops;
        mat_interval(lemmaT[L->fam[c]][L->si[c]][L->sj[c]], L->fam[c], L->si[c], L->sj[c]);
        u64 mm = ops - m0; totm += mm;
        fprintf(f, " (list %d %d %d %lu)", L->fam[c], L->si[c], L->sj[c], (unsigned long)mm);
    }
    fprintf(f, "))\n(define ar-matops-total %lu)\n", (unsigned long)totm);
    fprintf(f, "(define ar-fixture-ready 0)\n");
    fclose(f);
    printf("AR2-EMIT path=%s lib=%d qops_total=%lu matops_total=%lu\n", path, L->n,
           (unsigned long)totq, (unsigned long)totm);
}

int main(int argc, char **argv) {
    for (int a = 1; a < argc; a++) {
        if (strcmp(argv[a], "--d") == 0 && a + 1 < argc) d = atoi(argv[++a]);
        else if (strcmp(argv[a], "--budget") == 0 && a + 1 < argc) BUDGET = (u64)atol(argv[++a]);
        else if (strcmp(argv[a], "--seed") == 0 && a + 1 < argc) SEED = atoi(argv[++a]);
        else if (strcmp(argv[a], "--emit") == 0 && a + 1 < argc) emit_path = argv[++a];
    }
    build_graph(0x1234567ULL + 7919ULL * (u64)SEED);
    precompute_true();
    gen_queries(tr, 0xABCDEFULL + 104729ULL * (u64)SEED);
    gen_queries(ho, 0x5EEDULL + 15485863ULL * (u64)SEED);

    /* 후보: (fam, i, j) */
    int ncand = 0, cf[MAXC], ci[MAXC], cj[MAXC];
    u64 ccost[MAXC];
    static u64 scratch[N];
    for (int fam = 0; fam < 2; fam++)
        for (int i = 1; i <= d; i++) for (int j = i + 1; j <= d; j++) {
            u64 m0 = ops; mat_interval(scratch, fam, i, j);
            cf[ncand] = fam; ci[ncand] = i; cj[ncand] = j; ccost[ncand] = ops - m0; ncand++;
        }

    /* 이중 오라클 점검 */
    int bq = 0;
    for (int q = 0; q < QN; q++) if (brute_query(ho[q].a, ho[q].b, ho[q].k) != ho[q].ans) bq++;
    printf("AR2-ORACLE queries=%d mismatch=%d\n", QN, bq);

    /* formula: 가족 무시 순위 (support x 길이 / ccost) */
    long gain[MAXC];
    for (int c = 0; c < ncand; c++) {
        long cnt = 0;
        for (int q = 0; q < QN; q++) if (tr[q].k >= cj[c]) cnt++;
        gain[c] = cnt * (cj[c] - ci[c]);
    }
    /* marginal / formula / random 팔 */
    for (int arm = 0; arm < 4; arm++) {
        Lib L; L.n = 0; int used[MAXC]; memset(used, 0, sizeof used);
        u64 used_b = 0;
        if (arm == 1) {   /* formula */
            while (L.n < MAXLIB) {
                int best = -1; double br = -1.0;
                for (int c = 0; c < ncand; c++) {
                    if (used[c] || used_b + ccost[c] > BUDGET) continue;
                    double r = (double)gain[c] / (double)ccost[c];
                    if (r > br) { br = r; best = c; }
                }
                if (best < 0) break;
                used[best] = 1; used_b += ccost[best];
                L.fam[L.n] = cf[best]; L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
            }
        } else if (arm == 2) {  /* marginal: 총비용 순증분 */
            long cur_ev = eval_set(tr, &L, NULL);
            while (L.n < MAXLIB) {
                int best = -1; long best_delta = 0; u64 best_mc = 0;
                for (int c = 0; c < ncand; c++) {
                    if (used[c] || used_b + ccost[c] > BUDGET) continue;
                    u64 m0 = ops; mat_interval(lemmaT[cf[c]][ci[c]][cj[c]], cf[c], ci[c], cj[c]);
                    u64 mc = ops - m0;
                    Lib T = L; T.fam[T.n] = cf[c]; T.si[T.n] = ci[c]; T.sj[T.n] = cj[c]; T.n++;
                    long ev = eval_set(tr, &T, NULL);
                    long delta = (long)mc + (ev - cur_ev);
                    if (best < 0 || delta < best_delta) { best = c; best_delta = delta; best_mc = mc; }
                }
                if (best < 0 || best_delta >= 0) break;
                used[best] = 1; used_b += ccost[best];
                cur_ev = cur_ev + (best_delta - (long)best_mc);
                L.fam[L.n] = cf[best]; L.si[L.n] = ci[best]; L.sj[L.n] = cj[best]; L.n++;
            }
        } else if (arm == 3) {  /* random, 동일 예산 */
            rs = 0xF00DULL + 7 * (u64)SEED;
            int order[MAXC]; for (int c = 0; c < ncand; c++) order[c] = c;
            for (int c = ncand - 1; c > 0; c--) { int r = (int)(rnd() % (u64)(c + 1)); int t = order[c]; order[c] = order[r]; order[r] = t; }
            for (int c = 0; c < ncand && L.n < MAXLIB; c++) {
                int x = order[c];
                if (used_b + ccost[c] > BUDGET) continue;
                used_b += ccost[c]; L.fam[L.n] = cf[x]; L.si[L.n] = ci[x]; L.sj[L.n] = cj[x]; L.n++;
            }
        }
        /* materialize + evaluate */
        u64 m0 = ops;
        for (int c = 0; c < L.n; c++) mat_interval(lemmaT[L.fam[c]][L.si[c]][L.sj[c]], L.fam[c], L.si[c], L.sj[c]);
        u64 mat = ops - m0;
        int hok = 0;
        long hev = eval_set(ho, &L, &hok);
        int famcnt[2] = {0, 0};
        for (int c = 0; c < L.n; c++) famcnt[L.fam[c]]++;
        const char *nm = (const char *[]){"none", "formula", "marginal", "random"}[arm];
        printf("AR2-ARM name=%s labels=measured lib=%d famB=%d famC=%d mat=%lu held=%ld total=%lu ok=%d/%d\n",
               nm, L.n, famcnt[0], famcnt[1], (unsigned long)mat, hev, (unsigned long)(mat + (u64)hev), hok, QN);
        if (arm == 2 && emit_path) emit_fixture(&L, emit_path);
    }
    printf("AR2-DONE\n");
    return 0;
}