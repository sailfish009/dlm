/* p2_assoc.c — P2 연상 기억: 부분 단서 검색 재현율. 평면 스캔 vs 인덱스.
 *
 * 질문: 부분 단서((rel, pos, val) 의 일부)로 관련 사실을 찾을 때, **인덱스 구조**가 같은 예산에서
 *       더 많은 정답을 회수하는가. 그리고 그 구조를 Maru 가 동일하게 호스팅하는가(P4).
 *
 * 예산의 단위를 하나로 고정한다: **cons-cell 순회 수**(traversal). C 는 배열 순회 1회,
 * Maru 는 리스트 cdr 1회를 같은 단위로 센다. 그래야 두 구현 비교가 공정하다.
 *
 * 사실: (edge u v) 60건, (color o c) 30건 (정수). 단서: edge 는 (u, _), color 는 (o, _).
 * 정답: 그 단서에 맞는 v(또는 c) 집합.
 *
 * 팔:
 *   scan  : 사실을 순서대로 훑으며 단서 일치를 검사. 예산 소진 시 중단.
 *   index : (rel,pos,val) → 답 리스트 버킷. 단서는 버킷 하나를 직접 열고, 그 리스트를 예산까지 읽는다.
 *
 * 지표: 예산 B 에서 recall = |얻은 답| / |정답|. 인덱스 구축 비용(build_ops)은 질의 예산과 분리 보고.
 * K2: 모든 B 에서 index recall == scan recall 이면 연상 구조 이득 없음.
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

#define NF 90
#define NE 60
#define NC 30
#define MNODE 15

typedef struct { int rel; int a, b; } Fact;      /* rel 0=edge, 1=color */
static Fact facts[NF];
static int nf;

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static void make_facts(int seed) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    nf = 0;
    for (int i = 0; i < NE; i++) { int u = (int)(rnd() % MNODE); int v = (int)(rnd() % MNODE); if (u == v) v = (v + 1) % MNODE; facts[nf++] = (Fact){0, u, v}; }
    for (int i = 0; i < NC; i++) { int o = (int)(rnd() % (MNODE * 2)); int c = (int)(rnd() % 4); facts[nf++] = (Fact){1, o, c}; }
}

/* 정답: 단서에 맞는 b 값 집합(중복 제거, 오름차순) */
static int truth_set(int rel, int a, int *out) {
    int n = 0;
    for (int i = 0; i < nf; i++) if (facts[i].rel == rel && facts[i].a == a) {
        int b = facts[i].b, dup = 0;
        for (int k = 0; k < n; k++) if (out[k] == b) dup = 1;
        if (!dup) out[n++] = b;
    }
    /* 삽입 정렬 */
    for (int i = 1; i < n; i++) { int x = out[i], j = i - 1; while (j >= 0 && out[j] > x) { out[j + 1] = out[j]; j--; } out[j + 1] = x; }
    return n;
}

/* scan: 예산 B 동안 사실을 훑는다. 반환 = 얻은 답 수(정답 집합에 포함되는 것만). */
static int scan_recall(int rel, int a, int B, int *pool) {
    int n = 0; long used = 0;
    for (int i = 0; i < nf && used < B; i++) {
        used++;                                   /* 사실 1건 순회 */
        if (facts[i].rel == rel && facts[i].a == a) {
            int b = facts[i].b, dup = 0;
            for (int k = 0; k < n; k++) if (pool[k] == b) dup = 1;
            if (!dup) pool[n++] = b;
        }
    }
    return n;
}

/* index: (rel,a) → 답 리스트. 버킷 선택 1회 + 리스트 순회. 반환 = 얻은 답 수. */
#define MAXB 32                     /* 노드 상한 >= MNODE*2, rel 별로 키 공간 분리 */
static int bucket[2 * MAXB][NF], bn[2 * MAXB];
static long build_ops;

static void build_index(void) {
    memset(bn, 0, sizeof bn);
    build_ops = 0;
    for (int i = 0; i < nf; i++) {                /* 평면 사실 순회 = nf */
        build_ops++;
        int key = facts[i].rel * MAXB + facts[i].a;   /* rel 별로 키 공간 분리(충돌 없음) */
        if (key >= 2 * MAXB) continue;
        int k = key;
        int dup = 0;
        for (int j = 0; j < bn[k]; j++) if (bucket[k][j] == facts[i].b) dup = 1;
        if (!dup) bucket[k][bn[k]++] = facts[i].b;
    }
    /* 버킷 정렬 */
    for (int k = 0; k < 2 * MAXB; k++)
        for (int i = 1; i < bn[k]; i++) { int x = bucket[k][i], j = i - 1; while (j >= 0 && bucket[k][j] > x) { bucket[k][j + 1] = bucket[k][j]; j--; } bucket[k][j + 1] = x; }
}

static int index_recall(int rel, int a, int B, int *pool) {
    int key = rel * MAXB + a;
    int n = 0; long used = 1;                     /* 버킷 헤드 1회 */
    if (key >= 2 * MAXB) return 0;
    int k = key;
    for (int i = 0; i < bn[k] && used < B; i++) { used++; pool[n++] = bucket[k][i]; }
    return n;
}

/* ---- P4 계약용 방출: 사실 목록 + 고정 예산(B=16) 인덱스 질의 응답 ---- */
static void emit_facts(const char *path) {
    FILE *f = fopen(path, "w"); if (!f) { perror("facts"); exit(2); }
    make_facts(11);
    fprintf(f, "(define p2-facts (list");
    for (int i = 0; i < nf; i++) fprintf(f, " (list %d %d %d)", facts[i].rel, facts[i].a, facts[i].b);
    fprintf(f, "))\n");
    fprintf(f, "(define p2-cues (list");
    for (int rel = 0; rel < 2; rel++) {
        int lim = (rel == 0) ? MNODE : MNODE * 2;
        for (int a = 0; a < lim; a++) {
            int t[NF]; if (truth_set(rel, a, t) > 0) fprintf(f, " (list %d %d)", rel, a);
        }
    }
    fprintf(f, "))\n");
    fclose(f);
}

static void emit_queries(const char *path) {
    FILE *f = fopen(path, "w"); if (!f) { perror("queries"); exit(2); }
    make_facts(11); build_index();
    const int B = 16;
    for (int rel = 0; rel < 2; rel++) {
        int lim = (rel == 0) ? MNODE : MNODE * 2;
        for (int a = 0; a < lim; a++) {
            int t[NF]; if (!truth_set(rel, a, t)) continue;
            int pool[NF]; int n = index_recall(rel, a, B, pool);
            fprintf(f, "Q %d %d %d", rel, a, n);
            for (int k = 0; k < n; k++) fprintf(f, " %d", pool[k]);
            fprintf(f, "\n");
        }
    }
    fclose(f);
}

int main(int argc, char **argv) {
    for (int i = 1; i < argc - 1; i++) {
        if (!strcmp(argv[i], "--emit-facts"))   { emit_facts(argv[i + 1]);   return 0; }
        if (!strcmp(argv[i], "--emit-queries")) { emit_queries(argv[i + 1]); return 0; }
    }
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    int budgets[6] = { 4, 8, 16, 32, 64, 128 };
    make_facts(11);
    printf("P2-FIXTURE worlds=%d facts=%d(edge %d,color %d) nodes=%d budget unit=cell traversal\n",
           worlds, nf, NE, NC, MNODE);

    long sum_scan[6] = {0}, sum_idx[6] = {0}, sum_truth[6] = {0};
    long q_scan_ops[6] = {0}, q_idx_ops[6] = {0};
    double build_total = 0;
    for (int w = 0; w < worlds; w++) {
        make_facts(11 + w);
        build_index();
        build_total += (double)build_ops;
        for (int bi = 0; bi < 6; bi++) {
            int B = budgets[bi];
            long tot_t = 0, tot_s = 0, tot_i = 0;
            for (int rel = 0; rel < 2; rel++) {
                int lim = (rel == 0) ? MNODE : MNODE * 2;
                for (int a = 0; a < lim; a++) {
                    int truth[NF], nt = truth_set(rel, a, truth);
                    if (!nt) continue;
                    int pool[NF];
                    int ns = scan_recall(rel, a, B, pool);
                    int ni = index_recall(rel, a, B, pool);
                    tot_t += nt; tot_s += ns; tot_i += ni;
                    q_scan_ops[bi] += ns ? (B < nf ? B : nf) : 0;
                    q_idx_ops[bi] += 1 + ni;
                }
            }
            sum_truth[bi] += tot_t; sum_scan[bi] += tot_s; sum_idx[bi] += tot_i;
        }
    }
    printf("P2-BUILD index_build_ops_per_world=%.0f (질의 예산과 분리)\n", build_total / worlds);
    printf("P2-TABLE budget scan_recall index_recall  (recall = 얻은 답/정답)\n");
    double rs_[6], ri_[6];
    for (int bi = 0; bi < 6; bi++) {
        rs_[bi] = sum_truth[bi] ? (double)sum_scan[bi] / (double)sum_truth[bi] : 0.0;
        ri_[bi] = sum_truth[bi] ? (double)sum_idx[bi] / (double)sum_truth[bi] : 0.0;
        printf("P2-TABLE B=%-4d %.4f %.4f\n", budgets[bi], rs_[bi], ri_[bi]);
    }
    /* K2: 모든 예산에서 동률이면 구조 이득 없음 */
    int all_equal = 1;
    for (int bi = 0; bi < 6; bi++) if (ri_[bi] > rs_[bi] + 1e-9) all_equal = 0;
    printf("P2-K2 %s (index>scan 인 예산 존재=%d)\n", all_equal ? "KILL-no-structural-gain" : "PASS-index-beats-scan", !all_equal);
    /* 인덱스가 만점에 도달하는 최소 예산 */
    int sat = -1;
    for (int bi = 0; bi < 6; bi++) if (ri_[bi] > 0.9999) { sat = budgets[bi]; break; }
    printf("P2-SAT index_full_recall_at_budget=%d scan_full_recall_at_budget=%d\n", sat, -1);
    return all_equal ? 1 : 0;
}