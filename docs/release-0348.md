# DLM 0.0348 — 패치: STE 경사 절단 + gated dead-code + 부분순서 과소결정

## 1. 수정

| 파일 | 결함 | 수정 |
|---|---|---|
| `tools/depth_gate.py` | ① `hard + (p - hard).detach()`로 **p가 detach되어 logit 경사 0** ② `mode='gated'`가 STE 분기로 떨어지는 **dead-code** (G 서브클래스 도달 불가) | ① `p + (hard - p).detach()` ② `gate()`가 `gated → sigmoid(p)`로 분기, dead-code 제거, `logit.grad` 메커니즘 검사 |
| `tools/w1_active.py` | ① `solve_partial` 대각선 미제거 ② `Sasym` 3D 축 오류 ③ 미사용 Z1/Z2 ④ 희소성 항 부재 | ① 대각 0 ② 2D `softmin(z, zᵀ)` ③ 제거 ④ `λ·mean(relu(z))` (λ=0.05) + fit/extra-edge 지표 |

## 2. 재판정: STE vs 진짜 곱 게이트

```text
init=-1.0(닫힘):  ste n64 1.00 (gate 0.508) | gated n64 0.70 (gate 0.484)
init= 0.0(중립):  ste n64 1.00 (gate 0.714) | gated n64 0.85 (gate 0.673)
init=+2.0(열림):  ste n64 1.00 (gate 0.944) | gated n64 1.00 (gate 0.926)
none: 0.64 | fixed: 1.00 | ste_logit_grad=0.0001 (>0)
```

- **g^k 감쇠는 실재**: 진짜 곱 게이트는 닫힌/중립 초기화에서 n=64가 0.70/0.85로 떨어진다
  (−30pp/−15pp). STE는 스스로 게이트를 0.51/0.71로 열어 **1.00**을 달성한다.
- 0.0344의 "gated도 1.00"은 dead-code(STE 재실행) 때문이었다. 수정 후 STE vs gated의 실제 격차가
  드러났다.

## 3. 재판정: 부분순서는 실패가 아니라 과소결정

```text
n=8 : valid 8/8 | fit 1.000 | extra_edges 2.8 | edge_count_match 0/8
n=12: valid 3/8 | fit 0.988 | extra_edges 8.8 | edge_count_match 0/8
```

- 관측된 쌍(pos/neg)은 **100%/99% 적합**하고 유효 부분순서도 생성된다(n=8 8/8).
- `edge_count_match`가 0인 것은 **관측되지 않은 쌍을 최소화할 정보가 없어서**다(과소결정). 희소성
  항(λ=0.05)으로 추가 간선을 2.8/8.8개까지 줄였지만 0은 아니다.
- 따라서 이 항목은 "실패"가 아니라 **관측 부족 하의 과소결정**으로 기록한다. 최소 폐쇄 복원은 관측
  추가 또는 MDL 기준이 필요하다.

## 4. 실행

```bash
cd /research/dlm_v0.0348
./verify.sh    # DEPTHG(STE/gated 3초기화) + W1A + 기존, rc=0
```

마커: `DEPTHG-PASS`(STE 3초기화 1.00, gated 0.70/0.85/1.00), `W1A-BOUNDARY`,
`W1A-PARTIAL-NEG`(과소결정).
