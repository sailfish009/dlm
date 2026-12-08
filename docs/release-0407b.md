# DLM 0.0407b — Covering 순서 정책 학습: **이득 없음(반증)**

0407a 가 동결한 v2-covering 오라클(exact tier, Dijkstra == 전수 교차검증)과 픽스처 위에서, 학습된
경량 순서 정책이 **최강 정적 팔**을 이기는지 측정했다. 결과는 **이득 없음**이며, 원인까지 특정됐다.

## 1. 오라클 동결 재사용 (구조적 보장)

`experiments/order_policy/src/op.c` 가 `#define main …` + `#include "../../deductive_structure/
e4_covering/src/cover.c"` 로 0407a 파일을 **수정 없이** 컴파일 단위에 포함한다. 오라클·픽스처·정적 팔
정의가 같은 파일에서 나오므로 비교 가능성이 구조로 보장된다.

## 2. G1 — 동결 픽스처 재측정

```text
E4-K1-PASS 5/5     E4-K2 PASS(Unique-Tree 3/3)     E4-FACTOR redundancy 1/3 | sharing 5/6
E4-K4-PASS headroom 83%     E3V2-K5 NOFLIP
```

0407a 수치와 동일하게 재현됐다.

## 3. G2 — 복합 정적 대조군 (튜닝 분할)

튜닝 = K=2 세계 4종, 테스트 = K=3,4 세계(다른 인스턴스, 누출 없음). 가중치 격자 5종.

```text
OP-TUNE tuning_split=K2x4worlds best_w=(cost 1, share 0) sum_total=110
```

튜닝은 share 항을 0 으로 눌러 사실상 greedy-cost 를 골랐고, 테스트 분할의 균일 비용 세계에서
greedy-dist 보다 나쁘다(Tree-U-K3 comp 8 vs dist 6, Shared-U-K3 6 vs 4). **정적 복합의 세계 크기 전이
실패**가 먼저 관측됐다.

## 4. G3 — 학습 정책

정수 선형 5특징(`rule.cost`, `body_cost_sum`, `share_credit`, `dist[head]`, `fan_out`) + perceptron,
라벨은 오라클 최적 유도집합. 학습은 튜닝 분할에서만.

```text
OP-TRAIN tuning_split=K2x4worlds epochs=200 train_ops=9800 w=[6 -1 0 1 -1]
```

**주목**: `share_credit` 가중치가 **0** 으로 학습됐다. 즉 이 특징은 학습 과정에서 채택되지 않았다.
이 사실이 §6 의 실패를 직접 설명한다.

## 5. G4 — paired 비교 (8시드, 테스트 K=3,4)

| 세계 | exact | 복합 | dist | cost | 최강정적 | learned | d_best |
|---|---|---|---|---|---|---|---|
| Tree-U-K3 | 6 | 8 | 6 | 9 | 6 | 6 | 0 |
| Tree-U-K4 | 8 | 10 | 9 | 12 | 9 | 9 | 0 |
| Tree-W-K3 | 9 | 9 | 18 | 9 | 9 | 9 | 0 |
| Tree-W-K4 | 12 | 12 | 25 | 12 | 12 | 12 | 0 |
| Shared-U-K3 | 4 | 6 | 4 | 7 | 4 | **5** | **+1** |
| Shared-U-K4 | 5 | 8 | 6 | 9 | 6 | 6 | 0 |
| Shared-W-K3 | 7 | 7 | 11 | 7 | 7 | 7 | 0 |
| Shared-W-K4 | 9 | 9 | 18 | 9 | 9 | 9 | 0 |

- **사전 등록 K1** (학습 vs 튜닝 복합): 4승 0패 4무, mean −6/8 → **PASS**
- **실질** (학습 vs 사후 최강 정적 포트폴리오): **0승**, 7무, 1패 → **이득 없음**

학습 팔이 한 일은 정적 포트폴리오의 **스위치 재현**이다(균일 비용이면 거리 팔, 가중이면 비용 팔).

## 6. G5 — 분포 전이 (비용비율 × shared × K, 12점)

| 세계 | exact | dist | cost | 최강정적 | learned | d_best |
|---|---|---|---|---|---|---|
| R1-Tree-K3 | 9 | 9 | 12 | 9 | 12 | +3 |
| **R3-Tree-K3** | 9 | 14 | 15 | 14 | **9** | **−5** |
| **R3-Tree-K4** | 12 | 19 | 22 | 19 | **12** | **−7** |
| R5-Tree-K3 | 9 | 18 | 9 | 9 | 9 | 0 |
| R5-Shared-K3 | 10 | 21 | 10 | 10 | **22** | **+12** |
| R5-Shared-K4 | 13 | 28 | 13 | 13 | **29** | **+16** |

```text
OP-TRANSFER-SUMMARY learned_vs_best_static wins=2 losses=8 ties=2 n=12   -> OP-G5-NOGAIN
```

**학습되는 것**: 비용 비율 3 의 Tree 구간에서 학습 팔이 **exact 에 도달**하며 정적 팔을 이긴다(−5, −7).
비용/거리 트레이드오프는 학습된다.

**학습되지 않는 것**: 공유 lemma 가 압도적으로 싼 구간(R5-Shared)에서 그 lemma 를 쓰지 못해 +12, +16.
`share_credit` 가중치가 0 으로 학습된 결과와 일치한다.

## 7. K 판정

| 게이트 | 판정 | 근거 |
|---|---|---|
| K1 학습 > 최강 정적 | **실질 FAIL** | 사후 최강 대비 0승, 전이 2승 8패 |
| K2 정적 복합 = 학습 | 해당 없음 | 정적 복합이 학습과 동등하지 않음(오히려 열세) |
| K3 커널 검증률 | 미발동 | exact tier 에서 유도 결과 동일(100%) |
| K4 exact 표기 | 준수 | 전 점 원자 ≤ 13, scaled-probe 없음 |
| K5 분할 누출 | 준수 | 튜닝 K=2 / 테스트 K=3,4 |

## 8. 원인 (관측 · 가설 구분)

- **관측**: `share_credit` 가중치 = 0. R5-Shared 에서 학습 팔이 exact 의 2.2~2.3배 비용.
  R3-Tree 에서는 exact 달성.
- **관측**: 정적 팔들이 서로 다른 구간을 지배하고, 그 구간 경계는 world-level 성질(비용 균일 여부,
  공유 lemma 의 상대 비용)로 결정된다.
- **가설**: 규칙 수준 선형 점수는 "공유 lemma 를 먼저 유도하면 목표 K 개가 동시에 싸진다"는 **전역
  이득**을 표현하지 못한다. 그 이득은 단일 규칙의 특징이 아니라 **남은 목표 집합에 대한 기대 절감**이다.
  다음 실험이 노릴 지점이 여기다(예: 목표 집합 상태를 특징으로 넣는 조건부 정책).

## 9. 경계 (주장하지 않는 것)

- 픽스처 계열은 손으로 만든 2×2 격자 + 비용비율 격자(원자 ≤13)다. 규모 일반화 미검증.
- 학습 모델은 단일 선형(5특징, perceptron 200 epoch)이다. 비선형·상태 조건부 정책은 미시험.
- 이 반증은 **"규칙 수준 정적/선형 순서 정책"** 에 대한 것이다. 순서 학습 전체의 불가능을 주장하지 않는다.
- G5 는 exact tier 안에서만 측정했다(scaled-probe 없음).

## 10. 실행

```bash
cd /research/dlm_v0.0407b
bash experiments/order_policy/run.sh      # 판정 표 + 드리프트 게이트, 약 1초
./verify.sh                                # S0407B 섹션 포함
```

마커: `OP-SUBSTRATE-PASS`, `OP-K1`, `OP-DIAG`, `OP-TRANSFER-SUMMARY`, `OP-G5-NOGAIN`,
`OP-DRIFT-GUARD-PASS`, `V-0407B-ORDER-POLICY-PASS`.

`OP-DRIFT-GUARD-PASS` 는 이 문서에 고정된 값(사전 등록 4승 / 사후 0승 / 전이 2승 8패)과 실측이
다르면 FAIL 한다. 결론이 바뀌면 문서를 다시 쓰게 만드는 장치다.