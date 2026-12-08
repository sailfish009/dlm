# DLM 0.0390 — 보수적 원장: 단위 환산으로 break-even이 **단위 불변**이 된다

## 1. 문제 재정의

0.0387(T3)에서 "같은 스키마가 join 단위 +80, hop 단위 −20"이 나왔다. 이는 물리적 사실이 아니라
**원장 회계의 불일치**였다: 추출비(120)를 두 단위에 **같은 숫자로** 넣었기 때문.

이 릴리스는 원장을 **6열**로 표준화한다.

```text
단위 · 추출비 · 매칭비 · 메모리 · 시간 · break-even
환산 규칙(이론 고정): 1 hop = 2 join = 128 bitop
이론 비용: micro=4 join, macro=2 join, match=1 join/use, extract=120 join
```

## 2. 결과 (`ND-LEDGER-PASS`)

```text
unit=join  n=100 net=−20 | n=200 net=+80 | n=400 net=+280
unit=hop   n=100 net=−10 | n=200 net=+40 | n=400 net=+140
unit=bitop n=100 net=−2560 | n=200 net=+10240 | n=400 net=+35840
net_fact_eq(사실 등가): −20 / +80 / +280  (세 단위 동일)
break-even = 120 사실 (단위 불변)
naive(환산 누락) break-even: join 60 vs hop 120  ← 0.0387의 착시 재현
Maru: rows=9 bad=0 neg=3 pos=6 → LEDGER-PARITY-PASS
```

- **환산을 일관되게 하면 판정이 단위 불변**이 된다: break-even **120 사실**, 사실 등가 net도 동일.
- **매칭 오버헤드를 포함하면 break-even이 60 → 120으로 두 배**가 된다(이전 +80은 60 기준).
- **n ≤ 120에서는 손해**, n ≥ 200에서 이득, 기울기 **+1 사실/사실**(선형).

## 3. 승격 게이트 (스키마 계층용, 확정)

```text
promote  iff  (모든 선언 단위에서 net > 0)  AND  (n 증가 시 net 증가)
그리고     n > break-even(=120)  를 명시적으로 보고
```

0.0379의 스키마는 **n=100에서 승격 불가**, n≥200에서 승격 가능. 즉 이전의 "+80"은
**break-even 미달 규모에서 나온 수치**였다.

## 4. 3관문과의 연결

- 관문 3(잡음·규모 2중 우위)의 **판정식**이 이제 명시적이다:
  `net(단위 환산, 매칭 포함) > 0 for all units` **AND** `d(net)/dn > 0` **AND** `n > break-even`.
- 0.0377의 규모 우위(13×/4.5×)는 **wall** 지표이고, 이 원장은 **연산·사실 등가** 지표다.
  두 지표를 같은 표에 놓되 **열을 섞지 않는다.**

## 5. 실행

```bash
cd /research/dlm_v0.0390
bash experiments/nativeded/run.sh   # 21s
./verify.sh
```

마커: `ND-LEDGER-PASS`, `V-0374-ND-PASS`.
