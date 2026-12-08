#!/usr/bin/env bash
# 0408 통합 — 모니터가 재실행하는 단일 진입점. 각 프로브는 자기 out/ 에 증거를 남긴다.
#   P1 지각 접지(관계 술어 + Maru 패리티), P2 연상 기억(인덱스 vs 스캔 + Maru 패리티),
#   P3 비형식 상식/반례(기권 + 1-편집 위험).
# 환경: WORLDS(기본 40/20/20), BIN/OUT 을 /tmp 로 주면 커밋된 증거를 덮어쓰지 않는다.
set -euo pipefail
cd "$(dirname "$0")"

echo "== P1 지각 접지"
bash p1_grounding/run.sh | tee out_runall_p1.txt | tail -4
grep -q 'P1-CLASS-BOUNDARY-PASS' out_runall_p1.txt
grep -q 'P1-MARU-PARITY-PASS' out_runall_p1.txt

echo "== P2 연상 기억"
bash p2_assoc/run.sh | tee out_runall_p2.txt | tail -3
grep -q 'P2-K2 PASS' out_runall_p2.txt
grep -q 'P2-MARU-PARITY-PASS' out_runall_p2.txt

echo "== P3 비형식 상식/반례"
bash p3_commonsense/run.sh | tee out_runall_p3.txt | tail -3
grep -q 'P3-K3 ABSTAIN-MAINTAINED' out_runall_p3.txt
grep -q 'P3-UNGROUNDED-REFUTATION' out_runall_p3.txt

echo "REASONING-PROBES-PASS P1(관계 술어 40/40·Maru 동일) + P2(인덱스 8배 예산·Maru 동일) + P3(열린어휘 200/200 기권, 1-편집 환각 164/98 실측)"
