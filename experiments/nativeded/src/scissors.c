/* 0.0393 가위: n=64..256에서 원장 net(사실 등가) vs wall speedup(냉전수 vs 히팅셋).
 * C only → LLVM IR, torch 0. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#define MAXN 256
#define WORDS ((MAXN+63)/64)
#define NOBS 60
typedef struct { uint64_t w[WORDS]; } BS;
static int n;
static BS adj[MAXN];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static inline void bset(BS*a,int i){ a->w[i>>6]|=1ULL<<(i&63); }
static inline int btst(const BS*a,int i){ return (a->w[i>>6]>>(i&63))&1ULL; }
static inline void bor(BS*a,const BS*b){ for(int i=0;i<WORDS;i++) a->w[i]|=b->w[i]; }
static inline void bandnot(BS*a,const BS*b){ for(int i=0;i<WORDS;i++) a->w[i]&=~b->w[i]; }
static int blk_at[2];
static int crosses(int i,int j){   /* 지름길이 차단노드를 넘으면 금지 */
    for(int k=0;k<2;k++) if(blk_at[k]>i && blk_at[k]<=j) return 1;
    return 0;
}
static void build(void){
    for(int i=0;i<MAXN;i++) for(int k=0;k<WORDS;k++) adj[i].w[k]=0;
    blk_at[0]=n/3; blk_at[1]=2*n/3;
    for(int i=0;i+1<n;i++) bset(&adj[i],i+1);
    for(int i=0;i<n;i+=5) if(i+3<n && !crosses(i,i+3)) bset(&adj[i],i+3);
    for(int i=0;i<n;i+=7) if(i+5<n && !crosses(i,i+5)) bset(&adj[i],i+5);
}
static void reach(const BS*blk,int a,BS*out){
    BS seen; for(int k=0;k<WORDS;k++) seen.w[k]=0; bset(&seen,a);
    BS fr=seen;
    for(int h=0;h<n;h++){
        BS nxt; for(int k=0;k<WORDS;k++) nxt.w[k]=0;
        for(int v=0;v<n;v++) if(btst(&fr,v)&&!btst(blk,v)) bor(&nxt,&adj[v]);
        bandnot(&nxt,&seen); bor(&seen,&nxt); fr=nxt;
        uint64_t any=0; for(int k=0;k<WORDS;k++) any|=fr.w[k];
        if(!any) break;
    }
    *out=seen;
}
typedef struct{int a,b,y;} Obs;
static Obs obs[NOBS];
static void make_obs(const BS*S){
    for(int k=0;k<NOBS;k++){
        int a=(int)(rnd()*(n-1)); int b=a+1+(int)(rnd()*(n-a-1));
        BS R; reach(S,a,&R);
        int y=btst(&R,b); if(rnd()<0.05) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
}
static int errs(int p,int q){
    BS S; for(int k=0;k<WORDS;k++) S.w[k]=0; bset(&S,p); bset(&S,q);
    int e=0;
    for(int k=0;k<NOBS;k++){ BS R; reach(&S,obs[k].a,&R);
        int pred=btst(&R,obs[k].b); if(pred!=obs[k].y) e++; }
    return e;
}
static double ms_since(struct timespec*t0){
    struct timespec t1; clock_gettime(CLOCK_MONOTONIC,&t1);
    return (t1.tv_sec-t0->tv_sec)*1e3+(t1.tv_nsec-t0->tv_nsec)/1e6;
}
int main(void){
    int ns[4]={64,128,200,256};
    for(int k=0;k<4;k++){
        n=ns[k]; rs=88172645463325252ULL; build();
        BS S; for(int i=0;i<WORDS;i++) S.w[i]=0; bset(&S,n/3); bset(&S,2*n/3);
        make_obs(&S);
        int nneg=0; for(int i=0;i<NOBS;i++) if(!obs[i].y) nneg++;
        struct timespec t0; clock_gettime(CLOCK_MONOTONIC,&t0);
        long cand=0; int beste=1<<30;
        for(int p=0;p<n;p++) for(int q=p+1;q<n;q++){ cand++; int e=errs(p,q); if(e<beste) beste=e; }
        double cold=ms_since(&t0);
        clock_gettime(CLOCK_MONOTONIC,&t0);
        static BS pn[NOBS]; int np=0;
        BS Z; for(int kk=0;kk<WORDS;kk++) Z.w[kk]=0;
        for(int i=0;i<NOBS;i++){
            if(obs[i].y!=0) continue;
            BS F; for(int kk=0;kk<WORDS;kk++) F.w[kk]=0;
            reach(&Z,obs[i].a,&F);
            BS back; for(int kk=0;kk<WORDS;kk++) back.w[kk]=0;
            for(int v=0;v<n;v++){ BS R; for(int kk=0;kk<WORDS;kk++) R.w[kk]=0;
                reach(&Z,v,&R); if(btst(&R,obs[i].b)) bset(&back,v); }
            BS inter; for(int kk=0;kk<WORDS;kk++) inter.w[kk]=F.w[kk]&back.w[kk];
            uint64_t any=0; for(int kk=0;kk<WORDS;kk++) any|=inter.w[kk];
            if(any) pn[np++]=inter;
        }
        long kept=0; int bw=1<<30;
        for(int p=0;p<n;p++) for(int q=p+1;q<n;q++){
            int hits=0;
            for(int i=0;i<np;i++) if(btst(&pn[i],p)||btst(&pn[i],q)) hits++;
            if(hits<np-1) continue;
            kept++; int e=errs(p,q); if(e<bw) bw=e;
        }
        double warm=ms_since(&t0);
        double speedup=cold/warm;
        double ledger_net=(double)n-120.0;
        printf("SCISSORS n=%d cold=%.1fms warm=%.1fms speedup=%.2fx cand=%ld kept=%ld np=%d negobs=%d ledger_net=%.0f both=%d\n",
               n,cold,warm,speedup,cand,kept,np,nneg,ledger_net,(speedup>1.2&&ledger_net>0));
    }
    printf("SCISSORS-SUMMARY\n");
    return 0;
}
