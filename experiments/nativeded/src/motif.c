/* 0.0397 M1 모티프 센서서스: 유효 분해 (a,m,b)의 서명 분포.
 * 측정: 고유 서명 수, 95% 커버리지 k, 엔트로피. 판정: k<=12 천장 / k>=25 결핍. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 24
#define NS 8192
static uint64_t adj[N], adj2[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static double indeg[N], odeg[N], rind[N], rode[N];
static int dist[N][N];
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
    memset(adj,0,sizeof adj); int W=6,H=N/W;
    for(int y=0;y<H;y++) for(int x=0;x<W;x++){ int v=y*W+x;
        if(x+1<W) adj[v]|=1ULL<<(y*W+x+1);
        if(y+1<H) adj[v]|=1ULL<<((y+1)*W+x); }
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
    for(int a=0;a<N;a++) for(int b=0;b<N;b++) dist[a][b]=(a==b)?0:(((adj[a]>>b)&1ULL)?1:1000);
    for(int it=0;it<6;it++) for(int i=0;i<N;i++) for(int k=0;k<N;k++){ if(dist[i][k]>=1000) continue;
        for(int j=0;j<N;j++){ int c=dist[i][k]+dist[k][j]; if(c<dist[i][j]) dist[i][j]=c; } }
}
static int sig_key(int a,int m,int b){
    int s=0;
    if((adj[a]>>m)&1ULL) s|=1;
    if((adj[m]>>b)&1ULL) s|=2;
    if((adj2[a]>>m)&1ULL) s|=4;
    if((adj2[m]>>b)&1ULL) s|=8;
    int d1=dist[a][m], d2=dist[m][b];
    int c1=(d1<=1)?0:((d1<=2)?1:((d1<=4)?2:3));
    int c2=(d2<=1)?0:((d2<=2)?1:((d2<=4)?2:3));
    s|=c1<<4; s|=c2<<6;
    int r1=(int)(rind[m]*4); if(r1>3) r1=3;
    int r2=(int)(rode[m]*4); if(r2>3) r2=3;
    s|=r1<<8; s|=r2<<10;
    return s;
}
static int cmp(const void*x,const void*y){ int a=*(const int*)x,b=*(const int*)y; return b-a; }
static void emit(const char*path){
    rs=88172645463325252ULL; build_randdag(); prep();
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: motif.c --emit\n(define ms-keys (list");
    int made=0;
    for(int g=0;g<400 && made<200;g++){
        int a=(int)(rnd()*N);
        int cand[N],nc=0;
        for(int v=0;v<N;v++) if(((adj[a]>>v)&1ULL)||((adj2[a]>>v)&1ULL)) cand[nc++]=v;
        if(nc<2) continue;
        int b=cand[(int)(rnd()*nc)];
        if(dist[a][b]>=1000) continue;
        int m=cand[(int)(rnd()*nc)];
        if(m==a||m==b) continue;
        int d1=dist[a][m], d2=dist[m][b];
        if(d1>=1000||d2>=1000||d1+d2!=dist[a][b]) continue;
        fprintf(f," %d",sig_key(a,m,b)); made++;
    }
    fprintf(f,"))\n");
    fclose(f);
    printf("MOTIF-EMIT keys=%d\n",made);
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){ emit(argv[2]); return 0; }
    const char*dn[4]={"chain","tree","grid","randdag"};
    for(int d=0;d<4;d++){
        int hist[NS]; memset(hist,0,sizeof hist);
        int samples=0;
        for(int s=0;s<20;s++){
            rs=88172645463325252ULL+37*s;
            if(d==0) build_chain(); else if(d==1) build_tree(); else if(d==2) build_grid(); else build_randdag();
            prep();
            for(int g=0;g<200;g++){
                int a=(int)(rnd()*N);
                uint64_t reach=adj2[a]&~(1ULL<<a);
                int cand[N],nc=0;
                for(int v=0;v<N;v++) if(((adj[a]>>v)&1ULL)||((adj2[a]>>v)&1ULL)) cand[nc++]=v;
                if(nc<2) continue;
                int b=cand[(int)(rnd()*nc)];
                if(dist[a][b]>=1000) continue;
                int m=cand[(int)(rnd()*nc)];
                if(m==a||m==b) continue;
                int d1=dist[a][m], d2=dist[m][b];
                if(d1>=1000||d2>=1000||d1+d2!=dist[a][b]) continue;
                int k=sig_key(a,m,b); hist[k]++; samples++;
            }
        }
        int distinct=0; int total=samples;
        for(int k=0;k<NS;k++) if(hist[k]) distinct++;
        int *v=malloc(sizeof(int)*distinct); int t=0;
        for(int k=0;k<NS;k++) if(hist[k]) v[t++]=hist[k];
        qsort(v,distinct,sizeof(int),cmp);
        int cov=0, k95=0;
        for(int i=0;i<distinct;i++){ cov+=v[i]; k95++; if(cov*100>=total*95) break; }
        double H=0; for(int i=0;i<distinct;i++){ double p=v[i]/(double)total; H-=p*log2(p); }
        printf("MOTIF %s samples=%d distinct=%d k95=%d entropy=%.2f\n",dn[d],total,distinct,k95,H);
        free(v);
    }
    printf("MOTIF-SUMMARY\n");
    return 0;
}
