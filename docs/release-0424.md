# DLM 0.0424 — 비항진 B 게이트 + 결합(쌍+방향) A 판정 + 판정 강화

사전 등록: `/research/dlm-basis-prereg-0424.md` (측정 전 고정).
0423 감사 지적: B support 게이트가 **항진명제**였고(atom 집합 = support 합집합), A4 는 0418 방향을 쓰지 않았고,
최종 트리 문서가 낡았고, V- 수/소요시간이 문서에 없었다. 0424 는 그 넷을 고친다.

## 1. B — closure 지지 + sham 탐지 (`V-0424-CLOSURE-SUPPORT-PASS`)

- 입력: 0062 실행 1건의 42문장 support 토큰 + **커널 closure 615개**(`closure.txt`, support 합집합 69와 다름)
  + sham 문장 1개(`imports_main_not_a_symbol`, closure 에 없음).
- 결과: 실제 문장 결손 **0/78**, sham 결손 **1 탐지**. 비항진 증거 `closure 615 > support_union 69`.
- Maru 재계산: `CS-MARU real_missing=0 sham_missing=1` → `CS-PARITY-PASS`.
- 변이 2종: closure 원자 1개 제거 → real_missing=1 FAIL, sham 기대 결손 0 변조 → FAIL.

경계: 이 게이트는 "문장이 closure 원자에 지지된다"를 검사한다. 산문→원자 **이해 경로**는 0/42(파서 부재)이며,
§4 철회 표에 기각으로 등재했다.

## 2. A — 결합 루프: 0415 집합 라벨 + 0418 사전 방향 (`V-0424-COMBINED-SETLABEL-PASS`)

- 0423 pair 특징 6개 + 0418 방향 특징 2개(`p̂×32`, `dir = (ê≤2 ? +8 : −8)`).
- 학습 시드 61–63, 평가 64–69 (0423 과 동일).

| 팔 | pe (낮을수록 좋음) |
|---|---|
| combined (쌍+방향) | 53 |
| pair_only (0423) | 53 |
| prop (커널 단일판정) | **3** |
| rand | 39 |
| scramble | 56 |
| oracle | 0 |

- **H1 기각(SL-L4 FAIL)**: 방향 특징을 더해도 결과가 동일(53). `prop`(3) 이 여전히 최선.
- 0415 전제 재측정도 유지 기각: single 828‰ vs pair 312‰.

## 3. 판정 강화

- B 는 비항진(closure 입력 + sham 대조)이며 변이 2종.
- DL/CI/LP/RS/SL 각 변이 2종 유지.
- 드리프트 게이트(`V-0423-STATUS-SYNC-PASS`)는 0423/0424 시점에 canonical 0422c/d/e 3쌍만 대조했다.
  0426 에서 7쌍(0422c/d/e/0423/0424/0425/0426)으로 확장했다.
- 이 문서와 status 문서에 `verify.sh` **wall time 과 V- 수**를 기록한다(wall=932s, PASS 71).

## 4. §K 판정

| 주장 | 판정 | 근거 |
|---|---|---|
| 0423 의 "support ⊆ atoms" 는 커널 지지 증거다 | **철회** (항진) | 0424 B 재설계 |
| 최종 문장이 closure 원자로 지지된다 | **채택** | `CS-B-PASS`, `CS-MARU-PASS` |
| 산문 이해 경로가 있다 | **기각** (0/42, 파서 부재) | status §4 철회 표 |
| 0415 집합 라벨 전제(쌍이 더 활성) | **기각** | single 828‰ vs pair 312‰ |
| 방향 특징을 더하면 집합 제안기가 개선된다 (H1) | **기각** | combined 53 = pair_only 53, prop 3 |
| 0422c/d/e/0423 의 수치 | 유지 | 이 릴리스는 그 수치를 바꾸지 않는다 |

## 5. 경계와 남은 일

- C축의 proof-state ranker / sparse routing 정책은 아직 새 측정이 없다(0425 후보). 0424 는 C 를 건드리지 않는다.
- B 픽스처는 단일 소스·단일 실행이다.
- A 의 pair 정의는 `pe` 기반이며 0415 의 "판정 벡터 변화" 정의와 직접 비교하지 않는다.

## 6. 재현

```bash
cd /research/dlm_v0.0424
BIN=/tmp/cs_bin OUT=/tmp/cs_out bash experiments/closure_support/run.sh   # ≈1s
BIN=/tmp/sl_bin OUT=/tmp/sl_out bash experiments/setlabel/run.sh          # ≈2s
./verify.sh
```