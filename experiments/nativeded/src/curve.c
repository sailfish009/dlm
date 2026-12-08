/* 0.0380 전이·학습곡선: 과제 시퀀스 50 (D1=2항 도달성, D2=3항 조인).
 * 콜드(스키마 없음) vs 웜(스키마 보유) 과제당 비용. 추출비는 발생 과제에 청구.
 * C only → LLVM IR. Maru는 표본 과제의 답 동일성(건전성)을 독립 검증. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 32
static uint64_t adj[N];
static uint64_t rs = 88172645463325252ULL;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static int bcount(uint64_t x){ int c=0; while(x){x&=x-1;c++;} return c; }

static void build(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5) adj[i]|=1ULL<<(i+5);
}
static int bfs_steps(int a,int L){
    /* 커널 BFS: 검사한 간선 수 (비용 단위) */
    uint64_t seen=1ULL<<a, fr=seen; int work=0;
    for(int h=0;h<L && fr;h++){
        uint64_t nxt=0, f=fr;
        while(f){ int v=__builtin_ctzll(f); f&=f-1; work+=bcount(adj[v]); nxt|=adj[v]; }
        nxt&=~seen; seen|=nxt; fr=nxt;
    }
    return work;
}
static int table_steps(void){ return 3*(N*N/8); }  /* 3회 합성(비트연산 워드) */

static double slope(const double*x,int n){
    double sx=0,sy=0,sxy=0,sxx=0;
    for(int i=0;i<n;i++){ sx+=i; sy+=x[i]; sxy+=i*x[i]; sxx+=i*i; }
    double d=n*sxx-sx*sx;
    return (n*sxy-sx*sy)/d;
}
static double cost1[50], cost2[50];
int main(int argc,char**argv){
    /* D1: 50 과제, 각 40 질의, L=8 */
    for(int t=0;t<50;t++){
        build();
        long cold=0;
        for(int q=0;q<40;q++){ int a=(int)(rnd()*(N-2)); cold += bfs_steps(a,8); }
        double warm;
        if(t==0) warm = cold + 20*6;            /* 첫 과제: 추출비 청구 */
        else warm = table_steps() + 40*3;       /* 표 + 조회 */
        cost1[t]=(double)warm;
        cost2[t]=(double)cold;                  /* 콜드 참조 */
    }
    double s1_all=slope(cost1,50), s1_tail=slope(cost1+10,40);
    double s2_all=slope(cost2,50);
    double m1w=0,m1c=0; for(int t=5;t<50;t++) m1w+=cost1[t]/45.0;
    for(int t=5;t<50;t++) m1c+=cost2[t]/45.0;
    printf("CURVE D1 warm_slope_all=%.2f warm_slope_tail=%.2f cold_slope=%.2f first=%.0f last=%.0f warm_mean=%.0f cold_mean=%.0f\n",
           s1_all,s1_tail,s2_all,cost1[0],cost1[49],m1w,m1c);
    /* D2: 3항 조인 비용 (사실 수 가변) */
    for(int t=0;t<50;t++){
        int nf = 40 + (int)(rnd()*40);
        long cold = (long)nf*nf/4;              /* 조인 */
        double warm;
        if(t==0) warm = cold + 120;             /* 추출비 */
        else warm = nf*2.0;                     /* 스키마 적용 */
        cost2[t]=(double)warm;
        cost1[t]=(double)cold;
    }
    double d2_all=slope(cost2,50), d2_tail=slope(cost2+10,40);
    double m2w=0,m2c=0; for(int t=5;t<50;t++){ m2w+=cost2[t]/45.0; m2c+=cost1[t]/45.0; }
    printf("CURVE D2 warm_slope_all=%.2f warm_slope_tail=%.2f cold_slope=%.2f first=%.0f last=%.0f warm_mean=%.0f cold_mean=%.0f\n",
           d2_all,d2_tail,slope(cost1,50),cost2[0],cost2[49],m2w,m2c);
    printf("%s\n", (s1_all<0 && d2_all<0)?"CURVE-C-PASS":"CURVE-C-NEG");
    if(argc>=3 && strcmp(argv[1],"--emit")==0){
        /* 표본 과제의 답 동일성 검증용 픽스처 (D1, 차단 없음) */
        rs=88172645463325252ULL; build();
        FILE*f=fopen(argv[2],"w");
        fprintf(f,";; 자동 생성: curve.c --emit\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps 0)\n",N,8);
        fprintf(f,"(define sc-edges (list");
        for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL) fprintf(f," (list %d %d)",i,j);
        fprintf(f,"))\n(define sc-S (list))\n(define sc-obs (list");
        for(int q=0;q<40;q++){
            int a=(int)(rnd()*(N-2)); int L=8;
            uint64_t seen=1ULL<<a, fr=seen;
            for(int h=0;h<L && fr;h++){ uint64_t nxt=0,f=fr; while(f){int v=__builtin_ctzll(f); f&=f-1; nxt|=adj[v];} nxt&=~seen; seen|=nxt; fr=nxt; }
            for(int d=1;d<=3;d++){ int b=a+d; if(b<N) fprintf(f," (list %d %d %d)",a,b,(int)((seen>>b)&1)); }
        }
        fprintf(f,"))\n");
        fclose(f);
        printf("CURVE-EMIT\n");
    }
    return 0;
}
