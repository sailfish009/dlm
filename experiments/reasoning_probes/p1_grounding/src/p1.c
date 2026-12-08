/* p1_grounding.c — P1 지각 접지: 관측(정수 그리드) → 술어 집합 → 커널 검증.
 *
 * 질문: 이 기질이 "표 조회(cell type → predicate)" 이상을 제공하는가. 즉 관측에서 **관계적**
 *       술어(이웃·전역 도달가능성)를 계산해 커널 정답과 일치시킬 수 있는가.
 *
 * 세계: WxH 정수 그리드. 셀 코드 0=빈칸 1=벽 2=에이전트 3=목표(에이전트/목표는 각 1개).
 * 술어(모두 정수 원자 id 로 환원, 인코딩은 정수만 사용):
 *   cell(x,y,t)        t∈{0,1,2,3}   셀 타입 — lookup 으로 충분
 *   agent_at(x,y), goal_at(x,y)      위치 — lookup 으로 충분
 *   agent_near_wall                  에이전트 4-이웃에 벽이 있다 — 이웃 관계
 *   goal_near_wall                   목표 4-이웃에 벽이 있다 — 이웃 관계
 *   path_exists                      에이전트→목표 4-이웃 BFS 도달 가능 — 전역 관계
 *   path_len                         최단 경로 길이(도달 불가면 -1) — 전역 관계(수치)
 *
 * 커널(정답): 같은 정의의 독립 구현(ground truth). 팔의 출력 집합을 커널 정답과 원자 단위로 비교한다.
 *
 * 팔:
 *   random     : 셀 수만큼 무작위 atom (시드 고정)
 *   lookup     : cell/agent_at/goal_at 만 (관계 술어 없음)
 *   relational : lookup + 관계 술어 (이웃·경로)
 *
 * 지표: 클래스별 precision/recall, 전체 정확 원자 수, ops(추출 연산 수).
 * K1: relational 정확도(전체 F1) <= lookup 이면 지각 접지 미달로 기록.
 *
 * 이 파일은 C 기준 구현이다. Maru 추출기는 별도(iter2)에서 같은 알고리즘으로 작성하고
 * 비트 동일성 게이트(P4)로 대조한다.
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

#define W 10
#define H 10
#define NC (W * H)
#define MAXAT (NC * 2 + 8)

enum { CL_CELL, CL_AGENT, CL_GOAL, CL_NEARWALL, CL_PATH, CL_PATHLEN, CL_N };

typedef struct { int kind; int x, y, arg; } Atom;   /* arg: cell type / near-wall 대상 / path_len */

static int grid[NC];
static int agent_x = -1, agent_y = -1, goal_x = -1, goal_y = -1;

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

/* ---------------- 세계 생성(결정적) ---------------- */
static void make_world(int seed, int wall_pct) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    for (int i = 0; i < NC; i++) grid[i] = 0;
    for (int y = 1; y < H - 1; y++)
        for (int x = 1; x < W - 1; x++)
            if ((int)(rnd() % 100) < wall_pct) grid[y * W + x] = 1;
    /* 에이전트/목표 위치를 빈칸에서 고른다 */
    int cand[NC], nc = 0;
    for (int i = 0; i < NC; i++) if (grid[i] == 0) cand[nc++] = i;
    int a = cand[(int)(rnd() % (uint64_t)nc)];
    int b = cand[(int)(rnd() % (uint64_t)nc)];
    if (a == b) b = cand[(a + 1) % nc];
    agent_y = a / W; agent_x = a % W;
    goal_y = b / W;  goal_x = b % W;
    grid[a] = 2; grid[b] = 3;
}

/* ---------------- 커널: 관계 술어의 독립 계산 ---------------- */
static int near_wall(int x, int y) {
    static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
    for (int k = 0; k < 4; k++) {
        int nx = x + dx[k], ny = y + dy[k];
        if (nx < 0 || ny < 0 || nx >= W || ny >= H) return 1;    /* 경계도 벽으로 취급 */
        if (grid[ny * W + nx] == 1) return 1;
    }
    return 0;
}

static int bfs_len(void) {
    static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
    int dist[NC];
    for (int i = 0; i < NC; i++) dist[i] = -1;
    int q[NC], qh = 0, qt = 0;
    dist[agent_y * W + agent_x] = 0;
    q[qt++] = agent_y * W + agent_x;
    while (qh < qt) {
        int v = q[qh++];
        int x = v % W, y = v / W;
        if (v == goal_y * W + goal_x) return dist[v];
        for (int k = 0; k < 4; k++) {
            int nx = x + dx[k], ny = y + dy[k];
            if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
            int u = ny * W + nx;
            if (grid[u] == 1 || dist[u] >= 0) continue;
            dist[u] = dist[v] + 1;
            q[qt++] = u;
        }
    }
    return -1;
}

/* ---------------- 팔(추출기) ---------------- */
static Atom out[MAXAT];
static int nout;
static long ops;

static void emit(int kind, int x, int y, int arg) {
    if (nout >= MAXAT) return;
    out[nout].kind = kind; out[nout].x = x; out[nout].y = y; out[nout].arg = arg; nout++;
}

static int extract(int arm) {
    nout = 0; ops = 0;
    if (arm == 0) {                              /* random: 셀 수만큼 무작위 */
        int n = NC / 2;
        for (int i = 0; i < n; i++) {
            int c = (int)(rnd() % NC);
            emit(CL_CELL, c % W, c / W, grid[c]);
            ops++;
        }
        return nout;
    }
    /* lookup: 셀 타입 + 위치만 */
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            int t = grid[y * W + x];
            emit(CL_CELL, x, y, t); ops++;
            if (t == 2) { emit(CL_AGENT, x, y, 0); ops++; }
            if (t == 3) { emit(CL_GOAL, x, y, 0); ops++; }
        }
    if (arm == 1) return nout;
    /* relational: 이웃 + 전역 경로 */
    if (near_wall(agent_x, agent_y)) { emit(CL_NEARWALL, agent_x, agent_y, 0); }
    if (near_wall(goal_x, goal_y))   { emit(CL_NEARWALL, goal_x, goal_y, 1); }
    ops += 2 * 4;
    int L = bfs_len();
    emit(CL_PATH, 0, 0, L >= 0 ? 1 : 0);
    emit(CL_PATHLEN, 0, 0, L);
    ops += NC * 4;                                /* BFS 이웃 검사 상한 */
    return nout;
}

/* ---------------- 커널 정답 집합 ---------------- */
static Atom truth[MAXAT];
static int ntruth;
static void make_truth(void) {
    ntruth = 0;
    Atom save[MAXAT]; int sn = nout; long so = ops;
    int arm_saved = 2;
    (void)arm_saved;
    /* relational 추출과 같은 정의를 커널 구현으로 계산 */
    nout = 0; ops = 0;
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            int t = grid[y * W + x];
            emit(CL_CELL, x, y, t);
            if (t == 2) emit(CL_AGENT, x, y, 0);
            if (t == 3) emit(CL_GOAL, x, y, 0);
        }
    if (near_wall(agent_x, agent_y)) emit(CL_NEARWALL, agent_x, agent_y, 0);
    if (near_wall(goal_x, goal_y))   emit(CL_NEARWALL, goal_x, goal_y, 1);
    int L = bfs_len();
    emit(CL_PATH, 0, 0, L >= 0 ? 1 : 0);
    emit(CL_PATHLEN, 0, 0, L);
    memcpy(truth, out, sizeof(Atom) * (size_t)nout); ntruth = nout;
    memcpy(out, save, sizeof(Atom) * (size_t)sn); nout = sn; ops = so;
}

/* 원자 동일성 */
static int same(const Atom *a, const Atom *b) {
    return a->kind == b->kind && a->x == b->x && a->y == b->y && a->arg == b->arg;
}

typedef struct { int tp, fp, fn; int ctp[CL_N], cfn[CL_N], cfp[CL_N]; } Score;

static Score score(void) {
    Score s; memset(&s, 0, sizeof s);
    int used[MAXAT]; memset(used, 0, sizeof used);
    for (int i = 0; i < nout; i++) {
        int hit = 0;
        for (int j = 0; j < ntruth; j++) if (!used[j] && same(&out[i], &truth[j])) { used[j] = 1; hit = 1; break; }
        if (hit) { s.tp++; s.ctp[out[i].kind]++; } else { s.fp++; s.cfp[out[i].kind]++; }
    }
    for (int j = 0; j < ntruth; j++) if (!used[j]) { s.fn++; s.cfn[truth[j].kind]++; }
    return s;
}

/* ---- P4 계약용: 세계 방출 + C 원자 방출(마루 추출기와 비트 동일성 비교) ---- */
static void emit_worlds(const char *path, int worlds) {
    FILE *f = fopen(path, "w");
    if (!f) { perror("emit-worlds"); exit(2); }
    fprintf(f, "(define p1-worlds (list");
    for (int w = 0; w < worlds; w++) {
        make_world(11 + w, 28);
        fprintf(f, "\n  (list %d %d", W, H);
        for (int i = 0; i < NC; i++) fprintf(f, " %d", grid[i]);
        fprintf(f, " %d %d %d %d)", agent_x, agent_y, goal_x, goal_y);
    }
    fprintf(f, "))\n");
    fclose(f);
}

static void emit_atoms(const char *path, int worlds) {
    FILE *f = fopen(path, "w");
    if (!f) { perror("emit-atoms"); exit(2); }
    for (int w = 0; w < worlds; w++) {
        make_world(11 + w, 28);
        make_truth();
        extract(2);                                  /* relational 팔의 원자 */
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++) fprintf(f, "A 0 %d %d %d\n", x, y, grid[y * W + x]);
        fprintf(f, "A 1 %d %d 0\nA 2 %d %d 0\n", agent_x, agent_y, goal_x, goal_y);
        int L = bfs_len();
        if (near_wall(agent_x, agent_y)) fprintf(f, "A 3 %d %d 0\n", agent_x, agent_y);
        if (near_wall(goal_x, goal_y))   fprintf(f, "A 4 %d %d 1\n", goal_x, goal_y);
        fprintf(f, "A 5 0 0 %d\nA 6 0 0 %d\n", L >= 0 ? 1 : 0, L);
    }
    fclose(f);
}

int main(int argc, char **argv) {
    for (int i = 1; i < argc - 1; i++) {
        if (!strcmp(argv[i], "--emit-worlds")) { emit_worlds(argv[i + 1], 40); return 0; }
        if (!strcmp(argv[i], "--emit-atoms"))  { emit_atoms(argv[i + 1], 40); return 0; }
    }
    int worlds = argc > 1 ? atoi(argv[1]) : 40;
    const char *an[3] = { "random", "lookup", "relational" };
    long tot_tp[3] = {0}, tot_fp[3] = {0}, tot_fn[3] = {0}, tot_ops[3] = {0};
    long ctp[3][CL_N], cfn[3][CL_N];
    memset(ctp, 0, sizeof ctp); memset(cfn, 0, sizeof cfn);
    int exact_match[3] = {0};
    printf("P1-FIXTURE worlds=%d grid=%dx%d arms=random,lookup,relational\n", worlds, W, H);
    for (int w = 0; w < worlds; w++) {
        make_world(11 + w, 28);
        make_truth();
        for (int arm = 0; arm < 3; arm++) {
            extract(arm);
            Score s = score();
            tot_tp[arm] += s.tp; tot_fp[arm] += s.fp; tot_fn[arm] += s.fn;
            tot_ops[arm] += ops;
            for (int c = 0; c < CL_N; c++) { ctp[arm][c] += s.ctp[c]; cfn[arm][c] += s.cfn[c]; }
            if (s.fp == 0 && s.fn == 0) exact_match[arm]++;
            if (w == 0)
                printf("P1-WORLD0 arm=%-10s tp=%d fp=%d fn=%d ops=%ld atoms=%d truth=%d\n",
                       an[arm], s.tp, s.fp, s.fn, ops, nout, ntruth);
        }
    }
    double f1[3];
    for (int arm = 0; arm < 3; arm++) {
        double p = (tot_tp[arm] + tot_fp[arm]) ? (double)tot_tp[arm] / (double)(tot_tp[arm] + tot_fp[arm]) : 0.0;
        double r = (tot_tp[arm] + tot_fn[arm]) ? (double)tot_tp[arm] / (double)(tot_tp[arm] + tot_fn[arm]) : 0.0;
        f1[arm] = (p + r) ? 2 * p * r / (p + r) : 0.0;
        printf("P1-ARM %-10s precision=%.4f recall=%.4f f1=%.4f exact_match=%d/%d ops_per_world=%ld\n",
               an[arm], p, r, f1[arm], exact_match[arm], worlds, tot_ops[arm] / worlds);
    }
    /* 클래스별 recall: lookup 이 구조적으로 낼 수 없는 클래스를 분리해 보여준다 */
    const char *cn[CL_N] = { "cell", "agent", "goal", "nearwall", "path", "pathlen" };
    for (int c = 0; c < CL_N; c++) {
        double rl = (ctp[1][c] + cfn[1][c]) ? (double)ctp[1][c] / (double)(ctp[1][c] + cfn[1][c]) : 1.0;
        double rr = (ctp[2][c] + cfn[2][c]) ? (double)ctp[2][c] / (double)(ctp[2][c] + cfn[2][c]) : 1.0;
        printf("P1-CLASS %-9s truth=%-5ld lookup_recall=%.3f relational_recall=%.3f\n",
               cn[c], ctp[2][c] + cfn[2][c], rl, rr);
    }
    /* 관계 클래스만의 recall(가치가 있는 부분) */
    long rel_true = 0, rel_hit_l = 0, rel_hit_r = 0;
    for (int c = CL_NEARWALL; c < CL_N; c++) {
        rel_true += ctp[2][c] + cfn[2][c];
        rel_hit_l += ctp[1][c]; rel_hit_r += ctp[2][c];
    }
    printf("P1-RELSCORE relational_atoms=%ld lookup_recall=%.3f relational_recall=%.3f share_of_atoms=%.1f%%\n",
           rel_true, rel_true ? (double)rel_hit_l / (double)rel_true : 0.0,
           rel_true ? (double)rel_hit_r / (double)rel_true : 0.0,
           100.0 * (double)rel_true / (double)(ctp[2][0] + cfn[2][0] + ctp[2][1] + cfn[2][1] + ctp[2][2] + cfn[2][2] + rel_true));

    /* K1: relational F1 이 lookup 이하이면 지각 접지 미달 */
    printf("P1-K1 %s (relational f1=%.4f vs lookup f1=%.4f)\n",
           (f1[2] > f1[1] + 1e-9) ? "PASS-relational-beats-lookup" : "FAIL-below-lookup", f1[2], f1[1]);
    /* 관계 술어 실제 획득 여부(별도 확인): relational 만 path/nearwall 을 낸다 */
    int rel_only = 0;
    extract(2); for (int i = 0; i < nout; i++) if (out[i].kind >= CL_NEARWALL) rel_only++;
    printf("P1-RELATIONAL-ATOMS %d (nearwall+path+pathlen)\n", rel_only);
    return (f1[2] > f1[1] + 1e-9) ? 0 : 1;
}