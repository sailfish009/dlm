# DLM 0.0349 — 인과 폐루프: 충돌 → P* 발명 → 가드 연산자 컴파일 → 3분리

## 1. 설계

```text
과제: 차단 노드가 있는 사슬(n=32)의 도달성, T=5 이중화
관측: path(0,k) 프로브 5개 + 다양한 source의 균형 관측 12개
1) 충돌: 기본 폐쇄(차단 무시)가 관측과 불일치 (conflict>0)
2) 발명: 노드 차단 포텐셜 p(z)를 연속 최적화(가드 이중화 closure) → 스냅
3) 컴파일: T_P(R) = R ∘ diag(1−P) ∘ R 를 연산자로 사용
4) 3분리(균형 held-out 120): edge-only / 무가드 이중화 / 가드 이중화
```

## 2. 결과 (`CAUSAL-PASS`)

```text
g=0 blocked 29: conflict 1, invented [27..30], contains 1, guarded 0.92 / unguarded 0.51 / edge 0.65
g=1 blocked 24: conflict 3, invented [23..28], contains 1, guarded 0.93 / 0.50 / 0.72
g=2 blocked 17: conflict 7, invented [...17,29,30], contains 1, guarded 0.72 / 0.50 / 0.74
g=3 blocked 28: conflict 1, invented [8,27..29], contains 1, guarded 0.79 / 0.50 / 0.62
g=4 blocked 21: conflict 5, invented [21,22], contains 1, guarded 0.98 / 0.50 / 0.76
요약: contains 5/5, conflict 5/5, guarded 0.87 > edge 0.70 > unguarded 0.50
```

- **3분리 성립**: 가드 이중화(발명 반영) 0.87이 무가드(0.50, 우연)와 에지 확장(0.70)을 모두 이긴다.
  즉 "충돌 → 발명 → 연산자 컴파일 → 깊이 가속"이 **한 상태에서 인과적으로** 작동한다.
- **무가드 이중화는 정확히 우연(0.50)**: 차단 무시가 긍정을 과다 생성해 균형셋에서 완전 붕괴.
- **에지 확장은 0.70**: T=5로는 깊이 부족.
- **정직**: 발명 개념은 **과잉 차단**(정확 집합 0/5, 포함 5/5). 최소성은 여전히 미해결이며, 이는
  관측 부족/비식별의 연장.

## 3. 남은 벽

1. **최소 P***: 과잉 차단을 줄이는 최소 폐쇄 기준(MDL/관측 추가).
2. **n=64/128**: 현재 n=32. T=6-7에서 동일 3분리 확인 필요.
3. **합성적 발명**: 차단 포텐셜을 손 특징이 아니라 원시 대수 조합으로 구성.

## 4. 실행

```bash
cd /research/dlm_v0.0349
./verify.sh                  # CAUSAL + 기존
python3 tools/causal_loop.py # 6s
```

마커: `CAUSAL-PASS`, `V-0349-CAUSAL-PASS`.
