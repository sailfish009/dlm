/* op.c — 0407b: 가중 다목표 Covering 순서 정책 학습.
 *
 * 0407a 의 오라클을 **파일 그대로** 재사용한다(수정 금지, 동결). include 로 가져오고 main 만 개명한다.
 * 이렇게 하면 오라클·픽스처·정적 팔 정의가 0407a 와 동일함이 컴파일 단위로 보장된다.
 *
 * 이 파일이 추가하는 것:
 *   - 분할(튜닝/테스트) 관리: 정적 복합 팔의 가중치는 **튜닝 분할에서만** 고른다(K5 누출 금지).
 *   - 복합 정적 팔: priority = w_cost * rule_cost + w_share * (body 공유도) 형태의 Q16 정수 선형식.
 *   - 지표: total = pre_ops + cost_mean (0408 P2 예산 규약 계승).
 */
#define main cover_main_unused
#include "../../deductive_structure/e4_covering/src/cover.c"
#undef main

#define OP_MAXW 8

typedef struct { int w_cost, w_share; } OpW;

/* 복합 정적 팔: 규칙 수준 우선순위 = w_cost*rule.cost - w_share*share_credit (작을수록 먼저) */
static OpW op_cur;

static ArmOut op_run_arm(const Fx *f, int seed, const int *dist, const int *dpc, const int *share) {
    uint64_t known = f->facts;
    int fired[MAXR]; memset(fired, 0, sizeof fired);
    int cost = 0, fires = 0;
    uint64_t rng = 0x9E3779B97F4A7C15ULL ^ (uint64_t)(seed * 2654435761u + 7u);
    #define OPRND() (rng ^= rng << 13, rng ^= rng >> 7, rng ^= rng << 17, rng)
    for (int step = 0; step < MAXR * 2; step++) {
        if ((known & f->goals) == f->goals) break;
        int cand[MAXR], nc = 0;
        for (int i = 0; i < f->nr; i++) {
            if (fired[i]) continue;
            const Rule *r = &f->r[i];
            if (known >> r->head & 1ULL) continue;
            if (!(known >> r->b1 & 1ULL)) continue;
            if (r->b2 >= 0 && !(known >> r->b2 & 1ULL)) continue;
            cand[nc++] = i;
        }
        if (!nc) break;
        int best = BIG, ties[MAXR], nt = 0;
        for (int k = 0; k < nc; k++) {
            const Rule *r = &f->r[cand[k]];
            int credit = share[r->b1] + (r->b2 >= 0 ? share[r->b2] : 0);
            int p = op_cur.w_cost * r->cost - op_cur.w_share * credit;
            if (p < best) { best = p; nt = 0; ties[nt++] = cand[k]; }
            else if (p == best) ties[nt++] = cand[k];
        }
        int pick = (nt == 1) ? ties[0] : ties[(int)(OPRND() % (uint64_t)nt)];
        fired[pick] = 1;
        known |= 1ULL << f->r[pick].head;
        cost += f->r[pick].cost;
        fires++;
    }
    #undef OPRND
    ArmOut o = { cost, fires };
    return o;
}

/* 한 세계에서 팔별 (cost_mean, pre_ops) 측정 */
typedef struct { int cost_mean, pre_ops; } OpMeas;

static OpMeas op_eval(const Fx *f, int arm_kind, int seeds, OpW w) {
    int dist[MAXA], dpc[MAXA], share[MAXA];
    pre_ops = 0; feat_dist(f, dist); long pre_dist = pre_ops;
    pre_ops = 0; feat_cost_share(f, dpc, share); long pre_cs = pre_ops;
    OpMeas m; m.pre_ops = 0; m.cost_mean = 0;
    op_cur = w;
    int sum = 0, n = 0;
    for (int s = 0; s < seeds; s++) {
        ArmOut o;
        if (arm_kind == 0) {          /* 복합 정적 */
            o = op_run_arm(f, s, dist, dpc, share);
            m.pre_ops = (int)pre_cs;
        } else if (arm_kind == 1) {   /* 0407a greedy-dist (동결 팔) */
            o = run_arm(f, A_DIST, s, dist, dpc, share);
            m.pre_ops = (int)pre_dist;
        } else {                       /* 0407a greedy-cost */
            o = run_arm(f, A_COST, s, dist, dpc, share);
            m.pre_ops = (int)pre_cs;
        }
        sum += o.cost; n++;
    }
    m.cost_mean = n ? sum / n : 0;
    return m;
}

static int op_total(OpMeas m) { return m.pre_ops + m.cost_mean; }

/* 튜닝 분할: K=2 세계 4종(Shared/Tree × U/W)에서만 가중치를 고른다.
 * 테스트 분할은 K=3,4 세계 → 세계 인스턴스가 다르므로 누출 없음(K5). */
static OpW op_tune(int *out_total) {
    static const int grid[5][2] = { {1,0}, {2,1}, {1,1}, {4,1}, {0,1} };
    OpW best = { 1, 0 }; int best_t = BIG;
    for (int g = 0; g < 5; g++) {
        OpW w = { grid[g][0], grid[g][1] };
        int tot = 0;
        for (int shared = 0; shared <= 1; shared++)
            for (int weighted = 0; weighted <= 1; weighted++) {
                Fx f; fx_param(&f, shared, weighted, 2, "tune");
                tot += op_total(op_eval(&f, 0, 8, w));
            }
        if (tot < best_t) { best_t = tot; best = w; }
    }
    *out_total = best_t;
    return best;
}


/* ================= G3/G4: 학습 순서 정책 (정수 선형, perceptron) =================
 * 특징(후보 규칙마다): 0=rule.cost, 1=body_cost_sum, 2=share_credit, 3=dist[head], 4=fan_out(head)
 * 정책: priority = w·f (작을수록 먼저). 학습 라벨은 **오라클 최적 유도집합**(best_covering_mask).
 * 학습 신호: 적용 가능 후보 중 "최적 집합에 속한 것"의 점수가 더 낮아지도록 가중치 갱신.
 * 학습 비용은 train_ops 로 따로 보고하고, 추론 pre_ops 와 섞지 않는다. */
#define OPF 5
static int opw[OPF];
static long op_train_ops;

static void op_feats(const Fx *f, int idx, const int *dist, const int *dpc, const int *share, int *out) {
    const Rule *r = &f->r[idx];
    int fan = 0;
    for (int j = 0; j < f->nr; j++) if (f->r[j].head == r->head) fan++;
    int bc = (dpc[r->b1] >= BIG ? 1000 : dpc[r->b1]) + (r->b2 >= 0 ? (dpc[r->b2] >= BIG ? 1000 : dpc[r->b2]) : 0);
    out[0] = r->cost;
    out[1] = bc;
    out[2] = share[r->b1] + (r->b2 >= 0 ? share[r->b2] : 0);
    out[3] = (dist[r->head] >= BIG) ? 100 : dist[r->head];
    out[4] = fan;
}

static int op_score(const int *f) {
    int s = 0;
    for (int i = 0; i < OPF; i++) s += opw[i] * f[i];
    return s;
}

/* 학습: 튜닝 세계에서 perceptron. 반환 = train_ops */
static long op_train(int worlds_n, int epochs) {
    for (int i = 0; i < OPF; i++) opw[i] = 0;
    opw[0] = 1;                                  /* 초기: 비용 최소화(greedy-cost 와 같은 출발) */
    op_train_ops = 0;
    for (int ep = 0; ep < epochs; ep++) {
        for (int wi = 0; wi < worlds_n; wi++) {
            Fx f; fx_param(&f, (wi >> 1) & 1, wi & 1, 2, "train");
            int oc = -1, of = -1; int mask = best_covering_mask(&f, &oc, &of);
            if (mask < 0) continue;
            int dist[MAXA], dpc[MAXA], share[MAXA];
            pre_ops = 0; feat_dist(&f, dist);
            pre_ops = 0; feat_cost_share(&f, dpc, share);
            uint64_t known = f.facts;
            int fired[MAXR]; memset(fired, 0, sizeof fired);
            for (int step = 0; step < MAXR * 2; step++) {
                if ((known & f.goals) == f.goals) break;
                int cand[MAXR], nc = 0;
                for (int i = 0; i < f.nr; i++) {
                    if (fired[i]) continue;
                    const Rule *r = &f.r[i];
                    if (known >> r->head & 1ULL) continue;
                    if (!(known >> r->b1 & 1ULL)) continue;
                    if (r->b2 >= 0 && !(known >> r->b2 & 1ULL)) continue;
                    cand[nc++] = i;
                }
                if (!nc) break;
                /* 정답 = 최적 집합에 속한 적용 가능 후보(가장 싼 것), 오답 = 정책이 고른 것 */
                int right = -1, rc = BIG, wrong = cand[0], ws = BIG;
                int fc[OPF], fw[OPF];
                for (int k = 0; k < nc; k++) {
                    int i = cand[k], ft[OPF];
                    op_feats(&f, i, dist, dpc, share, ft);
                    op_train_ops++;
                    if ((mask >> i & 1ULL) && f.r[i].cost < rc) { rc = f.r[i].cost; right = i; }
                    int sc = op_score(ft);
                    if (sc < ws) { ws = sc; wrong = i; memcpy(fw, ft, sizeof fw); }
                }
                if (right < 0) break;
                if (right != wrong) {
                    /* 정답 점수를 낮추고 오답 점수를 올린다 */
                    op_feats(&f, right, dist, dpc, share, fc);
                    for (int i = 0; i < OPF; i++) opw[i] += fw[i] - fc[i];
                }
                fired[right] = 1;
                known |= 1ULL << f.r[right].head;
            }
        }
    }
    return op_train_ops;
}

/* 학습 정책으로 한 세계 실행 */
static ArmOut op_run_learned(const Fx *f, int seed, const int *dist, const int *dpc, const int *share) {
    uint64_t known = f->facts;
    int fired[MAXR]; memset(fired, 0, sizeof fired);
    int cost = 0, fires = 0;
    uint64_t rng = 0x9E3779B97F4A7C15ULL ^ (uint64_t)(seed * 2654435761u + 11u);
    for (int step = 0; step < MAXR * 2; step++) {
        if ((known & f->goals) == f->goals) break;
        int cand[MAXR], nc = 0;
        for (int i = 0; i < f->nr; i++) {
            if (fired[i]) continue;
            const Rule *r = &f->r[i];
            if (known >> r->head & 1ULL) continue;
            if (!(known >> r->b1 & 1ULL)) continue;
            if (r->b2 >= 0 && !(known >> r->b2 & 1ULL)) continue;
            cand[nc++] = i;
        }
        if (!nc) break;
        int best = BIG, ties[MAXR], nt = 0;
        for (int k = 0; k < nc; k++) {
            int ft[OPF]; op_feats(f, cand[k], dist, dpc, share, ft);
            int sc = op_score(ft);
            if (sc < best) { best = sc; nt = 0; ties[nt++] = cand[k]; }
            else if (sc == best) ties[nt++] = cand[k];
        }
        rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17;
        int pick = (nt == 1) ? ties[0] : ties[(int)(rng % (uint64_t)nt)];
        fired[pick] = 1;
        known |= 1ULL << f->r[pick].head;
        cost += f->r[pick].cost;
        fires++;
    }
    ArmOut o = { cost, fires };
    return o;
}

static OpMeas op_eval_learned(const Fx *f, int seeds) {
    int dist[MAXA], dpc[MAXA], share[MAXA];
    pre_ops = 0; feat_dist(f, dist);
    pre_ops = 0; feat_cost_share(f, dpc, share); long pre_cs = pre_ops;
    OpMeas m; m.pre_ops = (int)pre_cs; m.cost_mean = 0;
    int sum = 0;
    for (int s = 0; s < seeds; s++) sum += op_run_learned(f, s, dist, dpc, share).cost;
    m.cost_mean = sum / seeds;
    return m;
}


/* ================= G5: 분포 전이 픽스처 (비용 비율 · 공유 여부 · K) =================
 * cover.c 는 동결이므로 여기서 별도 생성기를 둔다(오라클 함수는 그대로 재사용).
 *   사실 F=0. shared: L:-F(lemma) / priv_i:-F(c_priv) / g_i:-L,priv_i(c_goal)
 *                      대안  g_i:-cheap_i(c_goal) / cheap_i:-F(c_priv*ratio)
 *   tree  (공유 없음): g_i:-a_i(c_goal)/a_i:-F(c_priv) 와 g_i:-b_i(c_goal)/b_i:-F(c_priv*ratio)
 * 노드/원자 수: 1 + 3K ≤ 13 (K≤4) → exact tier 유지. */
static void op_fx(Fx *f, int shared, int K, int c_priv, int ratio, const char *name) {
    memset(f, 0, sizeof *f); f->name = name;
    int F = 0;
    f->facts = 1ULL << F;
    int next = 1;
    int L = -1;
    if (shared) { L = next++; f->r[f->nr++] = (Rule){L, F, -1, 1}; }
    for (int i = 0; i < K; i++) {
        int g = next++;
        f->goals |= 1ULL << g;
        if (shared) {
            int priv = next++, cheap = next++;
            f->r[f->nr++] = (Rule){priv, F, -1, c_priv};
            f->r[f->nr++] = (Rule){g, L, priv, 2};
            f->r[f->nr++] = (Rule){cheap, F, -1, c_priv * ratio};
            f->r[f->nr++] = (Rule){g, cheap, -1, 2};
        } else {
            int a = next++, b = next++;
            f->r[f->nr++] = (Rule){a, F, -1, c_priv};
            f->r[f->nr++] = (Rule){g, a, -1, 2};
            f->r[f->nr++] = (Rule){b, F, -1, c_priv * ratio};
            f->r[f->nr++] = (Rule){g, b, -1, 2};
        }
    }
    f->na = next;
}

static void op_transfer(void) {
    printf("OP-TRANSFER cost_ratio x K x shared (exact tier, 오라클 재사용)\n");
    int wins = 0, losses = 0, ties = 0, n = 0;
    for (int ratio = 1; ratio <= 5; ratio += 2) {     /* 1, 3(=근사 1:2:5 축), 5 */
        for (int shared = 0; shared <= 1; shared++) {
            for (int K = 3; K <= 4; K++) {
                char nm[32];
                snprintf(nm, sizeof nm, "R%d-%s-K%d", ratio, shared ? "Shared" : "Tree", K);
                Fx f; op_fx(&f, shared, K, 1, ratio, nm);
                int oc = -1, of = -1; f.opt_mask = (uint64_t)best_covering_mask(&f, &oc, &of);
                int exact = dijkstra(&f, 0);
                OpMeas md = op_eval(&f, 1, 8, (OpW){1, 0});
                OpMeas mc = op_eval(&f, 2, 8, (OpW){1, 0});
                OpMeas ml = op_eval_learned(&f, 8);
                int bestS = md.cost_mean < mc.cost_mean ? md.cost_mean : mc.cost_mean;
                int d = ml.cost_mean - bestS;
                if (d < 0) wins++; else if (d > 0) losses++; else ties++;
                n++;
                printf("OP-TRANSFER %-14s exact=%-3d dist=%-3d cost=%-3d bestS=%-3d learned=%-3d d_best=%+d\n",
                       nm, exact, md.cost_mean, mc.cost_mean, bestS, ml.cost_mean, d);
            }
        }
    }
    printf("OP-TRANSFER-SUMMARY learned_vs_best_static wins=%d losses=%d ties=%d n=%d\n",
           wins, losses, ties, n);
    printf(wins > losses ? "OP-G5-PASS learned wins more than it loses on unseen distributions\n"
                         : "OP-G5-NOGAIN learned loses more than it wins on unseen distributions\n");
}

int main(void) {
    printf("OP-VERSION order_policy (0407a oracle 동결 재사용)\n");
    /* G2: 튜닝 분할에서 복합 정적 가중치 선택 */
    int tune = 0;
    OpW w = op_tune(&tune);
    printf("OP-TUNE tuning_split=K2x4worlds best_w=(cost %d, share %d) sum_total=%d\n",
           w.w_cost, w.w_share, tune);

    /* G1 재확인 + 테스트 분할 비교: 동결 픽스처 4종 × K=2..4 */
    int ge = 0, n = 0;
    printf("OP-TABLE world exact dist cost composite total_comp total_dist total_cost\n");
    for (int shared = 0; shared <= 1; shared++) {
        for (int weighted = 0; weighted <= 1; weighted++) {
            for (int K = 3; K <= 4; K++) {   /* 테스트 분할: K=3,4 (튜닝은 K=2) */
                char nm[32];
                snprintf(nm, sizeof nm, "%s-%s-K%d", shared ? "Shared" : "Tree",
                         weighted ? "W" : "U", K);
                Fx f; fx_param(&f, shared, weighted, K, nm);
                int oc = -1, of = -1; f.opt_mask = (uint64_t)best_covering_mask(&f, &oc, &of);
                int exact = dijkstra(&f, 0);
                OpMeas md = op_eval(&f, 1, 8, w);
                OpMeas mc = op_eval(&f, 2, 8, w);
                OpMeas mp = op_eval(&f, 0, 8, w);
                printf("OP-TABLE %-14s %-5d %-5d %-5d %-9d %-10d %d\n", nm, exact, md.cost_mean,
                       mc.cost_mean, mp.cost_mean, op_total(md), op_total(mc));
                if (shared) { n++; if (mp.cost_mean > exact) ge++; }
            }
        }
    }
    printf("OP-HEADROOM shared 점 중 composite > exact: %d/%d\n", ge, n);

    /* ---- G3 학습 + G4 paired 비교 (테스트 분할 K=3,4) ---- */
    long toks = op_train(4, 200);
    printf("OP-TRAIN tuning_split=K2x4worlds epochs=200 train_ops=%ld w=[%d %d %d %d %d]\n",
           toks, opw[0], opw[1], opw[2], opw[3], opw[4]);
    printf("OP-PAIRED world exact static_comp learned delta_static delta_dist winner\n");
    int win_learn = 0, win_static = 0, tie = 0, tot_diff = 0, cnt = 0, best_win = 0, best_sum = 0;
    for (int shared = 0; shared <= 1; shared++)
        for (int weighted = 0; weighted <= 1; weighted++)
            for (int K = 3; K <= 4; K++) {
                char nm[32];
                snprintf(nm, sizeof nm, "%s-%s-K%d", shared ? "Shared" : "Tree", weighted ? "W" : "U", K);
                Fx f; fx_param(&f, shared, weighted, K, nm);
                int oc = -1, of = -1; f.opt_mask = (uint64_t)best_covering_mask(&f, &oc, &of);
                int exact = dijkstra(&f, 0);
                OpMeas mc = op_eval(&f, 0, 8, w);
                OpMeas ml = op_eval_learned(&f, 8);
                OpMeas mdist = op_eval(&f, 1, 8, w);
                OpMeas mcost = op_eval(&f, 2, 8, w);
                int best_static = mc.cost_mean;
                if (mdist.cost_mean < best_static) best_static = mdist.cost_mean;
                if (mcost.cost_mean < best_static) best_static = mcost.cost_mean;
                int dl = ml.cost_mean - mc.cost_mean;
                int dd = ml.cost_mean - mdist.cost_mean;
                int db = ml.cost_mean - best_static;
                const char *win = dl < 0 ? "learned" : (dl > 0 ? "static" : "tie");
                if (dl < 0) win_learn++; else if (dl > 0) win_static++; else tie++;
                tot_diff += dl; cnt++;
                printf("OP-PAIRED %-14s %-5d comp=%-3d dist=%-3d cost=%-3d bestS=%-3d learned=%-3d "
                       "d_comp=%+d d_dist=%+d d_best=%+d %s\n",
                       nm, exact, mc.cost_mean, mdist.cost_mean, mcost.cost_mean, best_static,
                       ml.cost_mean, dl, dd, db, win);
                if (db < 0) best_win++;
            }
    printf("OP-K1 learned_vs_tuned_composite wins=%d losses=%d ties=%d mean_delta=%+d/%d\n",
           win_learn, win_static, tie, tot_diff, cnt);
    printf("OP-DIAG learned_vs_hindsight_best_static wins=%d/%d (참고용, 선택 규칙 위반이므로 판정에 미사용)\n",
           best_win, cnt);
    printf(win_learn > win_static ? "OP-K1-PASS learned wins\n" : "OP-K1-KILL learned does not beat static\n");
    op_transfer();
    printf("OP-DONE\n");
    return 0;
}
