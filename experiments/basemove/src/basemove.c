/* basemove.c — 0.0403 1순위: 기저 이동 (고정 관측 하 공리 수정 + 철회 영수증)
 *
 * 질문: 고정된 관측 O = (O+, O-) 앞에서, 이론의 **공리(규칙)를 수정**하는 비보존적 전이가
 *       (a) O 를 만족시키고 (b) 기존에 증명되던 사실 중 유지분은 증명을 보존하며
 *       (c) 무효화분에는 명시적 **철회 영수증**을 발행하고 (d) 미관측 쌍에서도 정합적인가?
 *
 * 세계(구성): 엔티티 x ∈ [0,N), 기저 관계 E(x,y) (희소), 규칙
 *   T(x,y) :- E(x,y).                                   (현재 이론 T0)
 * 의도된 의미(숨김, 실험 구성):  T(x,y) :- E(x,y), class(x) != 0.
 *   → 이론은 가드(class)를 **잃은 상태**로 시작한다. 관측만 보고 가드를 복원해야 한다.
 * 관측: E 가 참인 쌍 중 SAMPLE 개를 표본. class(x)!=0 이면 O+, ==0 이면 O-.
 * 미관측(held-out): 표본에서 빠진 E 참 쌍 전부 — 여기서 이론의 **귀결**을 잰다.
 *
 * 팔(동일 관측, 동일 op 예산):
 *   base         T0 그대로 (수정 없음)
 *   guard        탐색된 단일 가드 추가  T(x,y) :- E(x,y), g(x)        [비보존 전이]
 *   split        두 규칙으로 분할      T(x,y) :- E(x,y), g1(x) | g2(x) [비보존, DL 큼]
 *   retract      규칙 철회             T(x,y) :- (없음)               [비보존, 유도력 상실]
 *   exception    예외 테이블 암기      T = E \ D-,  D- = 관측된 O-    [보존적 암기]
 *   random       무작위 단일 가드      [널 대조]
 *
 * 지표: O 만족(pos/neg), held-out 정합, DL(규칙+가드+예외 항목), ops(유도 확장 수), 영수증 수.
 * 비용 원장 분리(0.0403-R1): sel_ops(탐색: consistent/score 호출) 와 derive_ops(그 팔의 유도) 를
 *   따로 센다. 한 카운터에 누적하면 표의 ops 가 두 배로 부풀고 선택 비용은 사라진다.
 * 라벨: 관측은 데이터(measured), 의도된 의미는 구성(by construction) — 문서에 명시.
 *
 * C only → LLVM IR. 영수증·유지분·O 만족은 Maru 가 독립 재계산한다(bm_check.l). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 32
#define SAMPLE 120
#define MAXPAIRS 1024

static uint64_t E[N];
static int ispair[N][N];
static int ptype[N][N];   /* 0=미관측, 1=O+, 2=O- */
static uint64_t ops = 0;        /* 유도 비용 원장: derives 한 번 = 간선 확인 + 술어/예외 평가 */
static uint64_t sel_ops = 0;    /* 선택 비용 원장: 탐색이 consistent()/score() 로 쓴 유도 비용 합 */

static int cls(int x) { return x % 4; }
static int intend(int x) { return cls(x) != 0; }   /* 숨은 의도 */

static uint64_t rs = 0x9E3779B97F4A7C15ULL;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

/* 후보 가드: 원자 술어. gkind 0=항상참, 1..4=cls==k, 5..8=cls!=k, 9=짝수, 10=홀수,
 * 11,12=차수 상위/하위 절반. */
#define NGC 13
static int gdeg[N];
static int gard_eval(int g, int x) {
    if (g == 0) return 1;
    if (g >= 1 && g <= 4) return cls(x) == (g - 1);
    if (g >= 5 && g <= 8) return cls(x) != (g - 5);
    if (g == 9) return (x % 2) == 0;
    if (g == 10) return (x % 2) == 1;
    if (g == 11) return gdeg[x] >= N / 8;
    if (g == 12) return gdeg[x] < N / 8;
    return 0;
}

static void build(void) {
    memset(E, 0, sizeof E); memset(ispair, 0, sizeof ispair); memset(ptype, 0, sizeof ptype);
    memset(gdeg, 0, sizeof gdeg);
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && (rnd() % 100) < 22) { E[x] |= 1ULL << y; ispair[x][y] = 1; }
    for (int x = 0; x < N; x++) {
        int d = 0; for (int y = 0; y < N; y++) if (ispair[x][y]) d++;
        gdeg[x] = d;
    }
    /* 관측 표본: E 참 쌍 중 SAMPLE 개, 앞쪽 절반에서 O+/O- 를 결정적으로 뽑는다 */
    int cand[N * N], nc = 0;
    for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (ispair[x][y]) cand[nc++] = x * N + y;
    /* 결정적 셔플 */
    for (int i = nc - 1; i > 0; i--) { int j = (int)(rnd() % (uint64_t)(i + 1)); int t = cand[i]; cand[i] = cand[j]; cand[j] = t; }
    int taken = 0;
    for (int i = 0; i < nc && taken < SAMPLE; i++) {
        int x = cand[i] / N, y = cand[i] % N;
        ptype[x][y] = intend(x) ? 1 : 2;
        taken++;
    }
}

/* 유도: 이론 파라미터 (mode, 가드 집합 g[0..ng), ex_deny) */
typedef struct { int mode; int ng; int g[3]; int deny[N][N]; } Th;
static void th_init(Th *t, int mode, int g1, int g2) {
    t->mode = mode; t->ng = (mode == 2) ? 2 : 1; t->g[0] = g1; t->g[1] = g2; t->g[2] = -1;
    memset(t->deny, 0, sizeof t->deny);
}
static void th_set(Th *t, int ng, const int *gs) {
    t->mode = 2; t->ng = ng;
    for (int i = 0; i < 3; i++) t->g[i] = i < ng ? gs[i] : -1;
    memset(t->deny, 0, sizeof t->deny);
}
static int th_any(Th *t, int x) {     /* split: ng 개 가드의 합집합 */
    for (int i = 0; i < t->ng; i++) if (gard_eval(t->g[i], x)) return 1;
    return 0;
}
/* mode: 0=base, 1=guard(g[0]), 2=split(g[0]|..|g[ng-1]), 3=retract, 4=exception */
static int derives(Th *t, int x, int y) {
    if (t->mode == 3) { ops++; return 0; }        /* 철회: 규칙 없음(간선 확인만) */
    if (!ispair[x][y]) { ops++; return 0; }
    ops++;                                        /* 간선 확인 1 op */
    switch (t->mode) {
    case 0: return 1;
    case 1: ops++; return gard_eval(t->g[0], x);               /* 가드 평가 1 op */
    case 2: ops += (uint64_t)t->ng; return th_any(t, x);        /* 절마다 가드 평가 */
    case 4: ops++; return !t->deny[x][y];                      /* 예외 조회 1 op */
    }
    return 0;
}
/* DL: 규칙 수 + 가드 리터럴 + 예외 항목 (문자 단위 근사) */
static int dl(Th *t) {
    switch (t->mode) {
    case 0: return 2;                    /* T :- E */
    case 1: return 4;                    /* T :- E, g */
    case 2: return 4 * t->ng;            /* ng 개 규칙 × (2+2) */
    case 3: return 1;                    /* 철회된 이론(규칙 없음) */
    case 4: { int c = 2; for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (t->deny[x][y]) c++; return c; }
    }
    return 0;
}

typedef struct { int opos_ok, opos_tot, oneg_viol, oneg_tot, hold_ok, hold_tot, receipts, keep; } Score;
static Score score(Th *t) {
    Score s; memset(&s, 0, sizeof s);
    for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) {
        if (!ispair[x][y]) continue;
        int d = derives(t, x, y);
        if (ptype[x][y] == 1) { s.opos_tot++; s.opos_ok += d; }
        else if (ptype[x][y] == 2) { s.oneg_tot++; s.oneg_viol += d; }
        else { s.hold_tot++; s.hold_ok += (d == intend(x)); }
    }
    return s;
}
static int consistent(Th *t) { Score s = score(t); return s.opos_ok == s.opos_tot && s.oneg_viol == 0; }

/* split 후보의 잉여 절 금지: 각 가드는 "자기만 참인 엔티티"를 최소 하나 가져야 한다.
 * 없으면 그 절은 다른 절의 부분집합이므로 합집합이 단일 가드와 동일해진다(중복 합집합). */
static int nonredundant(const int *gs, int ng) {
    for (int i = 0; i < ng; i++) {
        int alone = 0;
        for (int x = 0; x < N && !alone; x++) {
            if (!gard_eval(gs[i], x)) continue;
            int other = 0;
            for (int j = 0; j < ng; j++) if (j != i && gard_eval(gs[j], x)) other = 1;
            if (!other) alone = 1;
        }
        if (!alone) return 0;
    }
    return 1;
}

int main(int argc, char **argv) {
    build();
    const char *emit_path = NULL;
    int emit_g = -1, gmap = 0;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--emit") && i + 1 < argc) emit_path = argv[++i];
        else if (!strcmp(argv[i], "--guard") && i + 1 < argc) emit_g = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--gmap")) gmap = 1;
    }

    /* ---------- 탐색: O 만족 + 최소 DL ---------- */
    ops = 0;
    int best_g = -1, best_dl = 1 << 30;
    for (int g = 0; g < NGC; g++) {
        Th t; th_init(&t, 1, g, -1);
        if (!consistent(&t)) continue;
        int L = dl(&t);
        if (L < best_dl) { best_dl = L; best_g = g; }
    }
    uint64_t sel_guard = ops; ops = 0;
    /* split 탐색: k=2,3 개 가드의 합집합 중 O 만족 + 최소 DL. 각 가드는 필수(잉여 절 금지).
     * 2절이 불가능하면 3절 다중 클래스 분할로 간다(현 후보 공간에서 cls==1|cls==2 는 cls==3 을 놓친다). */
    int bs[3] = { -1, -1, -1 }, bn = 0;
    for (int k = 2; k <= 3 && !bn; k++) {
        for (int a = 0; a < NGC && !bn; a++)
        for (int b = a + 1; b < NGC && !bn; b++) {
            if (k == 2) {
                int gs[2]; gs[0] = a; gs[1] = b;
                Th t; th_set(&t, 2, gs);
                if (consistent(&t) && nonredundant(gs, 2)) { bs[0] = a; bs[1] = b; bn = 2; }
            } else {
                for (int c = b + 1; c < NGC && !bn; c++) {
                    int gs[3]; gs[0] = a; gs[1] = b; gs[2] = c;
                    Th t; th_set(&t, 3, gs);
                    if (consistent(&t) && nonredundant(gs, 3)) { bs[0] = a; bs[1] = b; bs[2] = c; bn = 3; }
                }
            }
        }
    }
    uint64_t sel_split = ops; ops = 0;
    if (!bn) { printf("BM-SPLIT-NONE\n"); return 1; }
    /* 널: 무작위 단일 가드(시드 결정) — 표의 random 행 */
    int rg = (int)(rnd() % (uint64_t)NGC);

    Th arms[6]; memset(arms, 0, sizeof arms);
    th_init(&arms[0], 0, -1, -1);
    th_init(&arms[1], 1, best_g < 0 ? 0 : best_g, -1);
    if (bn == 2) th_init(&arms[2], 2, bs[0], bs[1]); else th_set(&arms[2], bn, bs);
    th_init(&arms[3], 3, -1, -1);
    th_init(&arms[4], 4, -1, -1);
    th_init(&arms[5], 1, rg, -1);
    for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (ptype[x][y] == 2) arms[4].deny[x][y] = 1;

    const char *names[6] = { "base", "guard", "split", "retract", "exception", "random" };
    printf("BM labels=measured-obs,intended-by-construction N=%d sample=%d best_guard=%d split=(",
           N, SAMPLE, best_g);
    for (int i = 0; i < bn; i++) printf("%s%d", i ? "," : "", bs[i]);
    printf(") random_guard=%d\n", rg);
    printf("BM arm opos oneg_viol hold_ok/hold_tot dl sel_ops derive_ops receipts keep\n");
    for (int i = 0; i < 6; i++) {
        ops = 0;
        Score s = score(&arms[i]);
        /* 유도 원장은 이 팔의 유도만 센다(영수증/유지분 재유도는 원장 밖) */
        uint64_t derive_ops = ops; ops = 0;
        uint64_t my_sel = i == 1 ? sel_guard : (i == 2 ? sel_split : 0);
        /* 철회 영수증: base 유도 O, 수정 후 비유도. 유지분: 양쪽 유도 */
        Th base; th_init(&base, 0, -1, -1);
        int rec = 0, keep = 0;
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) {
            if (!ispair[x][y]) continue;
            int db = derives(&base, x, y), dn = derives(&arms[i], x, y);
            if (db && !dn) rec++;
            if (db && dn) keep++;
        }
        s.receipts = rec; s.keep = keep;
        printf("BM %-9s %d/%d %d/%d %d/%d %d %llu %llu %d %d\n",
               names[i], s.opos_ok, s.opos_tot, s.oneg_viol, s.oneg_tot,
               s.hold_ok, s.hold_tot, dl(&arms[i]),
               (unsigned long long)my_sel, (unsigned long long)derive_ops, rec, keep);
    }
    /* 선택 비용 원장(별도): 탐색이 쓴 유도 비용. 표의 derive_ops 와 섞지 않는다. */
    sel_ops = sel_guard + sel_split;
    printf("BM-SEL guard_search=%llu split_search=%llu total=%llu\n",
           (unsigned long long)sel_guard, (unsigned long long)sel_split, (unsigned long long)sel_ops);
    /* 널 대조: 정답 가드를 뺀 전 가드 분포의 평균(결정적). 단일 추첨 1개는 분산이 크다. */
    {
        int n = 0; double so = 0, sv = 0, sh = 0;
        for (int g = 0; g < NGC; g++) {
            if (g == best_g) continue;
            Th t; th_init(&t, 1, g, -1);
            Score s = score(&t);
            so += s.opos_ok; sv += s.oneg_viol; sh += s.hold_ok; n++;
        }
        ops = 0;
        printf("BM-NULL guards=%d opos_mean=%.2f ominus_viol_mean=%.2f hold_mean=%.2f\n", n, so / n, sv / n, sh / n);
    }
    if (gmap) {
        for (int g = 0; g < NGC; g++) {
            Th t; th_init(&t, 1, g, -1);
            Score s = score(&t);
            printf("BM-GMAP %d %d/%d %d/%d %d/%d %d\n",
                   g, s.opos_ok, s.opos_tot, s.oneg_viol, s.oneg_tot, s.hold_ok, s.hold_tot, dl(&t));
        }
        ops = 0;
    }
    printf("BM-SUMMARY\n");

    /* ---------- Maru 픽스처: 선택된 가드 이론의 영수증·유지분·O 만족 재계산용 ---------- */
    if (emit_path) {
        FILE *f = fopen(emit_path, "w");
        if (!f) return 1;
        int g = emit_g >= 0 ? emit_g : (best_g < 0 ? 0 : best_g);
        fprintf(f, ";; 자동 생성: basemove.c --emit (선택 이론 = add-guard g=%d)\n", g);
        fprintf(f, "(define bm-n %d)\n(define bm-g %d)\n", N, g);
        fprintf(f, "(define bm-cls (list");
        for (int x = 0; x < N; x++) fprintf(f, " %d", cls(x));
        fprintf(f, "))\n(define bm-edges (list");
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (ispair[x][y]) fprintf(f, " (list %d %d)", x, y);
        fprintf(f, "))\n(define bm-opos (list");
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (ptype[x][y] == 1) fprintf(f, " (list %d %d)", x, y);
        fprintf(f, "))\n(define bm-ominus (list");
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) if (ptype[x][y] == 2) fprintf(f, " (list %d %d)", x, y);
        fprintf(f, "))\n");
        /* 영수증/유지분 (base 대비) */
        Th base; th_init(&base, 0, -1, -1);
        Th rev; th_init(&rev, 1, g, -1);
        fprintf(f, "(define bm-receipts (list");
        int nrec = 0;
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++)
            if (ispair[x][y] && derives(&base, x, y) && !derives(&rev, x, y)) { fprintf(f, " (list %d %d)", x, y); nrec++; }
        fprintf(f, "))\n(define bm-keep (list");
        int nkeep = 0;
        for (int x = 0; x < N; x++) for (int y = 0; y < N; y++)
            if (ispair[x][y] && derives(&base, x, y) && derives(&rev, x, y)) {
                fprintf(f, " (list %d %d)", x, y); nkeep++;   /* 전체 목록: 완전성 검사용 */
            }
        fprintf(f, "))\n");
        fclose(f);
        printf("BM-EMIT guard=%d receipts=%d keep_sample=%d\n", g, nrec, nkeep);
    }
    return 0;
}