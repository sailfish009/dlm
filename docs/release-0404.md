# DLM 0.0404 — Shen 유래 기능의 Maru 내장 + 자기호스팅 고정점

사용자 지시: "모든 기능을 넣고 self host 가 가능한 상태를 원합니다. self host 가 중요합니다.
언어가 계속 진화할 수 있는 수단이기 때문입니다."

0.0403 무변경 보존. 이 릴리스는 Shen in 15 Minutes 평가에서 선별한 3요소를 **Maru 본체에 내장**하고
자기호스팅 파이프라인(rebuild → verify → promote)으로 고정점을 증명한 언어 진화 릴리스다.
연역 학습 능력의 새 주장은 없다 — 이것은 기질(substrate) 변경이며, 도구 선택 기준상
기질 주장은 빌드·재생 측정으로 판정한다.

## 1. 내장된 기능 (src/maru/source/, boot.l에서 require)

### pattern.l — 가드 패턴 매칭 (Shen define/where/반복변수 대응)

- 패턴 언어: `_` 와일드카드, 대문자 시작 심볼 = 패턴 변수(반복 출현은 `equal` 동치 요구),
  소문자 심볼/수/문자열/() = 리터럴, `(quote e)` 리터럴 데이터, `(p1 p2 ...)` 정길이 리스트,
  `(p1 p2 . R)` 도트 테일. **리더 변경 없음** (Maru 규약 유지).
- 결과 프로토콜: `(ok bindings)` / `(no-match)` / `(invalid reason)` / `(exhausted)`.
  빈 성공 바인딩 `(ok ())`과 실패를 데이터로 구분. 스텝 예산 기본 100000.
- 형식: `pat-match`, `pat-match/budget`, `match-case`, `define-rules`
  (다중 절·가드·동일 arity 강제; 전체 실패 시 `(no-match name (args ...))`).
- 전개는 선형 크기(공유 done/result 셀) — 절 수에 따른 지수 팽창 없음.

### signature.l — 선택적 다형 시그니처 (Shen tc+/{sig} 대응, Maru 문법)

- 타입 언어: `number symbol string boolean any`, `(list T)`, `(pair A B)`,
  `(--> A B)` → `(fn (A) B)`, `(fn (T...) R)`, 대문자 심볼 = 타입 변수.
- `define-typed`: 전개 시 정적 검사(fail-closed: mismatch/exhausted = error),
  재귀 호출은 전개 시 사전 등록으로 검사됨. `(tc +)` 활성 시 런타임 인자/결과 계약,
  위반은 `(invalid name reason)` 데이터 반환(abort 아님).
- 추론 범위(명시적 경계): 적용 코어(리터럴·변수·quote·if·let/let*·lambda·begin·
  서명된 함수 적용). 미지 전역과 기타 형식(set!·매크로·while…)은 `any`(동적 탈출구).
  전체 이미지 타입체크(Shen tc+)·논리 건전성 증명은 범위 외 — 증명 검사는 모델 층 유지.
- 치환은 태그된 `(subst . pairs)`: **빈 치환=성공**을 ()=false와 구분
  (개발 중 실제 발생한 nil/false 혼동 버그를 이 구조로 수정).

### 결과 태그 규약

`ok/no-match/invalid/exhausted` 4태그가 패턴·시그니처 양쪽에서 동일하게 쓰인다.
주의(문서화): 태그 데이터가 산술로 흘러들면 Maru는 조용히 오염값을 낸다
(tc- 상태에서 `(+ 1 "x")` → 포인터 값 실측).이것이 tc+ 계약과 독립 검증기가 필요한 이유.

## 2. 자기호스팅 증명 (사용자 핵심 요구)

| 단계 | 결과 |
|---|---|
| `scripts/compiler.sh rebuild` (ordinary seed, 1회 Python 임베딩 조립) | `20261204T234524Z-28904`, 9.7s |
| 임베딩 편입 | `maru.payloads.json`에 pattern.l·signature.l 포함 (자동 rglob) |
| 소스 프리 실행 | 빈 디렉터리에서 `maru boot.l probe.l` → `(ok ((X . 4)))`, tc+ 동작 (페이로드 제공) |
| `scripts/compiler.sh verify` (3m36s) | 전체 실험 스위트 통과 + `--self` 2세대 |
| 세대 고정점 | maru/next/third **LLVM 바이트 동일, 스트립 바이너리 SHA 단일값** |
| `scripts/compiler.sh promote` | maru-compiler 심링크 교체 완료 |
| 승격 후 회귀 | `scripts/run.sh test` → **77 ok, ALL-CORE-TESTS-PASSED** (신규 8 포함) |
| 매니페스트 | sources/tests 양쪽 clean; 변경분 = boot.l·core-tests.l·VERSION·README·capabilities + 신규 2소스 |

핵심 메커니즘 확인: `--self`는 임베딩 스냅샷을 복제하므로 외부 소스 변경은 ordinary rebuild로
편입해야 한다(스킬 pitfall 재확인). 또한 **현행 이미지는 CLI 인자도 페이로드가 우선**이라
외부 boot.l 수정이 차폐된다 — 사전 테스트는 `bootstrap/maru-seed`(페이로드 없음)로 수행했다.

## 3. 신규 회귀 (tests/core-tests.l, 8건)

pat 프로토콜 4태그 구분 / 도트 테일·와일드카드 / define-rules(반복변수·가드·재귀·태그 실패) /
시그니처 검증·등록 / 정적 추론 ok·mismatch / define-typed 재귀 계산 / tc+ 계약 위반 데이터 / tc- 비활성.

음성 프로브(별도 프로세스, 전개 시 거부 확인):
- `(define-typed bad (--> number number) (lambda (x) (+ x "s")))` → exit 18, body check failed
- 재귀 결과 타입 오류 `"zero"` → exit 18, result type mismatch

## 4. 경계 (주장하지 않는 것)

- 전체 이미지 정적 타입체크, 커링, 암묵적 인용, `[]` 리더 문법은 도입하지 않았다(기존 규약 유지).
- 시그니처 검사는 건전성 증명이 아니다 — 증명·의미 검사는 src/dlm과 *_check.l 독립 검증기 몫.
- 0403 감사 잔여 부채(bm_check.l 중복 영수증 M1, basemove ops 이중합산 M2 등)는 이 릴리스에서
  수정하지 않았다. 언어 기질 변경과 메커니즘 수정을 한 버전에 섞지 않는다.
- `verify.sh` 빠른 게이트는 승격된 컴파일러로 재실행해 무회귀를 확인했다(아래 로그).

## 5. 실행

```bash
cd /research/dlm_v0.0404
bash scripts/run.sh test          # 77 ok (maru-compiler = 20261204T234524Z-28904)
./verify.sh                       # 빠른 게이트 (승격 컴파일러)
bash scripts/compiler.sh reproduce  # --self 재생 (고정점 재확인)
```

마커: `ALL-CORE-TESTS-PASSED`, `Verified: 20261204T234524Z-28904`, `V-0403-BASEMOVE-PASS`(상속).

## 6. 릴리스 후 독립 검토 정정 (0.0404-R1)

`/research/code-review-0404.md` 의 재현 결과에 따른 정정·경계. 소스 의미론은 바꾸지 않았다.

| 항목 | 원 서술 | 정정/현재 상태 |
|---|---|---|
| 매니페스트 | sources/tests 양쪽 clean | **거짓이었다**: README.md 를 매니페스트 기록 9초 뒤에 수정해 `sha256 -c` 가 FAILED, `scripts/verify_release.sh` 가 `manifests` 단계에서 exit 1. README 해시 1줄 갱신으로 해소 |
| 변경분 | 5파일 + 신규 2소스 | 실제로는 `docs/release.txt`·`capabilities.json`·매니페스트 2개·`docs/release-0404.md`·재생성된 `web_observations.l` 2개(포트만 다름, 미추적)가 추가로 다르다 |
| `fail-closed` | mismatch/exhausted = error | **검출된** 불일치에 한정. 미지 전역·미지원 형식은 `any` 로 추론되어 검사 없이 통과(`(while false 1)` 본문이 통과) |
| 런타임 계약 | 위반 시 `(invalid name reason)` | `(list T)` 원소 검사는 **깊이 64**에서 예산을 소진하고 `true`(위반 없음)를 반환한다. 65개 이상 리스트의 꼬리 위반은 통과(F2) |
| 다형 서명 | 다형 타입 변수 지원 | 본문 검사는 **unification**이므로 `(--> number A)` + `"s"` 본문이 통과하고, 이후 `(sig-check '(fpoly 1) () 'number)`·`'(pair number number)` 까지 `ok` 를 낸다(F3). 단형 서명은 정상 거부 |
| C283 상속 | (언급 없음) | `verify_release.sh` 는 `C283-LAB-GATE-FAIL`(0.0282 데이터 기대, 현재 476 axioms)로 멈춘다. 0403 에서도 동일 → 0.0284 이후 상속 부채 |
