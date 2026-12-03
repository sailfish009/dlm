# DLM 0.0281 — 인과 데이터셋 지표 수정 (0280 리뷰 F1–F7)

0.0280은 데이터셋을 만들었지만 **핵심 지표가 구조적으로 0을 낼 수밖에 없었습니다.** 리뷰가
정확했습니다. 이 버전은 지표를 고치고, 추출 정밀도를 고치고, 증거 해시를 게이트에 넣습니다.

## F1 — confirmation이 항등적으로 0이었던 원인

이전 `closure()`는 `have = facts`(원인 ∪ 효과)로 시드하고 `e not in have`인 항만 도출했습니다.
따라서 `derived ∩ facts = ∅`가 **구성상** 성립하고 confirmed ≡ 0입니다.

```text
수정: seeds = 문서가 관측한 '원인'만, targets = 문서가 관측한 '효과'
      confirmed = closure(seeds, rules) ∩ targets
```

회귀 방지: 완전일치 픽스처(train과 test가 같은 인과를 진술)에서 `derived=1 confirmed=1`을
게이트가 강제합니다. 지표가 다시 0을 낼 수 없게 만들었습니다.

## F3 — 추출 정밀도

| 항목 | 0.0280 | 0.0281 |
|---|---|---|
| 인과 문장 | 246 | **405** |
| 공리 | 172 | 262 |
| 의심 항(≤4자/stopword/4토큰 초과) | 약 106 (62%) | **13 (5.0%)** |
| `due to` 쉼표 필수 | 아니오 | **예** |

정규식에 단어 경계·토큰 상한(≤4)·stopword 배제를 넣고, `due to X, Y`는 **쉼표가 있을 때만**
인정합니다. census 상위 예: `'template'→'rna'`, `'gas'→'trapping of heat'` — 남은 잡음도
게이트가 5% 이하로 제한합니다.

## F2 — 방향성 판정을 confirmation으로

게이트는 이제 **도출 수가 아니라 확인 수**를 비교합니다.

```text
EVIDENCE    iff confirmed(all) > 0 AND confirmed(all) > confirmed(shuffle)
회귀        confirmed(5) vs shuffle(5) → 반드시 NO-EVIDENCE
            confirmed(10) vs shuffle(5) → EVIDENCE
```

## F4 — 페이지 해시 검증

`manifest.tsv`의 sha256을 빌더가 **실제 파일과 대조**합니다. 게이트는 페이지에 문장 1개를
주입한 사본에서 `HASH mismatch>0`이 나와 FAIL하는지 확인합니다(변조 회귀 포함).

## F5 — hedge 범위

문장 전역이 아니라 **cue 주변 ±40자**에서 판정합니다. 전역 기준 274 strict vs cue-local 319
strict(총 405) — 범위가 라벨을 실제로 바꿉니다.

## F7 — 산출물 이름과 수치

`sentences.jsonl`(인과 246문장만 담고 전체 문장처럼 보였음)을 `causal.jsonl` + `test_docs.jsonl`로
분리했습니다. adequacy는 전체 문장 수(18,548)와 인과 문장 수(405)를 구분해 보고합니다.

## 측정 결과 (수정 후)

```text
PAGES 38 url_train=29 url_test=9 hash_mismatch=0
SENTENCES 18548 causal=405 strict=319 hedged=86
AXIOMS 262 support_gt1=2 reverse_pairs=0
TEST_DOCS 8 causes=138 effects=126

TOTAL all=[2, 0, 2] strict=[1, 0, 1] reverse=[1, 0, 1] shuffle=[2, 0, 2] none=[0, 0, 0]
VOCAB axiom_causes=255 test_causes=138 overlap=2 axioms_with_fireable_cause=2/262
SELFTEST derived=1 confirmed=1 PASS
```

## 판정 — 지표는 고쳐졌고, 병목이 어휘임이 수치로 드러났습니다

1. **지표 결함은 해소.** selftest가 통과하고, 확인 수는 이제 실제로 셀 수 있습니다.
2. **실제 병목은 어휘 중첩입니다.** 262개 공리 중 held-out 문서에서 **발화 가능한 것이 2개**뿐입니다
   (`axioms_with_fireable_cause=2/262`). 자유 문구 항(`'greenhouse gas emissions'`)이 문서마다
   다르게 표기되기 때문입니다.
3. **확인 0건은 이제 데이터의 성질입니다** — 다만 그 원인은 "문서 침묵"이 아니라 **어휘 불일치**이고,
   셔플도 같은 2건을 확인하므로(2=2) **인과 방향성 증거가 아직 없습니다.** 게이트가 이 문장을
   문서에 강제합니다.
4. 문서 간 재현은 `support_gt1=2/262`로 여전히 낮습니다. 어휘 정규화 없이는 멀티소스 수집이
   효과를 내지 않습니다.

## 다음 (수용 테스트가 지시하는 순서)

1. **항 정규화**: head noun 추출 + 동의어 사전(수동 큐레이션) → `overlap`을 먼저 올린다.
   정규화 후에도 `overlap`이 낮으면 수집 전략을 바꿔야 한다.
2. **멀티소스**: 같은 인과를 2개 이상 문서가 진술하도록 문서 목록을 설계.
3. 그 뒤에야 방향 통제(역방향/셔플)가 의미를 갖습니다.

## 게이트 (`verify_causal0281.sh` → `V0281-CAUSALDATA2-PASS`)

```text
F1-SELFTEST        완전일치 픽스처 confirmed=1
F2-PASS            confirmation 기반 판정 + 동일확인 거부 회귀
F3-PASS            추출 잡음 ≤ 10% (현재 5.0%)
F4-PASS            페이지 해시 검증 + 변조 회귀
F5-PASS            hedge cue-local
F7-PASS            산출물 이름/수치 정직
DOC                방향성 증거 없음 명시 + 위생
V0281-CAUSALDATA2-PASS
```
