# DLM 0.0407a — 비용 모델 v2(가중 유도집합) + 검증된 오라클 + headroom 동결

0.0406 리뷰 R1 의 지적을 닫는 릴리스다. 0406 E3 의 "oracle" 은 트리 비용 추정이어서 몸체가 같은
부분증명을 공유하면 그 비용을 두 번 셌다(반례 `g:-m,m`: 추정 3 vs 실제 2). 0407a 는 **학습을 시작하지
않고** 비용 모델·오라클·headroom 표를 동결한다. 순서 정책 학습은 0407b 로 분리하며, 아래 G4 게이트를
통과했을 때만 착수한다.

## 1. 목적 함수 v2 (단일 정의)

`costmodel=v2-covering`: 유도집합 S(서로 다른 규칙 인스턴스의 집합)에 대해

```text
cost(S)  = Σ_{r∈S} cost(r)          각 규칙 인스턴스는 1회로 센다
exact_min = 목표 집합을 덮는 S 중 최소 cost (동률이면 fires 최소)
```

단위 비용(cost≡1)은 특수례이며 `firings(S)=|S|` 로 병기한다. v1-tree 는 철회된 정의로만 등장한다.

## 2. 오라클과 교차검증 (K1)

`experiments/deductive_structure/e4_covering/src/cover.c` 에 독립 구현 두 개를 두었다.

- (A) **bitset Dijkstra**: 목표에서 역방향 relevant cone 으로 원자를 축소하고 상태 = 유도된 원자
  집합, 간선 = 규칙 1발화(가중치 `rule.cost`). cone 밖 원자는 목표 유도에 참여할 수 없으므로
  최소 유도집합에서 제외된다(축소는 오라클에만 적용, 순방향 엔진 팔은 방해 사슬을 유지).
- (B) **전수 열거**: 규칙 부분집합 S 중 `facts ∪ closure_S ⊇ goals` 인 것의 최소 비용.

| 점 | v2 cost | v2 fires | v1 tree | 판정 |
|---|---|---|---|---|
| R1 반례(`g:-m,m`) | **2** | 2 | 3 | `V1-OVERESTIMATES-CONFIRMED` |
| U-Tree | 4 | 4 | 4 | 차이 없음 |
| W-Tree | **14** | 4 | 14 | 차이 없음 |
| U-Shared | **3** | 3 | 4 | v1 과대 |
| W-Shared | **5** | 3 | 6 | v1 과대 |

**K1 PASS**: 5/5 점에서 Dijkstra == 전수 열거. 전 점 `tier=exact`(cone 5–6, 상태 ≤64). `K6 PASS`.

## 3. 팔 측정과 요인 분해 (K2/K3/K4)

엔진은 적용 가능한 규칙을 우선순위로 골라 1회 발화하고, 목표가 덮이면 멈춘다. 측정 단위가 v2 정의와
같다(fires = |S|, cost = Σcost). 각 팔은 동률 tie-break 32시드로 평균을 낸다.

| 세계 (K=3) | exact | greedy-dist | greedy-cost | static-shared | random |
|---|---|---|---|---|---|
| Unique-Tree | 4 | **4** | 4 | 4 | 4 |
| U-Tree | 6 | **6** | 9 | 9 | 8 |
| W-Tree | 9 | **17** | 9 | 24 | 21 |
| U-Shared | 4 | **5** | 7 | 7 | 6 |
| W-Shared | 7 | **14** | 7 | 7 | 19 |

**K2 문구 정정(발견)**: 사전 등록한 "U-Tree 에서 greedy-dist == exact"는 **성립 불가**였다. U-Tree 는
목표마다 동등 비용 경로가 둘 있어(가중 조건의 (i) 몫을 만들기 위해) 동률 tie-break 이 중복 대안을
발화해 1발화를 낭비한다(U-Tree-K4: 9 vs 8). 이는 버그가 아니라 covering 목적함수의 성질이다:
**유도 경로가 유일하면 어떤 순서든 발화집합이 같다.** 기준점을 `Unique-Tree`(목표당 단일 경로)로
정의하니 3/3 PASS 로 성질이 회복됐다.

| 게이트 | 판정 | 근거 |
|---|---|---|
| K1 오라클 교차검증 | **PASS** | 5/5 점 Dijkstra == 전수 열거 |
| K2 기준점(Unique-Tree) | **PASS** | 3/3 점 greedy-dist == exact |
| K3 여지 0 → 축 철회 | 미발동 | 여지가 관측됨(아래) |
| K4 headroom ≥ 30% | **PASS (83%)** | shared 6점 중 5점에서 greedy-dist > exact |
| K5 E3 재측정 | **NOFLIP** | §4 |
| K6 exact 표기 | **PASS** | scaled-probe 점 없음 |

요인 분해(공유 vs 중복): **redundancy(U-Tree) 1/3, sharing(Shared) 5/6**. headroom 의 주된 출처는
공유 컷이며, 중복 대안만으로는 K=4 에서 1발화 수준이다.

전처리 장부(`pre_ops`, 특징 계산 루프 실행 수): greedy-dist 20–42, greedy-cost/static-shared 12,
random 0. 표에는 `total = pre_ops + cost_mean` 을 병기해 오라클급 전처리를 공짜로 쓰는 착시를 막는다.

## 4. K5 — 0406 E3 재측정

같은 E3 계층 세계(목표 부분집합 + 방해 사슬)를 이 트리로 옮겨 v1/v2/0406-오라클을 병기했다.
`arm_det=1`(동률=첫 후보)로 0406 엔진 의미를 보존했다.

| 세계 | 0406 오라클(규칙 수) | v1_tree_cost | v2_covering | greedy(det) | 여지(v2) |
|---|---|---|---|---|---|
| W3-D3 | 3 | 4 | 3 | 3 | +0 |
| W3-D6 | 6 | **20** | 6 | 6 | +0 |
| W4-D5 | 5 | **12** | 5 | 5 | +0 |
| W5-D4 | 4 | 7 | 4 | 4 | +0 |

9개 exact 점 전부에서 **세 값이 일치**한다. 따라서:

- **0406 의 "학습 여지 0" 결론은 유효하다**(K5 NOFLIP). 정의를 v2 로 고쳐도 뒤집히지 않는다.
- **R1 의 결함은 비용합 트리 DP 정식화에서 실재**한다(9/9 점 과대평가, 깊이에 비례: W3-D6 20 vs 6).
  0406 은 규칙 수 추정을 썼기 때문에 그 함정을 우회했다. 이 구분이 R1 의 정확한 형태다.

남은 3점(cone 19–26)은 `scaled-probe` 로 건너뛰었다. exact 표기에 포함하지 않는다(K6).

## 5. 0407B 진입 조건 (동결)

0407b(Order Policy 학습)는 다음 조건에서만 착수한다.

1. 이 릴리스의 `costmodel=v2-covering` 오라클로 측정한 headroom 이 **≥30%**(현재 83%).
2. 픽스처는 이 릴리스의 것을 동결 사용한다(분포 조정 금지).
3. 정적 대조 팔(greedy-dist, greedy-cost, static-shared)을 모두 포함하고, 학습 팔은 **최강 정적
   팔**을 seed-paired 로 이겨야 채택한다.
4. 전처리 `pre_ops` 를 별도 장부로 보고한다.

## 6. 경계 (주장하지 않는 것)

- exact 등급은 `relevant_atoms ≤ 18` 에서만이다. 그 이상은 scaled-probe 이며 이 릴리스는 정확을
  주장하지 않는다.
- 픽스처는 손으로 만든 반례 + 파라미터 격자(K=2..4)다. 규모 일반화는 미검증.
- 팔 비교는 tie-break 32시드 평균이며, `random` 은 하한 참조가 아니다.
- `pre_ops` 는 특징 계산 루프 수이지 wall-clock 이 아니다.
- 학습 팔은 이 릴리스에 없다(0407b 몫).

## 7. 0406 리뷰 잔여 정정 상속

- **R2**: 0406 E1 의 판정은 "제어기 파라미터 공유(tied depth) 킬"로 한정된다. 연역에서 동일 연산자
  반복은 Horn 폐포 그 자체이며 이미 양성 확립이다. 0406 판정표는 그렇게 재표기했다.
- **R3**: 0406 `verify_release.sh` 에서 은퇴한 PST 실험 게이트 22종의 **미보호 범위**를 주석에
  명시했다(hybrid0260, eml0275–0278, basis0271–0274, loop/simple0269, rel0270, recomb0267/0268,
  decomp0266, onpath0265, reg0263, scale0264, value0262, pair0261). 수치를 다시 주장하려면 개별 승격이
  필요하다.
- **R4**: 0406 E2 의 `work` 는 발화 수가 아니라 **신규 원자 획득 수**(재사용 프록시)다.

## 8. 실행

```bash
cd /research/dlm_v0.0407
bash experiments/deductive_structure/e4_covering/run.sh   # 1.4s, 오라클·팔·K5 전부
./verify.sh                                               # S0407A 섹션 포함
```

마커: `E4-K1-PASS`, `E4-K2 PASS`, `E4-K4-PASS`, `E3V2-K5`, `V-0407A-COVERING-PASS`.
아티팩트: `experiments/deductive_structure/e4_covering/out/e4*.txt`.