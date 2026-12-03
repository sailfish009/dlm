/* nativeded: Maru/LLVM 기반 연역 커널 (Python/torch 없음).
 * 비트셋 DAG 폐포 + 차단 집합 + 경로 증명서. --emit-maru 로 Maru 픽스처 출력.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 16
typedef struct { uint64_t adj; } Node;   /* n<=64 비트셋 */

static Node g[N];
static int blocked[N];
static int nblocked = 0;

static void add_edge(int i, int j) { g[i].adj |= (1ULL << j); }
static int has_edge(int i, int j) { return (g[i].adj >> j) & 1ULL; }
static int is_blocked(int v) { return blocked[v]; }

/* ≤L 도달 폐포 (차단 노드는 통과 불가, 도달은 허용) */
static uint64_t reach_from(int s, int L) {
    uint64_t seen = 1ULL << s, fr = seen;
    for (int h = 0; h < L && fr; h++) {
        uint64_t nxt = 0;
        for (int v = 0; v < N; v++)
            if ((fr >> v) & 1ULL) {
                if (is_blocked(v)) continue;
                nxt |= g[v].adj;
            }
        nxt &= ~seen; seen |= nxt; fr = nxt;
    }
    return seen;
}

/* BFS 경로 증명서 */
static int make_cert(int a, int b, int L, int *path, int *plen) {
    int prev[N]; for (int i = 0; i < N; i++) prev[i] = -2;
    prev[a] = -1;
    int fr[N], nf = 1; fr[0] = a;
    for (int h = 0; h < L && nf; h++) {
        int nfn = 0, next[N];
        for (int k = 0; k < nf; k++) {
            int v = fr[k];
            if (is_blocked(v)) continue;
            for (int w = 0; w < N; w++)
                if (has_edge(v, w) && prev[w] == -2) { prev[w] = v; next[nfn++] = w; }
        }
        for (int k = 0; k < nfn; k++) fr[k] = next[k];
        nf = nfn;
    }
    if (prev[b] == -2) return 0;
    int tmp[N], t = 0, cur = b;
    while (cur != -1) { tmp[t++] = cur; cur = prev[cur]; }
    for (int i = 0; i < t; i++) path[i] = tmp[t - 1 - i];
    *plen = t;
    return 1;
}

static int check_cert(int a, int b, int L, const int *path, int plen) {
    if (plen < 1 || path[0] != a || path[plen - 1] != b || plen - 1 > L) return 0;
    for (int i = 0; i + 1 < plen; i++) {
        int u = path[i], v = path[i + 1];
        if (!has_edge(u, v)) return 0;
        if (is_blocked(v) && v != b) return 0;
    }
    return 1;
}

static void build_fixture(void) {
    for (int i = 0; i + 1 < N; i++) add_edge(i, i + 1);      /* 사슬 */
    add_edge(0, 3); add_edge(2, 7); add_edge(7, 9);          /* 지름길 */
    blocked[5] = 1; blocked[11] = 1; nblocked = 2;
}

static void emit_maru(const char *path) {
    FILE *f = fopen(path, "w");
    fprintf(f, ";; 자동 생성 (ded.c --emit-maru). 수정 금지.\n");
    fprintf(f, "(define ded-n %d)\n", N);
    fprintf(f, "(define ded-edges (list");
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++)
            if (has_edge(i, j)) fprintf(f, " (list %d %d)", i, j);
    fprintf(f, "))\n");
    fprintf(f, "(define ded-blocked (list");
    for (int i = 0; i < N; i++) if (is_blocked(i)) fprintf(f, " %d", i);
    fprintf(f, "))\n");
    /* 대표 질의 3개: (a,b,L,answer,cert) */
    int qs[3][3] = {{0, 3, 2}, {0, 15, 20}, {4, 8, 20}};
    for (int k = 0; k < 3; k++) {
        int a = qs[k][0], b = qs[k][1], L = qs[k][2];
        uint64_t R = reach_from(a, L);
        int ans = (R >> b) & 1ULL;
        int path[64], plen = 0, have = ans ? make_cert(a, b, L, path, &plen) : 0;
        fprintf(f, "(define q%d (list %d %d %d %d (list", k, a, b, L, ans);
        if (have) for (int i = 0; i < plen; i++) fprintf(f, " %d", path[i]);
        fprintf(f, ")))\n");
    }
    fclose(f);
    printf("NATIVEDED-EMIT path=%s n=%d edges=%d blocked=%d\n", path, N, 0, nblocked);
}

int main(int argc, char **argv) {
    build_fixture();
    if (argc >= 3 && strcmp(argv[1], "--emit-maru") == 0) { emit_maru(argv[2]); return 0; }
    int ok = 0, certs = 0;
    int qs[3][3] = {{0, 3, 2}, {0, 15, 20}, {4, 8, 20}};
    for (int k = 0; k < 3; k++) {
        int a = qs[k][0], b = qs[k][1], L = qs[k][2];
        uint64_t R = reach_from(a, L);
        int ans = (R >> b) & 1ULL;
        int path[64], plen = 0;
        int have = ans ? make_cert(a, b, L, path, &plen) : 0;
        if (ans) certs++;
        ok += (have == ans) && (!have || check_cert(a, b, L, path, plen));
    }
    printf("NATIVEDED-C q=3 ok=%d certs=%d\n", ok, certs);
    printf("%s\n", ok == 3 ? "NATIVEDED-C-PASS" : "NATIVEDED-C-FAIL");
    return ok == 3 ? 0 : 1;
}
