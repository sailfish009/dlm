/* learn.c — [A] 7팔 구조 연산자 ablation. 처리 alc_struct 대 독립금지 통제군(no_gate/no_recompile/
 * no_batch/no_polarity) 대 frozen 대 bp참고. 통제군은 기계장치 공유, 금지 항목만 상이(F1 재발 방지).
 * 주지표 = 커밋 기저 순수리(net_basis_repair). 회계 보존 cand=wcommit+rej_sym+rej_net. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "net.h"
static double src_val(int u, int j, const int *x, const double *conf){
    return u<4 ? (double)x[A[u][j]] : conf[j];
}
static int accuracy(const Net *net, const Example *ex, int cnt){
    int c=0;
    for (int i=0;i<cnt;i++){ double conf[NU],z[NU];
        if (net_forward(net,ex[i].x,conf,z)==ex[i].label) c++; }
    return c;
}
static void bp_grad(const Net *n, const Example *ex, double gw[NU][MAXANT], double gb[NU]){
    double conf[NU],z[NU]; net_forward(n,ex->x,conf,z);
    double g4 = conf[NU-1] - ex->label;
    memset(gw,0,sizeof(double)*NU*MAXANT); memset(gb,0,sizeof(double)*NU);
    for (int j=0;j<NANT[NU-1];j++){ gw[NU-1][j]=g4*conf[j]; nops++; }
    gb[NU-1]=g4;
    for (int u=0;u<4;u++){
        double gu = g4*n->w[NU-1][u]*conf[u]*(1.0-conf[u]);
        for (int j=0;j<NANT[u];j++){ gw[u][j]=gu*src_val(u,j,ex->x,conf); nops++; }
        gb[u]=gu;
    }
}
/* 타깃 배분 구조 연산자. blame_consist=1(사실정합): 위반 유닛 우선, |z| 내림차순(큰 잘못된 기여 표적).
 * blame_consist=0(margin-min, 0437 원형): |z| 오름차순(작은 마진 우선 — 오염 리터럴 회피 경향).
 * use_pol=0이면 전 리터럴 +1 요구(극성blind 결함 통제군). */
static void assign_targets(const double *conf, const double *z, int label, const int *pol, int *target, int use_pol, int blame_consist){
    for (int u=0;u<NU;u++) target[u]=-1;
    target[NU-1]=label;
    int dec[NU]; for (int u=0;u<NU;u++) dec[u]=conf[u]>=0.5;
    int sat[4], s=0;
    for (int u=0;u<4;u++){ int p = use_pol ? pol[NV+u] : 1; sat[u]=(dec[u]==(p>0)); s+=sat[u]; }
    int need = label==1 ? RM[NU-1]-s : s-(RM[NU-1]-1);
    if (need<=0) return;
    int order[4]={0,1,2,3};
    int viol[4]; for(int u=0;u<4;u++) viol[u]= (label==1) ? !sat[u] : sat[u];
    for (int a=0;a<4;a++) for (int b=a+1;b<4;b++){
        int ua=order[a], ub=order[b], swap;
        if (blame_consist) swap = (viol[ub]>viol[ua]) || (viol[ub]==viol[ua] && fabs(z[ub])>fabs(z[ua]));
        else swap = fabs(z[ub])<fabs(z[ua]);
        if (swap){ int t=order[a]; order[a]=order[b]; order[b]=t; }
    }
    int done=0;
    for (int k=0;k<4 && done<need;k++){
        int u=order[k]; int p = use_pol ? pol[NV+u] : 1;
        if (label==1 && !sat[u]){ target[u]= p>0 ? 1 : 0; done++; }
        else if (label==0 && sat[u]){ target[u]= p>0 ? 0 : 1; done++; }
    }
}
static int batch_delta(Net *cand, const Example *tr, const Theory *base, int use_pol, int blame_consist, int nfit, ArmOut *o){
    double dw[NU][MAXANT], db[NU]; int cnt[NU];
    memset(dw,0,sizeof dw); memset(db,0,sizeof db); memset(cnt,0,sizeof cnt);
    int nerr=0;
    for (int i=0;i<nfit;i++){
        double conf[NU],z[NU];
        if (net_forward(cand,tr[i].x,conf,z)==tr[i].label) continue;
        nerr++;
        int target[NU]; assign_targets(conf,z,tr[i].label,base->pol,target,use_pol,blame_consist);
        for (int u=0;u<NU;u++){
            if (target[u]<0 || (conf[u]>=0.5)==(target[u]==1)) continue;
            double d = target[u]-conf[u];
            for (int j=0;j<NANT[u];j++){ dw[u][j]+=d*src_val(u,j,tr[i].x,conf); nops++; }
            db[u]+=d; cnt[u]++;
        }
    }
    if (nerr==0) return 0;
    for (int u=0;u<NU;u++) if (cnt[u]>0){
        double sc = ETA/cnt[u];
        for (int j=0;j<NANT[u];j++) cand->w[u][j]+=sc*dw[u][j];
        cand->b[u]+=sc*db[u]; o->steps++;
    }
    return nerr;
}
/* 0442: 2×2 요인 분해 — {국소신용, BP신용} × {자유추출, 커널admission+재컴파일}
 * 0=local_free 1=local_kernel 2=bp_free 3=bp_kernel 4=init_frozen
 * 주지표 fd(basis,CLEAN) 1024입력 전수 함수오차(추정량 불변). fd(net,CLEAN) 병기→추출손실 분리. */
/* per-flip 영수증: 각 커밋 flip a가 필수인가 = 체인[k]에서 a를 이전 값으로 되돌리면 train_err 증가. */
/* G-GRAD: 해석 그래디언트 vs 중심유한차분 */
static double loss(const Net *net, const Example *ex, int cnt){
    double L=0; for (int i=0;i<cnt;i++){ double conf[NU],z[NU]; net_forward(net,ex[i].x,conf,z);
        double c=conf[NU-1]; if(c<1e-12)c=1e-12; if(c>1-1e-12)c=1-1e-12;
        L+= -(ex[i].label*log(c)+(1-ex[i].label)*log(1-c)); } return L/cnt;
}
int gradcheck(void){
    uint64_t grs=0x2545F4914F6CDD1DULL; Net n; memset(&n,0,sizeof n);
    for (int u=0;u<NU;u++){ for (int j=0;j<NANT[u];j++){ grs^=grs<<13; grs^=grs>>7; grs^=grs<<17; n.w[u][j]=((double)(grs%1000)/500.0-1.0); }
        grs^=grs<<13; grs^=grs>>7; grs^=grs<<17; n.b[u]=((double)(grs%1000)/500.0-1.0); }
    Example ex[4]; for (int i=0;i<4;i++){ for (int v=0;v<NV;v++){ grs^=grs<<13; grs^=grs>>7; grs^=grs<<17; ex[i].x[v]=(int)(grs%2); }
        grs^=grs<<13; grs^=grs>>7; grs^=grs<<17; ex[i].label=(int)(grs%2); }
    double gw[NU][MAXANT],gb[NU],aw[NU][MAXANT],ab[NU]; memset(aw,0,sizeof aw); memset(ab,0,sizeof ab);
    for (int i=0;i<4;i++){ bp_grad(&n,&ex[i],gw,gb);
        for (int u=0;u<NU;u++){ for (int j=0;j<NANT[u];j++) aw[u][j]+=gw[u][j]/4; ab[u]+=gb[u]/4; } }
    double maxrel=0; const double eps=1e-6;
    for (int u=0;u<NU;u++) for (int j=0;j<=NANT[u];j++){
        double *p=j<NANT[u]?&n.w[u][j]:&n.b[u]; double a=j<NANT[u]?aw[u][j]:ab[u]; double save=*p;
        *p=save+eps; double lp=loss(&n,ex,4); *p=save-eps; double lm=loss(&n,ex,4); *p=save;
        double fd=(lp-lm)/(2*eps); double rel=fabs(a-fd)/(fabs(fd)+1e-8); if(rel>maxrel)maxrel=rel;
    }
    printf("G-GRAD max_rel=%.3e %s\n", maxrel, maxrel<1e-5?"PASS":"FAIL");
    return maxrel<1e-5;
}

/* 0443: 훈련 래퍼(추출 연산자 실험용 — 신용 고정) */
/* 훈련 레버(기본 0 = 0443-0451 과 완전 동일). WD=가중치 감쇠, MOM=모멘텀. */
void bp_train(Net *n, const Example *tr){
    const char *ew=getenv("WD"), *em=getenv("MOM");
    double wd = ew?atof(ew):0.0, mom = em?atof(em):0.0;
    Net vel; memset(&vel,0,sizeof vel);
    for (int e=0;e<EPOCHS;e++) for (int i=0;i<NTRAIN;i++){
        double gw[NU][MAXANT],gb[NU]; bp_grad(n,&tr[i],gw,gb);
        for (int u=0;u<NU;u++){
            for (int j=0;j<NANT[u];j++){
                double g=gw[u][j]+wd*n->w[u][j];
                vel.w[u][j]=mom*vel.w[u][j]+g;
                n->w[u][j]-=ETA*vel.w[u][j];
            }
            double g=gb[u]+wd*n->b[u];
            vel.b[u]=mom*vel.b[u]+g;
            n->b[u]-=ETA*vel.b[u];
        }
    }
}
void local_train(Net *n, const Theory *base, const Example *tr, ArmOut *o){
    for (int e=0;e<EPOCHS;e++){ if (batch_delta(n,tr,base,1,1,NTRAIN,o)==0) break; }
}
