# DLM 0.0389 — T2 분해: OOD 실패는 "표현의 한계"였다 (부분 확인)

## 1. 질문

0.0386의 OOD 9.4%는 **정책 클래스의 한계**인가, **표현(특징)의 한계**인가?

```text
A: 국소 특징 [d, edge(a,m), indeg(m), odeg(m), |a-m|]        (0.0386 그대로)
B: 스키마 특징 [d, edge(a,m), edge(m,b), 2hop(a,m), 2hop(m,b), rank_indeg, rank_odeg]
C: A + 그래프별 rank 정규화 [d, edge, |a-m|, rank_indeg, rank_odeg]
학습: 체인(분포 내)에서만, 라벨 = 커널 성공/실패 (외부 라벨 0)
평가: chain(held-in) + tree/grid/randdag(OOD), 5시드, 정확도= LIFO 대조
비용: 확장 수(memo 엔트리)
```

## 2. 결과 (`ND-TRANSFER-PARTIAL`)

```text
baseline(확장)  chain 127.2 | tree 98.2 | grid 161.3 | randdag 120.2
A 국소특징      chain  6.0% | tree −4.4% | grid  1.8% | randdag 13.3%
B 스키마특징    chain 57.7% | tree  3.6% | grid 26.9% | randdag 52.5%
C rank정규화    chain  6.0% | tree −4.4% | grid  1.8% | randdag 13.3%
정확도: 모든 arm 100% (LIFO 대조)
```

- **표현을 바꾸면 OOD 전이가 생긴다**: B가 grid **26.9%**, randdag **52.5%** (게이트 20% 충족).
- **그러나 트리는 여전히 실패**: 3.6%. 트리에서는 2-hop 분해 자체가 유효하지 않다(유일 경로 구조).
- C(정규화만)는 A와 동일 → **스케일 정규화만으로는 전이되지 않는다**.

## 3. 판정

**부분 확인**: OOD 실패의 원인은 **정책 클래스 전체가 아니라 표현**이었다(2/3 계열에서 전이).
단, **구조가 다른 계열(트리)에서는 스키마 특징도 전이하지 않는다** → "스키마 계층이 유일 후보"는
유지되지만, **스키마의 적용 조건(어떤 구조에서 유효한가)** 이 추가로 필요하다.

| 가설 | 판정 |
|---|---|
| 정책 클래스 한계 | **기각** (B가 OOD 2계열 전이) |
| 표현 한계 | **부분 채택** (2/3 계열) |
| 스키마 = 유일 후보 | **유지**, 단 **구조 적합성 조건** 필요 |

## 4. 경계

- 학습 라벨은 커널 memo 결과이며, 특징 계산은 (x,y,d) 근사(분해 시점 (a,m,b) 문맥 미저장).
- OOD 3계열, n=24, 5시드. 트리 실패의 원인(2-hop 부적합)은 **가설**이며 별도 검증 필요.
- 정확도 100%는 "LIFO와 동일 답"을 의미(건전성은 Maru가 별도 확인, 0.0386).

## 5. 실행

```bash
cd /research/dlm_v0.0389
bash experiments/nativeded/run.sh   # 20s
./verify.sh
```

마커: `ND-TRANSFER-PARTIAL`, `V-0374-ND-PASS`.
