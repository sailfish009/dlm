# DLM 0.0356 — 재귀 합성 문법 + 외피 선택 + 3과제 음성 대조

## 1. 설계

```text
프리미티브: prims(rels) = rels ∪ relsᵀ ∪ {U, G}  (G = 중간 노드 게이트)
표현식: atom | comp(e1,e2) | gate(e1,e2), 깊이 ≤3 (크기 ≤3)
외피: union (R←max(R,E)) vs replace (R←E) — 후보 공간에 포함
정규화/압축: 구조 정규형 + 소형 probe 그래프 출력 해시로 의미 동치류 압축
과제 3종 (동일 엔진, 손 목록 0):
  T1 차단 폐포(n=16, 차단 1, T=5) / T2 정확 3-hop(T=2에서 A³, T=1에서 A²)
  T3 비전이 R0∘R1 (T=1)
```

## 2. 결과 (`GRAMMAR-PASS`)

```text
exprs=55, semantic_classes=20 (압축 2.75x)
T1: hits=1, (gate U U) + union            ← 가드가 합성 중간에 있어야 건전·완전
T2: hits=[(comp A U), (comp U A), (gate A U), (gate U A)], U∘U 기각, shells=[replace]
T3: hits=[(comp R0 R1), (comp U R1), (gate R0 R1), (gate U R1)], U∘U 기각, shells=[replace]
```

- **가드 위치가 문법에서 발견됨**: T1에서 유일한 해는 `gate(U,U)`(중간 게이트) + union. 손 위치
  지정 없이.
- **음성 대조 성립**: 정확 3-hop에서 `U∘U`는 A⁴로 overshoot → 자동 기각. 비전이 R0∘R1에서도
  `U∘U`는 over-reach로 기각.
- **외피도 선택됨**: T1은 union만, T2/T3은 replace만 건전·완전(union은 A² 누적/추가 관계로 FP).
- **압축**: 55 표현식 → 20 의미 동치류(2.75x).

## 3. 경계

- 깊이 ≤3(크기 3)로 제한. 깊은 합성(크기 4+)과 라이브러리 부트스트랩은 0.0357.
- T1은 차단 1개·사슬 n=16. 일반 그래프/다중 차단은 0.0359.
- 동치 압축은 probe 6-node 그래프 해시(근사).

## 4. 실행

```bash
cd /research/dlm_v0.0356
./verify.sh                 # GRAMMAR + 기존
python3 tools/grammar.py    # 1s
```

마커: `GRAMMAR-PASS`, `V-0356-GRAMMAR-PASS`.
