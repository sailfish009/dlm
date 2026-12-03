# DLM 0.0286 — Maru-native 능동 정책 학습

0.0285는 학습된 규칙을 커널에서 **실행**만 했다. 0.0286은 규칙 선택·일반화·
개정·MDL·cert를 **Maru 안에서** 수행한다. Python은 웹/원시 데이터 준비에만 쓴다.

## 추가/변경

- `src/dlm/active.l`: native rule learner.
  - `n-match/n-predict`: deny 우선, default deny.
  - `n-drop`: 예제와 모순되지 않도록 조건 제거(일반화).
  - `n-spec`: 다른 값을 추가해 반례를 배제(SPECIALIZE).
  - `n-revise`: ADD/SPECIALIZE 후보를 cert + MDL(`100×오류 + 5×크기`)로 선택.
  - `n-tent/n-near/n-novel`: 능동 질의 점수.
- `experiments/native_a1/`: `world.l`(192 요청/숨은 정책), `start.l`(active),
  `random.l`(무작위 팔).
- `src/dlm/id3.l`: categorical ID3 (실데이터 native 학습).
- `experiments/native_a1/ttt_id3.l`: Tic-Tac-Toe native ID3.

## 결과 — ABAC active (test 16, pool 176)

```text
ACTIVE  FINAL test=16/16 pool=133/176 rules=4 edits=3 l90=18
RANDOM  FINAL test=16/16 pool=171/176 rules=7 edits=7 l90=48
V-0286-NATIVE-ACTIVE-PASS (test=16/16 l90=18 < random=48)
```

- 같은 학습기·같은 120라벨 예산에서 **능동이 18라벨에 0.90 돌파**, 무작위는 48.
- test 16/16, 규칙 4개, 편집 3회. **Python 학습 호출 없음**.
- split은 12번째 요청(7 allow/9 deny)이며, Python A1의 sha256 split과 다르다.
- active의 pool 133/176은 56개 미라벨 영역의 오류다(test와 무관).

## 결과 — Tic-Tac-Toe native (경계)

```text
ID3 train=670/670 test=244/288 (0.847)
V-0286-NATIVE-TTT-PARTIAL
```

- native ID3는 0.847. Python W1b 규칙 학습기(0.979)보다 **낮다**.
- native covering 규칙(47개)은 0.63, precision-gate 규칙은 0.72로 더 나쁘다.
- 실데이터에서 Python 규칙 학습기를 대체하려면 후보 생성/일반화를 더 개선해야 한다.

## 경계

- ABAC는 합성 도메인이고, split이 Python A1과 달라 수치를 직접 비교하지 않는다.
- `n-revise`는 반례 1건당 1편집이며, cert는 첫 20라벨이다.
- native TTT 규칙 학습은 아직 Python W1b에 미달한다(ID3 0.847).
- 웹 수집은 Python만 사용하고, 이후 학습은 Maru에서 한다.

## 재실행

```bash
cd /research && ./dlm_v0.0286/verify.sh
# V-0286-NATIVE-ACTIVE-PASS
# V-0286-NATIVE-TTT-PARTIAL
# V-0286-DONE
```
