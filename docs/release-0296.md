# DLM 0.0296 — 예외(NAF) 발명 · 보조 술어 발명 · 노이즈 내성

0.0290의 발명은 양의 chain-2 규칙과 2택 감각뿐이었다. 0.0296은 (a) 반례에서 **예외(unless)를
발명**하고, (b) 2-body 한도에서 3-hop 관계를 표현하기 위해 **보조 술어를 발명**하며,
(c) 라벨 노이즈에서 **잘못된 구조를 채택하지 않는지** 측정한다.

## 1. 설계

```text
도메인: 12노드 사슬 e, blocked(a,d)
예외 발명: 기본 r(x,z):-e(x,y),e(y,z)
           후보 예외 {없음, not blocked(x), not blocked(y)} → 오류/MDL 비교
           성층화: 예외 술어가 규칙 머리에 오면 n-close 'unstratified' → 후보 거부
보조 술어: 3-hop t(x,w) 를 2-body 로 표현 불가
           비발명 팔: t(x,w):-e(x,y),e(y,w) (2-body) → 오류 잔존
           발명 팔  : h(x,z):-e(x,y),e(y,z) + t(x,w):-h(x,z),e(z,w)
노이즈   : 관측 10개 라벨을 결정적으로 1/2/4개 뒤집음(≈10/20/30%)
```

## 2. 결과 (`N-INVENT2-PASS`)

```text
EXC-NOEXC errors=2                 (예외 없이는 반례 2개를 설명 못함)
EXC choice=1 errors=0              (not blocked(x) 발명)
HELD 2/2
UNSTRAT 1                          (예외 술어를 머리로 하는 후보 100% 거부)
AUX nonaux-errors=13 aux-errors=0 held=2/2
NOISE 10 choice=1 errors=1 wrong=0
NOISE 20 choice=1 errors=2 wrong=0
NOISE 30 choice=1 errors=4 wrong=0
```

- **예외 발명**: 반례 2개(blocked a/d)로 from-scratch 규칙이 2오류 → 예외를 붙여 0오류, held-out
  2/2. 성층화 위반 후보는 폐쇄 자체가 거부된다.
- **보조 술어**: 2-body 팔은 13오류(3-hop을 표현 불가), 보조 술어 팔은 0오류·held 2/2.
  즉 "표현력이 부족할 때 중간 개념을 발명"이 이 작은 도메인에서 실제로 필요하다.
- **노이즈**: 뒤집힘 수만큼만 오류가 남고(1/2/4), **잘못된 구조(예외 없음) 채택 0**. 30%에서도
  구조는 유지된다.
- 같은 입력 두 번 실행 → 출력 바이트 동일.

## 3. 경계

- 예외 술어(`blocked`)와 후보 위치(x/y)는 **주어졌다**. 임의 술어/다중 예외 리터럴 발명은 아니다.
- 보조 술어는 **미리 정한 패턴 1개**만 생성한다. 일반 predicate invention 탐색이 아니다.
- 노이즈는 관측 10개에서 1/2/4개 뒤집기뿐이며, 모순 관측(같은 원자 양쪽 라벨)은 없다.
- 30%에서도 기권하지 않는다. 기권 규칙(오류 하한)은 아직 없다.
- MDL은 규칙 수만 세고 보조 술어 정의 비용은 별도 가중하지 않는다.
- 성층화는 `neg.l`의 단일 계층 검사만 쓴다(다계층 프로그램 미지원).

## 4. 재실행

```bash
cd /research/dlm_v0.0296
./verify.sh                     # 약 11분 (A~M + N)
python3 tools/invent2_oracle.py # 픽스처/노이즈 재생성(결정적)
```

마커: `N-INVENT2-PASS`, `V-0296-INVENT2-PASS`, `V-0296-INTEGRATION-PASS`.
