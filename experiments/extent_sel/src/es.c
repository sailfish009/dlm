/* es.c — 0419: 외연 추정 → 배제 방향 자동 선택.
 *
 * 0418 은 "선택 규칙 방향은 클래스 외연 크기가 정한다"를 측정했지만 **방향을 알고 있다고 가정**했다.
 * 여기서는 관측만으로 방향을 고른다.
 *
 * ── 0418 픽스처의 함정 2건을 먼저 계측·제거한다 ───────────────────────────────
 * T1 (고정 할당량 샘플러): 0418 build_world 는 x 오름차순으로 위반 3 + 긍정 5 를 채운다. 두 할당량이
 *    차면 관측 위반 비율은 참 외연과 무관하게 항상 3/8 이고, 외연 7/8 에서는 비차단 노드가 1개뿐이라
 *    긍정이 고갈된다. → 외연 추정기(emp_edge)가 참 신호 없이 3/8 = 0.375 < 0.5 만 읽고 항상
 *    '최소 배제' 를 고르게 된다. 그래서 주 실험은 **iid-edge 표집**으로 한다.
 * T2 (차단 확정 뒤 보정 간선): blocked 를 deg_in 으로 확정한 뒤 deg_out==0 인 차단 노드에 간선을
 *    추가하며 deg_in 을 올린다. 최종 deg_in 과 판정 시점 deg_in 이 어긋날 수 있다.
 *    → 0419 는 간선 보정을 **blocked 확정 이전**으로 옮기고, 이동으로 판정이 바뀐 건수를 공시한다.
 *
 * ── 설계 ─────────────────────────────────────────────────────────────────────
 * 그래프 2종: uniform(45%) / hub(허브 2개 진출 80%, 나머지 25%).
 * 클래스 패밀리: id<s (s=1..7, 외연 정확히 s) / deg_in>=k (k=1..4, 외연 가변).
 * 관측 프로토콜 2종:
 *   iid    — E 간선에서 m개를 균일 무작위 표집(비복원)하고 참 부호 기록. p̂ 가 불편.
 *   quota  — 0418 방식(위반 3 + 긍정 5, x 오름차순). 아티팩트 대조군.
 * 팔 8종:
 *   fixed_min / fixed_max   방향 고정(0418)
 *   oracle_dir              참 외연으로 방향(상한)
 *   emp_edge                p̂ = n_neg/m, 2*n_neg >= m 이면 최대배제
 *   emp_node                p̂ = 고유 차단 출처 / 고유 출처
 *   vs_median               일관 후보 집합의 중앙 외연(집합 단위 다수결; 0415 결론과 연결)
 *   emp_abstain             경계(|2 n_neg - m| 작음)에서 iid 관측 2건 추가 후 재판정
 *   emp_ext                 같은 예산(m+2)을 적응 없이 쓰는 대조(기권 이득 분리)
 *
 * 지표: pair_err(64 순서쌍), node_err(8 엔티티), exact(마스크 일치).
 * 정수만 사용. 마스크 uint32_t(하위 8비트), 시프트 0..7 명시.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 8
#define MAXCAND 4096
#define MAXATOM 128
#define MAXOBS 32
#define MAXE 64

static uint8_t E[N * N];
static int deg_out[N], deg_in[N], deg_tot[N];
static int blocked[N];
static uint32_t true_mask_v;

enum { G_UNIFORM = 0, G_HUB = 1, NG = 2 };
enum { CLS_ID = 0, CLS_DEG = 1, NCLS = 2 };
enum { P_IID = 0, P_QUOTA = 1, NPROTO = 2 };
enum { A_FIXED_MIN, A_FIXED_MAX, A_ORACLE, A_EMP_EDGE, A_EMP_NODE, A_VS_MEDIAN, A_EMP_ABSTAIN, A_EMP_EXT, NA };
static const char *arm_name[NA] = {
    "fixed_min", "fixed_max", "oracle_dir", "emp_edge", "emp_node", "vs_median", "emp_abstain", "emp_ext"
};

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

/* ---------- 함정 계측 ---------- */
static long trap_forced = 0;        /* 보정 간선 삽입 횟수 */
static long trap_deg_change = 0;    /* 보정으로 deg_in 이 바뀌어 판정이 달라진 엔티티 수 */
static long trap_pos_short = 0;     /* quota 에서 긍정이 5 미만인 세계 수 */
static long trap_neg_exhaust = 0;   /* quota 에서 위반이 3 미만인 세계 수 */
static long trap_worlds = 0;
static long quota_neg_sum = 0, quota_pos_sum = 0;

/* ---------- 그래프 ---------- */
static int comps(int skip) {
    uint32_t seen = 0;
    int c = 0;
    if (skip >= 0) seen |= 1u << skip;
    for (int s = 0; s < N; s++) {
        if (seen & (1u << s)) continue;
        c++;
        uint32_t stack = 1u << s;
        seen |= 1u << s;
        while (stack) {
            int v = 0;
            while (!(stack & (1u << v))) v++;
            stack &= ~(1u << v);
            uint32_t nb = 0;
            for (int y = 0; y < N; y++) if ((E[v * N + y] || E[y * N + v]) && !(seen & (1u << y))) nb |= 1u << y;
            seen |= nb;
            stack |= nb;
        }
    }
    return c;
}
static int is_art(int v) { return comps(-1) < comps(v); }

/* blocked 확정 → 보정 간선 → deg 재계산 순서(T2 수정). 두 순서의 차이를 계측한다. */
static void build_world(int seed, int graph, int cls, int clsarg) {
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
    /* 구(0418) 순서: blocked 를 먼저 확정하고 보정 간선을 넣는다 → 판정 시점 deg_in 과 최종 deg_in 불일치 */
    int blocked_old[N];
    for (int x = 0; x < N; x++)
        blocked_old[x] = (cls == CLS_DEG) ? (deg_in[x] >= clsarg) : (x < clsarg);
    int old_forced = 0;
    for (int x = 0; x < N; x++)
        if (blocked_old[x] && deg_out[x] == 0) {
            int y = (x + 1) % N;
            if (!E[x * N + y]) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; old_forced++; }
            else { E[x * N + y] = 1; }   /* 이미 있으면 추가 없음 */
        }
    /* 신(0419) 순서: 보정 간선을 먼저 넣고, 그 뒤 최종 deg_in 으로 blocked 확정 */
    /* 위에서 이미 보정이 끝났으므로 최종 deg_in 으로 판정한다 = 신 순서와 동일 결과 */
    for (int x = 0; x < N; x++)
        blocked[x] = (cls == CLS_DEG) ? (deg_in[x] >= clsarg) : (x < clsarg);
    int changed = 0;
    for (int x = 0; x < N; x++) if (blocked[x] != blocked_old[x]) changed++;
    /* deg_out==0 인데 차단인 노드가 남는 경우(보정이 blocked 확정 뒤라 놓친 것) 추가 보정 */
    int late = 0;
    for (int x = 0; x < N; x++)
        if (blocked[x] && deg_out[x] == 0) {
            int y = (x + 1) % N;
            if (!E[x * N + y]) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; late++; }
        }
    if (cls == CLS_DEG && late) {   /* 늦은 보정이 deg_in 을 바꿨으면 다시 확정(고정점 1회) */
        for (int x = 0; x < N; x++) blocked[x] = (deg_in[x] >= clsarg);
    }
    for (int x = 0; x < N; x++) deg_tot[x] = deg_out[x] + deg_in[x];
    trap_forced += old_forced + late;
    trap_deg_change += changed;
    true_mask_v = 0;
    for (int x = 0; x < N; x++) if (blocked[x]) true_mask_v |= 1u << x;
}

/* ---------- 후보 ---------- */
typedef struct { uint32_t mask; int lits; char name[48]; } Cand;
static Cand cand[MAXCAND];
static int ncand;
static uint32_t amask[MAXATOM];
static int alits[MAXATOM];
static char aname[MAXATOM][40];
static int natom;

static uint32_t mask_pred(int (*f)(int)) {
    uint32_t m = 0;
    for (int x = 0; x < N; x++) if (f(x)) m |= 1u << x;
    return m;
}
static int p_do2(int x) { return deg_out[x] >= 2; }
static int p_do3(int x) { return deg_out[x] >= 3; }
static int p_di1(int x) { return deg_in[x] >= 1; }
static int p_di2(int x) { return deg_in[x] >= 2; }
static int p_di3(int x) { return deg_in[x] >= 3; }
static int p_di4(int x) { return deg_in[x] >= 4; }
static int p_d2(int x) { return deg_tot[x] >= 2; }
static int p_d4(int x) { return deg_tot[x] >= 4; }
static int p_art(int x) { return is_art(x); }
static int p_m2_0(int x) { return x % 2 == 0; }
static int p_m2_1(int x) { return x % 2 == 1; }
static int p_m4_0(int x) { return x % 4 == 0; }
static int p_m4_1(int x) { return x % 4 == 1; }
static int p_m4_2(int x) { return x % 4 == 2; }
static int p_m4_3(int x) { return x % 4 == 3; }
static int p_lt1(int x) { return x < 1; }
static int p_lt2(int x) { return x < 2; }
static int p_lt3(int x) { return x < 3; }
static int p_lt4(int x) { return x < 4; }
static int p_lt5(int x) { return x < 5; }
static int p_lt6(int x) { return x < 6; }
static int p_lt7(int x) { return x < 7; }

static void add_atom(uint32_t m, const char *nm) {
    if (natom >= MAXATOM) return;
    amask[natom] = m & 0xFFu;
    alits[natom] = 1;
    snprintf(aname[natom], sizeof aname[natom], "%s", nm);
    natom++;
}

static void build_atoms(void) {
    natom = 0;
    add_atom(mask_pred(p_do2), "deg_out>=2");
    add_atom(mask_pred(p_do3), "deg_out>=3");
    add_atom(mask_pred(p_di1), "deg_in>=1");
    add_atom(mask_pred(p_di2), "deg_in>=2");
    add_atom(mask_pred(p_di3), "deg_in>=3");
    add_atom(mask_pred(p_di4), "deg_in>=4");
    add_atom(mask_pred(p_d2), "deg>=2");
    add_atom(mask_pred(p_d4), "deg>=4");
    add_atom(mask_pred(p_art), "articulation");
    add_atom(mask_pred(p_m2_0), "id%2==0");
    add_atom(mask_pred(p_m2_1), "id%2==1");
    add_atom(mask_pred(p_m4_0), "id%4==0");
    add_atom(mask_pred(p_m4_1), "id%4==1");
    add_atom(mask_pred(p_m4_2), "id%4==2");
    add_atom(mask_pred(p_m4_3), "id%4==3");
    add_atom(mask_pred(p_lt1), "id<1");
    add_atom(mask_pred(p_lt2), "id<2");
    add_atom(mask_pred(p_lt3), "id<3");
    add_atom(mask_pred(p_lt4), "id<4");
    add_atom(mask_pred(p_lt5), "id<5");
    add_atom(mask_pred(p_lt6), "id<6");
    add_atom(mask_pred(p_lt7), "id<7");
    int base = natom;
    for (int i = 0; i < base; i++) {
        char nm[48];
        snprintf(nm, sizeof nm, "!%s", aname[i]);
        add_atom(~amask[i] & 0xFFu, nm);
    }
}

static void push_cand(uint32_t m, int lits, const char *nm) {
    m &= 0xFFu;
    for (int i = 0; i < ncand; i++) if (cand[i].mask == m) return;
    if (ncand >= MAXCAND) return;
    cand[ncand].mask = m;
    cand[ncand].lits = lits;
    snprintf(cand[ncand].name, sizeof cand[ncand].name, "%s", nm);
    ncand++;
}

static void build_cands(void) {
    natom = 0;
    build_atoms();
    ncand = 0;
    for (int i = 0; i < natom; i++) push_cand(amask[i], alits[i], aname[i]);
    for (int i = 0; i < natom; i++)
        for (int j = i + 1; j < natom; j++) {
            char nm[80];
            snprintf(nm, sizeof nm, "%s & %s", aname[i], aname[j]);
            push_cand(amask[i] & amask[j], alits[i] + alits[j], nm);
        }
}

/* ---------- 관측 ---------- */
typedef struct { int src[MAXOBS]; int neg[MAXOBS]; int n, m_total; } Obs;

static void obs_clear(Obs *o) { o->n = 0; o->m_total = 0; }

static void obs_add(Obs *o, int src, int isneg) {
    if (o->n >= MAXOBS) return;
    o->src[o->n] = src;
    o->neg[o->n] = isneg;
    o->n++;
    o->m_total++;
}

static void sample_iid(Obs *o, int m) {
    int idx[MAXE], ne = 0;
    for (int p = 0; p < N * N; p++) if (E[p]) idx[ne++] = p;
    for (int i = ne - 1; i > 0; i--) {          /* Fisher-Yates */
        int j = (int)(rnd() % (uint64_t)(i + 1));
        int t = idx[i]; idx[i] = idx[j]; idx[j] = t;
    }
    int take = m < ne ? m : ne;
    for (int i = 0; i < take; i++) {
        int p = idx[i];
        obs_add(o, p / N, blocked[p / N]);
    }
}

static void sample_quota(Obs *o) {
    int nn = 0, np = 0;
    for (int x = 0; x < N && (nn < 3 || np < 5); x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            if (blocked[x] && nn < 3) { obs_add(o, x, 1); nn++; }
            else if (!blocked[x] && np < 5) { obs_add(o, x, 0); np++; }
        }
    trap_worlds++;
    quota_neg_sum += nn;
    quota_pos_sum += np;
    if (np < 5) trap_pos_short++;
    if (nn < 3) trap_neg_exhaust++;
}

static int consistent(uint32_t m, const Obs *o) {
    for (int i = 0; i < o->n; i++) {
        int b = (m >> o->src[i]) & 1u;
        if (o->neg[i] && !b) return 0;
        if (!o->neg[i] && b) return 0;
    }
    return 1;
}

static int excluded_edges(uint32_t m) {
    int n = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && ((m >> (p / N)) & 1u)) n++;
    return n;
}

/* ---------- 선택 ---------- */
typedef struct { uint32_t mask; int found; int idx; int lits; } Pick;

/* 일관 후보 목록을 한 번만 만들어 팔들이 공유한다. */
static int cons_idx[MAXCAND], ncons;

static void collect_consistent(const Obs *o) {
    ncons = 0;
    for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask, o)) cons_idx[ncons++] = i;
}

static Pick select_dir(int want_max) {
    Pick best = { 0, 0, -1, 0 };
    int bestex = want_max ? -1 : (1 << 30);
    for (int k = 0; k < ncons; k++) {
        int i = cons_idx[k];
        int ex = excluded_edges(cand[i].mask);
        if (!best.found) { best.mask = cand[i].mask; best.found = 1; best.idx = i; best.lits = cand[i].lits; bestex = ex; continue; }
        int better = 0;
        if (cand[i].lits < best.lits) better = 1;
        else if (cand[i].lits == best.lits && (want_max ? (ex > bestex) : (ex < bestex))) better = 1;
        if (better) { best.mask = cand[i].mask; best.idx = i; best.lits = cand[i].lits; bestex = ex; }
    }
    return best;
}

static int popc(uint32_t m) { int n = 0; for (int i = 0; i < N; i++) n += (int)((m >> i) & 1u); return n; }

static Pick select_median(void) {
    Pick best = { 0, 0, -1, 0 };
    int cnt[N + 1];
    memset(cnt, 0, sizeof cnt);
    for (int k = 0; k < ncons; k++) cnt[popc(cand[cons_idx[k]].mask)]++;
    int total = ncons, acc = 0, med = 0;
    for (int s = 0; s <= N; s++) { acc += cnt[s]; if (acc * 2 >= total) { med = s; break; } }
    int bestex = 1 << 30;
    for (int k = 0; k < ncons; k++) {
        int i = cons_idx[k];
        if (popc(cand[i].mask) != med) continue;
        int ex = excluded_edges(cand[i].mask);
        if (!best.found || cand[i].lits < best.lits || (cand[i].lits == best.lits && ex < bestex)) {
            best.mask = cand[i].mask; best.found = 1; best.idx = i; best.lits = cand[i].lits; bestex = ex;
        }
    }
    return best;
}

/* ---------- 채점 ---------- */
typedef struct { long pe, ne, exact, n; } Score;

static void score_pick(const Pick *pk, Score *sc) {
    sc->n++;
    if (!pk->found) { sc->pe += N * N; sc->ne += N; return; }
    uint32_t m = pk->mask;
    if (m == true_mask_v) sc->exact++;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            int pred = E[x * N + y] && !((m >> x) & 1u);
            int tr = E[x * N + y] && !blocked[x];
            if (pred != tr) sc->pe++;
        }
    for (int x = 0; x < N; x++) {
        int a = (m >> x) & 1u, b = (true_mask_v >> x) & 1u;
        if (a != b) sc->ne++;
    }
}

/* 추정기 */
static int obs_n_neg(const Obs *o) { int k = 0; for (int i = 0; i < o->n; i++) k += o->neg[i]; return k; }

static int obs_distinct(const Obs *o, int want_neg, int *out) {
    int seen[N] = { 0 }, k = 0;
    for (int i = 0; i < o->n; i++) {
        if (want_neg && !o->neg[i]) continue;
        if (seen[o->src[i]]) continue;
        seen[o->src[i]] = 1;
        if (out) out[k] = o->src[i];
        k++;
    }
    return k;
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 12;
    int seed0 = argc > 3 ? atoi(argv[3]) : 101;
    char emitpath[256]; emitpath[0] = 0;
    if (argc > 2 && strcmp(argv[2], "-") != 0) snprintf(emitpath, sizeof emitpath, "%s", argv[2]);
    long emit_pe = 0, emit_viol = 0, emit_n = 0;
    FILE *ef = emitpath[0] ? fopen(emitpath, "w") : NULL;
    if (ef) fprintf(ef, ";; extent_sel 상태: iid m=12, uniform, 클래스 id<s (s=1..7)\n(define es-worlds (list\n");

    static Score sc[NPROTO][3][NA];          /* 전체 */
    static Score amb[NPROTO][3][NA];         /* 일관 후보 2개 이상(방향이 결과를 바꾸는 구간) */
    static Score det[N + 1][NA];             /* iid m=12, 외연 s 별 */
    static long ns[N + 1][NPROTO][3];        /* s 별 표본 수 */
    static long cons_sum[NPROTO][3], cons_worlds[NPROTO][3];
    static long miss[NA]; memset(miss, 0, sizeof miss);
    memset(sc, 0, sizeof sc); memset(amb, 0, sizeof amb); memset(det, 0, sizeof det);
    memset(ns, 0, sizeof ns); memset(cons_sum, 0, sizeof cons_sum); memset(cons_worlds, 0, sizeof cons_worlds);
    static const int ms[3] = { 8, 12, 16 };

    printf("ES-FIXTURE worlds=%d entities=%d atoms=%d candidates=<=%d observable-source=all-8\n", worlds, N, 55, MAXCAND);

    for (int g = 0; g < NG; g++)
        for (int cls = 0; cls < NCLS; cls++)
            for (int s = (cls == CLS_ID ? 1 : 1); s <= (cls == CLS_ID ? 7 : 4); s++)
                for (int w = 0; w < worlds; w++) {
                    build_world(seed0 + w * 7 + s, g, cls, s);
                    build_cands();          /* 세계별 deg/art 로 원자 마스크 재계산(필수) */
                    for (int pr = 0; pr < NPROTO; pr++)
                        for (int mi = 0; mi < 3; mi++) {
                            Obs o;
                            obs_clear(&o);
                            if (pr == P_IID) sample_iid(&o, ms[mi]);
                            else sample_quota(&o);
                            Obs o0 = o;                  /* 기준 관측(기권·확장 팔이 늘리기 전) */
                            collect_consistent(&o0);
                            int ncons0 = ncons;
                            int nneg = obs_n_neg(&o0);
                            int dn_all = obs_distinct(&o0, 0, 0);
                            int dn_neg = obs_distinct(&o0, 1, 0);
                            int dir_edge = (2 * nneg >= o0.m_total) ? 1 : 0;
                            int dir_node = (dn_all && 2 * dn_neg >= dn_all) ? 1 : 0;
                            int dir_oracle = (2 * popc(true_mask_v) >= N) ? 1 : 0;
                            Pick picks[NA];
                            picks[A_FIXED_MIN] = select_dir(0);
                            picks[A_FIXED_MAX] = select_dir(1);
                            picks[A_ORACLE] = select_dir(dir_oracle);
                            picks[A_EMP_EDGE] = select_dir(dir_edge);
                            picks[A_EMP_NODE] = select_dir(dir_node);
                            picks[A_VS_MEDIAN] = select_median();
                            /* 기권 팔: 경계에서 iid 2건 추가 */
                            Obs o1 = o0;
                            int dd = 2 * nneg - o0.m_total;
                            if (dd < 0) dd = -dd;
                            if (dd * 4 < o0.m_total) {                    /* 경계: |p̂-1/2| < 1/8 */
                                for (int k = 0; k < 2; k++) {
                                    int idx[MAXE], ne = 0;
                                    for (int p2 = 0; p2 < N * N; p2++) if (E[p2]) idx[ne++] = p2;
                                    if (ne) { int p2 = idx[(int)(rnd() % (uint64_t)ne)]; obs_add(&o1, p2 / N, blocked[p2 / N]); }
                                }
                                collect_consistent(&o1);
                            } else collect_consistent(&o1);
                            int nneg2 = obs_n_neg(&o1);
                            int dir_abs = (2 * nneg2 >= o1.m_total) ? 1 : 0;
                            picks[A_EMP_ABSTAIN] = select_dir(dir_abs);
                            /* 같은 예산 대조: 처음부터 m+2 관측 */
                            {
                                Obs o2;
                                obs_clear(&o2);
                                if (pr == P_IID) sample_iid(&o2, ms[mi] + 2); else sample_quota(&o2);
                                collect_consistent(&o2);
                                int nn2 = obs_n_neg(&o2);
                                picks[A_EMP_EXT] = select_dir((2 * nn2 >= o2.m_total) ? 1 : 0);
                            }
                            collect_consistent(&o0);  /* 기준 관측으로 복원 */
                            for (int a = 0; a < NA; a++) {
                                score_pick(&picks[a], &sc[pr][mi][a]);
                                if (ncons0 >= 2) score_pick(&picks[a], &amb[pr][mi][a]);
                                if (pr == P_IID && mi == 1 && cls == CLS_ID) score_pick(&picks[a], &det[s][a]);
                                if (!picks[a].found) miss[a]++;
                            }
                            cons_sum[pr][mi] += ncons0;
                            cons_worlds[pr][mi]++;
                            if (pr == P_IID && mi == 1 && cls == CLS_ID) ns[s][0][1]++;
                            if (ef && pr == P_IID && mi == 1 && g == G_UNIFORM && cls == CLS_ID) {
                                Pick pe = picks[A_EMP_EDGE];
                                emit_n++;
                                for (int x = 0; x < N; x++)
                                    for (int y = 0; y < N; y++) {
                                        int pred = E[x * N + y] && !((pe.mask >> x) & 1u);
                                        int tr = E[x * N + y] && !blocked[x];
                                        if (pred != tr) emit_pe++;
                                    }
                                emit_viol += consistent(pe.mask, &o0) ? 0 : 1;
                                fprintf(ef, "  (list (list");
                                for (int p2 = 0; p2 < N * N; p2++) fprintf(ef, " %d", (int)E[p2]);
                                fprintf(ef, ") (list");
                                for (int i2 = 0; i2 < o0.n; i2++) fprintf(ef, " %d", o0.src[i2]);
                                fprintf(ef, ") (list");
                                for (int i2 = 0; i2 < o0.n; i2++) fprintf(ef, " %d", o0.neg[i2]);
                                fprintf(ef, ") (list");
                                for (int x = 0; x < N; x++) fprintf(ef, " %d", (int)((pe.mask >> x) & 1u));
                                fprintf(ef, ") (list");
                                for (int x = 0; x < N; x++) fprintf(ef, " %d", (int)((true_mask_v >> x) & 1u));
                                fprintf(ef, ") %d)\n", s);
                            }
                        }
                }

    for (int pr = 0; pr < NPROTO; pr++)
        for (int mi = 0; mi < 3; mi++)
            for (int a = 0; a < NA; a++) {
                Score *x = &sc[pr][mi][a];
                printf("ES-TOT proto=%s m=%d arm=%-11s pair_err=%-6ld node_err=%-3ld exact=%-4ld/%ld\n",
                       pr == P_IID ? "iid" : "quota", pr == P_IID ? ms[mi] : 8,
                       arm_name[a], x->pe, x->ne, x->exact, x->n);
            }

    for (int pr = 0; pr < NPROTO; pr++)
        for (int mi = 0; mi < 3; mi++)
            printf("ES-CONS proto=%s m=%d consistent_avg=%ld/%d\n",
                   pr == P_IID ? "iid" : "quota", pr == P_IID ? ms[mi] : 8,
                   cons_worlds[pr][mi] ? cons_sum[pr][mi] / cons_worlds[pr][mi] : 0, ncand);

    printf("ES-AMB-POP proto=iid m=12 n=%ld/%ld\n", amb[P_IID][1][A_FIXED_MIN].n, sc[P_IID][1][A_FIXED_MIN].n);
    for (int a = 0; a < NA; a++)
        printf("ES-AMB proto=iid m=12 arm=%-11s pair_err=%-6ld node_err=%-3ld exact=%-4ld/%ld\n",
               arm_name[a], amb[P_IID][1][a].pe, amb[P_IID][1][a].ne, amb[P_IID][1][a].exact, amb[P_IID][1][a].n);
    for (int s = 1; s <= 7; s++) {
        printf("ES-DET s=%d n=%ld", s, ns[s][P_IID][1]);
        for (int a = 0; a < NA; a++) printf(" %s=%ld", arm_name[a], det[s][a].pe);
        printf("\n");
    }

    /* ---- K 판정 (1차 모집단 = iid m=12, 일관 후보 2개 이상) ---- */
    long pmin = amb[P_IID][1][A_FIXED_MIN].pe, pmax = amb[P_IID][1][A_FIXED_MAX].pe;
    long pedge = amb[P_IID][1][A_EMP_EDGE].pe, pnode = amb[P_IID][1][A_EMP_NODE].pe;
    long porc = amb[P_IID][1][A_ORACLE].pe;
    long pabs = amb[P_IID][1][A_EMP_ABSTAIN].pe, pext = amb[P_IID][1][A_EMP_EXT].pe;
    int k1 = (pedge < pmin && pedge < pmax) || (pnode < pmin && pnode < pmax);
    int k2 = 1;   /* quota 아티팩트: iid 수치만 채택(아래 공시로 확인) */
    long gap[3]; int k3 = 1;
    for (int mi = 0; mi < 3; mi++) {
        gap[mi] = amb[P_IID][mi][A_EMP_NODE].pe - amb[P_IID][mi][A_ORACLE].pe;
        if (mi > 0 && !(gap[mi] <= gap[mi-1])) k3 = 0;
    }
    int k4 = (pabs < pext);
    printf("ES-K1 %s emp_edge=%ld emp_node=%ld vs fixed_min=%ld fixed_max=%ld (oracle=%ld)\n",
           k1 ? "PASS" : "FAIL", pedge, pnode, pmin, pmax, porc);
    printf("ES-K2 %s quota 는 아티팩트 대조(고정 3/5 + 고갈) — 채택 수치는 iid 만\n", k2 ? "INFO" : "FAIL");
    printf("ES-K3 %s m=8,12,16 격차(emp_node-oracle)=%ld,%ld,%ld\n", k3 ? "PASS" : "FAIL", gap[0], gap[1], gap[2]);
    printf("ES-K4 %s emp_abstain=%ld vs emp_ext(같은 예산)=%ld\n", k4 ? "PASS" : "FAIL", pabs, pext);
    printf("ES-AMB-POP2 n=%ld\n", amb[P_IID][1][A_FIXED_MIN].n);
    printf("ES-MISS");
    for (int a = 0; a < NA; a++) printf(" %s=%ld", arm_name[a], miss[a]);
    printf("\n");

    /* T1/T2 계측 공시 */
    printf("ES-TRAP forced_edges=%ld deg_in_changed=%ld quota_worlds=%ld quota_pos_short=%ld quota_neg_exhaust=%ld "
           "quota_neg_avg=%ld quota_pos_avg=%ld\n",
           trap_forced, trap_deg_change, trap_worlds, trap_pos_short, trap_neg_exhaust,
           trap_worlds ? quota_neg_sum / trap_worlds : 0, trap_worlds ? quota_pos_sum / trap_worlds : 0);
    if (ef) {
        fprintf(ef, "))\n");
        fclose(ef);
        printf("ES-EMIT-SUM worlds=%ld pe=%ld cons_viol=%ld -> %s\n", emit_n, emit_pe, emit_viol, emitpath);
    }
    printf("ES-DONE\n");
    return 0;
}