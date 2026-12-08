/* rs.c — 0423: 최종 문장의 커널 원자 지지(support) 검사 (B축).
 *
 * 입력: 읽기 트리(dlm_v0.0062)가 낸 42문장의 support 원자 목록(fixture.txt).
 * 하는 일: 각 문장의 support 원자가 전부 원자 집합에 있는지 검사하고 레벨별로 센다.
 * 방출: Maru 가 **리스트 membership 만으로** 같은 검사를 다시 하도록 상태를 내보낸다.
 * 변이 2종(run.sh): 원자 1개 제거, 기대값 변조.
 *
 * 문자열만 사용한다(부동소수 없음). 원자는 영숫자/._- 로 정규화되어 있다.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXA 512
#define MAXS 128
#define MAXT 32
#define TL 80

static char atoms[MAXA][TL];
static int na;
static int slevel[MAXS];
static int sn[MAXS];
static char stok[MAXS][MAXT][TL];
static int ns;

static int atom_idx(const char *t) {
    for (int i = 0; i < na; i++) if (strcmp(atoms[i], t) == 0) return i;
    return -1;
}

static void add_atom(const char *t) {
    if (atom_idx(t) >= 0) return;
    if (na >= MAXA) { printf("RS-FAIL atom overflow\n"); exit(1); }
    snprintf(atoms[na], TL, "%s", t);
    na++;
}

int main(int argc, char **argv) {
    const char *fix = argc > 1 ? argv[1] : "fixture.txt";
    const char *emit = argc > 2 ? argv[2] : NULL;
    FILE *f = fopen(fix, "r");
    if (!f) { printf("RS-FAIL fixture %s\n", fix); return 1; }
    char line[2048];
    while (fgets(line, sizeof line, f)) {
        if (line[0] == '#' || line[0] == '\n') continue;
        if (line[0] == 'A') {
            char t[TL];
            if (sscanf(line + 1, "%79s", t) == 1) add_atom(t);
        } else if (line[0] == 'S') {
            char *p = line + 1;
            int lvl = 0, n = 0, off = 0;
            if (sscanf(p, "%d %d%n", &lvl, &n, &off) < 2) continue;
            p += off;
            if (ns >= MAXS || n > MAXT) { printf("RS-FAIL sentence overflow\n"); return 1; }
            slevel[ns] = lvl; sn[ns] = n;
            for (int k = 0; k < n; k++) {
                char t[TL];
                int used = 0;
                if (sscanf(p, "%79s%n", t, &used) != 1) break;
                p += used;
                snprintf(stok[ns][k], TL, "%s", t);
            }
            ns++;
        }
    }
    fclose(f);

    int bad = 0;
    static int lvl_sent[16], lvl_atoms[16], lvl_bad[16];
    for (int i = 0; i < ns; i++) {
        lvl_sent[slevel[i]]++;
        for (int k = 0; k < sn[i]; k++) {
            lvl_atoms[slevel[i]]++;
            if (atom_idx(stok[i][k]) < 0) { bad++; lvl_bad[slevel[i]]++; }
        }
    }
    printf("RS-FIXTURE sentences=%d atoms=%d\n", ns, na);
    for (int l = 1; l <= 9; l++)
        if (lvl_sent[l]) printf("RS-COVER level=%d sentences=%d support=%d missing=%d\n", l, lvl_sent[l], lvl_atoms[l], lvl_bad[l]);
    printf("RS-SUPPORT-%s support_atoms_all_present=%d missing=%d\n", bad == 0 ? "PASS" : "FAIL", bad == 0, bad);

    if (emit) {
        FILE *g = fopen(emit, "w");
        if (!g) { printf("RS-EMIT-FAIL %s\n", emit); return 1; }
        fprintf(g, ";; reading support 상태: 문장 %d, 원자 %d\n", ns, na);
        fprintf(g, "(define rs-atoms (list");
        for (int i = 0; i < na; i++) fprintf(g, " \"%s\"", atoms[i]);
        fprintf(g, "))\n(define rs-supports (list");
        for (int i = 0; i < ns; i++) {
            fprintf(g, " (list %d", slevel[i]);
            for (int k = 0; k < sn[i]; k++) fprintf(g, " \"%s\"", stok[i][k]);
            fprintf(g, ")");
        }
        fprintf(g, "))\n(define rs-expect (list %d %d %d))\n", ns, na, bad);
        fclose(g);
        printf("RS-EMIT sentences=%d atoms=%d missing=%d -> %s\n", ns, na, bad, emit);
    }
    return 0;
}