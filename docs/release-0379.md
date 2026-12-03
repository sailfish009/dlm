# DLM 0.0379 — 3항 스키마: 항-단일화 + 추출비용 포함 순이득 (+80)

## 1. 설계

```text
이론(3항 도메인, |C|=10):
  A(x,y) :- P(x,w), Q(w,y)      (2 join)
  R(x,z) :- A(x,y), S(y,z)      (2 join)  → 미시 = 사실당 4 join
스키마: R의 반복 부분증명을 항-단일화로 압축 → 거시 = 사실당 2 join
추출 비용: 도출 추적 인접쌍 20개 × 쌍당 6 비교op = 120
검증: Maru가 3항 원자 항-단일화(최소 일반화) + 전칭(subsumption) + α-치환 불변 + 음성 대조
```

## 2. 결과 (`ND-SCHEMA-PASS`)

```text
A_facts=100 R_facts=100 micro=400 macro=200 saved=200 extract=120 net=+80
breakeven_facts=60.0
AU tot=20 ok=20 fail=0 alpha_diff=0  → AU-PASS
AU-NEG neg=3 rejected=3              → AU-NEG-PASS (틀린 일반화 거부)
```

- **추출 비용을 포함해도 순이득 +80** (saved 200 − extract 120).
- **α-치환 불변 dp=0** (변수 재명명해도 정규형 동일).
- **전칭 검사 20/20**: 최소 일반화가 두 원자를 모두 포섭.
- **음성 대조 3/3 거부**: 틀린 일반화는 통과하지 못함(검사기 비공허).

## 3. 0.0373의 역전 문제 해결

0.0373에서 **압축 보유가 318 vs 242로 오히려 비쌌다**. 이번에 그 원인이 분명해졌다:
당시 보유 정책은 **추출 비용을 회계에 넣지 않았고**, 태스크 수가 **break-even(60 사실) 미만**이었다.
이번 측정은 **net = saved − extract** 를 명시하고 break-even을 함께 보고한다.

```text
사실 수 < 60  → 압축 손해 (스키마는 캐시일 뿐)
사실 수 > 60  → 압축 이득 (일반화가 비용을 회수)
```

## 4. 실행

```bash
cd /research/dlm_v0.0379
bash experiments/nativeded/run.sh   # 12s
./verify.sh
```

마커: `ND-SCHEMA-PASS`, `AU-PASS`, `AU-NEG-PASS`, `V-0374-ND-PASS`.
