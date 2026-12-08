# DLM 0.0423 — B축 support 게이트 + A축 후보집합(쌍) 라벨 + 판정 강화

이 릴리스는 새 발견을 주장하기 위한 것이 아니다. 0422c/d/e 의 판정을 **감사 지적에 맞춰** 보강하고,
B축에 **새 릴리스 트리 안의 게이트**를 세우는 것이 목적이다.

## 1. B축 — 최종 문장 support ⊆ 커널 원자 (`V-0423-B-SUPPORT-RETRO-RETRACTED`)

- 픽스처: `experiments/reading_support/fixture.txt` — `dlm_v0.0062` mnist 실행(20261207-083527)의
  42문장 support 원자를 동결한 데이터(문장 42, 원자 69).
- 검사: 각 문장의 support 원자가 전부 원자 집합에 있는가. 레벨별로 센다.
- 결과: 결손 **0/69**, N1..N9 전 레벨 missing=0. `RS-SUPPORT-PASS`.
- Maru 독립 재계산: 문자열 membership 만으로 같은 검사를 다시 수행 → `RS-MARU sentences=42 bad=0`.
- 변이 2종: (a) 원자 1개 제거 → bad=1 `RS-PARITY-FAIL`, (b) 기대 결손 수 0→1 → `RS-PARITY-FAIL`.

경계: 이 게이트는 "문장이 커널 원자에 **지지된다**"만 검사한다. 산문→원자 **이해 경로**는 여전히 0/42
(파서 부재, `/research/lang-coverage-0062.md`). 이해–생성 왕복은 IR 수준에서만 닫혀 있다.

## 2. A축 — 후보 집합(쌍) 라벨 (`V-0423-SETLABEL-PASS`)

0415 는 "단일 후보 라벨은 희소(1/9), 쌍 라벨은 활성(2/2)" 이라 적었다. 같은 픽스처 문법에서 재측정했다.

- 정의(측정 전 고정, 사후 기록 명시): single active = `pe(cand) != pe(baseline)`;
  pair interaction = `pe(a_i & a_j) < min(pe(a_i), pe(a_j))`; 관측과 모순되는 쌍은 후보에서 제외.
- 학습 구간 시드 61–63, 평가 구간 시드 64–69, 특징 6개(마스크 크기·원자 크기·단일 pe·bias), 정수 대각 LSQ.

| 항목 | 값 |
|---|---|
| single active | 169/204 = **828‰** |
| pair interaction | 60/192 = **312‰** |
| arm pe (낮을수록 좋음) | base 69 · **learn 53** · prop 3 · rand 39 · scramble 56 · oracle 0 |

- **0415 전제는 이 지표에서 재현되지 않는다** (`SL-L1 FAIL`): 쌍 상호작용이 단일 활성보다 **덜** 활성이다.
- **학습 제안기는 무작위에 진다** (`SL-L3 FAIL`): 53 > 39. 커널 단일 판정을 쓰는 `prop` 이 3 으로 최선.
- Maru 재계산: 선택 쌍 마스크 `pair_err=11 mask_exact=0`, 변이 2종(선택 마스크·참 마스크) 거부.

## 3. 판정 강화 (감사 지적 4)

| 판정 | 이전 변이 | 0423 |
|---|---|---|
| DL 방향 학습 | 선택 마스크 1종 | + 참 마스크 반전 (2종) |
| CI 외연 3 | 선택 마스크 1종 | + 참 마스크 반전 (2종) |
| LP 학습 점수 | 기대 인덱스 1종 | + 가중치 0 (2종) |
| RS support | — | 원자 제거 + 기대값 변조 (2종) |
| SL 집합 라벨 | — | 선택 마스크 + 참 마스크 (2종) |

## 4. status↔release 자동 드리프트 (`V-0423-STATUS-SYNC-PASS`)

`verify.sh` S0423S 가 `/research/dlm-basis-status-0422c/d/e.md` 와 각 트리 `docs/release-0422*.md` 의
핵심 수치를 **자동 대조**한다(불일치 시 exit 1). 수기 대조 주장을 게이트로 바꿨다.

## 5. §K 판정

| 주장 | 판정 | 근거 |
|---|---|---|
| 최종 문장 42개가 커널 원자로 지지된다 | **채택** | `RS-SUPPORT-PASS`, `RS-MARU-PASS` |
| 산문 이해 경로가 있다 | **기각(부재)** | 이해 경로 0/42 (파서 없음) |
| 0415 의 "집합 라벨이 더 활성" | **기각** (이 지표) | single 828‰ vs pair 312‰ |
| 학습 쌍 제안기가 무작위를 이긴다 | **기각** | learn 53 > rand 39 |
| 커널 단일 판정 제안기가 유효하다 | **채택** | prop 3 vs base 69 |
| 0422c/d/e 판정 | 유지 | 이 릴리스는 수치를 바꾸지 않는다 |

## 6. 경계

- B 픽스처는 단일 소스·단일 실행(0062, mnist/main.py)이다. 다른 소스로의 일반화는 미검증.
- support 원자는 정규화 토큰으로 비교한다(공백→`_`, 괄호 제거). 원자 내부 구조 비교는 하지 않는다.
- A 축의 pair 정의는 `pe` 기반이다. 0415 의 "판정 벡터 변화" 정의와 다르므로 수치를 직접 비교하지 않는다.
- 두 실험 모두 사후 등록이다(`/research/dlm-basis-prereg-0423.md` 참조). 다음 판정부터 사전 등록한다.

## 7. 재현

```bash
cd /research/dlm_v0.0423
BIN=/tmp/rs_bin OUT=/tmp/rs_out bash experiments/reading_support/run.sh   # ≈1s
BIN=/tmp/sl_bin OUT=/tmp/sl_out bash experiments/setlabel/run.sh          # ≈2s
./verify.sh                                                              # 전체 게이트
```