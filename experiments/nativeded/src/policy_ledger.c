/* 0.0394 정책 원장: 특징 추출(prep) + 점수 계산(scoring) 비용을 포함한 순이득.
 * 정책 = 스키마 특징(B). LIFO 대비 확장 수 감소 + wall 회계. C only → LLVM IR. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#include <time.h>
#define N 24
#define DMAX 6
#define SLOTS (N*N*(DMAX+1))
#define NF 10
static uint64_t adj[N], adj2[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static double indeg[N], odeg[N], rind[N], rode[N];
static signed char memo[SLOTS];
static int expcnt, scorecalls;
static int W[NF];
static double feat[NF];
static int FEAT[7]={0,1,2,3,4,7,8};   /* B 특징 */
static void build_chain(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5) adj[i]|=1ULL<<(i+5);
}
static void build_tree(void){
    memset(adj,0,sizeof adj);
    for(int v=1;v<N;v++){ int p=(int)(rnd()*v); adj[p]|=1ULL<<v; }
}
static void build_grid(void){
    memset(adj,0,sizeof adj); int Wd=6,H=N/Wd;
    for(int y=0;y<H;y++) for(int x=0;x<Wd;x++){ int v=y*Wd+x;
        if(x+1<Wd) adj[v]|=1ULL<<(y*Wd+x+1);
        if(y+1<H) adj[v]|=1ULL<<((y+1)*Wd+x); }
}
static void build_randdag(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if(rnd()<0.18) adj[i]|=1ULL<<j;
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
}
static void prep(void){
    for(int i=0;i<N;i++){ indeg[i]=0; odeg[i]=__builtin_popcountll(adj[i]); }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL) indeg[j]++;
    for(int i=0;i<N;i++){ uint64_t acc=0,m=adj[i];
        while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=adj[k]; } adj2[i]=acc; }
    for(int i=0;i<N;i++){ int ri=0,ro=0;
        for(int j=0;j<N;j++){ if(indeg[j]<indeg[i]) ri++; if(odeg[j]<odeg[i]) ro++; }
        rind[i]=ri/(double)(N-1); rode[i]=ro/(double)(N-1); }
}
static int edge(int a,int b){ return (adj[a]>>b)&1; }
static void phi(int a,int m,int b,int d){
    feat[0]=d/(double)DMAX; feat[1]=edge(a,m)?1:0; feat[2]=edge(m,b)?1:0;
    feat[3]=((adj2[a]>>m)&1ULL)?1:0; feat[4]=((adj2[m]>>b)&1ULL)?1:0;
    feat[5]=indeg[m]/(double)N; feat[6]=odeg[m]/(double)N;
    feat[7]=rind[m]; feat[8]=rode[m]; feat[9]=fabs((double)(a-m))/(double)N;
}
static double score(void){
    scorecalls++;
    double s=0; for(int i=0;i<7;i++) s+=W[FEAT[i]]*feat[FEAT[i]]/1000.0; return s;
}
static int slot(int a,int b,int d){ return (a*N+b)*(DMAX+1)+d; }
static int dfs(int a,int b,int d,int use_policy){
    int idx=slot(a,b,d);
    if(memo[idx]!=-1) return memo[idx];
    expcnt++;
    if(d==0){ int r=(a==b); memo[idx]=r; return r; }
    if(edge(a,b)){ memo[idx]=1; return 1; }
    if(d<=1){ memo[idx]=0; return 0; }
    int d1=d/2,d2=d-d1;
    int ord[N]; double sc[N];
    for(int m=0;m<N;m++){ ord[m]=m; sc[m]=0.0; }
    if(use_policy){
        for(int m=0;m<N;m++){ phi(a,m,b,d1); sc[m]=score(); }
        for(int i=1;i<N;i++){ int key=ord[i]; double kv=sc[i]; int j=i-1;
            while(j>=0 && sc[j]<kv){ ord[j+1]=ord[j]; sc[j+1]=sc[j]; j--; }
            ord[j+1]=key; sc[j+1]=kv; }
    }
    for(int k=0;k<N;k++){ int m=ord[k]; if(m==a||m==b) continue;
        if(dfs(a,m,d1,use_policy)&&dfs(m,b,d2,use_policy)){ memo[idx]=1; return 1; } }
    memo[idx]=0; return 0;
}
static double ms(struct timespec*t0){
    struct timespec t1; clock_gettime(CLOCK_MONOTONIC,&t1);
    return (t1.tv_sec-t0->tv_sec)*1e3+(t1.tv_nsec-t0->tv_nsec)/1e6;
}
static void train(void){
    for(int t=0;t<10;t++){
        rs=88172645463325252ULL+7*t; build_chain(); prep();
        for(int g=0;g<8;g++){
            int a=(int)(rnd()*(N-2)); int b=a+1+(int)(rnd()*(N-a-1));
            for(int i=0;i<SLOTS;i++) memo[i]=-1; expcnt=0; dfs(a,b,DMAX,0);
            for(int p=0;p<SLOTS;p++) if(memo[p]!=-1){
                int d=p%(DMAX+1), ab=p/(DMAX+1), x=ab/N, y=ab%N;
                phi(x,x,y,d);
                double s=0; for(int i=0;i<7;i++) s+=W[FEAT[i]]*feat[FEAT[i]]/1000.0;
                double pr=1/(1+exp(-s)); int yl=(memo[p]==1);
                for(int i=0;i<7;i++){ int k=FEAT[i]; W[k]+=(int)((yl-pr)*feat[k]*0.05*1000.0); }
            }
        }
    }
}
static void run_domain(int dom,int tasks){
    const char*dn[4]={"chain","tree","grid","randdag"};
    /* 0.0401 F7: 5회 반복 중앙값 프로토콜. 시드 고정(반복마다 동일 과제열), 단위 ms 명시.
     * exp 계수는 결정적이라 반복 불변. wall 만 변동 → min/med/max 를 함께 출하한다. */
    double nets[5], lifos[5], pols[5], preps[5];
    int eL=0,eP=0;
    for(int rep=0;rep<5;rep++){
        struct timespec t0;
        rs=88172645463325252ULL+100;
        if(dom==0) build_chain(); else if(dom==1) build_tree(); else if(dom==2) build_grid(); else build_randdag();
        clock_gettime(CLOCK_MONOTONIC,&t0); prep(); preps[rep]=ms(&t0);
        eL=0;
        clock_gettime(CLOCK_MONOTONIC,&t0);
        for(int g=0;g<tasks;g++){ int a=(int)(rnd()*(N-2)); int b=a+1+(int)(rnd()*(N-a-1));
            for(int i=0;i<SLOTS;i++) memo[i]=-1; expcnt=0; dfs(a,b,DMAX,0); eL+=expcnt; }
        lifos[rep]=ms(&t0);
        eP=0; scorecalls=0;
        clock_gettime(CLOCK_MONOTONIC,&t0);
        for(int g=0;g<tasks;g++){ int a=(int)(rnd()*(N-2)); int b=a+1+(int)(rnd()*(N-a-1));
            for(int i=0;i<SLOTS;i++) memo[i]=-1; expcnt=0; dfs(a,b,DMAX,1); eP+=expcnt; }
        pols[rep]=ms(&t0);
        nets[rep]=lifos[rep]-(pols[rep]+preps[rep]);
    }
    for(int i=1;i<5;i++){ double k=nets[i]; int j=i-1; while(j>=0&&nets[j]>k){nets[j+1]=nets[j];j--;} nets[j+1]=k; }
    for(int i=1;i<5;i++){ double k=lifos[i]; int j=i-1; while(j>=0&&lifos[j]>k){lifos[j+1]=lifos[j];j--;} lifos[j+1]=k; }
    for(int i=1;i<5;i++){ double k=pols[i]; int j=i-1; while(j>=0&&pols[j]>k){pols[j+1]=pols[j];j--;} pols[j+1]=k; }
    for(int i=1;i<5;i++){ double k=preps[i]; int j=i-1; while(j>=0&&preps[j]>k){preps[j+1]=preps[j];j--;} preps[j+1]=k; }
    printf("PLEDGER labels=measured-median5 unit=ms tasks=%d %s exp_lifo=%d exp_pol=%d red=%.1f%% t_prep=%.3f t_lifo=%.3f t_pol=%.3f net_med=%.3f net_min=%.3f net_max=%.3f\n",
           tasks,dn[dom],eL,eP,(eL-eP)*100.0/eL,preps[2],lifos[2],pols[2],nets[2],nets[0],nets[4]);
}
int main(void){
    train();
    /* 점수 1회 비용(마이크로벤치)은 정책 루프에 이미 포함됨(t_pol) */
    for(int tasks=40;tasks<=400;tasks*=10)
        for(int dom=0;dom<4;dom++) run_domain(dom,tasks);
    printf("PLEDGER-SUMMARY\n");
    return 0;
}
