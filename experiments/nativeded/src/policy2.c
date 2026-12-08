/* 0.0389 T2 분해: 국소 특징(A) vs 스키마 특징(B) vs rank 정규화(C), OOD 3계열.
 * 학습은 체인(분포 내)에서만, 평가는 체인(held-in) + 트리/격자/랜덤DAG(OOD). 5시드. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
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
static int expcnt;
static int ARMS[3][8]={{0,1,5,6,9,-1,0,0},{0,1,2,3,4,7,-1,0},{0,1,9,7,8,-1,0,0}};
static int W[3][NF];
static double feat[NF];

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
    for(int y=0;y<H;y++) for(int x=0;x<Wd;x++){
        int v=y*Wd+x;
        if(x+1<Wd) adj[v]|=1ULL<<(y*Wd+x+1);
        if(y+1<H) adj[v]|=1ULL<<((y+1)*Wd+x);
    }
}
static void build_randdag(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if(rnd()<0.18) adj[i]|=1ULL<<j;
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
}
static int edge(int a,int b){ return (adj[a]>>b)&1; }
static void prep(void){
    for(int i=0;i<N;i++){ uint64_t m=adj[i]; indeg[i]=0; odeg[i]=__builtin_popcountll(m);
        for(int j=0;j<N;j++) if((m>>j)&1ULL) indeg[j]++; }
    /* rank 정규화 */
    for(int i=0;i<N;i++){ int ri=0,ro=0;
        for(int j=0;j<N;j++){ if(indeg[j]<indeg[i]) ri++; if(odeg[j]<odeg[i]) ro++; }
        rind[i]=ri/(double)(N-1); rode[i]=ro/(double)(N-1); }
    for(int i=0;i<N;i++){ uint64_t acc=0, m=adj[i];
        while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=adj[k]; } adj2[i]=acc; }
}
static void phi(int a,int m,int b,int d){
    feat[0]=d/(double)DMAX;
    feat[1]=edge(a,m)?1.0:0.0;
    feat[2]=edge(m,b)?1.0:0.0;
    feat[3]=((adj2[a]>>m)&1ULL)?1.0:0.0;
    feat[4]=((adj2[m]>>b)&1ULL)?1.0:0.0;
    feat[5]=indeg[m]/(double)N;
    feat[6]=odeg[m]/(double)N;
    feat[7]=rind[m];
    feat[8]=rode[m];
    feat[9]=fabs((double)(a-m))/(double)N;
}
static double score(int arm){
    double s=0; for(int i=0;i<6 && ARMS[arm][i]>=0;i++) s+=W[arm][ARMS[arm][i]]*feat[ARMS[arm][i]]/1000.0;
    return s;
}
static int slot(int a,int b,int d){ return (a*N+b)*(DMAX+1)+d; }
static int dfs(int a,int b,int d,int arm){
    int idx=slot(a,b,d);
    if(memo[idx]!=-1) return memo[idx];
    expcnt++;
    if(d==0){ int r=(a==b); memo[idx]=r; return r; }
    if(edge(a,b)){ memo[idx]=1; return 1; }
    if(d<=1){ memo[idx]=0; return 0; }
    int d1=d/2, d2=d-d1;
    int ord[N], sc[N];
    for(int m=0;m<N;m++){ ord[m]=m; phi(a,m,b,d1); sc[m]=(arm<0)?0:(int)(score(arm)*1000.0); }
    if(arm>=0){
        for(int i=1;i<N;i++){ int key=ord[i], kv=sc[i], j=i-1;
            while(j>=0 && sc[j]<kv){ ord[j+1]=ord[j]; sc[j+1]=sc[j]; j--; }
            ord[j+1]=key; sc[j+1]=kv; }
    }
    for(int k=0;k<N;k++){ int m=ord[k];
        if(m==a||m==b) continue;
        if(dfs(a,m,d1,arm) && dfs(m,b,d2,arm)){ memo[idx]=1; return 1; } }
    memo[idx]=0; return 0;
}
static int solve(int a,int b,int arm,int *exp_out){
    for(int i=0;i<SLOTS;i++) memo[i]=-1;
    expcnt=0; int r=dfs(a,b,DMAX,arm); *exp_out=expcnt; return r;
}
static void train_arm(int arm,int tasks){
    for(int t=0;t<tasks;t++){
        rs=88172645463325252ULL+7*t; build_chain(); prep();
        for(int g=0;g<8;g++){
            int a=(int)(rnd()*(N-2)); int b=a+1+(int)(rnd()*(N-a-1));
            int e; solve(a,b,-1,&e);   /* LIFO로 도출, 라벨=커널 성공/실패 */
            for(int p=0;p<SLOTS;p++) if(memo[p]!=-1){
                int d=p%(DMAX+1), ab=p/(DMAX+1), x=ab/N, y=ab%N;
                phi(x, x, y, d);   /* 특징은 분해 시점의 (a,m,b)가 필요하나 근사로 x,y 사용 */
                double s=0; for(int i=0;i<6 && ARMS[arm][i]>=0;i++) s+=W[arm][ARMS[arm][i]]*feat[ARMS[arm][i]]/1000.0;
                double pr=1.0/(1.0+exp(-s)); int ylab=memo[p]==1;
                for(int i=0;i<6 && ARMS[arm][i]>=0;i++){ int k=ARMS[arm][i];
                    W[arm][k]+=(int)((ylab-pr)*feat[k]*0.05*1000.0); }
            }
        }
    }
}
/* 0.0402 P2: 독립 오라클 — 기저 adj 에서 <=DMAX BFS 로 정답을 재계산한다.
 * 0.0401 까지는 ref=solve(a,b,-1) 즉 LIFO 자기대조였고, 이는 F5 와 동형 결함이다. */
static int p2_ground(int a,int b){
    uint64_t seen=1ULL<<a, fr=seen;
    for(int h=0;h<DMAX && fr;h++){
        uint64_t nxt=0, f=fr;
        while(f){ int v=__builtin_ctzll(f); f&=f-1; nxt|=adj[v]; }
        nxt&=~seen; seen|=nxt; fr=nxt;
    }
    return (seen>>b)&1;
}
/* 회귀 프로브용: 무한 도달 오라클(0.0400 결함 재현) */
static int p2_ground_inf(int a,int b){
    uint64_t seen=1ULL<<a, fr=seen;
    while(fr){
        uint64_t nxt=0, f=fr;
        while(f){ int v=__builtin_ctzll(f); f&=f-1; nxt|=adj[v]; }
        nxt&=~seen; if(!nxt) break; seen|=nxt; fr=nxt;
    }
    return (seen>>b)&1;
}

static int p2_cap_bound=0;   /* 오라클 캡(DMAX)이 실제로 물린 질의 수 */

static int p2_flip(int a,int b){
#ifdef ORACLE_FLIP_PCT
    /* 결정적 5% 오염: 메트릭 감도 대조 */
    unsigned h=(unsigned)(a*2654435761u+b*40503u)%100u;
    if(h<(unsigned)(ORACLE_FLIP_PCT)) return 1;
#endif
    return 0;
}

static double eval(int dom,int seeds,int arm,int *ok_out){
    double sum=0; int ok=0,tot=0;
    for(int s=0;s<seeds;s++){
        rs=88172645463325252ULL+100+s*37;
        if(dom==0) build_chain(); else if(dom==1) build_tree();
        else if(dom==2) build_grid(); else build_randdag();
        prep();
        for(int g=0;g<8;g++){
            int a=(int)(rnd()*(N-2)); int b=a+1+(int)(rnd()*(N-a-1));
            int e; int got=solve(a,b,arm,&e); sum+=e;
            /* 0.0402 P2: 정답은 독립 오라클(기저 BFS <=DMAX). LIFO 자기대조 제거. */
#ifdef ORACLE_INFINITE
            int ref=p2_ground_inf(a,b);          /* 회귀 변이: 0.0400 결함 재현 */
#else
            int ref=p2_ground(a,b);
#endif
            if(p2_ground(a,b)!=p2_ground_inf(a,b)) p2_cap_bound++;
            if(p2_flip(a,b)) ref = 1-ref;
            ok += (got==ref); tot++;
        }
    }
    *ok_out=ok*100/tot;
    return sum/(seeds*8.0);
}
int main(void){
    for(int arm=0;arm<3;arm++) train_arm(arm,10);
    const char*dn[4]={"chain","tree","grid","randdag"};
    double base[4];
    for(int d=0;d<4;d++){ int ok; base[d]=eval(d,5,-1,&ok); }
    printf("P2 baseline chain=%.1f tree=%.1f grid=%.1f randdag=%.1f\n",base[0],base[1],base[2],base[3]);
    for(int arm=0;arm<3;arm++){
        printf("P2 arm=%c",'A'+arm);
        for(int d=0;d<4;d++){ int ok; double e=eval(d,5,arm,&ok);
            printf(" | %s %.1f (%.1f%%,acc=%d%%)",dn[d],e,(base[d]-e)/base[d]*100.0,ok); }
        printf("\n");
    }
    printf("P2-CAPBOUND n=%d (<=DMAX 캡이 물린 질의 수; 0 이면 캡 미개입)\n", p2_cap_bound);
    printf("P2-SUMMARY\n");
    return 0;
}
