# DLM 0.0401 — 감사 대응: **계측 라벨링 수정 (F1–F8)**

대상 감사: `/research/code-review-0400.md` (증거 `/research/review-0400-evidence/`).
0.0400 트리는 무변경 보존. 모든 수정은 이 폴더(0.0401)에만 있다.

## 1. 수용시험 이행 (감사 §10对照)

| # | 수용시험 | 이행 | 행동 검증 |
|---|---|---|---|
| 1 | BFS 팔 실체화 + 카운터 게이트 | `amort.l`에 `am-bfs-reach` 팔(질의당 1회, 카운터 증가), `am-compose`에 표구성 카운터. 게이트는 awk로 카운터를 파싱해 `baseline_bfs==q`, `amort_bfs==0`, `table_builds<baseline_bfs` 등 수치 관계 검사 | 카운터 증가 제거 변조 → 게이트 exit 1 |
| 2 | C 항진 제거 | `amort.c`: BFS vs 독립 불리언 이중화 상호검증 + `--verify` 픽스처 재계산 | 300정답 전부 반전 → `AMORT-C-VERIFY-FAIL` (게이트 내장 변이). BFS 차단무시 변이 → `AMORT-C-FAIL` 250/300 |
| 3 | 질의 다양성 ≥250/300 | N=20 그래프, 전단사 사상 `(131k+17) mod 400` → **unique=300** (양성 68/음성 232). 게이트가 unique 출력·검사 | 독립 오라클 recount unique=300 |
| 4 | 원장 계측화 + assumed 라벨 + 승격 조건 | 이론 상수표 `labels=assumed`; `schema.c` SCHEMA-OPS(실제 술어 평가 수)를 `--measured`로 주입(unit=optest, match=1만 가정 명시); 항진 disjunction 제거 → 기울기>0 AND 말단>0; saved≤0 음성대조 2종 | 음성대조 promote=0/0; 계측표 net 변조 → Maru PARITY-FAIL |
| 5 | T3 라벨 정정 + Maru ≥496쌍 | C-self 대조에 `labels=C-self-vs-C-BFS` 명시; Maru 대조 20 → 496 → **순서쌍 992 전체(도달불가 496 포함)**. 후속 프로브: a<b-only 픽스처는 도달불가 쌍 0개라 항상-참 구현이 2480/2480 통과(재현됨) → 음수커버리지 게이트 추가(fixture 내 -1 ≥496) | 항상-참 변조 → 2480/4960 FAIL; Maru never-(-1) 변조 → 496 bad PARITY-FAIL; 거리 1건 변조 → FAIL |
| 6 | 정책 grep 팔 앵커 | 근본 원인 수정: 오라클 무한도달 → **≤6홉 도달**(과제 의미론 일치), 양팔 160/160. grep을 `held-in LIFO ... ok=160/160 | policy ... ok=160/160`으로 앵커 | 오라클을 무한도달로 되돌리면 159/160 → 게이트 exit 1 |
| 7 | wall-clock 프로토콜 | pledger 5회 반복 중앙값(ms), min/med/max 출하, 시드 고정. 게이트가 중앙값 부호 재검사(randdag+, grid−, tree−). **chain 부호 주장 철회**(|net|<1ms 잡음) | 위조 grid 양수 중앙값 → 게이트 exit 1 |
| 8 | torch-free 증명 강화 | 소스 grep + 전 네이티브 바이너리 `ldd`(torch/numpy/python/cuda 무링크) + **독극물 python shim**(PATH 선두, 호출 시 표식+exit 97, 마지막 줄까지 검사). PDB 변이를 awk로 재작성 → 게이트 경로 Python 0 | 몰래 넣은 `python3 -c` 호출 → ND-PYTHON-GATE-FAIL exit 1 |

추가: SCISSORS 게이트를 리터럴 속도 grep(`speedup=8[0-9]`)에서 수치 임계값(n=256 speedup>30, n≥128 both=1)으로
교체 — wall 변동으로 게이트가 우연히 깨지는 일 제거. 문서는 범위만 인용.

## 2. 감사 자체에 대한 정정 1건 (F7 단위)

감사는 "로그 net이 초 단위, README ms 표기가 1000배 오류"라고 했으나, `policy_ledger.c`의 `ms()`는
`(sec)*1e3 + (nsec)/1e6` 을 반환하는 **밀리초** 함수다(소스 확인 + 전체 바이너리 wall 0.015s와 정합).
README의 ms 표기는 단위상 옳았다. 실제 결함은 **단일 실행 표본**과 **chain 부호 불안정**(5회 재실행 중
1회 음수 전환 관측)이며, 중앙값 프로토콜과 부호 주장 철회로 수정했다.

## 3. 유지된 것 (감사가 통과시킨 규율)

- 변이 거부 비공허성, `check.l` 실제 재계산, O0/O2/O3 바이트 동일, 음성 결과 7종 머리표 노출 — 전부 유지.
- 정책 헤드라인 수치(65.0% / 9.4%)는 오라클 의미론 수정 후에도 동일(오답 1건은 채점 오류였음).
- Maru 패리티는 이제 amort 양팔 300/300 + semiring 496/496 + 원장 가정표 9행·계측표 3행.

## 4. 실행

```bash
cd /research/dlm_v0.0401
bash experiments/nativeded/run.sh   # ~27s, NATIVEDED-PASS
./verify.sh                          # fast gate
```

마커: `ND-AMORT-PASS`(measured), `ND-AMORT-ALLFLIP-PASS`, `ND-LEDGER-PASS`(assumed+measured),
`ND-SEMIRING-PASS`(496), `ND-PLEDGER-PARTIAL`(median5), `ND-TORCH-FREE-PASS`(ldd+shim), `V-0374-ND-PASS`.

## 5. 도구 선택 기준 (사용자 확정, 0402부터 적용)

**"무엇을 주장하는가"가 도구를 결정한다. 도구는 기질(substrate) 주장에 붙고, 메커니즘 발견에는 붙지 않는다.**

| 주장 | 필요한 것 |
|---|---|
| 메커니즘 X 존재/우월 | 독립 오라클 + held-out + 널모델 (IR/Maru/MLIR 불필요) |
| torch/float 없이 네이티브 구현 가능 | Maru |
| 최적화 불변·이식 가능 | LLVM IR (O0/O2/O3 동일, ldd) |
| IR 위 rewrite/pass 합성 | MLIR형 pass 모델 (모양만 차용, 업스트림 의존 없음 — 0081 교훈) |
| 비용이 결정적 | IR/계측 카운터 |

적용: 0401 원장은 이미 계측 op 카운트(unit=optest)를 쓰므로 IR 불필요. `llvm-mca`(23.1.5, 로컬 확인)는
생성 코드 비용을 주장할 때만 도입 후보. 0402 탐색적 보조정리 선택은 **메커니즘 주장**이므로
항(term) rewrite + Maru op 카운터 + 독립 오라클/held-out/널모델(무작위 선택·스크램블 대조)로 설계하고,
Maru는 제2구현 검사기 역할만 한다. MLIR형 dialect는 보조정리가 IR rewrite로 승격되는 단계에서만 검토.

## 6. 정직한 경계 (새로 명시)

- 원장 계측 팔의 `match=1`은 아직 가정이다(매칭 오버헤드 계측 미구현). 라벨에 명시했다.
- `policy2.c`의 OOD acc는 LIFO 자기대조다(감사 F5와 동형). 이번 버전では 미수정 — 다음 후보.
- pledger 중앙값도 ms 수준 잡음을 완전히 제거하지 못한다. chain처럼 |net|이 잡음 이하인 도메인은
  부호를 주장하지 않는 것이 프로토콜이다.
