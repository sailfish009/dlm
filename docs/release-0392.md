# DLM 0.0392 — T4 진단: tree 실패는 "위상 하한"이 아니라 **표현 맹점**

## 1. 질문

0.0389에서 tree OOD 감소가 3.6%에 그친 이유는 (a) 트리 위상의 **정보이론적 하한**인가,
(b) 특징(표현)의 **맹점**인가?

## 2. 측정 설계

```text
계열: chain / tree / grid / randdag (n=24), 목표는 도달 가능한 (a,b) 균등 샘플
CV   = 유효 분해 m들에 대한 "첫 분해 비용"의 변동계수(표준편차/평균)
       비용 = m으로 먼저 분해했을 때의 DFS 확장 수(실측)
특징 활성률 = 2hop_hit(2-hop 특징이 켜지는 비율), edge_hit
corr = rank 특징과 −비용의 상관
Maru: 유효 분해 수(d(a,m)+d(m,b)=d(a,b))를 독립 재계산 (20질의)
```

## 3. 결과 (`ND-DIAG-PASS`)

```text
chain   goals= 94  2hop_hit=0.207  edge_hit=0.145  cv=0.256  splits=4.9  corr=+0.025
tree    goals= 17  2hop_hit=0.076  edge_hit=0.083  cv=0.475  splits=2.4  corr=−0.195
grid    goals=105  2hop_hit=0.113  edge_hit=0.124  cv=0.185  splits=5.1  corr=+0.028
randdag goals= 72  2hop_hit=0.201  edge_hit=0.155  cv=0.232  splits=2.9  corr=+0.059
Maru: DIAG-MARU ok=20 bad=0 → PARITY-PASS
```

## 4. 판정

- **모든 계열에서 CV ≥ 0.18** (tree는 **0.475**로 최대) → **분해 선택에 실제 비용 차이가 있다**
  = 학습할 신호가 존재 → **정보이론적 하한 가설 기각**.
- **tree의 2-hop 특징 활성률이 0.076으로 최저** (chain 0.207의 1/3) → **특징이 침묵**.
- rank 특징과 비용의 상관은 전 계열 |r| ≤ 0.20 → **현재 특징은 비용을 거의 설명하지 못함**.

> **tree 실패 = 표현 맹점.** 게다가 tree는 **비용 분산이 가장 큰 계열**이므로, 특징을 고치면
> 이득이 가장 클 수 있는 곳이다.

## 5. 다음 단계에 주는 지시

1. **tree 특화 특징이 필요**: 경로 길이(dex), 서브트리 크기, "유일 경로 상 위치" 등 — 2-hop은 트리에서
   거의 발화하지 않는다.
2. **corr가 낮다는 것은 정책의 여지가 크다**: cv 0.19–0.48 대비 corr ≤0.2 → 좋은 특징이 있으면
   큰 폭의 개선이 가능(0.0389의 B: chain 57.7%가 그 증거).
3. tree 목표 커버리지(17/200)가 낮아 **샘플 확대**가 필요(현재는 도달 가능 쌍 균등 샘플).

## 6. 실행

```bash
cd /research/dlm_v0.0392
bash experiments/nativeded/run.sh   # 22s
./verify.sh
```

마커: `ND-DIAG-PASS`, `V-0374-ND-PASS`.
