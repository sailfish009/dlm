/* 0.0395 자기강화 루프 (수정판): 분해 문맥(a,m,b,d)을 기록해 정확히 학습.
 * 곡선 = (정책 확장 수)/(LIFO 확장 수) — 과제 난이도 정규화.
 * arm0=고정 특징, arm1=+서명 성공률(라이브러리 성장). C only → LLVM IR, torch 0. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 24
#define DMAX 6
#define SLOTS (N*N*(DMAX+1))
#define NF 12
#define NSIG 16
#define MAXREC 8192
static uint64_t adj[N], adj2[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static double indeg[N], odeg[N], rind[N], rode[N];
static signed char memo[SLOTS];
static int expcnt;
static int W[2][NF];
static double feat[NF];
static int sig_succ[NSIG], sig_tot[NSIG], libsize=0;
static int rec[MAXREC][4]; static int nrec;
static void build_chain(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5) adj[i]|=1ULL<<(i+5);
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
static int sig(int a,int m,int b){
    int s=0; if(edge(a,m)) s|=1; if(edge(m,b)) s|=2;
    if((adj2[a]>>m)&1ULL) s|=4; if((adj2[m]>>b)&1ULL) s|=8; return s;
}
static void phi(int a,int m,int b,int d,int use_lib){
    feat[0]=d/(double)DMAX; feat[1]=edge(a,m)?1:0; feat[2]=edge(m,b)?1:0;
    feat[3]=((adj2[a]>>m)&1ULL)?1:0; feat[4]=((adj2[m]>>b)&1ULL)?1:0;
    feat[5]=indeg[m]/(double)N; feat[6]=odeg[m]/(double)N;
    feat[7]=rind[m]; feat[8]=rode[m]; feat[9]=fabs((double)(a-m))/(double)N;
    feat[10]=0; feat[11]=0;
    if(use_lib){ int s=sig(a,m,b); feat[10]=(sig_tot[s]>0)?(sig_succ[s]/(double)sig_tot[s]):0.5; }
}
static double score(int arm){ double s=0; for(int i=0;i<NF;i++) s+=W[arm][i]*feat[i]/1000.0; return s; }
static int slot(int a,int b,int d){ return (a*N+b)*(DMAX+1)+d; }
static int dfs(int a,int b,int d,int arm){
    int idx=slot(a,b,d);
    if(memo[idx]!=-1) return memo[idx];
    expcnt++;
    if(d==0){ int r=(a==b); memo[idx]=r; return r; }
    if(edge(a,b)){ memo[idx]=1; return 1; }
    if(d<=1){ memo[idx]=0; return 0; }
    int d1=d/2,d2=d-d1;
    int ord[N]; double sc[N];
    for(int m=0;m<N;m++){ ord[m]=m; phi(a,m,b,d1,arm==1); sc[m]=(arm<0)?0:score(arm); }
    if(arm>=0){
        for(int i=1;i<N;i++){ int key=ord[i]; double kv=sc[i]; int j=i-1;
            while(j>=0 && sc[j]<kv){ ord[j+1]=ord[j]; sc[j+1]=sc[j]; j--; }
            ord[j+1]=key; sc[j+1]=kv; }
    }
    for(int k=0;k<N;k++){ int m=ord[k]; if(m==a||m==b) continue;
        if(arm>=0 && nrec<MAXREC){ rec[nrec][0]=a; rec[nrec][1]=m; rec[nrec][2]=b; rec[nrec][3]=d1; nrec++; }
        if(dfs(a,m,d1,arm)&&dfs(m,b,d2,arm)){ memo[idx]=1; return 1; } }
    memo[idx]=0; return 0;
}
static void learn(int arm){
    for(int r=0;r<nrec;r++){
        int a=rec[r][0],m=rec[r][1],b=rec[r][2],d=rec[r][3];
        int lab=memo[slot(a,m,d)]==1;
        phi(a,m,b,d,arm==1);
        double s=score(arm); double pr=1/(1+exp(-s));
        for(int i=0;i<NF;i++) W[arm][i]+=(int)((lab-pr)*feat[i]*0.05*1000.0);
        if(arm==1){ int g=sig(a,m,b); sig_tot[g]++; if(lab) sig_succ[g]++; if(sig_tot[g]==1) libsize++; }
    }
}
static double slope(double*x,int n){ double sx=0,sy=0,sxy=0,sxx=0;
    for(int i=0;i<n;i++){ sx+=i; sy+=x[i]; sxy+=i*x[i]; sxx+=i*i; }
    return (n*sxy-sx*sy)/(n*sxx-sx*sx); }
int main(void){
    double ratio[2][50];
    for(int arm=0;arm<2;arm++){
        memset(W[arm],0,sizeof W[arm]);
        memset(sig_succ,0,sizeof sig_succ); memset(sig_tot,0,sizeof sig_tot); libsize=0;
        for(int t=0;t<50;t++){
            rs=88172645463325252ULL+7*t; build_chain(); prep();
            int goal[8][2];
            for(int g=0;g<8;g++){ goal[g][0]=(int)(rnd()*(N-2)); goal[g][1]=goal[g][0]+1+(int)(rnd()*(N-goal[g][0]-1)); }
            double sum=0;
            for(int g=0;g<8;g++){
                int a=goal[g][0], b=goal[g][1];
                for(int i=0;i<SLOTS;i++) memo[i]=-1; expcnt=0; int eL=0;
                dfs(a,b,DMAX,-1); eL=expcnt;
                nrec=0;
                for(int i=0;i<SLOTS;i++) memo[i]=-1; expcnt=0;
                dfs(a,b,DMAX,arm); int eP=expcnt;
                learn(arm);
                sum += (eL>0)? (double)eP/eL : 1.0;
            }
            ratio[arm][t]=sum/8.0;
        }
    }
    double s0=slope(ratio[0]+10,40), s1=slope(ratio[1]+10,40);
    double m0=0,m1=0; for(int t=10;t<50;t++){ m0+=ratio[0][t]; m1+=ratio[1][t]; } m0/=40; m1/=40;
    for(int t=0;t<50;t+=7) printf("CPL t=%d arm0=%.2f arm1=%.2f lib=%d\n",t,ratio[0][t],ratio[1][t],libsize);
    printf("CPL tail_ratio arm0=%.3f arm1=%.3f delta=%.1f%% slope0=%.4f slope1=%.4f libsize=%d\n",
           m0,m1,(m0-m1)/m0*100.0,s0,s1,libsize);
    printf("%s\n",(s1<0 && m1<m0*0.95)?"COUPLING-C-PASS":"COUPLING-C-NEG");
    return 0;
}
