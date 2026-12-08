# DLM 0.0427 — 선행 버그 2건 수정 후 재측정 (리뷰 반영)

리뷰에서 지적된 측정 오염 2건을 코드에서 고치고 재측정했다. **판정 방향은 유지, 크기는 축소**됐다.

## 1. 수정

| 결함 | 위치 | 수정 |
|---|---|---|
| `bsc = -1` 초기값 → 점수가 전부 음수인 스텝에서 질의 조기 중단 | `experiments/headroom/src/ub.c:396` | `have` 플래그로 첫 후보를 항상 선택 |
| 평가 루프에서 `sl_dir_prep()` 미호출 → 학습 세계의 방향 마스크 재사용 | `experiments/class_invent/src/ci.c` 평가 루프 | 세계마다 `sl_dir_prep()` 호출 |

## 2. 재측정 (0426 → 0427)

| 항목 | 0426 (오염) | 0427 (수정) |
|---|---|---|
| 배분 학습 pe (시드0/4000) | 3,581 / 3,075 | **573 / 625** |
| 배분 학습 total/world | 28,677 / 33,620 | **14,105 / 14,413** |
| A4 결합 pe | 18 | **27** |
| A4 선택 차이 | 이전 6세계 중 2세계 | **6세계 중 1세계** |

`SL-ARM base=69 combined=27 pair_only=38 prop=31 rand=44 scramble=38 oracle=0`
`UB-LEARN-ARM m=8 seed0: learn pe=573 total/world=14105 | qbc pe=0 total/world=8259`

## 3. §K 판정

| 주장 | 판정 | 근거 |
|---|---|---|
| 배분 학습이 QBC를 이긴다 | **기각 유지** (573/625 vs 0) | `UB-LEARN-ARM` |

`SL-ARM base=69 combined=27 pair_only=38 prop=31 rand=44 scramble=38 oracle=0` (0427 재측정)
| A4 결합이 pair_only 를 이긴다 | **채택 유지** (`combined=27` < 38) | `SL-L4 PASS` |
| A4 효과 크기 | **축소**: 선택 차이가 6세계 중 2→1로 줄었다 | `SL-PICK-DIFF 1/6` |
| route C1 | **기각 유지** (173/123/187/182/476, rt.c 무관) | `RT-ARM` |

## 4. 경계

- A4 효과는 이제 6세계 중 1세계에서만 선택을 바꾼다. "발견"이 아니라 **픽스처 한정의 약한 신호**로 취급해야 하며,
  신규 시드 복제(리뷰 제안) 전에는 일반화 주장을 하지 않는다.
- 배분 학습은 여전히 pe>0 이며 total 도 qbc 보다 크다. 조기 중단 버그를 고쳐도 결론은 바뀌지 않는다.
- 0426 이하 트리의 해당 수치는 오염된 값이며, 현행 수치는 이 트리(0427)의 게이트다.

## 5. 검증

- `./verify.sh`: self-record 로 기록한다(아래 줄은 실행이 직접 갱신).

## 6. 재현

```bash
cd /research/dlm_v0.0427
BIN=/tmp/sl_bin OUT=/tmp/sl_out bash experiments/setlabel/run.sh
BIN=/tmp/ub_bin OUT=/tmp/ub_out bash experiments/headroom/run.sh
./verify.sh
```

- `./verify.sh`: exit **0**, wall=**937s**, V- 줄 **77**개 / PASS **73**개 / RETRO-RETRACTED **2**개 (self-record).
