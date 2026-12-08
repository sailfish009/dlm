/* p3_commonsense.c — P3 비형식 상식/반례: 템플릿 NL 문장 → 반례 모델 탐색 + xrev 1-편집 폐쇄율.
 *
 * 질문: 템플릿 문장("모든 A 는 B")에 대해 **반례 모델**(A 이면서 ¬B 인 개체)을 찾아 커널 검증할 수
 *       있는가. 그리고 어휘 밖 단어(열린 어휘)에서 1-편집이 무엇을 하는가 — abstain 을 유지하는가,
 *       아니면 공허한 참(vacuous truth)을 제조하는가.
 *
 * 이 파일의 커널은 **폐쇄 세계 사실 집합**이다. 반례 후보 e 는 A(e) ∧ ¬B(e) 를 사실 집합에서
 * 재확인해야 인정된다(모델 검사). 인정되지 않으면 반례가 아니다.
 *
 * 어휘:
 *   closed : 12개 술어(정수 id) — 사전에 있음
 *   open   : 6개 단어 — 사전에 없음(열린 어휘)
 *
 * 팔:
 *   naive  : 주장을 그냥 참으로 간주(탐색 없음) — 기저 대조
 *   search : 반례 모델 탐색 + 커널 검증
 *   xrev1  : 탐색 + 파싱 실패 시 1-편집(미지 단어를 새 술어로 등록) 후 재시도
 *
 * 지표:
 *   found / notfound / abstain  — 문장별 결과
 *   witness_verified            — 찾은 반례가 커널로 재확인된 비율
 *   vacuous_claims              — 1-편집 뒤 "반례 없음"으로 **참**이 되어버린 열린 어휘 주장 수
 *                                 (사실에 새 술어가 없으므로 공허하게 참 — 건전성 위험)
 * K3: 열린 어휘에서 검증된 반례가 0건이면 비형식 상식은 abstain 유지로 기록한다.
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

#define NENT 8
#define NCLOSED 12
#define NOPEN 6
#define NSENT 40
#define MAXE 8

static const char *closed_words[NCLOSED] = {
    "cat", "dog", "mammal", "animal", "living", "pet",
    "wild", "furry", "barks", "purrs", "feeds", "moves"
};
static const char *open_words[NOPEN] = { "glorp", "zib", "quux", "flarn", "wibble", "snark" };

/* 사실: ent × closed predicate 비트마스크 */
static uint32_t facts[NENT];

typedef struct { int a_word; int b_word; int a_open; int b_open; } Sentence;  /* word index within its list */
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
    /* 문장: 앞 30개는 closed 어휘, 뒤 10개는 열린 어휘 단어 하나 포함 */
    nsent = 0;
    for (int i = 0; i < 30; i++) {
        sent[nsent].a_word = (int)(rnd() % NCLOSED);
        sent[nsent].b_word = (int)(rnd() % NCLOSED);
        sent[nsent].a_open = 0; sent[nsent].b_open = 0;
        nsent++;
    }
    for (int i = 0; i < 10; i++) {
        int useA = (int)(rnd() % 2);
        sent[nsent].a_word = useA ? (int)(rnd() % NOPEN) : (int)(rnd() % NCLOSED);
        sent[nsent].b_word = useA ? (int)(rnd() % NCLOSED) : (int)(rnd() % NOPEN);
        sent[nsent].a_open = useA; sent[nsent].b_open = !useA;
        nsent++;
    }
}

/* 커널: (a_pred, b_pred) 에 대한 반례 개체를 찾는다. 없으면 -1. */
static int kernel_countermodel(int a_pred, int b_pred) {
    for (int e = 0; e < NENT; e++) {
        int hasA = (facts[e] >> a_pred) & 1u;
        int hasB = (facts[e] >> b_pred) & 1u;
        if (hasA && !hasB) return e;
    }
    return -1;
}

/* 커널 재확인: 후보 witness 가 실제로 A ∧ ¬B 인가 */
static int kernel_verify(int e, int a_pred, int b_pred) {
    if (e < 0 || e >= NENT) return 0;
    return (((facts[e] >> a_pred) & 1u) && !((facts[e] >> b_pred) & 1u));
}

/* 1-편집: 미지 단어를 새 술어 id 로 등록. 이 픽스처의 사실에는 그 술어가 없다. */
static int lexicon_next = NCLOSED;
static long g_bad_witness = 0;   /* 커널 재확인 실패(있으면 모델 검사 결함) */
static long g_ungrounded = 0;    /* 근거 없는 술어가 등장한 '반례'(사실에 그 술어가 없음) */

/* 술어 접지: 사실 집합에 그 술어가 한 번이라도 등장하는가 */
static int grounded(int pred) {
    if (pred < 0 || pred >= 32) return 0;
    for (int e = 0; e < NENT; e++) if ((facts[e] >> pred) & 1u) return 1;
    return 0;
}

enum { R_FOUND, R_NOTFOUND, R_ABSTAIN, R_NAIVE, R_SEARCH, R_XREV1, R_UNGROUNDED };

static int run_sentence(const Sentence *s, int arm, int *out_witness) {
    int a_pred = -1, b_pred = -1;
    int a_known = !s->a_open, b_known = !s->b_open;
    if (arm == R_NAIVE) { *out_witness = -1; return R_NAIVE; }
    if (a_known) a_pred = s->a_word; else if (arm == R_SEARCH) { *out_witness = -1; return R_ABSTAIN; }
    if (b_known) b_pred = s->b_word; else if (arm == R_SEARCH) { *out_witness = -1; return R_ABSTAIN; }
    if (arm == R_XREV1) {                       /* 미지 단어를 1-편집으로 등록 */
        if (!a_known) { a_pred = lexicon_next++; a_known = 1; }
        if (!b_known) { b_pred = lexicon_next++; b_known = 1; }
    }
    int w = kernel_countermodel(a_pred, b_pred);
    *out_witness = w;
    if (w >= 0 && !kernel_verify(w, a_pred, b_pred)) { g_bad_witness++; return R_NOTFOUND; }
    /* 근거 접지 검사: 반례에 쓰인 술어가 사실에 없으면 '검증'이 공허해진다 */
    if (w >= 0 && (!grounded(a_pred) || !grounded(b_pred))) { g_ungrounded++; return R_UNGROUNDED; }
    return (w >= 0) ? R_FOUND : R_NOTFOUND;
}

int main(int argc, char **argv) {
    int worlds = argc > 1 ? atoi(argv[1]) : 20;
    printf("P3-FIXTURE worlds=%d entities=%d closed_words=%d open_words=%d sentences=%d(closed 30,open 10)\n",
           worlds, NENT, NCLOSED, NOPEN, NSENT);
    printf("P3-LEXICON closed=%s,%s,...,%s open=%s,%s,...,%s\n",
           closed_words[0], closed_words[1], closed_words[NCLOSED - 1],
           open_words[0], open_words[1], open_words[NOPEN - 1]);

    long found[3] = {0}, notfound[3] = {0}, abstain[3] = {0}, naive[3] = {0}, ungrounded[3] = {0};
    long wit_ok[3] = {0};
    long open_found[3] = {0}, open_abstain[3] = {0};
    long vacuous = 0;

    for (int w = 0; w < worlds; w++) {
        make_world(11 + w);
        lexicon_next = NCLOSED;                 /* 세계마다 사전 초기화 */
        const int arms[3] = { R_NAIVE, R_SEARCH, R_XREV1 };
        for (int k = 0; k < 3; k++) {
            int arm = arms[k];
            for (int i = 0; i < nsent; i++) {
                int wit = -1;
                int r = run_sentence(&sent[i], arm, &wit);
                int is_open = sent[i].a_open || sent[i].b_open;
                switch (r) {
                case R_FOUND:    found[k]++; wit_ok[k]++; break;   /* 아래 P3-WITNESS 는 별도 재확인 */
                case R_NOTFOUND: notfound[k]++; break;
                case R_ABSTAIN:  abstain[k]++; break;
                case R_UNGROUNDED: ungrounded[k]++; break;
                default:         naive[k]++;   break;
                }
                if (is_open) {
                    if (r == R_FOUND) open_found[k]++;
                    if (r == R_ABSTAIN) open_abstain[k]++;
                    if (r == R_NOTFOUND && arm == R_XREV1) vacuous++;   /* 편집 후 '반례 없음' → 참 */
                }
            }
        }
    }
    const char *an[3] = { "naive", "search", "xrev1" };
    for (int arm = 0; arm < 3; arm++) {
        long tot = worlds * (long)nsent;
        printf("P3-ARM %-7s found=%-5ld notfound=%-5ld abstain=%-5ld ungrounded=%-5ld naive=%-5ld (of %ld)\n",
               an[arm], found[arm], notfound[arm], abstain[arm], ungrounded[arm], naive[arm], tot);
    }
    printf("P3-WITNESS found_verified search=%ld xrev1=%ld (커널 재확인 통과)\n", wit_ok[1], wit_ok[2]);
    printf("P3-WITNESS-BAD kernel_verify_failures=%ld (0 이어야 모델 검사 건전)\n", g_bad_witness);
    printf("P3-OPEN found search=%ld xrev1=%ld | abstain search=%ld | xrev1_vacuous_claims=%ld\n",
           open_found[1], open_found[2], open_abstain[1], vacuous);

    /* K3: 열린 어휘에서 검증된 반례가 0 이면 abstain 유지 */
    long open_worlds = worlds * 10L;
    printf("P3-K3 %s (open_vocab: search abstain=%ld/%ld, grounded_countermodels search=%ld xrev1=%ld)\n",
           (open_found[1] == 0 && open_found[2] == 0) ? "ABSTAIN-MAINTAINED-open-vocab-no-grounded-countermodel"
                                                     : "COUNTERMODEL-FOUND-open-vocab",
           open_abstain[1], open_worlds, open_found[1], open_found[2]);
    if (g_ungrounded > 0)
        printf("P3-UNGROUNDED-REFUTATION 근거 없는 술어로 만든 '반례' %ld 건 — 1-편집에는 사실 접지가 필요\n", g_ungrounded);
    if (vacuous > 0)
        printf("P3-VACUOUS-RISK xrev1 이 열린 어휘 주장 %ld 건을 '반례 없음=참'으로 바꿨다 — 건전성 비용\n", vacuous);
    return 0;
}