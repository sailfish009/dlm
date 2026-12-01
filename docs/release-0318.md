# DLM 0.0318 — 게이트 원칙 적용 + 야간 전체 회귀 (deductive-invention-iter17 마감)

0.0315~0.0317의 세 실험을 야간 전체 회귀에 묶고, 이전에 낮췄던 A2b 임계를 **원복**해
"임계 하향 금지" 원칙을 적용했다.

## 1. 게이트 원칙 (`A2B-CIRCUIT-PASS`)

기존: A2b FFN 임계를 0.20 → 0.15로 낮춤 (관측 분산 때문에). 0.0318은 이를 되돌리고 **시드 5,
중앙값 기준**으로 바꿨다.

```text
A2b seeds=5  base median 1.000 [0.99–1.00]
             ALL_HEADS median 0.490 [0.47–0.50]
             FFN median 0.233 [0.18–0.28]   ← 임계 0.20 (하향 없음)
             개별 헤드 최대 0.02–0.05
             ID-MLP 통제 0.51
```

- 임계는 원래 값(FFN 0.20, ALL_HEADS 0.30)으로 복구. 분산은 **min–max로 보고**하고 게이트는
  중앙값에 건다.
- 시드 5 · 5,000스텝 × 5 = 약 11분. 야간 회귀에 포함.

## 2. 야간 전체 회귀 (`V-0311-NIGHTLY-PASS`, 52m41, exit 0)

```text
빠른 게이트(2m05): TD1/TD2/TD3/TD4/TD5/TD6 + Maru + integrate
전체 회귀(0.0304~0.0310): A~S6 + A1/A2/A2b + B1/B2/B3 + 통합
마커: V-0304-NONCEILING-PASS … V-0310-INTEGRATE-PASS, V-0317-TD6-PASS, V-0311-NIGHTLY-PASS
```

## 3. 루프 결론 (deductive-invention-iter17)

| 실험 | 결과 | 판정 |
|---|---|---|
| E1 컴파일 | 트리 열거 충돌 0(학습 신호 없음); 차단절 학습 22x이나 이론 위반·전이 70/120; 대칭 정리만 전이(1 vs 10,078, 5,040 복원) | **이론 수준 정리만 컴파일**. 런 내 가속은 컴파일 아님 |
| E2 발명 | tagged 은닉, 2,232 공식 중 A/B/D 일치 4개, 4/4 C 전이; edge-only는 자동동형으로 불가; 외연·guard C=0 | **관계 구조 발명·전이 성립** (후보 유일성은 미확립) |
| E3 단일 전이 | 모드 파라미터 없는 `solve(assumptions)`가 extend/prove/compile/revise 수행; support가 해소 결정 | **과제-모드 dispatch 제거**. 단일 수식은 아님(4갈래) |

## 4. 경계

- E1 대칭 이득은 대칭이 큰 이론(전순서)에 한정.
- E2는 관측된 음성 사실을 참조하고 후보 4개가 모두 전이 → 개념 유일성 미확립.
- E3 support는 1UIP 근사이며, revise는 공식 열거 하위 절차를 호출.
- 전부 합성·소규모. 실데이터/대규모 아님.

## 5. 재실행

```bash
cd /research/dlm_v0.0318
./verify.sh            # 2m05 (빠른 게이트)
./verify_nightly.sh    # 52m41 (전체 회귀 + A2b 5시드 중앙값)
```

마커: `A2B-CIRCUIT-PASS`, `V-0311-NIGHTLY-PASS`.
