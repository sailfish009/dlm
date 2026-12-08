/* 0.0398 M2 축약 재표현: 원본 간선 vs +2-hop 매크로 간선(비용 2) 전방 탐색.
 * 측정: 확장 수 절감, 매크로 특징-비용 상관, 서명 다양성(라이브러리 성장 여지). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 24
#define BMAX 7
#define SLOTS (N*(BMAX+1)*N)
static uint64_t adj[N], adj2[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static int mdeg[N], dist[N][N];
static signed char memo[N][BMAX+1];
static int expcnt;
static void build_randdag(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if(rnd()<0.18) adj[i]|=1ULL<<j;
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
}
static void prep(void){
    for(int i=0;i<N;i++){ uint64_t acc=0,m=adj[i];
        while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=adj[k]; } adj2[i]=acc|adj[i]; }
    for(int i=0;i<N;i++) mdeg[i]=__builtin_popcountll(adj2[i]&~adj[i]);
    for(int a=0;a<N;a++) for(int b=0;b<N;b++) dist[a][b]=(a==b)?0:(((adj[a]>>b)&1ULL)?1:1000);
    for(int it=0;it<6;it++) for(int i=0;i<N;i++) for(int k=0;k<N;k++){ if(dist[i][k]>=1000) continue;
        for(int j=0;j<N;j++){ int c=dist[i][k]+dist[k][j]; if(c<dist[i][j]) dist[i][j]=c; } }
}
/* 전방 DFS: (v,budget) — 성공하면 1. macro=1이면 2-hop 간선(비용2) 사용 */
static int fdfs(int v,int b,int target,int macro){
    if(v==target) return 1;
    if(b<=0) return 0;
    if(memo[v][b]!=-1) return memo[v][b];
    expcnt++;
    /* 원본 간선(비용1) */
    uint64_t m=adj[v];
    while(m){ int w=__builtin_ctzll(m); m&=m-1;
        if(fdfs(w,b-1,target,macro)){ memo[v][b]=1; return 1; } }
    if(macro){
        uint64_t mm=adj2[v]&~adj[v];
        while(mm){ int w=__builtin_ctzll(mm); mm&=mm-1;
            int cost = (macro==2)?1:2;     /* macro==2: 상각 보조정리(2홉→1스텝) */
            if(fdfs(w,b-cost,target,macro)){ memo[v][b]=1; return 1; } }
    }
    memo[v][b]=0; return 0;
}
static int run(int a,int b,int macro,int*exp){
    for(int i=0;i<N;i++) for(int j=0;j<=BMAX;j++) memo[i][j]=-1;
    expcnt=0; int r=fdfs(a,b,BMAX,macro); *exp=expcnt; return r;
}
static double corr(double*x,double*y,int n){
    double mx=0,my=0; for(int i=0;i<n;i++){mx+=x[i];my+=y[i];} mx/=n;my/=n;
    double sxy=0,sxx=0,syy=0; for(int i=0;i<n;i++){double a=x[i]-mx,b=y[i]-my;sxy+=a*b;sxx+=a*a;syy+=b*b;}
    if(sxx<=0||syy<=0) return 0; return sxy/sqrt(sxx*syy);
}
int main(void){
    double v0[2048],v1[2048],v2[2048]; int n=0;
    double fx[4096], fy[4096]; int nf=0;
    for(int s=0;s<10;s++){
        rs=88172645463325252ULL+37*s; build_randdag(); prep();
        for(int g=0;g<40;g++){
            int a=(int)(rnd()*N), b=(int)(rnd()*N);
            if(a==b||dist[a][b]>=1000||dist[a][b]>BMAX) continue;
            int x0,x1,x2; int r0=run(a,b,0,&x0); int r1=run(a,b,1,&x1); int r2=run(a,b,2,&x2);
            if(!(r0&&r1&&r2)) continue;          /* 공통 해결 집합만 비교 */
            if(n<2048){ v0[n]=x0; v1[n]=x1; v2[n]=x2; n++; }
            if(nf<4090){ fx[nf]=(double)mdeg[a]; fy[nf]=-(double)x1; nf++; }
        }
    }
    double m0=0,m1=0,m2=0; for(int i=0;i<n;i++){ m0+=v0[i]; m1+=v1[i]; m2+=v2[i]; }
    m0/=n; m1/=n; m2/=n;
    double red=(m0-m1)*100.0/m0, red2=(m0-m2)*100.0/m0;
    double r=(nf>2)?corr(fx,fy,nf):0;
    int hist[4096]; memset(hist,0,sizeof hist); int nd=0;
    for(int s=0;s<5;s++){
        rs=88172645463325252ULL+37*s; build_randdag(); prep();
        for(int v=0;v<N;v++){ int k=((mdeg[v]&7)<<3)|(__builtin_popcountll(adj[v])&7); if(!hist[k]) nd++; hist[k]++; }
    }
    printf("CONTRACT goals=%d exp0=%.1f exp_macro2hop=%.1f exp_lemma1=%.1f reduction_macro=%.1f%% reduction_lemma=%.1f%% corr=%.3f distinct_sig=%d\n",
           n,m0,m1,m2,red,red2,r,nd);
    printf("%s\n",(red>=15.0 && fabs(r)>=0.30 && nd>12)?"CONTRACT-C-PASS":"CONTRACT-C-FLAT");
    printf("CONTRACT-DISTINCT 재표현(비용보존)=%.1f%% vs 상각보조정리(2홉→1스텝)=%.1f%%\n",red,red2);
    return 0;
}
