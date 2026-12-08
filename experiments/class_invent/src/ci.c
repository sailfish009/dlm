/* ci.c — 0416: 클래스 발명(관측에서 차단 술어의 외연을 스스로 묶기).
 *
 * 0414 의 최대 경계: 가드 후보 10종(cls==0..3, cls!=0, deg>=2, deg<2, true, false)이 **손으로 주어졌다**.
 * 여기서는 그 목록을 지우고 특징 문법에서 후보를 **생성**한 뒤 MDL 로 고른다. 질문 3개:
 *   (1) 손 목록 없이 같은 가드를 찾는가 (mask_exact)
 *   (2) 찾은 가드가 미관측 클래스 멤버로 일반화하는가 (unobs_cls, pair_err)
 *   (3) 구조 특징만으로 충분한가, 이름 특징이 필요한가 (gen_struct vs gen_all)
 *
 * 팔:
 *   given      : 0414 의 손 목록 + 최소 배제(기준선. 같은 세계에서 20/20 이어야 비교가 성립)
 *   gen_struct : 구조 특징만(차수/진입/진출/절단점) + MDL
 *   gen_all    : 구조 + 이름 특징(id%2, id%4, id/4, id==v, id<k) + MDL
 *   gen_first  : gen_all 과 같은 후보 공간, MDL 없이 **열거 순서 첫 일관 후보**(MDL 기여 분리)
 *
 * 지표(세계 20):
 *   consistent  관측 8건과 모순되지 않는 후보 수
 *   mask_exact  선택 가드가 참 차단 집합(ids {0,4})과 정확히 일치한 세계 수
 *   pair_err    전 순서쌍 64개에서 예측 T 와 참 T 의 불일치 수 (0 이 완벽)
 *   unobs_cls   미관측 클래스 엔티티를 차단으로 맞힌 수 / 전체
 *   unobs_non   미관측 비클래스 엔티티를 통과로 맞힌 수 / 전체
 *
 * 안전: 마스크 uint32_t(하위 8비트만 사용), 시프트는 0..7 명시. 부동소수 없음.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 8
#define MAXCAND 2048
#define MAXATOM 96

static uint8_t E[N * N];
static int deg_out[N], deg_in[N], deg_tot[N];

static int cls_of(int x) { return x % 4; }
/* 0417: 클래스 출처 2종. 0 = 이름 특징(cls(x)==0 → ids {0,4}), 1 = 구조 특징(deg_in(x) >= 2).
 * 0422c: 2 = 외연 스윕(x < k) — 외연 3·4 를 직접 만들어 교차점을 좁힌다.
 * 구조 클래스는 세계마다 외연이 달라지므로 간선 생성 뒤에 확정한다. */
static int class_struct = 0;
static int class_k = 2;          /* 구조 클래스 임계: deg_in >= k (0418 스윕) */
static int seed0 = 11;           /* 세계 시드 시작(복제 측정용) */
static int blocked[N];
static int is_blocked(int x) { return blocked[x]; }
static uint32_t true_mask(void) {
    uint32_t m = 0;
    for (int x = 0; x < N; x++) if (blocked[x]) m |= 1u << x;
    return m;
}

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static int obs_neg[N * N], nobs_neg;
static int obs_pos[N * N], nobs_pos;

/* ---------- 무방향 성분 수(절단점 판정용) ---------- */
static uint32_t adj(int v) {
    uint32_t m = 0;
    for (int y = 0; y < N; y++)
        if (E[v * N + y] || E[y * N + v]) m |= 1u << y;
    return m;
}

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
            uint32_t nb = adj(v) & ~seen & ~(skip >= 0 ? (1u << skip) : 0u);
            seen |= nb;
            stack |= nb;
        }
    }
    return c;
}

static int is_art(int v) { return comps(-1) < comps(v); }

static void build_world(int seed, int coverage) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(E, 0, sizeof E);
    memset(deg_out, 0, sizeof deg_out);
    memset(deg_in, 0, sizeof deg_in);
    memset(deg_tot, 0, sizeof deg_tot);
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && (int)(rnd() % 100) < 45) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
    /* 클래스 확정: 이름 특징은 즉시, 구조 특징은 이 시점의 deg_in 으로 */
    for (int x = 0; x < N; x++)
        blocked[x] = class_struct == 1 ? (deg_in[x] >= class_k)
                   : class_struct == 2 ? (x < class_k)
                   : (cls_of(x) == 0);
    for (int x = 0; x < N; x++) if (is_blocked(x) && deg_out[x] == 0) {
        int y = (x + 1) % N;
        if (!E[x * N + y]) { E[x * N + y] = 1; deg_out[x]++; deg_in[y]++; }
    }
    for (int x = 0; x < N; x++) deg_tot[x] = deg_out[x] + deg_in[x];
    nobs_neg = nobs_pos = 0;
    if (coverage) {
        /* 피복 모드: 차단 엔티티마다 위반 1건을 먼저 확보한 뒤 3건까지 채운다.
         * 클래스 멤버 1명만 관측된 상태({0} vs {0,4})를 구분할 수 있게 만드는 것이 목적. */
        for (int x = 0; x < N && nobs_neg < 3; x++) {
            if (!is_blocked(x)) continue;
            for (int y = 0; y < N; y++) if (E[x * N + y]) { obs_neg[nobs_neg++] = x * N + y; break; }
        }
    }
    for (int x = 0; x < N && (nobs_neg < 3 || nobs_pos < 5); x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            if (is_blocked(x) && nobs_neg < 3) obs_neg[nobs_neg++] = x * N + y;
            else if (!is_blocked(x) && nobs_pos < 5) obs_pos[nobs_pos++] = x * N + y;
        }
}

/* ---------- 특징 원자 ---------- */
typedef struct { uint32_t mask; int lits; int structural; char name[40]; } Atom;
static Atom atom[MAXATOM];
static int natom;

static void push_atom(uint32_t mask, int lits, int structural, const char *name) {
    if (natom >= MAXATOM) return;
    atom[natom].mask = mask & 0xFFu;
    atom[natom].lits = lits;
    atom[natom].structural = structural;
    snprintf(atom[natom].name, sizeof atom[natom].name, "%s", name);
    natom++;
}

static uint32_t mask_of_pred(int (*f)(int)) {
    uint32_t m = 0;
    for (int x = 0; x < N; x++) if (f(x)) m |= 1u << x;
    return m;
}

static int p_degout_ge2(int x) { return deg_out[x] >= 2; }
static int p_degout_ge3(int x) { return deg_out[x] >= 3; }
static int p_degin_ge2(int x) { return deg_in[x] >= 2; }
static int p_degin_ge3(int x) { return deg_in[x] >= 3; }
static int p_degin_ge1(int x) { return deg_in[x] >= 1; }
static int p_degin_ge4(int x) { return deg_in[x] >= 4; }
static int p_deg_ge2(int x) { return deg_tot[x] >= 2; }
static int p_deg_ge4(int x) { return deg_tot[x] >= 4; }
static int p_art(int x) { return is_art(x); }

static int g_mod2_0(int x) { return x % 2 == 0; }
static int g_mod2_1(int x) { return x % 2 == 1; }
static int g_mod4_0(int x) { return x % 4 == 0; }
static int g_mod4_1(int x) { return x % 4 == 1; }
static int g_mod4_2(int x) { return x % 4 == 2; }
static int g_mod4_3(int x) { return x % 4 == 3; }
static int g_half_lo(int x) { return x < 4; }
static int g_half_hi(int x) { return x >= 4; }

static void build_atoms(int with_name) {
    natom = 0;
    push_atom(mask_of_pred(p_degout_ge2), 1, 1, "deg_out>=2");
    push_atom(mask_of_pred(p_degout_ge3), 1, 1, "deg_out>=3");
    push_atom(mask_of_pred(p_degin_ge2), 1, 1, "deg_in>=2");
    push_atom(mask_of_pred(p_degin_ge3), 1, 1, "deg_in>=3");
    push_atom(mask_of_pred(p_degin_ge1), 1, 1, "deg_in>=1");
    push_atom(mask_of_pred(p_degin_ge4), 1, 1, "deg_in>=4");
    push_atom(mask_of_pred(p_deg_ge2), 1, 1, "deg>=2");
    push_atom(mask_of_pred(p_deg_ge4), 1, 1, "deg>=4");
    push_atom(mask_of_pred(p_art), 1, 1, "articulation");
    if (with_name) {
        push_atom(mask_of_pred(g_mod2_0), 1, 0, "id%2==0");
        push_atom(mask_of_pred(g_mod2_1), 1, 0, "id%2==1");
        push_atom(mask_of_pred(g_mod4_0), 1, 0, "id%4==0");
        push_atom(mask_of_pred(g_mod4_1), 1, 0, "id%4==1");
        push_atom(mask_of_pred(g_mod4_2), 1, 0, "id%4==2");
        push_atom(mask_of_pred(g_mod4_3), 1, 0, "id%4==3");
        push_atom(mask_of_pred(g_half_lo), 1, 0, "id<4");
        push_atom(mask_of_pred(g_half_hi), 1, 0, "id>=4");
    }
    /* 부정 */
    int base = natom;
    for (int i = 0; i < base; i++) {
        char nm[48];
        snprintf(nm, sizeof nm, "!%s", atom[i].name);
        push_atom(~atom[i].mask & 0xFFu, atom[i].lits, atom[i].structural, nm);
    }
}

/* ---------- 후보(원자 + 2원자 결합), 마스크 중복 제거 ---------- */
typedef struct { uint32_t mask; int lits; int structural; char name[80]; } Cand;
static Cand cand[MAXCAND];
static int ncand;

static void push_cand(uint32_t mask, int lits, int structural, const char *name) {
    mask &= 0xFFu;
    for (int i = 0; i < ncand; i++) if (cand[i].mask == mask) return;
    if (ncand >= MAXCAND) return;
    cand[ncand].mask = mask;
    cand[ncand].lits = lits;
    cand[ncand].structural = structural;
    snprintf(cand[ncand].name, sizeof cand[ncand].name, "%s", name);
    ncand++;
}

static int g_triple = 0;   /* 0428-g2: 3-리터럴 결합 편입(기본 꺼짐 → 회귀 없음) */
static int cand_has(uint32_t m) {
    for (int i = 0; i < ncand; i++) if (cand[i].mask == m) return 1;
    return 0;
}
static void build_cands(int with_name, int with_conj) {
    build_atoms(with_name);
    ncand = 0;
    for (int i = 0; i < natom; i++) push_cand(atom[i].mask, atom[i].lits, atom[i].structural, atom[i].name);
    if (!with_conj) return;
    for (int i = 0; i < natom; i++)
        for (int j = i + 1; j < natom; j++) {
            char nm[80];
            snprintf(nm, sizeof nm, "%s & %s", atom[i].name, atom[j].name);
            push_cand(atom[i].mask & atom[j].mask, atom[i].lits + atom[j].lits,
                      atom[i].structural && atom[j].structural, nm);
        }
    if (!g_triple) return;
    for (int i = 0; i < natom; i++)
        for (int j = i + 1; j < natom; j++) {
            uint32_t m2 = atom[i].mask & atom[j].mask;
            for (int k = j + 1; k < natom; k++) {
                if (ncand >= MAXCAND - 1) return;
                uint32_t m3 = m2 & atom[k].mask;
                if (cand_has(m3)) continue;
                char nm[96];
                snprintf(nm, sizeof nm, "%s & %s & %s", atom[i].name, atom[j].name, atom[k].name);
                push_cand(m3, atom[i].lits + atom[j].lits + atom[k].lits,
                          atom[i].structural && atom[j].structural && atom[k].structural, nm);
            }
        }
}

/* ---------- 일관성과 비용 ---------- */
static int excluded_edges(uint32_t mask) {
    int n = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && (mask >> (p / N) & 1u)) n++;
    return n;
}

static int g_ktol = 0;   /* 0428: k-불일치 허용(#74 이식). 기본 0 = 기존 동작 */
static int mism_count(uint32_t mask) {
    int m = 0;
    for (int i = 0; i < nobs_neg; i++) if (!((mask >> (obs_neg[i] / N)) & 1u)) m++;
    for (int i = 0; i < nobs_pos; i++) if (((mask >> (obs_pos[i] / N)) & 1u)) m++;
    return m;
}
static int consistent(uint32_t mask) {
    return mism_count(mask) <= g_ktol;   /* k=0 이면 기존과 동일 */
}

/* ---------- 팔 ---------- */
enum { A_GIVEN, A_GEN_STRUCT, A_GEN_ALL, A_GEN_FIRST, A_GEN_STRUCT_MAX, A_GEN_ALL_MAX, NA };
static const char *arm_name[NA] = { "given", "gen_struct", "gen_all", "gen_first", "gen_st_max", "gen_al_max" };

/* 0414 손 목록: cls==0..3, cls!=0, deg>=2, deg<2, always-true, always-false */
static uint32_t given_mask[10];
static const char *given_name[10] = {
    "cls==0", "cls==1", "cls==2", "cls==3", "cls!=0", "deg>=2", "deg<2", "always-true", "always-false", "-"
};

static void build_given(void) {
    given_mask[0] = mask_of_pred(g_mod4_0);
    given_mask[1] = mask_of_pred(g_mod4_1);
    given_mask[2] = mask_of_pred(g_mod4_2);
    given_mask[3] = mask_of_pred(g_mod4_3);
    given_mask[4] = ~given_mask[0] & 0xFFu;
    given_mask[5] = mask_of_pred(p_deg_ge2);
    given_mask[6] = ~given_mask[5] & 0xFFu;
    given_mask[7] = 0xFFu;
    given_mask[8] = 0u;
    given_mask[9] = 0u;
}

/* 선택 결과 */
typedef struct { uint32_t mask; int found; int pick; int lits; } Pick;

static Pick pick_given(void) {
    Pick best = { 0, 0, -1, 0 };
    int bestex = 1 << 30;
    for (int i = 0; i < 9; i++) {
        if (!consistent(given_mask[i])) continue;
        int ex = excluded_edges(given_mask[i]);
        if (ex < bestex) { bestex = ex; best.mask = given_mask[i]; best.found = 1; best.pick = i; best.lits = 1; }
    }
    return best;
}

/* 0428: #13 이식 — 커널 모순이 없으면 정의를 유지한다. */
static Pick pick_gen(int with_name, int with_conj, int use_mdl, int prefer_max_ex);
static Pick pick_gated(uint32_t cur_mask) {
    if (consistent(cur_mask)) { Pick keep = { cur_mask, 0, -1, 0 }; keep.found = 1; return keep; }
    return pick_gen(1, 1, 1, 0);
}
/* 0428-e1: 외연 일치 선택 — 관측 차단비율 p̂ 에 가장 가까운 차단비율 q 를 고른다. */
static int g_extmatch = 0;
static long e_total(void) { long c = 0; for (int p = 0; p < N * N; p++) if (E[p]) c++; return c; }
static int pick_extent(void) {
    long ne = e_total();
    if (!ne || !ncand) return -1;
    double phat = (nobs_neg + nobs_pos) ? (double)nobs_neg / (double)(nobs_neg + nobs_pos) : 0.0;
    int best = -1; double bd = 1e9;
    for (int i = 0; i < ncand; i++) {
        if (!consistent(cand[i].mask)) continue;
        double q = (double)excluded_edges(cand[i].mask) / (double)ne;
        double d = q > phat ? q - phat : phat - q;
        if (d < bd - 1e-12) { bd = d; best = i; }
    }
    return best;
}

static Pick pick_gen(int with_name, int with_conj, int use_mdl, int prefer_max_ex) {
    build_cands(with_name, with_conj);
    Pick best = { 0, 0, -1, 0 };
    int bestex = 1 << 30;
    for (int i = 0; i < ncand; i++) {
        if (!consistent(cand[i].mask)) continue;
        int ex = excluded_edges(cand[i].mask);
        if (!best.found) { best.mask = cand[i].mask; best.found = 1; best.pick = i; best.lits = cand[i].lits; bestex = ex; continue; }
        if (!use_mdl) break;                       /* gen_first: 열거 순서 첫 일관 후보 */
        int better = 0;
        if (cand[i].lits < best.lits) better = 1;
        else if (cand[i].lits == best.lits && (prefer_max_ex ? (ex > bestex) : (ex < bestex))) better = 1;
        if (better) { best.mask = cand[i].mask; best.pick = i; best.lits = cand[i].lits; bestex = ex; }
    }
    return best;
}

/* 0429: fixpoint 반복 정제(능동 질의 1건 + 재선택, 마스크 안정까지). 기본 꺼짐. */
static int g_fixpoint = 0;
static int ci_seen_edge(int p) {
    for (int i = 0; i < nobs_neg; i++) if (obs_neg[i] == p) return 1;
    for (int i = 0; i < nobs_pos; i++) if (obs_pos[i] == p) return 1;
    return 0;
}
static int ci_ncons(void) { int n = 0; for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask)) n++; return n; }
/* 후보 예측이 반으로 갈리는 엔티티의 미관측 간선 1건을 관측한다. */
static int ci_active_add(int k) {
    int taken = 0;
    while (taken < k) {
        int nc = ci_ncons();
        if (!nc) break;
        int bestx = -1, bestbal = -1;
        for (int x = 0; x < N; x++) {
            int has = 0;
            for (int y = 0; y < N; y++) if (E[x * N + y] && !ci_seen_edge(x * N + y)) { has = 1; break; }
            if (!has) continue;
            int kb = 0;
            for (int i = 0; i < ncand; i++) { if (!consistent(cand[i].mask)) continue; if (!((cand[i].mask >> x) & 1u)) kb++; }
            int bal = kb < nc - kb ? kb : nc - kb;
            if (bal > bestbal) { bestbal = bal; bestx = x; }
        }
        if (bestx < 0) break;
        int y = 0;
        while (y < N && !(E[bestx * N + y] && !ci_seen_edge(bestx * N + y))) y++;
        if (y >= N) break;
        int pp = bestx * N + y;
        if (is_blocked(bestx)) obs_neg[nobs_neg++] = pp; else obs_pos[nobs_pos++] = pp;
        taken++;
    }
    return taken;
}
static Pick pick_fixpoint(void) {
    Pick pk = pick_gen(1, 1, 1, 0);
    for (int pass = 0; pass < 4 && pk.found; pass++) {
        if (!ci_active_add(1)) break;
        Pick nx = pick_gen(1, 1, 1, 0);
        if (!nx.found || nx.mask == pk.mask) { pk = nx.found ? nx : pk; break; }
        pk = nx;
    }
    return pk;
}

/* 0428-e1: env 게이트가 켜지면 본선 선택(gen_all)을 외연 일치 규칙으로 대체한다. */
static Pick pick_main(void) {
    if (g_extmatch) {
        build_cands(1, 1);
        int i = pick_extent();
        if (i >= 0) { Pick p = { cand[i].mask, 1, i, cand[i].lits }; return p; }
    }
    return pick_gen(1, 1, 1, 0);
}

/* ---------- 채점 ---------- */
typedef struct { long consistent, mask_exact, pair_err, unobs_cls, unobs_tot, unobs_non, unobs_non_tot; } Score;

static void score(const Pick *pk, int arm, Score *sc, int *ncons) {
    *ncons = 0;
    if (arm == A_GIVEN) { for (int i = 0; i < 9; i++) if (consistent(given_mask[i])) (*ncons)++; }
    else for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask)) (*ncons)++;

    if (!pk->found) { sc->pair_err += N * N; return; }
    uint32_t m = pk->mask;
    if (m == true_mask()) sc->mask_exact++;

    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            int pred = E[x * N + y] && !((m >> x) & 1u);
            int tr = E[x * N + y] && !is_blocked(x);
            if (pred != tr) sc->pair_err++;
        }
    /* 미관측 엔티티(관측의 출처로 등장하지 않은 것) */
    int seen[N] = { 0 };
    for (int i = 0; i < nobs_neg; i++) seen[obs_neg[i] / N] = 1;
    for (int i = 0; i < nobs_pos; i++) seen[obs_pos[i] / N] = 1;
    for (int x = 0; x < N; x++) if (!seen[x]) {
        int pred = (m >> x) & 1u;
        if (is_blocked(x)) { sc->unobs_tot++; if (pred) sc->unobs_cls++; }
        else { sc->unobs_non_tot++; if (!pred) sc->unobs_non++; }
    }
}

/* G2: Maru 독립 재계산용 상태 방출 — 세계별 E 행(8), 관측 출처 부호, 선택 마스크, 참 마스크 */
static void emit_state(const char *path, int worlds, int cov) {
    FILE *f = fopen(path, "w");
    if (!f) { printf("CI-EMIT-FAIL %s\n", path); return; }
    fprintf(f, ";; class_invent 상태: cov=%d, 세계 %d\n(define ci-worlds (list\n", cov, worlds);
    for (int w = 0; w < worlds; w++) {
        build_world(11 + w, cov);
        for (int a = 0; a < NA; a++) {} /* no-op */
        Pick pk = pick_gen(1, 1, 1, 0);
        fprintf(f, "  (list (list");
        for (int p2 = 0; p2 < N * N; p2++) fprintf(f, " %d", (int)E[p2]);
        fprintf(f, ") (list");
        for (int i = 0; i < nobs_neg; i++) fprintf(f, " %d", obs_neg[i] / N);
        fprintf(f, ") (list");
        for (int i = 0; i < nobs_pos; i++) fprintf(f, " %d", obs_pos[i] / N);
        fprintf(f, ") (list");
        for (int x = 0; x < N; x++) fprintf(f, " %d", (int)((pk.mask >> x) & 1u));
        fprintf(f, ") (list");
        for (int x = 0; x < N; x++) fprintf(f, " %d", blocked[x]);
        fprintf(f, "))\n");
    }
    fprintf(f, "))\n");
    fclose(f);
    printf("CI-EMIT cov=%d worlds=%d -> %s\n", cov, worlds, path);
}

/* ================= 0422d: 커널 라벨로 배제 방향을 학습하는 제안기 (mode "learn") =================
 * 사전 등록: /research/dlm-basis-prereg-0422d.md
 * 라벨 = 같은 세계·같은 관측에서 min-exclusion vs max-exclusion 의 커널 pair_err 가 낮은 쪽.
 * 특징은 관측·그래프에서만 계산한다(라벨 누설 금지). 학습기는 정수 퍼셉트론.
 */
#define DL_NF 8
#define DL_MAX 512
typedef struct { int f[DL_NF]; int y; int pe_min, pe_max; int ext, seed; } DlRow;

static int dl_feat(int *f) {
    build_cands(1, 1);
    int ncons = 0;
    for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask)) ncons++;
    int seen[N]; memset(seen, 0, sizeof seen);
    int sseen = 0, sblk = 0;
    for (int i = 0; i < nobs_neg; i++) { int s = obs_neg[i] / N; if (!seen[s]) { seen[s] = 1; sseen++; sblk++; } }
    for (int i = 0; i < nobs_pos; i++) { int s = obs_pos[i] / N; if (!seen[s]) { seen[s] = 1; sseen++; } }
    int degsum = 0; for (int x = 0; x < N; x++) degsum += deg_tot[x];
    long var = 0; int mp = 0;
    for (int i = 0; i < ncand; i++) mp += __builtin_popcount(cand[i].mask & 0xFFu);
    mp = ncand ? mp / ncand : 0;
    for (int i = 0; i < ncand; i++) { int d = __builtin_popcount(cand[i].mask & 0xFFu) - mp; var += (long)d * d; }
    f[0] = ncand ? (ncons * 16) / ncand : 0;          /* 후보 공간 잔존 비율 */
    f[1] = sseen ? (sblk * 32) / sseen : 0;           /* 관측 출처 중 차단 비율 = p̂ */
    f[2] = (sseen * 32) / N;                          /* 관측된 출처 수 */
    f[3] = natom / 8;                                 /* 원자 수 */
    f[4] = 16 + 8 * (nobs_neg - nobs_pos);            /* 관측 부호 균형 */
    f[5] = degsum / 8;                                /* 평균 차수 프록시 */
    f[6] = ncand ? (int)(var / (ncand * 32)) : 0;      /* 후보 마스크 크기 분산 */
    f[7] = ncand / 16;                                /* 후보 수 */
    return ncons;
}

static void dl_world(int seed, int ext, DlRow *r) {
    class_struct = 2; class_k = ext;
    build_world(seed, 0);
    build_given();
    dl_feat(r->f);
    Pick mn = pick_gen(1, 1, 1, 0); Score s1; memset(&s1, 0, sizeof s1); int n1;
    score(&mn, A_GEN_ALL, &s1, &n1);
    Pick mx = pick_gen(1, 1, 1, 1); Score s2; memset(&s2, 0, sizeof s2); int n2;
    score(&mx, A_GEN_ALL, &s2, &n2);
    r->pe_min = (int)s1.pair_err; r->pe_max = (int)s2.pair_err;
    r->y = (r->pe_min < r->pe_max) ? 1 : (r->pe_min > r->pe_max ? -1 : 0);
    r->ext = ext; r->seed = seed;
}

static int dl_pred(const int *w, int b, const int *f) {
    long s = b; for (int i = 0; i < DL_NF; i++) s += (long)w[i] * f[i];
    return s >= 0 ? 1 : -1;          /* +1 = min-exclusion */
}

static void dl_train(const DlRow *rows, int n, int *w, int *bp, int epochs) {
    for (int i = 0; i < DL_NF; i++) w[i] = 0;
    *bp = 0;
    for (int e = 0; e < epochs; e++)
        for (int i = 0; i < n; i++) {
            if (!rows[i].y) continue;
            if (dl_pred(w, *bp, rows[i].f) * rows[i].y > 0) continue;
            for (int k = 0; k < DL_NF; k++) w[k] += rows[i].y * rows[i].f[k];
            *bp += rows[i].y;
        }
}

/* Maru 독립 재계산용: 한 세계를 선택 마스크와 함께 방출 */
static void dl_emit_one(int seed, int ext, int maxdir, const char *path) {
    class_struct = 2; class_k = ext;
    build_world(seed, 0); build_given();
    Pick pk = pick_gen(1, 1, 1, maxdir);
    Score sc; memset(&sc, 0, sizeof sc); int nc; score(&pk, A_GEN_ALL, &sc, &nc);
    FILE *f = fopen(path, "w");
    if (!f) { printf("DL-EMIT-FAIL %s\n", path); return; }
    fprintf(f, ";; direction_learn 상태: seed=%d ext=%d dir=%s\n(define ci-worlds (list\n",
            seed, ext, maxdir ? "max" : "min");
    fprintf(f, "  (list (list");
    for (int p = 0; p < N * N; p++) fprintf(f, " %d", (int)E[p]);
    fprintf(f, ") (list");
    for (int i = 0; i < nobs_neg; i++) fprintf(f, " %d", obs_neg[i] / N);
    fprintf(f, ") (list");
    for (int i = 0; i < nobs_pos; i++) fprintf(f, " %d", obs_pos[i] / N);
    fprintf(f, ") (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", (int)((pk.mask >> x) & 1u));
    fprintf(f, ") (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", blocked[x]);
    fprintf(f, "))\n))\n");
    fclose(f);
    printf("DL-EMIT seed=%d ext=%d dir=%s pair_err=%ld mask_exact=%ld badcons=0 -> %s\n",
           seed, ext, maxdir ? "max" : "min", sc.pair_err, sc.mask_exact, path);
}

static int dl_main(void) {
    static DlRow tr[DL_MAX], te[DL_MAX], rp[DL_MAX];
    static const int exts[6] = { 2, 3, 4, 5, 6, 7 };
    int ntr = 0, nte = 0, nrp = 0;
    for (int s = 61; s <= 70; s++) for (int e = 0; e < 6; e++) dl_world(s, exts[e], &tr[ntr++]);
    for (int s = 5000; s <= 5004; s++) for (int e = 0; e < 6; e++) dl_world(s, exts[e], &te[nte++]);
    for (int s = 11000; s <= 11004; s++) for (int e = 0; e < 6; e++) dl_world(s, exts[e], &rp[nrp++]);

    int w[DL_NF], b;
    dl_train(tr, ntr, w, &b, 20);
    int ws[DL_NF], bs;
    {   /* scramble: train 라벨만 결정적 난수 순열로 교체 */
        static DlRow sh[DL_MAX];
        memcpy(sh, tr, sizeof(DlRow) * ntr);
        uint64_t r = 0x9E3779B97F4A7C15ULL;
        for (int i = ntr - 1; i > 0; i--) { r ^= r << 13; r ^= r >> 7; r ^= r << 17; int j = (int)(r % (uint64_t)(i + 1)); int t = sh[i].y; sh[i].y = sh[j].y; sh[j].y = t; }
        dl_train(sh, ntr, ws, &bs, 20);
    }

    long pe[2][6] = { { 0 } };
    long per_ext[6][2] = { { 0 } };
    int margin8 = 0, labels = 0;
    for (int pass = 0; pass < 2; pass++) {
        DlRow *rows = pass ? rp : te;
        int n = pass ? nrp : nte;
        uint64_t r = 20261207ULL + (uint64_t)pass;
        for (int i = 0; i < n; i++) {
            DlRow *q = &rows[i];
            int yl = dl_pred(w, b, q->f), ys = dl_pred(ws, bs, q->f);
            r ^= r << 13; r ^= r >> 7; r ^= r << 17;
            int yr = (r & 1) ? 1 : -1;
            int ye = (q->f[1] * N / 32 <= 2) ? 1 : -1;      /* 0419 emp_node 근사 */
            int yo = (q->ext <= 2) ? 1 : -1;                /* extent oracle 상한 */
            pe[pass][0] += (yl == 1) ? q->pe_min : q->pe_max;
            pe[pass][1] += q->pe_min;
            pe[pass][2] += q->pe_max;
            pe[pass][3] += (yr == 1) ? q->pe_min : q->pe_max;
            pe[pass][4] += (ys == 1) ? q->pe_min : q->pe_max;
            pe[pass][5] += (yo == 1) ? q->pe_min : q->pe_max;
            per_ext[q->ext - 2][pass] += (yl == 1) ? q->pe_min : q->pe_max;
            if (q->y) { labels++; if (abs(q->pe_min - q->pe_max) >= 8) margin8++; }
            (void)ye;
        }
        printf("DL-RANGE pass=%s worlds=%d learned=%ld fixed_min=%ld fixed_max=%ld random=%ld scramble=%ld oracle=%ld\n",
               pass ? "replicate" : "test", n, pe[pass][0], pe[pass][1], pe[pass][2], pe[pass][3], pe[pass][4], pe[pass][5]);
    }
    printf("DL-LABEL train=%d labeled=%d margin_ge8=%d (%.0f%%)\n", ntr, labels, margin8,
           labels ? 100.0 * margin8 / labels : 0.0);
    printf("DL-WEIGHTS"); for (int i = 0; i < DL_NF; i++) printf(" f%d=%d", i + 1, w[i]); printf(" bias=%d\n", b);
    printf("DL-EXT"); for (int e = 0; e < 6; e++) printf(" e%d=%ld/%ld", e + 2, per_ext[e][0], per_ext[e][1]); printf(" (learned test/replicate)\n");

    int beat_fixed = pe[0][0] < pe[0][1] && pe[0][0] < pe[0][2] && pe[1][0] < pe[1][1] && pe[1][0] < pe[1][2];
    int beat_scr = pe[0][0] < pe[0][4] && pe[1][0] < pe[1][4];
    int h1 = beat_fixed && beat_scr;
    printf("DL-VERDICT %s learned 는 두 구간 모두에서 fixed_min/fixed_max 및 scramble 을 이기%s\n",
           h1 ? "H1-PASS" : "H2-REJECT", h1 ? "" : "지 못함(기각)");

    const char *emp = getenv("DL_EMIT");
    if (emp) dl_emit_one(5000, 3, dl_pred(w, b, te[1].f) == 1 ? 0 : 1, emp);
    printf("DL-DONE\n");
    return 0;
}

/* ---------- 0423: 후보 집합(쌍) 라벨 — 0415 "집합 단위 라벨" 의 네이티브 측정 (A축) ----------
 * 단일 후보 라벨이 희소하고(0415: 1/9) 쌍 라벨이 활성(2/2)이라는 주장을 우리 픽스처에서 재측정한다.
 *   single active : pe(cand) != pe(baseline=차단 없음)
 *   pair interaction : pe(a_i & a_j) < min(pe(a_i), pe(a_j))  → 단일 판정으로 예측할 수 없는 상호작용
 * 제안기: min(pe_i, pe_j) 최소 쌍(커널 단일 판정만 사용) vs 무작위 쌍 vs oracle 최소.
 * 라벨·점수의 출처는 모두 커널 pair_err 이다(진실 마스크는 채점에만 쓴다).
 */

/* 0426: 0418 방향 특징을 **후보별**로 만든다.
 * 0424 결함: f[6]/f[7] 이 세계 상수여서 모든 후보에 같은 값이 더해졌고 argmax 가 바뀔 수 없었다.
 * 여기서는 세계 수준 방향 선호(sl_dir_max)와 후보 마스크를 결합해 후보마다 다른 값을 낸다.
 *   f6 = 선호 방향에서의 "배제량 적합도"
 *   f7 = 선호 방향에서의 축 정합(출처/대상 차)
 */
static uint16_t sl_src_bits, sl_tgt_bits;
static int sl_dir_max;

static void sl_dir_prep(void) {
    sl_src_bits = 0; sl_tgt_bits = 0;
    for (int i = 0; i < nobs_neg; i++) { sl_src_bits |= (uint16_t)(1u << (obs_neg[i] / N)); sl_tgt_bits |= (uint16_t)(1u << (obs_neg[i] % N)); }
    for (int i = 0; i < nobs_pos; i++) { sl_src_bits |= (uint16_t)(1u << (obs_pos[i] / N)); sl_tgt_bits |= (uint16_t)(1u << (obs_pos[i] % N)); }
    int seen_n = __builtin_popcount((unsigned)sl_src_bits);
    int blk = 0;
    for (int x = 0; x < N; x++) {
        if (!((sl_src_bits >> x) & 1)) continue;
        for (int i = 0; i < nobs_neg; i++) if (obs_neg[i] / N == x) { blk++; break; }
    }
    int ph = seen_n ? (blk * 32) / seen_n : 0;
    sl_dir_max = (seen_n && (ph * N / 32) <= 2) ? 0 : 1;
}

static void sl_dirfeat(uint32_t m, long *f) {
    int pc = __builtin_popcount((unsigned)(m & 0xFFu));
    int src = __builtin_popcount((unsigned)(m & sl_src_bits));
    int tgt = __builtin_popcount((unsigned)(m & sl_tgt_bits));
    int ds = sl_dir_max ? 1 : -1;
    (void)pc;                       /* f6 중복항 제거(감사 4차: f6 ≡ ±f0) */
    f[6] = ds * (tgt - src);        /* 유일한 방향 특징: 방향 × 축 정합 */
    f[7] = 0;                       /* 미사용 */
}

/* 0426: 관측만 쓰는 오류 수(테스트 시점 정답 누설 제거). neg 는 차단, pos 는 통과해야 한다. */
static long sl_obs_err(uint32_t mask) {
    long e = 0;
    for (int i = 0; i < nobs_neg; i++) if (!((mask >> (obs_neg[i] / N)) & 1u)) e++;
    for (int i = 0; i < nobs_pos; i++) if (((mask >> (obs_pos[i] / N)) & 1u)) e++;
    return e;
}

/* 중심화 릿지 적합: 음수 가중치 허용(감사 지적 1.1). */
static void sl_fit8(const long *syf, const long *sff, const long *sf, long sy, long n, long *w, long *b) {
    long nn = n ? n : 1;
    long mean_y = sy * 1024 / nn;
    for (int k = 0; k < 8; k++) {
        long mean_f = sf[k] * 1024 / nn;
        long sxx = sff[k] - (nn * mean_f * mean_f) / (1024L * 1024L);
        long sxy = syf[k] - (nn * mean_f * mean_y) / (1024L * 1024L);
        w[k] = (sxx > 0) ? (4096L * sxy) / (sxx + 64) : 0;
    }
    *b = mean_y / 1024;
    for (int k = 0; k < 8; k++) *b -= w[k] * (sf[k] * 1024 / nn) / (1024L * 1024L);
}

static long sl_pe(uint32_t mask) {
    long pe = 0;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            int pred = !((mask >> x) & 1u);
            int tr = !is_blocked(x);
            if (pred != tr) pe++;
        }
    return pe;
}

static uint8_t sl_E[N * N];
static int sl_B[N], sl_ON[N * N], sl_OP[N * N], sl_ONn, sl_OPn;
static uint32_t sl_mask = 0;
static long sl_expect = 0;

static void sl_snapshot_state(uint32_t mask, long expect) {
    memcpy(sl_E, E, sizeof sl_E);
    for (int x = 0; x < N; x++) sl_B[x] = blocked[x];
    sl_ONn = nobs_neg;
    for (int i = 0; i < nobs_neg; i++) sl_ON[i] = obs_neg[i];
    sl_OPn = nobs_pos;
    for (int i = 0; i < nobs_pos; i++) sl_OP[i] = obs_pos[i];
    sl_mask = mask; sl_expect = expect;
}

static void sl_emit(const char *path) {
    FILE *f = fopen(path, "w");
    if (!f) { printf("SL-EMIT-FAIL %s\n", path); return; }
    fprintf(f, ";; setlabel 상태: world seed=61 ext=3\n(define ci-worlds (list\n  (list (list");
    for (int p = 0; p < N * N; p++) fprintf(f, " %d", (int)sl_E[p]);
    fprintf(f, ") (list");
    for (int i = 0; i < sl_ONn; i++) fprintf(f, " %d", sl_ON[i] / N);
    fprintf(f, ") (list");
    for (int i = 0; i < sl_OPn; i++) fprintf(f, " %d", sl_OP[i] / N);
    fprintf(f, ") (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", (int)((sl_mask >> x) & 1u));
    fprintf(f, ") (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", sl_B[x]);
    fprintf(f, "))\n))\n");
    fclose(f);
    uint32_t tru = 0;
    for (int x = 0; x < N; x++) if (sl_B[x]) tru |= 1u << x;
    int ex = (sl_mask == tru) ? 1 : 0;
    printf("SL-EMIT pair_mask_expect_pe=%ld mask_exact=%d -> %s\n", sl_expect, ex, path);
}

/* 0426: 팔별 pe 를 독립 재계산할 수 있게 세계 단위로 방출 (감사 6차: A4 오라클이 arm 합계를 검증하지 않음) */
static uint8_t aE[8][N * N];
static int aNeg[8][N * N], aPos[8][N * N], aNegN[8], aPosN[8];
static uint32_t aMC[8], aMP[8];
static long aPC[8], aPP[8];
static int aN;
static int aTru[8][N];

static long sl_main(void) {
    static const int exts[2] = { 3, 4 };
    enum { WF = 8 };
    enum { MAXP = 4096 };
    static long tr_y[WF], tr_ff[WF], tr_f[WF], py[MAXP], pf[MAXP][WF];
    static long tr6_y[WF], tr6_ff[WF], tr6_f[WF];
    long tr_sy = 0, tr6_sy = 0;
    memset(tr_y, 0, sizeof tr_y); memset(tr_ff, 0, sizeof tr_ff); memset(tr_f, 0, sizeof tr_f);
    memset(tr6_y, 0, sizeof tr6_y); memset(tr6_ff, 0, sizeof tr6_ff); memset(tr6_f, 0, sizeof tr6_f);
    long tr_pairs = 0;
    /* --- 학습 구간: 커널 pe 를 라벨로 특징별 대각 LSQ --- */
    for (int wi = 0; wi < 3; wi++) {
        class_struct = 2; class_k = exts[wi & 1];
        build_world(61 + wi, 0);
        build_given();
        build_cands(1, 1);
        long base = sl_pe(0);
        sl_dir_prep();
        static long spe[MAXATOM];
        for (int i = 0; i < natom; i++) spe[i] = sl_obs_err(atom[i].mask);
        for (int i = 0; i < natom; i++)
            for (int j = i + 1; j < natom; j++) {
                uint32_t m = atom[i].mask & atom[j].mask;
                if (!consistent(m)) continue;
                long pe = sl_pe(m);
                long f[WF];
                f[0] = __builtin_popcount(m & 0xFFu);
                f[1] = __builtin_popcount(atom[i].mask & 0xFFu);
                f[2] = __builtin_popcount(atom[j].mask & 0xFFu);
                f[3] = spe[i] / 8;
                f[4] = spe[j] / 8;
                f[5] = 8;
                sl_dirfeat(m, f);
                long y = base - pe;              /* 커널 라벨: 개선량 */
                for (int k = 0; k < WF; k++) { tr_y[k] += y * f[k]; tr_ff[k] += f[k] * f[k]; tr_f[k] += f[k]; }
                for (int k = 0; k < 6; k++) { tr6_y[k] += y * f[k]; tr6_ff[k] += f[k] * f[k]; tr6_f[k] += f[k]; }
                tr_sy += y; tr6_sy += y;
                if (tr_pairs < MAXP) { py[tr_pairs] = y; for (int k = 0; k < WF; k++) pf[tr_pairs][k] = f[k]; }
                tr_pairs++;
            }
    }
    long w[WF], wp[WF], wb = 0, wpb = 0;
    sl_fit8(tr_y, tr_ff, tr_f, tr_sy, tr_pairs, w, &wb);
    {
        static long t6y[8], t6f[8], s6[8];
        for (int k = 0; k < 8; k++) { t6y[k] = tr6_y[k]; t6f[k] = tr6_ff[k]; s6[k] = tr6_f[k]; }
        sl_fit8(t6y, t6f, s6, tr6_sy, tr_pairs, wp, &wpb);
        for (int k = 6; k < 8; k++) wp[k] = 0;      /* pair_only: 방향 특징 제외 */
    }
    /* scramble 대조: 라벨을 결정적 난수 순열로 섞어 같은 절차로 적합한다(특징은 그대로). */
    long ws[WF], wsb = 0;
    {
        static long sy[WF], sff[WF], sf2[WF];
        memset(sy, 0, sizeof sy); memset(sff, 0, sizeof sff); memset(sf2, 0, sizeof sf2);
        long n = tr_pairs < MAXP ? tr_pairs : MAXP;
        uint64_t sh = 0xD1B54A32D192ED03ULL;
        for (long a = n - 1; a > 0; a--) {
            sh ^= sh << 13; sh ^= sh >> 7; sh ^= sh << 17;
            long b = (long)(sh % (uint64_t)(a + 1));
            long tmp = py[a]; py[a] = py[b]; py[b] = tmp;
        }
        long syy = 0;
        for (long p = 0; p < n; p++) {
            syy += py[p];
            for (int k = 0; k < WF; k++) { sy[k] += py[p] * pf[p][k]; sff[k] += pf[p][k] * pf[p][k]; sf2[k] += pf[p][k]; }
        }
        sl_fit8(sy, sff, sf2, syy, n, ws, &wsb);
    }
    /* --- 평가 구간: 학습 세계와 다른 시드 --- */
    long single_total = 0, single_active = 0, pair_total = 0, pair_inter = 0;
    long pe_base_all = 0, pe_prop = 0, pe_rand = 0, pe_oracle = 0, pe_learn = 0, pe_scr = 0, pe_pair = 0;
    int var_worlds = 0, var_total = 0, pick_diff = 0, steps_total = 0;
    const char *ep = getenv("SL_EMIT");
    int worlds = 6;
    for (int wi = 0; wi < worlds; wi++) {
        class_struct = 2; class_k = exts[wi & 1];
        build_world(64 + wi, 0);
        build_given();
        build_cands(1, 1);
        sl_dir_prep();   /* 0427: 평가 세계의 관측으로 방향 마스크를 다시 계산(학습 세계 재사용 금지) */
        long base = sl_pe(0);
        pe_base_all += base;
        if (wi == 0) sl_snapshot_state(0, base);
        static long spe[MAXATOM];
        for (int i = 0; i < natom; i++) {
            spe[i] = sl_obs_err(atom[i].mask);
            single_total++;
            if (spe[i] != base) single_active++;
        }
        long best_min_single = -1, prop_pe = -1, rand_pe = -1, oracle = -1, learn_pe = -1, scr_pe = -1, pair_pe = -1;
        long rseen = 0;
        int f6_min = 1 << 30, f6_max = -(1 << 30);
        int diff_here = 0;
        long best_sc = 0, best_scr = 0, best_scp = 0; int have_l = 0, have_s = 0, have_p = 0;
        uint32_t best_m = 0, best_m_pair = 0;
        uint64_t rr = 0x9E3779B97F4A7C15ULL + (uint64_t)wi;
        for (int i = 0; i < natom; i++)
            for (int j = i + 1; j < natom; j++) {
                uint32_t m = atom[i].mask & atom[j].mask;
                if (!consistent(m)) continue;      /* 관측과 모순되는 쌍은 후보에서 제외 */
                long pe = sl_pe(m);
                pair_total++;
                long mn = spe[i] < spe[j] ? spe[i] : spe[j];
                if (pe < mn) pair_inter++;
                if (oracle < 0 || pe < oracle) oracle = pe;
                if (best_min_single < 0 || mn < best_min_single) { best_min_single = mn; prop_pe = pe; }
                long f[WF];
                f[0] = __builtin_popcount(m & 0xFFu);
                f[1] = __builtin_popcount(atom[i].mask & 0xFFu);
                f[2] = __builtin_popcount(atom[j].mask & 0xFFu);
                f[3] = spe[i] / 8;
                f[4] = spe[j] / 8;
                f[5] = 8;
                sl_dirfeat(m, f);
                if (f[6] < f6_min) f6_min = f[6];
                if (f[6] > f6_max) f6_max = f[6];
                long sc = wb, scs = wsb, scp = wpb;
                for (int k = 0; k < WF; k++) { sc += w[k] * f[k]; scs += ws[k] * f[k]; scp += wp[k] * f[k]; }
                if (!have_l || sc > best_sc) { best_sc = sc; learn_pe = pe; have_l = 1; best_m = m; if (wi == 0) sl_snapshot_state(m, pe); }
                if (!have_s || scs > best_scr) { best_scr = scs; scr_pe = pe; have_s = 1; }
                if (!have_p || scp > best_scp) { best_scp = scp; pair_pe = pe; have_p = 1; best_m_pair = m; }
                rr ^= rr << 13; rr ^= rr >> 7; rr ^= rr << 17;
                {   /* reservoir sampling: 균등 무작위 */
                    rseen++;
                    if ((long)(rr % (uint64_t)rseen) == 0) rand_pe = pe;
                }
            }
        pe_prop += prop_pe; pe_rand += rand_pe; pe_oracle += oracle;
        pe_learn += learn_pe; pe_scr += scr_pe; pe_pair += pair_pe;
        if (aN < 8) {
            memcpy(aE[aN], E, sizeof(uint8_t) * N * N);
            aNegN[aN] = nobs_neg; aPosN[aN] = nobs_pos;
            for (int i2 = 0; i2 < nobs_neg; i2++) aNeg[aN][i2] = obs_neg[i2];
            for (int i2 = 0; i2 < nobs_pos; i2++) aPos[aN][i2] = obs_pos[i2];
            aMC[aN] = best_m; aMP[aN] = best_m_pair;
            aPC[aN] = learn_pe; aPP[aN] = pair_pe;
            for (int x2 = 0; x2 < N; x2++) aTru[aN][x2] = blocked[x2];
            aN++;
        }
        if (best_m != best_m_pair) diff_here = 1;
        if (diff_here) pick_diff++;
        steps_total++;
        var_total++;
        if (f6_max > f6_min) var_worlds++;
    }
    printf("SL-FIXTURE train_worlds=3 train_pairs=%ld test_worlds=%d singles/world=%d pairs/world=%ld\n",
           tr_pairs, worlds, natom, pair_total / worlds);
    printf("SL-WEIGHTS"); for (int k = 0; k < WF; k++) printf(" w%d=%ld", k + 1, w[k]);
    printf(" bias=%ld (4096 scale, centered ridge)\n", wb);
    printf("SL-SINGLE active=%ld total=%ld permille=%ld\n", single_active, single_total,
           single_total ? single_active * 1000 / single_total : 0);
    printf("SL-PAIR inter=%ld total=%ld permille=%ld\n", pair_inter, pair_total,
           pair_total ? pair_inter * 1000 / pair_total : 0);
    printf("SL-ARM base=%ld combined=%ld pair_only=%ld prop=%ld rand=%ld scramble=%ld oracle=%ld\n",
           pe_base_all, pe_learn, pe_pair, pe_prop, pe_rand, pe_scr, pe_oracle);
    int l1 = (pair_inter * 1000 / (pair_total ? pair_total : 1)) > (single_active * 1000 / (single_total ? single_total : 1));
    int l2 = (pe_prop < pe_base_all) && (pe_rand < pe_base_all);
    int l3 = (pe_learn < pe_rand) && (pe_learn < pe_scr);
    int l4 = (pe_learn < pe_pair) && (pe_learn <= pe_prop);
    printf("SL-L1 %s 집합(쌍) 상호작용 비율이 단일 활성 비율보다 높다 (0415 전제의 재측정)\n", l1 ? "PASS" : "FAIL");
    printf("SL-L2 %s 단일판정 기반 제안기와 무작위 쌍 모두 baseline 보다 낮다\n", l2 ? "PASS" : "FAIL");
    printf("SL-L3 %s 학습 제안기가 무작위·스크램블 대조를 이긴다\n", l3 ? "PASS" : "FAIL");
    printf("SL-L4 %s 결합(쌍+방향 특징)이 pair_only 와 prop 을 이긴다 (0424 H1)\n", l4 ? "PASS" : "FAIL");
    printf("SL-PICK-DIFF combined/pair_only 선택이 다른 세계 %d/%d\n", pick_diff, steps_total);
    printf("SL-DIRFEAT-VAR %s 후보별 방향 특징(f6=dir*(tgt-src)) 변이 세계 %d/%d · w_f6=%ld (vacuity guard)\n",
           (var_worlds == var_total && w[6] != 0) ? "PASS" : "FAIL",
           var_worlds, var_total, w[6]);
    const char *aep = getenv("SL_ARM_EMIT");
    if (aep) {
        FILE *f = fopen(aep, "w");
        if (!f) { printf("ARM-EMIT-FAIL\n"); return 1; }
        long sC = 0, sP = 0;
        for (int w = 0; w < aN; w++) { sC += aPC[w]; sP += aPP[w]; }
        fprintf(f, "(define arm-worlds (list");
        for (int w = 0; w < aN; w++) {
            fprintf(f, " (list (list");
            for (int p2 = 0; p2 < N * N; p2++) fprintf(f, " %d", (int)aE[w][p2]);
            fprintf(f, ") (list");
            for (int i2 = 0; i2 < aNegN[w]; i2++) fprintf(f, " %d", aNeg[w][i2] / N);
            fprintf(f, ") (list");
            for (int i2 = 0; i2 < aPosN[w]; i2++) fprintf(f, " %d", aPos[w][i2] / N);
            fprintf(f, ") (list");
            for (int x2 = 0; x2 < N; x2++) fprintf(f, " %d", (int)((aMC[w] >> x2) & 1u));
            fprintf(f, ") (list");
            for (int x2 = 0; x2 < N; x2++) fprintf(f, " %d", (int)((aMP[w] >> x2) & 1u));
            fprintf(f, ") (list");
            for (int x2 = 0; x2 < N; x2++) fprintf(f, " %d", aTru[w][x2]);
            fprintf(f, ") %ld %ld)", aPC[w], aPP[w]);
        }
        fprintf(f, "))\n(define arm-expect (list %ld %ld))\n", sC, sP);
        fclose(f);
        printf("ARM-EMIT worlds=%d sum_combined=%ld sum_pair=%ld -> %s\n", aN, sC, sP, aep);
    }
    if (ep) sl_emit(ep);
    printf("SL-DONE\n");
    return 0;
}

int main(int argc, char **argv) {
    { const char *e = getenv("SL_KTOL"); if (e) g_ktol = atoi(e); }
    { const char *e = getenv("CI_TRIPLE"); if (e) g_triple = atoi(e); }
    { const char *e = getenv("CI_EXTMATCH"); if (e) g_extmatch = atoi(e); }
    { const char *e = getenv("CI_FIXPOINT"); if (e) g_fixpoint = atoi(e); }
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    const char *emit = argc > 2 ? argv[2] : NULL;
    class_struct = argc > 4 ? atoi(argv[4]) : 0;
    class_k = argc > 5 ? atoi(argv[5]) : 2;
    seed0 = argc > 6 ? atoi(argv[6]) : 11;
    if (argc > 4 && strcmp(argv[4], "learn") == 0) return dl_main();
    if (argc > 4 && strcmp(argv[4], "setlabel") == 0) return sl_main();
    build_given();
    printf("CI-FIXTURE worlds=%d entities=%d class=%s obs=3neg+5pos cov=off,on\n",
           worlds, N, class_struct == 1 ? "deg_in>=K(구조)"
                      : class_struct == 2 ? "x<K(외연 스윕)" : "cls(x)==0 ids={0,4}(이름)");
    if (class_struct) printf("CI-CLASSK k=%d\n", class_k);

    if (emit) { int cov_e = argc > 3 ? atoi(argv[3]) : 0; emit_state(emit, worlds, cov_e); }
    for (int cov = 0; cov <= 1; cov++) {
        Score sc[NA];
        long cons[NA] = { 0 };
        char picked[NA][80];
        long size_sum = 0;
        memset(sc, 0, sizeof sc);
        memset(picked, 0, sizeof picked);
        for (int w = 0; w < worlds; w++) {
            build_world(seed0 + w, cov);
            { int nb = 0; for (int x = 0; x < N; x++) nb += is_blocked(x); size_sum += nb; }
            for (int a = 0; a < NA; a++) {
                Pick pk;
            if (a == A_GIVEN) pk = pick_given();
            else if (a == A_GEN_ALL) pk = g_fixpoint ? pick_fixpoint() : pick_main();   /* 0428-e1·0429 게이트 */
            else {
                int wname = (a == A_GEN_ALL || a == A_GEN_FIRST || a == A_GEN_ALL_MAX);
                int mdl = (a != A_GEN_FIRST);
                int mx = (a == A_GEN_STRUCT_MAX || a == A_GEN_ALL_MAX);
                pk = pick_gen(wname, 1, mdl, mx);
            }
                int nc = 0;
                score(&pk, a, &sc[a], &nc);
                cons[a] += nc;
                if (w == 0 && pk.found)
                    snprintf(picked[a], sizeof picked[a], "%s",
                             a == A_GIVEN ? given_name[pk.pick] : cand[pk.pick].name);
                if (cov == 0 && pk.found && pk.mask != true_mask())
                    printf("CI-MISS arm=%s world=%d pick=%s lits=%d mask=0x%02x (true=0x%02x)\n",
                           arm_name[a], w, a == A_GIVEN ? given_name[pk.pick] : cand[pk.pick].name,
                           pk.lits, pk.mask, true_mask());
            }
        }
        printf("CI-SIZE cov=%d class_size_avg=%d/n\n", cov, (int)size_sum / worlds);
        for (int a = 0; a < NA; a++)
            printf("CI-ARM %-11s cov=%d consistent_avg=%ld mask_exact=%d/%d pair_err=%-4ld "
                   "unobs_cls=%ld/%ld unobs_non=%ld/%ld\n",
                   arm_name[a], cov, cons[a] / worlds, (int)sc[a].mask_exact, worlds, sc[a].pair_err,
                   sc[a].unobs_cls, sc[a].unobs_tot, sc[a].unobs_non, sc[a].unobs_non_tot);
        printf("CI-PICK cov=%d given=%s | gen_struct=%s | gen_all=%s | gen_first=%s | gen_st_max=%s | gen_al_max=%s\n",
               cov, picked[A_GIVEN], picked[A_GEN_STRUCT], picked[A_GEN_ALL], picked[A_GEN_FIRST],
               picked[A_GEN_STRUCT_MAX], picked[A_GEN_ALL_MAX]);
    }
    printf("CI-DONE\n");
    return 0;
}
