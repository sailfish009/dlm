# DLM 0.0277 — EML 신뢰도를 제안 루프에 연결했을 때: 순위는 바뀌지 않는다

0.0276의 결과(축적 법칙은 EML로 압축됨)를 학습 루프에 넣었습니다. 이 버전의 질문은
"EML 신뢰도가 **제안 순서**를 바꾸는가"입니다. 답은 **아니오**이고, 이유가 구조적입니다.

## 루프

```text
축적된 사실(closure support) → 규칙별 신뢰도 곡선 → 후보 순위 → 커밋 → 커널(폐포) 채택/거부
```

세 우선순위를 비교했습니다(같은 후보 수·같은 예산 4, 세계 80개).

```text
support : 몸체 지지율 (커널 계산, 학습 없음)
eml     : support → P(최적 경로 위) 곡선을 EML로 적합해 예측 (4항)
random  : 고정 난수 순열 (동일 후보 수 통제)
```

목표 원자는 사슬 1←0, 2←1, 3←2 로만 도달합니다(잡음 규칙은 목표 원자를 만들지 못함).

## 결과

```text
POOL  24 support:succ=1.000,steps=3.00,adopt=1.000 eml:succ=1.000,steps=3.00,adopt=1.000 random:succ=0.000,steps=4.00,adopt=0.034
POOL 120 support:succ=1.000,steps=3.00,adopt=1.000 eml:succ=1.000,steps=3.00,adopt=1.000 random:succ=0.000,steps=4.00,adopt=0.034
```

## 판정

1. **순서는 결정적입니다.** support/eml은 목표를 3스텝에 도달(채택률 1.000), random은
   0.000(채택률 0.034). 이 fixture에서 후보 순위가 성공을 좌우합니다.
2. **EML 신뢰도는 순위를 그대로 재현합니다.** 세 지표가 support와 **정확히 동일**합니다.
   이유는 구조적입니다: 신뢰도를 *단일 특징(support)의 단조 함수*로 적합하면 EML 근사도
   단조이므로 정렬이 보존됩니다. 즉 **EML은 자기가 적합한 특징의 순위를 바꿀 수 없습니다.**
3. **사전등록 예측은 부분 반박되었습니다.** "큰 후보 폭에서만 eml > random"을 예측했지만,
   실제로 eml은 24에서도 random을 압도했고(＝support와 동일) support를 이기지는 못했습니다.
   이 반박을 문서에 남깁니다.

## 그러면 EML이 순위에 기여하려면

**단일 특징의 함수가 아니라 다특징 법칙**을 적합해야 합니다.

```text
현재:  conf = f(support)            → support 순위의 단조 변환 (무의미)
다음:  conf = f(support, cost, 남은깊이, 위반이력)  → support가 구분하지 못하는 후보를 구분
```

이때만 압축이 **새 순위**를 만들 수 있습니다. 그리고 그 경우에도 채택은 커널이 결정합니다
(사실 허가 여부는 폐포).

## 게이트 (`verify_eml0277.sh` → `V0277-EMLPROPOSAL-PASS`)

```text
FINGERPRINT   EML 원본 해시 고정
DETERMINISM   두 실행 동일
PROPOSAL      support == eml (세 지표 정확 일치) 강제, random 채택률이 0.5 이상 낮을 것
DOC           "순위를 그대로" 주장이 문서에 있어야 통과
V0277-EMLPROPOSAL-PASS
```

## 경계

- 세계 1종(사슬 3단계 목표), 후보 폭 2조건, 예산 4입니다.
- EML 곡선은 `P(on optimal path | support)`를 support 0.1 간격 버킷 3개로 적합했습니다.
  버킷이 3개뿐이라 EML 4항은 과적합 여지가 있습니다(순위 동일성에는 영향 없음).
