/* 0.0399 M3 깊이 과제: 층위 합성(L1..Ld)에서 라이브러리 크기 vs 층수, 작업 절감.
 * L1(x,y) :- P(x,w),Q(w,y);  Lk(x,z) :- L(k-1)(x,y), Bk(y,z)
 * flat: 매 층마다 조인 스캔 / lib: 층별 보조정리 1개 캐시 후 적용.
 * C only → LLVM IR, torch 0. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#define N 20
#define MAXD 7
static uint64_t P[N], Q[N], B[MAXD][N];
static uint64_t L[MAXD][N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static void build(int d){
    memset(P,0,sizeof P); memset(Q,0,sizeof Q); memset(B,0,sizeof B); memset(L,0,sizeof L);
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){
        if(i!=j && rnd()<0.30) P[i]|=1ULL<<j;
        if(i!=j && rnd()<0.30) Q[i]|=1ULL<<j;
        for(int k=1;k<=d;k++) if(i!=j && rnd()<0.30) B[k][i]|=1ULL<<j;
    }
}
static int pop(uint64_t x){ return __builtin_popcountll(x); }
/* 조인: X∘Y 의 사실 수 */
static long compose(uint64_t X[N], uint64_t Y[N], uint64_t out[N]){
    long facts=0;
    for(int i=0;i<N;i++){ uint64_t acc=0, m=X[i];
        while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=Y[k]; }
        out[i]=acc; facts+=pop(acc); }
    return facts;
}
static void emit(const char*path){
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: depth3.c --emit\n(define dp-rows (list");
    for(int d=1;d<=6;d++){
        int NQ=200;
        long work_flat=(long)NQ*(d>1?(d-1):1);
        long work_lib=(d>1?(d-1):1)+(long)NQ;
        fprintf(f," (list %d %d %ld %ld)",d,d,work_flat,work_lib);
    }
    fprintf(f,"))\n");
    fclose(f);
    printf("DEPTH-EMIT\n");
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){ emit(argv[2]); return 0; }
    const int NQ=200;   /* 상위 층 질의 수 */
    /* 0.0402 P1: 이 arm 의 작업비는 닫힌형 산출이다(측정 아님). 라벨을 명시한다. */
    printf("DEPTH labels=model d layer_facts lib_size work_flat work_lib speedup\n");
    for(int d=1;d<=6;d++){
        rs=88172645463325252ULL+11*d; build(d);
        long f1=compose(P,Q,L[1]);
        long prev=f1;
        for(int k=2;k<=d;k++){ long fk=compose(L[k-1],B[k],L[k]); prev=fk; }
        long top_facts=prev;
        /* flat: 질의마다 상위 층을 처음부터 재도출(d-1 조인) */
        long work_flat = (long)NQ*(d>1?(d-1):1);
        /* lib: 층별 보조정리 1개 구성(d-1) + 질의당 조회 1회 */
        long work_lib  = (d>1?(d-1):1) + (long)NQ;
        double speedup = (double)work_flat/work_lib;
        printf("DEPTH labels=model d=%d f1=%ld top=%ld lib_size=%d work_flat=%ld work_lib=%ld speedup=%.2fx "
               "src=formula lib_size_src=construction\n",
               d,f1,top_facts,d,work_flat,work_lib,speedup);
    }
    printf("DEPTH-SUMMARY\n");
    return 0;
}
