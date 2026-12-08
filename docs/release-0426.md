# DLM 0.0426 — 학습기·누설·오라클 결함 수정 (감사 반영) + A4 결합 팔 재측정

감사 지적(비중심 대각 LSQ 부호 고정, 테스트 정답 누설, combined≡pair_only, 랭커 패리티 불일치,
ci_check OR/AND 불일치, 팔별 독립 롤아웃 부재)을 코드에서 고치고 **전부 재측정**했다.

## 1. 수정 내역

| 결함 | 수정 |
|---|---|
| 비중심 대각 LSQ가 음수 가중치를 못 만듦 | 세 학습기 모두 **중심화 릿지**(`w = S·Sxy/(Sxx+λ)`, 절편 포함)로 교체 → 부호 자유 |
| 테스트 시점 정답 누설(`spe=sl_pe`) | 관측만 쓰는 `sl_obs_err`(neg 미차단 + pos 차단)로 교체. 진실은 라벨(pe)에만 사용 |
| 방향 특징이 후보 전원 동일 | `f6 = dir_sign·(tgt−src)` 하나만 사용(`dir·popcount` 는 f0 중복이라 제거, `f7 = 0`) |
| `rand` 팔이 균등하지 않음 | reservoir sampling |
| route 특징 방향 오류 | `indeg(x)·outdeg(y)` 로 정정(이득 ∝ |Anc|·|Desc|) |
| 팔이 같은 그래프를 공유 | 팔별 독립 롤아웃 + 방출 시점 스냅샷 |
| 랭커 패리티가 도달 수만 검사 | `rt_check.l` 에 특징 내적·argmax 재현(`RT-PICK-PASS`) 추가 |
| `ci_check.l` neg 검사가 OR | C와 같은 **전칭(AND)** 검사로 수정 |

## 2. A축 재측정 (A4 결합: 0415 집합 라벨 + 0418 방향)

`SL-WEIGHTS w1=4987 w2=2367 w3=469 w4=0 w5=0 w6=0 w7=-4938 w8=0 bias=-22 (1-based; f6(0-based)=w7)`
`SL-ARM base=69 combined=18 pair_only=38 prop=31 rand=44 scramble=38 oracle=0`
`SL-PICK-DIFF combined/pair_only 선택이 다른 세계 2/6`
`SL-DIRFEAT-VAR PASS 후보별 방향 특징(f6) 변이 6/6 · w7=-4938 (1-based, f6(0-based)=w7)`

- **H1 채택(SL-L4 PASS)**: combined 18 < pair_only 38, prop 31, rand 44, scramble 38.
- 즉 **0418 방향 사전은 결합 팔에서 실제로 기여**한다(선택 2/6 세계에서 달라짐). 0424의 "기각"은
  f6 중복항(±popcount) + 비중심 LSQ가 만든 허수였다.

## 3. C축 재측정

- 관측 배분(0422e 재측정): `learn pe=3581 total=28,677/world`(시드0), `3,075 / 33,620`(시드4000) vs
  qbc `0 / 8,259`·`0 / 8,606` → **기각 유지**(이제 올바른 학습기로 측정).
- route(0425 재측정): `learned=173 static=123 rand=187 scramble=182 oracle=476` → **C1 기각 유지**
  (learned 173 > static 123 이지만 rand 187·scramble 182 에 짐).
- 랭커 패리티: `RT-PICK-PASS`(특징 내적·argmax 재현) + 변이 2종.
- A4 팔 합계 오라클: `ARM-PARITY-PASS` — 팔별 선택 마스크로 18/38 을 Maru 가 독립 재계산, 기대 변이 거부.

## 4. §K 판정

| 주장 | 판정 | 근거 |
|---|---|---|
| 0424의 "방향 특징 무효"는 측정이다 | **철회**. 상수 특징 + 비중심 LSQ의 산물 | §1·§2 |
| 0418 방향 사전은 결합 팔에서 기여한다 | **채택** | `SL-L4 PASS` (18 < 38) |
| 커널 단일판정 제안기 최선(0423) | **철회**. 그 prop 은 정답 누설 수치였다 | §1 |
| 0422e 배분 학습 기각 | **유지** (올바른 학습기로도 미달) | `UB-LEARN-ARM` |
| 0425 route 기각 | **유지** (learned 173 > static 123 이나 rand 187·scramble 182 에 짐) | `RT-ARM` |
| 랭커 네이티브 재현 | **채택** (이번에는 랭커 추론을 재현) | `RT-PICK-PASS` |

## 5. 경계

- A4 결합 팔은 N=8·외연 3–4·20세계 규모다. 규모 일반화는 미검증.
- 학습기 교체로 0422e/0423~0425의 기각 수치가 **모두 바뀌었다**. 이전 트리의 수치는 그 트리의
  결함을 포함한 값이며, 여기 수치와 섞어 인용하지 않는다.
- B축 closure 게이트(0424)는 변경 없음.

## 6. 검증

- `./verify.sh`: exit **0**, wall=**927s**, V- 줄 **77**개 / PASS **73**개 / RETRO-RETRACTED **2**개 (self-record).
  `V-0426-K-SECTION-PASS` 가 §K 본문을 직접 검사한다(필수 수치 존재·금지 문자열 부재).
  철회 표기 2건(`V-0423-B-SUPPORT-*`, `V-0424-COMBINED-SETLABEL-*`)은 역사 기록용이며 PASS 집계에서 제외했다.

## 7. 재현

```bash
cd /research/dlm_v0.0426
BIN=/tmp/sl_bin OUT=/tmp/sl_out bash experiments/setlabel/run.sh
BIN=/tmp/rt_bin OUT=/tmp/rt_out bash experiments/route/run.sh
BIN=/tmp/ub_bin OUT=/tmp/ub_out bash experiments/headroom/run.sh
./verify.sh
```
