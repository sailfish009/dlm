# DLM 0.0305 — A1: softmin(AND) vs softmax(OR) / A2: T3 회로 절제 (음성)

비천장 시험장 T1 위에서 **AND 연산자**가 실제로 필요한지, 그리고 T3 위 소형 트랜스포머의
최소 회로를 절제로 뽑을 수 있는지 시험했다.

## 1. A1 — 연산자 해체 (`A-OPERATOR-PASS`)

T1(3-hop)을 미분가능 규칙공간으로 학습:
`S[h] = max(S[h], Σ_{q,r} softmax(score[h]) * AND(S[q],S[r]))`, AND는 product t-norm.
표준 attention 팔은 본문 AND 없이 softmax 집계만.

| 팔 | eval B 정확도 (2 시드) |
|---|---|
| attn (softmax only) | **0.43** |
| prod (AND, uniform OR) | **0.91** |
| dual (AND + softmax OR) | **0.91** |

- **AND가 결정적**: softmax 단독 0.43 → AND 추가 0.91. 0.0270의 "타입 어텐션 null"과 달리,
  여기서는 **논리곱 연산자**가 병목이었다.
- **softmax OR의 추가 이득 0**: dual == prod. 규칙 후보가 소수인 이 규모에서는 OR 집계를
  학습할 필요가 없다(정직한 음성).
- 파라미터: score tensor 125개. 2 시드, 600 스텝.

## 2. A2 — T3 회로 절제: 학습 실패(음성)

T3(알파-치환) 위 2층 트랜스포머(사실 토큰 + 질의 토큰)를 학습하려 했으나:

```text
BASE acc mean=0.49  (2 시드, 0.50 = 우연)
ABL 헤드 8개 drop ≤0.05, FFN drop ≤0.03 → 절제 민감도 없음
```

- 원인 후보: 에피소드당 질의 1개만 사용(학습 신호 부족), 600 스텝, 사실 그래프 희소,
  질의 토큰 1개 위치 의존.
- 따라서 **"동일 심볼 일치/운반 회로"를 이번 릴리스에서 분리하지 못했다.** A2는 다음 반복에서
  (a) 에피소드당 질의 6~16개 배치, (b) 커리큘럼(2-hop→3-hop), (c) 모델/스텝 확대로 재시도한다.
- 이 음성은 게이트에 명시적으로 기록했다(기준 미달을 통과로 위장하지 않음).

## 3. 경계

- A1은 합성 T1, 2 시드, 단일 AND 구현(product). softmin(-logsumexp) 팔은 초기 실험에서
  최적화가 불안정해 제외했다.
- A1의 "OR 이득 0"은 후보 수가 작기 때문일 수 있다. 후보 10³ 이상에서 재측정 필요.
- A2는 회로 추출 이전 단계(학습)에서 실패 — 아키텍처 결론 아님.

## 4. 재실행

```bash
cd /research/dlm_v0.0305
./verify.sh                 # 약 19분 (A~T + A1/A2)
python3 tools/a1_softmin.py # 3분
python3 tools/a2_circuit.py # 1분
```

마커: `A-OPERATOR-PASS`, `V-0305-OPERATOR-PASS`, `V-0305-INTEGRATION-PASS`.
