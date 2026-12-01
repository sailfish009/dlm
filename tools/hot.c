/* hot.c — REL-SCALE 후보 평가 핫패스: (pred,first-arg) 인덱스 조인.
 * 입력(텍스트): NF NOBS NCAND
 *   facts: pred a b
 *   obs  : a b label
 *   cands: q r exc
 * 출력: best_q best_r best_exc best_err zero_err_count elapsed_ms
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define MAXP 32
#define MAXN 128

typedef struct Node { int b; struct Node *next; } Node;
static Node *buckets[MAXP][MAXN];
static Node *pool; static size_t pool_i, pool_cap;

static Node *mk(int b) {
    if (pool_i == pool_cap) { pool_cap = pool_cap ? pool_cap * 2 : 4096; pool = realloc(pool, pool_cap * sizeof(Node)); }
    pool[pool_i].b = b; pool[pool_i].next = NULL; return &pool[pool_i++];
}

static int obs_a[4096], obs_b[4096], obs_lab[4096];

static int holds(int q, int r, int a, int b) {
    for (Node *n = buckets[q][a]; n; n = n->next)
        for (Node *m = buckets[r][n->b]; m; m = m->next)
            if (m->b == b) return 1;
    return 0;
}

int main(void) {
    int NF, NO, NC;
    if (scanf("%d %d %d", &NF, &NO, &NC) != 3) return 2;
    for (int i = 0; i < NF; i++) {
        int p, a, b; scanf("%d %d %d", &p, &a, &b);
        Node *n = mk(b); n->next = buckets[p][a]; buckets[p][a] = n;
    }
    for (int i = 0; i < NO; i++) scanf("%d %d %d", &obs_a[i], &obs_b[i], &obs_lab[i]);
    struct timespec t0, t1; clock_gettime(CLOCK_MONOTONIC, &t0);
    int bq = -1, br = -1, bx = -1, be = 1 << 30, zeros = 0;
    for (int c = 0; c < NC; c++) {
        int q, r, exc; scanf("%d %d %d", &q, &r, &exc);
        int err = 0;
        for (int i = 0; i < NO; i++) {
            int got = holds(q, r, obs_a[i], obs_b[i]) ? 1 : 0;
            if (got != obs_lab[i]) err++;
        }
        if (err == 0) zeros++;
        if (err < be) { be = err; bq = q; br = r; bx = exc; }
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1e3 + (t1.tv_nsec - t0.tv_nsec) / 1e6;
    printf("%d %d %d %d %d %.3f\n", bq, br, bx, be, zeros, ms);
    return 0;
}
