/* delta.c — 0409 B 산출물 (R1 수정판): 단일 상태 레코드 위 국소 vs 전역 개정 δ.
 *
 * R1 정정 사항(0409 리뷰 C1/C2):
 *   C1. 사실 집합을 uint64_t 비트마스크에서 **uint8_t 배열**로 교체했다. NAT=125 에서
 *       `facts >> a`(a≥64) 는 C 표준 UB 이고 x86-64 shr 이 시프트 수를 mod 64 로 마스킹해
 *       가짜 사실 비트를 만들었다(AX 15 79 4 의 CLAIM 79 가 그 산물).
 *   C2. 술어를 분리했다: 0=e(사실), 1=p(유도), 2=q, 3=r, 4=s. 이전 판은 p 의 head==body 인
 *       자기 루프를 사실로 취급해 witness_rules 가 부풀었고, local 팔이 lab 을 읽지 않고
 *       구조로 공리를 지정했다. 이제 local 은 provenance 라벨(off_lab)에서 **head == off_atom 인
 *       공리 비트**를 직접 순회해 증인을 고른다.
 *
 * 세계: 노드 N=5, 원자 = (pred,x,y), 사실은 e(x,y) 만.
 *   A_p(x,y): p(x,y) :- e(x,y)
 *   A_q(x,y): q(x,y) :- p(x,y)      ← 관측 위반의 증인 술어(cls(x)==0 인 쌍)
 *   A_r(x,y): r(x,y) :- p(x,y)      ← 공유 형제(몸체가 p)
 *   A_s(x,y): s(x,y) :- e(x,y)      ← 독립 형제(몸체가 사실)
 *
 * 개정 팔:
 *   local  : off_lab(provenance)에서 head == off_atom 인 공리 비트만 골라 그 공리에만 가드 추가
 *   global : 증인과 같은 형태(몸체 술어 == p)의 **모든** 공리에 가드 추가(blanket)
 *
 * 지표: touched, preserved, receipts, unsound, work.
 * K1: local touched == global touched → δ=0.   K3: unsound>0 → 0411 착수 금지.
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

#define N 5
#define NP 5
#define NAT (NP * N * N)          /* 125 */
#define MAXAX 64

static int cls(int x) { return x % 3; }
static int atom(int pred, int x, int y) { return pred * N * N + x * N + y; }
static int atom_x(int a) { return (a / N) % N; }
static int atom_pred(int a) { return a / (N * N); }

typedef struct { int head, body, guard, status; } Ax;
static Ax ax[MAXAX];
static int nax;
static uint8_t facts[NAT];         /* C1: 비트마스크 제거(UB 소멸) */
static long work_ops;
static uint64_t lab[NAT];          /* 유도 라벨: 비트 i+1 = 공리 i 사용 */

static void closure(void) {
    memset(lab, 0, sizeof lab);
    work_ops = 0;
    for (int a = 0; a < NAT; a++) if (facts[a]) lab[a] |= 1ULL << 0;
    int changed = 1;
    while (changed) {
        changed = 0;
        for (int i = 0; i < nax; i++) {
            work_ops++;
            if (ax[i].status == 1) continue;
            if (!lab[ax[i].body]) continue;
            if (ax[i].guard == 1 && cls(atom_x(ax[i].body)) == 0) continue;
            uint64_t nl = lab[ax[i].body] | (1ULL << (i + 1));
            if (lab[ax[i].head] != (lab[ax[i].head] | nl)) { lab[ax[i].head] |= nl; changed = 1; }
        }
    }
}
static int derivable(int a) { return lab[a] != 0; }

static int off_atom, claims[8], nclaims, witness_rules;

static void add_ax(int head, int body) {
    ax[nax].head = head; ax[nax].body = body; ax[nax].guard = 0; ax[nax].status = 0; nax++;
}

static void build(void) {
    nax = 0; memset(facts, 0, sizeof facts);
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (x != y && ((x * 7 + y * 3) % 5) < 3) facts[atom(0, x, y)] = 1;
    for (int x = 0; x < N; x++)
        for (int y = 0; y < N; y++)
            if (facts[atom(0, x, y)]) {
                add_ax(atom(1, x, y), atom(0, x, y));   /* p :- e */
                add_ax(atom(2, x, y), atom(1, x, y));   /* q :- p */
                add_ax(atom(3, x, y), atom(1, x, y));   /* r :- p */
                add_ax(atom(4, x, y), atom(0, x, y));   /* s :- e */
            }
}

static void pick_targets(int distinct_mode) {
    int offx = -1, offy = -1, okx = -1, oky = -1, sx = -1, sy = -1;
    for (int x = 0; x < N && offx < 0; x++)
        for (int y = 0; y < N; y++)
            if (facts[atom(0, x, y)] && cls(x) == 0) { offx = x; offy = y; break; }
    for (int x = 0; x < N && okx < 0; x++)
        for (int y = 0; y < N; y++)
            if (facts[atom(0, x, y)] && cls(x) != 0) { okx = x; oky = y; break; }
    for (int x = 0; x < N && sx < 0; x++)
        for (int y = 0; y < N; y++)
            if (facts[atom(0, x, y)] && cls(x) == 0 && !(x == offx && y == offy)) { sx = x; sy = y; break; }
    off_atom = atom(2, offx, offy);                      /* q(offx,offy) */
    nclaims = 0;
    claims[nclaims++] = atom(2, okx, oky);               /* q, cls!=0 → 가드 통과로 보존 */
    claims[nclaims++] = distinct_mode ? atom(4, sx, sy)  /* s :- e (독립) */
                                     : atom(3, sx, sy);  /* r :- p (공유) */
}

typedef struct { int touched, preserved, receipts, unsound, prov; long work; } Out;

static Out run_arm(int arm, FILE *emit, int distinct_mode) {
    build(); pick_targets(distinct_mode);
    closure();
    int before[8]; for (int i = 0; i < nclaims; i++) before[i] = derivable(claims[i]);
    int off_before = derivable(off_atom);
    uint64_t off_lab = lab[off_atom];
    int prov_bits = __builtin_popcountll(off_lab & ~1ULL);   /* 사실 비트 제외 */
    Out o; memset(&o, 0, sizeof o);
    o.prov = prov_bits; o.touched = 0;

    if (arm == 0) {
        /* C2: provenance 라벨에서 head == off_atom 인 공리 비트만 고른다 */
        for (int i = 0; i < nax; i++) {
            if (!((off_lab >> (i + 1)) & 1ULL)) continue;
            if (ax[i].head != off_atom) continue;
            ax[i].guard = 1; o.touched++;
        }
    } else {
        for (int i = 0; i < nax; i++)
            if (atom_pred(ax[i].body) == 1) { ax[i].guard = 1; o.touched++; }   /* blanket: 몸체가 p */
    }
    closure();
    o.work = work_ops;
    o.unsound = derivable(off_atom) ? 1 : 0;
    for (int i = 0; i < nclaims; i++) {
        int after = derivable(claims[i]);
        if (before[i] && after) o.preserved++;
        if (before[i] && !after) o.receipts++;
    }
    if (off_before && !derivable(off_atom)) o.receipts++;
    witness_rules = prov_bits;

    if (emit) {
        for (int a = 0; a < NAT; a++)
            if (facts[a]) fprintf(emit, " '(FACT %d)\n", a);
        for (int i = 0; i < nax; i++)
            fprintf(emit, " '(AX %d %d %d %d %d)\n", i, ax[i].head, ax[i].body, ax[i].guard, ax[i].status);
        fprintf(emit, " '(OBS %d %d %d)\n", off_atom, off_before, derivable(off_atom));
        for (int i = 0; i < nclaims; i++)
            fprintf(emit, " '(CLAIM %d %d %d)\n", claims[i], before[i], derivable(claims[i]));
        if (off_before && !derivable(off_atom)) fprintf(emit, " '(RCP %d obs)\n", off_atom);
        for (int i = 0; i < nclaims; i++)
            if (before[i] && !derivable(claims[i])) fprintf(emit, " '(RCP %d claim)\n", claims[i]);
        fprintf(emit, " '(LEDGER %d %d %d %d %ld)\n", o.touched, o.preserved, o.receipts, o.unsound, o.work);
    }
    return o;
}

int main(int argc, char **argv) {
    const char *emit_dir = NULL;
    int distinct_mode = 0;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--emit-dir") && i + 1 < argc) emit_dir = argv[++i];
        if (!strcmp(argv[i], "--distinct")) distinct_mode = 1;
    }
    printf("LD-FIXTURE nodes=%d axioms=%d atoms=%d condition=%s\n", N, (nax = 0, build(), nax),
           NAT, distinct_mode ? "distinct" : "shared");
    Out loc = run_arm(0, NULL, distinct_mode);
    Out glo = run_arm(1, NULL, distinct_mode);
    printf("LD-TABLE arm=local  touched=%d preserved=%d receipts=%d unsound=%d work=%ld\n",
           loc.touched, loc.preserved, loc.receipts, loc.unsound, loc.work);
    printf("LD-TABLE arm=global touched=%d preserved=%d receipts=%d unsound=%d work=%ld\n",
           glo.touched, glo.preserved, glo.receipts, glo.unsound, glo.work);
    printf("LD-PROV witness_rules=%d (off_lab 의 head==off_atom 비트)\n", loc.prov);
    printf("LD-DELTA local-minus-global touched=%d preserved=%d receipts=%d unsound=%d\n",
           loc.touched - glo.touched, loc.preserved - glo.preserved,
           loc.receipts - glo.receipts, loc.unsound - glo.unsound);
    if (emit_dir) {
        char path[512];
        for (int arm = 0; arm < 2; arm++) {
            snprintf(path, sizeof path, "%s/state_%s_%s.l", emit_dir,
                     distinct_mode ? "distinct" : "shared", arm == 0 ? "local" : "global");
            FILE *f = fopen(path, "w"); if (!f) { perror("emit"); return 2; }
            fprintf(f, ";; arm=%s condition=%s\n(define ld-state (list\n", arm == 0 ? "local" : "global",
                    distinct_mode ? "distinct" : "shared");
            run_arm(arm, f, distinct_mode);
            fprintf(f, "))\n");
            fclose(f);
            printf("LD-EMIT arm=%s condition=%s -> %s\n", arm == 0 ? "local" : "global",
                   distinct_mode ? "distinct" : "shared", path);
        }
    }
    int ok = 1;
    if (loc.unsound > 0) { printf("LD-K3-FAIL local unsound=%d\n", loc.unsound); ok = 0; }
    if (glo.unsound > 0) { printf("LD-K3-FAIL global unsound=%d\n", glo.unsound); ok = 0; }
    printf(ok ? "LD-PASS\n" : "LD-FAIL\n");
    return ok ? 0 : 1;
}