/* hr.c — 0422a: 규모·예산 headroom 선측정 (비NN).
 *
 * 0421 리뷰 지적: N=8, m=8 매칭 축 피복에서 **활성 정의역이 소진**되어 pe=0 이 룩업으로도 성립한다.
 * 일반화 주장은 m < N 구간에서만 검증된다. 그리고 N=8 에서는 O(N) 피복과 O(log|H|) 능동 질의의
 * 복잡도 차이가 겹쳐 학습기 headroom 이 닫힌다.
 *
 * 이 실험:
 *   (1) 정의역 소진 계측: m 별 미관측 활성 엔티티 수(unobs_active)와 pe 를 함께 출력.
 *   (2) N=8 과 N=32 에서 m ∈ {2,3,4,6,8,12} (m << N) 비교.
 *   (3) 팔 4종: iid, cover_match(술어 인자 축 = 출처), cover_other(대상), halving(정확 버전공간 이분할).
 *   (4) 비용: pre_ops(후보·분할 평가 횟수), query_ops(=m), 총계. exact halving 이 CPU 예산을
 *       초과하는 구간이 있는지 확인한다.
 *
 * 사전 등록 게이트:
 *   H1 미관측 활성>0 인 셀에서만 일반화 주장이 유효(소진 셀은 별도 표기).
 *   H2 m << N 에서 halving 이 cover_match 보다 낮은 pe 를 낸다(능동 질의의 실재 headroom).
 *   H3 halving 의 pre_ops 가 예산(HR_PRE_BUDGET)을 초과하는 셀이 존재한다(저비용 근사의 정당한 구간).
 *   H4 N=8 과 N=32 에서 같은 방향이 유지된다(규모 의존성 기록).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#ifndef N
#define N 8
#endif
#define MAXE (N * N)
#define MAXOBS 64
#define MAXCAND 2048
#define MAXATOM 128
#define HR_PRE_BUDGET 200000L   /* 세계 1개당 pre_ops 예산(고정 상수) */

static uint8_t E[MAXE];
static int deg_out[N], deg_in[N], deg_tot[N];
static int blocked[N];

enum { G_UNIFORM = 0, G_HUB = 1, NG = 2 };
enum { P_IID = 0, P_MATCH = 1, P_OTHER = 2, P_HALV = 3, NP = 4 };
static const char *pn[NP] = { "iid", "cover_match", "cover_other", "halving" };

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static long g_pre_ops = 0;          /* 후보/분할 평가 누적 */

/* ---------- 그래프 ---------- */
static void build_world(int seed, int graph, int s) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(E, 0, sizeof E);
    memset(deg_out, 0, sizeof deg_out);
    memset(deg_in, 0, sizeof deg_in);
    memset(deg_tot, 0, sizeof deg_tot);
    int hub1 = (int)(rnd() % N), hub2 = (int)(rnd() % N);
    if (hub2 == hub1) hub2 = (hub1 + 1) % N;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (x == y) continue;
            int p = (graph == G_HUB) ? ((x == hub1 || x == hub2) ? 80 : 25) : 45;
            if ((int)(rnd() % 100) < p) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
        }
    for (int x = 0; x < N; x++) blocked[x] = (x < s);
    for (int x = 0; x < N; x++)   /* 술어 인자 축 = 출처. 차단 노드에 진출 간선 보정 */
        if (blocked[x] && deg_out[x] == 0) {
            int y = (x + 1) % N;
            if (!E[x * N + y]) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
        }
    for (int x = 0; x < N; x++) deg_tot[x] = deg_out[x] + deg_in[x];
}

/* ---------- 후보(단항 술어 + 임계) ---------- */
typedef struct { uint32_t mask; int lits; } Cand;
static Cand cand[MAXCAND];
static int ncand;

static uint32_t full_mask(void) { return (N >= 32) ? 0xFFFFFFFFu : ((1u << N) - 1u); }

static void push(uint32_t m, int lits) {
    m &= full_mask();
    for (int i = 0; i < ncand; i++) if (cand[i].mask == m) return;
    if (ncand < MAXCAND) { cand[ncand].mask = m; cand[ncand].lits = lits; ncand++; }
}
static uint32_t mk(int (*f)(int)) { uint32_t m = 0; for (int x = 0; x < N; x++) if (f(x)) m |= 1u << x; return m; }
static int f_idlt(int x) { static int k = 0; return x < k; }
static int f_m2(int x) { return x % 2 == 0; }

static void build_cands(void) {
    ncand = 0;
    for (int k = 1; k < N; k++) {                  /* id<k 패밀리(정답 포함) */
        uint32_t m = 0;
        for (int x = 0; x < N; x++) if (x < k) m |= 1u << x;
        push(m, 1); push(~m, 1);
    }
    push(mk(f_m2), 1); push(~mk(f_m2) & full_mask(), 1);
    int ts[4] = { 1, 2, 3, 4 };
    for (int i = 0; i < 4; i++) {
        int t = ts[i];
        uint32_t m = 0;
        for (int x = 0; x < N; x++) if (deg_in[x] >= t) m |= 1u << x;
        push(m, 1); push(~m & full_mask(), 1);
        m = 0; for (int x = 0; x < N; x++) if (deg_out[x] >= t) m |= 1u << x;
        push(m, 1); push(~m & full_mask(), 1);
    }
    (void)f_idlt;
}

/* ---------- 관측 ---------- */
typedef struct { int ep[MAXOBS], neg[MAXOBS], n; } Obs;

static int consistent(uint32_t m, const Obs *o) {
    for (int i = 0; i < o->n; i++) {
        int b = (m >> o->ep[i]) & 1u;
        g_pre_ops++;
        if (o->neg[i] && !b) return 0;
        if (!o->neg[i] && b) return 0;
    }
    return 1;
}

/* 일관 후보 집합(원장) */
static int hidx[MAXCAND], nh;
static void filter_h(const Obs *o) {
    nh = 0;
    for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask, o)) hidx[nh++] = i;
}

/* 선택: 일관 후보 중 (lits, 배제 엣지 최대) — 0421 과 같은 고정 사전 */
static int excluded(uint32_t m) {
    int n = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && ((m >> (p / N)) & 1u)) n++;
    return n;
}
static uint32_t pick_mask(const Obs *o) {
    filter_h(o);
    if (!nh) return 0;
    uint32_t best = cand[hidx[0]].mask;
    int bestl = cand[hidx[0]].lits, bestex = excluded(best);
    for (int k = 1; k < nh; k++) {
        uint32_t m = cand[hidx[k]].mask;
        int l = cand[hidx[k]].lits, ex = excluded(m);
        if (l < bestl || (l == bestl && ex > bestex)) { best = m; bestl = l; bestex = ex; }
    }
    return best;
}

static long pe_of(uint32_t m) {
    long pe = 0;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            int pred = !((m >> x) & 1u);
            int tr = !blocked[x];
            if (pred != tr) pe++;
        }
    return pe;
}

/* m 건 표집: iid / cover_match(출처) / cover_other(대상) */
static void sample(Obs *o, int proto, int m) {
    memset(o, 0, sizeof *o);
    int idx[MAXE], ne = 0;
    for (int p = 0; p < N * N; p++) if (E[p]) idx[ne++] = p;
    for (int i = ne - 1; i > 0; i--) { int j = (int)(rnd() % (uint64_t)(i + 1)); int t = idx[i]; idx[i] = idx[j]; idx[j] = t; }
    int take = m < ne ? m : ne;
    if (proto == P_IID) {
        for (int i = 0; i < take; i++) { o->ep[o->n] = idx[i] / N; o->neg[o->n] = blocked[idx[i] / N]; o->n++; }
        return;
    }
    int used[N], picked[MAXE];
    memset(used, 0, sizeof used); memset(picked, 0, sizeof picked);
    int i = 0;
    while (o->n < take && i < ne) {
        int key = (proto == P_MATCH) ? (idx[i] / N) : (idx[i] % N);
        if (!used[key]) {
            used[key] = 1; picked[i] = 1;
            o->ep[o->n] = idx[i] / N; o->neg[o->n] = blocked[idx[i] / N]; o->n++;
        }
        i++;
    }
    i = 0;
    while (o->n < take && i < ne) {
        if (!picked[i]) { picked[i] = 1; o->ep[o->n] = idx[i] / N; o->neg[o->n] = blocked[idx[i] / N]; o->n++; }
        i++;
    }
}

/* 정확 버전공간 이분할: H 를 가장 균등하게 나누는 간선을 고른다 */
static void halving(Obs *o, int m) {
    memset(o, 0, sizeof *o);
    filter_h(o);                       /* H = 전체 후보 */
    for (int step = 0; step < m && nh > 1; step++) {
        int best_e = -1, best_score = -1;
        for (int p = 0; p < N * N; p++) {
            if (!E[p]) continue;
            int c1 = 0;
            for (int k = 0; k < nh; k++) { g_pre_ops++; c1 += (int)((cand[hidx[k]].mask >> (p / N)) & 1u); }
            int c0 = nh - c1;
            int score = c1 < c0 ? c1 : c0;
            if (score > best_score) { best_score = score; best_e = p; }
        }
        if (best_e < 0) break;
        o->ep[o->n] = best_e / N; o->neg[o->n] = blocked[best_e / N]; o->n++;
        filter_h(o);
    }
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    int ms[6] = { 2, 3, 4, 6, 8, 12 };
    int nms = 6;
    for (int i = 0; i < nms; i++) if (ms[i] > N) nms = i;
    int s_class = N / 4 > 0 ? N / 4 : 1;

    static long pe[NG][NP][6], pre[NG][NP][6], unobs[NG][6], pe_naive[NG][6];
    memset(pe, 0, sizeof pe); memset(pre, 0, sizeof pre);
    memset(unobs, 0, sizeof unobs); memset(pe_naive, 0, sizeof pe_naive);

    for (int g = 0; g < NG; g++)
        for (int w = 0; w < worlds; w++) {
            build_world(501 + w * 7, g, s_class);
            build_cands();
            for (int mi = 0; mi < nms; mi++) {
                int m = ms[mi];
                /* 미관측 활성 엔티티 수(매칭 축 피복 기준) */
                Obs o;
                sample(&o, P_MATCH, m);
                int seen[N]; memset(seen, 0, sizeof seen);
                for (int i = 0; i < o.n; i++) seen[o.ep[i]] = 1;
                int un = 0;
                for (int x = 0; x < N; x++) if (deg_out[x] > 0 && !seen[x]) un++;
                unobs[g][mi] += un;
                /* 팔 3종(표집) */
                const int arms[3] = { P_IID, P_MATCH, P_OTHER };
                for (int a = 0; a < 3; a++) {
                    Obs oo;
                    sample(&oo, arms[a], m);
                    g_pre_ops = 0;
                    uint32_t mk2 = pick_mask(&oo);
                    long p = pe_of(mk2);
                    pe[g][arms[a]][mi] += p;
                    pre[g][arms[a]][mi] += g_pre_ops;
                }
                /* halving */
                Obs oh;
                g_pre_ops = 0;
                halving(&oh, m);
                uint32_t mh = pick_mask(&oh);
                pe[g][P_HALV][mi] += pe_of(mh);
                pre[g][P_HALV][mi] += g_pre_ops;
                /* 룩업 하한: 관측된 엔티티만 라벨, 미관측은 '차단 아님' */
                uint32_t lut = 0;
                for (int i = 0; i < o.n; i++) if (o.neg[i]) lut |= 1u << o.ep[i];
                pe_naive[g][mi] += pe_of(lut);
            }
        }

    printf("HR-FIXTURE N=%d worlds=%d graphs=2 class=id<%d ms=", N, worlds, s_class);
    for (int i = 0; i < nms; i++) printf("%d%s", ms[i], i + 1 < nms ? "," : "\n");

    for (int g = 0; g < NG; g++) {
        printf("HR-ROW graph=%s", g == G_UNIFORM ? "uniform" : "hub");
        for (int mi = 0; mi < nms; mi++) printf(" m%d_unobs=%ld", ms[mi], unobs[g][mi]);
        printf("\n");
        for (int a = 0; a < NP; a++) {
            printf("HR-PE graph=%s arm=%-11s", g == G_UNIFORM ? "uniform" : "hub", pn[a]);
            for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pe[g][a][mi]);
            printf("\n");
            printf("HR-PRE graph=%s arm=%-11s", g == G_UNIFORM ? "uniform" : "hub", pn[a]);
            for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pre[g][a][mi]);
            printf("\n");
        }
        printf("HR-PE graph=%s arm=%-11s", g == G_UNIFORM ? "uniform" : "hub", "lut(naive)");
        for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pe_naive[g][mi]);
        printf("\n");
    }

    /* 게이트 */
    {
        int h1 = 1, h2 = 1, h2s = 1, h3 = 0, h4 = 1;
        long maxpw = 0;
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < nms; mi++)
                if (pre[g][P_HALV][mi] > maxpw) maxpw = pre[g][P_HALV][mi];
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < nms; mi++) {
                if (ms[mi] < N && unobs[g][mi] == 0) h1 = 0;          /* m<N 인데 소진되면 계측 오류 */
                if (ms[mi] >= 3 && ms[mi] <= N / 2 && !(pe[g][P_HALV][mi] < pe[g][P_MATCH][mi])) h2 = 0;
                if (ms[mi] >= 4 && !(pe[g][P_HALV][mi] < pe[g][P_MATCH][mi])) h2s = 0;
                if (pre[g][P_HALV][mi] / (worlds ? worlds : 1) > HR_PRE_BUDGET) h3 = 1;  /* 세계당 예산 초과 */
            }
        /* H4: 두 그래프에서 (halving - cover_match) 부호가 같은가 (m>=4) */
        for (int mi = 0; mi < nms; mi++) {
            if (ms[mi] < 4) continue;
            int s0 = pe[0][P_HALV][mi] < pe[0][P_MATCH][mi];
            int s1 = pe[1][P_HALV][mi] < pe[1][P_MATCH][mi];
            if (s0 != s1) h4 = 0;
        }
        printf("HR-H1 %s m<N 셀에서 미관측 활성>0 (일반화 측정 가능)\n", h1 ? "PASS" : "FAIL");
        printf("HR-H2 %s m∈[3,N/2] 에서 halving < cover_match\n", h2 ? "PASS" : "FAIL");
        printf("HR-H2S %s m>=4 에서 halving < cover_match (전 셀)\n", h2s ? "PASS" : "FAIL");
        printf("HR-H3 %s exact halving 세계당 pre_ops 최대 %ld/%d = %ld (예산 %ld, %ld.%02ldx)\n",
               h3 ? "PASS" : "FAIL", maxpw, worlds, maxpw / (worlds ? worlds : 1), HR_PRE_BUDGET,
               (maxpw / (worlds ? worlds : 1)) / HR_PRE_BUDGET,
               ((maxpw / (worlds ? worlds : 1)) % HR_PRE_BUDGET) * 100 / HR_PRE_BUDGET);
        printf("HR-H4 %s N=%d 에서 m>=4 두 그래프 방향 일치\n", h4 ? "PASS" : "FAIL", N);
    }
    printf("HR-DONE\n");
    return 0;
}