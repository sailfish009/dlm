/* 0.0377 잡음·규모: n=64/128 다중 차단(|S|=2) 식별. ε-소프트 히팅셋.
 * C only → LLVM IR. 전 구간 wall(후보 생성+폐포+질의+채점) 포함. Python/torch 없음. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#define MAXN 128
typedef struct { uint64_t w[2]; } BS;
static int N;
static BS adj[MAXN];
static uint64_t rs = 88172645463325252ULL;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static inline void bset(BS*a,int i){ a->w[i>>6] |= 1ULL<<(i&63); }
static inline int btst(const BS*a,int i){ return (a->w[i>>6]>>(i&63))&1ULL; }
static inline void bor(BS*a,const BS*b){ a->w[0]|=b->w[0]; a->w[1]|=b->w[1]; }
static inline void bandnot(BS*a,const BS*b){ a->w[0]&=~b->w[0]; a->w[1]&=~b->w[1]; }

static void build(int n){
    N=n; memset(adj,0,sizeof adj);
    for(int i=0;i+1<n;i++) bset(&adj[i],i+1);
    for(int i=0;i<n;i+=5) if(i+3<n) bset(&adj[i],i+3);
    for(int i=0;i<n;i+=7) if(i+5<n) bset(&adj[i],i+5);
}
/* ≤L 도달 폐포: 차단 통과 금지, 도달 허용 */
static void reach(const BS*blk,int a,int L,BS*out){
    BS seen; seen.w[0]=seen.w[1]=0; bset(&seen,a);
    BS fr=seen;
    for(int h=0;h<L;h++){
        BS nxt={{0,0}};
        for(int v=0;v<N;v++) if(btst(&fr,v)&&!btst(blk,v)) bor(&nxt,&adj[v]);
        bandnot(&nxt,&seen); bor(&seen,&nxt); fr=nxt;
    }
    *out=seen;
}
typedef struct { int a,b,y; } Obs;
static Obs obs[64]; static int nobs;
static void make_obs(const BS*S,int L,int noise10){
    nobs=60;
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        BS R; reach(S,a,L,&R);
        int y=btst(&R,b);
        if(noise10 && rnd()<0.05) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
}
static int bad_count(const BS*S,int L){
    int e=0;
    for(int k=0;k<nobs;k++){ BS R; reach(S,obs[k].a,L,&R);
        if(btst(&R,obs[k].b)!=obs[k].y) e++; }
    return e;
}
static void make_set(BS*s,int p,int q){ s->w[0]=s->w[1]=0; bset(s,p); bset(s,q); }

/* arm A/B: 전수(|S|<=2) + ε */
static int arm_exhaustive(int L,int eps,double*ms){
    struct timespec t0,t1; clock_gettime(CLOCK_MONOTONIC,&t0);
    int best=-1,besterr=1<<30;
    for(int p=0;p<N;p++) for(int q=p+1;q<N;q++){
        BS S; make_set(&S,p,q); int e=bad_count(&S,L);
        if(e<besterr){besterr=e;best=p*1000+q;}
        if(besterr==0) goto done;
    }
done:
    clock_gettime(CLOCK_MONOTONIC,&t1);
    *ms=(t1.tv_sec-t0.tv_sec)*1e3+(t1.tv_nsec-t0.tv_nsec)/1e6;
    return besterr<=eps;
}
/* arm C: 음성 관측 히팅셋으로 후보 축소 후 ε 채점 (전 구간 wall) */
static BS radj[MAXN];
static void reach_rev(int b,int L,BS*out){
    BS seen; seen.w[0]=seen.w[1]=0; bset(&seen,b);
    BS fr=seen;
    for(int h=0;h<L;h++){
        BS nxt={{0,0}};
        for(int v=0;v<N;v++) if(btst(&fr,v)) bor(&nxt,&radj[v]);
        bandnot(&nxt,&seen); bor(&seen,&nxt); fr=nxt;
    }
    *out=seen;
}
static int arm_hitting(int L,int eps,double*ms,int*outcand){
    struct timespec t0,t1; clock_gettime(CLOCK_MONOTONIC,&t0);
    for(int i=0;i<N;i++){ radj[i].w[0]=radj[i].w[1]=0; }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(btst(&adj[i],j)) bset(&radj[j],i);
    /* 각 음성 관측의 경로 노드 집합 */
    BS pn[64]; int np=0;
    for(int k=0;k<nobs;k++){
        if(obs[k].y!=0) continue;
        BS F,Bk; reach(&((BS){{0,0}}),obs[k].a,L,&F); reach_rev(obs[k].b,L,&Bk);
        BS inter; inter.w[0]=F.w[0]&Bk.w[0]; inter.w[1]=F.w[1]&Bk.w[1];
        if(inter.w[0]||inter.w[1]) pn[np++]=inter;
    }
    int nc=0,besterr=1<<30;


    for(int p=0;p<N;p++) for(int q=p+1;q<N;q++){
        int hits=0;
        for(int k=0;k<np;k++) if(btst(&pn[k],p)||btst(&pn[k],q)) hits++;
        if(hits < np - eps) continue;   /* ε-소프트 히팅: 최대 eps개 음성 관측 미설명 허용 */
        nc++;
        BS S; make_set(&S,p,q); int e=bad_count(&S,L);
        if(e<besterr) besterr=e;
        if(besterr==0) break;
    }
    clock_gettime(CLOCK_MONOTONIC,&t1);
    *ms=(t1.tv_sec-t0.tv_sec)*1e3+(t1.tv_nsec-t0.tv_nsec)/1e6;
    *outcand=nc;
    return besterr<=eps;
}
int main(int argc,char**argv){
    int n = (argc>=2)?atoi(argv[1]):64;
    build(n);
    int L=N;   /* 무제한 홉: 음성 관측 = 차단 또는 잡음 */
    /* 참 차단: 식별 가능한 두 노드 (체인 중간) */
    BS S; make_set(&S,n/3,2*n/3);
    make_obs(&S,L,1);
    double tA,tB,tC; int nc=0;
    int okA=arm_exhaustive(L,0,&tA);
    int okB=arm_exhaustive(L,1,&tB);
    int okC=arm_hitting(L,1,&tC,&nc);
    printf("SCALE n=%d obs=%d A(eps0)=%d %.1fms | B(eps1)=%d %.1fms | C(hitting eps1)=%d %.1fms cand=%d\n",
           n,nobs,okA,tA,okB,tB,okC,tC,nc);
    printf("%s\n",(okB&&okC)?"SCALE-C-PASS":"SCALE-C-PARTIAL");
    if(argc>=4 && strcmp(argv[2],"--emit")==0){
        FILE*f=fopen(argv[3],"w");
        fprintf(f,";; 자동 생성: scale.c --emit\n(define sc-n %d)\n(define sc-L %d)\n",N,L);
        fprintf(f,"(define sc-edges (list");
        for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(btst(&adj[i],j)) fprintf(f," (list %d %d)",i,j);
        fprintf(f,"))\n");
        fprintf(f,"(define sc-S (list %d %d))\n",n/3,2*n/3);
        fprintf(f,"(define sc-eps 1)\n");
        fprintf(f,"(define sc-obs (list");
        for(int k=0;k<nobs;k++) fprintf(f," (list %d %d %d)",obs[k].a,obs[k].b,obs[k].y);
        fprintf(f,"))\n");
        fclose(f); printf("SCALE-EMIT n=%d obs=%d\n",N,nobs);
    }
    return 0;
}
