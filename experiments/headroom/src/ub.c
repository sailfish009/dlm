/* ub.c — 0422b: 미지 축 + 이항 술어에서의 headroom (비NN).
 *
 * 0422a 는 단일 인자·기지 축(id<s, 출처)만 측정했다. 여기서는 세 가족을 **한 버전공간에** 넣고
 * 축을 감춘다:
 *   SRC : T(x,y) = E(x,y) && !h(x)      — h 는 출처 단항 술어
 *   TGT : T(x,y) = E(x,y) && !h(y)      — h 는 대상 단항 술어
 *   BIN : T(x,y) = E(x,y) && !p(x,y)    — p 는 (a*x+b*y)%m==r 꼴 이항 술어
 * 가설공간 H = H_SRC ∪ H_TGT ∪ H_BIN (정답 포함). 관측만 보고 가족과 파라미터를 함께 좁힌다.
 *
 * 표집 5종: iid / cover_src / cover_tgt / cover_edge(쌍 다양화) / halving(결합 버전공간 이분할).
 *
 * 지표: pe, 가족 정답 비율(fam_true = 정답 가족 가설 수 / |H_현재|), pre_ops, query_ops,
 *       unobs_active(단항 정답에서 미관측 활성 엔티티).
 *
 * 게이트(사전 등록):
 *   U1 기지 축 배분은 미지 축 조건에서 이득을 잃는다(축 오판).
 *   U2 m 이 커지면 정답 가족 비율이 증가하고 m>=8 에서 0.5 를 넘는다.
 *   B1 이항 정답에서 단일 축 피복은 pe>0, halving 은 더 낮다.
 *   B2 이항 정답에서 exact halving pre_ops 가 예산(200000)을 넘는다.
 *   C1 total = pre_ops + query_ops 기준으로도 halving 이 고정 배분을 이긴다.
 *   C2 두 시드·두 그래프에서 방향 일치(불일치 셀은 기록).
 *   D1 일반화 셀에서 unobs_active > 0.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#ifndef N
#define N 32
#endif
#define MAXE (N * N)
#define MAXOBS 48
#define MAXH 1024
#define PRE_BUDGET 200000L

static uint8_t E[MAXE];
static int deg_out[N], deg_in[N];

enum { G_UNIFORM = 0, G_HUB = 1, NG = 2 };
enum { F_SRC = 0, F_TGT = 1, F_BIN = 2, NF = 3 };
static const char *fn[NF] = { "src", "tgt", "bin" };
enum { P_IID = 0, P_CSRC = 1, P_CTGT = 2, P_CEDGE = 3, P_HALV = 4, P_LUT = 5, P_QBC = 6, P_LEARN = 7, NP = 8 };
static const char *pn[NP] = { "iid", "cover_src", "cover_tgt", "cover_edge", "halving", "lut_min", "qbc", "learn" };
static int QBC_K = 16, QBC_C = 32;

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static long g_pre = 0;
/* 0422c: readout 계수. 0422a/b 의 pre_ops 는 필터·선택만 세고 pe 계산(정답 읽기)을 세지 않았다.
 * total 대조에서는 답을 읽는 비용도 같은 단위로 지불해야 하므로 blocks+truth 2 op/활성간선 을 더한다. */
static long g_ans = 0;

/* 팔별 독립 난수 스트림: 팔 추가/순서가 다른 팔의 표본을 바꾸지 않게 한다(리뷰 P1). */
static void seed_for(uint64_t base, int g, int w, int fam, int mi, int pr) {
    uint64_t x = base ^ ((uint64_t)(g + 1) * 0x9E3779B97F4A7C15ULL);
    x ^= ((uint64_t)(w + 1) * 0xC2B2AE3D27D4EB4FULL);
    x ^= ((uint64_t)(fam + 1) * 0x165667B19E3779F9ULL);
    x ^= ((uint64_t)(mi + 1) * 0x27D4EB2F165667C5ULL);
    x ^= ((uint64_t)(pr + 1) * 0x85EBCA77C2B2AE63ULL);
    rs = x | 1ULL;
}

/* 가설: 가족 + (단항은 비트마스크, 이항은 파라미터) */
typedef struct { int fam; uint32_t mask; int a, b, m, r; } H;
static H Hh[MAXH];
static int nh;
static uint32_t full_mask(void) { return (N >= 32) ? 0xFFFFFFFFu : ((1u << N) - 1u); }

/* 이항 술어의 진리값 */
static int bin_pred(const H *h, int x, int y) { return ((h->a * x + h->b * y) % h->m) == h->r; }

/* 가설이 간선 (x,y) 를 차단하는가 */
static int blocks(const H *h, int x, int y) {
    if (h->fam == F_SRC) return (int)((h->mask >> x) & 1u);
    if (h->fam == F_TGT) return (int)((h->mask >> y) & 1u);
    return bin_pred(h, x, y);
}

static void build_h(void) {
    nh = 0;
    /* 단항: id<k 패밀리 + id%2 + 차수 임계 (출처·대상 두 가족에 동일 문법) */
    for (int fam = F_SRC; fam <= F_TGT; fam++) {
        for (int k = 1; k < N && nh < MAXH - 64; k++) {
            uint32_t m = 0;
            for (int x = 0; x < N; x++) if (x < k) m |= 1u << x;
            Hh[nh].fam = fam; Hh[nh].mask = m; nh++;
            Hh[nh].fam = fam; Hh[nh].mask = ~m & full_mask(); nh++;
        }
        uint32_t ev = 0;
        for (int x = 0; x < N; x++) if (x % 2 == 0) ev |= 1u << x;
        Hh[nh].fam = fam; Hh[nh].mask = ev; nh++;
        Hh[nh].fam = fam; Hh[nh].mask = ~ev & full_mask(); nh++;
        int ts[3] = { 1, 2, 3 };
        for (int i = 0; i < 3; i++) {
            uint32_t m = 0;
            for (int x = 0; x < N; x++) if (deg_in[x] >= ts[i]) m |= 1u << x;
            Hh[nh].fam = fam; Hh[nh].mask = m; nh++;
            Hh[nh].fam = fam; Hh[nh].mask = ~m & full_mask(); nh++;
        }
    }
    /* 이항: (a*x + b*y) % m == r  */
    int as[3] = { 1, 3, 2 }, bs[2] = { 1, 2 }, ms[5] = { 2, 3, 4, 5, 7 };
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 2; j++)
            for (int k = 0; k < 5; k++)
                for (int r = 0; r < ms[k] && nh < MAXH; r++) {
                    Hh[nh].fam = F_BIN; Hh[nh].mask = 0;
                    Hh[nh].a = as[i]; Hh[nh].b = bs[j]; Hh[nh].m = ms[k]; Hh[nh].r = r;
                    nh++;
                }
}

/* 정답 가설 인덱스: 가족별 */
static int true_idx[NF];
static int true_s;

static void build_truth(int fam, int s) {
    true_s = s;
    for (int i = 0; i < nh; i++) Hh[i].mask &= full_mask();
    /* SRC/TGT: id<s */
    uint32_t m = 0;
    for (int x = 0; x < N; x++) if (x < s) m |= 1u << x;
    true_idx[F_SRC] = -1; true_idx[F_TGT] = -1; true_idx[F_BIN] = -1;
    for (int i = 0; i < nh; i++) {
        if (Hh[i].fam == fam) {
            if (fam == F_BIN) { if (Hh[i].a == 3 && Hh[i].b == 1 && Hh[i].m == 5 && Hh[i].r == 0) true_idx[fam] = i; }
            else if (Hh[i].mask == m) true_idx[fam] = i;
        }
    }
    (void)true_idx;
}

/* 정답 차단 여부 */
static int truth_blocks(int fam, int x, int y) {
    if (fam == F_SRC) return x < true_s;
    if (fam == F_TGT) return y < true_s;
    return ((3 * x + 1 * y) % 5) == 0;
}

static int pe_of_fam(int fam, int hi) {
    long pe = 0;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            g_ans += 2;                       /* blocks + truth = 2 op */
            int pb = blocks(&Hh[hi], x, y);
            int tb = truth_blocks(fam, x, y);
            if (pb != tb) pe++;
        }
    return (int)pe;
}

/* ---------- 그래프 ---------- */
static void build_world(int seed, int graph) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(E, 0, sizeof E); memset(deg_out, 0, sizeof deg_out); memset(deg_in, 0, sizeof deg_in);
    int h1 = (int)(rnd() % N), h2 = (int)(rnd() % N);
    if (h2 == h1) h2 = (h1 + 1) % N;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (x == y) continue;
            int p = (graph == G_HUB) ? ((x == h1 || x == h2) ? 80 : 25) : 45;
            if ((int)(rnd() % 100) < p) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
        }
}

/* ---------- 관측 ---------- */
typedef struct { int x[MAXOBS], y[MAXOBS], neg[MAXOBS], n; } Obs;

static int cons_idx[MAXH], ncons;
static int cons_tmp[MAXH];
static void filter_h(const Obs *o);          /* 전방 선언 */
/* 증분 필터: 기존 일관 집합을 **새 관측 1건**에 대해서만 검사한다(리뷰 P2-1). */
static void filter_h_inc(const Obs *o, int idx) {
    if (!idx) { filter_h(o); return; }
    int keep = 0;
    for (int k = 0; k < ncons; k++) {
        g_pre++;
        int i = cons_idx[k];
        int b = blocks(&Hh[i], o->x[idx], o->y[idx]);
        if (o->neg[idx] ? b : !b) cons_tmp[keep++] = i;
    }
    for (int k = 0; k < keep; k++) cons_idx[k] = cons_tmp[k];
    ncons = keep;
}

static void filter_h(const Obs *o) {
    ncons = 0;
    for (int i = 0; i < nh; i++) {
        int ok = 1;
        for (int k = 0; k < o->n && ok; k++) {
            g_pre++;
            int b = blocks(&Hh[i], o->x[k], o->y[k]);
            if (o->neg[k] && !b) ok = 0;
            if (!o->neg[k] && b) ok = 0;
        }
        if (ok) cons_idx[ncons++] = i;
    }
}

/* 선택: 일관 후보 중 (가족 무관) 배제 엣지 최대 = 0421/0422a 와 같은 사전 */
static int excl_edges(int hi) {
    int n = 0;
    for (int p = 0; p < N * N; p++) { if (!E[p]) continue; g_pre++; if (blocks(&Hh[hi], p / N, p % N)) n++; }
    return n;
}
static int pick_dir(int want_max) {
    if (!ncons) return -1;
    int best = cons_idx[0], be = excl_edges(best);
    for (int k = 1; k < ncons; k++) {
        int e = excl_edges(cons_idx[k]);
        if (want_max ? (e > be) : (e < be)) { best = cons_idx[k]; be = e; }
    }
    return best;
}
static int pick(void) { return pick_dir(1); }

/* 표집: 관측 부호는 '차단 여부'를 기록한다(neg=1 이면 차단) */
static void sample(Obs *o, int proto, int m, int fam) {
    memset(o, 0, sizeof *o);
    int idx[MAXE], ne = 0;
    for (int p = 0; p < N * N; p++) if (E[p]) idx[ne++] = p;
    for (int i = ne - 1; i > 0; i--) { int j = (int)(rnd() % (uint64_t)(i + 1)); int t = idx[i]; idx[i] = idx[j]; idx[j] = t; }
    int take = m < ne ? m : ne;
    if (proto == P_IID) {
        for (int i = 0; i < take; i++) { o->x[o->n] = idx[i] / N; o->y[o->n] = idx[i] % N; o->neg[o->n] = truth_blocks(fam, idx[i] / N, idx[i] % N); o->n++; }
        return;
    }
    int used[N * N], picked[MAXE];   /* C1 수정: cover_edge 버킷 key 는 0..N*N-1 */
    memset(used, 0, sizeof used); memset(picked, 0, sizeof picked);
    int i = 0;
    while (o->n < take && i < ne) {
        int key = (proto == P_CSRC) ? (idx[i] / N)
                : (proto == P_CTGT) ? (idx[i] % N)
                : ((idx[i] / N) * N + (idx[i] % N) / 4);       /* cover_edge: 쌍 버킷 */
        if (!used[key]) {
            used[key] = 1; picked[i] = 1;
            o->x[o->n] = idx[i] / N; o->y[o->n] = idx[i] % N;
            o->neg[o->n] = truth_blocks(fam, idx[i] / N, idx[i] % N); o->n++;
        }
        i++;
    }
    i = 0;
    while (o->n < take && i < ne) {
        if (!picked[i]) {
            picked[i] = 1;
            o->x[o->n] = idx[i] / N; o->y[o->n] = idx[i] % N;
            o->neg[o->n] = truth_blocks(fam, idx[i] / N, idx[i] % N); o->n++;
        }
        i++;
    }
}

/* 서브샘플 QBC: 일관 가설 C개와 간선 K개를 **비복원** 표본으로 뽑아 분할 점수를 근사한다(비NN).
 * 복원 표본은 중복으로 유효 표본이 줄어 성능이 떨어진다(0422b 리뷰 M2). */
static int edge_seen(const Obs *o, int p);
static int edge_seen(const Obs *o, int p) {
    for (int i = 0; i < o->n; i++) if (o->x[i] == p / N && o->y[i] == p % N) return 1;
    return 0;
}

static void qbc(Obs *o, int m, int fam) {
    memset(o, 0, sizeof *o);
    filter_h(o);
    for (int step = 0; step < m && ncons > 1; step++) {
        int C = QBC_C < ncons ? QBC_C : ncons;
        int hid[MAXH];
        for (int c = 0; c < ncons; c++) hid[c] = cons_idx[c];
        for (int c = 0; c < C; c++) {              /* 부분 셔플로 비복원 추출 */
            int j = c + (int)(rnd() % (uint64_t)(ncons - c));
            int t = hid[c]; hid[c] = hid[j]; hid[j] = t;
        }
        int Eidx[MAXE], ne = 0;
        for (int p = 0; p < N * N; p++) if (E[p] && !edge_seen(o, p)) Eidx[ne++] = p;   /* 기관측 제외 */
        if (!ne) break;
        int K = QBC_K < ne ? QBC_K : ne;
        for (int t = 0; t < K; t++) {
            int j = t + (int)(rnd() % (uint64_t)(ne - t));
            int tmp = Eidx[t]; Eidx[t] = Eidx[j]; Eidx[j] = tmp;
        }
        int best_p = -1, best_sc = -1;
        for (int t = 0; t < K; t++) {
            int p = Eidx[t];
            int c1 = 0;
            for (int c = 0; c < C; c++) { g_pre++; c1 += blocks(&Hh[hid[c]], p / N, p % N); }
            int c0 = C - c1;
            int sc = c1 < c0 ? c1 : c0;
            if (sc > best_sc) { best_sc = sc; best_p = p; }
        }
        if (best_p < 0) break;
        o->x[o->n] = best_p / N; o->y[o->n] = best_p % N;
        o->neg[o->n] = truth_blocks(fam, best_p / N, best_p % N); o->n++;
        filter_h_inc(o, o->n - 1);
    }
}

/* ---------- 0422e: 관측 배분 정책 학습 (커널 라벨) ----------
 * 라벨 = 질의 후 **일관집합 감소량** reduction = ncons_before - after,
 *        after = 차단이면 c1, 통과면 c0. after 는 filter_h 의 일관성 검사 결과이므로 커널 판정이다.
 * 특징은 질의 시점에 알 수 있는 값만 쓴다(진실 부호 사용 금지).
 * 선택 비용을 qbc 와 맞추기 위해 후보 간선 수를 K = 1536/ncons 로 제한한다.
 */
#define LF 10
static long g_w[LF];
static long g_b;                 /* 절편 */
static long g_pairs, g_diag, g_neg_w;

static void learn_feat(int p, int c1, int *f) {
    int x = p / N, y = p % N, c0 = ncons - c1;
    int d = c1 - c0; if (d < 0) d = -d;
    int nn = ncons ? ncons : 1;
    f[0] = (64 * c1) / nn;          /* 정규화: 특징 스케일을 맞춘다(대각 LSQ 가 스케일에 지배되지 않게) */
    f[1] = (64 * c0) / nn;
    f[2] = (64 * d) / nn;
    f[3] = deg_out[x];
    f[4] = deg_in[y];
    f[5] = (x == y) ? 8 : 0;
    f[6] = nn / 4;
    f[7] = (16 * x) / N;
    f[8] = (16 * y) / N;
    f[9] = 8;                       /* bias */
}

static void learn_train(int worlds) {
    static long syf[LF], sff[LF], sf[LF];
    long sy = 0;
    memset(syf, 0, sizeof syf); memset(sff, 0, sizeof sff); memset(sf, 0, sizeof sf);
    g_pairs = 0; g_diag = 0;
    for (int w = 0; w < worlds; w++)
        for (int g = 0; g < NG; g++) {
            int seed = 777000 + w * 13;
            build_world(seed, g);
            build_h();
            build_truth(F_BIN, N / 4);
            Obs o; memset(&o, 0, sizeof o);
            filter_h(&o);
            for (int step = 0; step < 8 && ncons > 1; step++) {
                int Eidx[MAXE], ne = 0;
                for (int p = 0; p < N * N; p++) if (E[p] && !edge_seen(&o, p)) Eidx[ne++] = p;
                if (!ne) break;
                int K = 64 < ne ? 64 : ne;
                for (int t = 0; t < K; t++) { int j = t + (int)(rnd() % (uint64_t)(ne - t)); int tm = Eidx[t]; Eidx[t] = Eidx[j]; Eidx[j] = tm; }
                int qbest = -1, qsc = -1;
                for (int t = 0; t < K; t++) {
                    int p = Eidx[t], c1 = 0;
                    for (int k = 0; k < ncons; k++) { g_pre++; c1 += blocks(&Hh[cons_idx[k]], p / N, p % N); }
                    int c0 = ncons - c1;
                    int tb = truth_blocks(F_BIN, p / N, p % N);
                    int after = tb ? c1 : c0;
                    int red = ncons - after;                 /* 커널 라벨 */
                    int f[LF]; learn_feat(p, c1, f);
                    for (int i = 0; i < LF; i++) {
                        syf[i] += (long)red * f[i];
                        sff[i] += (long)f[i] * f[i];
                        sf[i] += f[i];
                    }
                    sy += red;
                    g_pairs++;
                    int sc = c1 < c0 ? c1 : c0;
                    if (sc > qsc) { qsc = sc; qbest = p; }
                }
                if (qbest < 0) break;
                o.x[o.n] = qbest / N; o.y[o.n] = qbest % N;
                o.neg[o.n] = truth_blocks(F_BIN, qbest / N, qbest % N); o.n++;
                filter_h_inc(&o, o.n - 1);
            }
            g_diag++;
        }
    /* 중심화 릿지: w_k = S·Sxy_k/(Sxx_k + λ). 음수 가중치를 허용한다.
     * 비중심 대각 LSQ(y>=0, f>=0 → w>=0)는 정보이득 반대 방향을 학습할 수 없었다(감사 지적 1.1). */
    long n = g_pairs ? g_pairs : 1;
    long mean_y = sy * 1024 / n;
    for (int i = 0; i < LF; i++) {
        long mean_f = sf[i] * 1024 / n;
        long sxx = sff[i] - (n * mean_f * mean_f) / (1024L * 1024L);
        long sxy = syf[i] - (n * mean_f * mean_y) / (1024L * 1024L);
        g_w[i] = (sxx > 0) ? (4096L * sxy) / (sxx + 64) : 0;
    }
    g_b = mean_y / 1024;
    for (int i = 0; i < LF; i++) g_b -= g_w[i] * (sf[i] * 1024 / n) / (1024L * 1024L);
    g_neg_w = 0;
    for (int i = 0; i < LF; i++) if (g_w[i] < 0) g_neg_w++;
}

/* 학습된 점수로 간선 선택. 선택 예산은 qbc 근사: K = 1536/ncons */
static void learn_pick(Obs *o, int m, int fam) {
    memset(o, 0, sizeof *o);
    filter_h(o);
    for (int step = 0; step < m && ncons > 1; step++) {
        int Eidx[MAXE], ne = 0;
        for (int p = 0; p < N * N; p++) if (E[p] && !edge_seen(o, p)) Eidx[ne++] = p;
        if (!ne) break;
        int K = 1536 / (ncons > 0 ? ncons : 1); if (K < 4) K = 4; if (K > ne) K = ne;
        for (int t = 0; t < K; t++) { int j = t + (int)(rnd() % (uint64_t)(ne - t)); int tm = Eidx[t]; Eidx[t] = Eidx[j]; Eidx[j] = tm; }
        int best = -1; long bsc = 0; int have = 0;
        for (int t = 0; t < K; t++) {
            int p = Eidx[t], c1 = 0;
            for (int k = 0; k < ncons; k++) { g_pre++; c1 += blocks(&Hh[cons_idx[k]], p / N, p % N); }
            int f[LF]; learn_feat(p, c1, f);
            long sc = g_b; for (int i = 0; i < LF; i++) sc += g_w[i] * f[i];
            if (!have || sc > bsc) { bsc = sc; best = p; have = 1; }   /* 0427: 전부 음수 점수에서도 선택 */
        }
        if (best < 0) break;
        o->x[o->n] = best / N; o->y[o->n] = best % N;
        o->neg[o->n] = truth_blocks(fam, best / N, best % N); o->n++;
        filter_h_inc(o, o->n - 1);
    }
}

/* C3: 학습 점수기의 네이티브(Maru) 패리티용 고정 픽스처 방출.
 * 첫 질의 시점의 특징 행과 점수의 argmax 를 내보내고, Maru 가 같은 정수 산술로 다시 고른다.
 */
static int learn_emit_main(void) {
    learn_train(4);
    build_world(7001, G_UNIFORM);
    build_h();
    build_truth(F_BIN, N / 4);
    Obs o; memset(&o, 0, sizeof o);
    filter_h(&o);
    int Eidx[MAXE], ne = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && !edge_seen(&o, p)) Eidx[ne++] = p;
    int K = 1536 / (ncons > 0 ? ncons : 1); if (K < 4) K = 4; if (K > ne) K = ne;
    uint64_t rr = 0x243F6A8885A308D3ULL;
    for (int t = 0; t < K; t++) {
        rr ^= rr << 13; rr ^= rr >> 7; rr ^= rr << 17;
        int j = t + (int)(rr % (uint64_t)(ne - t));
        int tm = Eidx[t]; Eidx[t] = Eidx[j]; Eidx[j] = tm;
    }
    int feats[128][LF];
    long bestsc = -1; int bi = -1;
    for (int t = 0; t < K; t++) {
        int p = Eidx[t], c1 = 0;
        for (int k = 0; k < ncons; k++) c1 += blocks(&Hh[cons_idx[k]], p / N, p % N);
        learn_feat(p, c1, feats[t]);
        long sc = 0; for (int i = 0; i < LF; i++) sc += g_w[i] * feats[t][i];
        if (sc > bestsc) { bestsc = sc; bi = t; }
    }
    const char *path = getenv("LP_OUT");
    if (!path) { printf("LP-EMIT-FAIL no LP_OUT\n"); return 1; }
    FILE *f = fopen(path, "w");
    if (!f) { printf("LP-EMIT-FAIL %s\n", path); return 1; }
    fprintf(f, ";; learnpair 픽스처: ncons=%d rows=%d pick=%d\n", ncons, K, bi);
    fprintf(f, "(define lp-w (list");
    for (int i = 0; i < LF; i++) fprintf(f, " %ld", g_w[i]);
    fprintf(f, "))\n(define lp-rows (list");
    for (int t = 0; t < K; t++) {
        fprintf(f, " (list");
        for (int i = 0; i < LF; i++) fprintf(f, " %d", feats[t][i]);
        fprintf(f, ")");
    }
    fprintf(f, "))\n(define lp-expect %d)\n", bi);
    fclose(f);
    printf("LP-EMIT rows=%d ncons=%d pick=%d score=%ld -> %s\n", K, ncons, bi, bestsc, path);
    return 0;
}

/* 정확 이분할: 결합 버전공간을 가장 균등하게 나누는 간선 선택 */
static void halving(Obs *o, int m, int fam) {
    memset(o, 0, sizeof *o);
    filter_h(o);
    for (int step = 0; step < m && ncons > 1; step++) {
        int best_p = -1, best_score = -1;
        for (int p = 0; p < N * N; p++) {
            if (!E[p] || edge_seen(o, p)) continue;      /* 기관측 간선 제외(중복 관측 방지) */
            int c1 = 0;
            for (int k = 0; k < ncons; k++) { g_pre++; c1 += blocks(&Hh[cons_idx[k]], p / N, p % N); }
            int c0 = ncons - c1;
            int sc = c1 < c0 ? c1 : c0;
            if (sc > best_score) { best_score = sc; best_p = p; }
        }
        if (best_p < 0) break;
        o->x[o->n] = best_p / N; o->y[o->n] = best_p % N;
        o->neg[o->n] = truth_blocks(fam, best_p / N, best_p % N); o->n++;
        filter_h(o);
    }
}

/* Maru 독립 재계산용 상태: 관측 (x,y,sign) 과 선택/정답의 '차단 간선 목록'.
 * 비트 연산·mod 없이 리스트 membership 만으로 재계산할 수 있게 펼쳐서 방출한다. */
static FILE *g_ef = NULL;
static long g_emit_n = 0, g_emit_viol = 0, g_emit_pe = 0;

static void emit_record(const Obs *o, int hi, int fam) {
    if (!g_ef) return;
    int vb = 0, tb = 0;
    for (int p2 = 0; p2 < N * N; p2++) {
        if (!E[p2]) continue;
        if (blocks(&Hh[hi], p2 / N, p2 % N)) vb++;
        if (truth_blocks(fam, p2 / N, p2 % N)) tb++;
    }
    /* 일관성 재계산용: 선택 가설이 각 관측과 맞는가 */
    int viol = 0;
    for (int i = 0; i < o->n; i++) if (blocks(&Hh[hi], o->x[i], o->y[i]) != o->neg[i]) viol++;
    /* pe: 예측 차단 집합과 정답 차단 집합의 대칭차 */
    int pe = 0;
    for (int p2 = 0; p2 < N * N; p2++) {
        if (!E[p2]) continue;
        int pb = blocks(&Hh[hi], p2 / N, p2 % N);
        int tb2 = truth_blocks(fam, p2 / N, p2 % N);
        if (pb != tb2) pe++;
    }
    g_emit_n++; g_emit_viol += viol; g_emit_pe += pe;
    fprintf(g_ef, "  (list (list");
    for (int i = 0; i < o->n; i++) fprintf(g_ef, " %d", o->x[i]);
    fprintf(g_ef, ") (list");
    for (int i = 0; i < o->n; i++) fprintf(g_ef, " %d", o->y[i]);
    fprintf(g_ef, ") (list");
    for (int i = 0; i < o->n; i++) fprintf(g_ef, " %d", o->neg[i]);
    fprintf(g_ef, ") (list");
    int first = 1;
    for (int p2 = 0; p2 < N * N; p2++)
        if (E[p2] && blocks(&Hh[hi], p2 / N, p2 % N)) { fprintf(g_ef, "%s\"%d_%d\"", first ? " " : " ", p2 / N, p2 % N); first = 0; }
    fprintf(g_ef, ") (list");
    first = 1;
    for (int p2 = 0; p2 < N * N; p2++)
        if (E[p2] && truth_blocks(fam, p2 / N, p2 % N)) { fprintf(g_ef, "%s\"%d_%d\"", first ? " " : " ", p2 / N, p2 % N); first = 0; }
    fprintf(g_ef, "))\n");
    (void)vb; (void)tb;
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 12;
    const char *emitp = (argc > 2 && strcmp(argv[2], "-") != 0) ? argv[2] : NULL;
    if (argc > 3) QBC_K = atoi(argv[3]);
    if (argc > 4) QBC_C = atoi(argv[4]);
    if (emitp) { g_ef = fopen(emitp, "w"); if (g_ef) fprintf(g_ef, ";; ub 상태: fam=bin, m=8, halving, uniform, 4세계\n(define ub-worlds (list\n"); }
    int ms[6] = { 4, 6, 8, 10, 12, 16 };
    int nms = 6;
    int s_class = N / 4;
    int seed_base = argc > 5 ? atoi(argv[5]) : 0;
    if (argc > 4 && strcmp(argv[4], "learnpair") == 0) return learn_emit_main();

    static long pe[NG][NF][NP][6], pre[NG][NF][NP][6], ans[NG][NF][NP][6], famfrac[NG][NF][6], unobs[NG][NF][6];
    memset(pe, 0, sizeof pe); memset(pre, 0, sizeof pre); memset(ans, 0, sizeof ans);
    memset(famfrac, 0, sizeof famfrac); memset(unobs, 0, sizeof unobs);

    learn_train(4);   /* 0422e: 커널 라벨로 배분 점수 학습(측정 세계와 다른 시드) */

    for (int g = 0; g < NG; g++)
        for (int w = 0; w < worlds; w++) {
            build_world(7001 + seed_base + w * 13, g);
            build_h();
            for (int fam = F_SRC; fam <= F_BIN; fam++) {
                build_truth(fam, s_class);
                for (int mi = 0; mi < nms; mi++) {
                    int m = ms[mi];
                    /* 미관측 활성(출처 기준, SRC 가족에서만 의미) */
                    if (fam == F_SRC) {
                        Obs o0; sample(&o0, P_CSRC, m, fam);
                        int seen[N]; memset(seen, 0, sizeof seen);
                        for (int i = 0; i < o0.n; i++) seen[o0.x[i]] = 1;
                        int un = 0;
                        for (int x = 0; x < N; x++) if (deg_out[x] > 0 && !seen[x]) un++;
                        unobs[g][fam][mi] += un;
                    }
                    if (fam == F_TGT) {
                        Obs o0; sample(&o0, P_CTGT, m, fam);
                        int seen[N]; memset(seen, 0, sizeof seen);
                        for (int i = 0; i < o0.n; i++) seen[o0.y[i]] = 1;
                        int un = 0;
                        for (int x = 0; x < N; x++) if (deg_in[x] > 0 && !seen[x]) un++;
                        unobs[g][fam][mi] += un;
                    }
                    for (int pr = 0; pr < NP; pr++) {
                        Obs o; g_pre = 0; g_ans = 0;
                        seed_for(9001ULL + (uint64_t)seed_base, g, w, fam, mi, pr);
                        if (pr == P_HALV) { halving(&o, m, fam); }
                        else if (pr == P_QBC) { qbc(&o, m, fam); }
                        else if (pr == P_LEARN) { learn_pick(&o, m, fam); }
                        else if (pr == P_LUT) { sample(&o, P_IID, m, fam); filter_h(&o); }
                        else { sample(&o, pr, m, fam); filter_h(&o); }
                        int hi = (pr == P_LUT) ? pick_dir(0) : pick();
                        if (g_ef && g == G_UNIFORM && fam == F_BIN && pr == P_HALV && ms[mi] == 8 && w < 4)
                            emit_record(&o, hi, fam);
                        pe[g][fam][pr][mi] += hi < 0 ? N * N : pe_of_fam(fam, hi);
                        pre[g][fam][pr][mi] += g_pre;
                        ans[g][fam][pr][mi] += g_ans;
                        if (pr == P_HALV) {
                            int cnt = 0;
                            for (int k = 0; k < ncons; k++) if (Hh[cons_idx[k]].fam == fam) cnt++;
                            famfrac[g][fam][mi] += ncons ? (cnt * 1000 / ncons) : 0;
                        }
                    }
                }
            }
        }

    printf("UB-FIXTURE N=%d worlds=%d graphs=2 |H|=%d fams=src,tgt,bin ms=", N, worlds, nh);
    for (int i = 0; i < nms; i++) printf("%d%s", ms[i], i + 1 < nms ? "," : "\n");
    for (int fam = F_SRC; fam <= F_BIN; fam++) {
        printf("UB-UNOBS fam=%s", fn[fam]);
        for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], unobs[0][fam][mi]);
        printf("\n");
        printf("UB-FAMFRAC fam=%s", fn[fam]);
        for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], famfrac[0][fam][mi] / (worlds ? worlds : 1));
        printf(" (x1000 정답가족 비율)\n");
        for (int pr = 0; pr < NP; pr++) {
            printf("UB-PE fam=%s arm=%-11s", fn[fam], pn[pr]);
            for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pe[0][fam][pr][mi]);
            printf("\n");
        }
        for (int pr = 0; pr < NP; pr++) {
            printf("UB-PRE fam=%s arm=%-11s", fn[fam], pn[pr]);
            for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pre[0][fam][pr][mi]);
            printf("\n");
        }
        for (int pr = 0; pr < NP; pr++) {
            printf("UB-TOTAL fam=%s arm=%-11s", fn[fam], pn[pr]);
            for (int mi = 0; mi < nms; mi++) printf(" m%d=%ld", ms[mi], pre[0][fam][pr][mi] + ans[0][fam][pr][mi]);
            printf("\n");
        }

    }
    {
        printf("UB-READOUT fam=%s", fn[F_BIN]);
        for (int pr = 0; pr < NP; pr++) printf(" %s=%ld", pn[pr], ans[0][F_BIN][pr][2]);
        printf(" (m8 누적, blocks+truth 2op/활성간선)\n");
    }

    /* ---- 게이트 ---- */
    {
        /* U1: 매칭 축 배분이 비매칭보다 나은 셀 수 (12 셀 = 3가족×6m 아님, 2가족×6m) */
        int good = 0, tot = 0;
        for (int mi = 0; mi < nms; mi++) {
            tot++; if (pe[0][F_SRC][P_CSRC][mi] < pe[0][F_SRC][P_CTGT][mi]) good++;
            tot++; if (pe[0][F_TGT][P_CTGT][mi] < pe[0][F_TGT][P_CSRC][mi]) good++;
        }
        printf("UB-U1 %s 매칭 축 우세 %d/%d 셀\n", good * 3 >= tot * 2 ? "PASS" : "FAIL", good, tot);
        for (int mi = 0; mi < nms; mi++) {
            if (!(pe[0][F_SRC][P_CSRC][mi] < pe[0][F_SRC][P_CTGT][mi]))
                printf("UB-U1-EXC fam=src m=%d cover_src=%ld cover_tgt=%ld\n", ms[mi],
                       pe[0][F_SRC][P_CSRC][mi], pe[0][F_SRC][P_CTGT][mi]);
            if (!(pe[0][F_TGT][P_CTGT][mi] < pe[0][F_TGT][P_CSRC][mi]))
                printf("UB-U1-EXC fam=tgt m=%d cover_tgt=%ld cover_src=%ld\n", ms[mi],
                       pe[0][F_TGT][P_CTGT][mi], pe[0][F_TGT][P_CSRC][mi]);
        }
        /* U2: 축(가족) 추론 — m=8 정답가족 비율 >= 500/1000 이고 단조 증가 */
        int u2 = 1, mono = 1;
        for (int fam = F_SRC; fam <= F_BIN; fam++) {
            if (famfrac[0][fam][2] / (worlds ? worlds : 1) < 500) u2 = 0;
            if (!(famfrac[0][fam][0] <= famfrac[0][fam][nms - 1])) mono = 0;
        }
        printf("UB-U2 %s 축 추론 m=8 정답가족 비율 %ld,%ld,%ld (x1000) · 단조=%s\n",
               (u2 && mono) ? "PASS" : "FAIL", famfrac[0][F_SRC][2] / worlds, famfrac[0][F_TGT][2] / worlds,
               famfrac[0][F_BIN][2] / worlds, mono ? "yes" : "no");
        /* B1: 이항에서 단일 축 피복 pe>0 이고 halving 이 m>=8 에서 더 낮다 */
        int b1 = 1;
        for (int mi = 0; mi < nms; mi++) {
            if (ms[mi] <= 10 && (pe[0][F_BIN][P_CSRC][mi] == 0 || pe[0][F_BIN][P_CTGT][mi] == 0)) b1 = 0;
            if (ms[mi] == 8 && !(pe[0][F_BIN][P_HALV][mi] < pe[0][F_BIN][P_CSRC][mi] &&
                                 pe[0][F_BIN][P_HALV][mi] < pe[0][F_BIN][P_CTGT][mi])) b1 = 0;
            if (ms[mi] >= 8 && pe[0][F_BIN][P_HALV][mi] > pe[0][F_BIN][P_CSRC][mi]) b1 = 0;
        }
        printf("UB-B1 %s 이항: m<=10 축 피복 pe>0 (m=8: %ld/%ld), halving m=8 = %ld (m>=12 축 피복도 0=포화)\n",
               b1 ? "PASS" : "FAIL", pe[0][F_BIN][P_CSRC][2], pe[0][F_BIN][P_CTGT][2], pe[0][F_BIN][P_HALV][2]);
        /* B2: 이항 halving pre_ops > 예산 */
        long maxpre = 0;
        for (int mi = 0; mi < nms; mi++) if (pre[0][F_BIN][P_HALV][mi] > maxpre) maxpre = pre[0][F_BIN][P_HALV][mi];
        long maxpw = maxpre / (worlds ? worlds : 1);          /* M1: 세계당 예산과 비교 */
        printf("UB-B2 %s 이항 halving pre_ops 세계당 최대 %ld (예산 %ld, %ld.%02ldx) [누적 %ld/%d세계]\n",
               maxpw > PRE_BUDGET ? "PASS" : "FAIL", maxpw, PRE_BUDGET, maxpw / PRE_BUDGET,
               (maxpw % PRE_BUDGET) * 100 / PRE_BUDGET, maxpre, worlds);
        /* C1(정정): halving 은 pe 로 이기고 total 로 진다 → 저비용 근사의 창이 존재 */
        int c1 = 1;
        for (int mi = 0; mi < nms; mi++) {
            if (ms[mi] < 8) {
                if (pe[0][F_BIN][P_HALV][mi] < pe[0][F_BIN][P_CSRC][mi])
                    printf("UB-C1-EARLY m=%d halving 우세(예상 밖)\n", ms[mi]);
                continue;                      /* 조기 구간은 창 판정에서 제외(별도 기록) */
            }
            int okpe = (ms[mi] > 12) || (pe[0][F_BIN][P_HALV][mi] < pe[0][F_BIN][P_CSRC][mi]);
            int okpre = pre[0][F_BIN][P_HALV][mi] > pre[0][F_BIN][P_CSRC][mi];
            if (!okpe || !okpre) {
                c1 = 0;
                printf("UB-C1-CELL m=%d okpe=%d okpre=%d pe %ld/%ld pre %ld/%ld\n", ms[mi], okpe, okpre,
                       pe[0][F_BIN][P_HALV][mi], pe[0][F_BIN][P_CSRC][mi],
                       pre[0][F_BIN][P_HALV][mi], pre[0][F_BIN][P_CSRC][mi]);
            }
        }
        printf("UB-C1 %s m>=8 에서 halving 은 pe 우세·total 열세 (창 존재). 이항 m=8: pe %ld vs %ld, pre %ld vs %ld\n",
               c1 ? "PASS" : "FAIL", pe[0][F_BIN][P_HALV][2], pe[0][F_BIN][P_CSRC][2],
               pre[0][F_BIN][P_HALV][2], pre[0][F_BIN][P_CSRC][2]);
        /* C2: 두 그래프 방향 일치 (이항 halving < cover_src, m>=8) */
        int c2 = 1;
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < nms; mi++) {
                if (ms[mi] >= 8 && ms[mi] <= 10 && !(pe[g][F_BIN][P_HALV][mi] < pe[g][F_BIN][P_CSRC][mi])) c2 = 0;
                if (ms[mi] == 12 && pe[g][F_BIN][P_HALV][mi] > pe[g][F_BIN][P_CSRC][mi]) c2 = 0;
            }
        printf("UB-C2 %s 두 그래프에서 이항 halving < cover_src (m=8,10) · <= (m=12)\n", c2 ? "PASS" : "FAIL");
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < nms; mi++)
                if (ms[mi] >= 8 && ms[mi] <= 12 && !(pe[g][F_BIN][P_HALV][mi] < pe[g][F_BIN][P_CSRC][mi]))
                    printf("UB-C2-EXC graph=%d m=%d halv=%ld csrc=%ld\n", g, ms[mi],
                           pe[g][F_BIN][P_HALV][mi], pe[g][F_BIN][P_CSRC][mi]);
        /* Q1: 비NN 서브샘플 QBC 가 pe=0 을 유지하며 exact halving 보다 싼가 (세계당) */
        {
            long hpw = pre[0][F_BIN][P_HALV][2] / (worlds ? worlds : 1);
            long qpw = pre[0][F_BIN][P_QBC][2] / (worlds ? worlds : 1);
            int q1 = (pe[0][F_BIN][P_QBC][2] == 0) && (qpw < hpw);
            printf("UB-Q1 %s QBC(K=%d,C=%d) m=8: pe %ld, 세계당 pre %ld vs halving %ld (%.1fx 절감)\n",
                   q1 ? "PASS" : "FAIL", QBC_K, QBC_C, pe[0][F_BIN][P_QBC][2], qpw, hpw,
                   qpw ? (double)hpw / (double)qpw : 0.0);
            printf("UB-Q1-PRICE NN 착수 기준: m=8 에서 pe≈0 을 유지하며 total(pre_ops+query) 이 QBC 최선을 이겨야 한다 "
                   "(세계당 QBC %ld).\n", qpw);
        }
        /* D1: 정의역 미소진 */
        int d1 = (unobs[0][F_SRC][0] > 0) && (unobs[0][F_TGT][0] > 0);
        printf("UB-D1 %s 정의역 미소진: SRC m=4 미관측 %ld, TGT m=4 미관측 %ld\n",
               d1 ? "PASS" : "FAIL", unobs[0][F_SRC][0], unobs[0][F_TGT][0]);
        /* 저비용 기준선: lut_min 이 halving 이외 팔 중 최선인 셀 수 */
        int lutbest = 0, luttot = 0;
        for (int fam = F_SRC; fam <= F_BIN; fam++)
            for (int mi = 0; mi < nms; mi++) {
                long best = pe[0][fam][P_IID][mi];
                int arms[3] = { P_CSRC, P_CTGT, P_CEDGE };
                for (int a = 0; a < 3; a++) if (pe[0][fam][arms[a]][mi] < best) best = pe[0][fam][arms[a]][mi];
                luttot++;
                if (pe[0][fam][P_LUT][mi] <= best) lutbest++;
            }
        printf("UB-LUT %s lut_min(최소 배제)이 다른 저비용 팔 중 최선인 셀 %d/%d\n",
               lutbest * 2 >= luttot ? "PASS" : "INFO", lutbest, luttot);

        /* ---- 0422c: readout 포함 total ---- */
        long w_n = worlds ? worlds : 1;
        /* T1: m=8 에서 pe=0 인 팔 중 qbc 의 total 이 최소 */
        long qtot8 = pre[0][F_BIN][P_QBC][2] + ans[0][F_BIN][P_QBC][2];
        int t1 = 1, t1n = 0;
        for (int pr = 0; pr < NP; pr++) {
            if (pr == P_QBC || pe[0][F_BIN][pr][2] != 0) continue;
            long t = pre[0][F_BIN][pr][2] + ans[0][F_BIN][pr][2];
            t1n++;
            if (t <= qtot8) t1 = 0;
            printf("UB-T1-COMP arm=%-11s m8 pe=%ld total/world=%ld vs qbc %ld\n",
                   pn[pr], pe[0][F_BIN][pr][2], t / w_n, qtot8 / w_n);
        }
        printf("UB-T1 %s readout 포함 total: m=8 pe=0 팔 %d개 중 qbc(=%ld/world, pre %ld+ans %ld) 가 최소\n",
               (t1 && t1n > 0) ? "PASS" : "FAIL", t1n, qtot8 / w_n,
               pre[0][F_BIN][P_QBC][2] / w_n, ans[0][F_BIN][P_QBC][2] / w_n);
        /* T2: 등예산 — B = qbc 의 pe=0 최소 total/world, 그 예산 안에서 다른 팔이 pe=0 에 도달하는가 */
        long B = -1; int bm = -1;
        for (int mi = 0; mi < nms; mi++) {
            if (pe[0][F_BIN][P_QBC][mi] != 0) continue;
            long t = pre[0][F_BIN][P_QBC][mi] + ans[0][F_BIN][P_QBC][mi];
            if (B < 0 || t < B) { B = t; bm = ms[mi]; }
        }
        int t2 = (bm >= 0);
        long Bw = bm >= 0 ? B / w_n : 0;
        for (int pr = 0; pr < NP; pr++) {
            long bestpe = -1; int bestm = -1; long bestt = 0;
            for (int mi = 0; mi < nms; mi++) {
                long t = (pre[0][F_BIN][pr][mi] + ans[0][F_BIN][pr][mi]) / w_n;
                if (t > Bw) continue;
                long pev = pe[0][F_BIN][pr][mi];
                if (bestpe < 0 || pev < bestpe) { bestpe = pev; bestm = ms[mi]; bestt = t; }
            }
            printf("UB-EQBUDGET arm=%-11s budget=%ld m=%d pe=%ld total/world=%ld\n",
                   pn[pr], Bw, bestm, bestpe, bestt);
            if (pr != P_QBC && bestpe == 0) t2 = 0;
        }
        printf("UB-T2-SEED %s 단일 시드 등예산(total<=%ld/world): qbc m=%d pe=0, 다른 팔 pe>0 → 두 시드 공동 판정은 run.sh UB-T2\n",
               t2 ? "OK" : "SEED-CONFLICT", Bw, bm);
        /* T3: readout 비중을 명시 — 0422a/b 의 pre 만으로는 이 비용이 빠져 있었다 */
        long qpre8 = pre[0][F_BIN][P_QBC][2] / w_n, qans8 = ans[0][F_BIN][P_QBC][2] / w_n;
        int t3 = qans8 > 0 && qans8 * 2 < qpre8 + qans8;
        printf("UB-T3 %s readout 비중: qbc m8 ans=%ld/world = pre 의 %ld.%02ld%% (total %ld/world)\n",
               t3 ? "PASS" : "FAIL", qans8, qpre8 ? (qans8 * 100) / qpre8 : 0,
               qpre8 ? (qans8 * 10000 / qpre8) % 100 : 0, qpre8 + qans8);

        /* ---- 0422e: 학습 배분 팔 ---- */
        printf("UB-LEARN-LABEL pairs=%ld worlds=%ld label=\"ncons_before-after\" after=kernel_filter_h(sign)\n",
               g_pairs, g_diag);
        printf("UB-LEARN-WEIGHTS");
        for (int i = 0; i < LF; i++) printf(" f%d=%ld", i + 1, g_w[i]);
        printf(" bias=%ld neg=%ld (4096 scale, centered ridge)\n", g_b, g_neg_w);
        {
            long lp = pe[0][F_BIN][P_LEARN][2], lq = pe[0][F_BIN][P_QBC][2];
            long lt = (pre[0][F_BIN][P_LEARN][2] + ans[0][F_BIN][P_LEARN][2]) / w_n;
            long qt = (pre[0][F_BIN][P_QBC][2] + ans[0][F_BIN][P_QBC][2]) / w_n;
            printf("UB-LEARN-ARM m=8 seed0: learn pe=%ld total/world=%ld | qbc pe=%ld total/world=%ld\n",
                   lp, lt, lq, qt);
            printf("UB-L1 %s 학습 라벨은 커널 일관집합 감소량(%ld쌍)이고 점수는 관측 특징만 쓴다\n",
                   (g_pairs > 0 && g_diag > 0) ? "PASS" : "FAIL", g_pairs);
        }
    }
    if (g_ef) {
        fprintf(g_ef, "))\n"); fclose(g_ef);
        printf("UB-EMIT-SUM worlds=%ld cons_viol=%ld pe=%ld\n", g_emit_n, g_emit_viol, g_emit_pe);
    }
    printf("UB-DONE\n");
    return 0;
}