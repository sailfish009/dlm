/* cs.c — 0424: 최종 문장 support 가 **커널 closure**(615)에 있는지 검사 (B축, 비항진).
 *
 * 0423 의 결함: atom 집합을 support 합집합으로 만들어 "support ⊆ atoms" 가 구성상 참이었다.
 * 0424 는 support 합집합(69)과 다른 **closure 615개**를 입력으로 받고,
 * closure 에 없는 토큰을 가진 sham 문장 1개를 함께 넣어 게이트가 탐지력을 갖는지 확인한다.
 *
 * 입력: fixture.txt — `C <closure atom>` / `S <level> <n> <tok...>` / `X <sham tok>`
 * 출력: real 결손, sham 결손, 비항진 증거(closure > support union), Maru 용 상태.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXA 2048
#define MAXS 128
#define MAXT 32
#define TL 96

static char atoms[MAXA][TL];
static int na;
static int slevel[MAXS], sn[MAXS];
static char stok[MAXS][MAXT][TL];
static int ns;
static char sham[MAXT][TL];
static int nsham;

static int has(const char *t) {
    for (int i = 0; i < na; i++) if (strcmp(atoms[i], t) == 0) return 1;
    return 0;
}

int main(int argc, char **argv) {
    const char *fix = argc > 1 ? argv[1] : "fixture.txt";
    const char *emit = argc > 2 ? argv[2] : NULL;
    FILE *f = fopen(fix, "r");
    if (!f) { printf("CS-FAIL fixture %s\n", fix); return 1; }
    char line[4096];
    static char union_tok[MAXA][TL]; int nu = 0;
    while (fgets(line, sizeof line, f)) {
        if (line[0] == '#' || line[0] == '\n') continue;
        if (line[0] == 'C') {
            char t[TL];
            if (sscanf(line + 1, "%95s", t) == 1) {
                if (!has(t) && na < MAXA) snprintf(atoms[na++], TL, "%s", t);
            }
        } else if (line[0] == 'S') {
            int lvl = 0, n = 0, off = 0;
            if (sscanf(line + 1, "%d %d%n", &lvl, &n, &off) < 2) continue;
            char *p = line + 1 + off;
            if (ns >= MAXS || n > MAXT) { printf("CS-FAIL sentence overflow\n"); return 1; }
            slevel[ns] = lvl; sn[ns] = n;
            for (int k = 0; k < n; k++) {
                char t[TL]; int used = 0;
                if (sscanf(p, "%95s%n", t, &used) != 1) break;
                p += used;
                snprintf(stok[ns][k], TL, "%s", t);
                int dup = 0;
                for (int u = 0; u < nu; u++) if (strcmp(union_tok[u], t) == 0) dup = 1;
                if (!dup && nu < MAXA) snprintf(union_tok[nu++], TL, "%s", t);
            }
            ns++;
        } else if (line[0] == 'X') {
            char t[TL];
            if (sscanf(line + 1, "%95s", t) == 1 && nsham < MAXT) snprintf(sham[nsham++], TL, "%s", t);
        }
    }
    fclose(f);

    long real_missing = 0, real_total = 0, sham_missing = 0;
    static int lvl_missing[16], lvl_total[16];
    for (int i = 0; i < ns; i++) {
        for (int k = 0; k < sn[i]; k++) {
            real_total++; lvl_total[slevel[i]]++;
            if (!has(stok[i][k])) { real_missing++; lvl_missing[slevel[i]]++; }
        }
    }
    for (int i = 0; i < nsham; i++) if (!has(sham[i])) sham_missing++;

    printf("CS-FIXTURE closure=%d sentences=%d support_tokens=%d support_union=%d sham=%d\n",
           na, ns, (int)real_total, nu, nsham);
    for (int l = 1; l <= 9; l++)
        if (lvl_total[l]) printf("CS-COVER level=%d support=%d missing=%d\n", l, lvl_total[l], lvl_missing[l]);
    printf("CS-SUPPORT-%s real_missing=%ld real_total=%ld\n", real_missing == 0 ? "PASS" : "FAIL", real_missing, real_total);
    printf("CS-SHAM-%s sham_missing=%ld (탐지되어야 한다)\n", sham_missing >= 1 ? "PASS" : "FAIL", sham_missing);
    printf("CS-VACUITY closure=%d support_union=%d closure_larger=%d detection=%d\n",
           na, nu, na > nu, sham_missing >= 1);

    if (emit) {
        FILE *g = fopen(emit, "w");
        if (!g) { printf("CS-EMIT-FAIL\n"); return 1; }
        fprintf(g, ";; closure support 상태\n(define cs-atoms (list");
        for (int i = 0; i < na; i++) fprintf(g, " \"%s\"", atoms[i]);
        fprintf(g, "))\n(define cs-supports (list");
        for (int i = 0; i < ns; i++) {
            fprintf(g, " (list");
            for (int k = 0; k < sn[i]; k++) fprintf(g, " \"%s\"", stok[i][k]);
            fprintf(g, ")");
        }
        fprintf(g, "))\n(define cs-sham (list");
        for (int i = 0; i < nsham; i++) fprintf(g, " \"%s\"", sham[i]);
        fprintf(g, "))\n(define cs-expect (list %ld %ld))\n", real_missing, sham_missing);
        fclose(g);
        printf("CS-EMIT real_missing=%ld sham_missing=%ld -> %s\n", real_missing, sham_missing, emit);
    }
    return 0;
}