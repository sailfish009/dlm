# DLM 0.0302 — Stage 4: Backprop 해체 (이중 채널 신용 할당)

0.0035(holonomy)와 0.0275(EML)가 보였듯 연역학습에는 성격이 다른 두 신호가 있다.
0.0302는 그중 **연속 제안 채널**만 떼어, 표준 역전파 없이 커널 라벨로 제안기 가중치를
얻을 수 있는지 6팔로 비교한다.

```text
인스턴스 12개(참 규칙 상이) · 5 시드(셔플 split 10/2) · 후보 1,200
특징: pos매치, neg매치, exc1, exc2, 차수
라벨: 후보 규칙의 train 오류 0 여부(커널 등가 검사)
팔: random / static(pos-neg) / oracle(pos-2neg) / backprop(SGD) /
    local(닫힌 해 ridge) / eml(margin 1특징 로지스틱)
```

## 1. 결과 (`S5-BACKPROP-PASS`)

| 팔 | top-1 | top-5 | 학습 wall |
|---|---|---|---|
| random | 0.00 | 0.10 | – |
| static (pos-neg) | 1.00 | 1.00 | 0 |
| oracle (pos-2neg) | 1.00 | 1.00 | 0 |
| backprop | 1.00 | 1.00 | **0.0869 s** |
| local (닫힌 해) | 1.00 | 1.00 | **0.0004 s** |
| eml | 1.00 | 1.00 | 0.0613 s |

- **천장**: 참 규칙이 motif 매치를 최대화하는 과제라 static/oracle/backprop/local/eml이 모두
  1.00. **학습 이득은 이 과제에서 확인되지 않는다**(Stage 2와 같은 방향).
- **비용**: 닫힌 해(local)가 표준 SGD와 동일 정확도를 **217x 저렴한 학습 비용**으로 달성.
  "0-backprop으로 충분하다"는 비용 측면의 양성 증거.
- **random은 실패**(0.00) — 라벨이 실제로 쓰인다는 통제.
- 5 시드 top-1/top-5 동일(결정성), wall만 변동.

## 2. 판정

- "Local-Credit > Static-Prior 유의"라는 **강한 주장은 이 과제에서 반증**된다(둘 다 천장).
- 대신 "동일 정확도를 0-backprop 닫힌 해로 217x 싸게 얻는다"는 **비용 주장은 성립**.
- Stage 4의 진짜 판별에는 **모호성/노이즈가 있는 인스턴스**(static이 틀리는 과제)가 필요하다.
  현재 REL-SCALE v1은 motif 점수에 너무 유리하다.

## 3. 경계

- held-out 2 인스턴스 × 5 시드 = 10 평가(참 규칙 2종). 통계적 유의성 주장 불가.
- static은 의도적으로 약한 prior(pos-neg)인데도 천장 → 과제 난이도 부족.
- local은 ridge 닫힌 해이며, "국소 대조 규칙"의 온라인 버전은 아직 아니다.
- eml은 margin 1특징 로지스틱 대리이며 실제 EML 적합기는 아니다.
- 학습 wall은 Python/numpy 기준. 커널·증명 비용은 제외.

## 4. 재실행

```bash
cd /research/dlm_v0.0302
./verify.sh                 # 약 13.8분 (A~S4 + S5)
python3 tools/stage4.py     # 6초
```

마커: `S5-BACKPROP-PASS`, `V-0302-BACKPROP-PASS`, `V-0302-INTEGRATION-PASS`.
