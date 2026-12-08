/* 0.0387 T3 / 0.0403 N1: 불리언(존재) vs 열대(min,+) 최소 증명비용. C only → LLVM IR.
 *
 * 0.0403 N1 수정(감사 후속): 0.0402 까지의 build() 는 전방 사슬(i -> i+1)을 전 노드에 깔아서
 *   불리언 진리가 정확히 "a < b" 와 일치했다. 그 결과 그래프를 전혀 읽지 않는 인덱스 비교 구현
 *   (R[i] = {j | j > i})이 4960/4960 을 통과했다(프로브 재현). 열대는 지름길(+3/+5) 덕에 이미
 *   비자명했으나(992쌍 중 d == b-a 는 127쌍) 회귀 변이로 고정돼 있지 않았다.
 *   수정: (1) 사슬을 확률적으로 끊고 차단 노드{7,19}의 진출 간선을 제거해 비연결 성분을 만든다
 *        → 불리언 진리 != 인덱스 순서. (2) 세 변이(ALWAYS_TRUE / INDEX_SHORTCUT / TROP_BA)를
 *        매크로로 내장하고 게이트가 셋 다 FAIL 하는지 검사한다(비공허성).
 * 차단 의미론은 "진출 간선 없음"으로 구조에 인코딩한다(도달은 가능, 확장 불가) — Maru 검사기와
 * C 가 같은 간선 집합을 보므로 별도 blocked 메타데이터 없이 일치한다. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#define N 32
#define INF 1000000
static uint64_t adj[N];
static uint64_t rs;
static uint64_t xr(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double rnd(void){ return (double)(xr()>>11)/9007199254740992.0; }
/* 0.0403 N1: 사슬을 끊고 차단 노드(7,19)의 진출 간선을 제거 → 비연결 성분 존재 */
#define NBLOCK 2
static const int blocknode[NBLOCK] = {7, 19};
static void build(void){
    memset(adj,0,sizeof adj);
    for(int i=0;i+1<N;i++) if(rnd()<0.55) adj[i]|=1ULL<<(i+1);   /* 불완전 사슬 */
    for(int i=0;i<N;i++) if(i+3<N && rnd()<0.5) adj[i]|=1ULL<<(i+3);
    for(int i=0;i<N;i++) if(i+5<N && rnd()<0.5) adj[i]|=1ULL<<(i+5);
    /* 역방향 간선: 인덱스 순서와 도달성을 분리 */
    for(int i=0;i<N;i++) if(i-2>=0 && rnd()<0.20) adj[i]|=1ULL<<(i-2);
    for(int k=0;k<NBLOCK;k++) adj[blocknode[k]]=0;              /* 도달 가능, 확장 불가 */
}
/* 불리언(멱등) 폐포: R = R ∪ R∘R 반복 */
static void bool_close(uint64_t *R){
#ifdef ALWAYS_TRUE
    for(int i=0;i<N;i++) R[i]=(1ULL<<N)-1;      /* 항상 참 */
    return;
#endif
#ifdef INDEX_SHORTCUT
    for(int i=0;i<N;i++){ R[i]=0; for(int j=i+1;j<N;j++) R[i]|=1ULL<<j; }  /* 그래프 무시: a<b */
    return;
#endif
    for(int i=0;i<N;i++) R[i]=adj[i];
    for(int it=0;it<8;it++){
        for(int i=0;i<N;i++){
            uint64_t acc=R[i], m=R[i];
            while(m){ int k=__builtin_ctzll(m); m&=m-1; acc|=R[k]; }
            R[i]=acc;
        }
    }
}
/* 열대(min,+) 폐포: d[i][j] = min(d[i][j], d[i][k]+d[k][j]) */
static void trop_close(int d[N][N]){
#ifdef TROP_BA
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) d[i][j]=((i!=j)&&(j>i))?(j-i):INF;  /* 그래프 무시: hop=b-a */
    return;
#endif
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) d[i][j]=(i==j)?0:(((adj[i]>>j)&1)?1:INF);
    for(int it=0;it<8;it++)
        for(int i=0;i<N;i++) for(int k=0;k<N;k++){ if(d[i][k]>=INF) continue;
            for(int j=0;j<N;j++){ int c=d[i][k]+d[k][j]; if(c<d[i][j]) d[i][j]=c; } }
}
static int bfs_dist(int a,int b){
    if(a==b) return 0;
    int dist[N]; for(int i=0;i<N;i++) dist[i]=-1;
    int q[N],qh=0,qt=0; q[qt++]=a; dist[a]=0;
    while(qh<qt){ int v=q[qh++];
        uint64_t m=adj[v];
        while(m){ int w=__builtin_ctzll(m); m&=m-1; if(dist[w]<0){ dist[w]=dist[v]+1; q[qt++]=w; } }
    }
    return dist[b];
}
static void emit(const char*path){
    rs=88172645463325252ULL; build();
    int d[N][N]; trop_close(d);
    FILE*f=fopen(path,"w");
    fprintf(f,";; 자동 생성: semiring.c --emit\n(define sc-n %d)\n(define sc-L %d)\n(define sc-eps 0)\n",N,N);
    fprintf(f,"(define sc-edges (list");
    for(int i=0;i<N;i++) for(int j=0;j<N;j++) if((adj[i]>>j)&1ULL) fprintf(f," (list %d %d)",i,j);
    fprintf(f,"))\n(define sc-S (list))\n(define sr-qs (list");
    /* 음수 커버리지 — 순서쌍 전체(a≠b, 992/시드). 0.0403: a<b 이면서 도달불가인 쌍이 반드시 존재한다. */
    int npairs=0;
    for(int a=0;a<N;a++) for(int b=0;b<N;b++){
        if(a==b) continue;
        fprintf(f," (list %d %d %d)",a,b,d[a][b]>=INF?-1:d[a][b]);
        npairs++;
    }
    fprintf(f,"))\n");
    fclose(f);
    printf("SEMIRING-EMIT pairs=%d\n",npairs);
}
int main(int argc,char**argv){
    if(argc>=3 && strcmp(argv[1],"--emit")==0){ emit(argv[2]); return 0; }
    int okb=0, okt=0, tot=0, pos=0, neg=0;
    int fwd_neg=0, ba_eq=0;   /* 0.0403 N1 감도 지표 */
    for(int s=0;s<5;s++){
        rs=88172645463325252ULL+1000*s; build();
        uint64_t R[N]; bool_close(R);
        int d[N][N]; trop_close(d);
        for(int a=0;a<N;a++) for(int b=0;b<N;b++){
            if(a==b) continue;
            int gb=bfs_dist(a,b);
            int rb=(R[a]>>b)&1;
            int rt=(d[a][b]>=INF)?-1:d[a][b];
            tot++;
            if(gb>=0) pos++; else neg++;
            if(a<b && gb<0) fwd_neg++;            /* 전방인데 도달불가: 인덱스 쇼트컷 반증용 */
            if(a<b && d[a][b]==b-a) ba_eq++;      /* hop=b-a 인 쌍 수 */
            okb += (rb == (gb>=0));
            okt += (rt == gb);
        }
    }
    printf("SEMIRING labels=C-self-vs-C-BFS bool_match=%d/%d tropical_match=%d/%d bool_pos=%d bool_neg=%d fwd_unreachable=%d hop_eq_bminusa=%d\n",
           okb,tot,okt,tot,pos,neg,fwd_neg,ba_eq);
    int facts=100;
    int hop_saved=1, join_saved=2;
    int extract_join=120, extract_hop=120;
    long net_join = (long)facts*join_saved - extract_join;
    long net_hop  = (long)facts*hop_saved  - extract_hop;
    printf("SEMIRING units facts=%d | join: saved/fact=%d breakeven=%.0f net=%ld | hop: saved/fact=%d breakeven=%.0f net=%ld\n",
           facts, join_saved, (double)extract_join/join_saved, net_join,
           hop_saved, (double)extract_hop/hop_saved, net_hop);
    /* 0.0403: 양성/음성 + 전방 도달불가(인덱스 쇼트컷 배제) + d==b-a 쌍이 소수(열대 비자명) 조건 */
    int pass = (okb==tot && okt==tot && neg>0 && pos>0 && fwd_neg>=20 && ba_eq < tot/2);
    printf("%s\n",pass?"SEMIRING-C-PASS":"SEMIRING-C-FAIL");
    return pass?0:1;
}