/* 0.0379 3항 스키마: 도출 추적의 반복 부분증명을 항-단일화로 압축.
 * 이론: A(x,y) :- P(x,w), Q(w,y);  R(x,z) :- A(x,y), S(y,z)
 * 미시 = 사실당 2스텝(A→R), 거시 = 스키마 1스텝. 추출 비용 = AU 쌍수 × 비교op.
 * C only → LLVM IR. 결과 픽스처를 Maru가 독립 검증(항-단일화·전칭·α-불변). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define NC 10
static int P[NC][NC], Q[NC][NC], S[NC][NC];

static void build(void){
    for(int x=0;x<NC;x++) for(int w=0;w<NC;w++) P[x][w] = ((x*3+w)%4 != 0);
    for(int w=0;w<NC;w++) for(int y=0;y<NC;y++) Q[w][y] = ((w*2+y)%5 != 1);
    for(int y=0;y<NC;y++) for(int z=0;z<NC;z++) S[y][z] = ((y+z)%3 != 2);
}
/* A(x,y) 사실 목록: P(x,w)∧Q(w,y) */
static int A[NC][NC];
static void derive_A(void){
    for(int x=0;x<NC;x++) for(int y=0;y<NC;y++){
        int ok=0;
        for(int w=0;w<NC;w++) if(P[x][w]&&Q[w][y]) ok=1;
        A[x][y]=ok;
    }
}
static int count_A(void){ int c=0; for(int x=0;x<NC;x++) for(int y=0;y<NC;y++) c+=A[x][y]; return c; }
static int count_R(void){
    int c=0;
    for(int x=0;x<NC;x++) for(int z=0;z<NC;z++){
        int ok=0;
        for(int y=0;y<NC;y++) if(A[x][y]&&S[y][z]) ok=1;
        c+=ok;
    }
    return c;
}
int main(int argc,char**argv){
    build(); derive_A();
    int na=count_A(), nr=count_R();
    /* 미시: R 사실당 A(2 join) + R(2 join) = 4 join, 거시: 스키마 1회 = 2 join 절약 */
    long micro = (long)nr*4;
    long macro = (long)nr*2;
    long saved = micro - macro;
    /* 추출: 도출 추적에서 인접 쌍 20개 AU, 쌍당 6 비교 op */
    long extract = 20*6;
    printf("SCHEMA A_facts=%d R_facts=%d micro=%ld macro=%ld saved=%ld extract=%ld net=%ld\n",
           na,nr,micro,macro,saved,extract,saved-extract);
    printf("SCHEMA breakeven_facts=%.1f (extract/saved_per_fact)\n", (double)extract/2.0);
    /* 픽스처: AU 쌍 20개 (3항 원자 2개씩) + 기대 스키마 */
    if(argc>=3 && strcmp(argv[1],"--emit")==0){
        FILE*f=fopen(argv[2],"w");
        fprintf(f,";; 자동 생성: schema.c --emit\n(define au-pairs (list");
        int cnt=0;
        for(int x=0;x<NC && cnt<20;x++) for(int z=0;z<NC && cnt<20;z++){
            if(!A[x][z] || !S[z][x]) continue;
            int x2=(x+1)%NC;
            if(!A[x2][z] || !S[z][x2]) continue;
            /* R(x,z)의 두 도출 인스턴스: A(x,y),S(y,z) 와 A(x,y2),S(y2,z) */
            int y1=-1,y2=-1;
            for(int y=0;y<NC;y++) if(A[x][y]&&S[y][z]){ if(y1<0) y1=y; else { y2=y; break; } }
            if(y2<0) continue;
            fprintf(f," (list (list (quote R) %d %d) (list (quote R) %d %d))", x, z, x2, z);
            cnt++;
        }
        fprintf(f,"))\n");
        fprintf(f,"(define au-expect (list (quote R) -1 -2))\n");
        fclose(f);
        printf("SCHEMA-EMIT pairs=%d\n",cnt);
    }
    printf("%s\n", (saved-extract>0)?"SCHEMA-C-PASS":"SCHEMA-C-NEG");
    return 0;
}
