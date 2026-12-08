/* 0.0383 적분 역할 재검: 클램프 없는 로그영역 정확 경로수 적분.
 * 0.0382의 음성이 절단(1e6) 때문인지 확인. n=32, |S|=2, 관측 60, 잡음 0/5%, 5시드.
 * arm B=오류 우도, C_exact=로그영역 경로/절단 적분, C_sharp=지시자 적분. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 32
#define L 10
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
static double lse(double a,double b){ if(a<-1e300) return b; if(b<-1e300) return a; double m=a>b?a:b; return m+log1p(exp((a>b?b:a)-m)); }
/* 로그영역 경로 수 (클램프 없음) */
static void path_log(uint64_t S,int a,double *cnt){
    static double cur[N],nxt[N];
    for(int v=0;v<N;v++){ cur[v]=-1e308; nxt[v]=-1e308; cnt[v]=-1e308; }
    cur[a]=0.0;
    for(int t=0;t<L;t++){
        for(int v=0;v<N;v++) nxt[v]=-1e308;
        for(int u=0;u<N;u++){
            if(cur[u]<-1e300||blk(S,u)) continue;
            uint64_t m=adj[u];
            while(m){ int w=__builtin_ctzll(m); m&=m-1; nxt[w]=lse(nxt[w],cur[u]); }
        }
        for(int v=0;v<N;v++){ cnt[v]=lse(cnt[v],nxt[v]); cur[v]=nxt[v]; }
    }
}
static double cut_log(uint64_t S,double *cnt){
    double c=-1e308;
    for(int v=0;v<N;v++) if(blk(S,v)) c=lse(c,cnt[v]);
    return c;
}
static void reach_bits(uint64_t S,uint64_t *R){
    for(int s=0;s<N;s++){
        uint64_t seen=1ULL<<s, fr=seen;
        while(fr){ uint64_t nxt=0,f=fr; while(f){int v=__builtin_ctzll(f);f&=f-1; if(blk(S,v))continue; nxt|=adj[v];} nxt&=~seen; seen|=nxt; fr=nxt; }
        R[s]=seen;
    }
}
typedef struct{int a,b,y;} Obs;
static Obs obs[64]; static int nobs=60;
static void run_arm(int mode,int noise,int seed,int *conf,int *wrong,double *qsum,double *brier,double *maxcnt){
    rs=88172645463325252ULL+1000*seed; build();
    uint64_t S=(1ULL<<(N/3))|(1ULL<<(2*N/3));
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(N-1)); int b=a+1+(int)(rnd()*(N-a-1));
        double cnt[N]; path_log(S,a,cnt);
        int y=(cnt[b]>-1e300); if(noise && (int)(rnd()*100)<noise) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
    static uint64_t C[600],RC[600][N]; int nc=0;
    for(int p=0;p<N;p++) for(int q=p+1;q<N;q++){ C[nc]=(1ULL<<p)|(1ULL<<q); reach_bits(C[nc],RC[nc]); nc++; }
    static double lw[600]; for(int i=0;i<nc;i++) lw[i]=-1.0;
    uint64_t RS[N]; reach_bits(S,RS);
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
        int y=(RS[a]>>b)&1; if(noise && (int)(rnd()*100)<noise) y=!y;
        for(int i=0;i<nc;i++){
            double add;
            if(mode==0){ int pred=(RC[i][a]>>b)&1; add=log(pred==y?0.95:0.05); }
            else {
                double cnt[N]; path_log(C[i],a,cnt);
                double l1=cnt[b], l0=cut_log(C[i],cnt);
                if(l1>-1e300 && l1>*maxcnt) *maxcnt=l1;
                double m1,m0;
                if(mode==1){ m1=1.0+exp(l1>700?700:l1); m0=1.0+exp(l0>700?700:l0); }
                else { m1=1.0+(l1>-1e300); m0=1.0+(l0>-1e300); }
                add=log(((y?m1:m0)/(m1+m0))+1e-12);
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
int main(void){
    int seeds=5;
    for(int noise=0;noise<=5;noise+=5){
        const char*names[3]={"B_lik","C_exact","C_sharp"};
        printf("INT2 noise=%d%%",noise);
        double mx=0;
        for(int mode=0;mode<3;mode++){
            int conf=0,wrong=0; double q=0,br=0,mc=0;
            for(int s=0;s<seeds;s++) run_arm(mode,noise,s,&conf,&wrong,&q,&br,&mc);
            if(mc>mx) mx=mc;
            printf(" | %s conf=%d/%d false=%d q=%.1f brier=%.3f",names[mode],conf,seeds,wrong,q/seeds,br/seeds);
        }
        printf(" | log10_max_path=%.1f\\n", mx/log(10.0));
    }
    printf("INT2-SUMMARY\\n");
    return 0;
}
