# DLM 0.0287 — 단일 트리 통합: 언어층을 dlm 커널의 입출력·반례 경계로 편입

0.0286은 Maru-native 능동 정책 학습을 커널 안에서 닫았다. 0.0287은 **두 번째 본선 트리
meowdlm_v0.0071 의 언어층을 dlm 트리 안으로 흡수**하되, 코드를 합병하지 않고 **경계 계약**으로
연결한다. 폐쇄·증명·기저는 dlm 커널이 전담하고, 언어층은 파싱·의미 조립·대명사 해소·실현의 매
단계를 증명서와 기권으로 닫아 커널에 넘긴다.

```text
문장 → sem(트리+노드 증명서) → an(대명사/기권) → nm/pname(원자)
     → l-fact/l-rule → l-close / p-prove (dlm 커널, 진리 게이트)
     → 결론 원자 + 증명 체인 → pn-realize → fg/lf 두 판정기 → pn-shallow 역파싱 → 같은 원자
```

`meowdlm/src/meow/horn.l` 은 **이관하지 않는다**. 고정 4관계 폐쇄기는 dlm `infer.l`/`proof.l`
로 대체된다. meowdlm_v0.0071 은 기준 아카이브로 동결한다(37개 누적 실험은 들고 오지 않음).

## 1. 이관 범위

`src/dlm/lang/` (12 모듈 + 2 브리지)

| 파일 | 출처 | 해시(12) | 변경 |
|---|---|---|---|
| lexfeat.l fgw.l fgrammar.l sem.l certify.l an.l nm.l surface.l morph.l syntax.l agree.l | meowdlm 0.0071 | 동일(부록 A) | 무수정 |
| eq.l | meowdlm 0.0071 | `49f7cf30c1d3`→`bacb3c20b299` | `load` 경로 2줄만 `state/`→`data/lang/` |
| conversion.l | meowdlm 0.0071 `src/maru/` | 동일 | 무수정(문자열/배열 런타임) |
| pname.l | pname_v0.0001 | `9eaae83df582` | 무수정 |
| langdata.l | 신규 | — | fg-decl11 + 인과/isa 어휘 + 명명·실현 표 + 셔플 대조 |
| bridge.l | 신규 | — | 언어층↔커널 계약(아래 §2) |

`data/lang/`: `lexfeat_data.l`(45어), `syntax_grammar.l`(33규칙), `syntax_lexicon.l`(458어),
`syntax_corpus.l`(1,000문장), `surface_*.l`, `ana_fixture.l`, `eq_kb.l`/`eq_q.l`(0.0071 파생 고정).
`data/native_a1/ttt-native.l`: 0.0286 TTT 데이터(경로만 이동).

`src/dlm/nl.l` 은 남겨두되 **교차 경로에 쓰지 않는다**(고정 문자열 패턴 3종, 레거시 스모크).
`lang/` 이 nl.l 의 역할을 대체한다.

## 2. 경계 계약 (`bridge.l`)

- `lg-named`/`lg-name1`: 의미항 → `(atom pred (arg ...))` (nm/pname). 실패 시 `()` = 기권.
- `lg-fact`/`lg-rule`/`lg-close`: 원자 → 커널 사실/규칙 → `l-close`(status, table, steps).
- `lg-prove`/`lg-check`: `p-prove` + **독립 검사기** `p-proof-check`. 증명 없으면 `fail`.
- `lg-why-rules`/`lg-why-facts`: 증명 트리에서 규칙 인덱스·사용 사실 id 만 뽑는다(생성 모델 없음).
- `lg-realize`/`lg-accept?`/`lg-parse`/`lg-roundtrip`: 표면 실현 → `fg-accept-gen` ∧ `lf-check`
  → `pn-shallow` 역파싱 → 원자 키 동일성.
- `lg-proof-surface`: 증명된 결론만 실현 대상으로 삼는다(증명→표면).

언어층은 커널에 원자만 넘기고, 커널은 표면 문자열을 보지 않는다. 반례가 언어 문제인지 규칙
문제인지는 이 경계의 어느 쪽에서 실패했는지로 분리된다(0.0288 의 실험 대상).

## 3. 게이트 (`./verify.sh`)

사전등록: 이 문서를 먼저 쓰고 게이트를 실행했다. 기본 실행은 sem 1,000문장(약 6분),
`LANG_CHUNKS=200` 은 개발용, `LANG_FULL=1` 은 대명사 코퍼스까지(느림).

```text
PURITY-PASS    lang/ 에 horn.l 없음, import torch/openai 없음, 커널 l-close/p-prove 사용
A-KERNEL-PASS  active test=16/16 l90=18 < random=48 | TTT ID3=244/288   (0.0286 회귀)
B1-DERIVE-PASS parsed=286/1000 cert=286/286 recognizer-parity mismatch=0
B1-ORACLE-PASS 독립 Python 오라클: DERIVED 286/1000, SEM 286/286, CERT 286/286
B2-CERT-PASS   9 트리 수용, 변조 18/18 거부(전노드 재유도)
B3-ANFIX-PASS  대명사 고정 20/20 (기권 포함)
B4-EQUIV-PASS  off=0.00 on=1.00 overmerge=0.00 (n=40)
B5-SURFACE-PASS 15/15 범주 실현
B6-NM-PASS     462 원자 전부 fg/lf/rt 통과
C-CROSS-PASS   naming=32/32 rt=32/32 shuf=0 | closure 2 | proof ok+cf
               surface "a pest decreases a growth" | isa "a cat is a animal"
V-0287-INTEGRATION-PASS
V-0287-CROSS-BOUNDARY-PASS
V-0287-DONE
```

`C-CROSS` 는 새 연구 게이트다. 사전등록 기준과 결과:

| 게이트 | 기준 | 결과 |
|---|---|---|
| C-a 명명 | 32/32 | 32/32 |
| C-b 왕복(두 판정기+역파싱) | 32/32 | 32/32 |
| C-c 술어 부호 셔플 | 0/32 | 0/32 |
| C-d 커널 폐쇄 | 목표 2개 도출, 신규 2 | `complete`, 2 |
| C-e 증명 | `p-prove`+`p-proof-check`, 규칙 사용 ≥1, 반사실 실패 | ok, 규칙 1, 반사실 실패 |
| C-f 증명→표면 | 실현·역파싱 동일 원자 | 동일 |
| C-g isa 사슬 | 도출+증명+왕복 | 통과 |

증명 체인 예(생성 텍스트가 아니라 증명에서만 유도):

```text
neg_edge(pest,growth) ⇐ pos_edge(pest,damage) [f1], neg_edge(damage,growth) [f3], rule#1
표면: "a pest decreases a growth"  (fg 1 / lf 1 / 역파싱 동일)
```

## 4. 경계(주장하지 않는 것)

- 교차 픽스처는 **닫힌 소우주**다: 어휘 45 + 인과/isa 19, 문장 32 + 사실 5, 규칙 2.
- 실현은 관사가 항상 `a/the` 이고 `an animal` 이 아니다(문법 게이트는 통과, 영어로는 어색).
- 대명사는 고정 20케이스만 기본 게이트다. 코퍼스 감사는 `LANG_FULL=1` 이며 **1·2인칭만** 있어
  3인칭 실전 평가가 아니다(0.0071 코퍼스 한계 그대로).
- `eq_kb`/`eq_q` 는 0.0071 파생 데이터를 고정했다. 재생성 게이트는 아직 없다.
- 증분 폐쇄(TMS/DRed) 없음: 편집마다 `l-close` 전체 재계산. 0.0289 과제.
- 다조건 실데이터 학습(TTT 0.847 vs Python 0.979)은 그대로 미해결.

## 5. 다음

1. **0.0288** 교차 경계 능동 개정: 자연어 정책/인과 입력 → 오라클 반례 → 어휘/동치 개정 vs
   규칙/예외 개정 분기. 성공 기준은 두 오류원 혼동 0 + 양쪽 cert 회귀 0 + active < random.
2. sem.l 의미항을 fact/rule/neg/exception 으로 확장(조건절·부정·3항). 현재 VP 의미항은
   머리 동사+첫 NP 만 남긴다.
3. eq/nl 일반화는 458어휘 + morph + LIFT_CLASS 로 넓히되 과잉병합 팔을 항상 함께 측정.

## 부록 A. 이관 모듈 해시(12자)

```text
lexfeat 8e0efae81229  fgw ad50d643d3ae  fgrammar 68d9517a3262  sem 416dd595af16
certify 26053dd21272  an 10176d516f8a   nm be93baf3f2a3     surface d850337e5931
morph 5b8f2e3fa399    syntax bef669272504 agree e9a4b902b7bf  pname 9eaae83df582
eq(원본) 49f7cf30c1d3 eq(이관) bacb3c20b299  (load 경로 2줄 외 무수정)
```

## 재실행

```bash
cd /research/dlm_v0.0287
./verify.sh                 # 전체(약 6분)
LANG_CHUNKS=200 ./verify.sh # 개발용(약 1.5분)
LANG_FULL=1 ./verify.sh     # 대명사 코퍼스 포함
```