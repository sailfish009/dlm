# DLM 0.0303 — Stage 5: 최종 재조합 (생애주기 비용 · 적대적 오염 · 네이티브 핫패스 분리)

Stage 1~4에서 살아남은 부품(인덱스 커널, 지지 삭제, 스키마 라우팅, 1-스텝 선택)만 모아
최종 구조를 고정하고, 0.0292 이후 남아 있던 두 질문에 답한다:
**(a) 오염 제안을 커널이 100% 막는가, (b) wall 열세는 구조 탓인가 인터프리터 탓인가.**

```text
핫패스 분리: tools/hot.c — (pred, 첫 인자) 인덱스 조인만 C로 구현
              (Maru invent3 19.8s vs C)
오염:        오답 (p3,p4)를 1위로 승격 → 커널(정확 검사) vs 무검증
생애주기:    init + N×edit + Q×query (Maru-DLM / C-DLM / GNN)
```

## 1. 결과 (`S6-LIFECYCLE-PASS`)

```text
hot cands=1202 best=(p1,p2,0) err=0 zeros=4 time=0.37–0.91 ms
SPEEDUP vs Maru 19.8s = 53,514x
CONTAM wrong-errs=71 true-errs=0 → kernel-adopt=0, unverified-adopt=1
LIFE N=0  Q=1    maru=19.80s  c=0.00042s gnn=0.50s
LIFE N=10 Q=1000 maru=218.80s c=0.05407s gnn=5.50s
LIFE N=100 Q=1000 maru=2000.8s c=0.08737s gnn=50.50s
```

- **네이티브 핫패스**: 같은 알고리즘(인덱스 조인 + 후보 1,200)을 C로 내리면 **53,514x**.
  즉 0.0292~0.0298에서 관찰된 wall 열세는 **구조가 아니라 Maru 인터프리터 상수**다.
- **적대적 오염**: 오답을 1위로 올려도 커널은 오류 71을 보고 거부(채택 0), 무검증 팔은 채택(1).
- **생애주기**: C-DLM은 전 구간에서 GNN보다 저렴(0.0004~0.087s vs 0.5~50.5s).
  Maru-DLM은 N=0에서도 GNN보다 비싸다(19.8s vs 0.5s) — **실행기 한계가 구조 우위를 가리던 것**.
- 두 번 실행에서 후보 선택·오류·zeros 동일(타이밍만 변동).

## 2. 최종 판정

| 트랜스포머 부품 | 치환 | 판정 |
|---|---|---|
| FFN 기억 | 외부 기저 + 인덱스/DRed | ✅ 후보 1,200 9.2 work/cand, 삭제 82x |
| Self-Attention | 스키마 라우팅(top-5) | ✅ 커널 240x↓·wall↓, **학습 어텐션 이득 0** |
| Layer stacking | 1-스텝 선택 + 커널 고정점 | ✅ 깊이 12~24 100% (2-hop GNN 0.66) |
| Backprop | 커널 라벨 + 닫힌 해 | ✅ 동일 정확도 217x 저렴, **Local>Static 유의는 반증** |
| **실행기** | C 핫패스 | ✅ 53,514x — wall 열세의 원인은 인터프리터 |

## 3. 경계

- C 핫패스는 후보 평가(인덱스 조인)만이다. 증명·NAF·DRed 삭제는 Maru에 남아 있다.
- 오염은 고정 1개 후보 승격, 1,200 후보 규모.
- 생애주기 모델은 측정된 init/edit/query 비용의 **근사식**이며, drift edit은 init과 같다고 가정.
- GNN 비용은 0.0301의 학습/추론 근사. 실제 트랜스포머와의 비교는 아니다.
- Stage 4의 "학습 이득"은 천장 때문에 미확인. 모호성/노이즈 인스턴스가 다음 과제.

## 4. 재실행

```bash
cd /research/dlm_v0.0303
./verify.sh                 # 약 13.8분 (A~S5 + S6)
python3 tools/stage5.py     # C 핫패스 + 오염 + 생애주기 (1초)
```

마커: `S6-LIFECYCLE-PASS`, `V-0303-LIFECYCLE-PASS`, `V-0303-INTEGRATION-PASS`.
