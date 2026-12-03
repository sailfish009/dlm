# DLM 0.0291 — 증분 폐쇄: 델타 추가 + 재도출 삭제 (G5 1단계)

0.0288의 개정 루프와 0.0290의 발명 탐색은 편집마다 `l-close`를 **전체 재계산**한다.
0.0291은 커널에 증분 폐쇄를 넣고, **정확성(전체 재계산과 동일)** 과 **비용**을 함께 잰다.

```text
추가(사실/규칙) : 새 사실에서 출발하는 델타 전파(세미-나이브)
                  규칙의 각 몸체 위치를 델타와 맞추고, 나머지 몸체만 조인
삭제(사실/규칙) : EDB에서 재도출(전체 폐쇄) — 결과 동일, 비용 이득 없음(정직한 경계)
불변식          : 편집 후 dr-facts 원자 집합 == l-close(현재 EDB, 현재 규칙)
비용 척도       : l-solve 의 *steps* (전체 재계산과 같은 단위)
```

## 1. 결과 (`H-DRED-PASS`)

기준 이론: EDB 5원자 + 규칙 3개(이행 2 + pos∘neg) → 폐쇄 8원자. 편집 10회(추가 7, 삭제 3).

```text
BASE atoms=8
EDIT 1  add-fact atoms=11 inc=7   full=27 same=1
EDIT 3  add-fact atoms=17 inc=11  full=55 same=1
EDIT 4  add-rule atoms=17 inc=48  full=71 same=1
EDIT 5  del-fact atoms=11 inc=33  full=33 same=1
EDIT 8  add-rule atoms=17 inc=48  full=71 same=1
EDIT 10 del-fact atoms=16 inc=69  full=69 same=1
RETRACT2 gone=1 back=1 same=1
COST add-inc=139 add-full=399 del-inc=144 del-full=144
VERIFY same=10/10
```

- **정확성**: 10/10 편집에서 증분 결과 = 전체 재계산 결과(원자 집합 동일).
- **추가 이득**: 139 vs 399 스텝(**2.9x**). 새 사실이 닿는 몸체 위치만 조인하기 때문.
- **삭제 비용**: 144 = 144. DRed 과잉삭제 없이 EDB 재도출만 하므로 이득이 없다.
  전체 283 vs 543 스텝(1.9x) — 추가가 많은 편집 순서에서만 이득.
- **retraction**: 기준 이론에서 `pos(pest,damage)`를 지우면 `neg(pest,yield)`가 사라지고
  (`gone=1`), 되돌리면 복원된다(`back=1`). 지지 계수 없이도 재도출로 stale 0.
- **결정성**: 같은 입력 두 번 → 출력 바이트 동일. 실험 자체는 2초.

## 2. 경계(주장하지 않는 것)

- **삭제에는 증분 이득이 없다.** 지지 계수(counting TMS/JTMS)와 DRed 과잉삭제 범위 축소는
  다음 단계다. 지금은 "삭제 = 재도출"이라는 정직한 상한만 측정했다.
- 비용 단위는 `l-solve` 스텝 수다. **시간/J/메모리가 아니다.** knee 계측(0.0292)의 입력으로만 쓴다.
- 규칙 추가는 "현재 사실 전체를 델타로 한 번" 돌린다. 규칙 인덱스 기반 증분은 아니다.
- 이론 규모는 8→20원자, 규칙 3~4개. 큰 규모에서 델타 전파의 상수 비용은 미측정.
- 영속성/동시성 없음. 편집 로그는 메모리 상태로만 유지된다.

## 3. 재실행

```bash
cd /research/dlm_v0.0291
./verify.sh                                     # 약 6분 (0.0287~0.0290 + H)
# H 단독 (2초):
./maru-compiler src/maru/boot.l src/dlm/logic.l src/dlm/infer.l src/dlm/dred.l \
  experiments/dred/fixture.l experiments/dred/start.l
```

마커: `H-DRED-PASS`, `V-0291-DRED-PASS`, `V-0291-INTEGRATION-PASS`.