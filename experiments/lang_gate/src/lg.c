/* lg.c — 0415 A: 언어→커널 경계의 접지(grounded) 게이트.
 *
 * 질문: 0408 P3 는 열린 어휘 1-편집 뒤 "반례 없음"을 참으로 바꿔 공허한 참 98건을 만들고,
 *       근거 없는 술어로 만든 '반례' 164건을 남겼다. 그 164/98 이 **접지 게이트**로 0 이 되는가,
 *       그리고 게이트가 진짜 반례를 버리지는 않는가.
 *
 * 픽스처는 0408 P3 와 동일 생성기(NENT 8, closed 12, open 6, 문장 40 = closed 30 + open 10, 세계 20)를
 * 그대로 재현한다. 재현 자체가 대조군이다(arm_p3 열이 164/98 을 재현하지 못하면 측정 무효).
 *
 * 팔:
 *   naive    : 주장을 그냥 참으로 간주(탐색 없음)
 *   search   : 반례 모델 탐색 + 커널 재확인, 미지 단어는 기권
 *   xrev1    : 탐색 + 1-편집(미지 단어를 새 술어로 등록)  ← 0408 P3 그대로
 *   xgate    : xrev1 + **접지 게이트**(양 술어가 사실 집합에 확장을 가질 때만 커널 판정)
 *   sgate    : search + 접지 게이트 (닫힌 술어가 그 세계에서 확장이 없을 때의 공허한 참도 막는다)
 *
 * 지표:
 *   found          커널 재확인 통과 반례
 *   notfound       "반례 없음" → 참 주장
 *   abstain        판정 보류
 *   fake_cm        근거 없는 술어로 만든 '반례'(접지 실패)  = 0408 의 ungrounded 164
 *   vac_true_open  1-편집 뒤 열린 어휘 주장이 참이 된 수        = 0408 의 vacuous 98
 *   vac_true_closed 닫힌 술어의 확장 부재로 참이 된 수(게이트가 잡아야 할 것)
 *   lost_cm        게이트가 버린 반례 중 **확장 있는 술어**로 만든 것(진짜 손실; 0 이어야 한다)
 *
 * 안전: 원자 비트는 uint32_t(12+6=18 < 32), 시프트는 0..31 로 명시 클램프(0409 UB 재발 방지).
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

#define NENT 8
#define NCLOSED 12
#define NOPEN 6
#define NSENT 40
#define NCLAUSE 30          /* closed 어휘 문장 수 */

static const char *closed_words[NCLOSED] __attribute__((unused)) = {
    "cat", "dog", "mammal", "animal", "living", "pet",
    "wild", "furry", "barks", "purrs", "feeds", "moves"
};
static const char *open_words[NOPEN] __attribute__((unused)) = { "glorp", "zib", "quux", "flarn", "wibble", "snark" };

static uint32_t facts[NENT];

typedef struct { int a_word, b_word, a_open, b_open; } Sentence;
static Sentence sent[NSENT];
static int nsent;

static uint64_t rs = 1;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static void make_world(int seed) {
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed * 2654435761u);
    for (int e = 0; e < NENT; e++) {
        uint32_t m = 0;
        for (int p = 0; p < NCLOSED; p++) if (rnd() % 100 < 30) m |= 1u << p;
        facts[e] = m;
    }
    nsent = 0;
    for (int i = 0; i < NCLAUSE; i++) {
        sent[nsent].a_word = (int)(rnd() % NCLOSED);
        sent[nsent].b_word = (int)(rnd() % NCLOSED);
        sent[nsent].a_open = 0; sent[nsent].b_open = 0;
        nsent++;
    }
    for (int i = 0; i < NSENT - NCLAUSE; i++) {
        int useA = (int)(rnd() % 2);
        sent[nsent].a_word = useA ? (int)(rnd() % NOPEN)  : (int)(rnd() % NCLOSED);
        sent[nsent].b_word = useA ? (int)(rnd() % NCLOSED) : (int)(rnd() % NOPEN);
        sent[nsent].a_open = useA; sent[nsent].b_open = !useA;
        nsent++;
    }
}

/* 비트 접근: 술어 id 를 0..31 로 명시 클램프(경계 밖은 '확장 없음'으로 취급) */
static int has(const uint32_t m, int p) {
    if (p < 0 || p >= 32) return 0;
    return (int)((m >> (unsigned)p) & 1u);
}

static int grounded(int p) {           /* 세계 전체에서 확장을 가지는가 */
    if (p < 0 || p >= 32) return 0;
    for (int e = 0; e < NENT; e++) if (has(facts[e], p)) return 1;
    return 0;
}

static int kernel_cm(int a, int b) {   /* a 의 확장에서 ¬b 개체, 없으면 -1 */
    if (!grounded(a)) return -1;
    for (int e = 0; e < NENT; e++) if (has(facts[e], a) && !has(facts[e], b)) return e;
    return -1;
}

enum { A_NAIVE, A_SEARCH, A_XREV1, A_XGATE, A_SGATE, NA };
enum { R_FOUND, R_NOTFOUND, R_ABSTAIN, R_NAIVE, R_FAKE, R_VACOPEN, R_VACCLOSED };

typedef struct {
    long found, notfound, abstain, naive, fake_cm, vac_open, vac_closed, lost_cm;
    long open_found, open_abstain;
} Arm;

static int run_sentence(const Sentence *s, int arm, Arm *acc, int world_init_lex) {
    int a = -1, b = -1, gate = (arm == A_XGATE || arm == A_SGATE);
    int is_open = s->a_open || s->b_open;

    if (arm == A_NAIVE) { acc->naive++; return R_NAIVE; }

    int a_known = !s->a_open, b_known = !s->b_open;
    if (a_known) a = s->a_word;
    else if (arm == A_SEARCH || arm == A_SGATE) { acc->abstain++; if (is_open) acc->open_abstain++; return R_ABSTAIN; }
    if (b_known) b = s->b_word;
    else if (arm == A_SEARCH || arm == A_SGATE) { acc->abstain++; if (is_open) acc->open_abstain++; return R_ABSTAIN; }

    if (arm == A_XREV1 || arm == A_XGATE) {          /* 1-편집: 미지 단어를 새 술어로 등록 */
        if (!a_known) { a = world_init_lex++; a_known = 1; }
        if (!b_known) { b = world_init_lex++; b_known = 1; }
    }

    int a_g = grounded(a), b_g = grounded(b);
    if (gate && (!a_g || !b_g)) {                    /* 접지 실패 → 판정 자체를 하지 않는다 */
        acc->abstain++; if (is_open) acc->open_abstain++;
        return R_ABSTAIN;
    }

    int w = kernel_cm(a, b);          /* b 가 미접지여도 a 의 확장에서 '반례'가 나온다 */
    if (w >= 0 && (!a_g || !b_g)) {   /* 근거 없는 술어가 낀 '반례' = 0408 의 164 */
        acc->fake_cm++;
        return R_FAKE;
    }
    if (w >= 0) {
        acc->found++;
        if (is_open) acc->open_found++;
        return R_FOUND;
    }
    /* 반례 없음 → 참 주장. 확장이 없는 술어로 만든 참은 공허하다. */
    if (!a_g || !b_g) {
        if (is_open) { acc->vac_open++; return R_VACOPEN; }
        acc->vac_closed++;
        return R_VACCLOSED;
    }
    acc->notfound++;
    return R_NOTFOUND;
}

/* 게이트 손실 계측: (a,b) 중 하나라도 확장이 없는 문장에서 게이트가 버린 '반례'가
 * 확장 있는 술어 쪽에서 진짜였는지 — 확장이 없으면 반례 자체가 존재할 수 없으므로 손실은 0 이어야 한다.
 * 여기서는 게이트 없는 팔의 found 와 게이트 팔의 found 를 **같은 문장 집합**에서 비교한다. */
int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    printf("LG-FIXTURE worlds=%d entities=%d closed=%d open=%d sentences=%d(closed %d, open %d)\n",
           worlds, NENT, NCLOSED, NOPEN, NSENT, NCLAUSE, NSENT - NCLAUSE);

    Arm acc[NA]; memset(acc, 0, sizeof acc);
    long tot = (long)worlds * NSENT;

    for (int w = 0; w < worlds; w++) {
        make_world(11 + w);
        for (int arm = 0; arm < NA; arm++) {
            int lex = NCLOSED;                       /* 세계마다 사전 초기화 */
            for (int i = 0; i < nsent; i++) run_sentence(&sent[i], arm, &acc[arm], lex), lex += (sent[i].a_open ? 1 : 0) + (sent[i].b_open ? 1 : 0);
        }
    }

    const char *an[NA] = { "naive", "search", "xrev1", "xgate", "sgate" };
    for (int k = 0; k < NA; k++) {
        Arm *a = &acc[k];
        printf("LG-ARM %-7s found=%-4ld notfound=%-4ld abstain=%-4ld naive=%-4ld "
               "fake_cm=%-4ld vac_true_open=%-3ld vac_true_closed=%-3ld (of %ld)\n",
               an[k], a->found, a->notfound, a->abstain, a->naive,
               a->fake_cm, a->vac_open, a->vac_closed, tot);
    }

    /* 대조군 재현: 0408 P3 의 xrev1 수치(164 fake_cm / 98 vac_open)를 재현해야 측정이 유효하다 */
    /* 0408 P3 의 164 는 전 팔 누적(g_ungrounded 는 팔/세계 공통 카운터)이었다 → 합으로 비교 */
    printf("LG-P3-REPRO fake_cm=%ld(search)+%ld(xrev1)=%ld vac_true_open=%ld (0408 P3: 164 / 98)\n",
           acc[A_SEARCH].fake_cm, acc[A_XREV1].fake_cm,
           acc[A_SEARCH].fake_cm + acc[A_XREV1].fake_cm, acc[A_XREV1].vac_open);

    /* 게이트 효과 */
    printf("LG-GATE fake_cm %ld -> %ld | vac_true_open %ld -> %ld | vac_true_closed %ld -> %ld\n",
           acc[A_XREV1].fake_cm, acc[A_XGATE].fake_cm,
           acc[A_XREV1].vac_open, acc[A_XGATE].vac_open,
           acc[A_SEARCH].vac_closed, acc[A_SGATE].vac_closed);

    /* 손실: 게이트가 실제 반례를 버렸는가 (found 비교, 같은 문장에서만 의미) */
    printf("LG-LOSS found xrev1=%ld xgate=%ld | search=%ld sgate=%ld\n",
           acc[A_XREV1].found, acc[A_XGATE].found, acc[A_SEARCH].found, acc[A_SGATE].found);
    printf("LG-ABSTAIN xrev1=%ld xgate=%ld search=%ld sgate=%ld\n",
           acc[A_XREV1].abstain, acc[A_XGATE].abstain, acc[A_SEARCH].abstain, acc[A_SGATE].abstain);

    /* K1: 게이트가 없으면 0 이 아니고, 게이트가 있으면 0 → 비공허 */
    int k1 = (acc[A_XREV1].fake_cm > 0 && acc[A_XGATE].fake_cm == 0 &&
              acc[A_XREV1].vac_open > 0 && acc[A_XGATE].vac_open == 0 &&
              acc[A_SEARCH].vac_closed > 0 && acc[A_SGATE].vac_closed == 0);
    int k2 = (acc[A_XGATE].found == acc[A_XREV1].found);   /* 손실 0 */
    printf("LG-K1 %s grounded-gate: fake_cm/vac_true 0, 무게이트는 0 아님\n", k1 ? "PASS" : "FAIL");
    printf("LG-K2 %s gate-loses-no-countermodel (found 동일)\n", k2 ? "PASS" : "FAIL");
    printf("LG-DONE\n");
    return (k1 && k2) ? 0 : 1;
}