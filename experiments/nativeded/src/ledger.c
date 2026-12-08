/* 0.0390/0.0401 보수적 원장: 스키마 승격 게이트를 6열·3단위·n 스케일링으로 표준화.
 * 0.0401 F4 수정:
 *  - 이론 상수표는 labels=assumed 로 명시 (측정 아님).
 *  - 계측 팔 추가: schema.c SCHEMA-OPS(실제 술어 평가 수)를 --measured 로 주입, unit=optest.
 *  - 승격 게이트의 항진 조건(n1>=0 || n2>n1) 제거: 기울기(n2>n1) AND 말단 양수(n2>0)만 남긴다.
 *  - 음성 대조: saved<=0 인 비용표는 같은 게이트에서 promote=0 이어야 한다(비공허성).
 * C only → LLVM IR. Maru가 원장 산술(net = facts*saved - extract)을 재계산. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
/* 단위 환산(이론 고정): 1 hop = 2 join = 128 bitop */
#define JOIN_PER_HOP 2
#define BIT_PER_JOIN 128
/* 이론 비용 (labels=assumed) */
#define MICRO_JOIN 4      /* 규칙2 × join2 */
#define MACRO_JOIN 2      /* 스키마 적용 */
#define MATCH_JOIN 1      /* 사용 1회 매칭 오버헤드 */
#define EXTRACT_JOIN 120  /* 추출(20 AU쌍 × 6 비교op) */
static int facts_set[3]={100,200,400};

/* 승격 게이트: 모든 단위에서 기울기>0 AND 최대 n 양수. (항진 disjunction 제거) */
static int promote_gate(double micro,double macro,double match,double extract){
    int promote=1;
    for(int u=0;u<3;u++){
        double conv=(u==0)?1.0:((u==1)?1.0/JOIN_PER_HOP:1.0*BIT_PER_JOIN);
        double saved=micro*conv-(macro*conv+match*conv);
        double ex=extract*conv;
        double n1=100*saved-ex, n2=400*saved-ex;
        if(!(n2>n1)) promote=0;
        if(!(n2>0)) promote=0;
    }
    return promote;
}
int main(int argc,char**argv){
    /* 계측 입력(선택): --measured deriveA_ops countR_ops extract_ops nr */
    int have_meas=0; long mDA=0,mCR=0,mEX=0,mNR=0;
    const char*emit_path=NULL;
    for(int i=1;i<argc;i++){
        if(strcmp(argv[i],"--measured")==0 && i+4<argc){
            mDA=atol(argv[i+1]); mCR=atol(argv[i+2]); mEX=atol(argv[i+3]); mNR=atol(argv[i+4]);
            have_meas=1; i+=4;
        } else if(strcmp(argv[i],"--emit")==0 && i+1<argc){ emit_path=argv[i+1]; i++; }
    }
    printf("LEDGER unit facts micro macro match extract saved net net_fact_eq gate\n");
    for(int u=0;u<3;u++){      /* 0=join, 1=hop, 2=bitop */
        double conv = (u==0)?1.0:((u==1)?1.0/JOIN_PER_HOP:1.0*BIT_PER_JOIN);
        double micro = MICRO_JOIN*conv, macro=MACRO_JOIN*conv, match=MATCH_JOIN*conv;
        double extract = EXTRACT_JOIN*conv;
        double saved = micro - (macro + match);
        for(int k=0;k<3;k++){
            int n=facts_set[k];
            double net = n*saved - extract;
            double net_eq = net/saved;             /* 사실 등가 */
            int gate = (net>0);
            printf("LEDGER labels=assumed unit=%s facts=%d micro=%.1f macro=%.1f match=%.1f extract=%.1f saved=%.2f net=%.1f net_fact_eq=%.1f gate=%d\n",
                   (u==0)?"join":((u==1)?"hop":"bitop"),n,micro,macro,match,extract,saved,net,net_eq,gate);
        }
    }
    int promote = promote_gate(MICRO_JOIN,MACRO_JOIN,MATCH_JOIN,EXTRACT_JOIN);
    double be = EXTRACT_JOIN/(MICRO_JOIN-(MACRO_JOIN+MATCH_JOIN));
    printf("LEDGER labels=assumed breakeven_facts=%.0f (단위 불변: 같은 conv 곱셈 구조) promote=%d\n",be,promote);
    /* 음성 대조: saved=0(3-2-1)과 saved<0(2-2-1)은 승격되면 안 된다 */
    int neg0 = promote_gate(3,2,1,120);
    int neg1 = promote_gate(2,2,1,120);
    printf("LEDGER-NEG-CONTROL promote_saved0=%d promote_savedneg=%d (둘 다 0이어야)\n",neg0,neg1);
    /* 0.0379/0.0387의 비환산 원장(반례) */
    {
        double naive_join_be = EXTRACT_JOIN/(MICRO_JOIN-MACRO_JOIN);
        double naive_hop_be  = EXTRACT_JOIN/(MICRO_JOIN*0.5-MACRO_JOIN*0.5);
        printf("LEDGER naive breakeven join=%.0f hop=%.0f (환산 누락 → 단위 의존)\n",naive_join_be,naive_hop_be);
    }
    /* 계측 팔(0.0401 F4): micro/macro/extract 는 실행 계측, match=1 만 가정 */
    double msaved=0, mbe=0;
    if(have_meas && mNR>0){
        double micro=(double)(mDA+mCR)/mNR, macro=(double)mCR/mNR, match=1.0;
        msaved = micro-(macro+match);
        mbe = msaved>0 ? (double)mEX/msaved : -1.0;
        for(int k=0;k<3;k++){
            int n=facts_set[k];
            double net=n*msaved-mEX;
            printf("LEDGER-MEASURED labels=measured(match=assumed) unit=optest facts=%d micro=%.2f macro=%.2f match=%.2f extract=%ld saved=%.2f net=%.1f gate=%d\n",
                   n,micro,macro,match,mEX,msaved,net,(net>0));
        }
        printf("LEDGER-MEASURED breakeven_facts=%.1f extract_ops=%ld deriveA_ops=%ld countR_ops=%ld nr=%ld\n",
               mbe,mEX,mDA,mCR,mNR);
    }
    if(emit_path){
        FILE*f=fopen(emit_path,"w");
        fprintf(f,";; 자동 생성: ledger.c --emit\n(define lg-promote %d)\n(define lg-rows (list",promote);
        for(int u=0;u<3;u++){
            double conv=(u==0)?1.0:((u==1)?1.0/JOIN_PER_HOP:1.0*BIT_PER_JOIN);
            double saved=MICRO_JOIN*conv-(MACRO_JOIN*conv+MATCH_JOIN*conv);
            double extract=EXTRACT_JOIN*conv;
            for(int k=0;k<3;k++){ int n=facts_set[k];
                fprintf(f," (list %d %d %d %d)",n,(int)(saved*10),(int)(extract*10),(int)((n*saved-extract)*10)); }
        }
        fprintf(f,"))\n");
        if(have_meas && mNR>0){
            fprintf(f,"(define lg-mrows (list");
            for(int k=0;k<3;k++){ int n=facts_set[k];
                fprintf(f," (list %d %d %ld %d)",n,(int)(msaved*10),mEX*10,(int)((n*msaved-mEX)*10)); }
            fprintf(f,"))\n");
        } else {
            fprintf(f,"(define lg-mrows (list))\n");
        }
        fclose(f);
        printf("LEDGER-EMIT measured=%d\n",have_meas);
    }
    int pass = promote && !neg0 && !neg1 && (!have_meas || msaved>0);
    printf("%s\n", pass?"LEDGER-C-PASS":"LEDGER-C-NEG");
    return pass?0:1;
}
