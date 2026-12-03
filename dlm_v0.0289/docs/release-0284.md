# DLM 0.0284 — 코퍼스 재설계: 같은 개념을 같은 표기로 쓰는 문서를 함께 수집

0.0283의 권고(B)를 실행했습니다. 0.0281–0283에서 병목은 정규화가 아니라 **표기 중첩**이었고,
중첩은 수집 설계로 만들 수 있습니다.

## 무엇을 바꿨나

개념–원인–결과가 반복되는 문서쌍을 **의도적으로 함께** 수집했습니다(38 → 88 문서).

```text
Global_warming + Climate_change + Greenhouse_gas + Carbon_dioxide + Deforestation
Antibiotic_resistance + Antimicrobial_resistance + Antibiotic + Vaccine + Vaccination
Inflation + Monetary_policy + Interest_rate + Central_bank + Recession
Plate_tectonics + Subduction + Fault_geology + Earthquake + Tsunami
Photosynthesis + Cellular_respiration + Chlorophyll + Adenosine_triphosphate
Evolution + Mutation + Natural_selection + Speciation + Gene
Synapse + Neurotransmitter + Neuron + Dopamine + Action_potential
Combustion + Corrosion + Rust + Oxidation + Catalysis
Predation + Carrying_capacity + Population_growth + Ecosystem + Extinction
Bank_run + Recession + Liquidity_crisis + Deposit_insurance
```

추출기·지표·통제는 0.0282와 동일합니다(변경 없음).

## 결과 — 어휘 중첩이 구조적으로 생겼고, 방향 통제가 처음으로 갈렸습니다

```text
PAGES 88 url_train=70 url_test=18 hash_mismatch=0
SENTENCES 44768 causal=942 strict=734 hedged=208
AXIOMS 476 support_gt1=2
TEST_DOCS 17 causes=209 effects=205
SUSPICIOUS 19/476 (4.0%)

VOCAB axiom_causes=445 test_causes=206 overlap=45 axioms_with_fireable_cause=51/476

TOTAL all=[50, 39, 11]  strict=[44, 35, 9]  reverse=[14, 0, 14]  shuffle=[52, 3, 49]  none=[0,0,0]
SELFTEST derived=1 confirmed=1 PASS
```

| 지표 | 0.0282 (38문서) | 0.0284 (88문서) |
|---|---|---|
| 어휘 중첩 (overlap) | 2 / 262 | **45 / 476** |
| 발화 가능 공리 | 2 / 262 | **51 / 476** |
| 확인 도출 (all) | 0 | **39** |
| 확인 도출 (shuffle) | 0 | **3** |
| 확인 도출 (reverse) | 0 | **0** |

## 판정 — 방향성 증거가 처음으로 나타났습니다

1. **확인 도출 39건** (도출 50건 중 78%). 즉 학습한 인과 공리가 held-out 문서에서 **그 문서가
   독립적으로 말하는 효과**를 맞혔습니다.
2. **셔플 3건, 역방향 0건.** 같은 후보·같은 시드에서 효과 짝만 무작위로 바꾸면 39 → 3으로
   무너지고, 화살표를 뒤집으면 0입니다. **방향이 실제로 쓰였다는 증거**입니다.
3. **미확인 도출 11건**은 "문서가 말하지 않은 예측"이며 반증이 아닙니다. 별도로 셉니다.
4. 정밀도: 의심 항 4.0%(19/476)로 0.0282(5.0%)보다 개선됐습니다 — 문서가 늘면서 패턴이
   더 자주 맞습니다.

### 이 증거의 정확한 범위

- 이 측정은 **문서 간 일관성**입니다. 개입(intervention)으로 방향을 확정한 것이 아닙니다.
  방향은 텍스트 단서에서 읽은 가정이고, 그 가정이 성과를 만든다는 것(셔플·역방향 대조)을
  보인 것입니다.
- 항 매칭은 정규화된 문자열 비교입니다. 동의어 사전이 작아(25항목) 놓치는 동일 개념이 남습니다.
- `support_gt1=2`로 공리 수준의 다출처 지지는 여전히 낮습니다. 확인은 **문서 수준 사실**에서
  일어나고, 공리 수준 재현은 별개 문제입니다.

## 다음

```text
1) 관계형 fixture에 이 인과 데이터를 투입 (pst.c RELATOM 포팅 또는 인과형 2항 술어 fixture)
2) 항 매칭을 사람이 감사한 표준 사전으로 확장 (overlap 45 → 100+)
3) 개입형 검증: 시간 스트림(원인 관측 → 효과 관측)에서 선행 예측률 측정
```

## 게이트 (`verify_causal0284.sh` → `V0284-CORPUS2-PASS`)

```text
PURITY / DETERMINISM / HASH / LEAKAGE   기존 유지
ADEQUACY  88 pages, causal 942, axioms 476, suspicious ≤10%
DIRECTION confirmed(all) > 0 AND confirmed(all) > confirmed(shuffle) AND reverse ≤ shuffle
SELFTEST  지표 회귀(완전일치 1/1)
DOC       "문서 간 일관성이며 개입 검증이 아니다" 명시
V0284-CORPUS2-PASS
```
