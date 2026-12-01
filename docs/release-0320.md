# DLM 0.0320 — B: 가변성 계층 단일 해소기 (support 4갈래 제거)

E3의 `obs/goal/decision` 분기를 **비용 계층 하나**로 접는다. 해소기는 "최소 비용 항목 하나를
철회"하고, support가 공리(∞)뿐이면 nogood을 영구 정리로 승격한다. 비용 상수 비교 분기는 없다.

```text
계층: axiom=∞ > observation=10 > policy(스키마)=5 > query(가정)=1 > decision=0
규칙: 충돌 support → 최소 비용 항목 철회(항목이 스스로 의미 구현)
      후보가 전부 ∞ → 유도된 nogood을 영구 정리로 승격 (compile 분기 없음)
```

## 1. 결과 (`TD8-DEFEASIBLE-PASS`, `V-0320-TD8-PASS`)

```text
extend  n=4 24모델, n=5 120모델 (결정 항목 비용 0의 철회/분기)
prove   비대칭: kind=proven, 정리 [-2,-4] (= ¬R(0,1)∨¬R(1,0)) 승격
compile 승격 정리 entailment depth=3 (resolution 검증)
revise  policy(5)가 obs(10)보다 먼저 철회 → P={b}, obs 무시 0, result=ok
역계층 (i) axiom<obs:  공리 1회 철회 → 실패(이론 훼손)
역계층 (ii) policy>obs: 관측 1회 무시, 정책 사용 0 → 실패(현실 무시)
branch-check: 해소기 내 비용 상수 비교 0 (finite/INF 경계만)
labels=0
```

- **4갈래 제거**: `obs`/`goal` 문자열 분기 없이, 항목의 비용과 철회 의미만으로 prove/compile/
  revise가 갈린다. prove는 query(1) 철회, revise는 policy(5) 철회, compile은 ∞-only 승격.
- **계층의 필연성**: 역계층 두 방향 모두 실패한다. 공리를 철회하면 이론이 훼손되고, 관측보다
  정책을 비싸게 두면 관측을 무시해 거짓을 유지한다.
- **정리 승격**: prove에서 유도된 절이 그대로 보조정리가 되고, resolution으로 entailment 확인.

## 2. 경계

- 정책 항목은 support에 리터럴이 없어 "이론을 쓰는 한 항상 개입"으로 후보에 넣었다. 이는 계층
  구현의 단순화이며, 완전한 CDCL(T) 스타일은 아니다.
- 철회 의미는 항목 클래스의 다형성으로 구현했다. 해소기 본체는 단일하지만, 항목별 의미는 여전히
  서로 다르다.
- extend는 DFS+결정 철회이며, 대규모에서는 성능 주장 없음.
- 비용 값(1/5/10/∞)은 사람이 지정. 계층 순서의 학습/발견은 아니다.

## 3. 재실행

```bash
cd /research/dlm_v0.0320
./verify.sh                        # 3m45
python3 tools/td8_defeasible.py
```

마커: `TD8-DEFEASIBLE-PASS`, `V-0320-TD8-PASS`.
