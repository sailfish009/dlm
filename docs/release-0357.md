# DLM 0.0357 — 2-관계 부트스트랩: B 발견 → 라이브러리 편입 → O(log n)

## 1. 설계

```text
교대 사슬(n=32): 짝수 i의 (i,i+1)은 R0, 홀수 i는 R1. 차단 노드 z=15.
1단계: 목표 B = R0 ∘ G ∘ R1 (T=1, replace)를 문법이 발견
편입: B를 prims에 추가 (라이브러리 성장)
2단계: 목표 B⁺(교대 게이트 폐포, BFS 독립 계산)를 B 위에서 발견
대조: 편입 전(깊이 ≤3, B 없음)에는 B⁺ 도달 불가
```

## 2. 결과 (`BOOTSTRAP-PASS`)

```text
B_hits=2, first=(gate R0 R1)     ← 2-관계 게이트 합성 자동 발견
before_library hits=[]           ← B 없이는 T≤8에서도 B⁺ 도달 불가
after_library hits=[(3, '(comp U U)', 'union')], ceil(log2 n)=5
```

- **B 자동 발견**: `(gate R0 R1)`이 목표 B를 정확히 재현.
- **라이브러리 필요성**: B를 빼면 깊이 ≤3 문법으로 B⁺를 표현할 수 없다(전 T 실패).
- **편입 후 O(log n)**: `U∘U` + union으로 T=3에 정확 도달(2⁸ B-스텝 = 16홉, n=32 교대 사슬).
  ceil(log2 32)=5 이내.
- 즉 "2-hop 합성 발명 → 기저 편입 → 이중화 재발견"이 한 엔진에서 연쇄한다.

## 3. 경계

- 교대 사슬·단일 차단·n=32. 랜덤/분기 그래프는 0.0359.
- B는 게이트 포함 1스텝 연산자. B의 전치·2차 재합성은 미측정.
- before 대조는 깊이 ≤3·T≤8 한정(더 긴 T에서 우회 가능성은 배제 못 함).

## 4. 실행

```bash
cd /research/dlm_v0.0357
./verify.sh                   # BOOT + 기존
python3 tools/bootstrap.py    # 0.3s
```

마커: `BOOTSTRAP-PASS`, `V-0357-BOOTSTRAP-PASS`.
