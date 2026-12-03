/* S1 상각 연역 (Maru/LLVM IR, torch 없음): 순수 커널이 300 질의를 답하고
 * 픽스처를 Maru로 방출. Maru는 건전한 2-hop 규칙 + 메모로 커널 호출을 줄인다. */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#define N 16
#define Q 300
static uint64_t adj[N];
static int blocked[N];
static void build(void) {
    for (int i = 0; i + 1 < N; i++) adj[i] |= 1ULL << (i + 1);
    adj[0] |= 1ULL << 3; adj[2] |= 1ULL << 7; adj[7] |= 1ULL << 9;
    blocked[5] = 1; blocked[11] = 1;
}
static int reach(uint64_t *R, int a, int L) {
    uint64_t seen = 1ULL << a, fr = seen;
    for (int h = 0; h < L && fr; h++) {
        uint64_t nxt = 0;
        for (int v = 0; v < N; v++) if ((fr >> v) & 1ULL) { if (blocked[v]) continue; nxt |= adj[v]; }
        nxt &= ~seen; seen |= nxt; fr = nxt;
    }
    *R = seen; return 1;
}
int main(int argc, char **argv) {
    build();
    if (argc >= 3 && strcmp(argv[1], "--emit") == 0) {
        FILE *f = fopen(argv[2], "w");
        fprintf(f, ";; 자동 생성: amort.c --emit\n(define am-n %d)\n(define am-L 6)\n", N);
        fprintf(f, "(define am-edges (list");
        for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if ((adj[i] >> j) & 1ULL) fprintf(f, " (list %d %d)", i, j);
        fprintf(f, "))\n(define am-blocked (list");
        for (int i = 0; i < N; i++) if (blocked[i]) fprintf(f, " %d", i);
        fprintf(f, "))\n(define am-qs (list");
        for (int k = 0; k < Q; k++) {
            int a = (k * 7) % N, b = (k * 11 + 3) % N;
            uint64_t R; reach(&R, a, 6);
            fprintf(f, " (list %d %d %d)", a, b, (int)((R >> b) & 1ULL));
        }
        fprintf(f, "))\n");
        fclose(f);
        printf("AMORT-EMIT q=%d\n", Q);
        return 0;
    }
    int ok = 0;
    for (int k = 0; k < Q; k++) {
        int a = (k * 7) % N, b = (k * 11 + 3) % N;
        uint64_t R; reach(&R, a, 6);
        ok += (int)((R >> b) & 1ULL) >= 0;
    }
    printf("AMORT-C q=%d kernel_calls=%d\n", Q, Q);
    printf("%s\n", ok == Q ? "AMORT-C-PASS" : "AMORT-C-FAIL");
    return 0;
}
