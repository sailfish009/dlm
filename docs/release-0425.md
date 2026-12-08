# DLM 0.0425 — C축 route 후보 랭킹 (sparse routing 최소 실험)

사전 등록: `/research/dlm-basis-prereg-0424.md` §3 (측정 전 고정, 0425 에서 그대로 적용).

## 1. 설계

- 태스크: 방향 그래프(N=16, 밀도 10%) 위 `reach` 폐포. 6단계, 각 단계 후보 간선 8개 중 하나를 골라 폐포를 키운다.
- 라벨: 그 간선을 추가했을 때 새로 생기는 도달 쌍 수(커널 BFS).
- 특징 5: outdeg(x), indeg(y), 2-hop 경로 존재, 역방향 간선 존재, 후보 순번.
- 학습 5세계(시드 71–75), 평가 5세계(81–85), 정수 대각 LSQ(4096 scale), scramble = 라벨 순열.
- 학습 전진은 oracle(최대 이득)로 한다(탐색 조건 고정).

## 2. 측정

| 팔 | 누적 이득 |
|---|---|
| learned | 52 |
| static (열거 순서) | **202** |
| rand | 200 |
| scramble | 60 |
| oracle | 748 |

`RT-ARM learned=52 static=202 rand=200 scramble=60 oracle=748`

**C1 기각**: learned 52 는 static 202·rand 200·scramble 60 을 모두 이기지 못한다.
해석(가설): 도달 이득은 2-hop 존재·역방향 간선 같은 국소 특징으로 예측되지 않고, 정적 열거 순서가
이 픽스처에서 이미 강한 편향을 담고 있다.

## 3. 오라클

- Maru 재계산: 방출한 16×16 인접 행에서 BFS 로 도달 쌍 수를 다시 계산 → C 108 = Maru 108 (`RT-PARITY-PASS`).
- 변이 2종: 기대 수 +1, 첫 행 간선 제거 → 각각 `RT-PARITY-FAIL`.

## 4. §K 판정

| 주장 | 판정 | 근거 |
|---|---|---|
| 5특징 선형 랭커가 정적 순서를 이긴다 (C1) | **기각** | `RT-ARM learned=52 static=202 rand=200` |
| 선형 랭커가 무작위보다 낫다 | **기각** | 52 < 200 |
| 최소 route 랭커의 추론은 네이티브 재현 가능 | **채택** | `RT-PARITY-PASS`, 변이 2종 거부 |

## 5. 경계

- N=16·10% 밀도·6단계·K=8 단일 픽스처다. 규모·밀도 일반화는 미검증.
- 라벨은 "즉시 도달 이득"이며 다단계 계획 이득이 아니다.
- 학습 전진을 oracle 로 고정했으므로, 나쁜 상태를 스스로 벗어나는 능력은 측정하지 않았다.

## 6. 검증 기록

- `./verify.sh`: exit **0**, wall=**928s**, V- 줄 **74**개 중 PASS **72**개.
- 게이트: `V-0425-ROUTE-RANK-PASS`, `V-0423-STATUS-SYNC-PASS`(드리프트 6쌍: 0422c/d/e/0423/0424/0425).

## 7. 재현

```bash
cd /research/dlm_v0.0425
BIN=/tmp/rt_bin OUT=/tmp/rt_out bash experiments/route/run.sh   # ≈2s
./verify.sh
```
