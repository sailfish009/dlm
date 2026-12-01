# DLM 0.0316 — E2: 개념 발명 (tagged 은닉 → 관계 구조 공식 → 미지 도메인 전이)

`tagged`를 숨기고, 관측 어휘(edge, path)만으로 숨은 개념을 **관계 구조 공식**으로 발명해
학습에 쓰지 않은 도메인 C로 전이한다. 라벨 0.

```text
관측: edge/2, path/2 (양/음 사실), 기저 폐쇄 R0 = edge의 추이 폐쇄
발명 공간: ∃vars. conj(원자 ≤3), 원자 = {edge,path}×{+,¬}×{z,x,y}
선택: A,B,D 세 도메인에서 수정 이론이 관측과 완전 일치 + 최소 크기
전이: held-out C
```

## 1. 결과 (`TD5-INVENT-PASS`, `TD5-MARU-PASS`)

```text
edge-only 어휘:        284 공식, 일치 0
  이유(증명): B의 edge-자동동형 swap(r2,r4) 존재 → edge-only P는 r2,r4를 구분 불가
  일관성은 P(r2)=1, P(r4)=0을 요구 → 모순 (열거와 증명이 일치)
edge+path 어휘:        2,232 공식, A/B/D 동시 일치 4개
전이:                  4/4가 held-out C에서 일치
선택(최소 크기 3):     ∃x,y. edge(x,z) ∧ path(z,y) ∧ ¬path(x,y)
  A: P={b}, C: P={s2} — C에서 공식으로 재계산 (외연 암기 아님)
통제:                  외연 암기 C 불일치 | guard C 불일치 | 무작위 1000 중 1
Maru 독립:             A P=b, ac=0, ae=1 | C P=s2, s1s3=0, s1s4=1
```

- **발명**: 숨은 술어를 주지 않고, 실패 패턴(관측된 음성 경로)을 관계 구조로 표현하는 공식을
  탐색해 찾았다. `edge(x,z) ∧ reach(z,y) ∧ ¬path(x,y)` — "들어오는 엣지 + 도달 가능한 끝 + 실패한
  끝점"이라는 구조적 개념.
- **전이**: A/B/D에서만 선택했는데 C에서도 같은 개념이 성립(4/4).
- **치트 차단**: 외연 암기(P={b})는 C에서 빈 확장이라 실패. guard 예외도 C를 덮지 못한다.
- **어휘 한계의 증명**: edge-only로는 원리적으로 불가능(자동동형). 관측된 경로 사실이 개념
  발명에 필수임을 보인다.

## 2. 경계

- 도메인 4개(학습 3, 전이 1), 엔티티 5개, 공식 공간 2,232(≤3 원자). 소규모.
- 선택은 "일치 + 최소 크기"이며, 4개 일치 후보가 모두 전이했다. 후보가 갈릴 만큼 풍부한
  held-out은 아직 없다(개념의 유일성 미확립).
- 공식은 관측된 음성 사실(¬path)을 직접 참조한다. 관측 불가능한 이론적 용어의 발명은 아니다.
- R0(기저 폐쇄)를 관측 배경지식으로 사용했다.

## 3. 재실행

```bash
cd /research/dlm_v0.0316
./verify.sh                                 # 2m05
python3 tools/td5_invent.py
./maru-compiler src/maru/boot.l experiments/td5/check.l
```

마커: `TD5-INVENT-PASS`, `V-0316-TD5-PASS`, `TD5-MARU-PASS`, `V-0316-TD5-MARU-PASS`.
