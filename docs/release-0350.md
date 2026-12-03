# DLM 0.0350 — 인과 폐루프 규모 확장 (n=32/64/128) + 최소성 미해결

## 1. 결과

```text
n=32  T=5: contains 5/5, conflict 5/5 | guarded 0.87 | edge 0.70 | unguarded 0.50
n=64  T=6: contains 5/5, conflict 5/5 | guarded 0.91 | edge 0.62 | unguarded 0.50
n=128 T=7: contains 5/5, conflict 5/5 | guarded 0.89 | edge 0.59 | unguarded 0.50
exact(발명 집합 == 차단 집합): 0/5 (모든 n)
```

- **3분리는 규모에서 유지**: n=128까지 가드 > 에지 > 무가드(우연 0.50). 관측 프로브를 보강하자
  n=64에서도 conflict 5/5.
- **최소성은 여전히 미해결(exact 0/5)**: 발명은 과잉 차단(포함 5/5). MDL(λ=0.02)+1-노드 탐욕
  제거를 시도했으나 **포함률이 1/5로 붕괴**(관측이 차단 노드를 유일하게 식별하지 못함). 즉 관측
  부족 하에서 최소화는 성립하지 않는다.
- **정직한 결론**: "발명 → 컴파일 → 가속"은 성립하지만, 발명되는 개념은 **동치류**(관측과 일치하는
  과잉 차단 집합)이며, 최소 원소 선택은 별도 정보(MDL이 아니라 식별 관측)가 필요하다.

## 2. 구현

- `invent(..., lam_mdl, prune_calls)`: MDL 벌점과 1-노드 탐욕 제거 옵션 추가(기본 비활성).
- 관측에 `path(0, n−1)`을 항상 포함해 conflict를 보장.
- `CAUSAL_N/CAUSAL_T/CAUSAL_STEPS` 환경변수로 규모 전환.

## 3. 실행

```bash
cd /research/dlm_v0.0350
./verify.sh                                  # n=32, n=64
CAUSAL_N=128 CAUSAL_T=7 CAUSAL_STEPS=40 python3 tools/causal_loop.py   # 68s
```

마커: `CAUSAL64-PASS`, `V-0350-CAUSAL64-PASS`, `V-0350-CAUSAL128-PASS`(야간).
