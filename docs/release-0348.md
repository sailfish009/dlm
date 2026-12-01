# DLM 0.0348 — 패치: STE 경사 절단 + 부분순서 대각/축 수정 (재판정)

## 1. 수정

| 파일 | 버그 | 수정 |
|---|---|---|
| `tools/depth_gate.py` | `hard + (p - hard).detach()` → **p가 detach되어 logit 경사 0** (ste≡fixed) | `p + (hard - p).detach()` + `logit.grad` 메커니즘 테스트 |
| `tools/w1_active.py` | `solve_partial`이 **대각선 미제거**(자기루프) + `Sasym`이 **3D 축 오류** | 대각 0 + 2D `softmin(z, zᵀ)` 비대칭성 |

## 2. 재판정

```text
DEPTHG mechanism ste_logit_grad=0.0001  (경사 비영)
ste   init=0.0: n32 1.00 | n64 1.00 | gate 0.714   ← 중립 초기화에서도 학습됨
gated init=0.0: n32 1.00 | n64 1.00 | gate 0.714
ste   init=2.0: n32 1.00 | n64 1.00 | gate 0.944
none          : n32 0.69 | n64 0.64
fixed         : n32 1.00 | n64 1.00

W1A partial n=8 : valid 7/8  (이전 1/8) | edge_count_match 0/8
W1A partial n=12: valid 2/8  (이전 0/8) | edge_count_match 0/8
```

- **깊이 판정 정정**: 0.0344의 "zero-gradient ste"는 사실상 fixed였다. 수정 후 **중립 init(0.5)에서도
  게이트가 0.714로 학습되어 n=64 1.00** — 게이트 학습은 가능하다. 0.0340의 실패(0.91/0.81)는
  sigmoid 0.5→0.65 정체로 설명되며, 이번 결과는 "학습 신호가 약하면 정체, 충분하면 1.00"으로 정리.
- **부분순서 정정**: 자기루프/축 오류를 고치자 유효 비율이 7/8·2/8로 올라갔지만 **간선 수 복원은
  여전히 0/8** → `W1A-PARTIAL-NEG`는 "구조 복원 실패"로 유지(자동 무효는 해소).

## 3. 실행

```bash
cd /research/dlm_v0.0348
./verify.sh    # DEPTHG(새 지표) + W1A + 기존, rc=0
```

마커: `DEPTHG-PASS`(경사 비영/중립 init 1.00), `W1A-BOUNDARY`, `W1A-PARTIAL-NEG`(구조 복원 실패).
