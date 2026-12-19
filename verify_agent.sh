#!/usr/bin/env bash
# dlm 0.0557 — DLM deductive-learning agent offline verification (external Maru runtime).
# 게이트: 파서, 채택/철회, 영속성, 금지/guard, 대화, 증명, 메타, 언어층, 모의 LLM.
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p $OUT
# G-UNIQUE: 같은 게이트 이름이 두 번 있으면 뒤엣것의 판정이 앞엣것을 덮는다.
# (0489·0491·0492 에서 블록 편집이 이웃 게이트를 지우거나 중복을 남긴 사고가 반복됐다.)
dup=$(grep -oE '^echo "G-[A-Z0-9-]+' "$0" | sed 's/^echo "//' | sort | uniq -d)
if [ -n "$dup" ]; then echo "G-UNIQUE FAIL: 중복 게이트 $dup"; exit 1; fi
echo "G-UNIQUE PASS (게이트 이름 중복 없음)"

source tools/maru_env.sh
[[ -x "$MARU" ]] || { echo "missing external Maru runtime: $MARU"; exit 1; }

run() { $MARU $FILES "$1"; }
# G-PARSE
run src/agent/test_parse.l > $OUT/parse.txt 2>&1 || true
for want in 'P1 (ok 11 6 6)' 'P2 (ok 8 6 8)' 'P3 (abstain unknown-head)' 'P4 (abstain no-colon)' 'P5 (abstain trailing)'; do
  grep -q "@@$want@@" $OUT/parse.txt || { echo "G-PARSE FAIL: $want"; cat $OUT/parse.txt; exit 1; }
done
echo "G-PARSE PASS (5/5)"
# G-CERT: 채택된 규칙의 증명서 검증 + 변조/오목표 거부
run src/agent/test_cert.l > $OUT/cert.txt 2>&1 || true
grep -q '@@PROVED proof@@' $OUT/cert.txt || { echo "G-CERT FAIL no proof"; cat $OUT/cert.txt; exit 1; }
grep -q '@@CHECK true@@' $OUT/cert.txt || { echo "G-CERT FAIL check"; cat $OUT/cert.txt; exit 1; }
grep -q '@@CHECK-TAMPERED ()@@' $OUT/cert.txt || { echo "G-CERT FAIL tampered accepted"; exit 1; }
grep -q '@@CHECK-WRONGGOAL ()@@' $OUT/cert.txt || { echo "G-CERT FAIL wrong goal accepted"; exit 1; }
echo "G-CERT PASS (증명서 검증, 변조·오목표 거부)"
# G-INGEST: 문장 -> 정준형 -> 커널 (수용/기권, 직접 사실, 규칙 도출, turn 귀속)
run src/agent/test_ingest.l > $OUT/ingest.txt 2>&1 || true
for want in 'I1 (ingested t1 facts 1 rules 0 atoms 1)' 'I4 (abstain none)' \
            'Q-DIRECT true' 'Q-DERIVED true' 'Q-NEG ()' 'IDS (t1/f0 t2/f0)' \
            'SAY-DIRECT (alice can read report)' 'SAY-STATE (bob is blocked)'; do
  grep -qF "@@$want@@" $OUT/ingest.txt || { echo "G-INGEST FAIL: $want"; cat $OUT/ingest.txt; exit 1; }
done
echo "G-INGEST PASS (수용 3·기권 1, 직접·규칙 도출, turn 네임스페이스, 표면 실현)"
# G-SENT: 문장 영속화 -> 재생 -> 세션 간 규칙 재사용 (기록된 문장이 유일한 출처)
run src/agent/test_sent_a.l > $OUT/sent_a.txt 2>&1 || true
run src/agent/test_sent_b.l > $OUT/sent_b.txt 2>&1 || true
grep -q '@@A-STATUS (facts 0 derived 4 rules 2)@@' $OUT/sent_a.txt || { echo "G-SENT FAIL session A"; cat $OUT/sent_a.txt; exit 1; }
for want in 'B-LOAD (loaded rules 0 sentences 3 atoms 4)' 'B-FACT true' 'B-RULE true' \
            'B-ABSENT ()' 'B-LOAD2 (loaded rules 0 sentences 3 atoms 4)' 'B-SENTS 3'; do
  grep -qF "@@$want@@" $OUT/sent_b.txt || { echo "G-SENT FAIL: $want"; cat $OUT/sent_b.txt; exit 1; }
done
echo "G-SENT PASS (세션 A 문장 3건 -> 세션 B 재생, 규칙 재사용 B-RULE true, 재호출 멱등)"
# G-NEG: 대화에서 온 금지(neg 문장)가 이후 사실 수용을 막는다 (대조군 OFF는 통과시킨다)
run src/agent/test_neg_off.l > $OUT/neg_off.txt 2>&1 || true
run src/agent/test_neg_on.l  > $OUT/neg_on.txt  2>&1 || true
for want in 'N-OFF-MODE 0' 'N-OFF-NEG (ingested t0 prohibitions 3)' 'N-OFF-NEGS 3' \
            'N-OFF-FACT (ingested t1 facts 1 rules 0 atoms 1)' 'N-OFF-HOLDS true'; do
  grep -qF "@@$want@@" $OUT/neg_off.txt || { echo "G-NEG FAIL(OFF): $want"; cat $OUT/neg_off.txt; exit 1; }
done
for want in 'N-ON-MODE 1' 'N-ON-NEG (ingested t0 prohibitions 3)' 'N-ON-NEGS 3' \
            'N-ON-REJECT (reject conflict (atom can (alice write report)))' \
            'N-ON-HOLDS ()' 'N-ON-SAFE (ingested t2 facts 1 rules 0 atoms 1)'; do
  grep -qF "@@$want@@" $OUT/neg_on.txt || { echo "G-NEG FAIL(ON): $want"; cat $OUT/neg_on.txt; exit 1; }
done
echo "G-NEG PASS (금지 3개, ON은 충돌 사실 거부·무관 사실 수용·비도출, OFF는 도출 true=대조군)"
# G-NEG-RULE: 규칙 문장이 금지 원자를 도출하는 경로도 차단된다 (시험 폐포 검사)
run src/agent/test_neg_rule.l > $OUT/neg_rule.txt 2>&1 || true
for want in 'R-MODE 1' 'R-FACT (ingested t1 facts 1 rules 0 atoms 1)' \
            'R-RULE (reject conflict (atom can (alice write report)))' 'R-HOLDS ()'; do
  grep -qF "@@$want@@" $OUT/neg_rule.txt || { echo "G-NEG-RULE FAIL: $want"; cat $OUT/neg_rule.txt; exit 1; }
done
echo "G-NEG-RULE PASS (읽기 사실 + 쓰기 추론 규칙 -> 시험 폐포 충돌로 규칙 거부, 금지 원자 미도출)"
# G-NEG-PERSIST: 금지 문장이 저장·재생되어 세션이 바뀌어도 유지된다
run src/agent/test_neg_persist_a.l > $OUT/neg_pa.txt 2>&1 || true
run src/agent/test_neg_persist_b.l > $OUT/neg_pb.txt 2>&1 || true
grep -q '@@PA-SAVE saved@@' $OUT/neg_pa.txt || { echo "G-NEG-PERSIST FAIL save"; cat $OUT/neg_pa.txt; exit 1; }
for want in 'PB-LOAD (loaded rules 0 sentences 2 atoms 1)' 'PB-NEGS 3' \
            'PB-REJECT (reject conflict (atom can (carol write report)))' 'PB-HOLDS ()' 'PB-SAFE true'; do
  grep -qF "@@$want@@" $OUT/neg_pb.txt || { echo "G-NEG-PERSIST FAIL: $want"; cat $OUT/neg_pb.txt; exit 1; }
done
echo "G-NEG-PERSIST PASS (세션 A 저장 -> 세션 B 재생, 금지 3개 복원, 충돌 사실 거부, 무관 사실 유지)"
# G-NEG-ORDER: 사실 선행 -> 금지 후행. 모순을 남기지 않고 거부(0) 또는 개정(1)으로 해소한다.
run src/agent/test_rev_reject.l > $OUT/rev0.txt 2>&1 || true
run src/agent/test_rev_revise.l > $OUT/rev1.txt 2>&1 || true
run src/agent/test_rev_reload.l > $OUT/rev2.txt 2>&1 || true
for want in 'RV0-MODE 0' 'RV0-FACT (ingested t0 facts 1 rules 0 atoms 1)' \
            'RV0-NEG (reject conflict-existing (atom can (alice write report)))' \
            'RV0-HOLDS true' 'RV0-NEGS 0' 'RV0-SENTS 1'; do
  grep -qF "@@$want@@" $OUT/rev0.txt || { echo "G-NEG-ORDER FAIL(0): $want"; cat $OUT/rev0.txt; exit 1; }
done
for want in 'RV1-MODE 1' 'RV1-NEG (revised t1 retracted t0 prohibitions 3 atoms 0)' \
            'RV1-HOLDS ()' 'RV1-NEGS 3' 'RV1-SENTS 1' 'RV1-SAVE saved'; do
  grep -qF "@@$want@@" $OUT/rev1.txt || { echo "G-NEG-ORDER FAIL(1): $want"; cat $OUT/rev1.txt; exit 1; }
done
for want in 'RR-LOAD (loaded rules 0 sentences 1 atoms 0)' 'RR-NEGS 3' 'RR-HOLDS ()' 'RR-SENTS 1'; do
  grep -qF "@@$want@@" $OUT/rev2.txt || { echo "G-NEG-ORDER FAIL(reload): $want"; cat $OUT/rev2.txt; exit 1; }
done
echo "G-NEG-ORDER PASS (역순 금지: mode0 거부=모순 없음, mode1 원인 turn 철회+금지 수용, 재생 후 유지)"
# G-RETRACT-TURN: 발화 단위 철회가 폐포를 줄이고 다른 발화는 남긴다
run src/agent/test_retract_turn.l > $OUT/rtt.txt 2>&1 || true
for want in 'RT-BOTH true' 'RT-RET (retracted t1 sentences 1 atoms 1 prohibitions 0)' \
            'RT-AFTER ()' 'RT-KEPT true'; do
  grep -qF "@@$want@@" $OUT/rtt.txt || { echo "G-RETRACT-TURN FAIL: $want"; cat $OUT/rtt.txt; exit 1; }
done
echo "G-RETRACT-TURN PASS (t1 철회 -> RT-AFTER (), t0 사실은 유지)"
# G-ADMIT-NEG: 대화 금지가 admit-rule 후보를 실제로 반례로 차단한다 (ON/OFF 대조)
run src/agent/test_admit_neg_on.l  > $OUT/anon.txt 2>&1 || true
run src/agent/test_admit_neg_off.l > $OUT/anoff.txt 2>&1 || true
grep -qF '@@AN-ON-ADMIT (reject counterexample)@@' $OUT/anon.txt || { echo "G-ADMIT-NEG FAIL(ON)"; cat $OUT/anon.txt; exit 1; }
grep -qF '@@AN-OFF-ADMIT (accept 1)@@' $OUT/anoff.txt || { echo "G-ADMIT-NEG FAIL(OFF)"; cat $OUT/anoff.txt; exit 1; }
echo "G-ADMIT-NEG PASS (동일 후보: 금지 ON은 reject counterexample, OFF는 accept=대조군)"
# G-GUARD: guard(unless) 문장이 예외 상태에서 규칙 도출을 철회한다 (대조군: guard 없음)
run src/agent/test_guard_on.l  > $OUT/gu_on.txt 2>&1 || true
run src/agent/test_guard_off.l > $OUT/gu_off.txt 2>&1 || true
run src/agent/test_guard_reload.l > $OUT/gu_rl.txt 2>&1 || true
for want in 'GU-PRE true' 'GU-GUARD (ingested t2 guards 1 atoms 2)' 'GU-AFTER true' \
            'GU-BLOCK (ingested t3 facts 1 rules 0 atoms 2)' 'GU-EXC ()' 'GU-SAVE saved'; do
  grep -qF "@@$want@@" $OUT/gu_on.txt || { echo "G-GUARD FAIL(on): $want"; cat $OUT/gu_on.txt; exit 1; }
done
grep -qF '@@GO-EXC true@@' $OUT/gu_off.txt || { echo "G-GUARD FAIL(off)"; cat $OUT/gu_off.txt; exit 1; }
for want in 'GR-EXC ()' 'GR-GUARDS 1'; do
  grep -qF "@@$want@@" $OUT/gu_rl.txt || { echo "G-GUARD FAIL(reload): $want"; cat $OUT/gu_rl.txt; exit 1; }
done
echo "G-GUARD PASS (guard 없으면 예외에서도 도출 GO-EXC true, 있으면 GU-EXC (), 재생 후 GR-EXC ())"
# G-UNSTRAT: 예외 술어를 머리로 하는 규칙은 계층화 위반으로 수용 거부
run src/agent/test_unstrat.l > $OUT/uns.txt 2>&1 || true
for want in 'US-GUARD (ingested t0 guards 1 atoms 0)' \
            'US-OK (ingested t1 facts 0 rules 1 atoms 0)' \
            'US-BAD (reject unstratified)' 'US-EXC true'; do
  grep -qF "@@$want@@" $OUT/uns.txt || { echo "G-UNSTRAT FAIL: $want"; cat $OUT/uns.txt; exit 1; }
done
echo "G-UNSTRAT PASS (예외 술어 머리 규칙 거부, 정상 규칙은 수용, 이후 사실 수용 유지)"
# G-GUARD-RETRACT: 철회된 guard 는 목록에서도 사라지고 예외가 해제된다
run src/agent/test_guard_retract.l > $OUT/gtr.txt 2>&1 || true
for want in 'GT-BEFORE (1 ())' 'GT-RET (retracted t2 sentences 3 atoms 3 prohibitions 0)' \
            'GT-AFTER-GUARDS 0' 'GT-AFTER-BUDGET true'; do
  grep -qF "@@$want@@" $OUT/gtr.txt || { echo "G-GUARD-RETRACT FAIL: $want"; cat $OUT/gtr.txt; exit 1; }
done
echo "G-GUARD-RETRACT PASS (guard 철회 -> GT-AFTER-GUARDS 0, 예외 해제 GT-AFTER-BUDGET true)"
# G-GUARD-LOAD2: 같은 프로세스에서 두 번 적재해도 guard 가 누적되지 않는다
run src/agent/test_guard_load2.l > $OUT/gl2.txt 2>&1 || true
for want in 'GL-L1G 1' 'GL-L2G 1'; do
  grep -qF "@@$want@@" $OUT/gl2.txt || { echo "G-GUARD-LOAD2 FAIL: $want"; cat $OUT/gl2.txt; exit 1; }
done
echo "G-GUARD-LOAD2 PASS (재적재 멱등: L1G 1, L2G 1)"
# G-GUARD-ORDER: 예외 술어가 이미 규칙 머리에 있으면 역순 guard 는 계층화 위반으로 거부
run src/agent/test_guard_order.l > $OUT/gao.txt 2>&1 || true
for want in 'GA-PRE true' 'GA-GUARD (reject unstratified)' 'GA-GUARDS 0' 'GA-POST true'; do
  grep -qF "@@$want@@" $OUT/gao.txt || { echo "G-GUARD-ORDER FAIL: $want"; cat $OUT/gao.txt; exit 1; }
done
echo "G-GUARD-ORDER PASS (역순 guard 거부, 폐포 붕괴 없음 GA-POST true)"
# G-READ: 영문 문자열 -> Maru 내부 토큰화 -> 커널 (미지 어휘는 기권, 금지는 충돌 거부)
run src/agent/test_read.l        > $OUT/read.txt 2>&1 || true
run src/agent/test_read_equiv_a.l > $OUT/eqa.txt 2>&1 || true
run src/agent/test_read_equiv_b.l > $OUT/eqb.txt 2>&1 || true
for want in 'RS-STR (ingested r1 facts 1 rules 0 atoms 1)' 'RS-HOLDS true' \
            'RS-UNK (abstain none)' 'RS-STATUS (facts 0 derived 1 rules 2)' \
            'RS-NEGS 3' 'RS-CONFLICT (reject conflict (atom can (alice write report)))'; do
  grep -qF "@@$want@@" $OUT/read.txt || { echo "G-READ FAIL: $want"; cat $OUT/read.txt; exit 1; }
done
grep -qF '@@EQ-ST (facts 0 derived 1 rules 2)@@' $OUT/eqa.txt || { echo "G-READ FAIL: 문자열 경로 상태"; cat $OUT/eqa.txt; exit 1; }
grep -qF '@@EQ-ST (facts 0 derived 1 rules 2)@@' $OUT/eqb.txt || { echo "G-READ FAIL: 토큰 경로 상태"; cat $OUT/eqb.txt; exit 1; }
echo "G-READ PASS (문자열=토큰 동일 상태, 미지 어휘 기권, 금지 위반 충돌 거부)"
# G-READ-FILE: 파일의 줄 단위 문장을 읽어 사실/규칙/금지/guard 로 나눠 처리
run src/agent/test_read_file.l > $OUT/readf.txt 2>&1 || true
for want in 'RF-SENTS (read 3 ok 3 other 0 atoms 3)' 'RF-H1 true' \
            'RF-MIXED (read 3 ok 3 other 0 atoms 3)' 'RF-NEGS 3' 'RF-GUARDS 1' 'RF-BLOCKED ()'; do
  grep -qF "@@$want@@" $OUT/readf.txt || { echo "G-READ-FILE FAIL: $want"; cat $OUT/readf.txt; exit 1; }
done
echo "G-READ-FILE PASS (3줄 사실+규칙, 혼합 3줄에서 금지 3·guard 1, 예외로 budget 미도출)"
# G-REPL: stdin 한 줄 = 영문 문장. EOF 에서 종료하고 그때까지 전부 수용
printf 'alice can read report\nbob can read summary\nif someone can read summary then someone can read budget\nno one can write report\n' \
  | $MARU $FILES src/agent/test_repl.l > $OUT/repl.txt 2>&1 || true
for want in 'REPL (repl sentences 4 ok 4 other 0 commands 0 atoms 3)' 'REPL-H1 true' 'REPL-H2 true' 'REPL-NEGS 3'; do
  grep -qF "@@$want@@" $OUT/repl.txt || { echo "G-REPL FAIL: $want"; cat $OUT/repl.txt; exit 1; }
done
echo "G-REPL PASS (stdin 4문장 -> 사실·규칙 재사용 도출·금지 3, EOF 종료)"
# G-CMD: 영문 REPL 명령(:revise/:gate/:save/:load/:status/:help/:quit)과 미지 명령 무시
run src/agent/test_cmd.l > $OUT/cmd.txt 2>&1 || true
for want in 'C-REVISE-ON (revise 1)' 'C-NEG (revised r2 retracted r1 prohibitions 3 atoms 0)' \
            'C-HOLDS ()' 'C-REVISE-OFF (revise 0)' 'C-GATE-OFF (gate 0)' \
            'C-FACT2 (ingested r3 facts 1 rules 0 atoms 1)' 'C-HOLDS2 true' \
            'C-UNKNOWN (unknown :nope)'; do
  grep -qF "@@$want@@" $OUT/cmd.txt || { echo "G-CMD FAIL: $want"; cat $OUT/cmd.txt; exit 1; }
done
echo "G-CMD PASS (:revise on/off, :gate off 로 금지 무시, 미지 명령은 unknown)"
# G-CMD-PERSIST: :save/:load 가 문장 로그와 금지를 함께 복원한다
run src/agent/test_cmd_persist_a.l > $OUT/cpa.txt 2>&1 || true
run src/agent/test_cmd_persist_b.l > $OUT/cpb.txt 2>&1 || true
grep -qF '@@CP-SAVE (saved out/repl_store.txt)@@' $OUT/cpa.txt || { echo "G-CMD-PERSIST FAIL save"; cat $OUT/cpa.txt; exit 1; }
for want in 'CP-LOAD (loaded rules 0 sentences 2 atoms 1)' 'CP-SENTS 2' 'CP-NEGS 3' 'CP-HOLDS true'; do
  grep -qF "@@$want@@" $OUT/cpb.txt || { echo "G-CMD-PERSIST FAIL: $want"; cat $OUT/cpb.txt; exit 1; }
done
echo "G-CMD-PERSIST PASS (:save -> :load, 문장 2·금지 3 복원, 사실 유지)"
# G-CMD-QUIT: :quit 이후 줄은 처리되지 않는다
printf 'alice can read report\n:quit\nbob can read report\n' \
  | $MARU $FILES src/agent/test_repl.l > $OUT/quit.txt 2>&1 || true
grep -qF '@@REPL (repl sentences 1 ok 1 other 0 commands 1 atoms 1)@@' $OUT/quit.txt || { echo "G-CMD-QUIT FAIL"; cat $OUT/quit.txt; exit 1; }
echo "G-CMD-QUIT PASS (문장 1·명령 1 에서 종료, 이후 줄 미처리)"
# G-WARRANT: 영장 등급 + 증명탐색 완전성 + 사슬 깊이 (0490/0491/0492)
run src/agent/test_warrant.l > $OUT/warrant.txt 2>&1 || true
run src/agent/test_warrant2.l > $OUT/warrant2.txt 2>&1 || true
for want in 'WR-ADMIT-1 (accept 3)' 'WR-TIER-1 base' 'WR-ADMIT-2 (accept 1)' 'WR-TIER-2 chained' \
            'WR-GAP (18 18)' 'WR-CERT (ok certified)' \
            'W2-A1 (accept 7)' 'W2-A2 (accept 5)' 'W2-A3 (accept 1)' \
            'W2-TIERS (base chained chained)' 'W2-DEPTH (0 1 2)' 'W2-AFTER (chained chained 3)' \
            'W2-OP 3'; do
  if grep -qF "@@$want@@" $OUT/warrant.txt; then continue; fi
  grep -qF "@@$want@@" $OUT/warrant2.txt || { echo "G-WARRANT FAIL: $want"; cat $OUT/warrant.txt $OUT/warrant2.txt; exit 1; }
done
grep -qF '@@WR-AFTER-RETRACT ((' $OUT/warrant.txt || { echo "G-WARRANT FAIL: 철회 후 영장 기록 유실"; cat $OUT/warrant.txt; exit 1; }
echo "G-WARRANT PASS (base/chained, 폐포 18/18 증명, 사슬 깊이 0/1/2, 철회 후 등급 유지)"
# G-DUP: 검증기 단일화(bd-* == l-*) + 경계 크래시 폐쇄 (0489)
run src/agent/test_dup.l > $OUT/dup.txt 2>&1 || true
for want in 'DUP-RULE-GOOD (true true)' 'DUP-RULE-BAD (() ())' 'DUP-RULE-BAD2 (() ())' \
            'DUP-LIST-OK (true true)' 'DUP-LIST-IMP (() ())' 'DUP-ATOM-BAD (() ())' \
            'DUP-ADMIT-BAD (rejected type)' 'DUP-ALIVE true'; do
  grep -qF "@@$want@@" $OUT/dup.txt || { echo "G-DUP FAIL: $want"; cat $OUT/dup.txt; exit 1; }
done
echo "G-DUP PASS (6종 판정 bd-*==l-*, malformed rule -> rejected type, 프로세스 생존)"
# G-COMPACT: 기준 = 직전 버전(0491). 이번 버전은 proof.l 의 규칙 분기 수정만 있어야 한다.
# (0491 트리는 게이트 블록이 중복된 채 배포됐다 — 0492 에서 G-UNIQUE 로 잡고 파일을 재구성했다.)
diff -u ../dlm_v0.0491/src/dlm/proof.l src/dlm/proof.l > $OUT/span_proof.txt 2>&1 || true
diff -u ../dlm_v0.0491/src/dlm/neg.l src/dlm/neg.l > $OUT/span_neg.txt 2>&1 || true
grep -qE '^[+-]' $OUT/span_neg.txt && { echo "G-COMPACT FAIL (neg.l 변경)"; cat $OUT/span_neg.txt; exit 1; }
pa=$(grep -c '^+[^+]' $OUT/span_proof.txt || true)
pd=$(grep -c '^-[^-]' $OUT/span_proof.txt || true)
[[ "$pa" -ge 5 ]] || { echo "G-COMPACT FAIL (proof.l 추가 $pa 줄)"; cat $OUT/span_proof.txt; exit 1; }
grep -qF '(l-unify-atom (l-head r) g (l-subst ()))' $OUT/span_proof.txt || { echo "G-COMPACT FAIL (빈 치환 통일 없음)"; exit 1; }
grep -qF '(l-append (l-pairs (l-nth br 2))' $OUT/span_proof.txt || { echo "G-COMPACT FAIL (치환 병합 없음)"; exit 1; }
echo "G-COMPACT PASS (proof.l 규칙 분기 수정만: 추가 $pa 삭제 $pd, neg.l 불변)"
# G-DEDUCE: Shen defprolog 스타일 절 표면 + DLM 계약(예산/증명서/계층화)
run src/agent/test_deduce.l > $OUT/deduce.txt 2>&1 || true
for want in 'DD-RULES 2' 'DD-OK ok' 'DD-PROOF-DEPTH 4' 'DD-NO (no-match)' \
            'DD-EXH (exhausted)' 'DD-CERT (ok certified)' 'DD-CLOSED (ok closed)' \
            'DD-UNSTRAT (invalid unstratified)'; do
  grep -qF "@@$want@@" $OUT/deduce.txt || { echo "G-DEDUCE FAIL: $want"; cat $OUT/deduce.txt; exit 1; }
done
echo "G-DEDUCE PASS (절 표면 2개, 증명 ok·깊이 4, 실패/예산소진 구분, 증명서 재검, 계층화 위반 invalid)"
# G-ADMIT-EXH: 증명서 판정이 계약 위에 올라가 예산 소진을 구분한다 (0479 H2)
run src/agent/test_admit_exh.l > $OUT/admit_exh.txt 2>&1 || true
for want in 'EX-1 (accept 1)' 'EX-2 (reject exhausted)' 'EX-3 (accept 1)'; do
  grep -qF "@@$want@@" $OUT/admit_exh.txt || { echo "G-ADMIT-EXH FAIL: $want"; cat $OUT/admit_exh.txt; exit 1; }
done
echo "G-ADMIT-EXH PASS (예산 0 -> reject exhausted, 복구 후 재채택: 거부 사유 3종 구분)"
# G-META: 일급 메타프로그램 축약 + LGG (0482)
run src/agent/test_meta.l > $OUT/meta.txt 2>&1 || true
for want in 'ME-LGG (atom can ((var g1) read report))' 'ME-MEM-FACTS 2' 'ME-GEN-FACTS 3' \
            'ME-GEN-RULES 1' 'ME-MEM-TARGET (no-match)' 'ME-DET1 1' 'ME-DEL 1' \
            'ME-CERT (ok certified)'; do
  grep -qF "@@$want@@" $OUT/meta.txt || { echo "G-META FAIL: $want"; cat $OUT/meta.txt; exit 1; }
done
grep -qF '@@ME-GEN-TARGET (ok (pr 0 (((var g1) carol)) ((given mt0))))@@' $OUT/meta.txt || { echo "G-META FAIL (일반화 도달)"; cat $OUT/meta.txt; exit 1; }
grep -qF '@@ME-OVERGEN (ok' $OUT/meta.txt || { echo "G-META FAIL (과잉일반화 관측)"; cat $OUT/meta.txt; exit 1; }
echo "G-META PASS (LGG=can(X,read,report), 암기=no-match/일반화=ok+증명서, 결정적, 과잉일반화 관측)"
# G-DUAL: 이중 복잡도 3-arm + lambda 교차 (0483)
run src/agent/test_dual.l > $OUT/dual.txt 2>&1 || true
for want in 'DC-COST-MEM 3' 'DC-COST-GEN 7' 'DC-COV-MEM 0' 'DC-COV-GEN 2' \
            'DC-L0 2' 'DC-L1 -3' 'DC-L2 -6'; do
  grep -qF "@@$want@@" $OUT/dual.txt || { echo "G-DUAL FAIL: $want"; cat $OUT/dual.txt; exit 1; }
done
grep -qF '@@DC-CAROL (ok' $OUT/dual.txt || grep -qF '@@DC-P3-CAROL (ok' $OUT/dual.txt || { echo "G-DUAL FAIL (일반화 도달)"; cat $OUT/dual.txt; exit 1; }
grep -qF '@@DC-P3-ZZZ (ok' $OUT/dual.txt || { echo "G-DUAL FAIL (과잉일반화 관측)"; cat $OUT/dual.txt; exit 1; }
echo "G-DUAL PASS (cost 3/7, coverage 0/2, lam=0->gen, lam>=1->mem: 교차 0.5, 과잉일반화 잔존)"
# G-DUAL-RATIO: 유리수 lambda 는 정수 스케일로 표현된다 (0483 정정)
run src/agent/test_ratio.l > $OUT/ratio.txt 2>&1 || true
grep -qF 'RT-2G-L1Q ((fact f0 (atom can (alice read report))) (fact f1 (atom can (bob read report))) (fact mt0' $OUT/ratio.txt \
  || { echo "G-DUAL-RATIO FAIL (lam=1/4 에서 gen 선택되어야)"; cat $OUT/ratio.txt; exit 1; }
grep -qF 'RT-2G-L1H ((fact f0 (atom can (alice read report))) (fact f1 (atom can (bob read report))))' $OUT/ratio.txt \
  || { echo "G-DUAL-RATIO FAIL (lam=1/2 에서 mem 으로 뒤집혀야)"; cat $OUT/ratio.txt; exit 1; }
grep -qF 'RT-1G-L1Q ((fact f0 (atom can (alice read report))) (fact f1 (atom can (bob read report))))' $OUT/ratio.txt \
  || { echo "G-DUAL-RATIO FAIL (목표집합 축소 시 교차점 이동)"; cat $OUT/ratio.txt; exit 1; }
echo "G-DUAL-RATIO PASS (lam=1/4 표현 가능·gen 선택, lam=1/2 에서 mem, 목표집합이 교차점을 0.25->0.5 로 이동)"
# G-UNEVAL: (eval (un X)) == X — 상태->텍스트 경로의 불변식 (0484)
run src/agent/test_uneval.l > $OUT/uneval.txt 2>&1 || true
grep -qF '@@UN-ALL true@@' $OUT/uneval.txt || { echo "G-UNEVAL FAIL (코퍼스 round-trip)"; cat $OUT/uneval.txt; exit 1; }
for want in 'UN-SYM quote' 'UN-NIL quote' 'UN-PAIR cons'; do
  grep -qF "@@$want@@" $OUT/uneval.txt || { echo "G-UNEVAL FAIL: $want"; cat $OUT/uneval.txt; exit 1; }
done
echo "G-UNEVAL PASS (8종 round-trip true, 심볼/() -> quote, 쌍 -> cons)"
# G-AUDIT: 증명 의존성 감사 — 관측 밖 합성 사실에 의존하는 일반화를 표시한다 (0485)
run src/agent/test_audit.l > $OUT/audit.txt 2>&1 || true
for want in 'AU-DEPS-GEN (mt0)' 'AU-GEN-AUDIT ()' 'AU-GEN-CERT (ok certified)' \
            'AU-DEPS-MEM (f0)' 'AU-MEM-AUDIT true' 'AU-NARROW ()'; do
  grep -qF "@@$want@@" $OUT/audit.txt || { echo "G-AUDIT FAIL: $want"; cat $OUT/audit.txt; exit 1; }
done
echo "G-AUDIT PASS (일반화 증명 deps=mt0 -> 감사 false/증명서는 ok, 암기 deps=f0 -> true, 관측 축소 시 false)"
# G-AUDIT2: 증명 인코딩 계약 + 공허 통과 차단 (0486)
run src/agent/test_audit2.l > $OUT/audit2.txt 2>&1 || true
for want in 'AUX-SHAPE true' 'AUX-DEPS (mt0)' 'AUX-GEN (rejected (mt0))' \
            'AUX-BAD (invalid shape)' 'AUX-BAD2 (invalid shape)' \
            'AUX-EMPTY (invalid shape)' 'AUX-EMPTY-SHAPE ()' 'AUX-OK (ok (f0))'; do
  grep -qF "@@$want@@" $OUT/audit2.txt || { echo "G-AUDIT2 FAIL: $want"; cat $OUT/audit2.txt; exit 1; }
done
echo "G-AUDIT2 PASS (형태 위반 3종 invalid, 정상은 ok/rejected, 공허 통과 차단)"
# G-BOUNDARY: 비정상 입력은 rejected, 프로세스 생존, 상태 불변 (0487)
run src/agent/test_boundary.l > $OUT/boundary.txt 2>&1 || true
for want in 'BD-OBS-BAD (rejected observation)' 'BD-PAIRS ()' 'BD-ADMIT-TYPE (rejected type)' \
            'BD-LG-TYPE (rejected type)' 'BD-GOAL (rejected goal)' \
            'BD-HOLDS-ARITY (rejected arity)' 'BD-INGEST-ARITY (rejected arity)' \
            'BD-NOARGS (rejected arity)' 'BD-RETRACT-BAD (rejected observation)' \
            'BD-SAVE-TYPE (rejected type)' 'BD-ALIVE true'; do
  grep -qF "@@$want@@" $OUT/boundary.txt || { echo "G-BOUNDARY FAIL: $want"; cat $OUT/boundary.txt; exit 1; }
done
echo "G-BOUNDARY PASS (10종 비정상 입력 rejected, pv-pairs 불변, 세션 생존)"
# G-ALIAS: 무접두 별칭 동작 + 문자/토큰 절감 측정 (0488)
run src/agent/test_alias.l > $OUT/alias.txt 2>&1 || true
grep -qF '@@AL-ALL6 true@@' $OUT/alias.txt || { echo "G-ALIAS FAIL (별칭 동치)"; cat $OUT/alias.txt; exit 1; }
python3 tools/measure_alias.py > $OUT/alias_measure.txt 2>&1
grep -q 'chars 266 -> 218 (-48)' $OUT/alias_measure.txt || { echo "G-ALIAS FAIL (문자 절감 재현)"; cat $OUT/alias_measure.txt; exit 1; }
grep -q 'tokens 104 -> 104 (+0)' $OUT/alias_measure.txt || { echo "G-ALIAS FAIL (토큰 무변화 재현)"; cat $OUT/alias_measure.txt; exit 1; }
grep -q 'P3 in-tree saving 0: SUPPORTED' $OUT/alias_measure.txt || { echo "G-ALIAS FAIL (인트리 0)"; cat $OUT/alias_measure.txt; exit 1; }
grep -E 'calls=|per-call|core arc|P2 |P3 ' $OUT/alias_measure.txt
echo "G-ALIAS PASS (별칭 6종 동치, 문자 -48/12호출, 토큰 프록시 무변화, 인트리 사용 0)"
# G-ADMIT / G-RETRACT
run src/agent/loop_retract_persist.l > $OUT/admit.txt 2>&1 || true
for want in 'S0 (atoms 9 rules 2)' 'ADMIT (accept 2)' 'S1 (atoms 11 rules 3 gp_ac true)' \
            'RETRACT (ok rules 2)' 'S2 (atoms 9 rules 2 gp_ac ())' 'READMIT (accept 2)' 'S3 (atoms 11 rules 3 anc_ad true)'; do
  grep -q "@@$want@@" $OUT/admit.txt || { echo "G-ADMIT FAIL: $want"; cat $OUT/admit.txt; exit 1; }
done
echo "G-ADMIT PASS (채택 9->11, 철회 11->9, 재채택 9->11)"
# G-PERSIST
run src/agent/loop_restore.l > $OUT/restore.txt 2>&1 || true
grep -q '@@LOAD1 (loaded rules 1 sentences 0 atoms 11)@@' $OUT/restore.txt || { echo "G-PERSIST FAIL load"; cat $OUT/restore.txt; exit 1; }
grep -q '@@S1 (atoms 11 rules 3 gp_ac true)@@' $OUT/restore.txt || { echo "G-PERSIST FAIL state"; cat $OUT/restore.txt; exit 1; }
grep -q '@@LOAD2 (loaded rules 1 sentences 0 atoms 11)@@' $OUT/restore.txt || { echo "G-PERSIST FAIL reload"; exit 1; }
grep -q '@@S2 (atoms 11 rules 3 gp_ac true)@@' $OUT/restore.txt || { echo "G-PERSIST FAIL idempotence"; exit 1; }
echo "G-PERSIST PASS (restore 11/3/gp true, reload idempotent)"
# G-LLM-MOCK (로컬 모의, 외부 네트워크 없음)
LLM_MOCK=1 python3 tools/llm_proxy.py 2> $OUT/mock.log & MP=$!
sleep 1.2
run src/agent/test_llm.l > $OUT/llm.txt 2>&1 || true
kill $MP 2>/dev/null || true
grep -q '@@REPLY 10@@' $OUT/llm.txt || { echo "G-LLM-MOCK FAIL"; cat $OUT/llm.txt; exit 1; }
echo "G-LLM-MOCK PASS (MOCK:hello 10바이트)"
# G-ASK: :ask 가 모델 응답을 문장으로 투입한다 (모의 LLM, 어휘 밖 응답은 기권)
LLM_MOCK=1 python3 tools/llm_proxy.py 2> $OUT/mock2.log & MP2=$!
sleep 1.2
run src/agent/test_ask.l > $OUT/ask.txt 2>&1 || true
kill $MP2 2>/dev/null || true
grep -qF '@@ASK-1 (read 1 ok 0 other 1 atoms 0)@@' $OUT/ask.txt || { echo "G-ASK FAIL (모의 응답 1줄이 기권되지 않음)"; cat $OUT/ask.txt; exit 1; }
grep -qF '@@ASK-N 0@@' $OUT/ask.txt || { echo "G-ASK FAIL (로그 불변)"; cat $OUT/ask.txt; exit 1; }
echo "G-ASK PASS (:ask 응답 1줄이 커널을 통과, 'MOCK:bob' 이 어휘 밖이라 기권·로그 불변)"
# G-STALE: 근거를 잃은 영장 보고 (0493)
run src/agent/test_stale.l > $OUT/stale.txt 2>&1 || true
for want in 'ST-A1 (accept 3)' 'ST-FPRE ()' 'ST-FPOST 1' 'ST-FWHY fact' \
            'ST-B1 (accept 3)' 'ST-B2 (accept 1)' 'ST-RPRE ()' 'ST-RPOST 1' 'ST-RWHY rule' \
            'ST-NRULE 3' 'ST-AUDIT-WIDE ok' 'ST-AUDIT-NARROW rejected'; do
  grep -qF "@@$want@@" $OUT/stale.txt || { echo "G-STALE FAIL: $want"; cat $OUT/stale.txt; exit 1; }
done
echo "G-STALE PASS (사실 철회->fact, 규칙 철회->rule, 규칙은 이론에 남음, 채택시점 감사 구분력 0 기록)"
# G-WITHDRAW: 사실 철회 시 영장 의존 규칙 처리 정책 (0494)
run src/agent/test_withdraw.l > $OUT/withdraw.txt 2>&1 || true
for want in 'M0-A1 (accept 3)' 'M0-RET (ok facts 3)' 'M0-RULES 3' 'M0-STALE fact' 'M0-WD 0' \
            'M1-A1 (accept 3)' 'M1-A2 (accept 1)' 'M1-MODE 1' 'M1-WD 2' 'M1-RULES 2' 'M1-STALE 0'; do
  grep -qF "@@$want@@" $OUT/withdraw.txt || { echo "G-WITHDRAW FAIL: $want"; cat $OUT/withdraw.txt; exit 1; }
done
echo "G-WITHDRAW PASS (모드0 표시 3규칙 유지, 모드1 연쇄철회 2건 -> 기저 2규칙, stale 0)"
# G-REDERIVE: 과잉 철회 수정 — 판정은 영장 원자의 잔여 이론 폐포 소속 (0495 관측 -> 0496 수정)
# 0495 는 이 게이트로 **결함**(양 arm 모두 철회)을 고정했다. 0496 이 판정을 동적 폐포로 바꿔
# 기대값을 의식적으로 뒤집는다: A 유지(supported) / A-2 후속 소실 시 철회 / B 철회.
run src/agent/test_rederive.l > $OUT/rederive.txt 2>&1 || true
for want in 'RA-ADMIT ((accept 15) (accept 11))' 'RA-WD 0' 'RA-GP-KEPT true' 'RA-GPXZ true' \
            'RA-WHY supported' 'RA-TIER base' \
            'RA2-WD 1' 'RA2-GP-GONE true' 'RA2-GPXZ ()' 'RA2-STALE 0' \
            'RB-ADMIT ((accept 5) ())' 'RB-WD 1' 'RB-GP-GONE true' 'RB-GPXZ ()' \
            'P4-A-CERT certified' 'P4-B-CERT certified'; do
  grep -qF "@@$want@@" $OUT/rederive.txt || { echo "G-REDERIVE FAIL: $want"; cat $OUT/rederive.txt; exit 1; }
done
echo "G-REDERIVE PASS (A 유지 supported·등급은 스냅샷 base, A-2 연쇄 철회, B 철회; 재인증 기준은 두 arm 모두 certified 라 구분 불가)"
# G-LOOP: 닫힌 연역 학습 루프 3-arm (0497 관측 -> 0498 compose 추가)
# A=암기, B=무작위+커널, C=meta.l(memorize+lg+compose)+유리수 스코어.
run src/agent/test_loop.l > $OUT/loop.txt 2>&1 || true
for want in 'A-ACC 6' 'A-VIOL (0)' 'A-RULES 2' \
            'B-TRY 10' 'B-ADM 2' 'B-ACC 10' 'B-VIOL (0)' 'B-GPATOMS 4' \
            'C-MEMO-FACTS 5' 'C-LG-PAIRS 10' 'C-LG-TRY 10' 'C-LG-ADM 0' \
            'C-HPRED grandparent' 'C-BPRED (parent)' 'C-COMPOSED 3' 'C-COMP-TRY 3' 'C-COMP-ADM 3' \
            'C-RULES 5' 'C-ACC 10' 'C-VIOL (0)' 'C-GP-COUNT 14' \
            'P5-ACC-BEFORE 10' 'P5-RULES-BEFORE 4' 'P5-RET (ok facts 4)' 'P5-ACC-AFTER 9' \
            'P5-STALE 2' 'P5-GAC 0' \
            'X-TRY 3' 'X-ADM 1' 'X-RULES 3' 'X-ACC 10' 'X-GP-COUNT 4'; do
  grep -qF "@@$want@@" $OUT/loop.txt || { echo "G-LOOP FAIL: $want"; cat $OUT/loop.txt; exit 1; }
done
echo "G-LOOP PASS (compose 3제안 3채택 acc 10, 반례 완전 시 1채택·폐포 4; lg 여전히 0/10)"
# G-QUERY: 폐포 차이 질의로 후보 3개 -> 정답 1개 수렴 (0499)
# 지표: 최종 오도출 0·폐포 4, 수렴 질의 수(판별 vs 무작위), 초기 반례 0에서 수렴.
run src/agent/test_query.l > $OUT/query.txt 2>&1 || true
for want in 'Q-CANDS 3' 'Q-UNION 14' 'Q-UNIQUE-EACH (4 5 5)' 'Q-PROHIBITED0 0' \
            'B-ALIVE 1' 'B-QUERIES 1' 'B-GP 4' 'B-OVER 0' \
            'B2-ALIVE 1' 'B2-QUERIES 6' 'B2-GP 4' 'B2-OVER 0' \
            'A-BOTH ((2 2 2 2 2 2 2 2 1 2) 19 10 1)' \
            'A-CEONLY ((2 2 2 2 5 5 2 2 3 2) 27 10 1)' \
            'BMAX-BOTH (1 2 0)' 'BMAX-CEONLY (1 2 0)' \
            'B-GP-FINAL 4' 'B-OVER-FINAL 0' 'X-PREGIVEN 10'; do
  grep -qF "@@$want@@" $OUT/query.txt || { echo "G-QUERY FAIL: $want"; cat $OUT/query.txt; exit 1; }
done
echo "G-QUERY PASS (판별질의 Bmax 2회·B 1회 < 사전반례 10; 초기 반례 0에서도 오도출 0·4원자로 수렴)"

# 코퍼스 생성(결정적): out/synergy/arms/*.l|txt
python3 tools/gen_synergy_corpus.py > $OUT/gen1.txt 2>&1
python3 tools/gen_synergy2.py > $OUT/gen2.txt 2>&1
# G-SYNERGY: 3축(Arc/Shen패턴/Shen절) 조합 행렬 — 토큰 절감 가산성 + 표면 간섭 (0500)
timeout 900 python3 tools/measure_synergy.py > $OUT/synergy.txt 2>&1 || true
for want in 'savings(tokens): A=10 P=81 C=2  AP=91 AC=12 ALL=93' \
            'additive prediction ALL  = sA+sP+sC = 93   actual = 93   gap = +0' \
            'additive prediction AP   = sA+sP    = 91      actual = 91    gap = +0' \
            'additive prediction AC   = sA+sC    = 12      actual = 12    gap = +0' \
            's-var?     base=52 A=52 P=20 C=52 AP=20 AC=52 ALL=20' \
            's-atom?    base=97 A=93 P=48 C=97 AP=44 AC=93 ALL=44' \
            's-rule     base=30 A=30 P=30 C=28 AP=30 AC=28 ALL=28' \
            's-terms    base=21 A=15 P=21 C=21 AP=15 AC=15 ALL=15'; do
  grep -qF "$want" $OUT/synergy.txt || { echo "G-SYNERGY FAIL: $want"; cat $OUT/synergy.txt; exit 1; }
done
grep -q 'DIFF' $OUT/synergy.txt && { echo "G-SYNERGY FAIL: 의미 불일치"; cat $OUT/synergy.txt; exit 1; }
run src/agent/test_syn.l > $OUT/syn.txt 2>&1 || true
for want in 'SYN-PAT-ARC-1 ()' 'SYN-PAT-ARC-2 ()' \
            'SYN-CLAUSE (rule (atom p (X Y)) ((atom q (X Y))))' 'SYN-PATTERN (true ())' \
            'SYN-ARC ((var a) x)' 'SYN-NEST ((() true) (() true))' 'SYN-MATCH-IN-ARC (true ())'; do
  grep -qF "@@$want@@" $OUT/syn.txt || { echo "G-SYNERGY FAIL: $want"; cat $OUT/syn.txt; exit 1; }
done
echo "G-SYNERGY PASS (7arm 의미 동치, 토큰 절감 정확히 가산 gap 0, [...] 패턴 자리 간섭 기록)"
# G-SYNERGY-B: 초가산성 탐색 — 겹침 유형 워크로드 B, gap 0, 런타임 동일 (0501)
timeout 900 python3 tools/measure_synergy2.py > $OUT/synergy2.txt 2>&1 || true
for want in 'base  tokens= 168' 'A     tokens= 150' 'P     tokens= 101' 'C     tokens= 166' \
            'AP    tokens=  83' 'AC    tokens= 148' 'ALL   tokens=  81' \
            'savings A=18 P=67 C=2 AP=85 AC=20 ALL=87' \
            'gap ALL=+0  AP=+0  AC=+0'; do
  grep -qF "$want" $OUT/synergy2.txt || { echo "G-SYNERGY-B FAIL: $want"; cat $OUT/synergy2.txt; exit 1; }
done
grep -q 'DIFF' $OUT/synergy2.txt && { echo "G-SYNERGY-B FAIL: 의미 불일치"; cat $OUT/synergy2.txt; exit 1; }
timeout 900 python3 tools/bench_synergy.py > $OUT/bench.txt 2>&1 || true
for tag in base A P C AP AC ALL; do
  grep -qE "^$tag +[0-9]+ ms  bench_acc=100000$" $OUT/bench.txt || { echo "G-SYNERGY-B FAIL: bench $tag"; cat $OUT/bench.txt; exit 1; }
done
echo "G-SYNERGY-B PASS (워크로드 B 7arm 의미 동치, gap 0, 런타임 7arm bench_acc=100000 동일)"
# G-REPLSH: ./repl.sh 자체가 로드된다 (채널 목록이 최신인지)
printf ':status\n' | timeout 60 bash repl.sh > $OUT/replsh.txt 2>&1 || true
grep -qF 'DLM-READY' $OUT/replsh.txt || { echo "G-REPLSH FAIL (repl.sh 로드 실패)"; cat $OUT/replsh.txt | head -5; exit 1; }
grep -qF 'status facts 0 derived 0 rules 2' $OUT/replsh.txt || { echo "G-REPLSH FAIL (status)"; cat $OUT/replsh.txt; exit 1; }
echo "G-REPLSH PASS (repl.sh 가 최신 채널로 로드되고 :status 응답)"
# G-REPL2: 새 명령(:observe/:round/:warrant/:stale) + 화자 표시 (0503)
run src/agent/test_repl2.l > $OUT/repl2.txt 2>&1 || true
for want in 'R2-OBS (ok facts 1)' 'R2-OBS2 (ok facts 2)' 'R2-STALE (stale ())' \
            'R2-WARRANT (warrant 0 ())' \
            'R2-HELP (help (ask round query yes no cand observe retract warrant stale sources revise gate save load status axiom help quit))' \
            'R2-H (ingested r1 facts 1 rules 0 atoms 6)' 'R2-M (ingested m2 facts 1 rules 0 atoms 7)' \
            'R2-FROMMODEL 1' 'R2-TURNS (r1 m2)'; do
  grep -qF "@@$want@@" $OUT/repl2.txt || { echo "G-REPL2 FAIL: $want"; cat $OUT/repl2.txt; exit 1; }
done
echo "G-REPL2 PASS (:observe/:warrant/:stale/:help, 모델 발화는 m 턴 -> fromModel 1)"
# G-DECOMP: 분해 규칙 라이브러리(decomp.l+데이터)가 deep_sem 과 동치인가 (0504)
run src/agent/test_decomp.l > $OUT/decomp.txt 2>&1 || true
for want in 'DC-EQ (true true true true true)' 'DC-BAD (true true true true true true true)' \
            'DC-CERT-FACT (fact 4 ((r report) (a read) (e alice)))' \
            'DC-CERT-RULE (if-then 10 ((r report) (a read) (e someone) (r summary) (a read) (e someone)))' \
            'DC-CERT-ABSTAIN ()' 'DC-RULES 5'; do
  grep -qF "@@$want@@" $OUT/decomp.txt || { echo "G-DECOMP FAIL: $want"; cat $OUT/decomp.txt; exit 1; }
done
echo "G-DECOMP PASS (규칙 5개 데이터 로드, 5문장+7기권 동치, 인증서=tpl+소비토큰+바인딩)"
# G-FGRAMMAR: 선언적 문법 라이브러리(fgw+fgrammar) 복귀 — 선언 -> 인식기 (0504)
run src/agent/test_fgrammar.l > $OUT/fgrammar.txt 2>&1 || true
for want in 'FG-ACC (true)' 'FG-NO ()' 'FG-DEF yes'; do
  grep -qF "@@$want@@" $OUT/fgrammar.txt || { echo "G-FGRAMMAR FAIL: $want"; cat $OUT/fgrammar.txt; exit 1; }
done
echo "G-FGRAMMAR PASS (선언 S=>N 으로 'cat' 수용·'the' 거부, fg-gen-list 정의됨)"
# G-BASIS: 분해 관측 -> 기저 공리 후보 -> 커널 채택/영장 -> 분해기 반영 -> 홀드아웃 (0505)
run src/agent/test_basis.l > $OUT/basis.txt 2>&1 || true
for want in 'B-BEFORE 0' 'B-BEFORE-NEG 0' \
            'B-OBS ((user carol) (act write) (res budget) (state blocked) (res archive))' \
            'B-ADMIT-USER (accept 1)' 'B-ADMIT-ACT (accept 1)' 'B-ADMIT-RES (accept 2)' 'B-ADMIT-STATE (accept 1)' \
            'B-WARRANT-N 4' 'B-WARRANT-T (base base base base)' \
            'B-AFTER 4' 'B-AFTER-NEG 0' 'B-HOLD-KIND (fact fact state fact)' \
            'B-CE (reject counterexample)' 'B-CE-WARRANT 0' \
            'B-RETRACT-ADMIT (accept 1)' 'B-RETRACT-DERIVED 1' 'B-RETRACT-DERIVED2 0' 'B-RETRACT-HOLD 0' \
            'B-LOG-N 7' 'B-LOG-SHAPE (obs obs obs ax ax ax ax)' 'B-REPLAY-HOLD 4' 'B-REPLAY-CLOS 10'; do
  grep -qF "@@$want@@" $OUT/basis.txt || { echo "G-BASIS FAIL: $want"; cat $OUT/basis.txt; exit 1; }
done
echo "G-BASIS PASS (홀드아웃 0->4, 공리 4채택·영장 base, 반례 거부, 철회 1->0, 경험 재생 4)"
# G-SPATIAL: 2D/3D 공간 라이브러리 가족 불변식 (0506)
run src/agent/test_spatial.l > $OUT/spatial.txt 2>&1 || true
for want in 'SP-G2 (a b 0 3)' 'SP-INV2 true' 'SP-FOLD 6' 'SP-G3 (7 5 0)' 'SP-INV3 true' \
            'SP-TOR (w w w)' 'SP-TOR2 (x x x x)' 'SP-TOR2B (y y)' 'SP-MODNEG (2 0 700)' \
            'SP-SPARSE (v d)' 'SP-NB (4 8 (4 5))' 'SP-LAYER (0 0 7 0)' \
            'SP-MX (9 3 (0 9))' 'SP-CHOOSE (10 20 30)' 'SP-AG 3'; do
  grep -qF "@@$want@@" $OUT/spatial.txt || { echo "G-SPATIAL FAIL: $want"; cat $OUT/spatial.txt; exit 1; }
done
echo "G-SPATIAL PASS (grid2/grid3/torus2 비정방 포함/sparse/nbhd/layer3/matrix + choose-all/agenda + sp-mod 음수)"
# G-WEIGHT: 비결정 선택 -> 커널 판정 -> pref(feat,cell,score) 폐포 조회 -> 4-arm (0508)
run src/agent/test_weights.l > $OUT/weights.txt 2>&1 || true
for want in 'W-VD-N 72' 'W-FEATS (chain starout starin)' 'W-VD-ACCEPTS 12' \
            'W-VD-GOODCELL (5 5 5 5 3 3 3 3 4 4 4 4)' 'W-KCLOS 72' 'W-PREF-N 24' \
            'W-PREF-IN-CLOSURE (4 -4)' 'W-ORDER (5 0 1 2 3 4)' \
            'W-ORDERS ((chain (5 0 1 2 3 4)) (starout (3 0 1 2 4 5)) (starin (4 0 1 2 3 5)) (pooled (3 4 5 0 1 2)))' \
            'W-HELD-WEIGHT 4' 'W-HELD-STATIC 24' \
            'W-MIX-STATIC 30' 'W-MIX-POOLED 12' 'W-MIX-COND 6' 'W-MIX-ORACLE 6'; do
  grep -qF "@@$want@@" $OUT/weights.txt || { echo "G-WEIGHT FAIL: $want"; cat $OUT/weights.txt; exit 1; }
done
echo "G-WEIGHT PASS (3가족 특징조건부: 혼합 정적 30 / 혼합전역 12 / 특징조건부 6 / 오라클 6)"
# G-LINEAR: 원시 정수 특징 + 6x5 선형 행렬(커널 판정 ±feat) 4-arm OOD (0509)
run src/agent/test_linear.l > $OUT/linear.txt 2>&1 || true
for want in 'L-TRAIN (4 4 4)' \
            'L-ID (30 12 6 6)' 'L-SIZE (19 7 11 4)' 'L-NOISE (8 2 10 2)' \
            'L-SIZE-FEATS ((1 0 2 1 2) (1 0 1 2 2) (1 3 1 1 4) (1 0 4 1 4))'; do
  grep -qF "@@$want@@" $OUT/linear.txt || { echo "G-LINEAR FAIL: $want"; cat $OUT/linear.txt; exit 1; }
done
echo "G-LINEAR PASS (ID 30/12/6/6, 크기OOD 19/7/11/4, 잡음OOD 8/2/10/2 — 선형이 OOD 최선)"
# G-LINEAR2: 불균형(8:2:2) + 잡음 3가족 + 1-pass 합산 vs 정수 퍼셉트론 (0510)
run src/agent/test_linear2.l > $OUT/linear2.txt 2>&1 || true
for want in 'L2-STATIC (30 19 30)' 'L2-POOLED (12 7 12)' 'L2-BUCKET (6 11 24)' \
            'L2-BAL-SUM (6 4 8)' 'L2-IMB-SUM (10 7 10)' \
            'L2-BAL-PERC (6 4 14)' 'L2-IMB-PERC (6 4 14)' \
            'L2-ROWS-PERC ((-1 -2 -1 -1 -3) (0 0 0 0 0) (0 0 0 0 0) (0 0 4 -4 0) (0 -4 0 4 0) (1 6 -3 1 3))'; do
  grep -qF "@@$want@@" $OUT/linear2.txt || { echo "G-LINEAR2 FAIL: $want"; cat $OUT/linear2.txt; exit 1; }
done
echo "G-LINEAR2 PASS (불균형: 합산 6->10 악화, 퍼셉트론 6/4 유지; 잡음: 합산 8 < 퍼셉트론 14)"
# G-RANKER: proof.l 절 후보 순서 랭커 — 학습 vs 정적 휴리스틱 (0511)
run src/agent/test_ranker.l > $OUT/ranker.txt 2>&1 || true
for want in 'RK-W (0 -1 1 -1)' 'RK-INPUT 2140' 'RK-H1-LEN 1126' 'RK-H2-SUP 1168' \
            'RK-H3-BOTH 316' 'RK-LEARNED 316' \
            'RK-PER-IN ((5 724) (6 712) (7 704))' 'RK-PER-LR ((5 76) (6 104) (7 136))'; do
  grep -qF "@@$want@@" $OUT/ranker.txt || { echo "G-RANKER FAIL: $want"; cat $OUT/ranker.txt; exit 1; }
done
echo "G-RANKER PASS (학습 (0 -1 1 -1) = H3 316, 입력순서 2140 대비 -85%, 순서 4종 모두 O0-최적 76/104/136)"
# G-ADT: defdata + match-data 전개 시점 완전성 검사 (0512)
run src/agent/test_adt.l > $OUT/adt.txt 2>&1 || true
for want in 'ADT-COLOR (R G B)' 'ADT-DEDUCE (ok no-match exhausted invalid)' \
            'ADT-REAL-DEDUCE ok' 'ADT-STALE (ok rederivable missing-fact missing-rule)'; do
  grep -qF "@@$want@@" $OUT/adt.txt || { echo "G-ADT FAIL: $want"; cat $OUT/adt.txt; exit 1; }
done
if timeout 60 $MARU $FILES src/agent/test_adt_missing.l > $OUT/adm1.txt 2>&1; then
  echo "G-ADT FAIL (DEDUCE-RESULT 누락 케이스가 실패하지 않음)"; cat $OUT/adm1.txt; exit 1
fi
grep -qF 'match-data: non-exhaustive DEDUCE-RESULT missing exhausted' $OUT/adm1.txt || { echo "G-ADT FAIL (msg1)"; head -3 $OUT/adm1.txt; exit 1; }
grep -qF 'ADT-SHOULD-NOT-RUN' $OUT/adm1.txt && { echo "G-ADT FAIL (누락 파일이 실행됨)"; exit 1; }
if timeout 60 $MARU $FILES src/agent/test_adt_missing2.l > $OUT/adm2.txt 2>&1; then
  echo "G-ADT FAIL (STALE 누락 케이스가 실패하지 않음)"; cat $OUT/adm2.txt; exit 1
fi
grep -qF 'match-data: non-exhaustive STALE missing supported' $OUT/adm2.txt || { echo "G-ADT FAIL (msg2)"; head -3 $OUT/adm2.txt; exit 1; }
echo "G-ADT PASS (deduce 4치·stale 4치 match-data 완전, 누락 2종은 로드 실패+메시지)"
# G-GRID: 공리 생성 함수군(3D 84셀) + 커널 판정 가중치 선택 (0514)
run src/agent/test_grid.l > $OUT/grid.txt 2>&1 || true
for want in 'GR-N2 28' 'GR-N3 84' \
            'GR-ACC-CHAIN (1 ((0 0 0)))' 'GR-ACC-STAR (2 ((1 6 0) (1 6 1)))' 'GR-ACC-REV (2 ((2 4 0) (2 4 1)))' \
            'GR-W-CHAIN -4' 'GR-W-STAR (-4 -4)' 'GR-W-REV (-4 -4)' 'GR-W-OTHER -12' \
            'GR-W-MAX -4' 'GR-W-MIN -12' \
            'GR-TOP5 (((0 0 0) -4) ((1 6 0) -4) ((1 6 1) -4) ((2 4 0) -4) ((2 4 1) -4))' \
            'GR-STATIC 192' 'GR-LEARNED 14' 'GR-RANDOM (204 254 108)'; do
  grep -qF "@@$want@@" $OUT/grid.txt || { echo "G-GRID FAIL: $want"; cat $OUT/grid.txt; exit 1; }
done
echo "G-GRID PASS (84셀·수용 1/2/2, 가중치 상위 5셀 -4 vs -12, 홀드아웃 정적 192/무작위 189/학습 14)"
# G-DIALOG: 관측배분을 대화로 — :query/:yes/:no 가 후보를 좁힌다 (0515)
run src/agent/test_dialogue.l > $OUT/dialogue.txt 2>&1 || true
for want in 'DL-Q1 (query ask (atom grandparent (a c)) cands 3)' \
            'DL-Y1 (answer yes (atom grandparent (a c)) cands 1)' \
            'DL-Q2 (query converged cands 1)' 'DL-CAND (cands 1)'; do
  grep -qF "@@$want@@" $OUT/dialogue.txt || { echo "G-DIALOG FAIL: $want"; cat $OUT/dialogue.txt; exit 1; }
done
run src/agent/test_dialogue2.l > $OUT/dialogue2.txt 2>&1 || true
for want in 'DL2-Q1 (query ask (atom grandparent (a c)) cands 3)' \
            'DL2-N1 (answer no (atom grandparent (a c)) cands 2)' \
            'DL2-Q2 (query ask (atom grandparent (a b)) cands 2)' \
            'DL2-N2 (answer no (atom grandparent (a b)) cands 1)' \
            'DL2-Q3 (query converged cands 1)'; do
  grep -qF "@@$want@@" $OUT/dialogue2.txt || { echo "G-DIALOG FAIL: $want"; cat $OUT/dialogue2.txt; exit 1; }
done
echo "G-DIALOG PASS (:yes 1질의 수렴, :no 2질의 수렴 — 시스템이 판별 원자를 골라 묻는다)"
# G-GROWTH: 홀드아웃 관측으로 공리 학습이 새 술어를 몸체로 쓰게 된다 (0517)
run src/agent/test_growth.l > $OUT/growth.txt 2>&1 || true
for want in 'STAGE (grandparent 2 7 4)' 'TIES (grandparent 1)' 'S0-OBS 1' 'S0-CLOS 9' \
            'STAGE (gg 9 28 3)' 'TIES (gg 2)' 'S1-OBS 2' 'S1-CLOS 12' \
            'S1-BODY (parent grandparent)' 'S1-PREDS (parent grandparent gg)'; do
  grep -qF "@@$want@@" $OUT/growth.txt || { echo "G-GROWTH FAIL: $want"; cat $OUT/growth.txt; exit 1; }
done
grep -qF '@@ADOPT (grandparent accept (rule (atom grandparent ((var x1) (var z1))) ((atom parent ((var x1) (var y1))) (atom parent ((var y1) (var z1))))))@@' $OUT/growth.txt || { echo "G-GROWTH FAIL (stage0 rule)"; exit 1; }
grep -qF '@@ADOPT (gg accept (rule (atom gg ((var x8) (var z8))) ((atom parent ((var x8) (var y8))) (atom grandparent ((var y8) (var z8))))))@@' $OUT/growth.txt || { echo "G-GROWTH FAIL (stage1 rule)"; exit 1; }
echo "G-GROWTH PASS (stage0 정답 1/7, stage1 은 grandparent 몸체 필요 — TIES 2 혼합후보, 몸체 (parent grandparent))"
# G-RETRACT-PAIR: :query/:yes 관측배분 + :retract 뒤 :stale 보고 (0519)
run src/agent/test_retract.l > $OUT/retractp.txt 2>&1 || true
for want in 'Q1 (query ask (atom grandparent (a c)) cands 3)' \
            'Y1 (answer yes (atom grandparent (a c)) cands 1)' 'Q2 (query converged cands 1)' \
            'ADMIT (accept 1)' 'S0 (stale ())' 'RET (ok facts 2)'; do
  grep -qF "@@$want@@" $OUT/retractp.txt || { echo "G-RETRACT-PAIR FAIL: $want"; cat $OUT/retractp.txt; exit 1; }
done
grep -qF '@@S1 (stale (((' $OUT/retractp.txt && grep -qF ' fact)' $OUT/retractp.txt || { echo "G-RETRACT-PAIR FAIL (stale fact)"; cat $OUT/retractp.txt; exit 1; }
echo "G-RETRACT-PAIR PASS (:retract b c -> facts 2, 영장 원자 소실로 stale=fact 보고)"
# G-PACKED-CELLS: Maru v0.0002 packed 300k 3D cell arena + kernel-verdict Q16 weights
# + sparse active set + best-first held-out search + atomic checkpoint + Undo Trail
run src/agent/test_packed_grid.l > $OUT/packed_grid.txt 2>&1 || { echo "G-PACKED-CELLS FAIL (run)"; cat $OUT/packed_grid.txt; exit 1; }
for want in 'PG-SHAPE (100 100 30 300000 84 (found 1) () true)' \
            'PG-WEIGHTS (-262144 -262144 -262144 12 4 -786432)' \
            'PG-HELD-LEARNED (2 6 4 12)' \
            'PG-HELD-STATIC (2 80 110 192)' \
            'PG-HELD-RANDOM (204 254 108)' \
            'PG-CP-SAVE 1' \
            'PG-CP-SIZE (4800080 -2)' \
            'PG-CP-LOAD (true 84 -262144 -262144 12 4 (found 1))' \
            'PG-CP-DIM (error dims-mismatch 100 100 30)' \
            'PG-CP-LEARNED 12' \
            'PG-TRAIL-REJECT (() 65536 0)' \
            'PG-TRAIL-ACCEPT (196608 196608 1)'; do
  grep -qF "@@$want@@" $OUT/packed_grid.txt || { echo "G-PACKED-CELLS FAIL: $want"; cat $OUT/packed_grid.txt; exit 1; }
done
echo "G-PACKED-CELLS PASS (300k packed cells 4.8MB, 84 active sparse, Q16 learned 12 vs static 192 vs random 204/254/108, checkpoint 4800080B roundtrip, trail rollback/commit)"

# G-COND-ROUTING: 0560 fixed experiment 1 — corrected descending top-K + template-zone blocks
# + native mb-grid-dot-q16 scoring + sort oracle + timing separation.
timeout 400 $MARU $FILES src/agent/test_cond_routing.l > $OUT/cond_routing.txt 2>&1 || { echo "G-COND-ROUTING FAIL (run)"; tail -20 $OUT/cond_routing.txt; exit 1; }
for want in 'CR-ARENA (4 7 432 12096 12096 (found 1) (found 1))' \
            'CR-TRAIN (20 2016 (-262144 524288 -786432 -786432 -786432) (-786432 -524288 -1310720 -1310720 -2359296) (-786432 -524288 -1310720 -1310720 -2359296))' \
            'CR-ID ((34 2 34 (1 1 8 8 8 8)) (14 6 14 (1 1 4 4 2 2)) (6 6 6 (1 1 1 1 1 1)))' \
            'CR-SIZE ((25 1 25 (8 8 1 8)) (11 4 11 (4 2 1 4)) (4 4 4 (1 1 1 1)))' \
            'CR-NOISE ((16 0 16 (8 8)) (4 2 4 (2 2)) (6 2 6 (3 3)))' \
            'CR-RANDOM ((48 0 48 (8 8 8 8 8 8)) (48 0 48 (8 8 8 8 8 8)) (48 0 48 (8 8 8 8 8 8)))' \
            'CR-CURVE ((1 1 4 4 2 2) (1 1 1 1 1 1))' \
            'CR-SORT (true true ((100 . 10) (90 . 5) (80 . 7) (70 . 3) (60 . 8)) 5)' \
            'CR-CP-SAVE 1' \
            'CR-CP-SIZE (435536 -2)' \
            'CR-CP-LOAD (true 12096 (-262144 524288 -786432 -786432 -786432) (-786432 -524288 -1310720 -1310720 -2359296) (found 1))' \
            'CR-CP-ROUTE true'; do
  grep -qF "@@$want@@" $OUT/cond_routing.txt || { echo "G-COND-ROUTING FAIL: $want"; cat $OUT/cond_routing.txt; exit 1; }
done
echo "G-COND-ROUTING PASS (0559 sorting bug fixed: ID vector 6/6 att6, SIZE vector 4/4 att4, NOISE 2/2; scalar ID 14/6/SIZE 11/4/NOISE 4/2; sort oracle true; CP 435536B)"

# G-COND-TIMING: routing-only vs kernel admit-rule wall time separation
python3 tools/measure_cond_time.py > $OUT/cond_time.txt 2>&1 || { echo "G-COND-TIMING FAIL"; cat $OUT/cond_time.txt; exit 1; }
grep -q '^COND-TIMING ' $OUT/cond_time.txt || { echo "G-COND-TIMING FAIL (no timing line)"; cat $OUT/cond_time.txt; exit 1; }
echo "G-COND-TIMING PASS ($(cat $OUT/cond_time.txt))"

# G-TOPO: experiment 2 — 3D-Topo vs Flat vs 3D-Shuffled transfer falsification
timeout 300 $MARU $FILES src/agent/test_topo.l > $OUT/topo.txt 2>&1 || { echo "G-TOPO FAIL (run)"; tail -20 $OUT/topo.txt; exit 1; }
for want in 'TP-TRAIN (10 1008)' \
            'TP-TARGET-RANKS ((31 2 19) (14 4 56) (137 62 23))' \
            'TP-FLAT (10 2 10 (1 1 8))' \
            'TP-TOPO (10 2 10 (1 1 8))' \
            'TP-SHUF (24 0 24 (8 8 8))'; do
  grep -qF "@@$want@@" $OUT/topo.txt || { echo "G-TOPO FAIL: $want"; cat $OUT/topo.txt; exit 1; }
done
echo "G-TOPO PASS (hypothesis REJECTED: 3D-Topo==Flat att10 hits2/3 (target ranks topo 14/4/56 vs flat 31/2/19); Shuffled 0/3; 3D topology gives no flat-falsifying gain)"

# G-BASIS-CELL: 0561 content-keyed basis cells born at kernel-certified admit-rule.
# Checks dialectic birth/merge, checkpoint roundtrip, :retract stale decay, geo LOOCV
# (TP3/FP0/FN0), one merged cell, and shuffled-observation control collapse.
timeout 180 $MARU $FILES src/agent/test_basis_cell.l > $OUT/basis_cell.txt 2>&1 || { echo "G-BASIS-CELL FAIL (run)"; tail -30 $OUT/basis_cell.txt; exit 1; }
for want in \
  'BC-OBS1 (ok facts 1)' 'BC-OBS2 (ok facts 2)' 'BC-ADMIT1 (accept 1)' \
  'BC-BIRTH (1 1 3277428280 65536 1 1 1 0 0)' \
  'BC-ROUTE1 ((3277428280 65536))' 'BC-ADMIT2 (accept 1)' \
  'BC-MERGE (1 131072 2 2 1)' 'BC-SAVE (saved 1 1)' 'BC-LOAD (loaded 1 1)' \
  'BC-CP (1 1 131072 2 2 ra11:grandparent;2;v0;v1;|2||a6:parent;2;v0;v2;|a6:parent;2;v2;v1; 2 true)' \
  'BC-STALE-BEFORE (((3277428280 65536)) 1 65536)' 'BC-STALE-RET (ok facts 1)' \
  'BC-STALE-AFTER (() 2 0 1 1)' \
  'BC-GEO-FOLDS (Japan India China)' \
  'BC-GEO-FOLD (Japan (1 0 0 (accept 2) 2783960547 1 65536 1))' \
  'BC-GEO-FOLD (India (1 0 0 (accept 2) 2783960547 1 131072 2))' \
  'BC-GEO-FOLD (China (1 0 0 (accept 2) 2783960547 1 196608 3))' \
  'BC-GEO-CV (3 0 0)' \
  'BC-GEO-CELLS (1 1 196608 3 3 0)' \
  'BC-GEO-MERGE (true true true true)' \
  'BC-GEO-ROUTE ((2783960547 196608))' \
  'BC-GEO-SAVE (saved 1 1)' 'BC-GEO-LOAD (loaded 1 1)' \
  'BC-GEO-CP (1 1 196608 3 3 true 3)' \
  'BC-GEO-STALE ((2783960547 fact 131072))' \
  'BC-GEO-STALE-STATE (2 131072 1 ())' \
  'BC-SHUF-CV (0 0 3)' 'BC-SHUF-CELLS (0 0)' \
  'BC-CHAIN-R1 (accept 2)' 'BC-CHAIN-R2 (accept 1)' \
  'BC-CHAIN-R2-WARRANT (1 chained)' \
  'BC-CHAIN-R2-PARENT (3277428280 2346304234 3277428280 (3277428280))' \
  'BC-ALPHA-KEYEQ true' 'BC-ALPHA-ADMIT2 (accept 1)' \
  'BC-ALPHA-MERGE (1 131072 2)' 'BC-ALPHA-STALE ()' \
  'BC-ALPHA-STATE (1 131072 ((3277428280 131072)))' \
  'BC-CONTCTRL-CV (0 0 3)' 'BC-CONTCTRL-CELLS (0 0)' \
  'BC-REVIVE-ADMIT1 (accept 1)' 'BC-REVIVE-RET1 (ok facts 1)' \
  'BC-REVIVE-RETRULE (rules 0)' 'BC-REVIVE-STALE1 (2 0 1)' \
  'BC-REVIVE-ADMIT2 (accept 1)' \
  'BC-REVIVE-AFTER-ADMIT2 (1 65536 2)' 'BC-REVIVE-SYNC ()' \
  'BC-REVIVE-STATE (1 65536 0)' 'BC-REVIVE-ROUTE ((3277428280 65536))'; do
  grep -qF "@@$want@@" $OUT/basis_cell.txt || { echo "G-BASIS-CELL FAIL: $want"; cat $OUT/basis_cell.txt; exit 1; }
done
echo "G-BASIS-CELL PASS (content-key cell birth/merge, packed arena+checkpoint, :retract stale weight 196608->131072 & route empty, geo LOOCV TP3/FP0/FN0 1 cell merged 3x, shuffled control 0 cells/TP0/FN3)"

# G-AXIOM-DIALOG: web/LLM/human/DLM dialogue learns axiom status/warrant/retraction
timeout 180 $MARU $FILES src/agent/test_axiom_dialog.l > $OUT/axiom_dialog.txt 2>&1 || { echo "G-AXIOM-DIALOG FAIL (run)"; cat $OUT/axiom_dialog.txt; exit 1; }
for want in \
  'LLM-PROP (llm-propose ax1 1312701400 hypothesis open)' \
  'WEB-SUP (web-support ax2 3277428280 empirical supported (ok 1))' \
  'QUERY (query ax3 witness (atom grandparent (a c)) r1 3277428280 r2 1312701400)' \
  'HUMAN-DENY (human-deny ax4 1312701400 rejected)' \
  'HUMAN-CONFIRM (human-confirm ax5 3277428280 axiom admit (accept 1))' \
  'SUMM-GOOD (entry 3277428280 axiom axiom web 1 llm 0 human 1 reject 0 admitted true)' \
  'SUMM-WRONG (entry 1312701400 rejected human-deny web 0 llm 1 human 0 reject 1 admitted ())' \
  'HOLDS1 true' 'ROUTE1 ((3277428280 131072))' 'RET (ok facts 1)' \
  'REFRESH (refresh 3277428280 rejected stale-or-reject (reject vacuous))' \
  'SUMM-AFTER (entry 3277428280 rejected stale-or-reject web 1 llm 0 human 1 reject 0 admitted ())' \
  'HOLDS2 ()' 'LOGCOUNT 5'; do
  grep -qF "@@$want@@" $OUT/axiom_dialog.txt || { echo "G-AXIOM-DIALOG FAIL: $want"; cat $OUT/axiom_dialog.txt; exit 1; }
done
echo "G-AXIOM-DIALOG PASS (LLM wrong hypothesis denied, web support empirical, human confirm -> axiom, witness query, retraction -> stale/rejected)"

# G-AXIOM-REPL: actual dlm REPL stdin stream (:observe/:axiom), Lisp closure/eval/un
printf ':observe a b\n:observe b c\n:axiom llm A2\n:axiom web G https://example.test/kin\n:axiom query G A2\n:axiom deny A2 wrong definition\n:axiom confirm G definition parent of parent\n:axiom prove G a c\n:axiom summary G\n:axiom log\n' | timeout 120 $MARU $FILES src/agent/axiom_repl_run.l > $OUT/axiom_repl.txt 2>&1 || { echo "G-AXIOM-REPL FAIL (run)"; cat $OUT/axiom_repl.txt; exit 1; }
for want in \
  'AX-REPL-READY (facts 0 derived 0 rules 2)' \
  'CMD (llm-propose ax1 895198197 hypothesis open)' \
  'CMD (web-support ax2 3277428280 empirical supported (ok 1))' \
  'CMD (query ax3 witness (atom grandparent (a c)) r1 3277428280 r2 895198197)' \
  'CMD (human-deny ax4 895198197 rejected)' \
  'CMD (human-confirm ax5 3277428280 axiom admit (accept 1))' \
  'AX-REPL-OUT (repl sentences 0 ok 0 other 0 commands 10 atoms 6)' \
  'AX-REPL-STATE (facts 2 derived 6 rules 3)' \
  'AX-REPL-SUMM-G (entry 3277428280 axiom axiom web 1 llm 0 human 1 reject 0 admitted true)' \
  'AX-REPL-SUMM-A2 (entry 895198197 rejected human-deny web 0 llm 1 human 0 reject 1 admitted ())' \
  'AX-REPL-HOLDS true' 'AX-REPL-LOG 5' \
  'AX-REPL-CLOSURE (ok (atom grandparent (a c)) (pr 2 (((var y) b) ((var z) c) ((var x) a)) ((given f0) (given f1))) true)' \
  'AX-REPL-FORM-RT true'; do
  grep -qF "@@$want@@" $OUT/axiom_repl.txt || { echo "G-AXIOM-REPL FAIL: $want"; cat $OUT/axiom_repl.txt; exit 1; }
done
echo "G-AXIOM-REPL PASS (stdin REPL :observe/:axiom 10 commands, Lisp rule closure proof true, eval/un roundtrip true)"
# G-DLM-BREVITY: Maru v0.0006 brevity pack works inside the DLM channel and axiom layer
source tools/maru_env.sh
run src/agent/test_brevity_dlm.l > $OUT/brevity_dlm.txt 2>&1 || { echo "G-DLM-BREVITY FAIL (run)"; cat $OUT/brevity_dlm.txt; exit 1; }
for want in 'DLM-BREV-DO 3' 'DLM-BREV-LET1 15' 'DLM-BREV-ASSIGN (3 7)' \
            'DLM-BREV-EACH (4 3 2)' 'DLM-BREV-THREAD 11' \
            'DLM-BREV-THREADLAST (4 6)' 'DLM-BREV-IFSTAR b' \
            'DLM-BREV-SUMM (entry 3277428280 axiom axiom web 0 llm 0 human 1 reject 0 admitted true)' \
            'DLM-BREV-LOG 1'; do
  grep -qF "@@$want@@" $OUT/brevity_dlm.txt || { echo "G-DLM-BREVITY FAIL: $want"; cat $OUT/brevity_dlm.txt; exit 1; }
done
echo "G-DLM-BREVITY PASS (do/let1/each/:=/->/->>/if* + axiom confirm/summary/log on Maru v0.0006)"
# G-AXIOM-PERSIST: actual two-process REPL save/load of axiom state + admitted axiom restoration
printf ':observe a b\n:observe b c\n:axiom llm A2\n:axiom web G https://example.test/kin\n:axiom query G A2\n:axiom deny A2 wrong definition\n:axiom confirm G definition parent of parent\n:save out/axiom_persist_state.l\n' | timeout 120 $MARU $FILES src/agent/axiom_persist_a.l > out/axiom_persist_a.txt 2>&1 || { echo "G-AXIOM-PERSIST FAIL (A run)"; cat out/axiom_persist_a.txt; exit 1; }
for want in 'PX-A-SUMM (entry 3277428280 axiom axiom web 1 llm 0 human 1 reject 0 admitted true)' 'PX-A-LOG 5' 'PX-A-TURN 5' 'PX-A-SOURCES (https://example.test/kin)' 'PX-A-BCSAVE (saved 1 1)'; do
  grep -qF "@@$want@@" out/axiom_persist_a.txt || { echo "G-AXIOM-PERSIST FAIL A: $want"; cat out/axiom_persist_a.txt; exit 1; }
done
printf ':load out/axiom_persist_state.l\n' | timeout 120 $MARU $FILES src/agent/axiom_persist_b.l > out/axiom_persist_b.txt 2>&1 || { echo "G-AXIOM-PERSIST FAIL (B run)"; cat out/axiom_persist_b.txt; exit 1; }
for want in 'PX-B-SUMM-G (entry 3277428280 axiom axiom web 1 llm 0 human 1 reject 0 admitted true)' 'PX-B-SUMM-A2 (entry 895198197 rejected human-deny web 0 llm 1 human 0 reject 1 admitted ())' 'PX-B-LOG 5' 'PX-B-TURN 5' 'PX-B-SOURCES (https://example.test/kin)' 'PX-B-HOLDS true' 'PX-B-ADMITTED true'; do
  grep -qF "@@$want@@" out/axiom_persist_b.txt || { echo "G-AXIOM-PERSIST FAIL B: $want"; cat out/axiom_persist_b.txt; exit 1; }
done
python3 - <<'PY2'
from pathlib import Path
Path("out/axiom_persist_legacy.l").write_text(
    '(set pv-pairs (list (list "a" "b") ))\n'
    '(set pv-admitted (list ))\n'
    '(set pv-sentences (list ))\n'
    '(set pv-prov (list ))\n')
PY2
printf ':load out/axiom_persist_legacy.l\n' | timeout 120 $MARU $FILES src/agent/axiom_legacy_check.l > out/axiom_persist_legacy.txt 2>&1 || { echo "G-AXIOM-PERSIST FAIL (legacy run)"; cat out/axiom_persist_legacy.txt; exit 1; }
grep -qF '@@PX-L-AX (0 0 0 ())@@' out/axiom_persist_legacy.txt || { echo "G-AXIOM-PERSIST FAIL legacy"; cat out/axiom_persist_legacy.txt; exit 1; }
echo "G-AXIOM-PERSIST PASS (2-process REPL save/load axioms/log/turn/sources, admitted rule restored, legacy empty)"
# G-AXIOM-TRANSFER: canonical schema key survives alpha-renaming; persisted axiom + basis cell
timeout 120 $MARU $FILES src/agent/axiom_transfer.l > out/axiom_transfer.txt 2>&1 || { echo "G-AXIOM-TRANSFER FAIL (run)"; cat out/axiom_transfer.txt; exit 1; }
for want in 'TR-KEY 3277428280' 'TR-SUMM (entry 3277428280 axiom axiom web 1 llm 0 human 1 reject 0 admitted ())' 'TR-CELL (1 2 2 1)' 'TR-LOG 5'; do
  grep -qF "@@$want@@" out/axiom_transfer.txt || { echo "G-AXIOM-TRANSFER FAIL: $want"; cat out/axiom_transfer.txt; exit 1; }
done
echo "G-AXIOM-TRANSFER PASS (alpha-renamed rule same bc-schema-key; persisted axiom summary class; active cell)"
# G-AXIOM-BENCH: noisy multi-party held-out dialogue through actual REPL stdin + shuffled control
python3 tools/run_axiom_repl_bench.py > out/axiom_bench_gate.txt 2>&1 || { echo "G-AXIOM-BENCH FAIL"; cat out/axiom_bench_gate.txt; exit 1; }
grep -qF 'AXIOM-BENCH aligned 3 1 1 3 P=0.750 R=0.750 F1=0.750' out/axiom_bench_gate.txt || { echo "G-AXIOM-BENCH FAIL aligned"; cat out/axiom_bench_gate.txt; exit 1; }
grep -qF 'AXIOM-BENCH shuffled 1 3 3 1 P=0.250 R=0.250 F1=0.250' out/axiom_bench_gate.txt || { echo "G-AXIOM-BENCH FAIL shuffled"; cat out/axiom_bench_gate.txt; exit 1; }
grep -qF 'AXIOM-BENCH PASS' out/axiom_bench_gate.txt || { echo "G-AXIOM-BENCH FAIL gate"; cat out/axiom_bench_gate.txt; exit 1; }
echo "G-AXIOM-BENCH PASS (4 REPL episodes noisy parties: aligned TP3/FP1/FN1/TN3 P/R/F1=.750; shuffled P/R/F1=.250)"
# G-WEB-LOOP: cached web search -> nondet extraction -> kernel gate -> surface answer/roundtrip
printf ':websearch water\n:webask water\n' | timeout 120 $MARU $FILES src/agent/web_loop_run.l > out/web_repl_dialog.txt 2>&1 || { echo "G-WEB-LOOP FAIL (repl run)"; cat out/web_repl_dialog.txt; exit 1; }
grep -qF '@@WEB-OUT (repl sentences 0 ok 0 other 0 commands 2 atoms 3)@@' out/web_repl_dialog.txt || { echo "G-WEB-LOOP FAIL repl out"; cat out/web_repl_dialog.txt; exit 1; }
grep -qF '@@CMD water has tension.; water can dissolve salt.; water is liquid.@@' out/web_repl_dialog.txt || { echo "G-WEB-LOOP FAIL answer"; cat out/web_repl_dialog.txt; exit 1; }
for want in 'WEB-ATOM have:water:tension' 'WEB-ATOM can:water:dissolve:salt' 'WEB-ATOM liquid:water' 'WEB-OBS 3' 'WEB-PROV 3' 'WEB-RT true'; do
  grep -qF "@@$want@@" out/web_repl_dialog.txt || { echo "G-WEB-LOOP FAIL: $want"; cat out/web_repl_dialog.txt; exit 1; }
done
python3 tools/run_web_loop_bench.py > out/web_loop_bench_gate.txt 2>&1 || { echo "G-WEB-LOOP FAIL bench"; cat out/web_loop_bench_gate.txt; exit 1; }
grep -qF 'WEB-BENCH det    TP4 FP3 FN4 P=0.571 R=0.500' out/web_loop_bench_gate.txt || { echo "G-WEB-LOOP FAIL det"; cat out/web_loop_bench_gate.txt; exit 1; }
grep -qF 'WEB-BENCH nondet TP8 FP0 FN0 P=1.000 R=1.000' out/web_loop_bench_gate.txt || { echo "G-WEB-LOOP FAIL nondet"; cat out/web_loop_bench_gate.txt; exit 1; }
grep -qF 'WEB-BENCH PASS' out/web_loop_bench_gate.txt || { echo "G-WEB-LOOP FAIL gate"; cat out/web_loop_bench_gate.txt; exit 1; }
echo "G-WEB-LOOP PASS (cached search + choice-stream nondet extraction TP8 FP0 P/R=1.0 vs det TP4 FP3 P=.571 R=.5; 3 REPL answers roundtrip)"
# G-LANG-LOOP: REPL probe/learn/self-test language acquisition + held-out + shuffled + persistence
python3 tools/run_lang_loop_bench.py > out/lang_loop_bench_gate.txt 2>&1 || { echo "G-LANG-LOOP FAIL"; cat out/lang_loop_bench_gate.txt; exit 1; }
grep -qF 'LANG-BENCH baseline  parse=0 gen=0 total=0/8' out/lang_loop_bench_gate.txt || { echo "G-LANG-LOOP FAIL baseline"; cat out/lang_loop_bench_gate.txt; exit 1; }
grep -qF 'LANG-BENCH acquire   parse=4 gen=4 total=8/8 probes=4 learn=4 done=True selftest=[(1, 1), (2, 2), (3, 3), (4, 4), (4, 4)]' out/lang_loop_bench_gate.txt || { echo "G-LANG-LOOP FAIL acquire"; cat out/lang_loop_bench_gate.txt; exit 1; }
grep -qF 'LANG-BENCH shuffled  parse=0 gen=0 total=0/8' out/lang_loop_bench_gate.txt || { echo "G-LANG-LOOP FAIL shuffled"; cat out/lang_loop_bench_gate.txt; exit 1; }
grep -qF 'LANG-BENCH persisted parse=4 gen=4 total=8/8' out/lang_loop_bench_gate.txt || { echo "G-LANG-LOOP FAIL persisted"; cat out/lang_loop_bench_gate.txt; exit 1; }
grep -qF 'LANG-BENCH PASS' out/lang_loop_bench_gate.txt || { echo "G-LANG-LOOP FAIL gate"; cat out/lang_loop_bench_gate.txt; exit 1; }
echo "G-LANG-LOOP PASS (REPL probe/learn 4 templates; baseline 0/8, acquire 8/8, shuffled 0/8, persisted 8/8; selftest 1..4)"
# G-DED-LANG: deductive multi-example LGG + negative retraction in Maru/DLM REPL
python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_gate.txt 2>&1 || { echo "G-DED-LANG FAIL"; cat out/ded_lang_bench_gate.txt; exit 1; }
grep -qF 'DEDLANG baseline  2/8' out/ded_lang_bench_gate.txt || { echo "G-DED-LANG FAIL baseline"; cat out/ded_lang_bench_gate.txt; exit 1; }
grep -qF 'DEDLANG oneshot   5/8' out/ded_lang_bench_gate.txt || { echo "G-DED-LANG FAIL oneshot"; cat out/ded_lang_bench_gate.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8 status=(2, 4, 3, 1, 1)' out/ded_lang_bench_gate.txt || { echo "G-DED-LANG FAIL deductive"; cat out/ded_lang_bench_gate.txt; exit 1; }
grep -qF 'DEDLANG persisted 8/8' out/ded_lang_bench_gate.txt || { echo "G-DED-LANG FAIL persisted"; cat out/ded_lang_bench_gate.txt; exit 1; }
grep -qF 'DEDLANG PASS' out/ded_lang_bench_gate.txt || { echo "G-DED-LANG FAIL gate"; cat out/ded_lang_bench_gate.txt; exit 1; }
echo "G-DED-LANG PASS (mechanical 2/8, one-shot 5/8, deductive 8/8; neg retraction rev=1; persisted 8/8)"
echo "V0568-AGENT-ALL-PASS"
