# DLM 0.0409 — 선측정: lang 기준선 + provenance 국소/전역 개정 δ

> **R1 정정 (0409 리뷰 반영, 초판 B 산출물 철회)**
> 초판의 δ 수치는 두 결함 위에 서 있었다. (a) 사실 집합이 `uint64_t` 비트마스크인데 `NAT=125` 라
> `facts >> a`(a≥64) 가 C 표준 UB 였고, x86-64 `shr` 이 시프트 수를 mod 64 로 마스킹해 **가짜 사실
> 비트**를 만들었다(`AX 15 79 4` 의 `CLAIM 79`). (b) local 팔이 provenance 라벨을 읽지 않고 구조로
> 공리를 지정해 "provenance 국소 개정"이라는 이름과 구현이 달랐다. 정정판은 사실을 `uint8_t[NAT]` 로
> 바꾸고 술어를 e/p/q/r/s 로 분리했으며, local 팔이 `off_lab` 비트에서 증인을 고른다. 아래 수치는
> 정정판 실측이다(초판: touched 1 vs 30, δ −29).

이 릴리스는 0410(정준 IR 계약)과 0411(provenance 개정 E2E) 착수 전의 **두 진입 조건**을 측정한다.
두 산출물은 서로 다른 후속 과제를 1:1 로 제어하며, 한쪽 실패가 다른 쪽을 막지 않는다.

| 산출물 | 제어 대상 | 판정 |
|---|---|---|
| A. `verify_full.sh` lang 기준선 | **0410** 진입(정준 IR + lang 복귀/복구) | **LANG-ALIVE** → 복귀 트랙 |
| B. E2 × basemove δ (shared/distinct) | **0411** 진입(국소 개정 E2E) | **δ≠0** → 착수 허용 |

## 1. A — lang 기준선: LANG-ALIVE

명령(`EXIT` 를 반드시 함께 기록한다 — verify.sh:996 이 이 줄을 검사):
```bash
bash -c 'timeout 3600 ./verify_full.sh > logs/x_lang_baseline.txt 2>&1; echo EXIT=$? >> logs/x_lang_baseline.txt'
```

```text
EXIT=0   PASS=85   FAIL=0   V- 마커 51개   소요 ≈38분 (19:29 → 20:07)
lang 구간 12마커: V-0288-XREV V-0289-SEM-EXT V-0289-GEN V-0290-INVENT V-0291-DRED
                 V-0287-CROSS-BOUNDARY V-0287..0291-INTEGRATION
```

실패 지점 0 → 0410 은 **복귀** 트랙이다(복구 작업 불필요). 이 판정은 실행 기록에 근거한다.
0406 에서 기준 로그 부재로 6ms 만에 죽어 있던 `gate_regression.sh` 를 발견한 선례가 있으므로,
"복귀 가능"을 실행 없이 적는 경로를 K5 로 막았다.

픽스처 규모 공시:

| 자산 | 규모 |
|---|---|
| `src/dlm/lang/langdata.l` | 122개 list 항목(fg-decl11 + lg-shuf-of) |
| `data/lang/lexfeat_data.l` | 어휘 **45항목**(6-튜플: word/cat/person/number/case/valence) |
| `src/dlm/lang/syntax.l` | 규칙 35줄 |
| `src/dlm/lang/sem.l` 헤더 | "458어휘 33규칙 문법(syntax_grammar)" |
| `src/dlm/lang/deep_sem.l` | **5형식**: fact(3항 `can`) / state(`<ent> is blocked`) / rule(`if..then`) / guard(`unless`) / neg(`no one can`) |

**이해–생성 비대칭 재확인**: `deep_sem.l` 의 5형식(`deep_sem.l:7-11`)에 실현(생성) 경로가 **0건**이다.
0410 의 첫 작업이 이 5형식의 표층 재생성 + 왕복 감도(RG1–RG4)다.

## 2. B — δ: 국소 개정 vs 전역 개정

`experiments/lang_delta/` — 단일 상태 레코드(공리 40개 + 가드/철회 상태 + 사실 + 영수증 + op 장부),
provenance 는 각 유도 원자에 "어느 공리로 유도됐는가"를 비트 라벨로 단다.

| 조건 | 팔 | touched | preserved | receipts | unsound | work |
|---|---|---|---|---|---|---|
| shared | **local**(provenance 증인 공리) | **1** | **2/2** | 1 | 0 | 80 |
| shared | global(blanket) | 20 | 1/2 | 2 | 0 | 80 |
| distinct | local | 1 | 2/2 | 1 | 0 | 80 |
| distinct | global | 20 | 2/2 | 1 | 0 | 80 |

- **touched δ = −19** (local 이 전역보다 19개 적게 수정: 증인 1개 vs 몸체가 p 인 공리 20개)
- **preserved δ = +1 (shared) / 0 (distinct)** — 0406 E2 경계와 일치한다. 이득은 형제 주장이 위반
  유도와 공리 형태를 공유할 때만 나온다.
- **work=80 으로 양팔 동일** → 이 픽스처에서 작업량 지표는 구분력이 없다. 측정했고 차이가 없다는
  사실을 그대로 남긴다.

## 3. C — Maru 영수증 오라클 + 변이 프로브

`src/ld_check.l` 이 C 가 방출한 상태 파일을 읽어 **독립 재계산**한다. 정정판은 **양팔 × 2조건 = 4개
상태**를 모두 검사하고, O- 비유도·영수증 집합 동등성·**touched/preserved/receipts/unsound 4필드**를
LEDGER 와 대조한다(초판은 local 상태만, 그리고 receipts/unsound 만 봤다).

```text
LD-MARU-PASS state=shared_local|shared_global|distinct_local|distinct_global
  (touched_recalc == ledger_touched, preserved_recalc == ledger_preserved, obs_after == unsound)
LD-MUTATION-REJECT drop (missing=1) | dup (dup=1)
LD-GATE-SENSITIVE-PASS delta=0 주입 변이를 게이트가 거부
```

변이 2종(영수증 삭제/중복)과 **감도 변이**(local 팔을 전역과 동일하게 만들어 δ=0 주입)를 모두
거부한다 → 오라클과 K1 게이트가 비공허하다.

## 4. K 판정

| 게이트 | 판정 | 근거 |
|---|---|---|
| K1 δ=0 → 0411 금지 | **미발동**(하드 게이트) | 조건별 수치 강제: touched δ=−19, shared preserved δ=+1, distinct 0. `delta=0` 주입 변이는 FAIL |
| K2 오라클 변이 통과 → 판정 보류 | **통과** | drop(누락)·dup(중복) 모두 FAIL 유도, 4상태 전 필드 일치 |
| K3 unsound>0 → 0411 금지 | **미발동** | 전 팔 unsound=0 |
| K4 `verify_full.sh` 수정 | **미발동** | 파일 무수정(실행만) |
| K5 실행 없이 복귀 단정 | **미발동** | 38분 실행 로그 보존 |

## 5. 후속 과제 의존성 (1:1)

```text
0409 A (LANG-ALIVE) ──► 0410 정준 IR 7종 + RG1–RG4 + deep_sem 4형식 왕복
                        · grounded(pred) 계약은 δ 와 무관하게 필요(0408 P3: 미접지 반례 164, 공허한 참 98)
0409 B (δ≠0)       ──► 0411 provenance 개정 E2E (xrev 층위 귀속 × basemove 국소 개정)
                        · 0411 은 자기 픽스처에서 δ 를 재검증해야 한다
```

한쪽이 실패해도 다른 쪽은 진행한다. δ=0 이었다면 0411 만 접고 0410 은 그대로 간다.

## 6. 경계 (주장하지 않는 것)

- δ 픽스처는 노드 5 · 공리 40 · 반례 1건이다. 규모 일반화는 미검증이며 0411 이 자기 픽스처로 재검증한다.
- preserved 이득은 shared 조건에서만 관측됐다. 0411 의 E2E 문장 집합은 shared/distinct 를 모두 포함해야
  한다. 이 표를 그대로 물려받으면 조건 하나만 재는 셈이 된다.
- 정정판에서도 `work` 는 `2 × nax` 로 양팔 동일하다(`closure()` 가 매 호출마다 전 공리를 순회).
  작업량 차이를 측정하려면 데이터 확장 + 영향권 증분 재계산(DRed/provenance 역인덱스)이 필요하다.
- 초판 B 수치는 UB 와 provenance 미사용 때문에 **철회**되었다. 이 문서의 수치는 정정판 실측이며,
  UBSan(`-fsanitize=undefined`) 실행에서 `runtime error` 0건을 확인했다. 작업량 이득을 주장하려면 반례 수와 공리 수를 키운 별도
  픽스처가 필요하다.
- lang 기준선은 `verify_full.sh` 전체(0.0287–0.0310) 실행 결과이며, `verify.sh` 주 게이트에는 넣지 않았다
  (38분). S0409 는 δ 하네스만 매 실행 검사한다.

## 7. 실행

```bash
cd /research/dlm_v0.0409
bash experiments/lang_delta/run.sh          # δ + 오라클 + 변이 + 감도, 약 1초
./verify.sh                                  # S0409 섹션 포함
# lang 기준선(38분) 재확인 시 EXIT 를 함께 기록:
#   bash -c 'timeout 3600 ./verify_full.sh > logs/x_lang_baseline.txt 2>&1; echo EXIT=$? >> logs/x_lang_baseline.txt'
```

마커: `LD-SUBSTRATE-PASS`, `LD-K1`, `LD-MARU-PASS`, `LD-MUTATION-REJECT`, `V-0409-PROBE`.
아티팩트: `experiments/lang_delta/out/*.txt`, `logs/x_lang_baseline.txt`.
## 8. R1 결함 목록과 조치 (감사 추적)

| 지적 | 확인 방법 | 조치 |
|---|---|---|
| C1 `facts >> a` (a≥64) UB, distinct global preserved=2/2 가 UB 산물 | `clang -fsanitize=undefined` → `shift exponent 64 is too large` | `uint8_t facts[NAT]` 로 교체, UBSan 재실행 `runtime error` **0건** |
| C2 local 팔이 provenance 미사용, 비교 축 혼재(1쌍 vs 3술어×10쌍) | `delta.c` 의 `arm==0` 블록이 `off_lab` 을 읽지 않음 | local 이 `off_lab` 비트에서 `head == off_atom` 인 공리만 선택. 술어를 e/p/q/r/s 로 분리해 distinct 가 몸체 `e` 로 진짜 비공유 |
| M1 오라클이 global 팔 미검증, 필드 검증 누락 | `--emit` 이 local 만 방출 | 양팔 × 2조건 4상태 방출, `touched/preserved/receipts/unsound/obs_after` 재계산 대조 |
| M2 K1 미강제, 요약에 하드코딩 수치 | `run.sh` awk 가 K3 만 검사 | 조건별 수치 게이트(`L<G`, shared preserved_delta>0) + `delta=0` 주입 감도 프로브. 요약은 실측 출력에서 추출 |
| m1 재실행 명령이 `EXIT=0` 을 만들지 않음 | `verify_full.sh` 는 `V-0287-DONE` 으로 끝남 | 명령을 `bash -c '... ; echo EXIT=$? >> log'` 로 고정, `run_all.sh` 도 EXIT 를 검사 |
| m3 `deep_sem` 5형식 표기 누락, 잔여물 | `deep_sem.l:7-11` 에 `state (<ent> is blocked)` 존재 | 5형식으로 정정, 미사용 `bin/delta` 제거 |
| **C3 (2차 감사)** 오라클 폐포가 **Maru 참 판정 트랩**에 걸려 미유도 몸체에서 헤드를 오도출 | `(if 0 "T" "F")` → **T** 실측. 구 코드 `(if (if (= b h) 1 (if (= 1 (ld-member b ld-known)) 1 0)) ...)` 는 조건식이 0 일 때도 참 분기를 실행 | 사실을 `(FACT a)` 로 방출하고 `ld-known` 을 FACT 로 초기화, 조건을 `(= 1 knownb)` 로 명시 비교. `src/truthy_probe.l` 로 구/신 차이를 상시 출력(`LD-TRUTHY-GUARD-PASS`) |
| **C4 (2차 감사)** `ld-count-preserved` 가 C 가 방출한 before/after 필드를 그대로 합산 | 오라클 독립성 결여 | `pre`/`rules` 폐포를 `ld-derivable?` 로 다시 계산해 보존 수 산출 |

2차 감사(C3·C4) 후 재확인: 오라클은 FACT 로 사실을 초기화하고, 조건을 `(= 1 ..)` 로만 분기하며,
보존 수를 독립 재계산한다. 4상태 전 필드 일치, 변이 2종 + 감도 + 참-판정 트랩 프로브 전부 통과.

정정 후 판정: **B 산출물 유효**. touched δ=−19, shared preserved δ=+1, distinct 0, unsound 0,
오라클 4상태 전 필드 일치, 변이 2종 + 감도 변이 거부.
