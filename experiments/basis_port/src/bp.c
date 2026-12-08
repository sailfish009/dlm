/* 0428 basis_port — #13(모순 게이트)과 #74(k-허용), 비보존 철회를 본선 트리 안에서 계측한다.
 * 본선 구현을 직접 호출한다: pick_gated()/g_ktol 은 class_invent/src/ci.c 에 0428 로 추가된 API.
 */
#define main ci_main_for_bp
#include "../../class_invent/src/ci.c"
#undef main

static int bp_obs(int x, int y) {
    int p = x * N + y;
    for (int i = 0; i < nobs_neg; i++) if (obs_neg[i] == p) return 1;
    for (int i = 0; i < nobs_pos; i++) if (obs_pos[i] == p) return 1;
    return 0;
}
static int bp_add(void) {
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y] || bp_obs(x, y)) continue;
            if (is_blocked(x)) obs_neg[nobs_neg++] = x * N + y;
            else obs_pos[nobs_pos++] = x * N + y;
            return 1;
        }
    return 0;
}
static int bp_pick_excl(uint32_t forbid) {
    int best = -1, blits = 1 << 30, bex = -1;
    for (int i = 0; i < ncand; i++) {
        if (cand[i].mask == forbid || !consistent(cand[i].mask)) continue;
        int ex = excluded_edges(cand[i].mask);
        if (cand[i].lits < blits || (cand[i].lits == blits && ex > bex)) { blits = cand[i].lits; bex = ex; best = i; }
    }
    return best;
}
static int bp_ncons(void) { int n = 0; for (int i = 0; i < ncand; i++) if (consistent(cand[i].mask)) n++; return n; }

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    int seed0 = argc > 2 ? atoi(argv[2]) : 11;
    long g_gate = 0, g_ung = 0; int forced_n = 0, changed_unforced = 0;
    long ret_steps = 0; int ret_ok = 0;
    long k_nc[3] = {0}, k_pe[3] = {0};
    for (int w = 0; w < worlds; w++) {
        class_struct = 2; class_k = (w & 1) ? 3 : 4;
        build_world(seed0 + w, 0);
        build_given();
        build_cands(1, 1);
        g_ktol = 0;
        Pick g0 = pick_gen(1, 1, 1, 0);
        long pe0 = sl_pe(g0.mask);
        for (int i = 0; i < 4; i++) bp_add();
        int forced = !consistent(g0.mask);
        if (forced) {
            forced_n++;
            Pick gg = pick_gated(g0.mask);
            Pick gu = pick_gen(1, 1, 1, 0);
            g_gate += sl_pe(gg.mask); g_ung += sl_pe(gu.mask);
            printf("BP-GATE w=%d seed=%d forced=1 pe0=%ld pe_gate=%ld pe_ungated=%ld\n",
                   w, seed0 + w, pe0, sl_pe(gg.mask), sl_pe(gu.mask));
        } else if (pick_gated(g0.mask).mask != g0.mask) changed_unforced++;

        /* 비보존 철회: g0 배제, 다른 정의가 pe ≤ pe0 가 될 때까지 */
        int steps = 0, ok = 0;
        while (steps <= 16) {
            int bi = bp_pick_excl(g0.mask);
            if (bi >= 0 && sl_pe(cand[bi].mask) <= pe0) { ok = 1; break; }
            if (!bp_add()) break;
            steps++;
        }
        if (ok) { ret_ok++; ret_steps += steps; }
        printf("BP-RET w=%d seed=%d steps=%d ok=%d\n", w, seed0 + w, steps, ok);

        /* k-허용: 같은 관측에서 ncons/pe */
        build_world(seed0 + w, 0); build_given(); build_cands(1, 1);
        for (int k = 0; k <= 2; k++) {
            g_ktol = k;
            int nc = bp_ncons();
            Pick pk = pick_gen(1, 1, 1, 0);
            k_nc[k] += nc; k_pe[k] += pk.found ? sl_pe(pk.mask) : N * N;
        }
        g_ktol = 0;
    }
    printf("BP-AGG worlds=%d seed0=%d forced=%d unforced_changed=%d\n", worlds, seed0, forced_n, changed_unforced);
    printf("BP-GATE-SUM forced_n=%d pe_gate_mean=%.2f pe_ungated_mean=%.2f\n",
           forced_n, forced_n ? (double)g_gate / forced_n : 0.0, forced_n ? (double)g_ung / forced_n : 0.0);
    printf("BP-RET-SUM ok=%d/%d steps_mean=%.2f\n", ret_ok, worlds, ret_ok ? (double)ret_steps / ret_ok : 0.0);
    for (int k = 0; k <= 2; k++)
        printf("BP-K k=%d ncons_mean=%.2f pe_mean=%.2f\n", k, (double)k_nc[k] / worlds, (double)k_pe[k] / worlds);
    return 0;
}
