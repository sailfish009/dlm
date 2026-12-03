/* PD λ를 autograd 없이: Breakout(가중 위반 누적 = 듀얼 승수) vs 순수 min-conflicts.
 * 부분순서 + 잡음 관측(불일치 포함) 제약 만족. C only → LLVM IR. Python/torch 없음. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N 16
#define IDX3(i,j,k) ((((i)*N+(j))*N)+(k))
#define IDX2(i,j) ((N*N*N) + ((i)*N+(j)))
#define NC (N*N*N + N*N)
static uint32_t R[N];
static int pos[N][N], neg[N][N];
static double W[NC];
static uint64_t rs = 88172645463325252ULL;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
static inline int bit(int i,int j){ return (R[i]>>j)&1u; }

static double cost(void){
    double c=0;
    for(int i=0;i<N;i++) if(bit(i,i)) c+=1e6;                 /* irreflexive 하드 */
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++)
        if(bit(i,j)&&bit(j,i)) c+=1e6;                        /* antisym 하드 */
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){ if(j==i||!bit(i,j)) continue;
        for(int k=0;k<N;k++){ if(k==i||k==j) continue;
            if(bit(j,k)&&!bit(i,k)) c+=W[IDX3(i,j,k)]; } }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){
        if(pos[i][j]&&!bit(i,j)) c+=W[IDX2(i,j)];
        if(neg[i][j]&&bit(i,j)) c+=W[IDX2(i,j)]; }
    return c;
}
static int viol(void){
    int v=0;
    for(int i=0;i<N;i++) if(bit(i,i)) v++;
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if(bit(i,j)&&bit(j,i)) v++;
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){ if(j==i||!bit(i,j)) continue;
        for(int k=0;k<N;k++){ if(k==i||k==j) continue;
            if(bit(j,k)&&!bit(i,k)) v++; } }
    for(int i=0;i<N;i++) for(int j=0;j<N;j++){
        if(pos[i][j]&&!bit(i,j)) v++;
        if(neg[i][j]&&bit(i,j)) v++; }
    return v;
}
static int inject_bad;
static void build_obs(void){
    for(int i=0;i<N;i++) R[i]=0;
    memset(pos,0,sizeof pos); memset(neg,0,sizeof neg);
    for(int i=0;i<N;i++) for(int j=i+1;j<N;j++) if((i*3+j)%5<2) R[i]|=1u<<j;
    for(int r=0;r<N;r++) for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(bit(i,j))
        for(int k=0;k<N;k++) if(bit(j,k)) R[i]|=1u<<k;
    int c=0;
    for(int i=0;i<N&&c<20;i++) for(int j=0;j<N&&c<20;j++) if(i!=j&&bit(i,j)){pos[i][j]=1;c++;}
    c=0;
    for(int i=0;i<N&&c<20;i++) for(int j=0;j<N&&c<20;j++)
        if(i!=j&&!bit(i,j)&&!bit(j,i)){neg[i][j]=1;c++;}
    if (inject_bad) { pos[0][1]=1; pos[1][2]=1; neg[0][2]=1; }
    /* 잡음 10%: 관측 라벨 일부를 뒤집어 불일치(과소/과대 제약) 생성 */
    int flip=0;
    for(int i=0;i<N&&flip<4;i++) for(int j=0;j<N&&flip<4;j++){
        if(pos[i][j]&&rnd()<0.10){ pos[i][j]=0; neg[i][j]=1; flip++; }
        else if(neg[i][j]&&rnd()<0.10){ neg[i][j]=0; pos[i][j]=1; flip++; } }
}
static void reset(void){
    for(int i=0;i<N;i++) R[i]=0;
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(rnd()<0.3) R[i]|=1u<<j;
    for(int c=0;c<NC;c++) W[c]=1.0;
}
/* 후보 표본 + 가중 비용 최선 뒤집기. 막히면 breakout: 위반 제약 가중치 +1 */
static int run(int use_weights,int maxsteps,int *steps_out){
    reset();
    int steps=0;
    while(steps<maxsteps){
        if(viol()==0) break;
        double best=cost(); int bi=-1,bj=-1;
        for(int s=0;s<48;s++){
            int i=(int)(rnd()*N), j=(int)(rnd()*N);
            R[i]^=1u<<j; double c2=cost(); R[i]^=1u<<j;
            if(c2<best-1e-12){best=c2;bi=i;bj=j;}
        }
        if(bi>=0){ R[bi]^=1u<<bj; }
        else {
            if(use_weights){
                for(int i=0;i<N;i++) if(bit(i,i)) W[IDX2(i,i)]+=1.0;
                for(int i=0;i<N;i++) for(int j=0;j<N;j++){ if(j==i||!bit(i,j)) continue;
                    for(int k=0;k<N;k++){ if(k==i||k==j) continue;
                        if(bit(j,k)&&!bit(i,k)) W[IDX3(i,j,k)]+=1.0; } }
                for(int i=0;i<N;i++) for(int j=0;j<N;j++){
                    if(pos[i][j]&&!bit(i,j)) W[IDX2(i,j)]+=1.0;
                    if(neg[i][j]&&bit(i,j)) W[IDX2(i,j)]+=1.0; }
            }
            int i=(int)(rnd()*N), j=(int)(rnd()*N); R[i]^=1u<<j;
        }
        steps++;
    }
    *steps_out=steps; return viol();
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){
        inject_bad=0; rs=88172645463325252ULL; build_obs();
        int st=0; run(1,4000,&st);
        FILE*f=fopen(argv[2],"w");
        fprintf(f,";; 자동 생성: pdb.c --emit (breakout)\n(define pd-n %d)\n(define pd-R (list",N);
        for(int i=0;i<N;i++) fprintf(f," %u",R[i]);
        fprintf(f,"))\n(define pd-pos (list");
        for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(pos[i][j]) fprintf(f," (list %d %d)",i,j);
        fprintf(f,"))\n(define pd-neg (list");
        for(int i=0;i<N;i++) for(int j=0;j<N;j++) if(neg[i][j]) fprintf(f," (list %d %d)",i,j);
        fprintf(f,"))\n");
        fclose(f);
        printf("PDB-EMIT steps=%d viol=%d\n",st,viol());
        return 0;
    }
    int sA,sB,vA,vB;
    /* (i) 만족 가능 인스턴스 */
    inject_bad=0; rs=88172645463325252ULL; build_obs();
    int sA_sat, sB_sat;
    rs=88172645463325252ULL; vA=run(0,4000,&sA_sat);
    rs=88172645463325252ULL; vB=run(1,4000,&sB_sat);
    printf("PDB sat A(no-weights) viol=%d steps=%d | B(breakout=λ) viol=%d steps=%d\n",vA,sA_sat,vB,sB_sat);
    /* (ii) 불일치(전역 최적 위반>0) */
    inject_bad=1; rs=88172645463325252ULL; build_obs();
    rs=88172645463325252ULL; int wA=run(0,4000,&sA);
    rs=88172645463325252ULL; int wB=run(1,4000,&sB);
    printf("PDB infeasible A viol=%d steps=%d | B viol=%d steps=%d\n",wA,sA,wB,sB);
    printf("%s\n",((vB==0 && sB_sat*2<sA_sat) && (wB<wA))?"PDB-C-PASS":"PDB-C-PARTIAL");
    return 0;
}
