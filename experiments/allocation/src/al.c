/* al.c — 0420: 관측 "수" vs "어디를 보는가"(배분), 그리고 기권 정책의 비용 프론티어.
 *
 * 0419 결과: 처음부터 m=14 로 균일 표집한 팔(pe 79)이 방향을 완벽히 아는 팔(142)보다 좋았다.
 * 그 이득이 **관측 수** 때문인지, **표집 방식** 때문인지 분리하지 못했다. 0420 의 세 질문:
 *   Q1 수 vs 방식 — m 을 8..64 로 늘린 곡선 위에서 m=14 가 어디에 놓이는가.
 *   Q2 배분 — 같은 m 에서 iid 대신 **출처 다양화**(cover) 표집이 더 나은가. 이것이 실행 가능한 지렛대다.
 *   Q3 기권 — 경계에서만 2건 더 보는 정책이 **같은 평균 비용**의 균일 표집 곡선보다 위에 있는가.
 *
 * 사전 등록 킬:
 *   K1 관측 수가 설명한다: |pe(14) - (pe(12)+pe(16))/2| 가 작다(=곡선이 매끄럽다).
 *   K2 배분이 이득: cover 가 iid 를 같은 m 에서 **두 시드 모두** 엄격히 이긴다 → 배분 채택.
 *   K3 기권이 열세: abstain 의 (평균비용, pe) 가 균일 곡선의 같은 비용 보간보다 나쁘다 → 기권 기각.
 *   K4 천장: 전수 관측에서 pe=0 이어야 한다(아니면 후보 공간 결함이지 관측 문제가 아니다).
 *   K5 Maru 재계산 + 변이 2종.
 *
 * 0419 함정 3건은 유지: iid 주 실험(quota 고정 할당량 금지), 보정 간선 후 blocked 확정,
 * 후보 원자는 **세계마다** 재계산. ES-MISS 에 해당하는 공집합 카운터를 게이트에 둔다.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 8
#define MAXCAND 4096
#define MAXATOM 128
#define MAXOBS 80
#define MAXE 64

static uint8_t E[N * N];
static int deg_out[N], deg_in[N], deg_tot[N];
static int blocked[N];
static uint32_t true_mask_v;

enum { G_UNIFORM = 0, G_HUB = 1, NG = 2 };
enum { P_IID = 0, P_COVER = 1, P_QUOTA = 2, P_ALL = 3, P_COVER_T = 4, NPROTO = 5 };

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static int axis = 0;          /* 0=출처(x), 1=대상(y): 판정이 읽는 끝점 */
static int ep(int p) { return axis ? (p % N) : (p / N); }

static long empty_cons = 0;    /* 일관 후보 집합이 공집합인 표본 수(0419 T3 회귀 감시) */
static long n_samples = 0;

/* ---------- 그래프 ---------- */
static int comps(int skip) {
    uint32_t seen = 0; int c = 0;
    if (skip >= 0) seen |= 1u << skip;
    for (int s = 0; s < N; s++) {
        if (seen & (1u << s)) continue;
        c++;
        uint32_t stack = 1u << s; seen |= 1u << s;
        while (stack) {
            int v = 0; while (!(stack & (1u << v))) v++;
            stack &= ~(1u << v);
            uint32_t nb = 0;
            for (int y = 0; y < N; y++) if ((E[v * N + y] || E[y * N + v]) && !(seen & (1u << y))) nb |= 1u << y;
            seen |= nb; stack |= nb;
        }
    }
    return c;
}
static int is_art(int v) { return comps(-1) < comps(v); }

static void build_world(int seed, int graph, int s) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(E, 0, sizeof E); memset(deg_out, 0, sizeof deg_out);
    memset(deg_in, 0, sizeof deg_in); memset(deg_tot, 0, sizeof deg_tot);
    int hub1 = (int)(rnd() % N), hub2 = (int)(rnd() % N);
    if (hub2 == hub1) hub2 = (hub1 + 1) % N;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (x == y) continue;
            int p = (graph == G_HUB) ? ((x == hub1 || x == hub2) ? 80 : 25) : 45;
            if ((int)(rnd() % 100) < p) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
        }
    /* 클래스: id<s (외연 정확히 s). 보정 간선을 먼저 넣고 그 뒤 확정(0419 T2 수정 유지) */
    for (int x = 0; x < N; x++) blocked[x] = (x < s);
    for (int x = 0; x < N; x++) {
        if (!blocked[x]) continue;
        if (axis == 0 && deg_out[x] == 0) {            /* 출처 축: 진출 간선 필요 */
            int y = (x + 1) % N;
            if (!E[x * N + y]) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
        }
        if (axis == 1 && deg_in[x] == 0) {              /* 대상 축: 진입 간선 필요 */
            int x2 = (x + 1) % N;
            if (!E[x2 * N + x]) { E[x2 * N + x] = 1; deg_out[x2]++; deg_in[x]++; }
        }
    }
    for (int x = 0; x < N; x++) deg_tot[x] = deg_out[x] + deg_in[x];
    true_mask_v = 0;
    for (int x = 0; x < N; x++) if (blocked[x]) true_mask_v |= 1u << x;
}

/* ---------- 후보(세계마다 재계산) ---------- */
typedef struct { uint32_t mask; int lits; char name[48]; } Cand;
static Cand cand[MAXCAND];
static int ncand;
static uint32_t am[MAXATOM]; static char an[MAXATOM][40]; static int natom;

static uint32_t mp(int (*f)(int)) { uint32_t m = 0; for (int x = 0; x < N; x++) if (f(x)) m |= 1u << x; return m; }
static int p_do2(int x) { return deg_out[x] >= 2; }
static int p_do3(int x) { return deg_out[x] >= 3; }
static int p_di1(int x) { return deg_in[x] >= 1; }
static int p_di2(int x) { return deg_in[x] >= 2; }
static int p_di3(int x) { return deg_in[x] >= 3; }
static int p_di4(int x) { return deg_in[x] >= 4; }
static int p_d2(int x) { return deg_tot[x] >= 2; }
static int p_d4(int x) { return deg_tot[x] >= 4; }
static int p_art(int x) { return is_art(x); }
static int p_m20(int x) { return x % 2 == 0; }
static int p_m21(int x) { return x % 2 == 1; }
static int p_m40(int x) { return x % 4 == 0; }
static int p_m41(int x) { return x % 4 == 1; }
static int p_m42(int x) { return x % 4 == 2; }
static int p_m43(int x) { return x % 4 == 3; }
static int p_l1(int x) { return x < 1; }
static int p_l2(int x) { return x < 2; }
static int p_l3(int x) { return x < 3; }
static int p_l4(int x) { return x < 4; }
static int p_l5(int x) { return x < 5; }
static int p_l6(int x) { return x < 6; }
static int p_l7(int x) { return x < 7; }

static void add_atom(uint32_t m, const char *nm) {
    if (natom >= MAXATOM) return;
    am[natom] = m & 0xFFu;
    snprintf(an[natom], sizeof an[natom], "%s", nm);
    natom++;
}
static void push_cand(uint32_t m, int lits, const char *nm) {
    m &= 0xFFu;
    for (int i = 0; i < ncand; i++) if (cand[i].mask == m) return;
    if (ncand >= MAXCAND) return;
    cand[ncand].mask = m; cand[ncand].lits = lits;
    snprintf(cand[ncand].name, sizeof cand[ncand].name, "%s", nm);
    ncand++;
}
static void build_cands(void) {
    natom = 0;
    add_atom(mp(p_do2), "deg_out>=2"); add_atom(mp(p_do3), "deg_out>=3");
    add_atom(mp(p_di1), "deg_in>=1"); add_atom(mp(p_di2), "deg_in>=2");
    add_atom(mp(p_di3), "deg_in>=3"); add_atom(mp(p_di4), "deg_in>=4");
    add_atom(mp(p_d2), "deg>=2"); add_atom(mp(p_d4), "deg>=4");
    add_atom(mp(p_art), "articulation");
    add_atom(mp(p_m20), "id%2==0"); add_atom(mp(p_m21), "id%2==1");
    add_atom(mp(p_m40), "id%4==0"); add_atom(mp(p_m41), "id%4==1");
    add_atom(mp(p_m42), "id%4==2"); add_atom(mp(p_m43), "id%4==3");
    add_atom(mp(p_l1), "id<1"); add_atom(mp(p_l2), "id<2"); add_atom(mp(p_l3), "id<3");
    add_atom(mp(p_l4), "id<4"); add_atom(mp(p_l5), "id<5"); add_atom(mp(p_l6), "id<6");
    add_atom(mp(p_l7), "id<7");
    int base = natom;
    for (int i = 0; i < base; i++) {
        char nm[48]; snprintf(nm, sizeof nm, "!%s", an[i]);
        add_atom(~am[i] & 0xFFu, nm);
    }
    ncand = 0;
    for (int i = 0; i < natom; i++) push_cand(am[i], 1, an[i]);
    for (int i = 0; i < natom; i++)
        for (int j = i + 1; j < natom; j++) {
            char nm[80]; snprintf(nm, sizeof nm, "%s & %s", an[i], an[j]);
            push_cand(am[i] & am[j], 2, nm);
        }
}

/* ---------- 관측 ---------- */
typedef struct { int src[MAXOBS], neg[MAXOBS], eid[MAXOBS], n; } Obs;

static int g_eid = -1;      /* 다음 obs_add 에 기록할 간선 id(-1 = 미기록) */
static void obs_add(Obs *o, int src, int isneg) {
    if (o->n >= MAXOBS) return;
    o->src[o->n] = src; o->neg[o->n] = isneg; o->eid[o->n] = g_eid; o->n++;
    g_eid = -1;
}
static int obs_nneg(const Obs *o) { int k = 0; for (int i = 0; i < o->n; i++) k += o->neg[i]; return k; }

static void sample(Obs *o, int proto, int m) {
    memset(o, 0, sizeof *o);
    int idx[MAXE], ne = 0;
    for (int p = 0; p < N * N; p++) if (E[p]) idx[ne++] = p;
    if (proto == P_QUOTA) {
        int nn = 0, np = 0;
        for (int x = 0; x < N && (nn < 3 || np < 5); x++)
            for (int y = 0; y < N; y++) {
                if (!E[x * N + y]) continue;
                int e = ep(x * N + y);
                if (blocked[e] && nn < 3) { obs_add(o, e, 1); nn++; }
                else if (!blocked[e] && np < 5) { obs_add(o, e, 0); np++; }
            }
        return;
    }
    if (proto == P_ALL) {
        for (int p = 0; p < ne; p++) { g_eid = idx[p]; obs_add(o, ep(idx[p]), blocked[ep(idx[p])]); }
        return;
    }
    /* 무작위 순서 */
    for (int i = ne - 1; i > 0; i--) { int j = (int)(rnd() % (uint64_t)(i + 1)); int t = idx[i]; idx[i] = idx[j]; idx[j] = t; }
    int take = m < ne ? m : ne;
    if (proto == P_IID) {
        for (int i = 0; i < take; i++) { g_eid = idx[i]; obs_add(o, ep(idx[i]), blocked[ep(idx[i])]); }
        return;
    }
    /* P_COVER: 출처 다양화 / P_COVER_T: 대상 다양화 — 술어의 인자 위치와 배분을 맞춘다.
     * picked[] 로 이미 쓴 간선을 표시한다. 표시가 없으면 2차 루프가 같은 간선을 재삽입해
     * 유효 표본이 줄어든다(0421 C2). */
    int used[N] = { 0 }, picked[MAXE], i = 0, np = 0;
    memset(picked, 0, sizeof picked);
    while (o->n < take && i < ne) {
        int key = (proto == P_COVER) ? (idx[i] / N)      /* 출처 */
                                     : (idx[i] % N);     /* 대상 */
        if (!used[key]) { used[key] = 1; picked[i] = 1; np++; g_eid = idx[i]; obs_add(o, ep(idx[i]), blocked[ep(idx[i])]); }
        i++;
    }
    i = 0;
    while (o->n < take && i < ne) {
        if (!picked[i]) { picked[i] = 1; np++; g_eid = idx[i]; obs_add(o, ep(idx[i]), blocked[ep(idx[i])]); }
        i++;
    }
    if (np > ne) np = ne;   /* 방어 */
}

static int consistent(uint32_t m, const Obs *o) {
    for (int i = 0; i < o->n; i++) {
        int b = (m >> o->src[i]) & 1u;
        if (o->neg[i] && !b) return 0;
        if (!o->neg[i] && b) return 0;
    }
    return 1;
}
static int excluded(uint32_t m) {
    int n = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && ((m >> ep(p)) & 1u)) n++;
    return n;
}

static int cons_idx[MAXCAND], ncons;
static void collect(const Obs *o) {
    ncons = 0;
    for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask, o)) cons_idx[ncons++] = i;
    if (!ncons) empty_cons++;
    n_samples++;
}

typedef struct { uint32_t mask; int found; int lits; } Pick;
static Pick select_dir(const Obs *o, int want_max) {
    collect(o);
    Pick best = { 0, 0, 0 };
    int bestex = want_max ? -1 : (1 << 30);
    for (int k = 0; k < ncons; k++) {
        int i = cons_idx[k];
        int ex = excluded(cand[i].mask);
        if (!best.found) { best.mask = cand[i].mask; best.found = 1; best.lits = cand[i].lits; bestex = ex; continue; }
        if (cand[i].lits < best.lits || (cand[i].lits == best.lits && (want_max ? (ex > bestex) : (ex < bestex)))) {
            best.mask = cand[i].mask; best.lits = cand[i].lits; bestex = ex;
        }
    }
    return best;
}

typedef struct { long pe, exact, n; } Score;
static void score(const Pick *pk, Score *s) {
    s->n++;
    if (!pk->found) { s->pe += N * N; return; }
    if (pk->mask == true_mask_v) s->exact++;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            int e = axis ? y : x;
            int pred = E[x * N + y] && !((pk->mask >> e) & 1u);
            int tr = E[x * N + y] && !blocked[e];
            if (pred != tr) s->pe++;
        }
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    const char *emit_src = (argc > 2 && strcmp(argv[2], "-") != 0) ? argv[2] : NULL;
    int seed0 = argc > 3 ? atoi(argv[3]) : 101;
    const char *emit_tgt = (argc > 4 && strcmp(argv[4], "-") != 0) ? argv[4] : NULL;
    static const int msweep[7] = { 8, 12, 14, 16, 20, 32, 64 };

    static Score curve[2][NG][2][7][2];
    static Score alloc_s[2][NG][2][3][3];
    static Score fullv[2][NG][2];
    static long empty_at[2];
    memset(curve, 0, sizeof curve); memset(alloc_s, 0, sizeof alloc_s); memset(fullv, 0, sizeof fullv);

    for (int ax = 0; ax < 2; ax++) {
        axis = ax;
        long emit_pe = 0, emit_viol = 0, emit_n = 0;
        const char *ep_path = ax == 0 ? emit_src : emit_tgt;
        FILE *ef = NULL;
        if (ep_path) { ef = fopen(ep_path, "w"); if (ef) fprintf(ef, ";; allocation 상태: axis=%s iid m=14, s=1..7\n(define al-worlds (list\n", ax ? "target" : "source"); }
        for (int g = 0; g < NG; g++)
            for (int sd = 0; sd < 2; sd++)
                for (int s = 1; s <= 7; s++)
                    for (int w = 0; w < worlds; w++) {
                        build_world((sd ? seed0 + 1000 : seed0) + w * 11 + s, g, s);
                        build_cands();
                        for (int mi = 0; mi < 7; mi++) {
                            Obs o; sample(&o, P_IID, msweep[mi]);
                            { Pick pm = select_dir(&o, 1); score(&pm, &curve[ax][g][sd][mi][0]); }
                            int nn = obs_nneg(&o);
                            { Pick pe = select_dir(&o, (2 * nn >= o.n) ? 1 : 0); score(&pe, &curve[ax][g][sd][mi][1]); }
                            if (ef && g == G_UNIFORM && sd == 0 && mi == 2) {
                                Obs o14 = o;
                                Pick p14 = select_dir(&o14, 1);
                                emit_n++;
                                for (int x = 0; x < N; x++)
                                    for (int y = 0; y < N; y++) {
                                        int e2 = axis ? y : x;
                                        int pred = E[x * N + y] && !((p14.mask >> e2) & 1u);
                                        int tr = E[x * N + y] && !blocked[e2];
                                        if (pred != tr) emit_pe++;
                                    }
                                emit_viol += consistent(p14.mask, &o14) ? 0 : 1;
                                fprintf(ef, "  (list (list");
                                for (int p2 = 0; p2 < N * N; p2++) fprintf(ef, " %d", (int)E[p2]);
                                fprintf(ef, ") (list");
                                for (int i2 = 0; i2 < o14.n; i2++) fprintf(ef, " %d", o14.src[i2]);
                                fprintf(ef, ") (list");
                                for (int i2 = 0; i2 < o14.n; i2++) fprintf(ef, " %d", o14.neg[i2]);
                                fprintf(ef, ") (list");
                                for (int x = 0; x < N; x++) fprintf(ef, " %d", (int)((p14.mask >> x) & 1u));
                                fprintf(ef, ") (list");
                                for (int x = 0; x < N; x++) fprintf(ef, " %d", (int)((true_mask_v >> x) & 1u));
                                fprintf(ef, ") (list");
                                for (int i2 = 0; i2 < o14.n; i2++) fprintf(ef, " %d", o14.eid[i2]);
                                fprintf(ef, "))\n");
                            }
                        }
                        for (int mi = 0; mi < 3; mi++) {
                            Obs a; sample(&a, P_IID, msweep[mi]);
                            { Pick pk = select_dir(&a, 1); score(&pk, &alloc_s[ax][g][sd][mi][0]); }
                            Obs b; sample(&b, P_COVER, msweep[mi]);
                            { Pick pk = select_dir(&b, 1); score(&pk, &alloc_s[ax][g][sd][mi][1]); }
                            Obs c; sample(&c, P_COVER_T, msweep[mi]);
                            { Pick pk = select_dir(&c, 1); score(&pk, &alloc_s[ax][g][sd][mi][2]); }
                        }
                        Obs f; sample(&f, P_ALL, 0);
                        { Pick pk = select_dir(&f, 1); score(&pk, &fullv[ax][g][sd]); }
                    }
        if (ef) {
            fprintf(ef, "))\n"); fclose(ef);
            printf("AL2-EMIT axis=%s worlds=%ld pe=%ld cons_viol=%ld\n", ax ? "tgt" : "src", emit_n, emit_pe, emit_viol);
        }
        empty_at[ax] = empty_cons;
    }

    printf("AL2-FIXTURE worlds=%d seeds=2 graphs=2 s=1..7 axes=src,tgt\n", worlds);
    for (int ax = 0; ax < 2; ax++)
        for (int g = 0; g < NG; g++) {
            printf("AL2-CURVE axis=%s graph=%s", ax ? "tgt" : "src", g == G_UNIFORM ? "uniform" : "hub");
            for (int mi = 0; mi < 3; mi++)
                printf(" m%d=%ld", msweep[mi], curve[ax][g][0][mi][0].pe + curve[ax][g][1][mi][0].pe);
            printf(" full=%ld\n", fullv[ax][g][0].pe + fullv[ax][g][1].pe);
        }
    for (int ax = 0; ax < 2; ax++)
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < 3; mi++)
                printf("AL2-ALLOC axis=%s graph=%s m=%d iid=%ld cover_matching=%ld cover_other=%ld\n",
                       ax ? "tgt" : "src", g == G_UNIFORM ? "uniform" : "hub", msweep[mi],
                       alloc_s[ax][g][0][mi][0].pe + alloc_s[ax][g][1][mi][0].pe,
                       (ax ? alloc_s[ax][g][0][mi][2].pe + alloc_s[ax][g][1][mi][2].pe
                           : alloc_s[ax][g][0][mi][1].pe + alloc_s[ax][g][1][mi][1].pe),
                       (ax ? alloc_s[ax][g][0][mi][1].pe + alloc_s[ax][g][1][mi][1].pe
                           : alloc_s[ax][g][0][mi][2].pe + alloc_s[ax][g][1][mi][2].pe));
    for (int ax = 0; ax < 2; ax++)
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < 3; mi++)
                printf("AL2-PERSEED axis=%s m=%d iid=%ld,%ld match=%ld,%ld\n",
                       ax ? "tgt" : "src", msweep[mi],
                       alloc_s[ax][g][0][mi][0].pe, alloc_s[ax][g][1][mi][0].pe,
                       (ax ? alloc_s[ax][g][0][mi][2].pe : alloc_s[ax][g][0][mi][1].pe),
                       (ax ? alloc_s[ax][g][1][mi][2].pe : alloc_s[ax][g][1][mi][1].pe));

    /* ---- K 판정 ---- */
    {
        int k1 = 1, k2 = 1, k2s = 1, k3 = 1, k4 = 1;
        for (int g = 0; g < NG; g++)
            for (int mi = 0; mi < 3; mi++) {
                if (alloc_s[1][g][0][mi][2].pe || alloc_s[1][g][1][mi][2].pe) k1 = 0;   /* 대상 축: cover_tgt = 0 */
                for (int sd2 = 0; sd2 < 2; sd2++) {
                    if (!(alloc_s[1][g][sd2][mi][1].pe > alloc_s[1][g][sd2][mi][0].pe)) {
                        k2 = 0;                                    /* 사전 등록: 전 구간 */
                        if (msweep[mi] >= 12) k2s = 0;             /* 범위 한정: m>=12 */
                    }
                }
                if (alloc_s[0][g][0][mi][1].pe || alloc_s[0][g][1][mi][1].pe) k3 = 0;    /* 출처 축: cover_src = 0 */
                for (int sd2 = 0; sd2 < 2; sd2++)                                          /* 출처 축: cover_tgt > iid (두 시드) */
                    if (!(alloc_s[0][g][sd2][mi][2].pe > alloc_s[0][g][sd2][mi][0].pe)) k3 = 0;
            }
        for (int ax = 0; ax < 2; ax++) for (int g = 0; g < NG; g++)
            if (fullv[ax][g][0].pe + fullv[ax][g][1].pe) k4 = 0;
        printf("AL2-K1 %s 대상 축 cover_tgt=0 (m=8,12,14 · 2그래프 · 2시드)\n", k1 ? "PASS" : "FAIL");
        for (int g = 0; g < NG; g++)
            for (int sd2 = 0; sd2 < 2; sd2++)
                for (int mi = 0; mi < 3; mi++)
                    if (!(alloc_s[1][g][sd2][mi][1].pe > alloc_s[1][g][sd2][mi][0].pe))
                        printf("AL2-K2-CELL graph=%d seedidx=%d m=%d iid=%ld cover_src=%ld\n",
                               g, sd2, msweep[mi], alloc_s[1][g][sd2][mi][0].pe, alloc_s[1][g][sd2][mi][1].pe);
        printf("AL2-K2 %s 대상 축 cover_src > iid 전 구간(사전 등록)\n", k2 ? "PASS" : "FAIL");
        printf("AL2-K2-SCOPE %s m>=12 에서만 (m=8 은 잡음 구간)\n", k2s ? "PASS" : "FAIL");
        printf("AL2-K3 %s 출처 축 cover_src=0 이고 cover_tgt > iid (0420 재현)\n", k3 ? "PASS" : "FAIL");
        printf("AL2-K4 %s 전수 관측 pe=0 두 축\n", k4 ? "PASS" : "FAIL");
    }
    printf("AL2-EMPTY empty_cons_set=%ld(축별 누적)\n", empty_at[0] + empty_at[1]);
    printf("AL2-DONE\n");
    return 0;
}
