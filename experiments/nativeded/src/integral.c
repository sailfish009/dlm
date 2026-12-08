/* 0.0382 적분 실험: 도출수(경로/절단) 적분 vs 오류 우도.
 * B = 우도(0.0378), C_smooth = 매끄러운 적분(경로수), C_sharp = 지시자 적분(히팅과 동치).
 * n=48 DAG, |S|=2, 관측 100, 잡음 0/5/10%, 5시드. C only → LLVM IR. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 48
#define L 8
static uint64_t adj[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static void build(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5) adj[i]|=1ULL<<(i+5);
}
static int blk(uint64_t S,int v){ return (S>>v)&1; }
static void path_counts(uint64_t S,int a,double *cnt){
    static double cur[N], nxt[N];
    for(int v=0;v<N;v++){ cur[v]=0; nxt[v]=0; cnt[v]=0; }
    cur[a]=1.0;
    for(int t=0;t<L;t++){
        for(int v=0;v<N;v++) nxt[v]=0.0;
        for(int u=0;u<N;u++){
            if(cur[u]==0.0||blk(S,u)) continue;
            uint64_t m=adj[u];
            while(m){ int w=__builtin_ctzll(m); m&=m-1; nxt[w]+=cur[u]; if(nxt[w]>1e6) nxt[w]=1e6; }
        }
        for(int v=0;v<N;v++){ cnt[v]+=nxt[v]; if(cnt[v]>1e6) cnt[v]=1e6; cur[v]=nxt[v]; }
    }
}
static double cut_count(uint64_t S,double *cnt){
    double c=0.0;
    for(int v=0;v<N;v++) if(blk(S,v)) c+=cnt[v];
    return c>1e6?1e6:c;
}
static void reach_bits(uint64_t S,uint64_t *R){
    for(int s=0;s<N;s++){
        uint64_t seen=1ULL<<s, fr=seen;
        while(fr){ uint64_t nxt=0,f=fr; while(f){int v=__builtin_ctzll(f);f&=f-1; if(blk(S,v))continue; nxt|=adj[v];} nxt&=~seen; seen|=nxt; fr=nxt; }
        R[s]=seen;
    }
}
typedef struct{int a,b,y;} Obs;
static Obs obs[128]; static int nobs=100;

/* mode: 0=우도, 1=매끄러운 적분, 2=지시자 적분 */
static void run_arm(int mode,int noise,int seed,int *conf,int *wrong,double *qsum,double *brier){
    rs=88172645463325252ULL+1000*seed; build();
    uint64_t S=(1ULL<<(N/3))|(1ULL<<(2*N/3));
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        double cnt[N]; path_counts(S,a,cnt);
        int y=(cnt[b]>0.0); if(noise && (int)(rnd()*100)<noise) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
    static uint64_t C[1200],RC[1200][N]; int nc=0;
    for(int p=0;p<N;p++) for(int q=p+1;q<N;q++){
        C[nc]=(1ULL<<p)|(1ULL<<q); reach_bits(C[nc],RC[nc]); nc++;
    }
    static double lw[1200];
    for(int i=0;i<nc;i++) lw[i]=-1.0;
    uint64_t RS[N]; reach_bits(S,RS);
    static int asked[N][N]; memset(asked,0,sizeof asked);
    int qs=0;
    while(qs<100){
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
        int a=bestq/1000,b=bestq%1000;
        if(asked[a][b]) break;
        asked[a][b]=1;
        int y=(RS[a]>>b)&1; if(noise && (int)(rnd()*100)<noise) y=!y;
        for(int i=0;i<nc;i++){
            double add;
            if(mode==0){
                int pred=(RC[i][a]>>b)&1;
                add=log(pred==y?0.95:0.05);
            } else {
                double cnt[N]; path_counts(C[i],a,cnt);
                double m1,m0;
                if(mode==1){ m1=1.0+cnt[b]; m0=1.0+cut_count(C[i],cnt); }
                else { m1=1.0+(cnt[b]>0.0); m0=1.0+(cut_count(C[i],cnt)>0.0); }
                add=log(((y?m1:m0)/(m1+m0))+1e-12);
            }
            lw[i]+=add;
        }
        qs++;
    }
    int bi=0; for(int i=1;i<nc;i++) if(lw[i]>lw[bi]) bi=i;
    double mx=lw[bi],Z=0; for(int i=0;i<nc;i++) Z+=exp(lw[i]-mx);
    double pm=1.0/Z;
    if(pm>=0.95){ (*conf)++; if(C[bi]!=S) (*wrong)++; }
    *qsum+=qs;
    double ps=0; for(int i=0;i<nc;i++) if(C[i]==S) ps=exp(lw[i]-mx)/Z;
    *brier+=(1-ps)*(1-ps);
}
static void emit_fixture(const char*path){
    rs=88172645463325252ULL; build();
    uint64_t S=(1ULL<<(N/3))|(1ULL<<(2*N/3));
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        double cnt[N]; path_counts(S,a,cnt);
        int y=(cnt[b]>0.0);
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: integral.c --emit\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps 0)\n",N,L);
    fprintf(f,"(define sc-edges (list");
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL) fprintf(f," (list %d %d)",i,j);
    fprintf(f,"))\n(define sc-S (list %d %d))\n",N/3,2*N/3);
    fprintf(f,"(define sc-obs (list");
    for(int k=0;k<nobs;k++) fprintf(f," (list %d %d %d)",obs[k].a,obs[k].b,obs[k].y);
    fprintf(f,"))\n");
    fclose(f);
    printf("INT-EMIT\n");
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){ emit_fixture(argv[2]); return 0; }
    int seeds=5;
    for(int noise=0;noise<=10;noise+=5){
        const char*names[3]={"B_lik","C_smooth","C_sharp"};
        printf("INT noise=%d%%",noise);
        for(int mode=0;mode<3;mode++){
            int conf=0,wrong=0; double q=0,br=0;
            for(int s=0;s<seeds;s++) run_arm(mode,noise,s,&conf,&wrong,&q,&br);
            printf(" | %s conf=%d/%d false=%d q=%.1f brier=%.3f",names[mode],conf,seeds,wrong,q/seeds,br/seeds);
        }
        printf("\n");
    }
    printf("INT-SUMMARY\n");
    return 0;
}
