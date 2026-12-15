/* theory.c — [A] 명제 규칙 그래프 픽스처 + 기호 커널 + KBANN 컴파일 (0438 좌표 계승).
 * 구조: u0=AND(x0,x1,x2) u1=OR(x3,x4) u2=2of3(x5,x6,x7) u3=AND(x8,¬x9) goal=2of4(u0..u3).
 * 참값 = clean 이론 기호 판정. 오염 = 리터럴 극성 p=0.3 반전(비공허 보장). PREREG 0439. */
#include <stdio.h>
#include <string.h>
#include <math.h>
#include "net.h"
long kops = 0, nops = 0;
Theory CLEAN = { {1,1,1,1,1,1,1,1,1,-1,1,1,1,1} };
const int A[NU][MAXANT] = { {0,1,2,0},{3,4,0,0},{5,6,7,0},{8,9,0,0},{10,11,12,13} };
const int NANT[NU] = {3,2,3,2,4};
const int RTYPE[NU] = {0,1,2,0,2};   /* 0=AND 1=OR 2=MOFN */
const int RM[NU] = {0,0,2,0,2};
static uint64_t rs = 1;
static uint64_t rnd(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static int src_of(int u, int j){ return u < 4 ? A[u][j] : NV + j; }
int sym_eval(const Theory *t, const int *x){
    int val[NV+NU];
    for (int i=0;i<NV;i++) val[i]=x[i];
    for (int u=0;u<NU;u++){
        int cnt=0, all=1, any=0;
        for (int j=0;j<NANT[u];j++){
            int a=A[u][j]; kops++;
            int v=val[src_of(u,j)];
            int lv = t->pol[a]>0 ? v : !v;
            cnt+=lv; all &= lv; any |= lv;
        }
        int out = RTYPE[u]==0 ? all : (RTYPE[u]==1 ? any : (cnt>=RM[u]));
        if (u<4) val[NV+u]=out; else return out;
    }
    return 0;
}
int theory_err(const Theory *t, const Example *ex, int n){
    int e=0; for (int i=0;i<n;i++) if (sym_eval(t,ex[i].x)!=ex[i].label) e++;
    return e;
}
void fixture(int seed, Theory *contam, Example *tr, Example *te, int *nflip){
    rs = 0x9E3779B97F4A7C15ULL ^ ((uint64_t)seed*2654435761u);
    *contam = CLEAN; *nflip = 0;
    for (int a=0;a<NA;a++) if ((rnd()%100)<30){ contam->pol[a] = -contam->pol[a]; (*nflip)++; }
    if (*nflip==0){ int a=(int)(rnd()%NA); contam->pol[a]=-contam->pol[a]; *nflip=1; }
    for (int i=0;i<NTRAIN+NTEST;i++){
        Example *ex = i<NTRAIN ? &tr[i] : &te[i-NTRAIN];
        for (int v=0;v<NV;v++) ex->x[v]=(int)(rnd()%2);
        ex->label = sym_eval(&CLEAN, ex->x);
    }
}
void compile(const Theory *t, Net *n){
    memset(n,0,sizeof *n);
    for (int u=0;u<NU;u++){
        int ng=0;
        for (int j=0;j<NANT[u];j++){
            int a=A[u][j];
            n->w[u][j] = t->pol[a]>0 ? OMEGA : -OMEGA;
            if (t->pol[a]<0) ng++;
        }
        double th = RTYPE[u]==0 ? NANT[u] : (RTYPE[u]==1 ? 1.0 : RM[u]);
        n->b[u] = -(th-0.5)*OMEGA + ng*OMEGA;
    }
}
double sigmoid(double z){ return 1.0/(1.0+exp(-z)); }
int net_forward(const Net *n, const int *x, double *conf, double *z){
    for (int u=0;u<NU;u++){
        double s=n->b[u];
        for (int j=0;j<NANT[u];j++){
            double a = u<4 ? (double)x[src_of(u,j)] : conf[j];
            s += n->w[u][j]*a; nops++;
        }
        z[u]=s; conf[u]=sigmoid(s);
    }
    return conf[NU-1]>=0.5;
}
static void ant_pos(int a, int *u, int *j){
    for (int v=0;v<NU;v++) for (int k=0;k<NANT[v];k++) if (A[v][k]==a){ *u=v; *j=k; return; }
    *u=0; *j=0;
}
Theory extract(const Net *n, const Theory *base){
    Theory t = *base;
    for (int a=0;a<NA;a++){
        int u,j; ant_pos(a,&u,&j);
        double w = n->w[u][j];
        if (w > DEAD) t.pol[a]=1; else if (w < -DEAD) t.pol[a]=-1;
    }
    return t;
}
double weight_of(const Net *n, int a){ int u,j; ant_pos(a,&u,&j); return n->w[u][j]; }
int compile_exact(const Theory *t){
    Net n; compile(t,&n);
    for (int m=0;m<(1<<NV);m++){
        int x[NV]; for (int v=0;v<NV;v++) x[v]=(m>>v)&1;
        double conf[NU],z[NU];
        if (net_forward(&n,x,conf,z) != sym_eval(t,x)) return 0;
    }
    return 1;
}
/* 0442 주지표: 1024입력 전수 함수오차 (추정량 불변). t 또는 망 분류 vs CLEAN 참값. */
int func_diff_theory(const Theory *t){
    int d=0;
    for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1;
        if (sym_eval(t,x)!=sym_eval(&CLEAN,x)) d++; }
    return d;
}
int func_diff_net(const Net *n){
    int d=0;
    for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1;
        double conf[NU],z[NU];
        if (net_forward(n,x,conf,z)!=sym_eval(&CLEAN,x)) d++; }
    return d;
}
/* [A] 기저 구조 카운트(보조): 순수리/총복원/훼손/철회 */
void basis_stats(const Theory *b, const Theory *contam, ArmOut *o){
    int rep=0, hm=0, nfl=0, ret=0;
    for (int a=0;a<NA;a++){
        if (contam->pol[a]!=CLEAN.pol[a]){ nfl++; if (b->pol[a]==CLEAN.pol[a]) rep++; }
        else if (b->pol[a]!=CLEAN.pol[a]) hm++;
        if (b->pol[a]!=contam->pol[a]) ret++;
    }
    o->restored=rep; o->harmed=hm; o->nflip=nfl; o->retracts=ret;
    o->net_brepair  = nfl ? (double)(rep-hm)/nfl : 0.0;
    o->gross_brepair= nfl ? (double)rep/nfl : 0.0;
}

/* ===== 0443 추출 연산자 variants (E0=extract 데드존 기준) ===== */
static Theory extract_tau(const Net *n, const Theory *base, double tau){
    Theory t=*base;
    for (int a=0;a<NA;a++){ int u,j; ant_pos(a,&u,&j); double w=n->w[u][j];
        if (w>tau) t.pol[a]=1; else if (w<-tau) t.pol[a]=-1; }
    return t;
}
static int flips_from(const Theory *t, const Theory *base){
    int f=0; for(int a=0;a<NA;a++) if(t->pol[a]!=base->pol[a]) f++; return f;
}
/* E1: 다중 데드존 후보 → 훈련오차 최소, 동률 시 개정수 최소 (라벨만) */
Theory extract_multi_train(const Net *n, const Theory *base, const Example *tr, int nt){
    static const double taus[7]={0.05,0.1,0.2,0.4,0.8,1.6,3.2};
    Theory best=extract(n,base); int be=theory_err(&best,tr,nt), bf=flips_from(&best,base);
    for (int k=0;k<7;k++){ Theory t=extract_tau(n,base,taus[k]); int e=theory_err(&t,tr,nt), f=flips_from(&t,base);
        if (e<be || (e==be && f<bf)){ best=t; be=e; bf=f; } }
    return best;
}
/* E2: 다중 데드존 후보 → 망(1024입력) 일치 최대, 동률 시 개정수 최소 (라벨 미사용) */
Theory extract_multi_agree(const Net *n, const Theory *base){
    static const double taus[7]={0.05,0.1,0.2,0.4,0.8,1.6,3.2};
    int neto[1<<NV];
    for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1; double c[NU],z[NU]; neto[m]=net_forward(n,x,c,z); }
    Theory best=extract(n,base); int bd=1<<30, bf=flips_from(&best,base);
    for (int k=0;k<7;k++){ Theory t=extract_tau(n,base,taus[k]); int d=0;
        for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1; if(sym_eval(&t,x)!=neto[m]) d++; }
        int f=flips_from(&t,base);
        if (d<bd || (d==bd && f<bf)){ best=t; bd=d; bf=f; } }
    return best;
}
/* E3: 데드존 기저에서 |w| 오름차순 그리디 flip, 훈련오차 감소만 수용 */
Theory extract_greedy_train(const Net *n, const Theory *base, const Example *tr, int nt){
    Theory t=extract(n,base); int e=theory_err(&t,tr,nt);
    int order[NA]; for(int a=0;a<NA;a++) order[a]=a;
    for(int a=0;a<NA;a++) for(int b=a+1;b<NA;b++){
        int ua,ja,ub,jb; ant_pos(order[a],&ua,&ja); ant_pos(order[b],&ub,&jb);
        if (fabs(n->w[ub][jb])<fabs(n->w[ua][ja])){ int tmp=order[a]; order[a]=order[b]; order[b]=tmp; } }
    for (int pass=0; pass<4; pass++){ int improved=0;
        for (int k=0;k<NA;k++){ int a=order[k]; t.pol[a]=-t.pol[a]; int e2=theory_err(&t,tr,nt);
            if (e2<e){ e=e2; improved=1; } else t.pol[a]=-t.pol[a]; }
        if (!improved) break; }
    return t;
}
/* E4: 데드존 기저에서 그리디 flip, 망(1024입력) 일치 증가만 수용 (라벨 미사용) */
Theory extract_greedy_agree(const Net *n, const Theory *base){
    Theory t=extract(n,base);
    int neto[1<<NV];
    for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1; double c[NU],z[NU]; neto[m]=net_forward(n,x,c,z); }
    int d=0; for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1; if(sym_eval(&t,x)!=neto[m]) d++; }
    int order[NA]; for(int a=0;a<NA;a++) order[a]=a;
    for(int a=0;a<NA;a++) for(int b=a+1;b<NA;b++){
        int ua,ja,ub,jb; ant_pos(order[a],&ua,&ja); ant_pos(order[b],&ub,&jb);
        if (fabs(n->w[ub][jb])<fabs(n->w[ua][ja])){ int tmp=order[a]; order[a]=order[b]; order[b]=tmp; } }
    for (int pass=0; pass<4; pass++){ int improved=0;
        for (int k=0;k<NA;k++){ int a=order[k]; t.pol[a]=-t.pol[a]; int d2=0;
            for (int m=0;m<(1<<NV);m++){ int x[NV]; for(int v=0;v<NV;v++) x[v]=(m>>v)&1; if(sym_eval(&t,x)!=neto[m]) d2++; }
            if (d2<d){ d=d2; improved=1; } else t.pol[a]=-t.pol[a]; }
        if (!improved) break; }
    return t;
}

/* E5: 망 무시 — contam에서 시작해 훈련라벨 오차 그리디 최소화 (순수 감독 이론 적합) */
Theory extract_greedy_base(const Theory *base, const Example *tr, int nt){
    Theory t=*base; int e=theory_err(&t,tr,nt);
    for (int pass=0; pass<4; pass++){ int improved=0;
        for (int a=0;a<NA;a++){ t.pol[a]=-t.pol[a]; int e2=theory_err(&t,tr,nt);
            if (e2<e){ e=e2; improved=1; } else t.pol[a]=-t.pol[a]; }
        if (!improved) break; }
    return t;
}
