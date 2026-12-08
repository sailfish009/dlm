/* 0.0378 식별 엄밀화: 참값 emit 없이 3치 출력(확정/미결정/모순).
 * n=48 DAG, 차단 |S|=k∈{2,3}, 관측 60, 잡음 0/5/10%. C only → LLVM IR. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <math.h>
#define N 64
static int n = 48;
static uint64_t adj[N];
static uint64_t rs = 88172645463325252ULL;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static int bcount(uint64_t x){ int c=0; while(x){x&=x-1;c++;} return c; }

static void build(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<n;i++) adj[i]|=1ULL<<(i+1);
    for(int i=0;i<n;i+=5) if(i+3<n) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<n;i+=7) if(i+5<n) adj[i]|=1ULL<<(i+5);
}
static void reach_all(uint64_t S, uint64_t *R){
    for(int s=0;s<n;s++){
        uint64_t seen=1ULL<<s, fr=seen;
        while(fr){
            uint64_t nxt=0, f=fr;
            while(f){ int v=__builtin_ctzll(f); f&=f-1; if((S>>v)&1) continue; nxt|=adj[v]; }
            nxt&=~seen; seen|=nxt; fr=nxt;
        }
        R[s]=seen;
    }
}

typedef struct { int a,b,y; } Obs;
static Obs obs[128]; static int nobs=100;
static void make_obs(uint64_t S,int noise_pct){
    uint64_t R[N]; reach_all(S,R);
    for(int k=0;k<nobs;k++){
        int a=(int)(rnd()*(n-1)); int b=a+1+(int)(rnd()*(n-a-1));
        int y=(R[a]>>b)&1;
        if(noise_pct && (int)(rnd()*100)<noise_pct) y=!y;
        obs[k].a=a; obs[k].b=b; obs[k].y=y;
    }
}
static int errs(uint64_t S){
    uint64_t R[N]; reach_all(S,R); int e=0;
    for(int k=0;k<nobs;k++) if(((R[obs[k].a]>>obs[k].b)&1)!=obs[k].y) e++;
    return e;
}
/* 3치 판정: |V| (ε 허용 일관 가설 수), 첫 가설 */
static int classify(int k,int eps,uint64_t *first,long *vcnt,int margin){
    long v=0; uint64_t f=0; int min1=1<<30,min2=1<<30,cnt1=0;
    if(k==2){
        for(int p=0;p<n;p++) for(int q=p+1;q<n;q++){
            uint64_t S=(1ULL<<p)|(1ULL<<q);
            int e=errs(S);
            if(e<=eps){ v++; if(!f) f=S;
                if(e<min1){min2=min1;min1=e;cnt1=1;} else if(e==min1) cnt1++; else if(e<min2) min2=e; }
        }
    } else {
        for(int p=0;p<n;p++) for(int q=p+1;q<n;q++) for(int r=q+1;r<n;r++){
            uint64_t S=(1ULL<<p)|(1ULL<<q)|(1ULL<<r);
            int e=errs(S);
            if(e<=eps){ v++; if(!f) f=S;
                if(e<min1){min2=min1;min1=e;cnt1=1;} else if(e==min1) cnt1++; else if(e<min2) min2=e; }
        }
    }
    *vcnt=v; *first=f;
    if(v==0) return 0;                       /* 설명 불가(불일치) */
    if(cnt1==1 && (min1==0 || min2-min1>=margin)) return 1;   /* 확정(마진 조건) */
    return 2;                                 /* 미결정 */
}
static void emit(const char*path,uint64_t S,int k,int eps){
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: idf.c --emit\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps %d)\n(define sc-k %d)\n",n,n,eps,k);
    fprintf(f,"(define sc-edges (list");
    for(int i=0;i<n;i++) for(int j=0;j<n;j++) if((adj[i]>>j)&1ULL) fprintf(f," (list %d %d)",i,j);
    fprintf(f,"))\n(define sc-obs (list");
    for(int i=0;i<nobs;i++) fprintf(f," (list %d %d %d)",obs[i].a,obs[i].b,obs[i].y);
    fprintf(f,"))\n(define sc-S (list");
    for(int i=0;i<n;i++) if((S>>i)&1ULL) fprintf(f," %d",i);
    fprintf(f,"))\n");
    fclose(f);
}
int main(int argc,char**argv){
    build();
    if(argc>=3 && strcmp(argv[1],"--emit")==0){
        /* 확정 사례 하나를 픽스처로 방출 */
        rs=88172645463325252ULL;
        uint64_t S=(1ULL<<(n/3))|(1ULL<<(2*n/3));
        make_obs(S,0);
        uint64_t f; long v; classify(2,0,&f,&v,2);
        emit(argv[2],f,2,0);
        printf("IDF-EMIT k=2 eps=0\n");
        return 0;
    }
    int seeds=5;
    for(int k=2;k<=3;k++){
        for(int np=0;np<=10;np+=5){
            int eps = (np==0)?0:((np==5)?6:12);
            int conf=0, wrong=0, contra=0; long undet=0;
            for(int s=0;s<seeds;s++){
                rs=88172645463325252ULL + 1000*s;
                uint64_t S=0; int picked=0;
                while(picked<k){ int v=(int)(rnd()*n); if(!((S>>v)&1)){ S|=1ULL<<v; picked++; } }
                make_obs(S,np);
                uint64_t f; long v; int st=classify(k,eps,&f,&v,2);
                if(st==1){ conf++; if(f!=S) wrong++; }
                else if(st==0) contra++;
                else undet += v;
            }
            printf("IDF k=%d noise=%d%% eps=%d confirmed=%d/%d false_confirm=%d inconsistent=%d ambiguous_avg=%.1f\n",
                   k,np,eps,conf,seeds,wrong,contra,(double)undet/((seeds-conf-contra)>0?(seeds-conf-contra):1));
        }
    }
    /* 능동 + 베이즈 사후(k=2): 경성 ε 필터 대신 우도 가중. 0.0370의 C/IR 이관. */
    for(int np=0;np<=5;np+=5){
        int conf=0,wrong=0,inc=0; int used_q=0; double eta = np?0.05:0.0;
        for(int s=0;s<seeds;s++){
            rs=88172645463325252ULL+1000*s;
            uint64_t S=(1ULL<<(n/3))|(1ULL<<(2*n/3));
            static uint64_t cache[2048][N]; static int ca[2048],cb[2048]; int nc=0;
            for(int p2=0;p2<n;p2++) for(int q2=p2+1;q2<n;q2++){
                cache[nc][0]=0; uint64_t SS=(1ULL<<p2)|(1ULL<<q2); reach_all(SS,cache[nc]); ca[nc]=p2; cb[nc]=q2; nc++;
            }
            uint64_t Rt[N]; reach_all(S,Rt);
            static double lw[2048]; for(int i=0;i<nc;i++) lw[i]=0.0;
            int qs=0, done=0;
            while(!done && qs<100){
                /* 후보 200개 중 엔트로피 최대 질의 */
                int bestq=-1; double bestH=-1;
                double mxl=lw[0]; for(int i=1;i<nc;i++) if(lw[i]>mxl) mxl=lw[i];
                static double ww[2048]; double Zl=0.0;
                for(int i=0;i<nc;i++){ ww[i]=exp(lw[i]-mxl); Zl+=ww[i]; }
                for(int i=0;i<nc;i++) ww[i]/=Zl;
                for(int t2=0;t2<200;t2++){
                    int a=(int)(rnd()*(n-1)), b=a+1+(int)(rnd()*(n-a-1));
                    double py=0.0; for(int i=0;i<nc;i++) if((cache[i][a]>>b)&1) py+=ww[i];
                    double H = (py<=1e-12||py>=1-1e-12)?0.0:-(py*log(py)+(1-py)*log(1-py));
                    if(H>bestH){bestH=H;bestq=a*1000+b;}
                }
                if(bestq<0 || bestH<=0) break;
                int a=bestq/1000,b=bestq%1000;
                int y=(Rt[a]>>b)&1; if(np && (int)(rnd()*100)<np) y=!y;
                double mx=-1e18;
                for(int i=0;i<nc;i++){
                    int pred=(cache[i][a]>>b)&1;
                    lw[i] += log((pred==y)?(1.0-eta):(eta>0?eta:1e-9));
                    if(lw[i]>mx) mx=lw[i];
                }
                double Z=0.0; for(int i=0;i<nc;i++) Z+=exp(lw[i]-mx);
                double wmax=exp(0.0)/Z;   /* 최대 후보의 정규화 사후 */
                if(wmax>=0.95) done=1;
                qs++;
            }
            /* 최대 사후 후보 */
            int bi=0; for(int i=1;i<nc;i++) if(lw[i]>lw[bi]) bi=i;
            /* 사후 확인 */
            {
                double mx=lw[bi], Z=0.0; for(int i=0;i<nc;i++) Z+=exp(lw[i]-mx);
                double pm=1.0/Z;
                uint64_t bestS=(1ULL<<ca[bi])|(1ULL<<cb[bi]);
                if(pm>=0.95){ conf++; if(bestS!=S) wrong++; }
                else inc++;
            }
            used_q+=qs;
        }
        printf("IDF-ACTIVE-BAYES k=2 noise=%d%% confirmed=%d/%d false_confirm=%d undetermined=%d queries_avg=%.0f\n",
               np,conf,seeds,wrong,inc,(double)used_q/seeds);
    }
    printf("IDF-SUMMARY\n");
    return 0;
}
