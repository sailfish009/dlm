/* main.c — 0443 [A] 추출 연산자 개선 실험 + 망-무시 통제.
 * 신용 고정(bp/local 망) × 추출연산자 E0..E5. 주지표 fd(basis,CLEAN) 1024입력 정수. gpu_seconds=0. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include "net.h"
#define NEX 6
static void print_pol(FILE *f, const int *pol){
    fprintf(f,"(list"); for (int a=0;a<NA;a++) fprintf(f," %d",pol[a]); fprintf(f,")");
}
static void print_data(FILE *f, const Example *ex, int n){
    fprintf(f,"(list");
    for (int i=0;i<n;i++){ fprintf(f," (list (list");
        for (int v=0;v<NV;v++) fprintf(f," %d",ex[i].x[v]);
        fprintf(f,") %d)",ex[i].label); }
    fprintf(f,")");
}
int main(int argc, char **argv){
    int SED = getenv("SEED") ? atoi(getenv("SEED")) : 140;
    if (argc>1 && strcmp(argv[1],"gradcheck")==0) return gradcheck()?0:1;
    const char *emit = argc>1 ? argv[1] : NULL;
    Theory contam; Example tr[NTRAIN], te[NTEST]; int nflip;
    fixture(81+SED, &contam, tr, te, &nflip);
    int err0 = theory_err(&contam,tr,NTRAIN);
    printf("G0-CONTAM nflip=%d train_err=%d %s\n", nflip, err0, (nflip>=1&&err0>0)?"PASS":"FAIL");
    int cc=compile_exact(&CLEAN), ct=compile_exact(&contam);
    printf("G-COMPILE clean=%d contam=%d %s\n", cc, ct, (cc&&ct)?"PASS":"FAIL");
    if (!(cc&&ct)){ printf("ABORT compile-inexact gpu_seconds=0\n"); return 2; }
    Net nbp; compile(&contam,&nbp); bp_train(&nbp, tr);
    Net nloc; compile(&contam,&nloc); ArmOut tmp; memset(&tmp,0,sizeof tmp); local_train(&nloc, &contam, tr, &tmp);
    printf("FD-NET bp=%d local=%d\n", func_diff_net(&nbp), func_diff_net(&nloc));
    Theory bpb[NEX], locb[NEX];
    bpb[0]=extract(&nbp,&contam);                                locb[0]=extract(&nloc,&contam);
    bpb[1]=extract_multi_train(&nbp,&contam,tr,NTRAIN);          locb[1]=extract_multi_train(&nloc,&contam,tr,NTRAIN);
    bpb[2]=extract_multi_agree(&nbp,&contam);                    locb[2]=extract_multi_agree(&nloc,&contam);
    bpb[3]=extract_greedy_train(&nbp,&contam,tr,NTRAIN);         locb[3]=extract_greedy_train(&nloc,&contam,tr,NTRAIN);
    bpb[4]=extract_greedy_agree(&nbp,&contam);                   locb[4]=extract_greedy_agree(&nloc,&contam);
    Theory e5=extract_greedy_base(&contam,tr,NTRAIN);            /* 망 무시 통제 */
    bpb[5]=e5; locb[5]=e5;
    for (int i=0;i<NEX;i++)
        printf("EXTRACT-E%d bp=%d local=%d\n", i, func_diff_theory(&bpb[i]), func_diff_theory(&locb[i]));
    printf("FD-B0 bp=%d\n", func_diff_theory(&bpb[0]));
    printf("FD-B3 bp=%d\n", func_diff_theory(&bpb[3]));
    printf("OPS gpu_seconds=0\n");
    if (emit){
        FILE *f=fopen(emit,"w"); if(!f) return 1;
        fprintf(f,"(define TH-CLEAN "); print_pol(f,CLEAN.pol); fprintf(f,")\n");
        fprintf(f,"(define TH-CONTAM "); print_pol(f,contam.pol); fprintf(f,")\n");
        fprintf(f,"(define TH-DATA "); print_data(f,tr,NTRAIN); fprintf(f,")\n");
        for (int i=0;i<NEX;i++){ fprintf(f,"(define TH-BASIS-B%d ",i); print_pol(f,bpb[i].pol); fprintf(f,")\n"); }
        for (int i=0;i<NEX;i++){ fprintf(f,"(define TH-BASIS-L%d ",i); print_pol(f,locb[i].pol); fprintf(f,")\n"); }
        fprintf(f,"(define TH-FD-B0 %d)\n", func_diff_theory(&bpb[0]));
        fprintf(f,"(define TH-FD-B3 %d)\n", func_diff_theory(&bpb[3]));
        Example all[1<<NV];
        for (int m=0;m<(1<<NV);m++){ for(int v=0;v<NV;v++) all[m].x[v]=(m>>v)&1; all[m].label=sym_eval(&CLEAN,all[m].x); }
        fprintf(f,"(define TH-ALL "); print_data(f,all,1<<NV); fprintf(f,")\n");
        fclose(f); printf("EMIT -> %s\n", emit);
    }
    printf("DONE\n"); return 0;
}