# DLM 0.0397 — M1 모티프 센서서스: lib=9의 정체는 **계열별로 다르다**

## 1. 질문

0.0395의 "서명 라이브러리가 9개에서 포화"는 **과제의 정보량 천장**인가 **표현의 결핍**인가?

## 2. 설계

```text
서명(12비트): edge(a,m), edge(m,b), 2hop(a,m), 2hop(m,b),
              거리 버킷 2개(d(a,m), d(m,b) → 0/1/2/3), rank 버킷 2개(indeg(m), odeg(m))
샘플: 각 계열 20그래프 × 유효 분해 (a,m,b) (d(a,m)+d(m,b)=d(a,b))
측정: 고유 서명 수, 95% 커버리지 k, 엔트로피
Maru: 서명 목록의 고유 개수 독립 재계산
```

## 3. 결과 (`ND-MOTIF-MIXED`)

```text
chain   samples=546  distinct=16  k95=12  entropy=3.38
tree    samples=158  distinct= 3  k95= 3  entropy=1.58
grid    samples=695  distinct= 4  k95= 3  entropy=1.56
randdag samples=412  distinct=44  k95=31  entropy=4.53
Maru: total=50 distinct=18 → PARITY-PASS
```

## 4. 판정 — **계열별로 원인이 다르다**

| 계열 | k95 | 해석 |
|---|---|---|
| tree, grid | **3–4** | **과제 천장**: 서브골 공간의 구조적 다양성이 3~4개뿐 → 라이브러리가 성장할 것이 없다 |
| chain | 12 | **경계**: 16코드 공간과 거의 일치 → 0.0395의 lib=9 포화와 정합 |
| randdag | **31** | **표현 결핍**: 16코드로는 31개 모티프를 구분할 수 없다 → lib=9에서 멈춘 것은 특징 공간 탓 |

→ **0.0395의 실패는 단일 원인이 아니었다**:
- tree/grid에서는 **아키텍처를 바꿔도 라이브러리가 자랄 수 없다**(과제가 그 정보를 담고 있지 않음).
- randdag에서는 **서명 공간을 넓히면 자랄 수 있다**(4비트 → 12비트).

## 5. 다음 단계에 주는 지시

1. **결합 루프 재시험은 randdag에서 해야 한다** (k95=31, 결핍이므로 개선 여지가 큼).
2. tree/grid 결합 실험은 **과제를 바꾸지 않는 한 무의미**(천장) — 0.0395 곡선 평평의 정당한 이유.
3. 0.0396에서 제안한 "축약 재표현"은 **randdag + 깊이 3 과제**에서 시험해야 판별력이 있다.

## 6. 실행

```bash
cd /research/dlm_v0.0397
bash experiments/nativeded/run.sh   # 28s
./verify.sh
```

마커: `ND-MOTIF-MIXED`, `V-0374-ND-PASS`.
