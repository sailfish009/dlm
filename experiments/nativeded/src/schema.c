/* 0.0379/0.0401 3항 스키마: 도출 추적의 반복 부분증명을 항-단일화로 압축.
 * 이론: A(x,y) :- P(x,w), Q(w,y);  R(x,z) :- A(x,y), S(y,z)
 * 0.0401 F4: 도출/추출 비용을 실제 실행에서 계측(SCHEMA-OPS labels=measured)해 원장에 주입한다.
 * C only → LLVM IR. 결과 픽스처를 Maru가 독립 검증(항-단일화·전칭·α-불변). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define NC 10
static int P[NC][NC], Q[NC][NC], S[NC][NC];
static long g_deriveA_ops, g_countR_ops, g_extract_ops;

static void build(void){
    for(int x=0;x<NC;x++) for(int w=0;w<NC;w++) P[x][w] = ((x*3+w)%4 != 0);
    for(int w=0;w<NC;w++) for(int y=0;y<NC;y++) Q[w][y] = ((w*2+y)%5 != 1);
    for(int y=0;y<NC;y++) for(int z=0;z<NC;z++) S[y][z] = ((y+z)%3 != 2);
}
/* A(x,y) 사실 목록: P(x,w)∧Q(w,y). 계측: 술어 평가 1회 = 1 op */
static int A[NC][NC];
static void derive_A(void){
    for(int x=0;x<NC;x++) for(int y=0;y<NC;y++){
        int ok=0;
        for(int w=0;w<NC;w++){ g_deriveA_ops+=2; if(P[x][w]&&Q[w][y]) ok=1; }
        A[x][y]=ok;
    }
}
static int count_A(void){ int c=0; for(int x=0;x<NC;x++) for(int y=0;y<NC;y++) c+=A[x][y]; return c; }
static int count_R(void){
    int c=0;
    for(int x=0;x<NC;x++) for(int z=0;z<NC;z++){
        int ok=0;
        for(int y=0;y<NC;y++){ g_countR_ops+=2; if(A[x][y]&&S[y][z]) ok=1; }
        c+=ok;
    }
    return c;
}
/* AU 쌍 선택(추출 탐색): 실제 술어 평가를 계측 */
static int pair_x[20], pair_z[20], pair_x2[20], npairs_sel;
static void select_pairs(void){
    npairs_sel=0;
    for(int x=0;x<NC && npairs_sel<20;x++) for(int z=0;z<NC && npairs_sel<20;z++){
        g_extract_ops+=2;
        if(!A[x][z] || !S[z][x]) continue;
        int x2=(x+1)%NC;
        g_extract_ops+=2;
        if(!A[x2][z] || !S[z][x2]) continue;
        int y1=-1,y2=-1;
        for(int y=0;y<NC;y++){ g_extract_ops+=2; if(A[x][y]&&S[y][z]){ if(y1<0) y1=y; else { y2=y; break; } } }
        if(y2<0) continue;
        pair_x[npairs_sel]=x; pair_z[npairs_sel]=z; pair_x2[npairs_sel]=x2;
        npairs_sel++;
    }
}
int main(int argc,char**argv){
    build(); derive_A();
    int na=count_A(), nr=count_R();
    select_pairs();
    /* 이론 비용(가정, labels=assumed): 미시 4 join/사실, 거시 2 join/사실, 추출 20쌍×6비교 */
    long micro = (long)nr*4;
    long macro = (long)nr*2;
    long saved = micro - macro;
    long extract = 20*6;
    printf("SCHEMA labels=assumed A_facts=%d R_facts=%d micro=%ld macro=%ld saved=%ld extract=%ld net=%ld\n",
           na,nr,micro,macro,saved,extract,saved-extract);
    printf("SCHEMA breakeven_facts=%.1f (extract/saved_per_fact)\n", (double)extract/2.0);
    /* 계측 비용(0.0401 F4): 술어 평가 횟수를 실제 실행에서 센다. 단위 = optest */
    printf("SCHEMA-OPS labels=measured unit=optest deriveA_ops=%ld countR_ops=%ld extract_ops=%ld au_pairs=%d nr=%d\n",
           g_deriveA_ops, g_countR_ops, g_extract_ops, npairs_sel, nr);
    if(argc>=3 && strcmp(argv[1],"--emit")==0){
        FILE*f=fopen(argv[2],"w");
        fprintf(f,";; 자동 생성: schema.c --emit\n(define au-pairs (list");
        for(int i=0;i<npairs_sel;i++)
            fprintf(f," (list (list (quote R) %d %d) (list (quote R) %d %d))",
                    pair_x[i], pair_z[i], pair_x2[i], pair_z[i]);
        fprintf(f,"))\n");
        fprintf(f,"(define au-expect (list (quote R) -1 -2))\n");
        fclose(f);
        printf("SCHEMA-EMIT pairs=%d\n",npairs_sel);
    }
    printf("%s\n", (saved-extract>0)?"SCHEMA-C-PASS":"SCHEMA-C-NEG");
    return 0;
}
