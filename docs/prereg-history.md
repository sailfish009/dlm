# Pre-registration history

각 버전의 사전등록 원문. 실행 스크립트 31개를 문서 하나로 통합했다(0477 정리).


## 00-prereg-0445

```sh
#!/usr/bin/env bash
# dlm 0.0445 — pre-registration: cross-session reuse of a sentence-derived rule.
# Registered before measurement. Offline, no network, no credentials.
cat <<'T'
PREREG 0445-SENTENCE-PERSISTENCE AT=dlm_v0.0445

Question: does storing the accepted utterances (not the derived facts) let a new process
recover the same closure, and can a rule learned from session A's sentence be reused in
session B without re-ingesting the utterance by hand?

Design (single fixture, 5-template vocabulary):
  Session A: ingest t1 "alice can read report", t2 "bob can read report",
             t3 "if someone can read report then someone can read summary",
             t4 malformed "report read can alice" (must abstain). Save.
  Session B: fresh process. load the file, then query:
             B-FACT  can(bob, read, report)        direct fact from t2
             B-RULE  can(bob, read, summary)       only derivable via the rule from t3
             B-ABSENT can(carol, read, summary)    must be false
             load again, then re-read the closure (idempotence)

Primary claims (registered):
  P1 replay  : after load, derived atom count and closure equal session A's (4).
  P2 reuse   : B-RULE is true and is not derivable from facts alone (discriminative:
               bob has no summary fact; only the t3 rule yields it).
  P3 abstain : the malformed utterance is not stored (sentence count 3, not 4).
  P4 idempot : a second load yields identical rule/sentence/atom counts (no duplication).

Rejection conditions:
  If replay changes the closure, the stored form is lossy -> the persistence claim is dropped.
  If B-RULE is false, rules are not reused -> the cross-session claim is dropped.
  If B-SENTS > 3 or counts drift on reload, replay duplicates state -> claim dropped.

Unit of storage: the utterance (turn id + token list). Facts and rules are re-derived on
load. Storing derived facts would hide a parse change; storing the utterance keeps the
parser as the single source of truth and makes the replay auditable.

Boundaries: one fixture, 5 templates, closed lexicon. This establishes replay and reuse for
those templates, not for general English. No LLM in the path.
T
```


## 00-prereg-0446

```sh
#!/usr/bin/env bash
# dlm 0.0446 — 사전등록: 대화에서 온 금지가 사실 수용을 막는가 (대조군 OFF 포함).
set -euo pipefail
echo "PREREG 0446-DIALOGUE-PROHIBITION AT=dlm_v0.0446"
echo "H-NEG: neg 문장('no one can write report')은 ground 금지 3개로 펼쳐지고,"
echo "       게이트 ON이면 이후 충돌 사실 'alice can write report'는 거부되며 무관한 사실은 수용된다."
echo "       게이트 OFF(대조군)면 충돌 사실도 수용된다."
echo "측정: (dlm 'negs-mode N) x {neg 문장, 충돌 사실, 무관 사실} -> ingest 반환값."
echo "지지 조건: ON-REJECT=reject conflict AND ON-SAFE=ingested AND OFF-FACT=ingested."
echo "반증 조건: ON/OFF가 동일한 판정을 내리거나, ON이 무관한 사실까지 거부하면 기각."
echo "임계값 조정 금지: 위 3조건은 사전에 고정한다."
echo "PREREG-0446-REGISTERED"
```


## 00-prereg-0447

```sh
#!/usr/bin/env bash
# dlm 0.0447 — 사전등록: 0446 리뷰 지적 4건의 수정과 판정 조건.
set -euo pipefail
echo "PREREG 0447-NEG-CLOSURE AT=dlm_v0.0447"
echo "D1 공허한 검사: has는 2항 전용이므로 3항 호출 (dlm 'has \"alice\" \"can\" \"write\")는 항상 ()."
echo "   수정: 검사는 (dlm 'holds \"can\" \"alice\" \"write\" \"report\")로 한다."
echo "   지지 조건: OFF=true AND ON=(). 반증: 두 팔이 같으면 게이트 무효."
echo "D2 규칙 경유 도출 우회: 규칙 문장 수용 전 시험 폐포(new-atoms)를 금지 목록과 대조."
echo "   지지 조건: R-RULE=reject conflict AND R-HOLDS=(). 반증: R-RULE 수용 또는 R-HOLDS=true."
echo "D3 세션 경계: neg 문장을 pv-sentences에 기록하고 k-load에서 pv-negs를 초기화한 뒤 재생."
echo "   지지 조건: PB-NEGS=3 AND PB-REJECT=reject AND PB-HOLDS=(). 반증: 재생 후 PB-NEGS=0."
echo "D4 이중 경로: admit-rule도 first-conflict-atom을 반례로 취급(고정 pv-prohibited와 병존)."
echo "   지지 조건: G-ADMIT 기존 판정 불변(9->11, 11->9, 9->11)."
echo "부수: dlm 디스패치를 cond로 전환(괄호 수동 조정 제거). 지지 조건: G-SYM~G-LLM-MOCK 전 게이트 불변 통과."
echo "임계값 조정 금지: 위 조건은 측정 전에 고정한다."
echo "PREREG-0447-REGISTERED"
```


## 00-prereg-0448

```sh
#!/usr/bin/env bash
# dlm 0.0448 — 사전등록: 역순 금지 도착의 모순 해소, 발화 단위 철회, 금지의 규칙 채택 차단.
set -euo pipefail
echo "PREREG 0448-NEG-ORDER AT=dlm_v0.0448"
echo "배경: 0447은 '금지 선행 -> 사실 후행'만 닫았다. 역순(t0 사실, t1 금지)에서 holds=true & negs=3 모순이 남았다."
echo "P1 모순 해소: neg-mode 0은 (reject conflict-existing <atom>)로 명시 거부(금지 미수용, 모순 없음),"
echo "   neg-mode 1은 원인 turn 철회 후 금지 수용(개정 영수증: revised t1 retracted t0 prohibitions 3)."
echo "   지지: RV0-NEG=reject-conflict-existing AND RV0-NEGS=0 AND RV1-NEG car=revised AND RV1-HOLDS=()."
echo "   반증: 두 팔 모두 holds=true & negs=3(모순 잔존), 또는 두 팔 판정이 동일."
echo "P2 철회 영속: 개정 후 save/load에서 철회된 사실이 되살아나지 않고 금지가 유지."
echo "   지지: RR-NEGS=3 AND RR-HOLDS=() AND RR-SENTS=1. 반증: RR-HOLDS=true."
echo "P3 발화 단위 철회: (dlm 'retract-turn t)가 해당 발화만 제거."
echo "   지지: RT-AFTER=() AND RT-KEPT=true AND RT-RET sentences=1."
echo "P4 금지의 규칙 채택 차단: pv-negs가 admit-rule 후보를 (reject counterexample)로 막는다."
echo "   지지: AN-ON-ADMIT=reject counterexample AND AN-OFF-ADMIT=accept(대조군)."
echo "   반증: 두 팔 동일, 또는 OFF도 거부(게이트 무효)."
echo "임계값 조정 금지: 위 조건은 측정 전에 고정한다."
echo "PREREG-0448-REGISTERED"
```


## 00-prereg-0449

```sh
#!/usr/bin/env bash
# dlm 0.0449 — 사전등록: guard(unless) 수용과 계층화 부정 폐포 통합.
set -euo pipefail
echo "PREREG 0449-GUARD-CLOSURE AT=dlm_v0.0449"
echo "P1 guard 수용: 'someone can read budget unless someone is blocked' 가 pv-sguards 에 들어가고"
echo "   ds-apply-guards 가 규칙 몸체에 (not exc) 를 붙여 n-close 폐포에 반영된다."
echo "   지지: GU-PRE=true (guard 이전 도출) AND GU-AFTER=true (예외 미성립) AND GU-EXC=() (예외 성립)."
echo "   반증: GU-AFTER=() (guard 이 과도하게 차단) 또는 GU-EXC=true (예외 미적용)."
echo "P2 대조군: 같은 대화에서 guard 문장만 빼면 예외 상태에서도 도출이 유지된다."
echo "   지지: GO-EXC=true. 반증: GO-EXC=()."
echo "P3 복원: guard 는 발화에서 재생되므로 새 세션에서도 동일하게 작동한다."
echo "   지지: GR-EXC=() AND GR-GUARDS=1. 반증: GR-GUARDS=0."
echo "P4 계층화: 예외 술어를 머리로 하는 규칙은 사이클을 만들므로 수용 거부."
echo "   지지: US-OK 수용 AND US-BAD=(reject unstratified). 반증: US-BAD 수용."
echo "P5 회귀: 폐포 엔진 교체(l-close -> n-close) 후에도 0446-0448 게이트가 불변 통과."
echo "   지지: G-NEG/G-NEG-RULE/G-NEG-PERSIST/G-NEG-ORDER/G-RETRACT-TURN/G-ADMIT-NEG 전부 PASS."
echo "임계값 조정 금지: 위 조건은 측정 전에 고정한다."
echo "PREREG-0449-REGISTERED"
```


## 00-prereg-0450

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0450 — A0 0449 결함 수정 회귀 + C1 0443 계열 미사용 시드 160-199 외삽.
set -euo pipefail
cat <<'T'
PREREG 0450-A0-C1 AT=dlm_v0.0450

=== A0: 0449 리뷰 결함 수정 (측정 아님, 회귀 게이트) ===
A0-1 retract-turn / k-load 가 pv-sguards 를 비운다.
  지지: GT-AFTER-GUARDS=0 AND GT-AFTER-BUDGET=true AND GL-L1G=1 AND GL-L2G=1.
A0-2 ingest-checked 의 계층화 검사가 새 guard 자신을 포함한다.
  지지: GA-GUARD=(reject unstratified) AND GA-GUARDS=0 AND GA-POST=true.
A0-3 문서 정정: ds-guard-of 는 l-atom-key(술어+인자) 로 첫 1건만 매칭,
  n-stratified? 는 부정 술어의 규칙-머리 금지(EDB) 조건.
  지지: docs/release-0449.md 본문이 위 서술과 일치.
A0 회귀: 0446-0449 게이트 22개 전부 PASS.

=== C1: [C] 축 재가동 — 0443 추출 연산자 외삽 ===
좌표: NTRAIN=80 EPOCHS=64, 오염 p=0.3 비공허 (0443 계승, 변경 없음).
시드: **160-199 (40개)**. 0443 은 120-139(탐색)·140-159(확증)을 썼으므로 이 구간은 설계 시점 미사용.
주지표: fd(basis,CLEAN) 1024입력 전수 정수 오차.
팔: E0 데드존부호, E1 다중 데드존(라벨), E2 다중 데드존(망), E3 그리디 flip(라벨),
    E4 그리디 flip(망), E5 망 무시 통제.

C1-H1 (망 정보 기여): mean(fd_E5) - mean(fd_E3) >= +20 을 지지로 본다.
   0443 확증 20시드에서 E5 254.0 > E3 155.2 (차 +98.8)였다. 40시드에서 +20 미만이면 기각.
C1-H2 (E3 의 E0 대비 우위 안정성): fd_E3 < fd_E0 인 시드가 28/40 이상이면 지지.
   0443 은 13/20 (65%)으로 기준 14/20 에 1시드 미달이었다. 70% 를 요구한다.
C1-H3 (이중모드 유지): E3 의 fd==0 비율 >= 0.25 AND median(fd_E3) <= 60 이면 지지.
   0443 확증에서 fd0 30%, 155.2 평균이었다.
반증: 위 3개 중 하나라도 미달이면 해당 가설 기각. 임계값 사후 조정 금지.
보조 보고: fd_net(CLEAN), E3 의 승/무/패 분해, 시드별 원자료 out/measure_ext.txt.

C2 (잔여 오차의 망 기여) 는 이번 버전에서 **측정하지 않는다**. 위 C1 결과가 나온 뒤
별도 사전등록으로 훈련 레버 1-2개를 고정한다 (사후 팔 추가 금지).
PREREG-0450-REGISTERED
T
```


## 00-prereg-0451

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0451 — C1-H2 기각 원인 규명: 추출 이득의 국면 판별을 미사용 시드 200-239 에서 확증.
set -euo pipefail
cat <<'T'
PREREG 0451-REGIME AT=dlm_v0.0451
배경: 0450 C1 에서 E3 는 40시드 중 17승 23무 0패. 사전등록 H2(28/40)는 기각됐다.
      탐색(160-199)에서 개선군과 무개선군을 가르는 특징은 fdnet_bp 뿐이었다
      (개선 mean 137.9 vs 무개선 35.1; nflip/err0 는 0.65/0.60 로 기저 0.575 근처).

확증 표본: **시드 200-239 (40개)**. 0443(100-159)·0450(160-199) 어디에도 쓰이지 않았다.
임계값은 탐색 표본 적합값을 그대로 동결한다 (사후 재조정 금지).

P-C1 (오라클 기반 국면 판별): improved := (fdnet_bp >= 120).
  지지: 정확도 >= 0.70.
  반증: 정확도 < 0.70. (탐색 적합 정확도 0.800, T=120 에서 TP10 FP1 FN7 TN22)
P-C2 (비오라클 특징 불충분): err0 와 nflip 의 최적 임계값 정확도가 각각 <= 0.70.
  지지: 두 특징 모두 0.70 이하. 반증: 어느 하나라도 0.71 이상(그 특징은 배치 가능한 예측기 후보).
P-C3 (방향 재현): mean(fdnet_bp | improved) > mean(fdnet_bp | no-improve).
  지지: 부등호 성립. 반증: 역전 또는 동일.

주의: P-C1 의 fdnet 은 CLEAN 오라클을 쓰는 진단량이다. 배치 가능한 선택기가 아니라
      원인 설명이다. P-C2 가 그 배치 불가능성을 함께 고정한다.
임계값 사후 조정 금지.
PREREG-0451-REGISTERED
T
```


## 00-prereg-0452

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0452 — C2: 훈련 레버가 망-기저 오차와 추출 이득을 움직이는가. 미사용 시드 240-279.
set -euo pipefail
cat <<'T'
PREREG 0452-C2-LEVERS AT=dlm_v0.0452
배경: 0451 에서 추출 이득의 유무는 망-CLEAN 거리(fdnet)로 방향만 재현되고 이진 임계는 재현되지 않았다.
      C2 는 잔여 오차(fd_net bp mean 78.8)를 훈련 레버로 줄일 수 있는지, 줄이면 추출 이득이 따라오는지 묻는다.
확증 표본: **시드 240-279 (40개)**. 0443(100-159)·0450(160-199)·0451(200-239) 어디에도 쓰이지 않았다.
좌표 불변: NTRAIN=80 EPOCHS=64 p=0.3. 레버는 bp 훈련에만 작용(local 망 불변).
기준 L0(WD=0,MOM=0)은 0451 과 바이트 동일 출력임을 먼저 확인했다(SEED=200 전 항목 일치, gradcheck PASS).

팔 (측정 전 고정, 추가 금지):
 L0 WD=0    MOM=0    기준
 L1 WD=0.01 MOM=0
 L2 WD=0.05 MOM=0
 L3 WD=0    MOM=0.9

C2-H1 (오차 감소): 어떤 팔이든 mean(fd_net bp) <= 0.85 * mean(L0 fd_net bp).
  지지: 최소 팔이 15% 이상 감소. 반증: 전 팔이 15% 미만 감소.
C2-H2 (추출 비악화): 모든 팔에서 mean(fd_E3) <= mean(L0 fd_E3) + 10.
  지지: 전 팔 만족. 반증: 한 팔이라도 +10 초과.
C2-H3 (무개선 국면은 훈련 결함이 아니다): L0 에서 fd_E3==fd_E0 인 시드 집합 T 에 대해,
  어떤 팔이든 fd_E3 < fd_E0 를 만드는 시드 비율 < 0.30.
  지지: 비율 < 0.30 (= 국면은 훈련으로 바뀌지 않는다). 반증: >= 0.30 (= 훈련 결함이었다).
C2-H4 (보고 규칙): E5-E3 격차를 국면별(fdnet<120, >=120)로 분해 보고한다.
  레버가 fd_net 을 줄이면서 격차를 ±10 이내로 두면 "추출 효과 없음"으로 결론한다.
임계값 사후 조정 금지. 팔 추가 금지.
PREREG-0452-REGISTERED
T
```


## 00-prereg-0453

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0453 — Maru 안에서 영문 문자열을 토큰화해 DLM 이 직접 학습하는 경로.
set -euo pipefail
cat <<'T'
PREREG 0453-ENGLISH-READ AT=dlm_v0.0453
배경: 0444-0452 의 수용 경로는 (dlm 'ingest "t1" (list "alice" "can" "read" "report")) 처럼
      **토큰 리스트**를 요구했다. 사용자가 영문 문장을 그대로 입력하는 경로가 없었다.
      현재 바이너리에 read-line/eval-string 은 없으나 file-read-byte 로 fd 를 읽을 수 있으므로,
      토큰화와 수용을 Maru 안에서 닫는다 (외부 프로세스/토크나이저 없음).

P1 문자열 수용: (dlm 'read "<영문>") 이 문자열을 토큰으로 분해해 ingest-apply 에 넘긴다.
  지지: 'alice can read report' -> holds can alice read report = true 이고
        같은 문장을 토큰 리스트로 넣은 결과와 상태가 동일.
  반증: 두 경로의 holds/facts/atoms 가 다르거나 read 가 unparsed 를 반환.
P2 미지 어휘 거부: 사전에 없는 단어는 조용히 수용되지 않는다.
  지지: 'zzz can foo report' -> car=abstain (facts 0/atoms 불변).
  반증: ingested 반환 또는 atoms 증가.
P3 stdin 루프: (dlm 'repl) 이 /dev/stdin 을 줄 단위로 읽어 문장마다 수용한다.
  지지: 파이프로 3문장을 주면 read 3, ok >= 2, 최종 atoms >= 3, 규칙 재사용 holds=true.
  반증: read 0 이거나 EOF 에서 종료하지 못함(타임아웃).
P4 파일 루프: (dlm 'read-file "<path>") 이 같은 처리를 파일에 대해 수행한다.
  지지: 3줄 파일에서 read 3, ok >= 2.
P5 금지/guard 혼합: 파일에 neg 문장과 guard 문장을 넣으면 각각 금지·예외로 처리된다.
  지지: prohibitions=3 AND guards=1 (혼합 파일).
임계값 사후 조정 금지.
PREREG-0453-REGISTERED
T
```


## 00-prereg-0454

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0454 — 영문 REPL 에서 세션 제어(개정 모드/게이트/저장/적재/상태/종료)를 노출.
set -euo pipefail
cat <<'T'
PREREG 0454-REPL-COMMANDS AT=dlm_v0.0454
배경: 0453 의 영문 REPL 은 문장만 받고, 0448 의 개정 모드(neg-mode 1)는 Lisp 식으로만 바꿀 수 있었다.
      ":명령" 첫 토큰을 명령으로 해석해 세션 제어를 영문 표면에 노출한다.
규칙: 첫 토큰이 ':' 로 시작하면 명령, 아니면 문장. 명령은 학습 상태를 바꾸지 않는다(문장 아님).
명령 목록(측정 전 고정): :revise on|off, :gate on|off, :save <path>, :load <path>, :status, :help, :quit.

P1 개정 모드 노출: ':revise on' 뒤 사실 선행 + 금지 후행이 개정으로 해소된다.
  지지: CMD-REV=(revise 1) AND NEG-REV car=revised AND 최종 holds=().
  반증: (reject conflict-existing) 이 나오거나 holds=true.
P2 게이트 노출: ':gate off' 면 금지가 이후 사실을 막지 않는다.
  지지: CMD-GATE=(gate 0) AND 이후 충돌 사실이 ingested.
P3 저장/적재: ':save <path>' 뒤 ':load <path>' 가 같은 상태를 복원한다.
  지지: LOAD 후 sentences/atoms/guards 가 SAVE 직전과 동일.
P4 미지 명령 무시: ':nope' 는 (unknown :nope) 이고 atoms 불변.
  지지: UNK car=unknown AND atoms 변화 없음. 반증: ingested 또는 atoms 증가.
P5 종료: ':quit' 이 루프를 끝내고 이후 줄을 처리하지 않는다.
  지지: quit 이후 라인에서 READ rN 이 더 나오지 않음.
P6 회귀: 0453 의 G-READ/G-READ-FILE/G-REPL 및 0446-0452 게이트 불변 통과.
임계값 사후 조정 금지.
PREREG-0454-REGISTERED
T
```


## 00-prereg-0455

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0455 — Maru freestanding 이미지에 C 암호를 링크하고 C ABI 호출·엔트로피를 게이트로 고정.
set -euo pipefail
cat <<'T'
PREREG 0455-C-LINK AT=dlm_v0.0455
배경: 0454 시점 Maru 는 정적 freestanding 바이너리(-Bstatic -nostdlib)라 libc 가 없다.
      그러나 define-C-function + 링크 라인 추가 경로가 이미 존재한다(arrays.l:248, array_view_join.c).
      이 경로로 **검증된 C 암호 라이브러리**를 실제로 링크해 호출되는지 확인한다.
목적 한정: TLS 도입이 아니라 (i) C ABI 링크, (ii) 엔트로피, (iii) 독립 참조 대조의 3가지 발판만 측정한다.
라이브러리: 시스템 mbedtls3 (libmbedcrypto.a, SHA-256). 자체 구현 암호 없음.
셔틀(shim)은 libc 부재로 필요한 심볼만 제공한다: memcpy/memset, bump 할당자(malloc/free),
time/clock_gettime/gmtime_r 스텁, __stack_chk_fail 스텁. 셔틀은 암호 로직을 포함하지 않는다.

G1 링크: 새 이미지가 빌드되고 maru_sha256 심볼이 들어있다.
  지지: 빌드 성공 AND nm 에 maru_sha256 존재. 반증: 링크 실패.
G2 C ABI 호출: Maru 가 sha256("abc") 를 호출해 32바이트를 돌려받는다.
  지지: 16진 문자열이 ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
        (= sha256sum / coreutils 독립 참조). 반증: 불일치.
G3 두 번째 입력: 빈 문자열 e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.
  지지: 일치. 반증: 불일치 (구현이 아니라 배선 오류로 간주).
G4 엔트로피: getrandom(318) 이 요청 길이만큼 채우고 두 호출이 다르다.
  지지: 두 호출 32바이트가 모두 0 이 아니고 서로 다름. 반증: 동일/전부 0.
G5 회귀: 0454 의 28개 agent 게이트 + 실험 게이트 불변 통과.
임계값 사후 조정 금지.
PREREG-0455-REGISTERED
T
cat <<'T2'

=== 편차 기록 (측정 후 추가, 사전등록과 다름) ===
D1 라이브러리 변경: 사전등록은 "시스템 mbedtls3 (libmbedcrypto.a)" 였으나,
   distro libmbedcrypto.a 의 오브젝트가 스택 보호를 위해 %fs:0x28(TLS) 을 참조하고
   Maru freestanding 이미지에는 TCB 가 없어 호출 즉시 SIGSEGV 가 났다
   (실측: maru_probe2(mode 0..3) 전부 core dump, 동일 심볼은 호스트 동적 링크에서 정상).
   대응: SHA-256 을 TLS·libc 비의존 자체 C 로 대체했다(src/maru/source/c/maru_crypto_shim.c).
   게이트는 변경하지 않았다: 여전히 coreutils sha256sum 과 바이트 동일성을 요구한다.
   한계 명시: 자체 구현은 상수시간 보장이 없으므로 TLS/서명 검증에 쓰지 않는다.
D2 엔트로피 경로 변경: sock-random(getrandom 318) 은 버퍼 채우기형이라
   <data> 복사 전달 때문에 Maru 쪽에 반영되지 않았다(실측: 32바이트 전부 0).
   대응: /dev/urandom + file-read-byte 로 얻는다. SYS_getrandom 바인딩과 sock-random 은 제거.
D3 ABI 제약 추가 발견: define-C-function 호출에서 1인자 함수는 SIGSEGV, 2·3인자는 정상
   (실측 maru_probe3(1,2)=103, maru_probe4(1,2,3)=206, 1인자 probe2 는 전 모드 core dump).
   따라서 C 래퍼는 인자를 2개 이상 받도록 설계한다.
T2
```


## 00-prereg-0456

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0456 — BearSSL 을 freestanding 으로 빌드해 Maru 에 링크, 프리미티브 2종 독립 대조.
set -euo pipefail
cat <<'T'
PREREG 0456-BEARSSL AT=dlm_v0.0456
배경: 0455 에서 (i) distro 암호 아카이브는 TLS(%fs:0x28) 때문에 호출 불가, (ii) <data> 는 복사 전달이라
      C 가 Maru 버퍼에 쓸 수 없음, (iii) 1인자 C 호출은 크래시 — 세 제약이 확정됐다.
      이 제약을 만족하도록 BearSSL 을 소스에서 freestanding 으로 빌드해 링크한다.
빌드 조건: -ffreestanding -fno-stack-protector -fno-builtin, libc 의존은 memcpy/memset 뿐(0455 셔틀이 제공),
           config.h 에서 BR_USE_{UNIX_TIME,GETENTROPY,URANDOM,WIN32_RAND,RDRAND} 비활성.
           컴파일 대상: hash/sha2small, hash/dig_size, mac/hmac, symcipher/{aes_common,aes_ct,aes_ct_ctr,aes_ct_enc},
           int/*, codec/*.
API 형태: 모든 래퍼는 인자 2개 이상, 출력은 값 반환(버퍼 쓰기 금지).

P1 HMAC-SHA256: key="key", msg="The quick brown fox jumps over the lazy dog".
  지지: hex == f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8
        (게이트에서 Python hmac/hashlib 로 재계산해 비교). 반증: 불일치.
P2 AES-256-CTR: key=00..1f, nonce=a0..ab(12B), cc=1, 평문 32바이트.
  지지: hex == 1108e4508f09f6c18a71596641588083cb5b287f65bf67cc1645f1b6640eafac
        (게이트에서 openssl enc -aes-256-ctr 로 재계산). 반증: 불일치.
P3 교차 확인: 0455 의 자체 SHA-256 과 BearSSL SHA-256 이 같은 입력에 같은 다이제스트를 낸다.
  지지: 두 경로 hex 동일 AND coreutils 동일.
P4 회귀: 0455 의 29개 agent 게이트 + 실험 게이트 불변 통과.
한계(사전 명시): 이번 범위는 레코드 계층이 아니다. TLS 핸드셰이크·인증서 검증은 포함하지 않는다.
임계값 사후 조정 금지.
PREREG-0456-REGISTERED
T
```


## 00-prereg-0457

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0457 — BearSSL HMAC-DRBG 를 Maru 엔트로피(/dev/urandom)로 시드하고 결정성·비반복을 확인.
set -euo pipefail
cat <<'T'
PREREG 0457-RNG AT=dlm_v0.0457
배경: 0456 은 프리미티브 발판이었고 RNG 배선이 없었다. TLS 레코드 계층은 br_ssl_engine 을 통해
      RNG 를 요구하므로, 그 전제를 먼저 닫는다.
방식: 엔트로피는 Maru 가 /dev/urandom 에서 file-read-byte 로 얻어 C 로 **값 전달**한다
      (0455: <data> 쓰기 불가 / 1인자 호출 크래시 제약 준수). C 쪽은 br_hmac_drbg 로 확장한다.

P1 시드 재현성: 같은 시드 32바이트로 두 번 초기화하면 같은 32바이트가 나온다.
  지지: gen1 == gen2. 반증: 다름(DRBG 상태가 시드로 결정되지 않음).
P2 시드 민감성: 다른 시드 32바이트로 초기화하면 다른 32바이트가 나온다.
  지지: gen1 != gen3. 반증: 같음.
P3 비영(non-degenerate): 세 출력 모두 전부 0 이 아니다.
  지지: 각 출력에 0 아닌 바이트 존재. 반증: 전부 0.
P4 회귀: 0456 의 30개 agent 게이트 + 실험 게이트 불변 통과.
한계: 이번 범위는 RNG 배선까지. 핸드셰이크·레코드 계층·인증서 검증은 포함하지 않는다.
임계값 사후 조정 금지.
PREREG-0457-REGISTERED
T
```


## 00-prereg-0458

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0458 — Maru freestanding 이미지에서 TLS 1.2 핸드셰이크와 인증서 검증.
set -euo pipefail
cat <<'T'
PREREG 0458-TLS AT=dlm_v0.0458
배경: 0457 은 RNG 배선까지였다. 0458 은 TLS 클라이언트 전체를 Maru 안에서 닫는다.
전제(0455-0457 확립): C 링크 가능, 1인자 C 호출 금지, <data> 쓰기 불가(값 반환), BearSSL 전체 freestanding 링크.

G1 링크: BearSSL 294개 소스가 freestanding 으로 컴파일되고 Maru 이미지에 들어간다.
  지지: 빌드 성공 AND nm 에 br_ssl_client_init_full / br_x509_minimal_init 존재.
G2 검증 팔: 로컬 openssl s_server (TLS1.2, CN=maru-test 자체서명, 유효 2026-12~2100) 에
  그 인증서를 신뢰 앵커로 고정해 접속하면 핸드셰이크가 완료된다.
  지지: TLS-ON-RET=0 AND TLS-ON-ERR=0 AND 상태에 SENDAPP 비트.
G3 대조군: 같은 서버·같은 인증서인데 앵커를 주지 않으면 검증이 실패한다.
  지지: TLS-OFF-ERR=62 (BR_ERR_X509_NOT_TRUSTED). 반증: 0 이면 검증이 무력화된 것.
G4 회귀: 0457 의 31개 agent 게이트 + 실험 게이트 불변 통과.
한계: 레코드 계층 이후(애플리케이션 데이터 송수신)는 이번 판정에 포함하지 않는다.
임계값 사후 조정 금지.
PREREG-0458-REGISTERED
T
```


## 00-prereg-0459

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0459 — HTTPS 응답 바이트를 Maru 문자열로 바꿔 문장 단위로 커널에 투입.
set -euo pipefail
cat <<'T'
PREREG 0459-HTTPS-INGEST AT=dlm_v0.0459
배경: 0458 에서 Maru 안 TLS 왕복(복호화 응답 4096바이트)이 확인됐다. 0459 는 그 바이트를
      DLM 의 수용 경로((dlm 'read ...))로 흘려보내 "웹 문서 -> 커널 판정" 순환을 닫는다.
방식: 응답 바이트를 1바이트씩 Maru 문자열로 옮기고(<data> 쓰기 불가 제약), 줄 단위로 쪼갠 뒤
      기존 ingest-lines 로 투입한다. 서버는 로컬 openssl s_server -WWW (TLS1.2, 앵커 고정).

P1 문자열 복원: 응답 N바이트가 Maru 문자열로 정확히 옮겨진다.
  지지: TLS-RESP-N > 0 AND 문자열 길이가 같고 첫 5바이트가 "HTTP/".
P2 문장 투입: 줄 단위 투입이 동작하고, 어휘에 맞는 줄은 ingested, 헤더/HTML 줄은 abstain.
  지지: 수용 ok >= 3 AND 기타(abstain) >= 1 AND 커널 원자 수가 증가.
P3 도출: 투입된 사실로 규칙/질의가 성립한다.
  지지: (dlm 'holds "can" "alice" "read" "report") = true (서버 문서에 그 문장이 있을 때).
P4 회귀: 0458 의 31개 agent 게이트 + 실험 게이트 + TLS 두 팔 불변 통과.
한계: 인증서 1개 고정, GET / 고정, 응답 4096바이트 상한. TLS 1.3 없음.
임계값 사후 조정 금지.
PREREG-0459-REGISTERED
T
```


## 00-prereg-0460

```sh
#!/usr/bin/env bash
# NOTE dlm 0.0460 — 이 파일은 사전등록이 아니다. 측정이 먼저 있었고, 아래는 그 사실의 기록이다.
set -euo pipefail
cat <<'T'
RECORD 0460-ACCEPTANCE (탐색, 사전등록 아님) AT=dlm_v0.0460
이 버전의 수용률 측정은 **사전등록 없이** 수행됐다. 따라서 아래 수치는 확증이 아니라 탐색이다.
게이트는 "재현"만 단언한다(같은 코퍼스에서 같은 카운트가 나오는지). 가설 지지 주장은 하지 않는다.

측정(로컬 s_server -WWW, TLS1.2, 앵커 고정, 한 세션 누적 투입):
  vocab  : lines 6, ok 4, other 2 (헤더 2), atoms 4
  prose  : lines 5, ok 0, other 5 (헤더 2 + 산문 3), atoms 4 (+0)
  html   : lines 8, ok 0, other 8 (헤더 2 + 마크업 6), atoms 4 (+0)
  mixed  : lines 6, ok 2, other 4 (헤더 2 + 산문 2), atoms 6 (+2)

관찰: 수용은 문장 형식이 어휘·5형식에 맞는지로만 갈린다. 산문·마크업은 전부 기권하고,
      혼합 문서에서는 어휘에 맞는 2줄만 정확히 수용됐다. HTML 안의 문장도 태그 때문에 거부된다.

확증 계획(0461): 새 코퍼스(미사용 문서 6종)에 대해 임계값을 먼저 고정하고 측정한다.
  - 어휘 문서: ok/lines >= 0.6
  - 산문/마크업: ok/lines <= 0.2
  - 혼합: 수용 수 == 어휘 문장 수 (정확히)
0460 의 수치를 0461 의 근거로 인용하지 않는다.
T
```


## 00-prereg-0461

```sh
#!/usr/bin/env bash
# PREREG dlm_v0.0461 — 0460 탐색의 확증: 새 코퍼스 6종, 임계값 측정 전 고정.
set -euo pipefail
cat <<'T'
PREREG 0461-ACCEPT-CONFIRM AT=dlm_v0.0461
배경: 0460 은 사전등록 없이 측정한 탐색이었다(acceptance: 어휘 4/6, 산문 0/5, 마크업 0/8, 혼합 2/6).
      0461 은 **이번에 처음 쓰는 문서 6종**으로 그 형태를 확증한다. 0460 수치는 근거로 인용하지 않는다.
조건: 로컬 openssl s_server -WWW, TLS1.2, 앵커=data/tls/cert.pem, 한 세션 누적 투입.
      각 문서 앞 2줄은 HTTP 헤더이며 기권으로 계산된다(모든 lines 에 포함).

P1 어휘 문서(v2_vocab: 어휘 내 5문장): ok >= 5 AND ok/lines >= 0.6.
   반증: ok < 5 또는 비율 미달.
P2 산문 문서(v2_prose: 어휘 밖 3문장): ok == 0.
   반증: ok >= 1 (설명 불가한 수용).
P3 마크업 문서(v2_html: 같은 문장을 태그로 감쌈): ok == 0.
   반증: ok >= 1 (태그가 있어도 수용됨 = 토크나이저가 태그를 처리).
P4 혼합 문서(v2_mixed: 어휘 3 + 산문 3): ok == 3 정확히.
   반증: ok != 3.
P5 한 줄 문서(v2_oneline: 4문장을 ';' 로 이어 한 줄): ok == 0.
   반증: ok >= 1.
P6 부정·guard 문서(v2_neg: 금지 1 + guard 1 + 사실 2): 투입 후 prohibitions == 3 AND guards == 1.
   반증: 수치 불일치.
P7 회귀: 0460 의 TLS 두 팔 + HTTPS + 수용 재현 게이트와 오프라인 31 게이트 불변.
임계값 사후 조정 금지. 문서 추가 금지.
PREREG-0461-REGISTERED
T
```


## 00-prereg-0462

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0462 — HTML 태그 제거로 마크업 내부 문장 회수.
set -euo pipefail
cat <<'T'
PREREG 0462-HTML-STRIP AT=dlm_v0.0462
배경: 0461 P3 에서 v2_html(태그로 감싼 3문장)의 수용은 0이었다. 같은 문장이 태그 없이는 수용된다.
      태그 제거기가 그 3문장을 회수하는지, 회수된 문장이 태그 없는 경우와 **같은 원자**를 만드는지 측정한다.
방식: Maru 안에서 문자열을 훑어 '<' ~ '>' 구간을 버린다(외부 도구 없음). 적용 여부는 op 로 고른다.

P1 회수: v2_html 에 strip 적용 -> ok == 3.
   반증: ok != 3 (2 이하면 일부만 회수, 4 이상이면 태그 잔여물이 문장으로 오인됨).
P2 동일성: strip 으로 회수된 3문장이 만든 사실이, 같은 3문장을 직접 투입했을 때와 같다.
   지지: (dlm 'holds "can" "carol" "read" "budget") = true AND
         (dlm 'holds "can" "bob" "read" "archive") = true AND
         (dlm 'holds "can" "alice" "read" "summary") = true.
   반증: 하나라도 () 이면 태그 제거가 문장을 변형한 것.
P3 대조: 같은 문서에 strip 을 적용하지 않으면 ok == 0 (0461 P3 재현).
P4 무해성: 태그가 없는 v2_vocab 에 strip 을 적용해도 ok == 5 (변화 없음).
   반증: ok < 5 (제거기가 정상 텍스트를 훼손).
P5 회귀: 0461 의 5개 TLS/수용 게이트 + 오프라인 31 게이트 불변.
임계값 사후 조정 금지.
PREREG-0462-REGISTERED
T
```


## 00-prereg-0463

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0463 — 태그 제거 경로와 직접 투입 경로의 원자 집합 동일성.
set -euo pipefail
cat <<'T'
PREREG 0463-ATOM-IDENTITY AT=dlm_v0.0463
배경: 0462 는 회수된 문장이 만든 **사실 3건**을 질의로 확인했다. 그건 필요조건이지 충분조건이 아니다.
      두 경로가 만드는 폐포 원자 집합 자체를 비교한다.
방식: (A) v2_html 을 태그 제거로 투입한 세션의 (pv-closed), (B) 같은 3문장을 (dlm 'read ...) 로
      직접 투입한 세션의 (pv-closed) 를 각각 별도 프로세스에서 방출하고, 게이트가 집합으로 비교한다.

P1 동일성: 정규화(원자 문자열 정렬) 후 두 집합이 같다.
   지지: sort(A) == sort(B). 반증: 어느 한 원소라도 다르거나 개수가 다름.
P2 크기: 두 집합 모두 원자 3개.
   반증: != 3.
P3 대조: 태그 제거 없이 투입하면 원자 0개.
P4 부수: 두 경로의 문장 순서를 뒤집어도 집합이 같다(순서 무관).
   지지: C 경로(역순 직접 투입) == A.
P5 회귀: 0462 의 6개 TLS/수용/확증/회수 게이트 + 오프라인 31 게이트 불변.
임계값 사후 조정 금지.
PREREG-0463-REGISTERED
T
```


## 00-prereg-0464

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0464 — 같은 문서 재조회의 멱등성(의미 vs 구조).
set -euo pipefail
cat <<'T'
PREREG 0464-IDEMPOTENCE AT=dlm_v0.0464
배경: 크롤링에서 같은 문서를 두 번 가져오는 일은 정상이다. 폐포가 의미적으로 불변이어야 한다.
      atoms-of 는 중복을 합치지 않으므로(agent.l:23), 구조적으로는 늘어날 것으로 예상한다.
방식: 같은 세션에서 v2_html(태그 제거)을 두 번 조회하고, 매회
      RAW = (pv-closed) 길이, UNIQ = 중복 제거 후 원자 집합, SENTS = pv-sentences 길이 를 기록한다.

P1 의미 불변: UNIQ(1회) == UNIQ(2회) (원자 3개, 집합 동일).
   반증: 집합이 다르거나 개수가 다름.
P2 구조 팽창: RAW(2회) > RAW(1회) 이고, 증가분은 수용 원자 수와 같다(3 -> 6 예상).
   지지: RAW2 == RAW1 + 3. 반증: RAW2 == RAW1 (중복이 합쳐짐) 또는 다른 증가폭.
P3 로그 증가: SENTS(2회) - SENTS(1회) == 두 번째 조회의 수용 줄 수(3).
   반증: 불일치.
P4 간섭 없음: 이어서 v2_neg 를 조회하면 UNIQ 에 그 문서의 원자 2개가 추가된다.
   지지: UNIQ3 == UNIQ2 + 2. 반증: 불일치.
P5 회귀: 0463 의 7개 TLS/수용 게이트 + 오프라인 31 게이트 불변.
임계값 사후 조정 금지. P2/P3 는 "예상"이며 실패해도 그 사실을 그대로 보고한다.
PREREG-0464-REGISTERED
T
```


## 00-prereg-0465

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0465 — 폐포 원자 중복 제거. 재조회 시 RAW 도 불변이어야 한다.
set -euo pipefail
cat <<'T'
PREREG 0465-ATOM-DEDUP AT=dlm_v0.0465
배경: 0464 에서 재조회가 의미(UNIQ)는 불변이나 구조(RAW)는 3->6 으로 팽창함을 측정했다.
      원인은 atoms-of 가 사실을 원자로 매핑하며 중복을 합치지 않는 것(agent.l:23).
변경: atoms-of 가 이미 acc 에 있는 원자를 건너뛴다(집합 의미). l-member?(logic.l) 사용 — 전방참조 회피.
      폐포 표현이 바뀌므로 **기존 전 게이트 불변 통과**가 이 버전의 핵심 주장이다.

P1 RAW 불변: 같은 문서 2회 조회 후 (pv-closed) 길이 변화 0 (3 -> 3).
   반증: 6 (중복 제거가 적용되지 않음).
P2 UNIQ 불변: 중복 제거 집합 3 유지(변화 없음).
P3 로그 정책 불변: pv-sentences 는 여전히 수용 수만큼 증가(3 -> 6). 이 버전은 폐포만 다룬다.
   지지: SENTS 3 -> 6. 반증: 다른 값(로그 정책이 의도치 않게 바뀜).
P4 기존 의미 보존: 0463 의 원자 집합 동일성(A==B==C, D=0), 0461 확증 6예측,
   0462 회수 4예측, 0455-0460 게이트가 전부 불변.
   반증: 어느 하나라도 판정이 바뀌면 폐포 표현 변경이 관측 의미를 바꾼 것 — 그 경우 접근 철회.
P5 오프라인 31 게이트 불변.
임계값 사후 조정 금지.
PREREG-0465-REGISTERED
T
```


## 00-prereg-0466

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0466 — 카운터를 '서로 다른 원자' 로 재정의한 뒤 중복 제거를 적용.
set -euo pipefail
cat <<'T'
PREREG 0466-DEDUP-CORRECTED AT=dlm_v0.0466
배경: 0465 에서 atoms-of 중복 제거를 시도했으나 게이트 카운터가 바뀌어 P4 로 철회했다.
      0465 기록대로, 0460/0461 의 atoms 열은 **다중집합 개수**였다. 0466 은 그 정의를 먼저 고치고
      (게이트 기대값을 카디널리티로 재등록) 그 다음 중복 제거를 적용한다.

변경 A(표현): atoms-of 가 중복 원자를 건너뛴다 -> (pv-closed) 길이 == 서로 다른 원자 수.
변경 B(게이트): 0460/0461/0464 블록의 atoms 기대값을 카디널리티로 교체한다.

사전 계산된 기대값(중복 제거 후):
  0460 코퍼스: A-VOCAB 4, A-PROSE 4, A-HTML 4, A-MIXED 4
     (mixed 의 alice/bob 은 vocab 과 중복 -> 이전 6 은 다중집합)
  0461 코퍼스: B-VOCAB 5, B-PROSE 5, B-HTML 5, B-MIXED 5, B-ONELINE 5, B-NEG 7
     (mixed 3문장과 oneline 은 vocab 과 중복, neg 의 신규 사실 2개만 증가: 8->5, 10->7)
  0464 멱등: RAW 3 -> 3 (재조회 불변), UNIQ 3, SENTS 3 -> 6

P1 카운터 정합: 위 13개 값이 전부 일치.
   반증: 하나라도 불일치(사전 계산 오류 또는 제거기 결함).
P2 집합 의미 보존: 0463 A==B==C(3), D==0 이 그대로.
P3 ok/other 불변: 모든 문서의 ok/other 값이 0461/0460 과 동일(수용 판정은 안 바뀐다).
   반증: ok 또는 other 변화 -> 원자 표현이 수용 판정에 영향.
P4 오프라인 31 게이트 불변.
임계값 사후 조정 금지.
PREREG-0466-REGISTERED
T
cat <<'T2'

=== 사전등록 결함 기록 (측정 후 추가) ===
D1: 위 "13개 값" 열거에서 0462 블록의 S-VOCAB-STRIP atoms 를 빠뜨렸다.
    중복 제거 후 그 값은 8 -> 5 (3 + bob blocked + 규칙이 도출한 bob report).
    ok/other 는 불변(P3 유지). 게이트 값을 5 로 고쳤고, 이는 사전 열거 누락의 정정이다.
T2
```


## 00-prereg-0467

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0467 — 발화 로그의 재조회 중복 제거(텍스트 기준).
set -euo pipefail
cat <<'T'
PREREG 0467-LOG-DEDUP AT=dlm_v0.0467
배경: 0466 에서 폐포는 재조회에 불변이 됐지만 pv-sentences 는 수용 수만큼 계속 증가한다(3->6).
      이제 재조회 팽창의 유일한 잔여 원인이다.
변경: ingest 가 **같은 토큰열의 문장을 이미 기록했으면 기록하지 않는다**. 폐포·금지·guard 는
      종전대로 적용되므로(수용 판정 불변) 상태는 동일하고 로그만 중복을 피한다.

P1 로그 불변: 같은 문서 2회 조회 -> pv-sentences 길이 변화 0 (3 -> 3).
   반증: 6.
P2 폐포 불변: RAW 3 -> 3, UNIQ 3 (0466 거동 유지).
P3 다른 문서는 추가: 이어서 v2_neg(수용 4줄) -> sentences 3 -> 7, UNIQ 5.
   반증: 불일치(중복 제거가 과도하게 동작).
P4 영속화 멱등: :save 후 :load 를 두 번 해도 sentences 가 동일(중복 재생 없음).
   지지: L1 == L2 == 7.
P5 재생 의미 보존: load 후 (dlm 'holds "can" "carol" "read" "budget") = true,
   prohibitions 3, guards 1 (읽어들인 문서의 의미가 그대로).
P6 기존 게이트 불변: G-SENT(3문장 재생), G-RETRACT-TURN, G-NEG-PERSIST, 0463 집합 동일성,
   0466 카운터, 오프라인 31 게이트 전부.
   반증: 하나라도 판정 변화 -> 접근 철회(0465 와 같은 규율).
임계값 사후 조정 금지.
PREREG-0467-REGISTERED
T
```


## 00-prereg-0468

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0468 — [C] 커널 판정을 라벨로 쓰는 표면 특징 수용 예측기.
set -euo pipefail
cat <<'T'
PREREG 0468-ACCEPT-MODEL AT=dlm_v0.0468
축 [C]. 배경: 0460-0467 에서 수용 여부는 문장 형식으로 갈렸다(어휘 100%, 산문/마크업 0%).
      질문: **표면 특징만으로** 수용 여부를 예측할 수 있는가? 예측된다면 연역 탐색에 신경 구조를
      붙일 근거가 약해지고(비용 대비 이득 없음), 안 된다면 신경 구조의 여지가 남는다.
라벨 출처: 커널(Maru). 사람 라벨 없음. 모든 라벨은 (dlm 'read ...) 의 반환값에서 나온다.
코퍼스: 합성 12문서 x 약 10줄(어휘/태그/산문/세미콜론/혼합/대문자/구두점 변형), 결정적 생성.
분할: **문서 단위** 홀드아웃(줄 단위 무작위 분할 금지 — 같은 문서 누출 방지).
특징 8개: 토큰수, 어휘 포함 비율, '<' 포함, '>' 포함, ';' 포함, 첫 토큰 대문자, 쉼표 포함, 마침표 종료.

P1 홀드아웃 정확도 >= 0.85.
P2 다수클래스 기준선 대비 +0.15 이상.
P3 태그 특징 제거(ablation) 시 정확도 0.10 이상 하락 — 마크업 정보가 실제로 기여함을 확인.
P4 오프라인/TLS 게이트 불변.
반증: P1 또는 P2 미달이면 "표면 특징으로 충분" 주장 기각. P3 미달이면 태그 특징 기여 주장 기각.
임계값 사후 조정 금지.
PREREG-0468-REGISTERED
T
```


## 00-prereg-0469

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0469 — [C]→[A] 전제: 증명 탐색이 규칙 순서에 민감한가(=순위기가 개입할 여지가 있는가).
set -euo pipefail
cat <<'T'
PREREG 0469-SEARCH-HEADROOM AT=dlm_v0.0469
배경: 0468 은 수용 예측([C])이 표면 특징으로 안 됨을 보였다. 이제 [C] 의 본래 질문 —
      "학습된 순위기가 연역 **탐색 비용**을 줄이는가" — 의 전제를 측정한다.
      전제: 같은 문제라도 규칙 순서에 따라 탐색 비용(*p-prove-probes*)이 달라져야 한다.
      순서에 무관하면 순위기가 개입할 여지가 0 이므로 실험을 중단해야 한다.
설계: 사실 사슬 parent(0..8). 규칙 6개(정답 경로 2개 + 적용 불가 decoy 4개)를 4가지 순서로 배치.
      목표 6개(깊이 2..7). 각 (목표, 순서)에서 p-prove 후 *p-prove-probes* 를 기록.
순서: O0 주어진 순서, O1 역순, O2 셔플 A(고정 시드), O3 셔플 B(고정 시드).

P1 순서 민감: 목표의 30% 이상에서 max/min probes >= 1.5.
   반증: 30% 미만 (순위기 여지 없음 -> [C] 탐색 실험 중단).
P2 절감 여지: 목표의 30% 이상에서 (max-min)/max >= 0.25.
P3 깊이 상관: 깊은 목표일수록 probes 가 크다(스피어만 > 0.5) — 계측이 의미 있는 양을 재는지 확인.
   반증: 상관 없음 -> 지표가 탐색 비용을 반영하지 않음.
P4 회귀: 0468 의 모든 게이트 불변.
임계값 사후 조정 금지.
PREREG-0469-REGISTERED
T
cat <<'T2'

=== 사전등록 결함 기록 (측정 후 추가) ===
D1: P3 "깊은 목표일수록 probes 가 크다(스피어만 > 0.5)" 를 **순서를 통합해** 검정하도록 썼는데,
    순서별 상관은 O0 +1.00, O1 -1.00, O2 +1.00, O3 -1.00 이다(decoy 를 앞에 두면 깊을수록
    오히려 싸진다). 통합 상관 +0.08 로 기각됐으나, 이는 지표가 무의미해서가 아니라
    **순서 효과가 깊이 효과를 압도**해서다. P3 는 순서별로 보고되어야 했다.
T2
```


## 00-prereg-0470

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0470 — Maru 개량 1단계: compact 표면(reader [...]) + Arc 결합자, self-host 보존.
set -euo pipefail
cat <<'T'
PREREG 0470-ARC-READER AT=dlm_v0.0470
배경: 0469 까지 DLM 은 compact 표면 없이 코어 s-expression 만 사용했다. 토큰 비용 관점에서
      표면을 줄이는 것이 목표다. 설계 원칙: **reader 설탕은 즉시 코어 s-expression 으로 전개**되어
      이후 단계(expander/평가기/증명기)가 새 AST 노드를 보지 않는다.

P1 reader [...] 의미: [f a b] 는 (lambda (params) (f a b)) 로 전개된다(_ 는 첫 인자, _1.._3 다인자).
   지지: ([+ _ 1] 2)=3, ([+ _1 _2] 3 4)=7, (map [* _ 10] '(1 2 3))=(10 20 30).
   반증: 하나라도 불일치.
P2 self-host 보존: runtime/seed/maru-seed -> image0 -> image1 이 .ll 동일(고정점 1세대).
   지지: tools/selfhost_fixedpoint.sh PASS. 반증: 세대 내 미수렴.
P3 회귀: 오프라인 전체(agent 31+1=32 게이트)와 TLS 9블록 PASS, G6-M1 REJECT 등 기존 판정 불변.
P4 사용 실증: arc.l 결합자 7종이 실제로 호출되어 G-ARC 가 통과(미사용 확장 재발 방지).
   지지: G-ARC PASS. 반증: 게이트 미통과 또는 호출 0.
한계·철회 기록: 기존 11개 (lambda (x) ...) 를 [...] 로 텍스트 치환하는 시도는 **중첩 람다에서
      불건전**했다(내부 람다 인자까지 _ 로 오염). 저장량도 123자(0.23%)로 작았다. 철회했고,
      재작성은 AST 수준 변환기로 별도 수행해야 한다. 토큰 이득은 손으로 쓴 코어가 아니라
      **모델이 생성하는 코드(규칙/후보)** 에서 측정해야 한다.
임계값 사후 조정 금지.
PREREG-0470-REGISTERED
T
```


## 00-prereg-0471

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0471 — Arc 표면 완성(fn/def/mac/with/aif/awhen/mappend). self-host·기존 게이트 불변.
set -euo pipefail
cat <<'T'
PREREG 0471-ARC-SURFACE AT=dlm_v0.0471
배경: 0470 은 reader [...] 와 리스트 결합자만 넣었다. 0471 은 Arc 의 나머지 표면을 define-form 으로
      추가하고, 전부 **실제 호출로 게이트에 묶는다**(pattern.l 미사용 전례 방지).
방식: src/maru/source/arc.l 에 define-form 6종 + arc-append/arc-mappend 추가. 런타임 load 시점 전개
      (define-form 이 채널 파일에서 동작함을 먼저 확인했다).

P1 fn:   ((fn (x) (+ x 1)) 41) = 42. 다중 body 는 begin.
P2 def:  (def (f x) body) 가 define-function 으로 전개, (f 7) = 49.
P3 mac:  (mac name (args) body) 가 define-form 으로 전개되고 그 매크로가 동작.
P4 with: (with ((a 2)(b 3)) (+ a b)) = 5 — let 으로 전개.
P5 aif/awhen: it 결속. (aif (+ 1 2) (* it 10) 0)=30, (awhen (car (list 5 6)) (+ it 1))=6.
P6 mappend: (arc-mappend (fn (x) (list x x)) (1 2)) = (1 1 2 2).
P7 self-host 고정점: image0 -> image1 .ll 동일.
P8 회귀: 오프라인 전체(agent 32) + TLS 9블록 PASS.
반증: 어느 하나라도 불일치 또는 게이트 미통과.
임계값 사후 조정 금지.
PREREG-0471-REGISTERED
T
```


## 00-prereg-0472

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0472 — Shen식 패턴의 컴파일화: 해석기와 동치 + 해석 단계 제거.
set -euo pipefail
cat <<'T'
PREREG 0472-PATTERN-COMPILE AT=dlm_v0.0472
배경: pattern.l 은 런타임 해석기(pat-match1)다. 0472 는 패턴을 **테스트 트리로 전개**하는 생성기를
      추가하고, 해석기와 결과가 같은지 전수 대조한다. 0470 의 교훈(텍스트 치환 금지)에 따라
      변환은 패턴 구조를 재귀로 훑어 s-expression 을 만든다.
지원 부분집합: `_`, 변수(대문자), 리터럴, `(quote e)`, 정확 길이 리스트 패턴, 점 꼬리.
프로토콜: (ok bindings) / (no-match) / (invalid reason) — pattern.l 과 동일.

P1 동치성: 15개 (패턴, 값) 케이스에서 해석기와 전개 결과가 같다(바인딩은 집합 비교).
   지지: PATC-ALL true (15/15). 반증: 하나라도 다름.
P2 해석 단계 제거: 같은 케이스에서 *pat-steps* 가 해석기 9, 전개 0.
   지지: PATC-ISTEPS 9 AND PATC-CSTEPS 0. 반증: 전개가 steps 를 증가시키면 해석이 남은 것.
P3 표본 3건: (ok ((X . 3))), (no-match) [X 두 번], (ok ((Y . 8) (X . 9))) [중첩].
P4 self-host 고정점 + 오프라인(agent 33) + TLS 9블록 불변.
반증: 어느 하나라도 불일치.
임계값 사후 조정 금지.
PREREG-0472-REGISTERED
T
```


## 00-prereg-0473

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0473 — logic.l 의 AST 수준 compact 재작성(서식 보존)과 의미 불변.
set -euo pipefail
cat <<'T'
PREREG 0473-AST-COMPACT AT=dlm_v0.0473
배경: 0470 은 텍스트 치환으로 중첩 람다를 오염시켜 철회했다. 0473 은 **span 치환기**로
      (lambda (x) BODY) -> [BODY[x:=_]] 만 바꾸고 나머지 바이트는 보존한다.
      내부 바인더(lambda/let/let*/define-function/define-form/fn/with)가 BODY 에 있으면 건너뛴다.

규율 공개: 크기 감소(-0.68%)는 **사전등록 전에 측정**됐다. 따라서 크기는 판정 기준이 아니고,
      아래 P1-P3 만 채택 기준이다. (0460 과 같은 정직성 규칙)

P1 의미 불변: 기존 오프라인(agent 33) + TLS 9블록 전부 PASS, 판정 변화 0.
   반증: 어느 게이트든 판정이 바뀜.
P2 self-host 고정점: image0 -> image1 .ll 동일.
P3 변경 국소성: 0472 대비 diff 의 모든 변경 구간이 `(lambda (x) BODY` -> `[BODY'` 형태이고,
   공백·들여쓰기 변경이 0 이다.
   지지: check_span_diff.py 가 위반 0 을 보고. 반증: 위반 >= 1.
P4 보고: 문자 -44 (14413->14369, -0.31%), 전개 4건, 건너뜀 0.
   대상 변경 경위: logic.l 은 run.sh 오라클이 구 바이너리(maru-compiler)로 로드하므로 [...] 를 읽지 못한다.
   따라서 오라클이 로드하지 않는 neg.l/proof.l 로 대상을 옮겼다(철회·재설계 기록).
반증 시: 변환 철회(0465 규율).
임계값 사후 조정 금지(단, 크기는 위 공개대로 사전 측정값).
PREREG-0473-REGISTERED
T
```


## 00-prereg-0474

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0474 — Shen defprolog 스타일 절 표면 + DLM 계약(예산/증명서/계층화).
set -euo pipefail
cat <<'T'
PREREG 0474-DEDUCE AT=dlm_v0.0474
배경: 0470-0473 은 표면과 패턴을 다뤘다. 0474 는 **논리 계층**이다. 새 추론기를 만들지 않고
      기존 커널(logic.l/proof.l/neg.l)에 Shen defprolog 식 절 표면과 DLM 계약을 씌운다.
계약(결과 3치 + 위반): (ok proof) / (no-match) / (exhausted) / (invalid why).

P1 절 표면: (clause HEAD <- B1 B2) 가 (l-rule HEAD (list B1 B2)) 로 전개된다.
   지지: DD-RULES 2 (2개 절이 규칙으로 생성). 반증: 개수/형태 불일치.
P2 증명: parent 사슬 0..3 에서 ancestor(0,3) 이 증명된다.
   지지: DD-OK ok AND DD-PROOF-DEPTH 4 (증명항 깊이). 반증: no-match 또는 깊이 불일치.
P3 실패 구분: 도출 불가 ancestor(0,9) 는 (no-match).
P4 예산 구분: 같은 목표·순환 규칙에서 budget 0 은 (exhausted) — 실패와 다르다.
   지지: DD-EXH (exhausted). 반증: no-match (예산 소진을 실패로 뭉갬).
P5 증명서: deduce-proved 가 p-proof-check 로 재검해 (ok certified).
P6 계층화: 부정 술어가 규칙 머리에 있으면 (invalid unstratified).
   지지: DD-UNSTRAT. 반증: 통과.
P7 self-host 고정점 + 오프라인(agent 35) + TLS 9블록 불변.
임계값 사후 조정 금지.
PREREG-0474-REGISTERED
T
```


## 00-prereg-0475

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0475 — 생성 코드에서의 토큰 절감 측정(표준형 vs compact형).
set -euo pipefail
cat <<'T'
PREREG 0475-TOKEN-SAVING AT=dlm_v0.0475
배경: 0473 의 파일 재작성은 -0.31% 였다(코드가 표면을 적게 씀). 사용자의 목적은 **모델이 생성하는
      코드의 토큰 비용**이다. 같은 의미를 두 표기로 생성해 비교한다.
코퍼스: 24개 스니펫(람다, let, 규칙 후보, 절, 리스트 처리), 각각 표준형/compact형 쌍.
지표: (a) 문자 수, (b) 토큰 프록시 — 괄호·문자열·심볼 단위 분해(실제 BPE 아님, 프록시임을 명시).
      (c) 의미 동등성: 두 표기를 실제 Maru 로 평가해 값이 같은지.

P1 문자 절감: compact 합계가 표준 대비 >= 20% 감소.
P2 토큰 프록시 절감: >= 15% 감소.
P3 의미 동등성: 24쌍 전부에서 두 표기의 평가값이 동일.
   반증: 하나라도 다르면 compact 표기가 의미를 바꾼 것 → 채택 불가.
P4 self-host 고정점 + 오프라인(agent 36) + TLS 9블록 불변.
보고: 절감이 표면 사용 밀도에 비례함을 수치로 제시(쌍별 절감률 분포).
임계값 사후 조정 금지.
PREREG-0475-REGISTERED
T
```


## 00-prereg-0476

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0476 — English REPL 에 :ask 를 추가해 모델 응답을 커널에 투입, 데모 GIF 재현.
set -euo pipefail
cat <<'T'
PREREG 0476-ASK AT=dlm_v0.0476
배경: 0453-0454 의 English REPL 은 사람 문장만 받았다. 0476 은 :ask 로 모델을 대화 참여자로 넣는다.
경로: 사용자 문장 -> (dlm 'read) 와 동일한 파서/커널. :ask 프롬프트 -> llm-ask(프록시) -> 응답 텍스트
      -> str-lines -> ingest-lines. 모델 응답도 같은 판정을 받는다(특별 취급 없음).

P1 모의 경로: LLM_MOCK=1 에서 :ask 응답이 투입되고, 어휘 밖 응답은 기권한다.
   지지: ASK-1 (read 1 ok 0 other 1 atoms 0), ASK-N 0(로그 불변). 반증: 수용되거나 투입 안 됨.
P2 실 모델 데모: deepseek-v4.1-flash-1017 과 영문 대화 세션이 성립한다.
   지지: docs/demo/llm_session_pretty.txt 에 (a) 자유 문장 응답이 abstained, (b) 제약 프롬프트 응답이
        ingested, (c) 금지 문장 => prohibitions 3, (d) 충돌 문장 => REJECTED 가 모두 나타난다.
   반증: 어느 하나라도 없거나 응답이 비어 있음.
P3 자산: docs/demo/dlm_llm_repl.gif 가 생성되고 README.md 가 이를 참조한다.
   지지: 파일 존재(>50KB) AND README 에 이미지 링크.
P4 회귀: 오프라인(agent 36) + TLS 9블록 + self-host 고정점 불변.
한계: GIF 는 실 모델 호출 결과를 녹화한 것이며 모델 출력은 비결정적이다. 재현은 프록시 기동과
      네트워크를 요구하므로 게이트는 모의 LLM 으로만 자동 검증한다(실 세션은 산출물로 보존).
임계값 사후 조정 금지.
PREREG-0476-REGISTERED
T
```

## 병합: 0479–0501 (0502 정리)
0477 이 0445–0476 을 본문에 통합한 뒤 다시 쌓인 개별 00-prereg-0xxx.sh 를 같은 형식으로 합쳤다.
스크립트 파일은 `.gitignore` 로 제외하고 로컬에만 둔다.

## 00-prereg-0479

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0479-STACK-IN-CORE AT=dlm_v0.0479
H1 compactness: 람다 밀집 코어 영역(agent.l)을 span 치환으로 전개하면 >= 5% 감소 + 의미 불변.
   측정 결과: 28985 -> 28952 (-33 chars, -0.11%), 전개 3건.
   => H1 **REJECTED** (기준 5% 미달). 0465 규율에 따라 변환 철회(agent.l 원복).
   해석: agent.l 29KB 의 대부분은 태그드 튜플 배관(car (cdr …) 22회)이고 람다는 3개뿐이다.
        compact 표면은 '람다를 쓰는 코드'에서만 값을 하며, 이 코어의 형태와 맞지 않는다.
        (0475 에서 생성 코드는 -35.6% 였다 — 표면의 값은 생성 쪽에 있다.)
H2 symbolic on symbolic: certify 를 deduce.l 계약 위로 승격.
   지지: EX-1 accept AND EX-2 (reject exhausted) AND EX-3 accept, 그리고 기존 G-ADMIT 불변.
   관측: 대화 경로에서 관측 가능한 거부 사유 2종 -> 3종 (vacuous/counterexample/no-certificate + exhausted).
P3 회귀: 오프라인(agent 38) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지.
PREREG-0479-REGISTERED
T
```

## 00-prereg-0480

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0480 — 코어 태그 검증을 패턴층으로 올린다: 3-arm 대조.
set -euo pipefail
cat <<'T'
PREREG 0480-MATCH-IN-CORE AT=dlm_v0.0480
배경(0479 리뷰 관측): (1) match-case 는 patc.l 과 연결되지 않고 런타임 해석기(pat-match)를 매 호출 부른다.
 (2) patc.l 은 구조 단계마다 (list 'ok b) 와 assq/cons alist 할당을 방출한다.
 (3) 로직 검증의 본체는 구조 분해 + 필드 술어 결합이다. (4) 현재 인터페이스로는 길이 이득이 상쇄된다.

3-arm 대조(대상: logic.l 의 l-var?, l-atom?, l-rule?, l-fact?):
  A 기준선: 현행 l-shape?/l-nth 수동 분해
  B pattern.l: match-case (런타임 해석기, *pat-steps* 누적)
  C patc.l-fast: define-form 이 구조 테스트 + 선형 변수 **직접 let 바인딩**을 방출
     (ok 리스트·alist 없음, 반복 변수만 equal 검사)

지표(모두 사전 고정):
  M1 동치: 세 팔이 같은 워크로드에서 같은 체크섬을 낸다 AND 오프라인(agent 37)+TLS 9블록 PASS.
  M2 문자: C 의 4개 함수 문자 수가 A 대비 >= 20% 감소(대상 영역 기준).
  M3 시간: C 의 실행 시간이 A 대비 +5% 를 넘지 않는다(외부 wall clock, 같은 워크로드 20만 회).
     B 는 시간 상한을 두지 않고 관측만 보고한다(해석기 비용 측정이 목적).
  M4 부수 관측: B 의 *pat-steps* 누적 호출 수를 별도 누적 카운터로 측정(pat-match 가 매 호출 0으로 리셋하므로
     기존 지표는 누적 비용을 못 잰다). C 는 *pat-steps* 를 증가시키지 않아야 한다(구조=코드).

채택 기준: M1 필수, M2 AND M3 동시 충족 시 C 채택. 미달 시 원복하고 수치를 기록(0465 규율).
임계값 사후 조정 금지.
PREREG-0480-REGISTERED
T
```

## 00-prereg-0481

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0481 — patc.l 정리 + 4함수 전체 적용. 기준 변경을 **공개**하고 채택 판단.
set -euo pipefail
cat <<'T'
PREREG 0481-MATCH-ADOPT AT=dlm_v0.0481
배경: 0480 은 M2(문자 -20%)에서 기각했다. 0481 은 (a) patc.l 의 중복 r2 바인딩과 quote 인자 검사 누락을 고치고
      (b) l-var?/l-atom?/l-rule?/l-fact? **4개 전부**에 match 를 적용해 다시 측정한다.

### 기준 변경 공개 (사후 변경임을 명시)
0480 의 채택 기준은 문자 감소(-20%)였다. 0481 은 채택 기준을 **시간**으로 바꾼다.
근거: 0480 이 "문자"가 이 워크로드의 비용을 대표하지 못함을 보였다 — l-atom? 본체는 필드 술어가 지배하고
 구조 분해는 일부이며, 문자 수는 핫 경로 비용과 무관하다. 이 변경은 0480/0481 측정을 **본 뒤** 결정됐다.
 따라서 아래 M2' 는 확증이 아니라 **공개된 결정 규칙**으로 취급한다.

M1 동치: 세 팔 체크섬 동일(111120000) AND 오프라인(agent 37)+TLS 9블록+self-host 고정점 PASS.
M2' 시간: C 가 A 대비 >= 10% 빠르다(같은 워크로드 20만 회, REPS=1 최소값).
M3' 문자: C 가 A 대비 나쁘지 않다(<= 0%).
M4 보고: B 의 누적 해석 스텝, 채택 후 재측정값.
채택: M1 AND M2' AND M3' 충족 시 logic.l 에 적용. 미달 시 arm 파일로만 남긴다.
임계값 사후 조정 금지(위 변경 공개 외 추가 조정 없음).
PREREG-0481-REGISTERED
T
```

## 00-prereg-0482

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0482 — ① 이론 변환을 일급 메타프로그램으로: anti-unification(LGG) 도입.
set -euo pipefail
cat <<'T'
PREREG 0482-META-LGG AT=dlm_v0.0482
배경(MPL, Rule et al. 2024 관측): 객체 프로그램을 직접 탐색하는 대신 **프로그램을 변환하는 프로그램**을
 탐색하면 같은 예산에서 더 높은 사후확률(5K vs 5M 스텝), 메타프리미티브가 AST 를 직접 검사해 변수를 결정.
 DLM 은 이 층이 없다: admit-rule 은 전역 리스트를 직접 고치고, logic.l 에는 l-unify 만 있고 LGG 가 없다.
0482 범위(①만): src/dlm/meta.l — 순수 이론 -> 이론 변환기.
  meta-lg      : 두 원자의 최소 일반화(LGG). 공통 골격은 유지, 다른 위치만 논리변수.
  meta-memorize: 관측 사실 목록 -> 초기 이론(규칙 없음)
  meta-run     : 메타프로그램(S-expression) 을 이론에 결정적으로 축약

P1 LGG 정확성: (can alice read report) ⊓ (can bob read summary) = (can X read Y).
   지지: meta-lg 결과가 (atom can ((var x) read (var y))) 이고, 두 입력의 l-unify 로 검증된다.
   반증: 술어/불변 위치가 변수화되거나, 다른 위치가 보존되지 않음.
P2 결정성: 같은 메타프로그램을 두 번 돌리면 같은 이론(원자열)이 나온다.
P3 계약 유지: meta-run 으로 만든 규칙이 기존 증명서 경로(deduce-proved / p-proof-check)를 통과한다.
   지지: 생성 규칙으로 목표를 도출하면 (ok certified). 반증: no-match/uncertified.
P4 일반화 우위(핵심 반증): 학습 사실 2개에 없는 새 개체(예 third)에 대해
   - 암기 이론(meta-memorize 만)은 목표를 도출하지 못하고,
   - LGG 규칙 이론은 도출한다.
   지지: memorize=no-match AND lgg=ok. 반증: 둘 다 ok(누출) 또는 둘 다 no-match(LGG 무효).
P5 회귀: 오프라인(agent 38) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지. ②③④ 는 이 버전에서 구현하지 않는다(선행조건: ①의 축약기가 먼저 존재해야 한다).
PREREG-0482-REGISTERED
T
```

## 00-prereg-0483

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0483 — ③ 이중 복잡도(축약 이론 비용 + 메타프로그램 비용)와 제거 대조군.
set -euo pipefail
cat <<'T'
PREREG 0483-DUAL-COST AT=dlm_v0.0483
배경: 0482 는 LGG 를 규칙으로 만들어 미관측 개체를 덮는 데 성공했지만 zzz 도 덮는 과잉일반화를 관측했다.
      MPL 은 메타프로그램 복잡도 + 축약 프로그램 복잡도를 함께 쓴다(Eq. 12). DLM 에 그 두 항을 이식하고
      **각 항을 제거한 대조군**으로 필요성을 반증한다.

구현: meta-cost = 사실 수 + 규칙 수 + 규칙 몸체 리터럴 수 + 메타프로그램 길이
      meta-coverage(th, goals) = 도출되는 목표 수
      meta-score = coverage - lambda * cost
      lambda = 0 (coverage-only), 1 (dual), 1000 (cost-only) 의 3-arm.

P1 cost-only(lambda=1000) 는 암기 이론을 고르고, 그래서 carol 도 zzz 도 도출하지 못한다.
   지지: 선택=mem AND carol=no-match AND zzz=no-match.
P2 coverage-only(lambda=0) 는 일반화 이론을 고르고, carol 과 zzz 를 **둘 다** 덮는다(과잉일반화).
   지지: 선택=gen AND carol=ok AND zzz=ok.
P3 dual(lambda=1) 도 일반화를 고르며, zzz 는 여전히 덮인다.
   → 핵심 반증: **이산 커널에서 이중 복잡도만으로는 과잉일반화가 억제되지 않는다**는 예측.
   지지: 선택=gen AND zzz=ok. 반증: zzz=no-match (그러면 ③이 억제한다는 뜻이므로 더 강한 결과).
P4 비용 단조성: 동일 이론에 규칙을 하나 더하면 meta-cost 가 증가한다.
P5 회귀: 오프라인(agent 39) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지. P3 는 부정적 결과를 예측한다(과대 주장 방지).
PREREG-0483-REGISTERED
T
cat <<'T2'

=== 측정 후 기록 (사전 예측과 다른 점) ===
D1: P3 예측은 "dual(lam=1) 이 일반화를 고르고 zzz 는 여전히 덮인다" 였으나, 실측은 **dual 이 암기를 골랐다**.
    cost mem=3 / gen=7, coverage mem=0 / gen=2 이므로 gen 우세 조건은 lam < dCov/dCost = 2/4 = 0.5.
    정수 lam 만 지원하므로 lam=0 -> gen, lam>=1 -> mem. P3 은 **기각**(예측 방향과 반대).
    해석: 고정 lam=1 에서는 비용 항이 coverage 이득을 압도해 일반화가 아예 선택되지 않는다.
    MPL 의 lam 은 우도에서 유도되며 데이터가 늘면 coverage 이득이 커져 균형이 이동한다. DLM 에는 그 우도가 없다.
D2: meta-select 가 비용 계산에 프로그램 대신 라벨 문자열을 넘기는 버그가 있었다(meta-len 문자열 = 0).
    수정 후 cost 가 3/7 로 정확해졌고 판정(lam 별 선택)은 동일했다.
T2
```

## 00-prereg-0484

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0484 — uneval 불변식: 상태 -> 텍스트 경로에 (eval∘un) == id 법칙을 넣는다.
set -euo pipefail
cat <<'T'
PREREG 0484-UNEVAL AT=dlm_v0.0484
배경(/research/uneval 리뷰): Maru 프린터는 심볼 머리 리스트를 `(atom can (...))` 로 출력하고,
 그대로 eval 하면 `atom` 을 함수로 호출해 실패한다(README 의 문제 2와 동일, 재현 확인).
 DLM 은 k-save 가 pv-* 11개 중 3개만 손으로 쓰고 나머지를 재생으로 재구성하므로, 파생 불가능한
 새 전역이 생기면 조용히 저장되지 않는다.

채택 범위(리뷰 결론): 불변식과 최소 생성기만. `#.` 리더와 순환/공유 보존은 **이식하지 않는다**
 (Maru 에 #. 문법이 없고, 도입하면 데이터 파일이 중첩 eval 로 실행된다; 상태는 acyclic).

구현: src/dlm/uneval.l — un(x): 
  쌍이면 (cons un(car) un(cdr)), 심볼·()이면 (quote x), 문자열·숫자는 자기평가.

P1 round-trip: 코퍼스 8종(fact/rule/atom/var/중첩/빈 리스트/심볼머리+빈 인자/치환)에서
   (equal (eval (un X)) X) = true.
   반증: 하나라도 false.
P2 생성기 형태: 원자·심볼에 대해 (car (un x)) = quote, 쌍에 대해 = cons.
   (음성 대조: 순진한 print 형태는 eval 시 실패 — 이는 문서에 기록하고, 게이트는 형태로 판정한다.)
P3 비파괴: 기존 k-save/k-load 경로를 바꾸지 않는다(G-SENT/G-PERSIST/G-CMD-PERSIST 불변).
   k-save 재작성은 이 버전에서 하지 않는다(게이트 위험).
P4 회귀: 오프라인(agent 41) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지.
PREREG-0484-REGISTERED
T
```

## 00-prereg-0485

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0485 — 증명 의존성 감사: 증명이 관측 사실에만 의존하는지 검사.
set -euo pipefail
cat <<'T'
PREREG 0485-PROOF-AUDIT AT=dlm_v0.0485
배경(/research/lean-mlir 리뷰): Lean-MLIR 은 모든 핵심 정리를 `#print axioms` 로 감싸 공리 의존을
 빌드 시점에 고정한다(no `sorry`). DLM 증명 트리에도 `(given id)` 잎이 있으므로 같은 감사가 가능하다.
 0483 은 "과잉일반화가 벌점 없이 통과한다"를 기록만 했다. 0485 는 그 억제를 **의존성 검사**로 만든다.

구현: src/dlm/audit.l — p-deps(증명) -> id 목록, audit?(증명, 관측 id 집합) -> true/false
      (증명 트리 모양: (given id) | (pr n subst children))

P1 의존성 추출: 0482 LGG 규칙으로 carol 을 증명하면 deps = (mt0) — 관측(f0,f1) 밖의 합성 사실.
   지지: P-DEPS (mt0) AND AUDIT false. 반증: deps 가 관측 부분집합이거나 추출 실패.
P2 대조군(암기 이론): f0 로 증명되는 목표는 deps=(f0) 이고 관측 집합의 부분집합이므로 AUDIT true.
   지지: AUDIT true. 반증: false.
P3 감사는 도출을 막지 않는다: 감사 실패는 별도 판정이며 deduce-query/증명서 경로는 그대로 동작.
   지지: 같은 목표에 대해 (ok certified) 이고 감사만 false. 반증: 증명 자체가 사라짐.
P4 회귀: 오프라인(agent 42) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지.
PREREG-0485-REGISTERED
T
```

## 00-prereg-0486

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0486 — 감사의 공허 통과 차단: 증명 인코딩 계약 + 음성 게이트.
set -euo pipefail
cat <<'T'
PREREG 0486-AUDIT-STRICT AT=dlm_v0.0486
배경: 0485 의 audit? 는 "의존성이 관측의 부분집합인가"만 본다. 증명 인코딩이 바뀌어 p-deps 가
 아무것도 못 찾으면 **의존성 0개 = 부분집합 = true** 로 공허하게 통과한다(0485 Boundaries 에 기록).
0486 은 인코딩 계약을 명시하고 세 번째 결과를 추가한다.

계약: 증명 노드는 (given id) | (pr n subst children). 그 외 노드는 계약 위반.
구현: p-shape? (전 노드 검사), p-deps-strict -> (ok deps) | (invalid why)

P1 정상 경로: 0482 일반화 증명은 형태 유효, deps=(mt0) (비어있지 않음).
   지지: SHAPE true AND DEPS (mt0). 반증: 형태 위반 또는 deps 빈 값.
P2 형태 위반 음성 대조: (pr 0 () ((mystery x))) 은 (invalid shape) 이고 감사 true 가 아니다.
   지지: AUX-BAD (invalid shape). 반증: ok/true 로 통과.
P3 빈 자식 증명: (pr 0 () ()) 은 의존성 0개이므로 (invalid no-deps) 로 표시된다.
   지지: AUX-EMPTY (invalid no-deps). 반증: (ok ()) 로 통과.
P4 기존 audit?(boolean) 동작 불변 — G-AUDIT 6단언 그대로 통과.
P5 회귀: 오프라인(agent 43) + TLS 9블록 + self-host 고정점 불변.
임계값 사후 조정 금지.
PREREG-0486-REGISTERED
T
cat <<'T2'

=== 측정 후 기록 (예측과 다른 점) ===
D1: P3 은 빈 자식 증명이 (invalid no-deps) 로 표시되리라 예측했으나, 실측은 (invalid shape) 였다.
    p-shape? 가 (pair? (l-nth p 3)) 를 요구하므로 children=() 는 형태 위반으로 먼저 잡힌다.
    결과적으로 no-deps 분기는 도달 불가능한 방어 분기다(형태 유효 + given 0개 조합이 없다).
    P3 의 의도("빈 증명이 공허하게 통과하지 않는다")는 충족되지만 라벨은 다르다.
T2
```

## 00-prereg-0487

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0487 — 명령 경계 검증: 비정상 입력은 rejected 로, 프로세스는 생존.
set -euo pipefail
cat <<'T'
PREREG 0487-BOUNDARY AT=dlm_v0.0487
배경(과거 실험 0104→0125 의 refused107/rejected107 프로토콜): 0103 은 `(dlm 'observe ... 'notalist)`
 에서 SIGSEGV 였고, 0104 가 항목별 list/type/arity 선검증으로 `rejected107` 을 반환하며 닫았다.
 0119 는 잘못된 패턴을 `(rejected107 pattern)` 으로, 0125 는 8변수 질의 abort 를 명시 거부로 바꿨다.
현재 04xx 라인은 그 검증 계층을 이식하지 않아 같은 부류가 재발했다(0486 실측):
 `(admit-rule 42)` SIGSEGV, `(meta-lg 1 2)` SIGSEGV, `(deduce-query () () 'x 100)` SIGSEGV,
 `(dlm 'holds)` rc 18, `(dlm 'observe 'notalist)` 는 조용히 지식 기저를 오염(pv-pairs ((notalist ()))).

구현: src/dlm/boundary.l — bd-check(op, r) -> () | (rejected CODE). dlm 디스패치 첫 분기에서 검사.
  코드: arity | type | observation | pattern | goal
  원칙: **정상 입력의 반환값은 불변**, 비정상 입력만 rejected 로 바뀐다.

P1 크래시 3건이 생존+태그: (admit-rule 42)=(rejected type), (meta-lg 1 2)=(rejected type),
   (deduce-query () () 'x 100)=(rejected goal). 프로세스 rc 0.
P2 조용한 오염 차단: (dlm 'observe 'notalist)=(rejected observation) AND pv-pairs 불변(=()).
   지지: 위 두 조건. 반증: 상태 변화 또는 ok 반환.
P3 arity: (dlm 'holds)= (rejected arity), (dlm 'ingest)=(rejected arity), (dlm)=(rejected arity).
P4 정상 불변: 기존 G-INGEST/G-SENT/G-ADMIT/G-NEG/G-DEDUCE/G-ARC/G-META/G-AUDIT 의 반환값 그대로.
P5 회귀: 오프라인(agent 44) + TLS 9블록 + self-host 고정점.
임계값 사후 조정 금지.
PREREG-0487-REGISTERED
T
cat <<'T2'

=== 측정 전 발견 (정상 경로 보호) ===
D1: 첫 구현은 observe/retract 인자를 bd-list? 로만 검사해 **정상 문자열 호출**
    (dlm 'observe "a" "b") 을 거부했다. G-CERT 가 `(reject vacuous)` 로 즉시 잡았다.
    수정: 엔티티 단위는 문자열 또는 리스트(bd-item?), 심볼은 거부.
T2
```

## 00-prereg-0488

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0488 — Arc 이름 그대로(무접두) 별칭 + 실제 토큰 절감 측정.
set -euo pipefail
cat <<'T'
PREREG 0488-SHORT-NAMES AT=dlm_v0.0488
배경: 0486 실측에서 Maru 코어 예약어 평균 7.9자 vs Arc 3.8자. 0471 은 람다 표면(fn/def/mac/with/aif/awhen)만
 Arc 길이로 맞췄고, 결합자는 `arc-` 접두어 때문에 오히려 더 길다(arc-keep 8자 vs keep 4자).
충돌 검사 결과 keep/rem/some/all/dedup/mappend 는 코어·DLM 어디에도 정의되어 있지 않다(is/for 는 이미 존재).

P1 별칭 동작: 6개 무접두 별칭이 기존 arc-* 와 같은 결과를 낸다(6단언).
   반증: 하나라도 다름.
P2 문자 절감(사용당): 각 호출에서 정확히 4자 감소('arc-' 제거). 대표 코퍼스 12호출에서 48자.
   지지: measured == 4 * uses. 반증: 불일치.
P3 총량 한계: 우리 트리 코어의 현재 arc-* 사용은 0건이므로 **인트리 절감은 0%**.
   지지: grep 결과 0 AND 별칭 도입 후에도 코어 호출 0. 반증: 코어에 사용이 있음.
   → 이 항목은 "미래 생성 코드에서만 의미"라는 주장을 수치로 못박기 위한 것이다.
P4 회귀: 오프라인(agent 45) + TLS 9블록 + self-host 고정점.
임계값 사후 조정 금지. P3 는 부정적 결과(인트리 효과 0)를 예측한다.
PREREG-0488-REGISTERED
T
```

## 00-prereg-0489

```sh
#!/usr/bin/env bash
# PREREG dlm 0.0489 — 중복 검증기 단일화 + 경계 크래시 경로 폐쇄 + 죽은 코드 제거.
set -euo pipefail
cat <<'T'
PREREG 0489-DEDUP AT=dlm_v0.0489
배경(0488 감사): 규칙 검증기 3종의 강도가 달랐다. bd-rule? 는 body 를 검사하지 않아
 `(rule (atom can (alice write report)) 5)` 를 통과시켰고, admit-rule 이 코어 덤프했다(rc 139).
 n-rule? 은 호출자 0인 죽은 코드다. bd-list? 는 improper 리스트를 허용해 l-list? 와 판정이 다르다.

수정:
 (a) boundary.l 의 bd-list?/bd-atom?/bd-rule? 를 **코어 검증기 위임**으로 바꾼다(단일 출처).
     boundary.l 은 logic.l 뒤에 로드되므로 위임이 성립한다.
 (b) admit-rule 의 진입 가드를 l-rule? 로 바꾼다.
 (c) neg.l 의 n-rule? 을 제거한다(호출자 0).

P1 크래시 폐쇄: (admit-rule (rule (atom can (...)) 5)) = (rejected type), 프로세스 rc 0.
   지지: BD 반환값 + 생존. 반증: 코어 덤프 또는 reject no-certificate.
P2 검증기 일치: bd-* 와 l-* 가 프로브 6종(정상 규칙/비정상 규칙/정상 리스트/improper 리스트/
   정상 원자/비정상 원자)에서 같은 판정을 낸다.
   지지: 6/6 동일. 반증: 하나라도 다름.
P3 죽은 코드 제거: n-rule? 참조 0 (정의 삭제 후 grep 0).
P4 정상 불변: G-ADMIT/G-BOUNDARY/G-DEDUCE/G-META/G-AUDIT 기대값 그대로.
P5 회귀: 오프라인(agent 46) + TLS 9블록 + self-host 고정점.
임계값 사후 조정 금지.
PREREG-0489-REGISTERED
T
# --- 사후 기록(기준 변경/자기 결함). 측정값은 위 P1..P5 로 고정된 그대로다. ---
# D1: 1차 G-COMPACT 수정이 '# G-COMPACT:' .. '# G-ADMIT / G-RETRACT' 구간을 통째로 교체해
#     그 사이의 게이트 10개를 함께 지웠다. verify_agent.sh 는 exit 0, 게이트 35개(45->35).
#     게이트 이름 집합 차분으로만 발견. 0488 에서 복원.
# D2: 그 복원이 다시 새 G-DUP 블록을 지웠다(같은 구간 안에 있었음). 총계가 0488 과 같아서
#     발견. 이름 차분으로 재확인 후 복원. 이후 검사는 총계가 아니라 이름 집합 차분으로 한다.
# C1(기준 변경): G-COMPACT 의 비교 기준을 0472 트리에서 0488 트리로 바꿨다. 19버전 지난
#     기준은 의도된 편집을 전부 위반으로 잡는다. 새 형식은 proof.l 불변 + neg.l 4줄 삭제만.
#     기준 변경이며 확증으로 제시하지 않는다.
```

## 00-prereg-0490

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0490-WARRANT AT=dlm_v0.0490
배경: 0485 는 "도출 가능성 / 커널 건전성 / 영장(warrant)"을 사실 수준에서 분리했다.
 규칙 수용에는 그 구분이 없었다: admit-rule 은 (certified) 만 보고, 그 증명이 **다른 학습 규칙**에
 의존했는지 기록하지 않는다. proof.l 의 (pr i ...) 에서 i 는 전역 규칙 인덱스이므로 분류가 가능하다.

설계: audit.l 에 p-rule-deps / p-tier 를 추가한다(증명 트리의 규칙 인덱스 집합을 모아,
 학습 구간 [base, last-1] 에 드는 것이 있으면 chained, 없으면 base). last 는 후보 규칙 자신이다.
 agent.l 의 certify-warrant 가 증명서 판정과 등급을 함께 돌려주고, admit-rule 이 채택 시
 pv-warrant 에 (규칙 인덱스 등급) 을 남긴다. (dlm 'warrant) 가 이를 노출한다.
 기존 반환형 (accept N)/(reject ...) 은 바꾸지 않는다.

P1 base 등급: 기저 규칙(parent/ancestor)만으로 증명되는 후보 -> base.
   지지: (ok base). 반증: (ok chained) 또는 invalid.
P2 chained 등급: 학습 규칙 R1 을 먼저 채택하고, 증명이 R1 을 필요로 하는 R2 를 채택 -> chained.
   지지: R1=base, R2=chained. 반증: R2=base (등급이 구분력 없음).
P3 구분력 음성 대조: R2 의 증명에서 R1 을 제거하면(수용 전 상태) 같은 후보가 certify 되지 않는다.
   지지: 제거 arm 에서 no-certificate/uncertified. 반증: 제거해도 certified(등급 계산이 허수).
P4 불변: G-ADMIT/G-ADMIT-EXH/G-CERT/G-AUDIT/G-AUDIT2 기대값 그대로, 반환형 불변.
P5 회귀: agent 47게이트 + 오프라인 + TLS 9블록 + self-host 고정점 + secrets.
임계값 사후 조정 금지.
PREREG-0490-REGISTERED
T
# --- 사후 기록: 측정 결과와 기준 변경. P1..P5 는 위에 적은 그대로다. ---
# P1 SUPPORTED: (accept 3) 후 (warrant-of 2) = base, (dlm 'warrant) = ((2 base)).
# P2 REJECTED: chained 등급에 도달하지 못했다. gg 규칙은 (reject no-certificate).
#   원인 측정: proof.l:163-181 의 몸체 가지가 비-ground 목표를 **사실만** 탐색한다.
#   grandparent 같은 head-only 술어는 사실이 없으므로 증명이 성립하지 않는다.
#   즉 chained 등급은 등급 계산의 결함이 아니라 증명탐색의 불완전성 때문에 도달 불가다.
# P3 REJECTED(설계 불가): 후보가 애초에 certify 되지 않아 "학습 규칙 제거" 대조를 만들 수 없다.
#   등급이 허수가 아님을 보이는 대신, 갭 자체를 측정했다(아래 P6).
# P6(추가, 사후): 증명탐색 vs 폐포 갭. 고정 코퍼스(사슬 a..e, 규칙 base/rec/grandparent/gg)에서
#   폐포 18원자 중 증명 가능 17, 유일한 갭은 (atom gg (a e)). 게이트 G-WARRANT 가 이 값을 고정한다.
# D1: 1차 구현에서 p-tier 를 audit.l 에 두어, audit.l 없이 로드하는 경로(TLS, 라벨러)가
#   'p-tier 미정의'로 실패했다(V0490-MODEL FAIL, TLS exit 1). 언어 결함이 아니라 내 배치 결함.
#   agent.l 로 옮기고 p-shape? 의존도 제거해 자족시켰다.
# D2: 영장 등급은 규칙 인덱스(위치 id)로 저장된다. retract-rule 이 인덱스를 밀므로 표를 버린다.
#   0485/0486 의 (given id) 이동과 같은 부류. 영속화하면 같은 문제가 재발한다.
```

## 00-prereg-0491

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0491-PROVE-COMPLETE AT=dlm_v0.0491
결함(0490 측정): proof.l:163-181 의 몸체 분기에서 비-ground 목표는 사실만 순회한다.
 그래서 head-only 술어(grandparent 등)를 몸체에 쓰는 규칙은 폐포에 있어도 증명되지 않는다.
 0490 고정 코퍼스: 폐포 18, 증명가능 17, 갭 (atom gg (a e)).

수정: p-sld-nc (캐시 없음, active-goal 프루닝 있음) 를 추가하고, 몸체 비-ground 분기에서
 사실 순회가 실패한 뒤에만 호출한다. 캐시를 쓰지 않는 이유: p-goal-cache 는 목표 원자를 키로
 쓰는데, 변수를 가진 목표를 캐시하면 바인딩이 다른 호출에서 재사용되어 불건전해진다.

P1 완전성: 고정 코퍼스에서 폐포 원자 전부가 증명된다. 18/18.
   지지: 18/18. 반증: 하나라도 no-match.
P2 건전성: 증명된 원자는 모두 폐포 소속이다(증명이 폐포 밖을 만들지 않는다). 
   지지: provable ⊆ closure. 반증: 임의의 이탈.
P3 이전 동작 불변: 0490 까지 증명되던 목표는 그대로 증명되고, 증명서도 p-proof-check 를 통과한다.
   지지: 기존 게이트(G-CERT/G-ADMIT/G-DEDUCE/G-PROVE 등) 기대값 유지.
P4 영장 등급: gg 채택이 이제 certified 되어 chained 등급이 기록된다.
   지지: (admit-rule gg) = (accept N) 이고 (warrant-of 3) = chained. 반증: 여전히 no-certificate.
P5 회귀: agent 48게이트 + 오프라인 + TLS 9블록 + self-host 고정점 + secrets.
임계값 사후 조정 금지.
PREREG-0491-REGISTERED
T
# --- 사후 기록 ---
# P1 SUPPORTED: 고정 코퍼스(사슬 a..e, base/rec/grandparent/gg)에서 폐포 18, 증명 18. WR-GAP (18 18).
#   0490 동일 코퍼스: 17/18 (갭 = (atom gg (a e))). 수정이 갭을 닫았다.
# P2 SUPPORTED: gg(a e) 증명서가 p-proof-check 통과, deduce-proved = (ok certified).
# P3 SUPPORTED: agent 49게이트 + 오프라인 + TLS 9블록 + self-host + secrets 전부 통과.
#   비용 측정: ancestor 5목표 누적 *steps* 41, 폐포 14원자 전량 30 — 0490과 동일(추가 비용 0).
#   이유: 새 분기는 사실 순회가 실패한 뒤에만 실행되고, 그 경우 이전에는 실패로 끝났다.
# P4 SUPPORTED: (admit-rule gg) = (accept 1), (warrant-of 3) = chained, (dlm 'warrant) = ((2 base) (3 chained)).
# D1(중요): 첫 측정에서 "규칙 변수 객체를 규칙 간에 공유"한 픽스처를 썼다. Maru 는 변수를 값으로
#   비교하므로 (list 'var 'w) 를 두 규칙이 공유하면 서로 다른 변수가 하나로 붙는다. 이 픽스처
#   오류 때문에 0491 수정 후에도 17/18 이 나왔고, 한때 커널 결함이 아니라고 오판할 뻔했다.
#   고유 변수로 다시 재니 0490=17/18, 0491=18/18 로 분리됐다. 픽스처 오류와 커널 결함은 별개다.
# D2: 노드 sub 에 바깥 치환을 전달하지 않아(빈 치환으로 통일) p-proof-check 의 대입 비교가 실패했다.
#   (l-unify-atom (l-head r) g sub) 로 고쳤다. 증명 탐색 성공과 증명서 검증은 다른 조건이다.
# D3: 규칙 노드를 자식으로 감싸지 않고 자식들을 평면으로 붙여 증명서 검사가 실패했다.
#   사실 분기와 같은 모양(cons 노드 rest)으로 맞췄다.
# D4: G-COMPACT 게이트가 두 벌 존재했다(0489 의 교체가 하나만 지웠다). 중복을 제거했다.
#   게이트 수가 49 인데 블록이 두 번 돌면 뒤엣것의 FAIL 이 앞엣것의 PASS 를 덮는다.
```

## 00-prereg-0492

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0492-WARRANT-CHAIN AT=dlm_v0.0492
*** 시점 공개: 이 파일은 탐색 측정 뒤에 작성됐다. 0490/0491 처럼 측정 전에 등록된 것이 아니다.
    아래 P1·P2 의 수치는 같은 실행에서 나왔고, 독립 확인은 C1(다른 코퍼스)으로만 했다.
    0492 의 결과를 "사전등록대로 확인됨"이라 부르지 않는다. **탐색적(exploratory)** 이다.

배경(0490 D2): 영장 등급을 규칙 **위치 인덱스**로 저장해서, retract-rule 한 번에 표 전체가
버려졌다. 0485 의 (given id) 이동과 같은 부류다. 0491 은 증명탐색을 고쳐 2층 학습 규칙을
인증 가능하게 만들었으므로, 사슬이 깊어질 때 등급이 어떻게 누적되는지 물을 수 있게 됐다.

설계: pv-warrant 항목을 (규칙 등급 의존규칙들) 로 바꾼다. 규칙은 구조적 동등성으로 조회한다.
 warrant-depth = base 0, chained 1+max(의존 깊이), 순환 방어 16.

P1 사슬 깊이: grandparent/gg/ggg 3층을 차례로 채택하면 등급 (base chained chained), 깊이 (0 1 2).
   반증: 어느 하나라도 no-certificate 또는 깊이 단조성 위반.
P2 철회 견고성: grandparent 철회 후에도 gg/ggg 의 등급이 남는다.
   반증: 철회 후 등급 none (0490 동작이 재발).
C1 확인 arm(다른 코퍼스, 사슬 5쌍): grandparent=base, gg=chained(depth1), ggg=(reject vacuous).
   길이가 모자라 3층이 성립하지 않는다는 예측이 맞아야 등급이 길이와 무관한 허수가 아니다.

D(게이트 위생): 0489·0491·0492 에서 verify_agent.sh 블록 편집이 게이트를 지우거나 중복으로
남겼다(0491 은 G-DUP/G-WARRANT 중복 배포). G-UNIQUE 로 이름 중복을 즉시 실패시킨다.
T
```

## 00-prereg-0493

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0493-STALE AT=dlm_v0.0493
배경: 0490 은 audit? 를 admit-rule 에 연결하려 했지만 그때는 등급 자체가 도달 불가였다.
 0492 로 영장 기록이 규칙 기준이 됐으니, 이제 두 가지를 물을 수 있다.
 (a) 채택 시점 감사(audit-strict)가 실제로 구분하는가
 (b) 채택 뒤에 근거가 사라진 규칙을 기록이 탐지하는가

P1(a) 채택 시점 감사는 구분력이 없다: 코퍼스의 모든 사실이 관측 유래이므로
   모든 채택에서 (ok deps) 가 나온다. 지지: 채택 2건 모두 ok. 반증: 하나라도 rejected.
   단, 감사 자체가 죽은 것은 아니다 — 관측 집합을 좁히면 rejected 가 나온다(대조 arm).
P1b 따라서 audit? 를 채택 게이트로 **연결하지 않는다.** 구분력 0 인 게이트는 장식이다.
P2(b) 사실 철회 후 영장 staleness: 규칙을 채택하고 그 증명이 쓴 사실 id 를 철회하면
   그 규칙의 영장이 stale 로 보고된다. 철회 전에는 stale 목록이 비어 있다.
   지지: 전 () / 후 비어있지 않음. 반증: 후에도 ().
P3(b) 규칙 의존 staleness: 의존 규칙을 철회하면 그에 의존하는 규칙이 stale 로 보고된다.
P4 staleness 는 보고일 뿐이다: 규칙은 이론에 남고, (accept N) 반환형과 기존 게이트는 불변.
P5 회귀: agent 49(고유 48 + G-STALE) + 오프라인 + TLS + self-host + secrets.
임계값 사후 조정 금지.
PREREG-0493-REGISTERED
T
# --- 사후 기록 ---
# P1 SUPPORTED: 채택 2건의 증명에 넓은 관측집합으로 audit-strict 를 걸면 둘 다 (ok (…)).
#   ST-AUDIT-WIDE ok / ST-AUDIT-NARROW rejected — 감사 자체는 살아있고, 넓은 집합에서만 무력하다.
# P1b 이행: audit? 를 채택 게이트로 연결하지 않았다. 구분력 0 인 게이트는 장식이라는 판단.
# P2 구현 변경(기준 변경, 공개): 처음엔 사실 **id** 로 staleness 를 검사했으나 철회가 rebuild 로
#   id 를 재번호하므로 f0 이 다른 사실을 가리켜 탐지가 불가능했다(S-POST 가 빈 값). 사실 **원자 내용**을
#   저장하도록 바꿨다. 0485 의 (given id) 이동과 같은 부류의 문제이고, 같은 처방(내용 키)을 쓴다.
#   변경 후: ST-FPOST 1 / ST-FWHY fact.
# P3 SUPPORTED: ST-RPOST 1 / ST-RWHY rule, ST-NRULE 3 (규칙은 이론에 남는다).
# P4 SUPPORTED: (accept N) 반환형 불변, 기존 48게이트 전부 통과.
# P5 SUPPORTED: agent 49 + 오프라인 + TLS + lang + secrets + self-host 통과.
# D1: warrant-stale-why 가 all-rules-present 를 앞서 참조해 로드 실패. 헬퍼를 앞으로 옮겼다.
# D2: ids->atoms 를 certify-warrant 뒤에 두어 같은 실패. 정의 순서가 계약이다.
# D3: l-fact-by-id 는 존재하지 않는다(proof.l 의 p-fact-by-id). 이름을 확인하지 않고 썼다.
```

## 00-prereg-0494

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0494-WITHDRAW AT=dlm_v0.0494
배경: 0493 은 근거를 잃은 영장을 **보고**만 한다. 0448 의 역순 금지 모드(reject vs revise)와 같은
구조의 정책 선택이 남아 있다: 사실이 철회될 때 그 사실에 영장을 둔 학습 규칙을
  모드 0(표시): 이론에 남기고 stale 로 보고
  모드 1(철회): 이론에서 함께 빼고 철회 목록에 남긴다
기본값은 0 이다(기존 동작 보존).

구현: pv-warrant-mode, pv-withdrawn, warrant-cascade(고정점까지 반복, 상한 16).
 철회는 규칙 리스트와 영장 표에서 **내용 동등성**으로 제거한다(위치 인덱스 아님).

P1 모드 0: 사실 철회 후 규칙은 남고 (dlm 'stale) 이 fact 를 보고한다. 규칙 수 불변.
   반증: 규칙이 사라지거나 stale 이 ().
P2 모드 1: 사실 철회 후 그 사실에 의존한 규칙이 사라지고 (dlm 'withdrawn) 에 남는다.
   지지: 규칙 수 감소 + withdrawn 비어있지 않음. 반증: 규칙이 남는다.
P3 연쇄: gg 가 grandparent 에 의존하므로 모드 1 에서 둘 다 철회되고 상한 안에서 멈춘다.
   지지: withdrawn 길이 2, 규칙 수 = 기저 2. 반증: 하나만 지워지거나 무한 루프.
P4 기본값 보존: 모드를 바꾸지 않으면 기존 게이트 49개 기대값 그대로.
P5 회귀: 오프라인 + TLS + lang + secrets + self-host.
임계값 사후 조정 금지.
PREREG-0494-REGISTERED
T
# --- 사후 기록: 네 예측 모두 지지 ---
# P1 SUPPORTED: 모드0 — M0-RULES 3, M0-STALE fact, M0-WD 0.
# P2 SUPPORTED: 모드1 — M1-WD 2, M1-RULES 2, M1-STALE 0.
# P3 SUPPORTED: 연쇄 — gg 가 grandparent 에 의존하므로 둘 다 철회, 규칙 수가 기저 2 로 돌아온다.
#   상한 16 은 도달하지 않았다(고정점 2회).
# P4 SUPPORTED: 기본값 0 이라 기존 49게이트 기대값 전부 그대로.
# P5 SUPPORTED: agent 50 + 오프라인 + TLS + lang + secrets + self-host.
# 관측(해석 아님): 이 정책은 "철회된 사실에 영장을 둔 규칙"만 다룬다. 사실 자체가 다른 규칙으로
#   재도출 가능하면 규칙은 근거를 되찾지만, 영장 기록은 채택 시점 스냅샷이므로 되찾지 못한다.
#   즉 모드1 은 과잉 철회 쪽으로 틀릴 수 있다. 이 방향은 측정하지 않았다.
```

## 00-prereg-0495

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0495-REDERIVE AT=dlm_v0.0495
배경: 0494 는 모드1 이 과잉 철회 쪽으로 틀릴 수 있다고 적었다(영장은 채택 시점 스냅샷).
 그 방향을 지금 측정한다. 반증 가능한 예측을 먼저 고정한다.

코퍼스: parent(x,y) parent(y,x) parent(y,z) parent(z,w) parent(w,q)
 (금지 원자는 a,b,c,d 문자열에 걸려 있으므로 x..q 를 쓴다 — 0450 픽스처와 충돌하지 않는다.)
 규칙 R0: parent(X,Y) <- parent(Y,X)  → parent(x,y) 는 parent(y,x) 에서 재도출된다.
 규칙 GP: grandparent(X,Z) <- parent(X,Y), parent(Y,Z)
 절차: R0 채택 → GP 채택 → 모드1 → (dlm 'retract "x" "y") → GP 가 철회되는가,
       그리고 parent(x,y) 가 여전히 폐포에 있는가.

P1 재도출 가능: 철회 후에도 parent(x,y) 가 폐포에 있다(R0 로 parent(y,x) 에서 나온다).
   지지: 폐포 소속 true. 반증: false → 코퍼스가 재도출을 만들지 못했다(시험 무효).
P2 과잉 철회: 모드1 이 GP 를 철회한다. withdrawn 길이 >= 1.
   지지: 철회됨. 반증: 남음(그러면 0494 의 우려가 틀렸다).
P3 구분 불가(음성 대조): R0 없이 같은 철회를 하면 parent(x,y) 는 폐포에 없다.
   두 이론(재도출 가능/불가)에서 **철회 결정이 같다** → 정책이 재도출을 보지 못한다.
   지지: 두 arm 모두 GP 철회. 반증: 재도출 arm 에서만 남는다.
P4 손실 측정: 재도출 arm 에서 GP 철회 후에도 gp(x,z) 가 폐포에 있는가.
   있으면 정책이 버린 규칙의 능력을 실제로 잃은 것이다.
P5 회귀: 기본값 0 이므로 기존 50게이트 불변 + 오프라인/TLS/lang/secrets/self-host.
임계값 사후 조정 금지.
PREREG-0495-REGISTERED
T
# --- 결과: 네 예측 전부 지지. 모드1 의 과잉 철회가 확인됐다 ---
# P1 SUPPORTED: A-PXY-AFTER true — 전제 parent(x,y) 가 철회 후에도 폐포에 있다(R0 로 재도출).
# P2 SUPPORTED: A-WD 1 — 그런데도 GP 가 철회됐다.
# P3 SUPPORTED: 음성 대조 B(재도출 불가)도 B-WD 1. 두 arm 의 철회 결정이 **같다**.
#   → 정책이 재도출을 보지 못한다. 이론을 구분하지 못하는 결정 규칙이다.
# P4 SUPPORTED(손실 확인): A-GPXZ-AFTER () — grandparent(x,z) 가 폐포에서 사라졌다.
#   폐포 44 → 33. 근거가 살아있는데 능력을 잃었다.
# 주의(해석): A arm 은 R0 채택으로 폐포가 커져 A-ADMIT 이 (accept 15)/(accept 11) 이다.
#   수치는 arm 간 비교용이 아니라 같은 arm 의 전후 비교용이다.
# 남는 사실: 영장은 채택 시점 스냅샷이므로 "지금 그 원자가 도출 가능한가"를 저장하지 않는다.
#   수정은 0496 에서 다룬다. 이 버전은 결함을 게이트로 고정만 한다(은폐하지 않는다).
```

## 00-prereg-0496

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0496-REDERIVE-FIX AT=dlm_v0.0496
0495 는 모드1 의 과잉 철회를 G-REDERIVE 로 고정했다(전제가 재도출되는데도 규칙을 잃는다).
이 버전은 철회 **판정만** 동적으로 바꾼다.

설계 경계(사전 고정):
 B1 자기지지 차단: 검사 대상 규칙 r 에 대해 잔여 이론 = (drop-rule-by-val (all-rules) r).
    전체 규칙을 쓰면 r 이 자기 영장 원자를 스스로 재도출해 영구 잔류한다.
 B2 판정 기준: **영장 원자 as 의 잔여 이론 폐포 소속**이다. 규칙 전체 재인증(certify-warrant 재실행)이
    아니다. 재인증은 두 arm 모두 통과하므로(코퍼스에 parent(y,z) 등이 남아 GP 가 여전히
    grandparent(y,w) 를 도출한다) 구분력이 없다. 이 경계를 게이트로 고정한다.
 B3 메타데이터 동결: 영장 등급 tier 와 의존 규칙 ds 는 **채택 시점 스냅샷**으로 둔다. 동적이 되는 것은
    철회 판정뿐이다. 따라서 재도출로 생존한 GP 의 tier 는 여전히 base, ds 는 () 다. 이 불일치를
    문서와 게이트에 명시한다.

새 판정 3치:
 ()          영장 원자가 모두 잔여 이론 폐포에 있다
 supported   사실로는 없지만 잔여 이론에서 재도출된다 → 철회하지 않는다
 fact        잔여 이론 폐포에도 없다 → 모드1 에서 철회
 rule        의존 규칙이 사라졌다 → 철회
연쇄는 actionable(rule|fact)만 집어 고정점까지 반복한다('supported 는 보고만, 루프를 돌리지 않는다).

Arm A  : R0+GP 채택, retract "x" "y" → GP 유지, grandparent(x,z) 폐포 true, withdrawn 0, 사유 supported.
Arm A-2: A 상태에서 retract "y" "x" → GP 가 (all-rules) 에서 사라지고 withdrawn >= 1. 연쇄가 폐포
         재계산으로 후속 근거 소실을 포착해야 한다.
Arm B  : R0 없이 GP 채택, retract "x" "y" → GP 철회, grandparent(x,z) 폐포 (), withdrawn 1.
P4 음성 대조(판정 기준 고정): 두 arm 에서 certify-warrant 재인증이 **같은 답**을 낸다 —
   즉 재인증을 기준으로 삼았다면 구분 게이트가 성립하지 않는다. 측정해서 기록한다.
P5 회귀: 기존 51게이트 + 오프라인/TLS/lang/secrets/self-host.
임계값 사후 조정 금지.
PREREG-0496-REGISTERED
T
# --- 결과: P1..P5 지지 ---
# Arm A  : RA-WD 0, RA-GP-KEPT true, RA-GPXZ true, RA-WHY supported. 과잉 철회가 사라졌다.
# Arm A-2: retract "y" "x" 후 RA2-WD 1, RA2-GP-GONE true, RA2-GPXZ (), RA2-STALE 0.
#   연쇄가 supported 를 보고만 하고, 후속 철회로 폐포가 줄자 actionable(fact) 로 판정이 바뀌어
#   GP 를 철회했다. 고정점 루프가 동적 판정과 맞물린다.
# Arm B  : RB-WD 1, RB-GP-GONE true, RB-GPXZ (). 구분 게이트 성립(A 유지 / B 철회).
# P4 SUPPORTED: P4-A-CERT certified, P4-B-CERT certified — 규칙 전체 재인증을 기준으로 삼았다면
#   두 arm 모두 유지되어 구분력이 없었다. 이 게이트가 기준을 고정한다.
# B3 확인: RA-TIER base — 재도출로 생존한 GP 의 등급은 채택 시점 스냅샷 그대로 base, ds=() 이다.
#   등급 불일치를 수정하지 않고 문서·게이트에 명시했다(사전 고정 그대로).
# P5 SUPPORTED: agent 51 + 오프라인/TLS/lang/secrets/self-host.
# 관측(해석 아님): (dlm 'stale) 은 이제 '아무것도 잃지 않았지만 재도출로 지지되는' 규칙도
#   supported 로 보고한다. 즉 stale 목록은 "잃은 것"의 목록이 아니라 "사실 전제에서 빠진 것"의
#   목록이다. 소비자는 사유를 봐야 한다(rule|fact|supported).
# D1: G-REDERIVE 블록 교체가 실패했다 — 이 게이트가 파일의 마지막 블록이라 '\n# G-' 접미가 없었다.
#   줄 번위로 교체했다. 이번 편집으로 게이트 중복은 생기지 않았다(G-UNIQUE 통과).
```

## 00-prereg-0497

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0497-CLOSED-LOOP AT=dlm_v0.0497
*** 사전 공개: 측정 전 타당성 프로브 P0 를 두 번 했다(결과는 아래 인용).
    (i) meta-lg(p1,p2) 는 parent(g1,g2) <- mt-true() 를 만들고 admit-rule 이 (reject vacuous).
        즉 현행 meta.l 연산자 {memorize, lg, delete} 는 비공허 규칙을 제안하지 못한다.
    (ii) 의도한 규칙 grandparent(X,Z) <- parent(X,Y), parent(Y,Z) 는 5-edge 사슬에서
        (accept 4), 양성 4/4 도출, 3-step 음성 3/3 미도출이다.
    임계값은 프로브 후에도 조정하지 않는다.

과제: 사실 스트림 + 금지 원자(반례)만 입력으로 주고, 규칙 후보는 시스템이 제안한다.
 사실 parent(a,b) parent(b,c) parent(c,d) parent(d,e) parent(e,f)
 금지 원자(도출되면 위반): grandparent(a,d) (b,e) (c,f) (a,e) (b,f) (a,f)
 홀드아웃 양성: grandparent(a,c) (b,d) (c,e) (d,f)
 홀드아웃 음성: 금지 원자 6개(도출되지 않아야 정답)
 정확도 = (도출된 양성 수 + 미도출 음성 수) / 10.
 후보 공간 S (10개): 머리 {grandparent(x,z), gg(x,z)} x 몸체 5종
   B1 parent(x,y),parent(y,z)  B2 parent(x,y),ancestor(y,z)  B3 ancestor(x,y),parent(y,z)
   B4 parent(x,y),grandparent(y,z)  B5 ancestor(x,y),ancestor(y,z)

Arm A(암기): 후보 규칙 없음. 스트림 사실만.
Arm B(무작위+커널): 고정 씨앗 LCG 로 S 에서 10개 추출, 각각 admit-rule.
Arm C(meta.l+스코어): meta.l 연산자 {memorize, lg} 로 제안되는 후보만 + meta-select-rat(num=1,den=1).
  lg 는 스트림 원자 10쌍 전부에 적용. 스코어 goals = 학습 사실 원자(홀드아웃 누설 금지).

P1 (사용자 가설) acc(C) > acc(A) 그리고 acc(C) > acc(B), 위반 0건.
P2 (프로브 근거 예측) acc(C) == acc(A), C 의 채택 수 0.  P1 과 P2 는 양립 불가 — 둘 다 기록한다.
P3 모든 arm 에서 금지 원자 도출 0건(커널 게이트가 지킨다).
P4 연산자별 제안/채택 표: memorize / lg 각각 몇 개를 제안하고 몇 개가 채택됐는가.
P5 중간 교란: arm B 에서 규칙이 하나라도 채택되면 사실 하나를 철회하고
  (a) 도출이 사라지는가 (b) (dlm 'stale) 이 보고하는가.
P6 회귀: 기존 51게이트 + 오프라인/TLS/lang/secrets/self-host.
임계값 사후 조정 금지.
PREREG-0497-REGISTERED
T
# --- 결과 ---
# P1 (사용자 가설) REJECTED: acc(C)=6, acc(A)=6, acc(B)=10. C 는 A 를 넘지 못하고 B 에 10 대 6 으로 졌다.
# P2 (프로브 근거 예측) SUPPORTED: C-ADM 0 / C-RULES 2 (기저 규칙 그대로) / acc(C)=6 == acc(A).
#   C-TRY 10: 스트림 원자 10쌍 모두 meta-lg 로 제안. meta-merge 가 만든 규칙은
#   parent(g1,g2) <- mt-true() 이고 admit-rule 이 (reject vacuous).
# P3 SUPPORTED: A-VIOL (0), B-VIOL (0), C-VIOL (0). 금지 원자 도출 0.
# P4 표: memorize 1건(사실 5개 이론, 규칙 0) / lg 10건 제안 · 0건 채택.
# P5 SUPPORTED: arm B 상태에서 10 -> 9 (grandparent(a,c) 소실, P5-GAC 0), P5-STALE 2.
#   철회 파이프라인(0493/0496)이 화용 경로 밖에서도 동작한다.
# 탐색적(사전등록 아님, 공개): 후보 공간을 20개로 키우고 10회 추출, 5시드:
#   S1 (5 10) S2 (3 6) S3 (2 6) S4 (3 10) S5 (3 10)  -> 5/5 시드 중 3 이 10점.
#   공간이 20이면 P(유효 규칙 추출) ~ 1-(19/20)^10 = 40% 수준이라 우연이 지배한다.
#   즉 무작위 우위는 공간 크기에 의존한다. 반면 C 는 공간 크기와 무관하게 0 이다.
# D1: 내 modn 이 재귀로 구현돼 (set lcg-state 99991) 첫 호출이 11022회 재귀해
#   Maru 가드(깊이 10001)를 쳤다. FATAL: infinite recursion guard. 커널 결함으로 오인할 뻔했다.
#   modn 은 뺄셈 재귀라 피제수/제수 비율이 깊이를 결정한다. 시드에 먼저 modn 을 걸어 고쳤다.
```

## 00-prereg-0498

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0498-COMPOSE AT=dlm_v0.0498
0497 측정: meta.l 연산자 {memorize, lg, delete} 는 채택 가능한 규칙을 제안하지 못한다
 (10건 제안 · 0건 채택, acc(C)=6 = acc(A), 무작위 B=10). 병목은 **후보 생성**이다.

변경: meta.l 에 compose 연산자를 추가한다.
  (meta-compose hpred bpreds) -> 규칙 후보 리스트.
  머리 hpred(x,z), 몸체는 bpreds 의 순서쌍 × 결합패턴 3종:
    j0: p1(x,y), p2(y,z)   j1: p1(x,y), p2(x,z)   j2: p1(x,y), p2(z,y)
  후보마다 변수 객체를 새로 만든다(0491 D1). 후보는 **입력에서 파생**한다:
  머리 술어 = 금지 원자(반례)의 술어, 몸체 술어 = 사실 스트림의 술어. 상수 하드코딩 없음.

Arm C(0498) = memorize + lg + compose 로 제안, 각각 admit-rule 로 게이트, meta-select-rat 기록.
Arm A, B 는 0497 과 동일(암기 / 무작위 10회, 같은 씨앗 12345, 같은 10-규칙 문법).

P1 acc(C) > acc(A). 지지: 10 > 6. 반증: 같거나 낮음.
P2 acc(C) >= acc(B). 지지: 10 >= 10. 반증: 10 < B.
P3 C 의 후보 예산: compose 제안 수를 기록한다. 3개(1쌍×3패턴)면 B 의 10회보다 적다.
   채택이 1건 이상이어야 한다. 반증: 0건(그러면 compose 도 부족).
P4 위반 0건(모든 arm), 채택 규칙에 금지 원자 도출 없음.
P5 회귀: 기존 52게이트 + 오프라인/TLS/lang/secrets/self-host. arm C 기대값만 갱신한다.
임계값 사후 조정 금지.
PREREG-0498-REGISTERED
T
# --- 결과 ---
# P1 SUPPORTED: acc(C)=10 > acc(A)=6.
# P2 SUPPORTED: acc(C)=10 >= acc(B)=10 (B 10회 추출, C 3후보).
# P3 SUPPORTED: compose 제안 3건(1쌍 x 3패턴), 채택 3건. C-TRY 3 (B 의 10보다 적은 예산).
# P4 SUPPORTED: C-VIOL (0), B-VIOL (0), A-VIOL (0).
# P5 SUPPORTED: agent 52 + 오프라인/TLS/lang/secrets/self-host.
# 관측(사전등록 지표가 못 본 것, 공개): C 는 3패턴을 **전부** 채택해 grandparent 원자를 14개 도출했다
#   (정답 4개 + 오도출 10개: (a,b)..(e,f) 와 (a,a)..(e,e)). B 는 4개뿐이다.
#   사전등록 정확도 지표는 금지 원자 6개만 보므로 10점이지만, 실제 정밀도는 나쁘다.
#   이유: j1 grandparent(x,z) <- parent(x,y), parent(x,z) 와 j2 parent(x,y), parent(z,y) 가
#   주어진 반례 집합에 걸리지 않았다. 입력이 6개뿐이므로 커널이 거부할 근거도 없다.
# X(탐색적, 사후): 오도출 원자 10개까지 금지 목록에 추가하면(완전한 반례 집합)
#   X-TRY 3 / X-ADM 1 / X-RULES 3 / X-ACC 10 / X-GP-COUNT 4 — 커널이 옳은 패턴 하나만 남긴다.
#   즉 후보 생성(compose)과 선택 권위(커널 반례)는 분리되어 있고, 정밀도는 반례 집합의 완전성이 결정한다.
# 남는 공백: 반례가 불완전할 때 후보들 사이에서 고르는 기준(0483 의 우도/스코어)은 여전히 없다.
#   meta-select-rat 는 학습 원자 coverage 로 C-SELECT (1 ((fact mt0 ...))) 를 골랐다 — 여전히 허수.
```

## 00-prereg-0499

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0499-CLOSURE-QUERY AT=dlm_v0.0499
배경(0498): meta-compose 후보 3개(j0,j1,j2)가 사전 반례 6개를 모두 통과해 3개 다 채택됐고
 오도출 10개가 났다. 사람이 그 10개를 미리 금지 목록에 넣으면(X arm) 커널이 정답 1개만 남겼다.
 질문: 사람이 반례를 미리 다 주지 않아도, 시스템이 **질의를 골라** 반례를 얻어 스스로 좁혀지는가.

설계: 0498 코퍼스/후보 3개 그대로. 초기 금지 목록 **비어 있음**.
 후보 폐포의 grandparent 원자만 질의 대상(기저 술어 원자를 물으면 전 후보가 도출해 전멸한다 — 0499 D1).
 지도(oracle): 참 grandparent = 2-step 4쌍. 나머지는 거짓(반례).
 갱신 규칙 두 가지를 각각 측정한다:
   both: 참 → 그 원자를 도출하지 않는 후보 제거, 거짓 → 도출하는 후보 제거
   ceonly: 거짓만 후보를 제거(사용자 원안)
 질의 선택:
   B  = 살아있는 후보 중 첫 후보의 고유 원자(그 후보만 도출하는 원자)
   Bmax = 고유 원자가 가장 많은 후보의 고유 원자
   A  = 살아있는 후보 폐포 합집합(14)에서 무작위, 시드 10개

P1 수렴: 모든 arm 이 살아있는 후보 1개(j0)로 수렴하고 최종 폐포는 grandparent 4원자, 오도출 0.
P2 질의 수: Bmax <= 2 (both, ceonly 모두). B <= 2 (both).
   사용자 가설은 "Arm B <= 2 < Arm A". A 평균과 비교한다.
P3 초기 반례 0에서도 수렴한다(P1 이 곧 그 진술).
P4 사전 반례 10개(0498 X)보다 적다: 질의 수 < 10.
P5 회귀: 기존 52게이트 + 오프라인/TLS/lang/secrets/self-host.
확률·점수 함수를 쓰지 않는다: 폐포 계산 → 차집합 → 질의 → 금지 등록 → 제거 뿐이다.
임계값 사후 조정 금지.
PREREG-0499-REGISTERED
T
# --- 결과 ---
# P1 SUPPORTED: 모든 arm 최종 (alive 1, grandparent 4, 오도출 0). 최종 규칙은 j0.
# P2: B(both)=1회, Bmax(both)=2회, Bmax(ceonly)=2회 -> 모두 <=2. B(ceonly)=6회(제 선택 규칙이
#   정답 후보 j0 부터 물어 참만 4번 받았다).
#   Arm A(무작위, 10시드): both 평균 1.9 (2 2 2 2 2 2 2 2 1 2), ceonly 평균 2.7 (2 2 2 2 5 5 2 2 3 2).
#   → "2 < A" 는 ceonly 에서만 성립(2 < 2.7). both 에서는 A 평균 1.9 로 Bmax(2)보다 약간 낮다.
#   이유: both 갱신에서는 참 답 하나가 "그 원자를 도출하지 않는 후보"를 전부 제거하므로
#   무작위 질의도 대개 1~2회에 끝난다. 판별 질의의 이점은 반례만 쓰는 ceonly 에서 분명하다.
# P3 SUPPORTED: 초기 금지 목록 0(Q-PROHIBITED0 0)에서 시작해 수렴.
# P4 SUPPORTED: 1~2회 < 사전 반례 10개(X-PREGIVEN 10).
# P5 SUPPORTED: agent 53 + 오프라인/TLS/lang/secrets/self-host.
# D1: 질의 대상을 grandparent 로 한정하지 않았더니 pick-A 가 ancestor 원자를 골라 거짓 하나에
#   후보 3개가 전멸했다(alive 0). 질의 어휘를 목표 술어로 한정해야 한다.
# D2: 반례-only 변형에서 pick-B 가 참 원자(j0 의 것)를 반복 질의해 21회 상한까지 갔다.
#   질의 이력(ASKED)을 두고 미질의 고유 원자만 고르도록 고쳤다.
# D3: Maru 에서 (define-function loop ...) 는 로드 시 크래시한다 — `loop` 가 내장/특수형과 충돌.
#   이름을 qloop 로 바꾸면 통과한다. 4인자 자기재귀에서만 나타났다.
```

## 00-prereg-0501

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0501-SYNERGY-SEARCH AT=dlm_v0.0501
0500: 워크로드 A 에서 토큰 절감은 정확히 가산적(gap 0). 이 버전은 **초가산성을 노린**
워크로드 B(겹침 유형)로 반증을 시도하고, 런타임 지표를 채운다.

워크로드 B: 함수 3개
  b1: 필터 람다의 몸체가 패턴 매칭 (람다 안에 패턴)
  b2: 맵 람다의 몸체가 절 표면    (람다 안에 절)
  b3: 패턴이 바인딩한 값을 Arc 람다가 소비 (패턴 안에 람다)
7 arm 동일(base A P C AP AC ALL). 기준: 0500 과 같은 gap 조건(>=5 토큰 & 합의 5%).

*** 사전 공개: 이 등록은 워크로드 B 1차 측정 뒤에 작성됐다(값 인용). 1차에서 gap +2 가 나왔고,
    원인은 내가 b1 의 Arc 형태를 [(and ...)] 로 쓴 것 — 단일 식 본문이면 괄호가 남아
    최소형 [and ...] 보다 2 토큰 길다. 즉 측정 함정이다. 최소형으로 고친 뒤 재측정한 값이
    아래에 인용된다. 임계값은 0500 과 동일하게 유지한다.

P1 의미 동치 7 arm (워크로드 B). 반증: 하나라도 DIFF.
P2 가산성: gap(ALL/AP/AC) 모두 0. 반증: >=5 이고 >=5%.
P3 런타임: 워크로드 A 함수 20000회 반복 실행 시간이 7 arm 에서 같은 범위(차이 < 15%),
   bench 체크섬 100000 동일.
P4 함정 기록: 비최소형 Arc 본문 [(f ...)] 은 최소형 [f ...] 보다 2 토큰 길고, 이 차이가
   가짜 초가산성(+2)을 만든다. 게이트가 최소형 수치를 고정한다.
P5 회귀: 기존 54게이트 + 오프라인/TLS/lang/secrets/self-host.
T
# --- 결과 ---
# P1 SUPPORTED: 워크로드 B 7 arm 모두 같은 출력.
# P2 SUPPORTED(가산적): base 168 → A 150 P 101 C 166 AP 83 AC 148 ALL 81.
#   sA=18 sP=67 sC=2 / AP=85 AC=20 ALL=87 → gap ALL/AP/AC 모두 0.
# P3 SUPPORTED: 워크로드 A 20000회 반복 — 7 arm 853~939ms, bench_acc 100000 동일.
#   표면 선택은 런타임 비용을 바꾸지 않는다.
# P4 함정 확인: 1차 측정에서 B1A 를 [(and ...)] 로 쓴 것이 +2 gap 을 만들었다. 최소형 [and ...]
#   로 고쳐 gap 0. 즉 "초가산성"은 측정 함정이었다 — 0500/0501 모두 실제 gap 0.
# 구조적 결론: 세 표면은 서로 다른 노드를 다시 쓰며, 어느 것도 다른 것의 템플릿을 만들지 않는다
#   (Arc 는 reader 시점, match/clause 는 load 시점 전개). 유일한 접점인 패턴 자리 [...] 는
#   간섭(0500 P4)이다. 따라서 토큰 절감은 가산적이며 초가산성은 구조적으로 불가능하다.
```

## 00-prereg.sh (0502)

```sh
#!/usr/bin/env bash
set -euo pipefail
cat <<'T'
PREREG 0502-SYNERGY-FINAL AT=dlm_v0.0502
이 버전은 새 측정이 아니라 0500/0501 의 기록 정리와 최종 검증이다.
S2(초가산성 판정): 두 워크로드(7 arm 씩) 모두 gap 0 → 초가산성 없음. 구조적 이유 기록.
S3(구조적 이유): 세 표면은 서로 다른 노드를 다시 쓰고 어느 것도 다른 표면의 템플릿을 만들지 않는다.
S4(회귀): 전체 스위트 + self-host 고정점.
최종 검증 명령: cd /research/dlm_v0.0502 && bash verify_all.sh  (환경변수 불필요)
T
```
