/* e2_context: 가산 문맥(residual stream 유추) vs 스코프 문맥의 건전성·재사용 실험.
 *
 * 질문: 분기에서 가정 아래 유도한 사실을 문맥에 가산적으로 누적하면(트랜스포머 residual
 *       stream 의 대응), (a) 가정 해제 후 부당한 증명이 생기는가, (b) 같은 가정을 쓰는
 *       형제 분기끼리 작업을 재사용해 실제 이득이 있는가?
 *
 * 판정자 = 커널. 커널은 가정 라벨을 가진 폐포다: 사실은 가정 집합 라벨을 달고 다니고,
 * 목표의 허용 가정(allowed)에 라벨이 포함될 때만 증명이다. 병합 정책과 무관하게 계산된다.
 *
 * 정책 4종:
 *   scoped   : 부모 풀만 읽고, 해제 시 label ⊆ parent 문맥인 사실만 올린다.
 *   additive : 부모 ∪ 공유 풀을 읽고 **라벨을 지운다**(provenance 없음), 해제 시 전부 공유.
 *   labeled  : 부모 ∪ 공유 풀을 읽고 라벨을 유지(label ⊆ C 필터), 해제 시 전부 공유.
 *   mutant   : scoped 인데 해제 필터를 빠뜨림(검사기 비공허성용).
 *
 * 지표: claim / sound / unsound / missing, work(분기가 새로 유도한 원자 수 합 — 재사용 이득의 역수).
 *
 * 세계는 코드로 고정(난수 없음) — 재현 가능. */
#include <stdio.h>
#include <string.h>
#include <stdint.h>

#define NA 28
#define NH 4
#define NR 40
#define NLAB 16
#define MAXB 8

typedef struct { int head, b1, b2; } Rule;
static Rule rules[NR];
static int nrule = 0;
static uint64_t F0 = 0;
static char *an[NA];

static uint32_t lab_all[NA];   /* 커널 기준(C=ALL) 라벨 집합 */
static uint32_t lab_con[NA];

static void add_rule(int h, int b1, int b2) { rules[nrule].head = h; rules[nrule].b1 = b1; rules[nrule].b2 = b2; nrule++; }
static int subset(uint32_t L, uint32_t C) { return (L & ~C) == 0; }

static void closure(uint32_t C, uint32_t *lab) {
    memset(lab, 0, sizeof(uint32_t) * NA);
    for (int a = 0; a < NA; a++) if (F0 >> a & 1ULL) lab[a] |= 1u << 0;
    for (int a = 0; a < NH; a++) if (C >> a & 1u) lab[a] |= 1u << (1u << a);
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int r = 0; r < nrule; r++) {
            uint32_t l1 = lab[rules[r].b1];
            uint32_t l2 = rules[r].b2 >= 0 ? lab[rules[r].b2] : (1u << 0);
            if (!l1 || !l2) continue;
            for (int L1 = 0; L1 < NLAB; L1++) {
                if (!(l1 >> L1 & 1u)) continue;
                for (int L2 = 0; L2 < NLAB; L2++) {
                    if (!(l2 >> L2 & 1u)) continue;
                    uint32_t L = (uint32_t)(L1 | L2);
                    if (!subset(L, C)) continue;
                    if (!(lab[rules[r].head] & (1u << L))) { lab[rules[r].head] |= 1u << L; changed = 1; }
                }
            }
        }
    }
}

/* 독립 오라클: 라벨 없이 "F ∪ allowed 가정" 에서 평범한 전방 폐포 (다른 알고리즘) */
static uint64_t plain_closure(uint32_t C) {
    uint64_t k = F0;
    for (int a = 0; a < NH; a++) if (C >> a & 1u) k |= 1ULL << a;
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int r = 0; r < nrule; r++) {
            int ok = (k >> rules[r].b1 & 1ULL) && (rules[r].b2 < 0 || (k >> rules[r].b2 & 1ULL));
            if (ok && !(k >> rules[r].head & 1ULL)) { k |= 1ULL << rules[r].head; changed = 1; }
        }
    }
    return k;
}
static int kernel_provable_bf(int goal, uint32_t allowed) { return (plain_closure(allowed) >> goal) & 1; }

static int kernel_provable(int goal, uint32_t allowed) {
    closure(0xF, lab_all);
    for (int L = 0; L < NLAB; L++)
        if ((lab_all[goal] >> L & 1u) && subset((uint32_t)L, allowed)) return 1;
    return 0;
}

typedef struct { uint32_t C; uint32_t pool[NA]; } Node;

static int policy = 0;         /* 0 scoped, 1 additive, 2 labeled, 3 mutant */
static uint32_t shared[NA];
static long work_total = 0;

static int pool_has(uint32_t v) { return v != 0; }

static void seed_from(uint32_t *dst, const uint32_t *src, uint32_t C) {
    for (int a = 0; a < NA; a++)
        for (int L = 0; L < NLAB; L++)
            if ((src[a] >> L & 1u) && subset((uint32_t)L, C)) dst[a] |= 1u << L;
}

static void seed_strip(uint32_t *dst, const uint32_t *src) {
    for (int a = 0; a < NA; a++) if (pool_has(src[a])) dst[a] |= 1u << 0;   /* provenance 제거 */
}

static void branch_run(Node *parent, int assume, Node *nd) {
    nd->C = parent->C | (1u << assume);
    memset(nd->pool, 0, sizeof nd->pool);
    seed_from(nd->pool, parent->pool, nd->C);
    if (policy == 1) { seed_strip(nd->pool, shared); seed_strip(nd->pool, parent->pool); }
    if (policy == 2) seed_from(nd->pool, shared, nd->C);

    uint32_t before[NA]; memcpy(before, nd->pool, sizeof before);
    uint32_t acc[NA]; closure(nd->C, acc);
    for (int a = 0; a < NA; a++) {
        for (int L = 0; L < NLAB; L++)
            if ((acc[a] >> L & 1u) && subset((uint32_t)L, nd->C)) nd->pool[a] |= 1u << L;
    }
    /* work: 이 분기가 입력에 없던 원자를 새로 얻었으면 1 */
    for (int a = 0; a < NA; a++) if (!pool_has(before[a]) && pool_has(nd->pool[a])) work_total++;
}

static void discharge(Node *child, Node *parent) {
    for (int a = 0; a < NA; a++)
        for (int L = 0; L < NLAB; L++) {
            if (!(child->pool[a] >> L & 1u)) continue;
            if (policy == 0) { if (subset((uint32_t)L, parent->C)) parent->pool[a] |= 1u << L; }
            else if (policy == 3) parent->pool[a] |= 1u << L;        /* 필터 누락(변이) */
            else shared[a] |= 1u << L;                                /* additive/labeled: 공유 풀 */
        }
}

static int claimed(Node *root, int goal, uint32_t allowed) {
    if (policy == 1) return shared[goal] != 0;                        /* 라벨 무시 */
    if (policy == 2) {
        for (int L = 0; L < NLAB; L++)
            if ((shared[goal] >> L & 1u) && subset((uint32_t)L, allowed)) return 1;
        return 0;
    }
    for (int L = 0; L < NLAB; L++)
        if ((root->pool[goal] >> L & 1u) && (policy == 3 ? 1 : subset((uint32_t)L, allowed))) return 1;
    return 0;
}

static void fixture(void) {
    for (int i = 0; i < NA; i++) an[i] = "";
    an[0]="h0"; an[1]="h1"; an[2]="h2"; an[3]="h3";
    an[4]="a"; an[5]="b"; an[6]="c"; an[7]="d"; an[8]="e"; an[9]="f";
    an[10]="g"; an[11]="k"; an[12]="m"; an[13]="n"; an[14]="p"; an[15]="q";
    an[16]="r"; an[17]="s"; an[18]="t"; an[19]="u"; an[20]="v"; an[21]="w";
    an[22]="base"; an[23]="hyp_only"; an[24]="chain4"; an[25]="chain5";
    an[26]="chain6"; an[27]="chain7";

    F0 = (1ULL<<4)|(1ULL<<5)|(1ULL<<22);       /* a, b, base */
    add_rule(6, 4, -1);      /* c :- a          (무가정, 모든 분기 공통) */
    add_rule(7, 6, -1);      /* d :- c */
    add_rule(10, 7, 5);      /* g :- d,b         → g1 */
    add_rule(23, 0, -1);     /* hyp_only :- h0   → g2 근거 */
    add_rule(8, 23, -1);     /* e :- hyp_only */
    add_rule(9, 8, 1);       /* f :- e,h1        → g3 근거(중첩) */
    add_rule(11, 1, -1);     /* k :- h1 */
    add_rule(12, 11, 2);     /* m :- k,h2 */
    add_rule(13, 6, 11);     /* n :- c,k */
    add_rule(14, 13, -1);    /* p :- n           → g4 */
    /* 가정 h0 아래에서만 유도되는 사슬(형제 분기 재사용 측정용) */
    add_rule(24, 23, 22);    /* chain4 :- hyp_only,base */
    add_rule(25, 24, -1);    /* chain5 :- chain4 */
    add_rule(26, 25, -1);    /* chain6 :- chain5 */
    add_rule(27, 26, -1);    /* chain7 :- chain6 */
}

int main(int argc, char **argv) {
    int distinct = (argc > 1 && !strcmp(argv[1], "--distinct"));
    fixture();
    Node root; root.C = 0; memset(root.pool, 0, sizeof root.pool);
    closure(0, lab_con); memcpy(root.pool, lab_con, sizeof root.pool);

    struct { int atom; uint32_t allowed; const char *nm; } goals[] = {
        { 10, 0x0, "g1_from_F" },
        { 23, 0x0, "g2_needs_h0" },
        { 9,  0x0, "g3_needs_h0h1" },
        { 14, 0x0, "g4_needs_h1" },
        { 27, 0x0, "g5_chain_needs_h0" },
        { 23, 0x1, "g6_at_branchA_allowed_h0" },
    };
    int ng = (int)(sizeof goals / sizeof goals[0]);
    int truth[8];
    int agree = 1;
    for (int i = 0; i < ng; i++) {
        int a = kernel_provable(goals[i].atom, goals[i].allowed);
        int b = kernel_provable_bf(goals[i].atom, goals[i].allowed);
        if (a != b) agree = 0;
        truth[i] = a;
        printf("E2-KERNEL goal=%-26s labeled=%d brute=%d %s\n", goals[i].nm, a, b, a == b ? "agree" : "DISAGREE");
    }
    printf(agree ? "E2-KERNEL-AGREE labeled kernel == plain-closure oracle (6 goals)\n"
                 : "E2-KERNEL-DISAGREE\n");

    printf("E2-FIXTURE atoms=%d rules=%d hyps=%d goals=%d mode=%s\n", NA, nrule, NH, ng, distinct ? "distinct-assumptions" : "shared-assumption");
    for (int i = 0; i < ng; i++)
        printf("E2-TRUTH %-26s atom=%-10s allowed=%u kernel=%d\n", goals[i].nm, an[goals[i].atom], goals[i].allowed, truth[i]);

    const char *pname[4] = { "scoped", "additive", "labeled", "mutant" };
    int uns[4] = {0}, mis[4] = {0}, clm[4] = {0};
    long work[4] = {0};

    for (policy = 0; policy < 4; policy++) {
        memset(shared, 0, sizeof shared);
        work_total = 0;
        Node A, A2, B;
        /* 같은 가정 h0 를 쓰는 형제 분기 A, A2 + 다른 가정 h2 의 B.
         * A 를 먼저 해제해 공유 풀에 넣어야 A2 가 재사용할 수 있다(스코프는 공유를 못 본다). */
        branch_run(&root, 0, &A);  discharge(&A, &root);
        branch_run(&root, distinct ? 3 : 0, &A2); discharge(&A2, &root);
        branch_run(&root, 2, &B);  discharge(&B, &root);

        int unsound = 0, missing = 0, claim = 0;
        for (int i = 0; i < ng; i++) {
            int c;
            if (goals[i].allowed != 0) {   /* 분기 문맥에서의 질의 */
                c = 0;
                for (int L = 0; L < NLAB; L++)
                    if ((A.pool[goals[i].atom] >> L & 1u) && subset((uint32_t)L, goals[i].allowed)) c = 1;
            } else c = claimed(&root, goals[i].atom, goals[i].allowed);
            if (c) claim++;
            if (c && !truth[i]) unsound++;
            if (!c && truth[i]) missing++;
        }
        clm[policy] = claim; uns[policy] = unsound; mis[policy] = missing; work[policy] = work_total;
        printf("E2-POLICY %-8s claim=%d/%d unsound=%d missing=%d work=%ld\n",
               pname[policy], claim, ng, unsound, missing, work_total);
    }

    /* 작업 절감: scoped 대비 labeled */
    printf("E2-WORK scoped=%ld labeled=%ld saving=%.1f%%\n",
           work[0], work[2], work[0] ? 100.0 * (double)(work[0]-work[2]) / (double)work[0] : 0.0);
    printf("E2-SUMMARY unsound scoped=%d additive=%d labeled=%d mutant=%d\n",
           uns[0], uns[1], uns[2], uns[3]);

    int ok = 1;
    if (!agree) { printf("E2-FAIL 커널 오라클 불일치\n"); ok = 0; }
    int ntrue = 0; for (int i = 0; i < ng; i++) ntrue += truth[i];
    if (ntrue < 2) { printf("E2-FAIL 픽스처 비공허(kernel true=%d)\n", ntrue); ok = 0; }
    if (uns[0] != 0 || mis[0] != 0) { printf("E2-FAIL scoped 건전성/완전성 unsound=%d missing=%d\n", uns[0], mis[0]); ok = 0; }
    if (uns[1] < 1) { printf("E2-FAIL additive 누설 0 — 대조 비공허성 실패\n"); ok = 0; }
    if (uns[2] != 0) { printf("E2-FAIL labeled 정책이 불건전 %d\n", uns[2]); ok = 0; }
    if (work[2] > work[0]) { printf("E2-FAIL labeled 작업량이 scoped 보다 많다 (%ld > %ld)\n", work[2], work[0]); ok = 0; }
    if (uns[3] < 1) { printf("E2-FAIL mutant 누설 0 — 검사기 비공허\n"); ok = 0; }
    if (!distinct && work[2] >= work[0]) { printf("E2-FAIL 재사용 이득 없음 (%ld vs %ld)\n", work[2], work[0]); ok = 0; }
    if (distinct && work[2] != work[0]) { printf("E2-FAIL 가정이 다를 때 labeled 작업이 scoped 와 달라짐 (%ld vs %ld)\n", work[2], work[0]); ok = 0; }
    if (!distinct) printf(ok ? "E2-PASS labeled 문맥: 재사용 이득 + 건전, 무라벨 가산은 누설\n" : "E2-FAIL\n");
    else printf(ok ? "E2-PASS-DISTINCT 가정이 다르면 labeled 재사용 이득 0(예상), 여전히 건전\n" : "E2-FAIL\n");
    return ok ? 0 : 1;
}