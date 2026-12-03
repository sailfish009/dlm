# DLM 0.0376 — PD λ를 autograd 없이: Breakout vs min-conflicts (C/IR + Maru 검증)

## 1. 질문

0.0369에서 "λ가 본질"을 autograd로 확인했다. 그런데 **경사가 만든 효과인지, 위반 압력 누적
자체의 효과인지** 구분되지 않았다. autograd 없이 C/IR로 같은 원리를 구현해 분리한다.

```text
A (순수 min-conflicts): 국소 최선 뒤집기만. 막히면 무작위 뒤집기.
B (Breakout = λ):       막히면 위반 제약의 가중치 W += 1 (듀얼 승수 대응)
문제: 부분순서 + 관측(24쌍) 제약 만족, n=16
인스턴스: (i) 만족 가능  (ii) 불일치 주입(전역 최적 위반 > 0)
```

## 2. 결과 (`ND-PDB-PASS`)

```text
만족 가능: A viol=0 steps=1085 | B viol=0 steps=161   → 6.7배 빠름
불일치:    A viol=5 steps=4000 | B viol=3 steps=4000  → 더 낮은 위반
PDB-C-PASS / PDB-PARITY-PASS (Maru 독립 검증 viol=0) / PDB-PARITY-FAIL (변이 시)
```

- **λ(가중치 누적)의 효과는 경사와 무관하게 재현**된다: 같은 탐색 예산에서 B가 6.7배 빠르고,
  불일치 인스턴스에서 더 낮은 위반에 도달.
- **Maru 독립 검증**: C가 낸 부분순서를 Maru가 비반사·반대칭·추이·관측 적합으로 다시 검사
  (`PDB-MARU viol=0`). R 비트 하나를 뒤집으면 `PARITY-FAIL` → 검사기가 공허하지 않음.

## 3. 0.0369와의 관계

| | 0.0369 (torch) | 0.0376 (C/IR) |
|---|---|---|
| 갱신 | autograd + Adam | **정수/실수 국소 탐색** |
| λ | 듀얼 승수 (연속) | **제약 가중치 W** (이산 누적) |
| 결론 | λ가 본질 | **동일 결론, 경사 없이** |
| 자원 | torch CPU | **C→LLVM IR, Maru 검증, torch 0** |

즉 λ의 효과는 **경사가 아니라 "지속 위반에 압력을 누적"하는 원리**에서 나온다.

## 4. 현재 native 스택 (게이트 경로)

```text
C 커널: ded.c(폐포·증명서) | amort.c(질의 300) | pdb.c(제약 만족)
  → clang -S -emit-llvm → opt -O2 → llc
Maru: check.l(증명서 재생) | amort.l(이중화 표) | pdb_check.l(부분순서 검증)
변이 3종(증명서/정답/R) 모두 거부 확인, O0/O2/O3 출력 바이트 동일
```

## 5. 실행

```bash
cd /research/dlm_v0.0376
bash experiments/nativeded/run.sh     # 5s
./verify.sh                           # 6m46
```

마커: `ND-PASS`, `ND-AMORT-PASS`, `ND-PDB-PASS`, `V-0374-ND-PASS`.
