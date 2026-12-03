# DLM 0.0299 — REL-SCALE v1 동결 + 인덱스 기반 후보 평가 (Stage 0+1)

0.0298까지의 후보 격자는 100개, 관측 6개였다. 0.0299는 **REL-SCALE v1**을 동결하고,
0.0295에서 음성이었던 "증분 발명 평가"를 **인덱스 검사**로 뒤집는다.

## 1. REL-SCALE v1 (Stage 0)

```text
후보 : (q, r, exc) ∈ p0..p19 × p0..p19 × {none, not blocked(x), not blocked(z)}
       = 1,200개
엔티티: 훈련 A(a1..a30) ≠ 평가 B(b1..b24)   ← 교집합 0
관측 : train 80 (양성/음성 40/40), eval 40 (20/20)
floor: majority 0.50 (train/eval) — 천장 없음
oracle: 참 규칙 p0:-p1,p2 는 train/eval 모두 100% (Maru 검사: train err 0, eval 0/40)
```

- one-hot 표현 누설 차단: 평가는 **미학습 엔티티 B**에서만.
- 후보 공간 1,200개(0.0298의 12배)로 제안기 학습 가치가 드러나는 크기.

## 2. Stage 1: 후보 평가 역전 해소 (`S-RELSCALE-PASS`)

0.0295의 d2-add-rule/del-rule은 후보 4개에 24,844 work(6,211/cand)로 전체 재폐쇄(284 steps)보다
비쌌다. 0.0299는 **후보를 변이 없이 인덱스로 직접 검사**한다:

```text
인덱스: (pred, first-arg) → facts
검사  : 관측 (p0,a,b) 마다 q(a,y)·r(y,b) 존재 확인, exc 는 blocked(a|b) 로 판정
비용  : 1,200 후보 · 11,046 work (9.2/cand) · 19.8 s
결과  : cand=(p1,p2,0) train err=0, 엔티티 B 외삽 0/40
동치  : 인덱스 검사 == 폐쇄 평가 5/5 (NAF 후보는 n-close와 비교)
```

- 후보당 검사 9.2회 vs 0.0295의 6,211 work → **약 675x 감소**(단위 근사: 지지 검사 vs 사실 비교).
- 1,200 후보 전수에서도 wall 19.8초로, "후보 평가가 wall을 지배"하던 0.0298의 병목을 크게 완화.
- 참 규칙은 **훈련에만 등장한 엔티티 A**에서 선택됐고, 평가 B에서 100% — 인덕티브 분리 통과.

## 3. 경계(주장하지 않는 것)

- 후보 1,200(10³)까지. 10⁴ 스트레치는 미측정.
- exc 후보는 구조만 비교했고 blocked 사실이 없어 NAF 발명 효과는 0.0296 범위다.
- 인덱스 검사는 **2-body chain 규칙 전용**이다. 3-body/보조 술어 후보 평가는 아직 느리다.
- drift/노이즈 팔은 픽스처에 아직 넣지 않았다(다음 iteration).
- work 단위는 구현별로 다르므로 0.0295와의 675x는 **근사 비교**다. wall 비교는 0.0295에 기록이 없다.
- Stage 2(어텐션 해체)는 아직 시작하지 않았다.

## 4. 재실행

```bash
cd /research/dlm_v0.0299
./verify.sh                     # 약 13분 (A~P + S)
python3 tools/relscale.py       # 픽스처 재생성(결정적)
```

마커: `S-RELSCALE-PASS`, `V-0299-RELSCALE-PASS`, `V-0299-INTEGRATION-PASS`.

---

## 5. Stage 0 완결: drift/노이즈 팔 (`S2-ARMS-PASS`)

```text
NOISE10  cand=(p1,p2,0) errors=8    (라벨 8개 뒤집힘)
NOISE20  cand=(p1,p2,0) errors=16
DRIFT    cand=(p6,p7,0) errors=0    (새 규칙 창: p5:-p6,p7 로 적응)
MIXED    cand=(p1,p2,0) errors=29   (구+신 혼합, 무최근성 → 구 규칙 유지: 음성)
```

- **노이즈**: 10/20% 뒤집힘에서도 구조(참 규칙) 유지, 오류 수 = 뒤집힘 수.
- **drift**: 새 규칙 관측만 주면 (p6,p7)을 0오류로 선택 — 창 기반 적응 성립.
- **혼합 스트림(무최근성)**: 구 규칙을 유지하며 29오류 → 0.0297과 같은 "전역 갱신은 drift에
  적응 못함" 음성이 REL-SCALE에서 재현됨. Stage 2 이후 제안기는 이 창/최근성 신호를 입력으로
  받아야 한다.

Stage 0 체크리스트(픽스처·floor·oracle·엔티티 분리·노이즈·drift)가 모두 닫혔다.
