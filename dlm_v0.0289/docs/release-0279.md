# DLM 0.0279 — Wikipedia 캐시 텍스트에서 기저공리를 합성하고 연역 평가를 준비

요청: 웹 데이터에서 기저공리를 합성하고, 연역학습으로 현재 모델의 동작을 확인하는 실험.
0.0279는 그 **평가 준비**입니다. 결론부터: **파이프라인은 작동하지만, 보유한 웹 표본은
평가 부적합**입니다(이유는 수치로 나옵니다).

## 파이프라인 (LLM 없음, 결정적)

```text
data/web_text.l (캐시된 웹 문장 11개 + URL provenance)
→ 패턴 추출 "a X is a Y" / "an X is a Y" / "all X are Y" → isa(X,Y) + 출처
→ 기저공리 합성: isa 전이 스키마 1개 (지지 4), 중복 인스턴스 흡수
→ 평가: holdout을 redundant / non-redundant로 분류해 recall과 오도출 측정
```

## 결과

```text
CORPUS sentences=11 extracted=11 skipped=0
PROVENANCE complete=True
SOURCES curated=8 distractor=3
AXIOMS n=1 names=['isa_transitive'] schema_support=4 edges=8
FIXTURE edges=8 closed=15 contradictions=0
EVAL web  train=5 held=3 derived=6 redundant_held=0 recall=0/0 nonredundant_held=3 false_derived=0
EVAL synth n= 6 train=18 held=3 derived=3 redundant_held=3 recall=3/3 nonredundant_held=0 false_derived=0
EVAL synth n=12 train=75 held=3 derived=3 redundant_held=3 recall=3/3 nonredundant_held=0 false_derived=0
EVAL synth n=24 train=297 held=3 derived=3 redundant_held=3 recall=3/3 nonredundant_held=0 false_derived=0
```

## 판정

1. **추출·출처·공리 합성은 작동합니다.** 11문장 → 11사실(누락 0), 모든 사실에 URL이 붙고,
   큐레이션 8 / 잡음 3이 분리되며, 전이 스키마가 지지 4로 합성됩니다. 폐포는 엣지 8 → 15
   (단축 사실 7개 추가).
2. **웹 표본은 평가 부적합입니다.** holdout 3개 중 **redundant가 0**입니다. 즉 이 표본의
   사실 그래프에는 다른 사실로부터 재도출 가능한 엣지가 없어 **recall을 측정할 수 없습니다**.
   `recall=0/0`, 그리고 도출 불가한 holdout을 도출하지 않았으므로 **오도출 0**입니다.
3. **스케일 통제는 recall을 측정합니다.** 같은 코드로 합성 사슬에 단축 엣지를 관측 사실로
   주입하면, n=6/12/24 모두 **recall 3/3, 오도출 0**입니다. 즉 파이프라인의 평가 부분은
   중복이 있는 자료에서 정상 작동합니다.
4. **모순 0.** precision 반대편(상호 배타 사실)도 이 표본에는 없어 검증 불가입니다.

## 평가 준비 결론 — 웹 자료에 필요한 조건

| 조건 | 현재 | 필요한 것 |
|---|---|---|
| 재도출 가능한 중복 엣지 (recall) | **0** | 같은 관계를 두 경로로 말하는 문장 ≥ 30% |
| 상호 모순 사실 (precision) | **0** | 부정·예외 문장 포함 |
| 잡음/오염 출처 | 3/11 | 유지 |
| 규모 | 11문장 | ≥ 200문장, 다중 술어(isa 외 part_of, located_in 등) |

**즉 "웹에서 기저공리를 합성해 연역학습을 평가"하려면, 표본을 중복·모순·다중술어를 포함하도록
다시 모아야 합니다.** 지금 표본으로는 공리가 옳은지 그른지 관측이 판정해 줄 수 없습니다.

## 모델 동작 확인에 대해 (아직)

이 버전은 **커널(폐포) 수준**만 측정했습니다. PST 랭커를 이 웹 fixture에 연결하려면
`pst.c`의 world 스키마(고정 원자 수·후보 풀)로의 포팅이 필요하고, 그건 이 표본이 아니라
위 조건을 만족하는 표본에서 해야 의미가 있습니다. 순서를 뒤집으면 0270 이전처럼 null을
쌓게 됩니다.

## 게이트 (`verify_web0279.sh` → `V0279-WEBAXIOM-PASS`)

```text
PURITY        파이프라인에 LLM/외부 fitter import 없음
DETERMINISM   두 실행 동일
WEB-CLAIM     provenance 완전, 추출 누락 0, 웹 오도출 0, 합성 recall 전 시드 완전
DOC           "평가 부적합" 판정과 필요 조건이 문서에 있어야 통과
V0279-WEBAXIOM-PASS
```
