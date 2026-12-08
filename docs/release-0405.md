# DLM 0.0405 — 0404 감사 대응: 타입 계층 fail-open 수정 + 매니페스트 게이트 + 레거시 은퇴

대상 감사: `/research/code-review-0404.md`. 0404 트리 무변경 보존(고정점 기록 유지).
F2·F3는 `src/maru/source/signature.l` 소스 변경이므로 rebuild → verify → promote를 다시 탔다.

## 1. 수용시험 이행

| # | 감사 지적 | 수정 | 행동 검증 (전부 maru-seed + 승격 이미지 양쪽) |
|---|---|---|---|
| F1 | 매니페스트가 README 수정 전에 기록되어 "clean" 보고가 거짓 | (a) 매니페스트 재생성을 **모든 편집의 마지막**에 수행 (b) `verify.sh`와 `verify_release.sh`에 **sha256 + mtime 순서 게이트** 추가: 커버 파일·README·release-040*.md가 매니페스트보다 새로우면 FAIL | 게이트가 stale mtime을 실제로 거부하는지 프로브(아래 §3) |
| F2 | `sig-rt-list?` 깊이 64 예산 소진 시 `true` (fail-open) | 반복문 기반 `sig-rt-list-check` + 3치 결과(`()`/`mismatch`/`(too-deep N)`). 기본 예산 `*sig-rt-budget*`=10000, 소진 시 **`(invalid name (too-deep N))`** — 결코 참을 반환하지 않음 | 꼬리 문자열 리스트 n=40·66·200 전부 `(invalid … (invalid arg 0 (list number)))`, 정상 200 통과; 예산 10 축소 시 `(invalid len1 (too-deep 10))` |
| F3 | 다형 서명 본문 검사가 unification → `(--> number A)` + `"s"` 통과, 소비 지점 검사 무력화 | `define-typed` 본문 검사에서 선언 타입 변수를 **`(skolem A)` 리지드 상수로 동결**. 치환 불가·서로 다른 skolem끼리 통일 불가. 등록·소비 지점은 기존대로 freshening(인스턴스화) | `fpoly`(number→A, "s")·`badswap`(A B→A, y 반환)·`badcons`(list A→list A, 숫자 cons) 전부 전개 시 exit 18. 정상 다형 `id-poly`/`head-poly`/`copy-poly` 통과 + 호출부 인스턴스화 확인 |
| F4 | "fail-closed" 표기가 범위 초과 | 헤더를 "fail-closed **over the checked applicative core**; unknown globals and unsupported forms infer any"로 정정 | 문서 라벨과 코드 경계 일치 |
| 상속 | C283 게이트가 0.0284 코퍼스(AXIOMS 476)에서 262를 요구 | `verify_release.sh`에서 **C280·C281·C283 은퇴**(0.0284 재설계에 의해 대체됨을 주석 명시). 현행 게이트 C284(`V0284-CORPUS2-PASS`)·C282 유지 | C284·C282 단독 실행 exit 0 재확인 |

## 2. 수정 중 발견한 추가 결함 1건 (감사 미지적, 자가 발견)

**sig-fresh가 반복 타입 변수의 공유를 잃게 만들고 있었다**: 0404의 `sig-fresh1`은 각 출현을 독립
fresh 변수로 바꾸어 `cons: (fn (A (list A)) (list A))`가 `(fn (T1 (list T2)) (list T3))`로
풀렸다. 결과: `(cons 1 (cons "a" ()))`가 `(list number)`로 통과(원소 혼합 미검출).
0405는 freshening에 **rename-map**을 도입해 같은 선언 변수는 같은 fresh 변수로 사상한다.
프로브: 혼합 cons → `(mismatch (list number) (list string))`, 동질 cons → `(ok (list number))`.
이 결함은 F3 수정(skolem화)만으로는 잡히지 않는 소비 지점 결함이었다.

부수 정정: `sig-datum-type`/빈 본문이 `'(list any)` 대신 `(list T-fresh)`를 반환하도록 해
빈 리스트 `()`가 임의 원소 타입과 통일되게 했다(다형 `copy-poly`의 기저 사례에 필요).
`let` 초기화 판정에서 `0`/`()` 초기값이 미초기화로 오인되던 조건도 수정.

## 3. 게이트 보강

- `verify.sh` 신규 섹션 S0405 (`V-0405-SIG-MANIFEST-PASS`):
  core 회귀(81 ok) + F3 음성 프로브 4종(fpoly/badswap/badcons/badmono, 전개 시 거부 필수)
  + 매니페스트 sha256/mtime 게이트.
- `verify_release.sh`: 매니페스트 단계에 mtime 순서 검사 추가, C280/281/283 은퇴.
- 매니페스트 mtime 게이트 자체의 비공허성 프로브: 커버 파일 touch → 게이트 FAIL 확인 후 원복.

## 4. 자기호스팅 (0404와 동일 파이프라인 재이행)

```text
scripts/compiler.sh rebuild   → <ID> (ordinary seed, signature.l 변경 임베딩)
scripts/compiler.sh verify ID → 전 실험 스위트 + --self 2세대 LLVM/스트립 고정점
scripts/compiler.sh promote ID
./verify.sh                   → 50 V- (49 + V-0405-SIG-MANIFEST-PASS)
```

결과는 `docs/release.txt`·`runtime/releases/<ID>/`·`/research/review-0405-evidence/` 참조.

## 5. 경계 (주장하지 않는 것)

- 시그니처 검사는 적용 코어 한정이며 전체 이미지 타입체크·건전성 증명이 아니다(F4 라벨).
- 런타임 계약은 기본 10000 원소까지 검사하고 초과 시 too-deep로 **실패**한다(무한 리스트는
  검사 불가가 아니라 검사 포기로 보고된다).
- 은퇴한 C280/281/283의 음성 결과 기록은 docs/release-028x.md에 보존된다(게이트만 은퇴).
- 0404 감사 F5(변경 집계 누락)는 이 문서의 변경 목록으로 갈음한다:
  signature.l·core-tests.l·verify.sh·verify_release.sh·README·VERSION·capabilities.json·
  docs/release.txt·이 문서·매니페스트 2개.
