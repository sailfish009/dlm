# DLM 0.0332 — Pair-Transformer 블록: 삼각 합성 + Noisy-OR + NAF 게이트

6건의 구현 결함(0.0307–0.0331)을 걷어낸 뒤, 트랜스포머를 **쌍 텐서 위의 연역 블록**으로 재조립한다.

```text
상태:  R ∈ [0,1]^{n×n×C}  (C=2, 역할-정규화: 채널0=first, 채널1=second)
블록:  C = clamp(R_p @ diag(g) @ R_q)      # 삼각 합성 + NAF 게이트 g=1-P(node)
       R ← 1 - (1-R)(1-C)(1-s·R)           # Noisy-OR + 학습된 자기합성 게이트 s
       가중치 공유 T=4 반복, readout = f(R[a,b], node feats)
과제: 엔티티 전단사 치환 + 술어 채널 치환, 하드 네거티브(1-hop만/순서 반대)
```

## 1. 메커니즘 테스트 (`PB-SMOKE-PASS`, 빠른 게이트)

이번 루프의 새 규율 — **출력이 아니라 메커니즘을 검사**:

```text
autograd            : True  (경사가 블록 전체로 흐름)
structure_sensitive : True  (간선 하나 바꾸면 출력 변화)
channel_equiv       : True  (채널 치환에 출력 불변 — 역할 정규화 + 양방향 합성)
entity_perm_equal   : True  (엔티티 전단사 치환에 출력 불변)
```

## 2. 학습 결과 (`PB-FULL-PASS`, 야간)

```text
T=4 seed=0: acc 0.995, hard_neg 0.990, self_gate 0.603
T=4 seed=1: acc 0.975, hard_neg 0.950, self_gate 0.566
```

- 엔티티+술어 동시 치환 + 하드 네거티브에서 **0.975–0.995**.
- **자기합성 게이트가 학습으로 활성화**(0.5 → 0.57–0.60): 블록이 R∘R 경로를 스스로 일부 사용.
- 6건의 결함 이전 A1(0.43)/A2b(헤드 중복) 결론과 달리, **관계 합성 연산자를 주면 블록이 이를
  학습**한다.

## 3. 정직한 경계

- 라벨은 과제 규칙(∃c first∧second)에서 생성 — **감독 능력 테스트**이지 라벨 0 발명이 아니다.
- 채널 동변성은 **역할 정규화 + 양방향 합성**으로 구성상 성립한다. 술어 이름→역할 발견은 아님.
- 깊이 외삽(학습 2-hop → 평가 4-hop+)은 아직 측정하지 않았다.
- self_gate는 채널 평균 스칼라이므로 "R∘R 발견"이라기보다 게이트 활성화 수준이다.

## 4. 실행

```bash
cd /research/dlm_v0.0332
./verify.sh              # PB 스모크 + 기존 게이트
./verify_nightly.sh      # 6m03: PB 전체 학습 포함
```

마커: `PB-SMOKE-PASS`, `V-0332-PB-SMOKE-PASS`, `PB-FULL-PASS`, `V-0332-PB-PASS`.
