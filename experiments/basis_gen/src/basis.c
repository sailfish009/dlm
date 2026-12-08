/* basis_gen.c — 0414: 연역 기저 변경의 클래스 일반화 · 보존 · (후속) 깊이 외삽.
 *
 * 세계: 엔티티 0..N-1, cls(x)=x%4, 기저 관계 E(x,y).
 * 현재 이론 T0: T(x,y) :- E(x,y)                     (가드 없음)
 * 숨은 의도  : T(x,y) :- E(x,y), ¬block(x),  block(x) ≡ cls(x)==0
 *
 * 관측: 위반 3건(O-, cls==0 인 E 쌍) + 긍정 5건(O+, cls!=0 인 E 쌍).
 * 미관측: 나머지 E 쌍 전부 → **클래스 멤버**(cls==0, 관측에 없음)와 **비클래스**(cls!=0, 관측에 없음).
 *
 * 팔 4종:
 *   norev      : 개정 없음 → 모든 E 쌍을 T 로 유도
 *   exception  : 관측된 O- 3건만 제외(예외 테이블) → 미관측 클래스 멤버는 그대로 오답
 *   deductive  : 후보 차단 술어를 열거해 (i) 모든 O- 를 배제하고 (ii) O+ 를 하나도 배제하지 않는
 *                것을 고른 뒤, 최소 배제 집합(MDL)으로 확정. 커널이 조건을 검사한다.
 *   inductive  : 관측 인스턴스의 최근접 특징 (deg(x),deg(y)) 전이(최근접 이웃). cls 특징은 쓰지 않는다.
 *
 * 지표: 미관측 클래스 멤버 정답률(주), 미관측 비클래스 정답률, touched/preserved/receipts/ops.
 * K1: deductive 가 미관측 클래스에서 exception 을 못 이기면 "관측 단위 수정"으로 기록.
 * K2: deductive 가 inductive 를 못 이기면 이 과제의 연역 우위 없음.
 * K3: preserved < 전체 또는 영수증 집합 불일치 → 연산자 결함.
 *
 * 안전: 원자 인덱스 상한을 상수로 고정(AT ≤ 128). 비트마스크는 uint8_t 배열만 사용한다
 *      (0409 에서 64비트 시프트로 UB 를 만든 것을 반복하지 않는다).
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

#define N 8
#define AT (2 * N * N)              /* pred 0=E, 1=T */
#define ATOM(pred, x, y) ((pred) * N * N + (x) * N + (y))
#define MAXP 16

static uint8_t E[N * N];            /* E(x,y) 사실 */
static int cls_of(int x) { return x % 4; }
static int deg[N];
static long ops;   /* 유도 검사 수(커널 ops) */

/* 규칙: T(x,y) :- E(x,y), ¬block(x).  block 은 후보 술어 id */
enum { BLK_NONE = 0, BLK_C0, BLK_C1, BLK_C2, BLK_C3, BLK_NOTC0, BLK_DEGGE2, BLK_DEGLT2, BLK_TRUE, BLK_FALSE, BLK_N };
static const char *blk_name[BLK_N] = {
    "none", "cls==0", "cls==1", "cls==2", "cls==3", "cls!=0", "deg>=2", "deg<2", "always-true", "always-false"
};

static int blk_eval(int blk, int x) {
    switch (blk) {
    case BLK_NONE:   return 0;
    case BLK_C0:     return cls_of(x) == 0;
    case BLK_C1:     return cls_of(x) == 1;
    case BLK_C2:     return cls_of(x) == 2;
    case BLK_C3:     return cls_of(x) == 3;
    case BLK_NOTC0:  return cls_of(x) != 0;
    case BLK_DEGGE2: return deg[x] >= 2;
    case BLK_DEGLT2: return deg[x] < 2;
    case BLK_TRUE:   return 1;
    case BLK_FALSE:  return 0;
    }
    return 0;
}

/* 커널: 주어진 차단 술어로 T 를 유도 */
static void derive_T(int blk, uint8_t *T) {
    memset(T, 0, N * N);
    ops = 0;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++) {
            ops++;
            if (!E[x * N + y]) continue;
            if (blk_eval(blk, x)) continue;
            T[x * N + y] = 1;
        }
}

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static int obs_neg[MAXP], nobs_neg;
static int obs_pos[MAXP], nobs_pos;

static void build_world(int seed) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    memset(E, 0, sizeof E);
    memset(deg, 0, sizeof deg);
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && (int)(rnd() % 100) < 45) { E[x * N + y] = 1; deg[x]++; }
    /* 관측: 위반 3건(cls==0) + 긍정 5건(cls!=0) */
    nobs_neg = 0; nobs_pos = 0;
    for (int x = 0; x < N && (nobs_neg < 3 || nobs_pos < 5); x++)
        for (int y = 0; y < N; y++) {
            if (!E[x * N + y]) continue;
            if (cls_of(x) == 0 && nobs_neg < 3) obs_neg[nobs_neg++] = x * N + y;
            else if (cls_of(x) != 0 && nobs_pos < 5) obs_pos[nobs_pos++] = x * N + y;
        }
}

static int in_list(const int *l, int n, int v) {
    for (int i = 0; i < n; i++) if (l[i] == v) return 1;
    return 0;
}

/* 정답(의도): cls!=0 인 E 쌍 */
static int truth(int p) { return E[p] && cls_of(p / N) != 0; }

/* 팔별 예측 */
typedef struct {
    const char *name;
    int (*predict)(int p);
    int touched, preserved, receipts, ops;
} Arm;

static int pred_norev(int p) { return E[p]; }
static int pred_exception(int p) { return E[p] && !in_list(obs_neg, nobs_neg, p); }
static int g_blk = BLK_NONE;
static int pred_deductive(int p) { return E[p] && !blk_eval(g_blk, p / N); }

/* 귀납 대조: 관측 인스턴스 중 특징 (deg(x),deg(y)) 거리 최소의 라벨을 전이 */
static int pred_inductive(int p) {
    int bestd = 1 << 30, bestlab = 0;
    for (int i = 0; i < nobs_neg + nobs_pos; i++) {
        int q = (i < nobs_neg) ? obs_neg[i] : obs_pos[i - nobs_neg];
        int lab = (i < nobs_neg) ? 0 : 1;
        int d = abs(deg[p / N] - deg[q / N]) + abs(deg[p % N] - deg[q % N]);
        if (d < bestd) { bestd = d; bestlab = lab; }
    }
    return bestlab;
}

/* G2: 보존 — 원래 유도되던 참 정리(비클래스 E 쌍)가 개정 후에도 유도되는가 */
static int preserved(int blk) {
    uint8_t T[N * N];
    derive_T(blk, T);
    int ok = 0, tot = 0;
    for (int p = 0; p < N * N; p++)
        if (E[p] && cls_of(p / N) != 0) { tot++; if (T[p]) ok++; }
    return (tot && ok == tot) ? tot : -ok;   /* 양수 = 보존 수, 음수 = 실패 */
}


/* ================= G3: 깊이 외삽 =================
 * 의도된 이론: D_k(x,y) = x 에서 y 로 가는 길이 ≤k 경로 중, 각 단계의 **출발 엔티티**가
 * ¬block 인 것. 개정은 깊이 1 관측만으로 수행한다.
 *   deductive : base 규칙(D1)에 가드를 달면 모든 깊이가 상속 → 오차 0 이어야 한다.
 *   exception : 관측된 깊이1 쌍 3건만 삭제 → 깊이 2+ 에 남은 클래스 경로가 그대로 유도된다.
 *   inductive : 관측 인스턴스의 (deg,deg) 최근접 라벨을 깊이별 원자에 전이. */
#define DMAX 6

static int reach(int depth, int blk, const uint8_t *del, uint8_t *out, long *ops_out) {
    /* del != NULL 이면 그 쌍은 이론에서 제거된 것으로 본다(예외 테이블 팔) */
    uint8_t cur[N * N], next[N * N];
    memset(out, 0, N * N);
    memset(cur, 0, N * N);
    long ops = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && !blk_eval(blk, p / N)) { cur[p] = 1; out[p] = 1; ops++; }
    for (int d = 1; d < depth; d++) {
        memset(next, 0, N * N);
        for (int x = 0; x < N; x++)
            for (int z = 0; z < N; z++) {
                ops++;
                if (!cur[x * N + z]) continue;
                for (int y = 0; y < N; y++) {
                    ops++;
                    if (!E[z * N + y]) continue;
                    if (blk_eval(blk, z)) continue;
                    next[x * N + y] = 1;
                }
            }
        for (int p = 0; p < N * N; p++) if (next[p]) { cur[p] = 1; out[p] = 1; }
    }
    if (del) for (int p = 0; p < N * N; p++) if (del[p]) out[p] = 0, cur[p] = 0;
    if (ops_out) *ops_out = ops;
    return ops;
}

static void run_depth(int worlds) {
    long cls_ok[3] = {0}, cls_tot = 0, non_ok[3] = {0}, non_tot = 0;
    long ops_acc[3] = {0}, ops_tot[DMAX + 1];
    memset(ops_tot, 0, sizeof ops_tot);
    for (int w = 0; w < worlds; w++) {
        build_world(101 + w);
        uint8_t del[N * N]; memset(del, 0, sizeof del);
        for (int i = 0; i < nobs_neg; i++) del[obs_neg[i]] = 1;   /* 예외 테이블: 관측 3건 삭제 */

        uint8_t truthD[N * N], dedD[N * N], excD[N * N], indD[N * N];
        long o1 = 0, o2 = 0;
        int bd = -1, bex = 1 << 30;
        for (int b = 1; b < BLK_N; b++) {                /* 깊이1 관측으로만 가드 탐색 */
            int ok = 1;
            for (int i = 0; i < nobs_neg; i++) if (!blk_eval(b, obs_neg[i] / N)) { ok = 0; break; }
            if (ok) for (int i = 0; i < nobs_pos; i++) if (blk_eval(b, obs_pos[i] / N)) { ok = 0; break; }
            if (!ok) continue;
            int excl = 0;
            for (int p = 0; p < N * N; p++) if (E[p] && blk_eval(b, p / N)) excl++;
            if (excl < bex) { bex = excl; bd = b; }
        }
        if (bd < 0) bd = BLK_NONE;

        reach(DMAX, BLK_C0, NULL, truthD, NULL);         /* 의도(참 정답) */
        long od = reach(DMAX, bd, NULL, dedD, &o1);
        long oe = reach(DMAX, BLK_NONE, del, excD, &o2);
        ops_acc[0] += od; ops_acc[1] += oe; ops_acc[2] += od;
        /* inductive: 깊이1 관측 라벨의 최근접 전이를 모든 깊이에 동일 적용 */
        for (int p = 0; p < N * N; p++) indD[p] = (uint8_t)pred_inductive(p);
        for (int p = 0; p < N * N; p++) {
            int t = truthD[p] ? 1 : 0;
            if (t) { if (cls_of(p / N) == 0) cls_tot++; else non_tot++; }
            uint8_t pr[3] = { dedD[p], excD[p], indD[p] };
            for (int a = 0; a < 3; a++) {
                if (t && pr[a]) { if (cls_of(p / N) != 0) non_ok[a]++; }
                if (!t && pr[a]) { if (cls_of(p / N) == 0) cls_ok[a]++; }
            }
        }
        (void)ops_tot;
    }
    printf("BG-G3 depth=%d class_truth_atoms=%ld nonclass_truth_atoms=%ld\n", DMAX, cls_tot, non_tot);
    printf("BG-G3-TABLE arm class_false_positives(class atoms wrongly derived) nonclass_recall\n");
    for (int a = 0; a < 3; a++)
        printf("BG-G3-TABLE %-10s %ld %ld/%ld\n",
               (const char *[]){ "deductive", "exception", "inductive" }[a],
               cls_ok[a], non_ok[a], non_tot);
    printf("BG-OPS-TABLE arm derive_ops_per_world\n");
    for (int a = 0; a < 3; a++)
        printf("BG-OPS-TABLE %-10s %ld\n",
               (const char *[]){ "deductive", "exception", "inductive" }[a], ops_acc[a] / worlds);
}


/* ---- G2: 영수증 오라클용 상태 방출 (Maru 가 독립 재계산) ---- */
static void emit_state(const char *path) {
    build_world(11);
    int bd = -1, bex = 1 << 30;
    for (int b = 1; b < BLK_N; b++) {
        int ok = 1;
        for (int i = 0; i < nobs_neg; i++) if (!blk_eval(b, obs_neg[i] / N)) { ok = 0; break; }
        if (ok) for (int i = 0; i < nobs_pos; i++) if (blk_eval(b, obs_pos[i] / N)) { ok = 0; break; }
        if (!ok) continue;
        int excl = 0;
        for (int p = 0; p < N * N; p++) if (E[p] && blk_eval(b, p / N)) excl++;
        if (excl < bex) { bex = excl; bd = b; }
    }
    if (bd < 0) bd = BLK_NONE;
    uint8_t T[N * N]; derive_T(bd, T);
    FILE *f = fopen(path, "w"); if (!f) { perror("emit"); exit(2); }
    fprintf(f, ";; basis_gen 상태: 세계 1, 가드 후\n(define bg-n %d)\n", N);
    fprintf(f, "(define bg-guard %d)\n", bd);
    fprintf(f, "(define bg-cls (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", cls_of(x));
    fprintf(f, "))\n(define bg-deg (list");
    for (int x = 0; x < N; x++) fprintf(f, " %d", deg[x]);
    fprintf(f, "))\n(define bg-edges (list");
    for (int p = 0; p < N * N; p++) if (E[p]) fprintf(f, " (list %d %d)", p / N, p % N);
    fprintf(f, "))\n(define bg-receipts (list");
    int nr = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && !T[p]) { fprintf(f, " (list %d %d)", p / N, p % N); nr++; }
    fprintf(f, "))\n");
    int pres = 0, tot = 0;
    for (int p = 0; p < N * N; p++) if (E[p] && cls_of(p / N) != 0) { tot++; if (T[p]) pres++; }
    fprintf(f, "(define bg-preserved %d)\n(define bg-true-total %d)\n", pres, tot);
    fclose(f);
    printf("BG-EMIT guard=%d receipts=%d preserved=%d/%d -> %s\n", bd, nr, pres, tot, path);
}

int main(int argc, char **argv) {
    for (int i = 1; i < argc - 1; i++)
        if (!strcmp(argv[i], "--emit")) { emit_state(argv[i + 1]); return 0; }
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    printf("BG-FIXTURE entities=%d atoms=%d worlds=%d obs=3neg+5pos class=cls0 hidden=intent\n", N, AT, worlds);

    long cls_ok[4] = {0}, cls_tot = 0, non_ok[4] = {0}, non_tot = 0;
    long k3_fail = 0;
    long agg_touched[4] = {0}, agg_pres[4] = {0}, agg_rec[4] = {0};
    int guard_hist[BLK_N]; memset(guard_hist, 0, sizeof guard_hist);

    for (int w = 0; w < worlds; w++) {
        build_world(11 + w);

        /* deductive: 후보 차단 술어 열거 → 관측 일관 + 최소 배제 */
        g_blk = BLK_NONE;
        int best = -1, best_excl = 1 << 30;
        for (int b = 1; b < BLK_N; b++) {
            int ok = 1;
            for (int i = 0; i < nobs_neg; i++) if (!blk_eval(b, obs_neg[i] / N)) { ok = 0; break; }
            if (ok) for (int i = 0; i < nobs_pos; i++) if (blk_eval(b, obs_pos[i] / N)) { ok = 0; break; }
            if (!ok) continue;
            int excl = 0;
            for (int p = 0; p < N * N; p++) if (E[p] && blk_eval(b, p / N)) excl++;
            if (excl < best_excl) { best_excl = excl; best = b; }
        }
        if (best > 0) g_blk = best;
        guard_hist[g_blk]++;

        /* G2 보존 + 영수증 */
        int pres = preserved(g_blk);
        if (pres < 0) k3_fail++;
        int receipts = 0;
        {
            uint8_t T[N * N]; derive_T(g_blk, T);
            /* 영수증 = base 에서 유도되고 개정 후 비유도인 E 쌍 */
            for (int p = 0; p < N * N; p++) if (E[p] && !T[p]) receipts++;
            int uniq = 0;
            for (int i = 0; i < nobs_neg; i++) {   /* 관측 위반이 영수증에 포함되는지 */
                int p = obs_neg[i];
                if (E[p] && !T[p]) uniq++;
            }
            if (uniq != nobs_neg) k3_fail++;       /* 관측 위반 누락 = 영수증 불완전 */
        }

        /* 팔별 채점: 미관측만 */
        Arm arms[4] = {
            { "norev", pred_norev, 0, pres, receipts, 0 },
            { "exception", pred_exception, nobs_neg, pres, 0, 0 },
            { "deductive", pred_deductive, g_blk > 0 ? 1 : 0, pres, receipts, 0 },
            { "inductive", pred_inductive, 0, 0, 0, 0 },
        };
        for (int a = 0; a < 4; a++) {
            agg_touched[a] += arms[a].touched; agg_pres[a] += arms[a].preserved; agg_rec[a] += arms[a].receipts;
            for (int p = 0; p < N * N; p++) {
                if (!E[p]) continue;
                if (in_list(obs_neg, nobs_neg, p) || in_list(obs_pos, nobs_pos, p)) continue;  /* 관측 제외 */
                int t = truth(p), pr = arms[a].predict(p);
                if (cls_of(p / N) == 0) { cls_tot += 0; cls_ok[a] += (pr == t); }
                else { non_ok[a] += (pr == t); }
            }
        }
        for (int p = 0; p < N * N; p++) {
            if (!E[p]) continue;
            if (in_list(obs_neg, nobs_neg, p) || in_list(obs_pos, nobs_pos, p)) continue;
            if (cls_of(p / N) == 0) cls_tot++;
            else non_tot++;
        }
    }

    printf("BG-GUARD-HIST"); for (int b = 0; b < BLK_N; b++) if (guard_hist[b]) printf(" %s=%d", blk_name[b], guard_hist[b]); printf("\n");
    printf("BG-TABLE arm unobserved_class_acc unobserved_nonclass_acc touched preserved receipts\n");
    for (int a = 0; a < 4; a++) {
        printf("BG-TABLE %-10s cls=%ld/%-4ld noncls=%ld/%-4ld touched=%ld preserved=%ld receipts=%ld\n",
               (const char *[]){ "norev", "exception", "deductive", "inductive" }[a],
               cls_ok[a], cls_tot, non_ok[a], non_tot,
               agg_touched[a], agg_pres[a], agg_rec[a]);
    }
    printf("BG-K3 preserved_failures=%ld (0 이어야 함)\n", k3_fail);
    printf("BG-K1 %s (deductive cls=%ld vs exception cls=%ld)\n",
           cls_ok[2] > cls_ok[1] ? "PASS-class-generalizes" : "KILL-observation-level", cls_ok[2], cls_ok[1]);
    printf("BG-K2 %s (deductive %ld/%ld vs inductive %ld/%ld)\n",
           (cls_ok[2] > cls_ok[3] && non_ok[2] >= non_ok[3]) ? "PASS-deductive-leads" : "KILL-no-advantage",
           cls_ok[2], cls_tot, cls_ok[3], non_ok[3]);
    printf("BG-OPS kernel_ops_per_world=%ld (T 유도 검사, 깊이1)\n", ops);
    run_depth(worlds);
    printf("BG-DONE\n");
    return 0;
}