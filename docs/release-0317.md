# DLM 0.0317 — E3: 단일 전이 엔진 (전파→충돌→해소, 모드 dispatch 없음)

0.0314의 "단일 블록"은 4개 모듈을 상태 튜플 뒤에 감싼 **인터페이스 통합**이었다. 0.0317은
`extend/prove/compile/revise`를 하나의 엔진 `Engine.solve(assumptions)`로 수행한다. 엔진에는
**모드 파라미터가 없고**, 오직 충돌의 지지 집합(support)이 해소 방법을 결정한다.

```text
solve(assumptions: [(lit, tag)])   tag ∈ {goal, obs}
전파 → 충돌 → support 계산:
  support 비어 있음        → UNSAT (이론 불일치)
  support ⊆ goal           → 목표 반증 = 증명 → 유래 절을 보조정리로 컴파일
  support에 obs 포함       → 이론-관측 충돌 → 스키마 수정(재구성)
  support에 decision 포함  → 결정 nogood 학습 후 재시작
```

## 1. 결과 (`TD6-SINGLE-PASS`)

```text
extend  n=4: 24 모델, 116 결정, 23 학습, 1 UNSAT   (알려진 24와 일치)
extend  n=5: 120 모델, 888 결정, 119 학습, 1 UNSAT  (알려진 120과 일치)
prove   비대칭: kind=proven, support=2 (goal 가정만) → 이론 정리
compile 유래 절: resolution entailment depth=3 확인
revise  P 없음 + A 관측: kind=obs_conflict, obs_in_support=2
        수정(발명 공식) 후 kind=model, held-out C kind=model (전이)
modes=0 — solve()에 모드 파라미터 없음. 동일 함수가 네 과제를 수행.
```

- **단일 동역학**: 네 과제의 차이는 *가정의 종류*(goal/obs/없음)뿐이고, 엔진은 그 차이를
  support에서 읽는다. 과제 이름을 참조하는 분기가 없다.
- **증명→컴파일**: goal 가정만으로 유도된 충돌은 이론 정리이므로 그 절이 보조정리가 된다
  (0.0312의 "메모이제이션"과 달리 정리임을 resolution으로 확인).
- **재구성**: obs가 support에 들어오면 이론 수정으로 넘어간다. 수정된 이론은 C에서도 일관적.

## 2. 정직한 경계

- support 계산은 이유(reason) 그래프의 근사 순회다. 완전한 1UIP 최소화는 아니다.
- extend의 학습 절은 차단절(blocking clause)에 의존하므로 이론 정리가 아니다(0.0315 결론 유지).
- revise는 공식 탐색(td5의 후보 공간)을 **하위 절차로 호출**한다. 최상위 전이는 단일하지만,
  재구성 자체는 여전히 열거 탐색이다.
- support 분기에 따라 네 갈래가 있으므로 "단일 수식"은 아니다. 단일 **전이 규칙**(충돌 유형 →
  해소)이며, 0.0314의 과제-모드 dispatch를 제거한 것이 성과다.
- 도메인/이론 소규모(n≤5, 엔티티 5).

## 3. 재실행

```bash
cd /research/dlm_v0.0317
./verify.sh                     # 2m05
python3 tools/td6_single.py
```

마커: `TD6-SINGLE-PASS`, `V-0317-TD6-PASS`.
