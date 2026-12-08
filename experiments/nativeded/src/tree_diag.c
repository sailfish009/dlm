/* 0.0392 T4 진단: 계열별 특징 활성률 + 유효 분해 비용 분산 + 특징-비용 상관.
 * 판정: CV(비용변이) 높은데 |corr| 낮으면 표현 맹점, CV 낮으면 위상 하한(학습 무의미). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 24
#define DMAX 6
#define SLOTS (N*N*(DMAX+1))
static uint64_t adj[N], desc[N], anc[N], adj2[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static double indeg[N], odeg[N], rind[N], rode[N];
static int dist[N][N];
static signed char memo[SLOTS]; static int expcnt;
static int slot(int a,int b,int d){ return (a*N+b)*(DMAX+1)+d; }
static int dfs(int a,int b,int d){
    int idx=slot(a,b,d);
    if(memo[idx]!=-1) return memo[idx];
    expcnt++;
    if(d==0){ int r=(a==b); memo[idx]=r; return r; }
    if((adj[a]>>b)&1ULL){ memo[idx]=1; return 1; }
    if(d<=1){ memo[idx]=0; return 0; }
    int d1=d/2,d2=d-d1;
    for(int m=0;m<N;m++){ if(m==a||m==b) continue;
        if(dfs(a,m,d1)&&dfs(m,b,d2)){ memo[idx]=1; return 1; } }
    memo[idx]=0; return 0;
}
static int split_cost(int a,int b,int m){
    for(int i=0;i<SLOTS;i++) memo[i]=-1;
    expcnt=0;
    int d1=DMAX/2,d2=DMAX-d1;
    dfs(a,m,d1); dfs(m,b,d2);
    return expcnt;
}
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
    for(int y=0;y<H;y++) for(int x=0;x<W;x++){
        int v=y*W+x;
        if(x+1<W) adj[v]|=1ULL<<(y*W+x+1);
        if(y+1<H) adj[v]|=1ULL<<((y+1)*W+x);
    }
}
static void build_randdag(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if(rnd()<0.18) adj[i]|=1ULL<<j;
    for(int i=0;i+1<N;i++) adj[i]|=1ULL<<(i+1);
}
static void prep(void){
    for(int i=0;i<N;i++){ desc[i]=0; anc[i]=0; indeg[i]=0; odeg[i]=__builtin_popcountll(adj[i]); }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL){ indeg[j]++; }
    for(int i=0;i<N;i++){ uint64_t seen=1ULL<<i, fr=seen;
        while(fr){ uint64_t nxt=0,f=fr; while(f){int v=__builtin_ctzll(f);f&=f-1; nxt|=adj[v];} nxt&=~seen; seen|=nxt; fr=nxt; }
        desc[i]=seen; }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((desc[i]>>j)&1ULL) anc[j]|=1ULL<<i;
    for(int i=0;i<N;i++){ uint64_t acc=0,m=adj[i];
        while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=adj[k]; } adj2[i]=acc; }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){ int ri=0,ro=0;
        for(int k=0;k<N;k++){ if(indeg[k]<indeg[i]) ri++; if(odeg[k]<odeg[i]) ro++; }
        rind[i]=ri/(double)(N-1); rode[i]=ro/(double)(N-1); }
    for(int a=0;a<N;a++) for(int b=0;b<N;b++) dist[a][b]=(a==b)?0:(((adj[a]>>b)&1ULL)?1:1000);
    for(int it=0;it<6;it++) for(int i=0;i<N;i++) for(int k=0;k<N;k++){ if(dist[i][k]>=1000) continue;
        for(int j=0;j<N;j++){ int c=dist[i][k]+dist[k][j]; if(c<dist[i][j]) dist[i][j]=c; } }
}
static double corr(double *x,double *y,int n){
    double mx=0,my=0; for(int i=0;i<n;i++){ mx+=x[i]; my+=y[i]; } mx/=n; my/=n;
    double sxy=0,sxx=0,syy=0; for(int i=0;i<n;i++){ double a=x[i]-mx,b=y[i]-my; sxy+=a*b; sxx+=a*a; syy+=b*b; }
    if(sxx<=0||syy<=0) return 0;
    return sxy/sqrt(sxx*syy);
}
static void emit(const char*path){
    rs=88172645463325252ULL; build_randdag(); prep();
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: tree_diag.c --emit\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps 0)\n",N,N);
    fprintf(f,"(define sc-edges (list");
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL) fprintf(f," (list %d %d)",i,j);
    fprintf(f,"))\n(define sc-S (list))\n(define dg-qs (list");
    int made=0;
    for(int a=0;a<N && made<20;a++){
        uint64_t reachable = desc[a] & ~(1ULL<<a);
        for(int b=0;b<N && made<20;b++){
            if(!((reachable>>b)&1ULL)) continue;
            int cnt=0;
            for(int m=0;m<N;m++){ if(m==a||m==b) continue;
                int d1=dist[a][m], d2=dist[m][b];
                if(d1<1000&&d2<1000&&d1+d2==dist[a][b]) cnt++; }
            fprintf(f," (list %d %d %d)",a,b,cnt); made++;
        }
    }
    fprintf(f,"))\n");
    fclose(f);
    printf("DIAG-EMIT\n");
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){ emit(argv[2]); return 0; }
    const char*dn[4]={"chain","tree","grid","randdag"};
    for(int d=0;d<4;d++){
        double hit2=0,hite=0,cvsum=0,splitn=0; int cnt=0;
        double fx[4096],fy[4096]; int nf=0;
        for(int s=0;s<5;s++){
            rs=88172645463325252ULL+100+s*37;
            if(d==0) build_chain(); else if(d==1) build_tree(); else if(d==2) build_grid(); else build_randdag();
            prep();
            for(int g=0;g<40;g++){
                int a=(int)(rnd()*N);
                /* 도달 가능한 b를 균등 샘플 (트리 커버리지 확보) */
                uint64_t reachable = desc[a] & ~(1ULL<<a);
                int cand[N], nc2=0;
                for(int v=0;v<N;v++) if((reachable>>v)&1ULL) cand[nc2++]=v;
                if(nc2==0) continue;
                int b=cand[(int)(rnd()*nc2)];
                if(dist[a][b]>=1000) continue;
                double cost[N]; int valid=0; int mh=0, me=0;
                for(int m=0;m<N;m++){
                    if(m==a||m==b) continue;
                    int d1=dist[a][m], d2=dist[m][b];
                    if(d1>=1000||d2>=1000) continue;
                    if(((adj2[a]>>m)&1ULL)||((adj2[m]>>b)&1ULL)) mh++;
                    if(((adj[a]>>m)&1ULL)||((adj[m]>>b)&1ULL)) me++;
                    if(d1+d2==dist[a][b]){
                        cost[valid]=(double)split_cost(a,b,m);
                        valid++;
                    }
                }
                if(valid<2) continue;
                double mu=0; for(int i=0;i<valid;i++) mu+=cost[i]; mu/=valid;
                double var=0; for(int i=0;i<valid;i++){ double t=cost[i]-mu; var+=t*t; } var/=valid;
                double cv=sqrt(var)/(mu>0?mu:1);
                cvsum+=cv; splitn+=valid; hit2+=mh/(double)N; hite+=me/(double)N; cnt++;
                /* 특징-비용 상관(개별 특징 최대 |r|) */
                for(int m=0;m<N;m++){ if(m==a||m==b) continue;
                    int d1=dist[a][m], d2=dist[m][b];
                    if(d1>=1000||d2>=1000||d1+d2!=dist[a][b]) continue;
                    if(nf<4096){ fx[nf]=rind[m]+rode[m]; fy[nf]=-(double)split_cost(a,b,m); nf++; } }
            }
        }
        double r = (nf>2)?corr(fx,fy,nf):0;
        printf("DIAG %s goals=%d 2hop_hit=%.3f edge_hit=%.3f cv=%.3f splits=%.1f corr_rank_cost=%.3f\n",
               dn[d],cnt,hit2/cnt,hite/cnt,cvsum/cnt,splitn/cnt,r);
    }
    printf("DIAG-SUMMARY\n");
    return 0;
}
