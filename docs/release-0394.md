# DLM 0.0394 — 정책 원장: 특징·점수 비용 포함 시 **2/4 도메인만 순이득**

## 1. 질문

표현 B(스키마 특징)의 절감률(0.0389: 57.7% 등)은 **탐색 절감률**이다. 특징 추출비와 점수 계산비를
포함한 **보수적 원장**에서도 순이득이 남는가?

## 2. 측정

```text
비용 3항: t_prep(2-hop 테이블·차수·rank 구성) / t_search(LIFO) / t_pol(정책, 점수 포함)
net = t_lifo − (t_pol + t_prep)           (ms, wall)
두 규모: tasks=40(작은 배치) / tasks=400(고정비 상각)
도메인: chain / tree / grid / randdag
```

## 3. 결과 (`ND-PLEDGER-PARTIAL`)

```text
tasks=40   chain  red=37.3%  net=−0.016ms  |  grid red=42.1%  net=−0.112ms
           tree   red=−8.5%  net=−0.237ms  |  randdag red=56.9% net=+0.025ms
tasks=400  chain  red=61.8%  net=+0.203ms  |  grid red=24.9%  net=−1.235ms
           tree   red= 5.4%  net=−2.193ms  |  randdag red=53.7% net=+0.396ms
```

- **규모(과제 수)가 늘면 고정비(t_prep)가 상각**되어 chain이 −0.016 → **+0.203ms** 로 전환.
- **grid·tree는 400과제에서도 손해**: 확장 절감(24.9%)보다 **점수 계산 오버헤드**가 크다.
- randdag는 두 규모 모두 순이득(가장 큰 절감률 + 짧은 탐색).

## 4. 판정

**정책 원장은 도메인 의존** — 2/4 통과(chain, randdag), 2/4 실패(grid, tree).

```
순이득 조건:  (확장 절감 수 × 확장당 비용)  >  (점수 호출 수 × 점수당 비용)
grid: 확장 13.4k 절감했지만 점수 호출이 그보다 훨씬 많아 역전
```

0.0389의 "grid 26.9% 전이"는 **알고리즘적 성과이지만 wall 원장에서는 손해**다. 이 구분이 원장의 목적.

## 5. 남은 문제 (다음 릴리스로)

- 점수 비용을 줄이는 방법(특징 수 축소, 캐시, 조기 종료)이 원장을 뒤집을 수 있는지 — **0.0395 자기강화 루프**에서
  "스키마가 특징을 공급하면 점수 계산이 저렴해지는가"로 연결해 측정한다.
- tree는 절감률 자체가 5.4%로 낮아(0.0392의 표현 맹점) 원장 이전에 표현 문제.

## 6. 실행

```bash
cd /research/dlm_v0.0394
bash experiments/nativeded/run.sh   # 26s
./verify.sh
```

마커: `ND-PLEDGER-PARTIAL`, `V-0374-ND-PASS`.
