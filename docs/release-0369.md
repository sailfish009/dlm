# DLM 0.0369 — PD 4-arm 분해: λ가 본질, ρ는 단독으로 무효, blame은 λ가 아니다

## 1. 왜 분해하는가

0.0362의 PD 이득은 세 가지가 뒤섞여 있었다: ① λ 선형항 ② ρ 2차 증강항 ③ 평균 스케일 변경.
4-arm으로 분리했다.

```text
A: mean only                 (pair + marg + trans.mean + cyc.mean)
B: + ρ 2차 증강항            (λ 없음)
C: + λ 선형항만              (ρ 없음)
D: + both                    (0.0362 현행)
```

## 2. 결과 (`PDA-PASS`)

```text
전순서 n=32/48/64 (2시드):   A 0/2  B 0/2  C 2/2  D 2/2
부분순서+관측 n=12 (3시드):  A 0    B 0    C 3/3  D 3/3
blame (3시드, 30평가):       top-1 0.10, top-3 0.33
```

- **λ가 본질**: λ가 있는 C·D만 전부 통과, ρ만 있는 B는 **A와 동일하게 0**.
- **ρ는 λ 위에 아무것도 더하지 않는다**(C = D). 즉 0.0362의 이득은 2차 벌점이 아니라
  **듀얼 승수의 누적 증폭**에서 나왔다.
- **n=64·부분순서에서도 재현** (이전에는 n≤48·전순서만).

## 3. 정직한 음성: λ는 blame이 아니다

계획(방향 1)은 "λ 상위가 충돌 제약을 지목한다"였다. 측정 결과 **top-1 0.10, top-3 0.33** —
λ는 **지속적으로 어려웠던 제약의 이력(history)** 이지 **현재 위반의 지목자(blame)** 가 아니다
(승수는 위반이 사라져도 남기 때문).

→ 이산 계층으로 넘길 신호는 **λ가 아니라 잔차(residual)** 여야 한다. 잔차는 정의상 현재 위반과
일치한다. **계획 수정 1건**: "blame 브릿지 = λ" 폐기, "blame = residual, λ = 난이도 이력".

## 4. 게이트 분리 (verify.sh 6분 → 5m41)

누적 회귀가 15m51까지 늘어 규율(빠른 게이트)을 벗어났다. 무거운 역사적 게이트를
`verify_nightly.sh`로 옮겼다.

- 이동: TD7, W1S, W2b, DEPTH, DEPTH2, DEPTHG, W1A, PD(구), CEGIS, REACH, NAFM, LOOPV0, COMP, MB
- `verify.sh`: **5m41, rc=0** (현재 릴리스 게이트 PDA + 빠른 회귀 46섹션)
- `verify_nightly.sh`: 위 + 이동분 + W1C/PB full + fresh seeds

## 5. 실행

```bash
cd /research/dlm_v0.0369
./verify.sh                    # 5m41
./verify_nightly.sh            # 전체(≈18분)
python3 tools/pd_arms.py       # 118s
```

마커: `PDA-PASS`, `V-0369-PDA-PASS`.
