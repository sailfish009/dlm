# DLM 0.0289 — 의미항 확장: fact / rule / unless / 금지 / 3항 + 계층화 부정

0.0288은 반례가 언어 결함인지 도메인 결함인지 분리했다. 0.0289는 그 도메인 쪽 입력을 넓힌다:
문장에서 **사실·규칙·예외(unless)·금지(no one)·3항 관계**를 받아 커널 구조로 옮기고, 예외는
계층화 부정(NAF)으로 실행한다. 언어층은 여전히 비신뢰 경계이고, 각 문장은 템플릿 증명서를 남긴다.

```text
"pest causes damage"                    → fact  (atom pred (s o))
"alice can read report"                 → fact  (atom can (alice read report))   [3항]
"alice is blocked"                      → state (atom blocked (alice))
"if <clause> then <clause>"             → rule  head :- body
"<clause> unless <state>"               → guard head :- body, not exc
"no one can write report"               → neg   금지 스키마 → 사용자 ground 전개
템플릿 불일치/토큰 재배열                 → 기권()
```

## 1. 추가물

| 파일 | 역할 |
|---|---|
| `src/dlm/neg.l` | NAF 폐쇄(`n-close`), 리터럴 `(not atom)`, **계층화 검사**, 금지 충돌 탐지 |
| `src/dlm/lang/deep_sem.l` | 템플릿 파서(fact/state/rule/guard/neg) + 증명서 + guard 병합 + 금지 전개 |
| `experiments/deep/{fixture.l,start.l}` | 통제 영어 10문장(9 유효 + 1 변조), 게이트 드라이버 |
| `tools/deep_oracle.py` | 독립 Python 구현(파싱·NAF 폐쇄). 기대 stdout 전체를 생성해 Maru 출력과 **바이트 비교** |

`horn.l` 없음. 부정은 커널(`neg.l`)이 담당하고, 증명은 양의 Horn `p-prove` 부분만 쓴다.

## 2. 사전등록과 결과

| 게이트 | 기준 | 결과 |
|---|---|---|
| E-a 템플릿 | 9문장 유형 일치 + 변조 1건 기권 | 9 + 1 |
| E-b 번역 | 독립 오라클과 구조 완전 일치 | **바이트 동일** |
| E-c NAF 폐쇄 | summary 3, budget 1 (carol만), 신규 4 | 일치 |
| E-d 예외 필요성 | guard 제거 시 budget 3명 | `EXC-OFF 111` |
| E-e 계층화 | 예외 술어를 머리로 하는 규칙 거부 | `unstratified` |
| E-f 금지 | budget→write 규칙이 금지 원자와 충돌 | 충돌 1 |

예외가 실제로 결론을 바꾼다: `blocked(alice)`, `blocked(bob)` 아래에서 summary는 3명 모두,
budget은 carol만. guard를 빼면 3명 모두 budget이 되어 과잉 도출이 된다.

## 3. 증명서 계약

- 템플릿 증명서 = (kind, payload, template-id, 소비 토큰 수). 소비 수가 문장 길이와 다르거나
  어휘 범주가 틀리면 `abstain`. 토큰 재배열 변조(`report read can alice`)는 기권으로 끝난다.
- 금지 문장은 스키마를 **알려진 사용자로 전개**한다(현재 3명). 새 사용자 추가 시 재전개 필요.
- NAF는 EDB 술어에만 허용(계층화). 위반 규칙은 폐쇄 전체를 거부한다 — 부분 실행 없음.

## 4. 경계(주장하지 않는 것)

- 조건절/예외는 **템플릿**이지 33규칙 문법의 자유 파싱이 아니다. "if/unless"의 일반 영어는 미지원.
- 3항은 `can(user, action, resource)` 한 패턴. 표면 실현(pn-realize)은 여전히 2항 위주이며
  3항 실현·역파싱은 아직 없다(0.0290 후보).
- 부정 증명 없음: `(not a)`는 폐쇄 단계에서 소거되고, 증명 트리는 양의 부분만 담는다.
- 다중 변수 guard, 중첩 예외, 다단 계층(stratified Datalog 전체) 없음.
- 후보 규칙/어휘의 **발명**은 여전히 없다. 후보 공간은 사람이 준다.

## 5. Maru 관측(기록)

- `(l-atom "blocked" (list ...))` 처럼 **문자열 술어**를 쓰면 `l-atom?` 이 false 가 되어
  NAF 리터럴이 조용히 통과/차단된다. 술어는 반드시 심볼.
- forward reference: `ds-expand-neg` 를 `ds-negs` 보다 먼저 정의해야 하고, `*ds-terms*` 는
  모듈 상단에 전방 선언해야 한다(0.0287/0288 과 동일 계열).

## 6. 재실행

```bash
cd /research/dlm_v0.0289
./verify.sh                    # 약 5분 (0.0287/0288 게이트 + E)
python3 tools/deep_oracle.py   # 기대 출력 재생성(해시 시드 5종에서 동일)
```

마커: `E-DEEP-PASS`, `V-0289-SEM-EXT-PASS`, `V-0289-INTEGRATION-PASS`.
---

## 7. G4 추가 — eq/nm 일반화와 붕괴 팔 (게이트 F)

0.0289의 두 번째 절반은 동치/명명 일반화다. 기존 `eq/nl` 동치표는 3쌍 손 표였고,
`pn-norm` 은 명명 정규화에만 쓰였다. 여기서는 **형태 규칙으로 복수→단수를 생성**해
명명 정규화표를 채우고, 항상 네 팔을 함께 측정한다.

| 팔 | 내용 | pairs(40) | controls(20) | EQN(12) |
|---|---|---|---|---|
| hand | 손 표 3쌍 | 3 | 0 | 1 |
| **morph** | 불규칙 + `-ies/-ves/-es/-s` 가드 + 단수 예외 | **40** | **20** | **12** |
| naive | 무조건 끝 `s` 제거 | 12 | 8 | – |
| collapse | 모든 복수 → "thing" | 0 | 20 | 0 |

- controls 는 `bus/gas/lens/news/class/address/series/physics` 처럼 `-s` 로 끝나는 단수다.
  naive 는 이들을 `bu/ga/len/new/clas/...` 로 망가뜨려 과잉 병합이 수치로 드러난다(8/20).
- collapse 는 pairs 0/40, EQN 0/12 로 "커버리지를 위해 병합하면 정밀도가 붕괴"를 보인다.
- EQN 은 plural 상수를 가진 12개 명명 구(`cats chase dogs` → `chase(cat,dog)`)로,
  hand 1/12 → morph 12/12. `pn-norm` 만 바꿔도 커널 원자가 일반화된다.

### 클래스 승격(LIFT_CLASS)

열거된 구성원의 공통 속성을 클래스 규칙 `P(x) :- isa(x,C)` 로 승격하되,
**양성 구성원 ≥ 3 이고 음성 구성원이 없을 때만** 승격한다. 승격 질의는 커널 증명을 통과해야 한다.

```text
animal : eligible=1 lifted=1 derived=1 proof=1     (4/4 alive → 새 구성원 poodle 도출·증명)
machine: eligible=0 lifted=0                        (powered(tool) 음성 증거)
plant  : eligible=0 lifted=0                        (구성원 2 < 3)
CONTROL machine-force-fp=1 plant-force-fp=0         (음성 무시 강제 승격 → 금지 원자 충돌 1)
```

plant 강제 승격은 충돌 0 이다 — 음성 증거가 없기 때문이며, 따라서 **지지도 하한(3)** 이
유일한 방어선이다. 이 비대칭을 문서화한다(과잉 일반화는 음성 증거가 있을 때만 탐지된다).

### 재현

```bash
python3 tools/g4_oracle.py          # 쌍/대조/구 + 팔별 기대 출력(독립 구현)
./verify.sh                         # F-GEN-PASS, V-0289-GEN-PASS (전체 약 5분)
```

팔별 프로세스 분리 이유: Maru 는 한 함수 안에서 전역 표를 바꿔 가며 여러 번 채점하면
바인딩 평가 순서가 보장되지 않는다(0.0288 의 루프 quirk 와 같은 계열). 팔마다 arm 파일로
프로세스를 나눠 결정성을 확보했다.

### 경계(추가)

- 458 어휘에는 형태 표지가 없다(복수/단수 쌍은 3개뿐). 따라서 형태 일반화는 **큐레이션한
  40쌍 + 20대조**로 측정했고, 458 어휘 전체에 대한 자동 측정은 아니다.
- `-ves → f` 는 `knives→knif` 같은 오류를 불규칙표로만 보정한다(규칙 일반화 아님).
- 클래스 승격은 폐쇄 세계의 열거→보편 규칙 추론이며, 지지도 하한은 손으로 정한 3이다.
