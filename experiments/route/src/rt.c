/* rt.c — 0426: proof-state/route 후보 랭킹 (C축). 감사 지적 반영판.
 *
 * 수정: (1) 비중심 대각 LSQ → 중심화 릿지(음수 가중치 허용)
 *       (2) 특징 방향 정정: 이득 ∝ |Anc(x)|·|Desc(y)| 이므로 indeg(x)·outdeg(y) 사용
 *       (3) 팔별 독립 롤아웃(learned/static/rand/scramble/oracle 이 각자 그래프 사본에서 6스텝)
 * 라벨: 간선 추가 시 새로 생기는 도달 쌍 수(커널 BFS). 사전 등록: prereg-0424 §3.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 16
#define STEPS 6
#define K 8
#define NF 5

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static int reach_of(uint16_t *g) {
    int total = 0;
    for (int s = 0; s < N; s++) {
        uint16_t seen = (uint16_t)(1u << s), front = (uint16_t)(1u << s);
        while (front) {
            uint16_t next = 0;
            for (int v = 0; v < N; v++) if (front & (1u << v)) next |= g[v];
            front = (uint16_t)(next & ~seen);
            seen |= front;
        }
        total += __builtin_popcount((unsigned)seen) - 1;
    }
    return total;
}

static void build_graph(uint16_t *g, int seed) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(g, 0, sizeof(uint16_t) * N);
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && (int)(rnd() % 100) < 10) g[x] |= (uint16_t)(1u << y);
}

static int deg_out(uint16_t *g, int x) { return __builtin_popcount((unsigned)g[x]); }
static int deg_in(uint16_t *g, int y) {
    int d = 0; for (int x = 0; x < N; x++) if (g[x] & (1u << y)) d++;
    return d;
}
static int has_path2(uint16_t *g, int x, int y) {
    for (int z = 0; z < N; z++) if ((g[x] & (1u << z)) && (g[z] & (1u << y))) return 1;
    return 0;
}

static void feat(uint16_t *g, int x, int y, int idx, long *f) {
    f[0] = deg_in(g, x);      /* 조상 수 */
    f[1] = deg_out(g, y);     /* 자손 수 */
    f[2] = has_path2(g, x, y) ? 1 : 0;
    f[3] = (g[y] & (1u << x)) ? 1 : 0;
    f[4] = idx;
}

static void fit5(const long *syf, const long *sff, const long *sf, long sy, long n, long *w, long *b) {
    long nn = n ? n : 1;
    long mean_y = sy * 1024 / nn;
    for (int k = 0; k < NF; k++) {
        long mean_f = sf[k] * 1024 / nn;
        long sxx = sff[k] - (nn * mean_f * mean_f) / (1024L * 1024L);
        long sxy = syf[k] - (nn * mean_f * mean_y) / (1024L * 1024L);
        w[k] = (sxx > 0) ? (4096L * sxy) / (sxx + 64) : 0;
    }
    *b = mean_y / 1024;
    for (int k = 0; k < NF; k++) *b -= w[k] * (sf[k] * 1024 / nn) / (1024L * 1024L);
}

/* 후보 8개와 각 후보의 즉시 이득 */
static int cand(uint16_t *g, int tag, int xs[K], int ys[K], int gain[K]) {
    uint64_t st = rs;
    rs = 0x2545F4914F6CDD1DULL ^ ((uint64_t)tag * 0x9E3779B97F4A7C15ULL);
    int cx[N * N], cy[N * N], n = 0;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && !(g[x] & (1u << y))) { cx[n] = x; cy[n] = y; n++; }
    if (n < K) { rs = st; return 0; }
    for (int t = 0; t < K; t++) {
        int j = t + (int)(rnd() % (uint64_t)(n - t));
        int tx = cx[t], ty = cy[t]; cx[t] = cx[j]; cy[t] = cy[j]; cx[j] = tx; cy[j] = ty;
    }
    int base = reach_of(g);
    for (int t = 0; t < K; t++) {
        xs[t] = cx[t]; ys[t] = cy[t];
        g[cx[t]] |= (uint16_t)(1u << cy[t]);
        gain[t] = reach_of(g) - base;
        g[cx[t]] &= (uint16_t)~(1u << cy[t]);
    }
    rs = st;
    return 1;
}

int main(int argc, char **argv) {
    const char *emit = argc > 1 ? argv[1] : NULL;
    enum { MAXP = 8192 };
    static long ty[NF], tff[NF], tf[NF], py[MAXP], pf[MAXP][NF];
    memset(ty, 0, sizeof ty); memset(tff, 0, sizeof tff); memset(tf, 0, sizeof tf);
    long np = 0, sy = 0;

    /* 학습: 커널 이득 라벨 */
    uint16_t G[N];
    for (int w = 0; w < 5; w++) {
        build_graph(G, 71 + w);
        for (int st = 0; st < STEPS; st++) {
            int xs[K], ys[K], g[K];
            if (!cand(G, 7000 + w * 100 + st, xs, ys, g)) break;
            long bestg = -1; int bi = -1;
            for (int t = 0; t < K; t++) {
                long f[NF]; feat(G, xs[t], ys[t], t, f);
                for (int k = 0; k < NF; k++) { ty[k] += (long)g[t] * f[k]; tff[k] += f[k] * f[k]; tf[k] += f[k]; }
                sy += g[t];
                if (np < MAXP) { py[np] = g[t]; for (int k = 0; k < NF; k++) pf[np][k] = f[k]; }
                np++;
                if (g[t] > bestg) { bestg = g[t]; bi = t; }
            }
            if (bi >= 0) G[xs[bi]] |= (uint16_t)(1u << ys[bi]);
        }
    }
    long wv[NF], bias = 0;
    fit5(ty, tff, tf, sy, np, wv, &bias);
    long wsv[NF], sbias = 0;
    {
        static long sy2[NF], sff2[NF], sf2[NF];
        memset(sy2, 0, sizeof sy2); memset(sff2, 0, sizeof sff2); memset(sf2, 0, sizeof sf2);
        long n = np < MAXP ? np : MAXP;
        uint64_t sh = 0xD1B54A32D192ED03ULL;
        for (long a = n - 1; a > 0; a--) {
            sh ^= sh << 13; sh ^= sh >> 7; sh ^= sh << 17;
            long b = (long)(sh % (uint64_t)(a + 1));
            long tmp = py[a]; py[a] = py[b]; py[b] = tmp;
        }
        long syy = 0;
        for (long p = 0; p < n; p++) {
            syy += py[p];
            for (int k = 0; k < NF; k++) { sy2[k] += py[p] * pf[p][k]; sff2[k] += pf[p][k] * pf[p][k]; sf2[k] += pf[p][k]; }
        }
        fit5(sy2, sff2, sf2, syy, n, wsv, &sbias);
    }

    /* 평가: 팔별 독립 롤아웃 */
    long gsum[5] = { 0 };   /* learned, static, rand, scramble, oracle */
    uint16_t El[N], Snap[N];
    long emit_reach = 0;
    for (int w = 0; w < 5; w++) {
        for (int arm = 0; arm < 5; arm++) {
            build_graph(El, 81 + w);
            for (int st = 0; st < STEPS; st++) {
                int xs[K], ys[K], g[K];
                if (!cand(El, 8000 + w * 100 + st, xs, ys, g)) break;
                int bi = 0;
                if (arm == 4) {                 /* oracle */
                    for (int t = 1; t < K; t++) if (g[t] > g[bi]) bi = t;
                } else if (arm == 1) {          /* static: 열거 인덱스 최소 */
                    for (int t = 1; t < K; t++) if (xs[t] * N + ys[t] < xs[bi] * N + ys[bi]) bi = t;
                } else if (arm == 2) {          /* rand */
                    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17;
                    bi = (int)(rs % (uint64_t)K);
                } else {
                    long best = 0; int have = 0;
                    for (int t = 0; t < K; t++) {
                        long f[NF]; feat(El, xs[t], ys[t], t, f);
                        long sc = (arm == 0) ? bias : sbias;
                        for (int k = 0; k < NF; k++) sc += ((arm == 0) ? wv[k] : wsv[k]) * f[k];
                        if (!have || sc > best) { best = sc; bi = t; have = 1; }
                    }
                }
                gsum[arm] += g[bi];
                El[xs[bi]] |= (uint16_t)(1u << ys[bi]);
                if (arm == 0 && w == 0 && st == STEPS - 1) {
                    emit_reach = reach_of(El);
                    memcpy(Snap, El, sizeof Snap);   /* 방출 시점 그래프 스냅샷(이후 팔이 덮어쓴다) */
                }
            }
        }
    }

    printf("RT-FIXTURE N=%d train_worlds=5 test_worlds=5 steps=%d K=%d pairs=%ld\n", N, STEPS, K, np);
    printf("RT-WEIGHTS"); for (int k = 0; k < NF; k++) printf(" w%d=%ld", k + 1, wv[k]);
    printf(" bias=%ld (4096 scale, centered ridge)\n", bias);
    printf("RT-ARM learned=%ld static=%ld rand=%ld scramble=%ld oracle=%ld\n",
           gsum[0], gsum[1], gsum[2], gsum[3], gsum[4]);
    int c1 = (gsum[0] > gsum[1]) && (gsum[0] > gsum[2]) && (gsum[0] > gsum[3]);
    printf("RT-C1 %s learned 가 static·rand·scramble 을 모두 이긴다\n", c1 ? "PASS" : "FAIL");

    if (emit) {
        /* 랭커 추론 패리티용: 고정 픽스처 특징행 + 가중치 + 선택 (감사 지적 1.4 보강) */
        static long lp_feat[K][NF]; int lp_pick = -1; long lp_best = 0; int lp_have = 0;
        uint16_t Lf[N];
        build_graph(Lf, 81);
        int xs[K], ys[K], g[K];
        if (cand(Lf, 8000, xs, ys, g)) {
            for (int t = 0; t < K; t++) {
                long f[NF]; feat(Lf, xs[t], ys[t], t, f);
                for (int k = 0; k < NF; k++) lp_feat[t][k] = f[k];
                long sc = bias;
                for (int k = 0; k < NF; k++) sc += wv[k] * f[k];
                if (!lp_have || sc > lp_best) { lp_best = sc; lp_pick = t; lp_have = 1; }
            }
        }
        FILE *f = fopen(emit, "w");
        if (!f) { printf("RT-EMIT-FAIL\n"); return 1; }
        fprintf(f, "(define rt-w (list");
        for (int k = 0; k < NF; k++) fprintf(f, " %ld", wv[k]);
        fprintf(f, "))\n(define rt-bias %ld)\n(define rt-feats (list", bias);
        for (int t = 0; t < K; t++) {
            fprintf(f, " (list");
            for (int k = 0; k < NF; k++) fprintf(f, " %ld", lp_feat[t][k]);
            fprintf(f, ")");
        }
        fprintf(f, "))\n(define rt-pick %d)\n", lp_pick);
        fprintf(f, ";; route 상태\n(define rt-adj (list");
        for (int x = 0; x < N; x++) {
            fprintf(f, " (list");
            for (int y = 0; y < N; y++) fprintf(f, " %d", (Snap[x] >> y) & 1);
            fprintf(f, ")");
        }
        fprintf(f, "))\n(define rt-expect %ld)\n", emit_reach);
        fclose(f);
        printf("RT-EMIT reach=%ld -> %s\n", emit_reach, emit);
    }
    printf("RT-DONE\n");
    return 0;
}
