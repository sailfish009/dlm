/* 0.0385 T1 멱등성 A/B: 경로 다중성을 인위적으로 늘리며 불리언 코어 vs 실수합 코어.
 * 과제: n=32 DAG, |S|=2 식별, 관측 60, 잡음 5%, 능동 질의, 사후 0.95 정지.
 * 다중성 m: 각 간선을 m중 간선으로(도달성 불변, 경로 수만 m배). C only → LLVM IR. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 32
#define L 12
static uint64_t adj[N];      /* 존재(불리언) */
static int mult[N][N];       /* 간선 중복도 */
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static void build(int m){
    memset(adj,0,sizeof adj); memset(mult,0,sizeof mult);
    for(int i=0;i+1<N;i++){ adj[i]|=1ULL<<(i+1); mult[i][i+1]=m; }
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5){ adj[i]|=1ULL<<(i+3); mult[i][i+3]=m; }
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5){ adj[i]|=1ULL<<(i+5); mult[i][i+5]=m; }
}
static int blk(uint64_t S,int v){ return (S>>v)&1; }
static void reach_bits(uint64_t S,uint64_t *R){
    for(int s=0;s<N;s++){
        uint64_t seen=1ULL<<s, fr=seen;
        while(fr){ uint64_t nxt=0,f=fr; while(f){int v=__builtin_ctzll(f);f&=f-1; if(blk(S,v))continue; nxt|=adj[v];} nxt&=~seen; seen|=nxt; fr=nxt; }
        R[s]=seen;
    }
}
/* 로그영역 경로 수 (다중도 반영) */
static void path_log(uint64_t S,int a,double *cnt){
    static double cur[N],nxt[N];
    for(int v=0;v<N;v++){ cur[v]=-1e308; cnt[v]=-1e308; }
    cur[a]=0.0;
    for(int t=0;t<L;t++){
        for(int v=0;v<N;v++) nxt[v]=-1e308;
        for(int u=0;u<N;u++){
            if(cur[u]<-1e300||blk(S,u)) continue;
            uint64_t mm=adj[u];
            while(mm){ int w=__builtin_ctzll(mm); mm&=mm-1;
                double add=log((double)(mult[u][w]>0?mult[u][w]:1));
                double cand=cur[u]+add;
                if(cand>nxt[w]) nxt[w]=cand;    /* 최대 기여(로그영역 합 근사) */
            }
        }
        for(int v=0;v<N;v++){ if(nxt[v]>cnt[v]) cnt[v]=nxt[v]; cur[v]=nxt[v]; }
    }
}
typedef struct{int a,b,y;} Obs;
static Obs obs[64]; static int nobs=60;
static void run(int mode,int m,int seed,int *conf,int *wrong,double *qsum,double *brier){
    rs=88172645463325252ULL+1000*seed; build(m);
    uint64_t S=(1ULL<<(N/3))|(1ULL<<(2*N/3));
    uint64_t RS[N]; reach_bits(S,RS);
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        int y=(RS[a]>>b)&1; if((int)(rnd()*100)<5) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
    static uint64_t C[600],RC[600][N]; int nc=0;
    for(int p=0;p<N;p++) for(int q=p+1;q<N;q++){ C[nc]=(1ULL<<p)|(1ULL<<q); reach_bits(C[nc],RC[nc]); nc++; }
    static double lw[600]; for(int i=0;i<nc;i++) lw[i]=-1.0;
    static int asked[N][N]; memset(asked,0,sizeof asked);
    int qs=0;
    while(qs<60){
        double mx=lw[0]; for(int i=1;i<nc;i++) if(lw[i]>mx) mx=lw[i];
        double Z=0; for(int i=0;i<nc;i++) Z+=exp(lw[i]-mx);
        if(1.0/Z>=0.95) break;
        int bestq=-1; double bestH=-1;
        for(int t=0;t<200;t++){
            int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
            if(asked[a][b]) continue;
            double py=0; for(int i=0;i<nc;i++) if((RC[i][a]>>b)&1) py+=exp(lw[i]-mx)/Z;
            double H=(py<=1e-12||py>=1-1e-12)?0:-(py*log(py)+(1-py)*log(1-py));
            if(H>bestH){bestH=H;bestq=a*1000+b;}
        }
        if(bestq<0||bestH<=0) break;
        int a=bestq/1000,b=bestq%1000; asked[a][b]=1;
        int y=(RS[a]>>b)&1; if((int)(rnd()*100)<5) y=!y;
        for(int i=0;i<nc;i++){
            double add;
            if(mode==0){ int pred=(RC[i][a]>>b)&1; add=log(pred==y?0.95:0.05); }
            else {
                double cnt[N]; path_log(C[i],a,cnt);
                double l1=cnt[b];
                /* 절단수: 차단 노드 도달 경로 (로그영역 최대) */
                double l0=-1e308; for(int v=0;v<N;v++) if(blk(C[i],v)&&cnt[v]>l0) l0=cnt[v];
                double m1=1.0+exp(l1>700?700:l1), m0=1.0+exp(l0>700?700:l0);
                add=log((((y?m1:m0)/(m1+m0)))+1e-12);
            }
            lw[i]+=add;
        }
        qs++;
    }
    int bi=0; for(int i=1;i<nc;i++) if(lw[i]>lw[bi]) bi=i;
    double mx=lw[bi],Z=0; for(int i=0;i<nc;i++) Z+=exp(lw[i]-mx);
    if(1.0/Z>=0.95){ (*conf)++; if(C[bi]!=S) (*wrong)++; }
    *qsum+=qs;
    double ps=0; for(int i=0;i<nc;i++) if(C[i]==S) ps=exp(lw[i]-mx)/Z;
    *brier+=(1-ps)*(1-ps);
}
static void emit(const char*path,int m){
    rs=88172645463325252ULL; build(m);
    uint64_t S=(1ULL<<(N/3))|(1ULL<<(2*N/3));
    uint64_t RS[N]; reach_bits(S,RS);
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: idem.c --emit m=%d\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps 0)\n",m,N,L);
    fprintf(f,"(define sc-edges (list");
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(mult[i][j]>0)
        for(int t=0;t<m;t++) fprintf(f," (list %d %d)",i,j);   /* 중복 간선 m개 */
    fprintf(f,"))\n(define sc-S (list %d %d))\n",N/3,2*N/3);
    fprintf(f,"(define sc-obs (list");
    for(int q=0;q<30;q++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        fprintf(f," (list %d %d %d)",a,b,(int)((RS[a]>>b)&1));
    }
    fprintf(f,"))\n");
    fclose(f);
    printf("IDEM-EMIT m=%d\n",m);
}
int main(int argc,char**argv){
    if(argc>=4 && strcmp(argv[1],"--emit")==0){ emit(argv[3],atoi(argv[2])); return 0; }
    int ms[5]={1,2,4,8,16};
    for(int k=0;k<5;k++){
        int m=ms[k]; int cb=0,wb=0,cc=0,wc=0; double qb=0,qc=0,bb=0,bc=0;
        for(int s=0;s<5;s++){
            run(0,m,s,&cb,&wb,&qb,&bb);
            run(1,m,s,&cc,&wc,&qc,&bc);
        }
        printf("IDEM m=%2d | bool conf=%d/5 false=%d q=%.1f brier=%.3f | sum conf=%d/5 false=%d q=%.1f brier=%.3f\n",
               m,cb,wb,qb/5,bb/5,cc,wc,qc/5,bc/5);
    }
    printf("IDEM-SUMMARY\n");
    return 0;
}
