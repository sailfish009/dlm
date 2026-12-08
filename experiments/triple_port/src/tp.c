/* 0428-g2 — 3-리터럴 결합 편입 측정.
 * 같은 세계에서 2-리터럴/3-리터럴 후보 집합과 선택 규칙(MDL/최대배제/최소배제)별
 * pe·ncons·후보 수를 비교한다. oracle3 은 선택 규칙이 아니라 참조값(3-리터럴 중 최소 pe)이다.
 */
#define main ci_main_for_tp
#include "../../class_invent/src/ci.c"
#undef main

static int pick_rule(int rule) {   /* 0=본선 MDL(pick_gen(1,1,1,0)), 1=max-exclusion, 2=min-exclusion */
    int best = -1;
    if (rule == 0) {
        int blits = 1 << 30, bex = 1 << 30;   /* 본선과 동일: 최소 리터럴, 동점 시 최소 배제 */
        for (int i = 0; i < ncand; i++) {
            if (!consistent(cand[i].mask)) continue;
            int ex = excluded_edges(cand[i].mask);
            if (cand[i].lits < blits || (cand[i].lits == blits && ex < bex)) { blits = cand[i].lits; bex = ex; best = i; }
        }
    } else {
        int bv = -1;
        for (int i = 0; i < ncand; i++) {
            if (!consistent(cand[i].mask)) continue;
            int ex = excluded_edges(cand[i].mask);
            if (best < 0 || (rule == 1 ? ex > bv : ex < bv)) { bv = ex; best = i; }
        }
    }
    return best;
}
static int ncons_now(void) { int n = 0; for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask)) n++; return n; }
static long oracle_any(void) {
    long o = -1;
    for (int i = 0; i < ncand; i++) {
        if (!consistent(cand[i].mask)) continue;
        long pe = sl_pe(cand[i].mask);
        if (o < 0 || pe < o) o = pe;
    }
    return o;
}
static long oracle_triple(void) {
    long o = -1;
    for (int i = 0; i < ncand; i++) {
        if (cand[i].lits < 3 || !consistent(cand[i].mask)) continue;
        long pe = sl_pe(cand[i].mask);
        if (o < 0 || pe < o) o = pe;
    }
    return o;
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    int seed0 = argc > 2 ? atoi(argv[2]) : 11;
    long pe2[3] = {0}, pe3[3] = {0};
    int better[3] = {0}, same[3] = {0}, worse[3] = {0};
    long nc2 = 0, nc3 = 0, cand2 = 0, cand3 = 0, orc_sum = 0, orc2_sum = 0;
    int orc_n = 0;
    for (int w = 0; w < worlds; w++) {
        class_struct = 2; class_k = (w & 1) ? 3 : 4;
        build_world(seed0 + w, 0);
        build_given();

        g_triple = 0; build_cands(1, 1);
        int n2 = ncons_now(), c2 = ncand;
        long o2 = oracle_any();
        long p2[3];
        for (int r = 0; r < 3; r++) { int i = pick_rule(r); p2[r] = i >= 0 ? sl_pe(cand[i].mask) : N * N; }

        g_triple = 1; build_cands(1, 1);
        int n3 = ncons_now(), c3 = ncand;
        long p3[3];
        for (int r = 0; r < 3; r++) { int i = pick_rule(r); p3[r] = i >= 0 ? sl_pe(cand[i].mask) : N * N; }
        long o3 = oracle_triple();
        if (o3 >= 0) { orc_sum += o3; orc_n++; }
        g_triple = 0;

        nc2 += n2; nc3 += n3; cand2 += c2; cand3 += c3; orc2_sum += o2;
        for (int r = 0; r < 3; r++) {
            pe2[r] += p2[r]; pe3[r] += p3[r];
            if (p3[r] < p2[r]) better[r]++; else if (p3[r] == p2[r]) same[r]++; else worse[r]++;
        }
        printf("TP w=%d seed=%d cand2=%d ncons2=%d cand3=%d ncons3=%d | mdl %ld->%ld max %ld->%ld min %ld->%ld oracle3=%ld\n",
               w, seed0 + w, c2, n2, c3, n3, p2[0], p3[0], p2[1], p3[1], p2[2], p3[2], o3);
    }
    const char *rn[3] = {"mdl", "maxex", "minex"};
    printf("TP-AGG worlds=%d seed0=%d cand2_mean=%.1f cand3_mean=%.1f ncons_ratio=%.2f cand_ratio=%.2f oracle3_present=%d/%d\n",
           worlds, seed0, (double)cand2 / worlds, (double)cand3 / worlds,
           (double)nc3 / (nc2 ? nc2 : 1), (double)cand3 / (cand2 ? cand2 : 1), orc_n, worlds);
    for (int r = 0; r < 3; r++)
        printf("TP-RULE %s pe2_mean=%.2f pe3_mean=%.2f better=%d same=%d worse=%d\n",
               rn[r], (double)pe2[r] / worlds, (double)pe3[r] / worlds, better[r], same[r], worse[r]);
    if (orc_n) printf("TP-ORACLE3 mean=%.2f\n", (double)orc_sum / orc_n);
    printf("TP-ORACLE2 mean=%.2f (2-리터럴 집합 내 최소 pe)\n", (double)orc2_sum / worlds);
    return 0;
}