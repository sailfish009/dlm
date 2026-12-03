# DLM 0.0353 — 넓은 연산자 공간(9후보)에서 이산 선택: 건전성 + 깊이 압축

0.0351(연속 softmax 혼합)의 실패를 방법론적으로 교정한다: 후보를 줄이지 않고, **건전성 필터 +
이산 롤아웃 깊이 압축**이라는 연역 원리로 선택한다.

```text
후보 (X,Y) ∈ {A, Aᵀ, U}² (9개): R_{t+1} = max(R, A, max_j min(X[i,j], Y[j,k]))
1) 건전성: 클린 전방 사슬에서 허위 경로 없음 + 후방 쌍(i>j) 없음
2) 깊이: n=16/32/64 정확 폐포 도달 최소 T (cap 12)
선택: 건전 + 최소 T (연속 혼합 없음, 손 후보 축소 없음)
```

## 1. 결과 (`OPSEL-PASS`)

```text
A∘A  sound=1  T=[None,None,None]      (2-hop 고정, 폐포 미도달)
A∘At sound=0  false_positive (허위 경로)
A∘U  sound=1  T=[None,None,None]      (1-hop 확장, cap 내 미도달)
At∘A sound=0  false_positive
At∘At sound=0 false_positive
At∘U sound=0  false_positive
U∘A  sound=1  T=[None,None,None]
U∘At sound=0  false_positive
U∘U  sound=1  T=[4,5,6]               ← 유일하게 정확 폐포
selected = U∘U (sound 1/9)
clean n=64 T=6 exact=1
blocked: guarded 0.85 > edge 0.71 > unguarded 0.50
```

- **자동 선택 성립**: 9후보 중 건전 4개, 그중 깊이 압축을 달성한 것은 **U∘U 단 하나**(T=4/5/6).
  후보 축소 없이 연역 원리(건전성 + 깊이)만으로 선택됐다.
- **Aᵀ 계열은 건전성 필터에서 탈락**: 전방 사슬에서 허위 경로 생성 — 원리적 배제.
- **3분리 복원**: 선택된 U∘U + 발명 게이트로 guarded 0.85 > edge 0.71 > unguarded 0.50.
- **의미**: 0.0351의 실패는 "연속 혼합이 이산 대수 법칙과 충돌" 때문이었고, 이산 롤아웃 평가로
  바꾸면 U∘U가 필연적으로 선택된다.

## 2. 남은 벽

1. **P* 최소성**: 여전히 과잉 차단(0.0350 exact 0/5). 버전 공간 수축(다중 source + 인접 쌍 관측,
   반례 구동 제거)이 다음.
2. **3분리 exact 기반**: 현재는 contains 기반. P* 식별 후 exact로 재측정.
3. **잡음·3항·n≥256**.

## 3. 실행

```bash
cd /research/dlm_v0.0353
./verify.sh                    # OPSEL + 기존
python3 tools/op_select.py     # 5s
```

마커: `OPSEL-PASS`, `V-0353-OPSEL-PASS`.
