# DLM 0.0374 — Maru + LLVM IR 연역 커널 (Python·torch 없는 첫 슬라이스)

## 1. 요구사항과 경계

- **Python 유지 범위**: 웹 검색·다운로드만 (`adapters/`, stdlib).
- **그 외 전부**: Maru(.l) + LLVM IR(C → `-emit-llvm` → opt/llc).
- 향후 Maru self-host로 Python 기능 상당부분을 내부 호환.

이 릴리스는 그 첫 슬라이스로 **연역 커널(폐포 + 차단 + 증명서)** 을 Maru/IR로 올리고,
**패리티·변이·IR 동일성**을 게이트로 고정한다.

## 2. 구성

```text
experiments/nativeded/
  src/ded.c        비트셋 DAG 폐포(≤L, 차단 노드 통과 금지) + 경로 증명서 + --emit-maru
  src/check.l      Maru 독립 검사기: 증명서 재생 + 독립 BFS 도달성
  run.sh           O0/O2/O3 빌드·바이트 동일 / .ll 방출·opt·llc / Maru 패리티 / 변이 / torch-free
  llvm/ded_O*.ll   LLVM IR (O2: 37,352 bytes)
```

## 3. 결과 (`ND-PASS`)

```text
ND-IR-PASS            O0/O2/O3 출력 바이트 동일, LLVM IR 방출 + opt -O2 + llc
ND-MARU-PARITY-PASS   Maru ok=3/3 (양성 1 + 음성 2)
ND-MUTANT-REJECT-PASS 오염 증명서(0→1→4)를 Maru가 거부
ND-TORCH-FREE-PASS    게이트 경로에 torch/numpy 없음
```

- **양방향 독립 구현**: C 커널과 Maru 검사기가 서로 다른 코드 경로로 같은 결론에 도달.
- **변이 게이트**: 증명서를 오염시키면 Maru가 `PARITY-FAIL`을 내므로 검사기가 **공허하지 않음**.
- **IR 동일성**: O0/O2/O3 출력이 바이트 동일 → 최적화가 의미를 바꾸지 않음.

## 4. 이 릴리스가 바꾸는 것

| 항목 | 이전 | 이후 |
|---|---|---|
| 커널 | Python 비트셋(`multiblock.reach` 등) | **C → LLVM IR**, Maru가 재생 검증 |
| 증명서 | Python `verify()` | **Maru `dd-cert-ok`** (독립 경로) |
| 자원 | torch CPU (44개 도구) | 게이트 경로에서 **torch 0** |

## 5. 남은 작업 (torch → Maru/IR 이관)

1. **S1 상각 연역**: torch LR → Maru 해시/카운트 테이블 (커널 목표는 그대로).
2. **PD(λ)**: autograd → C/IR breakout(min-conflicts) → λ 압력의 순수 효과 판정.
3. **3항 규칙 발명**: 항-단일화는 Maru 심볼릭이 자연스러움(별도 모듈).
4. **잡음·규모**: ε-소프트 히팅셋을 C/IR로, 전 구간 wall 측정.

## 6. 실행

```bash
cd /research/dlm_v0.0374
bash experiments/nativeded/run.sh     # 3s
./verify.sh                           # ND + 기존
```

마커: `ND-PASS`, `V-0374-ND-PASS`.
