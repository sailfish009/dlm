# DLM 0.0285 — 정책/규칙 실행 커널 + W1 실데이터 연결

0.0284의 커널을 **학습된 규칙 실행**으로 확장했습니다. 새 `src/dlm/policy.l`은
W1에서 학습한 다조건 규칙을 30-슬롯 `rec` 사실 위에서 실행하고, 규칙 철회를
증명 테이블에서 재계산합니다.

## 무엇을 바꿨나

- `src/dlm/policy.l`: `p-facts`, `p-pred`, `p-len` + 규칙 spec 해석.
- `experiments/policy_w1/`: `build.py`(W1 → probe), `start.l`(커널 실행), `run.py`(대조).
- `verify.sh`: W1 커널 재현 게이트.
- VERSION 0.0284 → **0.0285**.

## 결과 (breast cancer, test 171)

```text
W1-MARU n=171 tp=64 fp=11 fn=0 tn=96 acc=0.9357
NECESSITY 10 4 2 0 1 1 1 agree=1.000
V-0285-W1-MARU-PASS
```

- Python W1 규칙(7개)과 Maru 커널 예측 **agree 1.000**.
- 정확도 0.9357은 `logs/w1.json`의 Python 값과 일치.
- 규칙 1개 제거 시 예측 변화 수가 Python과 **완전 일치**(10/4/2/0/1/1/1).
- 30-슬롯 사실은 문자열 상수로 인코딩해야 한다(숫자 상수는 커널 unification에서
  매칭되지 않음 — Maru 경계).

## 두 번째 데이터 — Tic-Tac-Toe(958)

```text
RULES 9 conds=27 cov=0.347 acc=0.979 p=0.970 r=0.970
BASE L0=0.653 STUMP=0.688 TREE3=0.722 TREE4=0.767 TREEN=0.941
V-W1B-RULES-PASS
W1B-MARU n=288 tp=97 fp=3 fn=3 tn=185 acc=0.9792
NECESSITY 11 14 5 7 11 14 16 16 3 agree=1.000
V-0285-W1B-MARU-PASS
```

- breast cancer(W1)는 stump와 1.2pp 차이였지만, Tic-Tac-Toe(W1b)에서는
  stump +29.1pp, tree4 +21.2pp, tree(None) +3.8pp로 다조건 규칙의 이점이 분명하다.
- 두 데이터 모두 커널 예측/철회가 Python과 완전 일치한다.

## 경계

- **학습은 아직 Python**(`active_policy_v0.0001/experiments/w1_rules.py`)이다.
  0.0285는 학습된 규칙의 실행·철회·계측을 커널에 올린 첫 단계다.
- 능동 질의 루프와 TMS 증분 갱신은 0.0285에 아직 이식되지 않았다.
- 규칙 수는 W1 7, W1b 9로 사전 기준(≥20) 미달이다(정확도 기준은 통과).
- W1b tree(None) 0.941은 규칙 0.979에 근접하지만 과적합 모델이다.

## 재실행

```bash
cd /research && ./dlm_v0.0285/verify.sh
# W1-MARU ... acc=0.9357
# NECESSITY ...
# V-0285-W1-MARU-PASS
# V-0285-DONE
```
