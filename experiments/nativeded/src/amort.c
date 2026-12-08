/* S1 상각 연역 (Maru/LLVM IR, torch 없음): N=20 그래프, 고유 300질의(전단사 사상).
 * C는 BFS(reach_bfs)와 독립 불리언 이중화(mat_close)를 상호 검증하고 --verify 로 픽스처를 재검한다.
 * Maru는 이중화 표 팔(table_builds 실측)과 순수 커널 BFS 팔(baseline_bfs 실측)을 둘 다 실행한다. */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#define N 20
#define LMAX 6
#define Q 300
static uint64_t adj[N];
static int blocked[N];

static void build(void) {
    memset(adj, 0, sizeof adj);
    memset(blocked, 0, sizeof blocked);
    for (int i = 0; i + 1 < N; i++) adj[i] |= 1ULL << (i + 1);
    adj[0] |= 1ULL << 3;
    adj[2] |= 1ULL << 7;
    adj[7] |= 1ULL << 9;
    adj[12] |= 1ULL << 16;
    adj[15] |= 1ULL << 19;
    blocked[5] = 1; blocked[11] = 1; blocked[17] = 1;
}

static uint64_t reach_bfs(int a, int L) {
    uint64_t seen = 1ULL << a, fr = seen;
    for (int h = 0; h < L && fr; h++) {
        uint64_t nxt = 0;
        for (int v = 0; v < N; v++) {
            if ((fr >> v) & 1ULL) {
                if (blocked[v]) continue;
                nxt |= adj[v];
            }
        }
        nxt &= ~seen;
        seen |= nxt;
        fr = nxt;
    }
    return seen;
}

static void compose_tab(const uint64_t A[N], const uint64_t B[N], uint64_t out[N]) {
    for (int v = 0; v < N; v++) {
        if (blocked[v]) { out[v] = 1ULL << v; continue; }
        uint64_t acc = 0, m = A[v];
        for (int u = 0; u < N; u++) {
            if ((m >> u) & 1ULL) {
                if (blocked[u]) acc |= 1ULL << u;
                else acc |= B[u];
            }
        }
        out[v] = acc;
    }
}

static void mat_close(uint64_t T6[N], int *builds_out) {
    uint64_t T1[N], T2[N], T4[N];
    for (int v = 0; v < N; v++) {
        if (blocked[v]) T1[v] = 1ULL << v;
        else T1[v] = (1ULL << v) | adj[v];
    }
    compose_tab(T1, T1, T2);
    compose_tab(T2, T2, T4);
    compose_tab(T2, T4, T6);
    *builds_out = 3;
}

static int verify_fixture(const char *path) {
    FILE *f = fopen(path, "r");
    if (!f) { printf("AMORT-C-VERIFY-FAIL open\n"); return 1; }
    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    fseek(f, 0, SEEK_SET);
    char *buf = (char *)malloc((size_t)sz + 1);
    if (!buf) { fclose(f); return 1; }
    size_t nr = fread(buf, 1, (size_t)sz, f);
    buf[nr] = '\0';
    fclose(f);

    const char *p = strstr(buf, "(define am-qs");
    if (!p) { free(buf); printf("AMORT-C-VERIFY-FAIL no-am-qs\n"); return 1; }
    p = strstr(p, "(list");
    if (!p) { free(buf); printf("AMORT-C-VERIFY-FAIL bad-list\n"); return 1; }
    p += 5;

    int seen[N][N];
    memset(seen, 0, sizeof seen);
    int nq = 0, agree = 0, uniq = 0, pos = 0, neg = 0;
    while (1) {
        const char *q = strstr(p, "(list");
        if (!q) break;
        int a = -1, b = -1, ans = -1;
        if (sscanf(q + 5, "%d %d %d", &a, &b, &ans) != 3) break;
        if (a < 0 || a >= N || b < 0 || b >= N || (ans != 0 && ans != 1)) {
            free(buf);
            printf("AMORT-C-VERIFY-FAIL bad-row\n");
            return 1;
        }
        if (!seen[a][b]) { seen[a][b] = 1; uniq++; }
        uint64_t R = reach_bfs(a, LMAX);
        int want = (int)((R >> b) & 1ULL);
        if (want == ans) agree++;
        if (want) pos++; else neg++;
        nq++;
        p = q + 5;
    }
    free(buf);
    int pass = (nq == Q && agree == nq && uniq >= 250 && pos > 0 && neg > 0);
    printf("AMORT-C-VERIFY q=%d unique=%d agree=%d/%d pos=%d neg=%d\n",
           nq, uniq, agree, nq, pos, neg);
    printf("%s\n", pass ? "AMORT-C-VERIFY-PASS" : "AMORT-C-VERIFY-FAIL");
    return pass ? 0 : 1;
}

int main(int argc, char **argv) {
    build();
    if (argc >= 3 && strcmp(argv[1], "--verify") == 0) {
        return verify_fixture(argv[2]);
    }
    if (argc >= 3 && strcmp(argv[1], "--emit") == 0) {
        FILE *f = fopen(argv[2], "w");
        if (!f) return 1;
        fprintf(f, ";; 자동 생성: amort.c --emit\n(define am-n %d)\n(define am-L %d)\n", N, LMAX);
        fprintf(f, "(define am-edges (list");
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++)
                if ((adj[i] >> j) & 1ULL) fprintf(f, " (list %d %d)", i, j);
        fprintf(f, "))\n(define am-blocked (list");
        for (int i = 0; i < N; i++) if (blocked[i]) fprintf(f, " %d", i);
        fprintf(f, "))\n(define am-qs (list");
        int seen[N][N]; memset(seen, 0, sizeof seen);
        int uniq = 0;
        for (int k = 0; k < Q; k++) {
            int idx = (k * 131 + 17) % (N * N);
            int a = idx / N, b = idx % N;
            if (!seen[a][b]) { seen[a][b] = 1; uniq++; }
            uint64_t R = reach_bfs(a, LMAX);
            fprintf(f, " (list %d %d %d)", a, b, (int)((R >> b) & 1ULL));
        }
        fprintf(f, "))\n");
        fclose(f);
        printf("AMORT-EMIT q=%d unique=%d\n", Q, uniq);
        return 0;
    }
    uint64_t T6[N];
    int builds = 0;
    mat_close(T6, &builds);
    int seen[N][N]; memset(seen, 0, sizeof seen);
    int agree = 0, uniq = 0, pos = 0, neg = 0, bfs_calls = 0;
    for (int k = 0; k < Q; k++) {
        int idx = (k * 131 + 17) % (N * N);
        int a = idx / N, b = idx % N;
        if (!seen[a][b]) { seen[a][b] = 1; uniq++; }
        uint64_t R = reach_bfs(a, LMAX);
        bfs_calls++;
        int rb = (int)((R >> b) & 1ULL);
        int rt = (int)((T6[a] >> b) & 1ULL);
        if (rb == rt) agree++;
        if (rb) pos++; else neg++;
    }
    int pass = (agree == Q && uniq >= 250 && builds == 3 && bfs_calls == Q && pos > 0 && neg > 0);
    printf("AMORT-C labels=measured q=%d unique=%d table_builds=%d kernel_bfs=%d agree=%d/%d pos=%d neg=%d\n",
           Q, uniq, builds, bfs_calls, agree, Q, pos, neg);
    printf("%s\n", pass ? "AMORT-C-PASS" : "AMORT-C-FAIL");
    return pass ? 0 : 1;
}
