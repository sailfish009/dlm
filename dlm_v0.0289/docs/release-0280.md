# DLM 0.0280 — 다양한 웹 문서로 인과 기저공리 데이터셋 구성

요청: 다양한 웹데이터로 학습 데이터셋을 구성하고, 기저공리를 인과관계 형식으로 뽑아
새 데이터를 기존 공리로 이해하는지 측정.

## 수집 (결정적, 캐시)

38개 Wikipedia 문서(과학·생물·의학·지구·경제·공학·심리)를 고정 목록으로 받아 캐시했습니다.
`corpus/manifest.tsv`에 URL·sha256·바이트·시각이 남고, 재수집 없이 재현됩니다.

```text
PAGES 38 url_train=29 url_test=9
SENTENCES 18548 causal=246 strict=193 hedged=53
AXIOMS 172 support_gt1=1 reverse_pairs=0 causes_with_multiple_effects=3
TEST_FACTS 71 distinct_urls=9
DOMAINS 38
```

## 추출 규칙 (LLM 없음)

```text
"A causes B" / "A leads to B" / "A results in B" / "A triggers B"   → cause=A, effect=B
"B is caused by A"                                                → 방향 반전
"due to A, B" / "because of A, B"                                  → cause=A, effect=B
"may/can/could/often" 포함 → strict=0 (개연), 아니면 strict=1
```

train/test는 **URL 단위로 분리**했습니다(공리 지지 URL ∩ test URL = ∅, 게이트가 강제).

## 적용 측정 (held-out 9문서)

```text
RULES strict=128 all=172
TOTAL all(der,conf,unc)=[23, 0, 23] strict=[18, 0, 18] reverse=[19, 0, 19] shuffle=[25, 0, 25] none=[0, 0, 0]
```

## 판정 — 인과 데이터셋은 만들어졌지만, 요구 조건 미달

1. **규모·다양성은 확보.** 38문서·18,548문장·246 인과문장·172공리. 단정 193 / 개연 53으로
   두 층 구분이 실제 데이터에 존재합니다.
2. **문서 간 재현(중복)이 거의 없습니다.** 172개 공리 중 **1개만** 두 문서 이상의 지지를
   받습니다. 0279에서 지적한 "recall 측정 불가"가 규모를 키워도 그대로입니다.
3. **적용 결과 확인된 도출이 0건입니다.** 23개 도출이 모두 "그 문서가 말하지 않은 효과"입니다.
   그리고 **무작위 재배열(25)이 정상 공리(23)와 구별되지 않고, 역방향(19)도 비슷합니다.**
   즉 이 측정으로는 **인과 방향성이 쓰였다는 증거가 아직 없습니다.**
4. 원인은 측정 가능합니다: (a) 항이 자유 문구("greenhouse gas emissions")라 문서 간 표기
   불일치가 크고, (b) 문서는 자기가 관측한 인과만 서술하므로 우리가 예측한 효과를 같은
   문서가 진술할 이유가 없습니다.

## 그래서 데이터셋에 추가로 필요한 것

| 요구 | 현재 | 필요 |
|---|---|---|
| 항 표준화 | 자유 문구 | 통제 어휘(소문자·단수·head noun) 또는 동의어 사전 |
| 문서 간 관계 재현 | 172 중 1 | 같은 인과를 2개 이상 출처가 진술(멀티소스 수집) |
| 예측 확인 창 | 없음 | 시간/사건 스트림 또는 후속 문서 |
| 방향 통제 | 있음(역방향·셔플) | 유지 — 현재 셔플과 구분 안 됨 |

## 게이트 (`verify_causal0280.sh` → `V0280-CAUSALDATA-PASS`)

```text
PURITY        LLM/외부 fitter 없음
DETERMINISM   데이터셋 재구성 md5 동일
LEAKAGE       공리 지지 URL과 test URL 교집합 0
APPLY         도출·확인·셔플·역방향 수치 보고
DOC           방향성 증거가 없으면 문서가 그 사실을 명시해야 통과
V0280-CAUSALDATA-PASS
```
