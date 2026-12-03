# DLM 0.0351 — 합성적 발명 시도 (2-슬롯 셀) — NEG

## 1. 설계

```text
후보 연산 (X,Y) ∈ {A, Aᵀ, U}²: C = max_j min(X[i,j], Y[j,k])
가중치 softmax(8)로 혼합: R ← max(R, A, Σ w_o C_o), T=5
학습: 깨끗한 사슬 n=32, 모든 쌍 BCE (150/step), 300 steps
기대: 셀이 U∘U(이중화)를 선택
```

## 2. 결과 (`COMP-NEG`)

```text
weights: (A,U)=0.50, (U,A)=0.50, 나머지 0
selected=(A,U), mass 0.50
clean n=32 T=5: soft_acc 0.35, hard_selected_acc 0.35
차단 과제: guarded 0.70 / unguarded 0.70 / edge 0.70 (분리 없음)
```

- **합성 셀은 이중화를 선택하지 못했다**: 가중치가 (A,U)/(U,A) 대칭 0.5/0.5로 붕괴, 깨끗한 사슬에서
  정확도 0.35(경로 6홉 한계). 손으로 넣은 U∘U만 1.00.
- 차단 과제에서도 3분리가 사라짐(0.70 동일) — 선택된 연산자가 깊이를 못 만들어 가드의 효과가 측정되지
  않음.

## 3. 해석

- **연산자 발명은 여전히 미해결**: 단순 가중합 + max/clamp 완화는 "깊이를 만드는 조합"에 대한 경사
  신호가 약해 이중화를 선택하지 못한다. 0.0338/0.0344의 STE 게이트가 손 지정 U∘U 위에서만 작동했던
  것과 일치.
- 다음 시도 후보: ⑴ 후보를 (A∘U, U∘U)로 좁히고 깊이 손실을 직접 최적화, ⑵ Gumbel-softmax + straight-
  through로 이산 선택, ⑶ 롤아웃 길이별 감독(짧은 T에서 긴 T로).

## 4. 실행

```bash
cd /research/dlm_v0.0351
./verify.sh                     # COMP-NEG + 기존
python3 tools/comp_cell.py      # 13s
```

마커: `COMP-NEG`, `V-0351-COMP-NEG`.
