# DLM 0.0342 — NAF 절벽 최종: clamp 복구 + shallow=0 + MERGE

0.0333의 NaN(클램프 누락)과 0.0323의 비-절벽(9 생존)을 모두 고친 최종 판정.

```text
수정: soft_closure에서 (R@D@A).clamp(max=1.0), 학습 중 assert isfinite(loss)
절벽: 도메인 풀 40에서 greedy로 (1,2)-리터럴 생존 교집합 = 0 (5 도메인)
연속: 26 게이트 + soft closure + 스냅 (검증 호출)
빔: 예산 64 (폭 8)
```

## 1. 결과 (`NAFF-MERGE-PASS`)

```text
pool=40 chosen=5 shallow_survivors=0     ← 진짜 절벽
연속: calls=1, hit=(1,4,15,18,19,20,21,22,24,25) [10 리터럴], 전이 1
빔:   calls=64, hit=None, 전이 0
판정: MERGE (연속이 찾고 전이, 빔 실패)
loss finite: 매 스텝 assert 통과
```

- **진짜 절벽에서 MERGE**: shallow(≤2)-일치 후보가 0이므로 빔은 깊이 3에 도달해야 하지만 예산
  64(깊이1 26 + 깊이2 38)로 실패. 연속 팔은 1회 검증으로 일치 개념을 찾아 held-out에 전이.
- **자동 미분 복구 효과**: 0.0333은 클램프 누락으로 neg loss=NaN이었고, 이번에는 isfinite assert로
  이를 차단한 뒤 학습이 정상화됐다.
- **정직**: 발견된 개념은 **10 리터럴**로, 최소 P*(3 리터럴)가 아니다. "일치하는 개념을 찾았다"이지
  "최소 개념을 찾았다"가 아니다. 스냅이 우연히 일치 조합에 떨어진 것일 수 있다(재현성 1회 확인).

## 2. 의미 (원래 주제 기준)

- 비단조 결합 절벽(shallow=0)에서 **연속 완화 + 스냅이 심볼릭 빔을 이긴다**(1 vs 64 검증 호출).
  단, 총 wall-time(5.2s)은 빔(수 ms)보다 크다 — "검증 호출 절감"이지 총비용 우위는 아니다.
- 0.0323/0.0333의 FILTERING_ONLY는 (a) 절벽 아님(9 생존), (b) NaN 학습 중단의 산물이었다.

## 3. 경계

- 도메인 5개, n=5, 후보 ≤3 리터럴 공간(26 리터럴). 연속은 26 게이트 Adam 500스텝.
- MERGE는 1회 실행이며 시드/스냅 재현성은 별도 확인 필요.
- 10-리터럴 개념의 일반화(다른 held-out)는 1개 도메인만 확인.

## 4. 실행

```bash
cd /research/dlm_v0.0342
./verify.sh                # NAFF + 기존
python3 tools/naf_final.py # 5.2s
```

마커: `NAFF-MERGE-PASS`, `V-0342-NAFF-MERGE`.
