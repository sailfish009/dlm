# DLM 0.0278 — 논리식 조합의 세기를 EML로 압축한 순위

0.0277에서 단일 특징 신뢰도는 그 특징의 순위를 그대로 재현했습니다. 0.0278은 리뷰(C2)에 따라
**정규화된 다특징 세기**를 적합하고, 그 순위가 실제로 달라지는지와 커널 DP 오라클에 얼마나
가까운지를 측정했습니다.

## 정의 (정정 반영)

```text
μ_l = 리터럴 지지율 ∈ [0,1]                  (Laplace (hits+1)/(n+2))
s_c = Π_l μ_l ∈ [0,1]                        (product t-norm; logsumexp 아님)
S(T) = Σ_{c∈T} log s_c − 0.30·cost(T) − 0.15·depthpen(T)
```

`S ≤ 0`이므로 부호 반전이 없고, `cost`·`depth` 항 때문에 **단일 특징의 함수가 아닙니다**.

## 우선순위 4종

```text
support      : μ_l 지지율만
eml_single   : f(support)만 적합 (0.0277 재현)
eml_multi    : f(support, cost, depth) 적합 → EML 7항
oracle       : 커널 DP만(후보 커밋 후 2수 확장 최대 목표 수). S는 쓰지 않음 — 순환 회피
```

## 결과

```text
RESULT support:succ=1.000,steps=3.00 eml_multi:succ=1.000,steps=3.00 eml_single:succ=1.000,steps=3.00 oracle:succ=1.000,steps=3.00
RANKDIFF support-vs-eml_multi: 139/480 (29.0%) 순위가 다름
RANKAGREE oracle와 완전일치 월드수: {'support=diff': 20, 'eml=diff': 20}
ORACLE-CLOSE support:top1=40/40,meandisp=5.63 eml_multi:top1=40/40,meandisp=5.55
```

## 판정

1. **다특징 EML은 순위를 실제로 바꿉니다.** 후보의 **29.0%**가 support 순위와 다른 순위를 받습니다.
   단일 특징 적합(0.0277)이 순위를 전혀 못 바꾼 것과 대조됩니다. → 예측 1 성립.
2. **커널 DP 오라클과의 top-1 일치율은 두 방식 모두 40/40**입니다. 이 fixture에서는 첫 수 선택이
   쉬워 top-1이 포화됩니다.
3. **평균 순위 변위는 EML 5.55 < support 5.63**으로 EML이 근소하게 오라클에 가깝지만, 차이는
   0.08(후보 480개 중)로 **실질적으로 무시할 수준**입니다. → 예측 2는 "비열등"으로만 성립하고
   "유의하게 더 가깝다"는 확립되지 않았습니다.
4. **정책 지표는 포화**(전 arm succ=1.000)입니다. 이 fixture는 순위 차이가 정책 차이로 이어지는지
   판별하지 못합니다.

## 정직한 경계

- **순환 회피를 중간에 수정했습니다.** 처음 오라클은 동점 tiebreak로 `S`를 썼는데, 그러면
  "EML ≈ 오라클"이 "EML ≈ S"의 동어반복이 됩니다. S를 쓰지 않는 순수 DP 오라클로 바꾼 뒤
  완전일치가 20/20 → 0/20으로 바뀌었고, 위 수치는 수정 후 값입니다.
- 정책 판별력이 없으므로, 다음은 **더 어려운 세계**(사슬 5~6단계, 매력적이지만 막다른 잡음 규칙,
  예산 부족)가 필요합니다. 지금 결과는 "순위가 달라진다"까지만 확립합니다.
- EML 7항은 특징 3개에 비해 큰 편이며, 리뷰가 지적한 "특징 4개 이상에서 항 수 급증"은
  0276 단일 사례의 외삽이라는 경계를 유지합니다.

## 게이트 (`verify_eml0278.sh` → `V0278-EMLCLAUSE-PASS`)

```text
FINGERPRINT    EML 원본 해시 고정
DETERMINISM    두 실행 동일
PREDICTION     순위 차이 > 0 강제, top-1 오라클 일치 ≥ 0.9, EML 변위 ≤ support 변위
DOC            "순위가 실제로 달라" 주장이 문서에 있어야 통과
V0278-EMLCLAUSE-PASS
```
