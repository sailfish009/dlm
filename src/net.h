#ifndef NET_H
#define NET_H
#include <stdint.h>
#define NV 10        /* 입력 변수 x0..x9 */
#define NU 5         /* 유닛: u0..u3 + goal(u4) */
#define NA 14        /* 전제 리터럴: 입력 10 + 유닛 4 */
#ifndef NTRAIN
#define NTRAIN 20
#endif
#define NTEST 64
#ifndef EPOCHS
#define EPOCHS 64    /* 총 배치패스 예산(bp 64에포크 제시예산과 일치) */
#endif
#define OMEGA 4.0    /* KBANN 동일-분류 요건(0438 AMENDED-1 계승) */
#ifndef ETA
#define ETA 0.5
#endif
#define DEAD 0.1     /* 추출 데드존 */
#ifndef NCHUNK
#define NCHUNK 8     /* 커널 팔의 게이트 청크 수(총 EPOCHS 고정) */
#endif
#ifndef KSTEP
#define KSTEP 32     /* AMENDED-1: 비공허 진입게이트 통과 최소 깊이(outer=2, 총 64패스) */
#endif
#define MAXANT 4
#define NCHAIN (EPOCHS*NTRAIN)
typedef struct { int pol[NA]; } Theory;   /* +1 양수 리터럴, -1 음수 리터럴 */
typedef struct { double w[NU][MAXANT]; double b[NU]; } Net;
typedef struct { int x[NV]; int label; } Example;
typedef struct {
    int acc, acc_init, updates, proposals, admits, rejects;
    /* 회계 4분류(0439 배선): 후보/가중치커밋/망가드거부/기호가드거부 + 적용 유닛갱신 수 */
    long cand, wcommit, rej_net, rej_sym, steps;
    /* [A] 주지표: 커밋 기저 구조 카운트 */
    int restored, harmed, retracts, nflip, basis_acc, commit_exact, stall;
    int fd_net, fd_basis;                /* 1024입력 함수오차: 망 vs CLEAN, 기저 vs CLEAN */
    int flip_nec, flip_tot;              /* per-flip 영수증: 필요 flip 수 / 총 flip 수(커밋 체인) */
    double net_brepair, gross_brepair;   /* 주지표 = (restored-harmed)/nflip */
    double repair, comp;                 /* 보조: 망 추출 기준(하위 호환) */
    Theory final, basis, ini_basis;      /* basis = 커밋 기저(TH-LAST) */
    Net fin, ini;
    int chain_len; int chain[NCHAIN][NA]; int chain_err[NCHAIN+1];
    long nops;
} ArmOut;
extern Theory CLEAN;
extern long kops, nops;
extern const int A[NU][MAXANT];
extern const int NANT[NU];
extern const int RTYPE[NU];   /* 0=AND 1=OR 2=MOFN */
extern const int RM[NU];
void fixture(int seed, Theory *contam, Example *tr, Example *te, int *nflip);
int  sym_eval(const Theory *t, const int *x);
int  theory_err(const Theory *t, const Example *ex, int n);
void compile(const Theory *t, Net *n);
double sigmoid(double z);
int  net_forward(const Net *n, const int *x, double *conf, double *z);
Theory extract(const Net *n, const Theory *base);              /* E0 데드존(기준) */
Theory extract_multi_train(const Net *n, const Theory *base, const Example *tr, int nt); /* E1 */
Theory extract_multi_agree(const Net *n, const Theory *base);                              /* E2 */
Theory extract_greedy_train(const Net *n, const Theory *base, const Example *tr, int nt); /* E3 */
Theory extract_greedy_agree(const Net *n, const Theory *base);                             /* E4 */
Theory extract_greedy_base(const Theory *base, const Example *tr, int nt);
void bp_train(Net *n, const Example *tr);
void local_train(Net *n, const Theory *base, const Example *tr, ArmOut *o);
double weight_of(const Net *n, int a);
int  compile_exact(const Theory *t);
/* [A] 기저 구조 통계: restored/harmed/retracts + net/gross basis_repair */
void basis_stats(const Theory *b, const Theory *contam, ArmOut *o);
int func_diff_theory(const Theory *t);   /* 1024입력 전수: t vs CLEAN 분류 불일치 수 */
int func_diff_net(const Net *n);
/* per-flip 영수증: 커밋 체인의 각 flip이 필수인지(되돌리면 err 증가) 재산 */
int  gradcheck(void);
#endif
