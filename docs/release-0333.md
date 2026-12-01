# DLM 0.0333 — NAF 절벽 재판정 (autograd 복구)

0.0323(td11)의 결함을 수정하고 같은 질문을 다시 측정한다.

```text
이전 결함: D = torch.diag(torch.tensor([1 - Psoft[v] ...]))  → autograd 절단
수정:      D = diag_embed(1 - Psoft)  (텐서 유지), 메커니즘 테스트 grad_norm > 0
절벽:      P* = in1 ∧ out1 ∧ ¬succ_sink, 적대적 관측으로 ≤2 리터럴 반증
비교:      연속(26 게이트 + soft closure + 스냅) vs 심볼릭 빔(예산 64)
```

## 1. 결과 (`NAF-PASS`)

```text
메커니즘:      R.requires_grad=1, grad_norm=2.48e-03   ← 연속 팔이 실제로 학습됨
도메인:        pool 40, chosen 4, shallow_survivors=9  ← 절벽(0) 미구성
연속:          9회 검증으로 (24,25) 일치·전이
빔:            64회 검증으로 (1,4) 일치·전이
판정:          FILTERING_ONLY (빔이 실패하지 않음; 절벽 미구성)
```

- **이전 FILTERING_ONLY는 우연히 맞았고 근거가 틀렸다**: 그때는 연속 팔이 학습되지 않았다.
  이제 autograd가 흐르고(경사 2.5e-3), 연속 팔은 실제로 후보를 찾는다(9회 vs 빔 64회).
- **그러나 절벽은 여전히 구성되지 않는다**(≤2 리터럴 9개 생존). 따라서 빔이 예산 내에 성공하고,
  사전 등록 기준상 MERGE가 아니라 **FILTERING_ONLY**다.
- 즉 연속 완화의 이점은 **검증 호출 절감(64→9)** 이며, 총비용 우위(최적화 wall 포함)는 아직
  주장할 수 없다.

## 2. 의미

- 0.0323의 "연속은 필터" 결론은 유지되지만, 이제 **학습이 실제로 일어난 상태에서** 확인됐다.
- 진짜 절벽(비단조 결합, ≤2 리터럴 생존 0)은 이 가족에서 만들어지지 않았다 — XOR/패리티 또는
  n≥6 전 관측이 필요.

## 3. 경계

- shallow_survivors=9는 "절벽 아님"의 직접 증거. 0으로 만드는 도메인 구성은 실패.
- torch 학습은 실행 간 미세 변동 → 게이트는 핵심 라인만 검사(golden hash 대신).
- soft closure는 max-product 근사, 스냅 임계 0.5 + top-6 조합 fallback.

## 4. 실행

```bash
cd /research/dlm_v0.0333
./verify.sh                 # NAF + PB 스모크 + 기존 게이트
python3 tools/naf_cliff.py  # 5.7s
```

마커: `NAF-PASS`, `V-0333-NAF-PASS`.
