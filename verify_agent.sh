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
BASE0491=../dlm_v0.0491
[[ -d "$BASE0491" ]] || BASE0491=../BACKUP/dlm_v0.0491
diff -u "$BASE0491/src/dlm/proof.l" src/dlm/proof.l > $OUT/span_proof.txt 2>&1 || true
diff -u "$BASE0491/src/dlm/neg.l" src/dlm/neg.l > $OUT/span_neg.txt 2>&1 || true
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
# G-LIVE-BASELINE: recorded live web + live LLM-DLM REPL baseline artifacts
python3 tools/check_live_baseline_record.py > out/live_baseline_record.txt 2>&1 || { echo "G-LIVE-BASELINE FAIL"; cat out/live_baseline_record.txt; exit 1; }
grep -qF 'LIVE-BASELINE-RECORD PASS' out/live_baseline_record.txt || { echo "G-LIVE-BASELINE FAIL gate"; cat out/live_baseline_record.txt; exit 1; }
echo "G-LIVE-BASELINE PASS (recorded live HTTPS Water/Ice provenance+obs+answers and live LLM deepseek dialogue :round accept/warrant/:ask/:retract stale)"
# G-WEB-SCALE-LADDER: real cached web observation stream 2 -> 6 -> 11 pages in REPL
python3 tools/run_scale_ladder_bench.py > out/scale_ladder_gate.txt 2>&1 || { echo "G-WEB-SCALE-LADDER FAIL"; cat out/scale_ladder_gate.txt; exit 1; }
grep -qF 'SCALE-LADDER N=11 pages=11 obs=24 admitted=24 rejected=0 templates=20 prov=11 lparse=4 mparse=16 gencov=4 genrt=4 genexact=0 mgenrt=21 mgenexact=0' out/scale_ladder_gate.txt || { echo "G-WEB-SCALE-LADDER FAIL n11"; cat out/scale_ladder_gate.txt; exit 1; }
grep -qF 'SCALE-LADDER PASS' out/scale_ladder_gate.txt || { echo "G-WEB-SCALE-LADDER FAIL gate"; cat out/scale_ladder_gate.txt; exit 1; }
echo "G-WEB-SCALE-LADDER PASS (2->6->11 pages: obs 6/13/24, templates 6/11/20, prov 2/6/11, heldout lparse 3/3/4, gen roundtrip 100% covered, persistence parity)"
# G-ACTIVE-WEB-CURRICULUM: sequential vs novelty-selected live-fetched corpus ladder
python3 tools/run_active_curriculum_bench.py > out/active_curriculum_gate.txt 2>&1 || { echo "G-ACTIVE-WEB-CURRICULUM FAIL"; cat out/active_curriculum_gate.txt; exit 1; }
grep -qF 'ACTIVE-seq N=12 pages=12 obs=22 admitted=22 rejected=0 templates=8 preds=8 prov=12 lparse=13 mparse=27 gencov=13 genrt=13 genexact=0 mgenrt=27 mgenexact=0' out/active_curriculum_gate.txt || { echo "G-ACTIVE-WEB-CURRICULUM FAIL seq12"; cat out/active_curriculum_gate.txt; exit 1; }
grep -qF 'ACTIVE-active N=12 pages=12 obs=45 admitted=44 rejected=1 templates=20 preds=20 prov=12 lparse=15 mparse=27 gencov=15 genrt=15 genexact=0 mgenrt=27 mgenexact=0' out/active_curriculum_gate.txt || { echo "G-ACTIVE-WEB-CURRICULUM FAIL act12"; cat out/active_curriculum_gate.txt; exit 1; }
grep -qF 'ACTIVE PASS' out/active_curriculum_gate.txt || { echo "G-ACTIVE-WEB-CURRICULUM FAIL gate"; cat out/active_curriculum_gate.txt; exit 1; }
echo "G-ACTIVE-WEB-CURRICULUM PASS (33-page live corpus; 12-page budget: seq templates 8 vs active 20, active heldout lparse 15 vs 13, gen roundtrip 100% covered, persistence parity)"
# G-COMPETING-AXIOM-REVISION: competing axiom theories over real geo facts -> proof graphs -> constraints/revision
python3 tools/run_axiom_revision_bench.py > out/axiom_rev_bench_gate.txt 2>&1 || { echo "G-COMPETING-AXIOM-REVISION FAIL"; cat out/axiom_rev_bench_gate.txt; exit 1; }
grep -qF 'AXREV oracle counts' out/axiom_rev_bench_gate.txt || { echo "G-COMPETING-AXIOM-REVISION FAIL oracle"; cat out/axiom_rev_bench_gate.txt; exit 1; }
grep -qF 'paris->europe= True' out/axiom_rev_bench_gate.txt || { echo "G-COMPETING-AXIOM-REVISION FAIL oracle-edge"; cat out/axiom_rev_bench_gate.txt; exit 1; }
grep -qF 'AXREV PASS' out/axiom_rev_bench_gate.txt || { echo "G-COMPETING-AXIOM-REVISION FAIL gate"; cat out/axiom_rev_bench_gate.txt; exit 1; }
echo "G-COMPETING-AXIOM-REVISION PASS (5 theories proof graphs T0..T4 edges 29/50/57/227/65; negatives leave T0/T1 underdetermined; positive selects T1 proof graph; revision/persistence)"
# G-PROOF-GRAPH-STORE: save/load/verify explicit proof-graph snapshot + tamper rejection
python3 tools/run_proof_graph_store_bench.py > out/proof_graph_store_gate.txt 2>&1 || { echo "G-PROOF-GRAPH-STORE FAIL"; cat out/proof_graph_store_gate.txt; exit 1; }
grep -qF 'PGSTORE save_T1' out/proof_graph_store_gate.txt || { echo "G-PROOF-GRAPH-STORE FAIL save"; cat out/proof_graph_store_gate.txt; exit 1; }
grep -qF 'PGSTORE fresh_load' out/proof_graph_store_gate.txt || { echo "G-PROOF-GRAPH-STORE FAIL load"; cat out/proof_graph_store_gate.txt; exit 1; }
grep -qF 'PGSTORE tamper' out/proof_graph_store_gate.txt || { echo "G-PROOF-GRAPH-STORE FAIL tamper"; cat out/proof_graph_store_gate.txt; exit 1; }
grep -qF 'PGSTORE PASS' out/proof_graph_store_gate.txt || { echo "G-PROOF-GRAPH-STORE FAIL gate"; cat out/proof_graph_store_gate.txt; exit 1; }
echo "G-PROOF-GRAPH-STORE PASS (T1 proof graph saved edges=50 proofs=50 hash=3414384904; fresh load/proof ok; tampered hash rejected; bogus format rejected; infeasible T2 save rejected)"
# G-LLVM-SUBSET-PROOF-GRAPH: structured Maru LLVM IR subset -> proof graph/type/phi/tail obligations
python3 tools/run_ir_proof_graph_bench.py > out/ir_proof_graph_gate.txt 2>&1 || { echo "G-LLVM-SUBSET-PROOF-GRAPH FAIL"; cat out/ir_proof_graph_gate.txt; exit 1; }
grep -qF 'IRGRAPH build (irstatus ok functions 3 blocks 8 instrs 24 nodes 31 edges 33 rules 5 hash 1467244232)' out/ir_proof_graph_gate.txt || { echo "G-LLVM-SUBSET-PROOF-GRAPH FAIL build"; cat out/ir_proof_graph_gate.txt; exit 1; }
grep -qF 'IRGRAPH bad_phi (irbuild fail errors 1 first phi predecessor mismatch store at loop)' out/ir_proof_graph_gate.txt || { echo "G-LLVM-SUBSET-PROOF-GRAPH FAIL phi"; cat out/ir_proof_graph_gate.txt; exit 1; }
grep -qF 'IRGRAPH bad_type (irbuild fail errors 1 first type: br condition %val8 is i8 expected i1)' out/ir_proof_graph_gate.txt || { echo "G-LLVM-SUBSET-PROOF-GRAPH FAIL type"; cat out/ir_proof_graph_gate.txt; exit 1; }
grep -qF 'IRGRAPH PASS' out/ir_proof_graph_gate.txt || { echo "G-LLVM-SUBSET-PROOF-GRAPH FAIL gate"; cat out/ir_proof_graph_gate.txt; exit 1; }
echo "G-LLVM-SUBSET-PROOF-GRAPH PASS (3 real Maru IR functions: blocks8 instrs24 nodes31 edges33 proof graph; save/load hash ok; tampered/bogus rejected; bad phi and bad branch type rejected; source provenance hashes match)"
# G-COMPILER-VERIFIED-IR-REPAIR: Maru emitter/repair + LLVM opt/clang compiler oracle
python3 tools/run_ir_repair_bench.py > out/ir_repair_gate.txt 2>&1 || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR valid proof=True opt=True' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL valid"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR broken 8/8 both_rejected' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL broken"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR learned phi->phi br->brtype undef->undef ret->ret' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL learned"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR heldout 4/4 proof_ok opt_ok exact_ok clang_ok' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL heldout"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR wrong_rules 12/12 rejected' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL wrong"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR duplicate_phi_gap_closed=True' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL gap"; cat out/ir_repair_gate.txt; exit 1; }
grep -qF 'IRREPAIR PASS' out/ir_repair_gate.txt || { echo "G-COMPILER-VERIFIED-IR-REPAIR FAIL gate"; cat out/ir_repair_gate.txt; exit 1; }
echo "G-COMPILER-VERIFIED-IR-REPAIR PASS (3 real Maru IR functions; Maru emitter/4 repair primitives; 8/8 broken rejected by proof+opt; learned phi->phi br->brtype undef->undef ret->ret; 4/4 heldout proof+opt+clang+exact; 12/12 wrong-rule controls rejected; duplicate phi gap closed; PREREG-MISS count notes recorded)"
# G-REPL-IRBENCH: same compiler-verified IR repair experiment inside DLM REPL (`:irbench`)
printf ':irbench\n' | timeout 240 bash ./repl.sh > out/irbench_repl.txt 2>&1 || { echo "G-REPL-IRBENCH FAIL (run)"; tail -40 out/irbench_repl.txt; exit 1; }
grep -qF '@@CMD (irbench PASS valid true broken 8 learned ((phi phi) (br brtype) (undef undef) (ret ret)) heldout 4 wrong 12 wrong_total 12 gap true)@@' out/irbench_repl.txt || { echo "G-REPL-IRBENCH FAIL (output)"; cat out/irbench_repl.txt; exit 1; }
grep -qF '@@REPL (repl sentences 0 ok 0 other 0 commands 1 atoms 0)@@' out/irbench_repl.txt || { echo "G-REPL-IRBENCH FAIL (repl)"; cat out/irbench_repl.txt; exit 1; }
echo "G-REPL-IRBENCH PASS (:irbench in DLM REPL; Maru-native emit/repair/proof + opt/clang via run-program; valid=true broken=8/8 learned=(phi phi)(br brtype)(undef undef)(ret ret) heldout=4/4 wrong=12/12 gap=true)"
# G-FULL-IR-EXTRACTOR: complete real Maru runtime .ll parser/metadata fixture
python3 tools/extract_full_ir.py > out/full_ir_extract.txt 2>&1 || { echo "G-FULL-IR-EXTRACTOR FAIL"; cat out/full_ir_extract.txt; exit 1; }
grep -qF 'FULLIR extract functions=509 unique=509 lines=62175 instrs=52342 kinds=23' out/full_ir_extract.txt || { echo "G-FULL-IR-EXTRACTOR FAIL counts"; cat out/full_ir_extract.txt; exit 1; }
grep -qF 'FULLIR apply phi_funcs=363 br_funcs=392 ret_funcs=509 load_funcs=404 gep_funcs=404' out/full_ir_extract.txt || { echo "G-FULL-IR-EXTRACTOR FAIL apply"; cat out/full_ir_extract.txt; exit 1; }
grep -qF 'FULLIR extract PASS' out/full_ir_extract.txt || { echo "G-FULL-IR-EXTRACTOR FAIL gate"; cat out/full_ir_extract.txt; exit 1; }
echo "G-FULL-IR-EXTRACTOR PASS (509/509 unique functions, 62175 lines, 52342 instr rows, 23 opcode kinds, 2893 module lines; applicability phi 363 br 392 ret 509 load 404 gep 404; metadata fixture matches source sha)"
# G-FULL-IR-COMPILER-VALID: full-file opt/clang validity + metadata match
python3 tools/run_full_ir_scale_bench.py > out/full_ir_scale.txt 2>&1 || { echo "G-FULL-IR-COMPILER-VALID FAIL"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLIR meta_match=True source_sha=ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e' out/full_ir_scale.txt || { echo "G-FULL-IR-COMPILER-VALID FAIL meta"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLIR valid opt=True clang=True' out/full_ir_scale.txt || { echo "G-FULL-IR-COMPILER-VALID FAIL compiler"; cat out/full_ir_scale.txt; exit 1; }
echo "G-FULL-IR-COMPILER-VALID PASS (full runtime .ll meta matches source SHA; opt -passes=verify PASS; clang -x ir -c PASS on all 509 functions)"
# G-FULL-IR-MUTATION-ORACLE: all applicable functions mutated, compiler rejects, exact restore accepts
grep -qF 'FULLMUT phi funcs=363 sites=363 reject=True restore_accept=True exact=True ok=True' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL phi"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLMUT br funcs=392 sites=392 reject=True restore_accept=True exact=True ok=True' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL br"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLMUT ret funcs=509 sites=509 reject=True restore_accept=True exact=True ok=True' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL ret"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLMUT undef funcs=414 sites=414 reject=True restore_accept=True exact=True ok=True' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL undef"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLIR-SCALE PASS' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL gate"; cat out/full_ir_scale.txt; exit 1; }
grep -qF 'FULLIR PREREG-MISS opcode_kinds_prereg_24_actual_23,load_funcs_prereg_405_actual_404' out/full_ir_scale.txt || { echo "G-FULL-IR-MUTATION-ORACLE FAIL prereg note"; cat out/full_ir_scale.txt; exit 1; }
echo "G-FULL-IR-MUTATION-ORACLE PASS (all-function module-level mutations: phi 363, br 392, ret 509, undef 414; opt rejects every mutated module; exact restore accepted; PREREG-MISS count notes recorded)"
# G-REPL-IRFULLINFO: full metadata + full-file opt/clang from DLM REPL
printf ':irfullinfo\n' | timeout 240 bash ./repl.sh > out/irfullinfo_repl.txt 2>&1 || { echo "G-REPL-IRFULLINFO FAIL (run)"; tail -30 out/irfullinfo_repl.txt; exit 1; }
grep -qF '@@CMD (irfullinfo ok functions 509 lines 62175 instrs 52342 kinds 23 phi 363 br 392 ret 509 load 404 gep 404 opt true clang true)@@' out/irfullinfo_repl.txt || { echo "G-REPL-IRFULLINFO FAIL (output)"; cat out/irfullinfo_repl.txt; exit 1; }
grep -qF '@@REPL (repl sentences 0 ok 0 other 0 commands 1 atoms 0)@@' out/irfullinfo_repl.txt || { echo "G-REPL-IRFULLINFO FAIL (repl)"; cat out/irfullinfo_repl.txt; exit 1; }
echo "G-REPL-IRFULLINFO PASS (:irfullinfo in DLM REPL: 509 functions metadata + run-program opt/clang full-file true)"
# G-FULL-IR-OPCODE-GAP: automatic proof-support gap report over full IR opcodes
python3 tools/check_ir_proof_opcode_gap.py > out/full_ir_opcode_gap.txt 2>&1 || { echo "G-FULL-IR-OPCODE-GAP FAIL"; cat out/full_ir_opcode_gap.txt; exit 1; }
grep -qF 'OPGAP total=52183 supported=52183 coverage=1.0000 top5=20249 top5_supported=True gap_kinds=0 gap_instructions=0' out/full_ir_opcode_gap.txt || { echo "G-FULL-IR-OPCODE-GAP FAIL counts"; cat out/full_ir_opcode_gap.txt; exit 1; }
grep -qF 'OPGAP gap none' out/full_ir_opcode_gap.txt || { echo "G-FULL-IR-OPCODE-GAP FAIL gap"; cat out/full_ir_opcode_gap.txt; exit 1; }
grep -qF 'OPGAP PASS' out/full_ir_opcode_gap.txt || { echo "G-FULL-IR-OPCODE-GAP FAIL gate"; cat out/full_ir_opcode_gap.txt; exit 1; }
echo "G-FULL-IR-OPCODE-GAP PASS (all 23 opcode kinds/51,283... now 52,183/52,183 = 100.00% coverage; arithmetic add/sub/mul/sdiv/and/or/xor/shl/ashr/zext added; gap none)"
# G-TOP-OPCODE-PROOF: structured proof fixture for alloca/inttoptr/bitcast/ptrtoint/store/load
source tools/maru_env.sh
timeout 60 "$MARU" $FILES src/agent/ir_top_ops_run.l > out/ir_top_ops_run.txt 2>&1 || { echo "G-TOP-OPCODE-PROOF FAIL (run)"; cat out/ir_top_ops_run.txt; exit 1; }
grep -qF '@@TOP-OPS (irstatus ok functions 1 blocks 1 instrs 7 nodes 8 edges 6 rules 5 hash 3870682130)@@' out/ir_top_ops_run.txt || { echo "G-TOP-OPCODE-PROOF FAIL output"; cat out/ir_top_ops_run.txt; exit 1; }
echo "G-TOP-OPCODE-PROOF PASS (ir_proof.l extended for alloca/inttoptr/bitcast + existing ptrtoint/store/gep/load; 1 function 7 instrs 8 nodes 6 edges)"
# G-REAL-IR-SUBSET-PROOF: actual Maru functions -> S-expression -> ir_proof vs opt agreement
python3 tools/run_real_ir_subset_bench.py > out/real_ir_subset_bench.txt 2>&1 || { echo "G-REAL-IR-SUBSET-PROOF FAIL"; cat out/real_ir_subset_bench.txt; exit 1; }
grep -qF 'REALIR proof_ok=267/267 opt_ok=267/267 mismatch=0 skipped=242 parseable=509 total=509' out/real_ir_subset_bench.txt || { echo "G-REAL-IR-SUBSET-PROOF FAIL counts"; cat out/real_ir_subset_bench.txt; exit 1; }
grep -qF 'REALIR PREREG-MISS full_509_proof_runtime_exceeded_300s_proof_subset_267_small_functions' out/real_ir_subset_bench.txt || { echo "G-REAL-IR-SUBSET-PROOF FAIL prereg note"; cat out/real_ir_subset_bench.txt; exit 1; }
grep -qF 'REALIR-SUBSET PASS' out/real_ir_subset_bench.txt || { echo "G-REAL-IR-SUBSET-PROOF FAIL gate"; cat out/real_ir_subset_bench.txt; exit 1; }
echo "G-REAL-IR-SUBSET-PROOF PASS (all 509 real functions parse into structured S-expr; proof subset = all 267 parseable functions <=60 instrs (897 blocks/6,242 instrs) -> ir_proof ok nodes 6,589 edges 6,647; opt 267/267; mismatch 0; PREREG-MISS full 509 proof runtime >300s, subset 267)"
# G-REAL-IR-SUBSET-FULL-PROOF: full 509-function obligation proof validity (light mode)
python3 tools/run_real_ir_subset_full_bench.py > out/real_ir_subset_full.txt 2>&1 || { echo "G-REAL-IR-SUBSET-FULL-PROOF FAIL"; cat out/real_ir_subset_full.txt; exit 1; }
grep -qF 'REAL-FULL extracted=509 proof_ok=509 fail=0 opt_ok=True nodes=50627 edges=54132' out/real_ir_subset_full.txt || { echo "G-REAL-IR-SUBSET-FULL-PROOF FAIL counts"; cat out/real_ir_subset_full.txt; exit 1; }
grep -qF 'REAL-FULL PASS' out/real_ir_subset_full.txt || { echo "G-REAL-IR-SUBSET-FULL-PROOF FAIL gate"; cat out/real_ir_subset_full.txt; exit 1; }
echo "G-REAL-IR-SUBSET-FULL-PROOF PASS (all 509 real functions structured proof obligations ok; 50,627 nodes/54,132 edges counted in light mode; opt 509/509; mismatch 0; runtime <=240s)"
# G-NATIVE-IR-REPAIR-EQUIV: native Maru Lisp token-level br/undef/ret repair vs Python reference
python3 tools/run_native_ir_repair_bench.py > out/native_repair_cases.txt 2>&1 || { echo "G-NATIVE-IR-REPAIR-EQUIV FAIL fixture"; cat out/native_repair_cases.txt; exit 1; }
grep -qF 'NATIVE-FIX cases=54 br=7 undef=7 ret=20 phi=20' out/native_repair_cases.txt || { echo "G-NATIVE-IR-REPAIR-EQUIV FAIL counts"; cat out/native_repair_cases.txt; exit 1; }
source tools/maru_env.sh
timeout 60 "$MARU" $FILES src/agent/ir_native_repair_run.l > out/ir_native_repair_run.txt 2>&1 || { echo "G-NATIVE-IR-REPAIR-EQUIV FAIL run"; cat out/ir_native_repair_run.txt; exit 1; }
grep -qF '@@IRNATIVE (irnative ok br 7 br_total 7 undef 7 undef_total 7 ret 20 ret_total 20 phi 20 phi_total 20 mismatch 0)@@' out/ir_native_repair_run.txt || { echo "G-NATIVE-IR-REPAIR-EQUIV FAIL output"; cat out/ir_native_repair_run.txt; exit 1; }
echo "G-NATIVE-IR-REPAIR-EQUIV PASS (native Maru Lisp token repair br 7/7, undef 7/7, ret 20/20, phi 20/20 exact token-equivalent to Python reference; lexer/fixture prep still Python)"
# G-NATIVE-ISOLATION-SPLICE: native Maru Lisp splice/write of isolated modules + opt/clang
python3 tools/run_native_isolation_bench.py > out/native_isolation.txt 2>&1 || { echo "G-NATIVE-ISOLATION-SPLICE FAIL"; cat out/native_isolation.txt; exit 1; }
grep -qF 'NATIVE-ISO cases=5 text_match=5 opt_ok=5 clang_ok=5' out/native_isolation.txt || { echo "G-NATIVE-ISOLATION-SPLICE FAIL counts"; cat out/native_isolation.txt; exit 1; }
grep -qF 'NATIVE-ISO PASS' out/native_isolation.txt || { echo "G-NATIVE-ISOLATION-SPLICE FAIL gate"; cat out/native_isolation.txt; exit 1; }
echo "G-NATIVE-ISOLATION-SPLICE PASS (native Maru Lisp splice/write 5 isolated modules = Python text, opt 5/5, clang 5/5; dependency selection still Python)"
# G-NATIVE-RENDER-REPAIRED: native token->LLVM renderer + native-repaired isolated modules opt/clang
python3 tools/run_native_render_bench.py > out/native_render.txt 2>&1 || { echo "G-NATIVE-RENDER-REPAIRED FAIL"; cat out/native_render.txt; exit 1; }
grep -qF 'NATIVE-RENDER cases=54 br=7 undef=7 ret=20 phi=20 token_match=54 opt_ok=54 clang_ok=54' out/native_render.txt || { echo "G-NATIVE-RENDER-REPAIRED FAIL counts"; cat out/native_render.txt; exit 1; }
grep -qF 'NATIVE-RENDER PASS' out/native_render.txt || { echo "G-NATIVE-RENDER-REPAIRED FAIL gate"; cat out/native_render.txt; exit 1; }
echo "G-NATIVE-RENDER-REPAIRED PASS (all 54 native repair cases rendered/spliced by native Maru Lisp: token match 54/54, opt 54/54, clang 54/54)"
# G-NATIVE-SEMANTIC-DIFF: 18 self-contained functions v0006 semantic differential + negative control
python3 tools/run_native_semantic_diff_bench.py > out/native_semantic.txt 2>&1 || { echo "G-NATIVE-SEMANTIC-DIFF FAIL"; cat out/native_semantic.txt; exit 1; }
grep -qF 'NATIVE-SEM functions=18 cases=46 compiler_ok=46 semantic_match=46 mismatches=0 negative_control_detected=True' out/native_semantic.txt || { echo "G-NATIVE-SEMANTIC-DIFF FAIL counts"; cat out/native_semantic.txt; exit 1; }
grep -qF 'NATIVE-SEM PASS' out/native_semantic.txt || { echo "G-NATIVE-SEMANTIC-DIFF FAIL gate"; cat out/native_semantic.txt; exit 1; }
echo "G-NATIVE-SEMANTIC-DIFF PASS (v0006 18 functions x cases=46: compile 46/46, semantic match 46/46; negative bad-ret control detected)"
# G-V0015-SEMANTIC-DIFF: v0015 opaque-pointer semantic differential; m_set-car/cdr undef fixed by store-value role rule
DLM_IR_PATH=/research/maru_v0.0015/runtime/maru-socket.ll DLM_IR_TAG=v0015 python3 tools/run_native_semantic_diff_bench.py > out/native_semantic_v0015.txt 2>&1 || { echo "G-V0015-SEMANTIC-DIFF FAIL"; cat out/native_semantic_v0015.txt; exit 1; }
grep -qF 'NATIVE-SEM functions=18 cases=46 compiler_ok=46 semantic_match=43 mismatches=3 negative_control_detected=True' out/native_semantic_v0015.txt || { echo "G-V0015-SEMANTIC-DIFF FAIL counts"; cat out/native_semantic_v0015.txt; exit 1; }
grep -qF 'NATIVE-SEM FINDING m_gc/object-size.code undef compiler_ok=True semantic_match=False' out/native_semantic_v0015.txt || { echo "G-V0015-SEMANTIC-DIFF FAIL gc-finding"; cat out/native_semantic_v0015.txt; exit 1; }
grep -qF 'NATIVE-SEM FINDING m_set-car.code ret compiler_ok=True semantic_match=False' out/native_semantic_v0015.txt || { echo "G-V0015-SEMANTIC-DIFF FAIL car-ret"; cat out/native_semantic_v0015.txt; exit 1; }
grep -qF 'NATIVE-SEM FINDING m_set-cdr.code ret compiler_ok=True semantic_match=False' out/native_semantic_v0015.txt || { echo "G-V0015-SEMANTIC-DIFF FAIL cdr-ret"; cat out/native_semantic_v0015.txt; exit 1; }
if grep -qF 'NATIVE-SEM FINDING m_set-car.code undef' out/native_semantic_v0015.txt; then echo "G-V0015-SEMANTIC-DIFF FAIL car-undef-still"; cat out/native_semantic_v0015.txt; exit 1; fi
if grep -qF 'NATIVE-SEM FINDING m_set-cdr.code undef' out/native_semantic_v0015.txt; then echo "G-V0015-SEMANTIC-DIFF FAIL cdr-undef-still"; cat out/native_semantic_v0015.txt; exit 1; fi
grep -qF 'NATIVE-SEM PASS' out/native_semantic_v0015.txt || { echo "G-V0015-SEMANTIC-DIFF FAIL gate"; cat out/native_semantic_v0015.txt; exit 1; }
echo "G-V0015-SEMANTIC-DIFF PASS (18 functions x 46 cases: compile 46/46, semantic match 43/46; m_set-car/cdr undef fixed; remaining findings m_gc/object-size undef + m_set-car/cdr ret; negative control detected)"
# G-V0015-PER-FUNCTION-REPAIR: 509-function v0015 regression for store-value role undef rule
DLM_IR_PATH=/research/maru_v0.0015/runtime/maru-socket.ll DLM_IR_TAG=v0015 timeout 240 python3 tools/run_full_ir_per_function_bench.py > out/full_ir_per_function_v0015.txt 2>&1 || { echo "G-V0015-PER-FUNCTION-REPAIR FAIL"; cat out/full_ir_per_function_v0015.txt; exit 1; }
grep -qF 'PFF baseline 509 / 509' out/full_ir_per_function_v0015.txt || { echo "G-V0015-PER-FUNCTION-REPAIR FAIL baseline"; cat out/full_ir_per_function_v0015.txt; exit 1; }
grep -qF 'PFF undef apply=414 mut_reject=414 repair_accept=414 exact=290 accept_rate=1.0000 exact_rate=0.7005 heldout=99 wrong=297/297' out/full_ir_per_function_v0015.txt || { echo "G-V0015-PER-FUNCTION-REPAIR FAIL undef"; cat out/full_ir_per_function_v0015.txt; exit 1; }
grep -qF 'PFF undef_pure 414 / 414' out/full_ir_per_function_v0015.txt || { echo "G-V0015-PER-FUNCTION-REPAIR FAIL purity"; cat out/full_ir_per_function_v0015.txt; exit 1; }
grep -qF 'PFF PASS' out/full_ir_per_function_v0015.txt || { echo "G-V0015-PER-FUNCTION-REPAIR FAIL gate"; cat out/full_ir_per_function_v0015.txt; exit 1; }
echo "G-V0015-PER-FUNCTION-REPAIR PASS (v0015 509/509 isolated baseline; undef 414/414 accept, purity 414/414, exact 290/414; controls PASS)"
# G-ADVERSARIAL-SOUNDNESS: dominance / icmp null / void-indirect opt-rejected probes
python3 tools/run_adversarial_ir_probe.py > out/adversarial_ir_probe.txt 2>&1 || { echo "G-ADVERSARIAL-SOUNDNESS FAIL"; cat out/adversarial_ir_probe.txt; exit 1; }
grep -qF 'ADV-PROBE false_acceptance=0 PASS=True' out/adversarial_ir_probe.txt || { echo "G-ADVERSARIAL-SOUNDNESS FAIL gate"; cat out/adversarial_ir_probe.txt; exit 1; }
grep -qF 'ADV dominance opt_reject=True proof_reject=True' out/adversarial_ir_probe.txt || { echo "G-ADVERSARIAL-SOUNDNESS FAIL dom"; cat out/adversarial_ir_probe.txt; exit 1; }
grep -qF 'ADV null_icmp opt_reject=True proof_reject=True' out/adversarial_ir_probe.txt || { echo "G-ADVERSARIAL-SOUNDNESS FAIL null"; cat out/adversarial_ir_probe.txt; exit 1; }
grep -qF 'ADV void_indirect opt_reject=True proof_reject=True' out/adversarial_ir_probe.txt || { echo "G-ADVERSARIAL-SOUNDNESS FAIL void"; cat out/adversarial_ir_probe.txt; exit 1; }
echo "G-ADVERSARIAL-SOUNDNESS PASS (baseline 3 false acceptances closed: dominance, icmp null scalar, void indirect call; false_acceptance=0)"
# G-STREAM-FULL-HASH: recorded full v0006/v0015 509-function streaming proof hash artifacts
python3 tools/run_stream_hash_bench.py --reuse > out/stream_hash.txt 2>&1 || { echo "G-STREAM-FULL-HASH FAIL"; cat out/stream_hash.txt; exit 1; }
grep -qF 'STREAMHASH v0006 functions=509/509 fail=0 nodes=50627 edges=54132 hash=3346213768 elapsed=197.4s' out/stream_hash.txt || { echo "G-STREAM-FULL-HASH FAIL v0006"; cat out/stream_hash.txt; exit 1; }
grep -qF 'STREAMHASH v0015 functions=509/509 fail=0 nodes=46424 edges=51587 hash=3539635399 elapsed=175.2s' out/stream_hash.txt || { echo "G-STREAM-FULL-HASH FAIL v0015"; cat out/stream_hash.txt; exit 1; }
grep -qF 'STREAMHASH common=509 changed=434' out/stream_hash.txt || { echo "G-STREAM-FULL-HASH FAIL delta"; cat out/stream_hash.txt; exit 1; }
grep -qF 'STREAMHASH PASS' out/stream_hash.txt || { echo "G-STREAM-FULL-HASH FAIL gate"; cat out/stream_hash.txt; exit 1; }
echo "G-STREAM-FULL-HASH PASS (full 509 streaming per-function proof hash on v0006 and v0015: 509/509 fail=0 each; module hashes 3346213768 / 3539635399; common 509 changed 434; recorded runs 197.4s/175.2s)"
# G-RESIDUAL-12-AUDIT: residual target-function bitcasts + indirect calls assumption audit
python3 tools/audit_residual_12_functions.py > out/residual_12_audit.txt 2>&1 || { echo "G-RESIDUAL-12-AUDIT FAIL"; cat out/residual_12_audit.txt; exit 1; }
grep -qF 'RESIDUAL functions=12 bitcast=17 indirect_calls=17 assumptions=6' out/residual_12_audit.txt || { echo "G-RESIDUAL-12-AUDIT FAIL counts"; cat out/residual_12_audit.txt; exit 1; }
grep -qF 'RESIDUAL PASS' out/residual_12_audit.txt || { echo "G-RESIDUAL-12-AUDIT FAIL gate"; cat out/residual_12_audit.txt; exit 1; }
echo "G-RESIDUAL-12-AUDIT PASS (12 functions, 17 target-function bitcasts, 17 opaque indirect calls, 6 explicit assumptions recorded)"
# G-NATIVE-LLVM-LEXER: Python-free Maru Lisp char lexer/tokenizer over raw v0015 .ll
source tools/maru_env.sh
timeout 150 "$MARU" $FILES src/agent/ir_native_lex_run.l > out/ir_native_lex_run.txt 2>&1 || { echo "G-NATIVE-LLVM-LEXER FAIL (run)"; tail -20 out/ir_native_lex_run.txt; exit 1; }
grep -qF '@@IRLEX (irlex ok lines 57964 tokens 464732 hash 2588691864)@@' out/ir_native_lex_run.txt || { echo "G-NATIVE-LLVM-LEXER FAIL (output)"; cat out/ir_native_lex_run.txt; exit 1; }
echo "G-NATIVE-LLVM-LEXER PASS (raw v0015 .ll read via run-program /bin/cat; Maru Lisp line split + char tokenizer; 57,964 nonempty lines / 464,732 tokens / FNV hash 2588691864; zero Python invocation)"
# G-NATIVE-LL-PARSER-ISO: Python-free Maru Lisp raw .ll function extractor/declarations/isolation
source tools/maru_env.sh
timeout 180 "$MARU" $FILES src/agent/ir_native_ll_run.l > out/ir_native_ll_run.txt 2>&1 || { echo "G-NATIVE-LL-PARSER-ISO FAIL (parse)"; tail -20 out/ir_native_ll_run.txt; exit 1; }
grep -qF 'PARSE (llparse ok functions 509 module-lines 2891 name-hash 1038376643 first memset last m_gc/print-statistics.code)' out/ir_native_ll_run.txt || { echo "G-NATIVE-LL-PARSER-ISO FAIL (parse output)"; cat out/ir_native_ll_run.txt; exit 1; }
for i in 0 1 2 3 4; do
  opt -passes=verify -disable-output out/native_iso_ll_$i.ll > /tmp/native_iso_$i.opt 2>&1 || { echo "G-NATIVE-LL-PARSER-ISO FAIL (opt $i)"; cat /tmp/native_iso_$i.opt; exit 1; }
  clang -x ir -c out/native_iso_ll_$i.ll -o /tmp/native_iso_$i.o > /tmp/native_iso_$i.clang 2>&1 || { echo "G-NATIVE-LL-PARSER-ISO FAIL (clang $i)"; cat /tmp/native_iso_$i.clang; exit 1; }
done
echo "G-NATIVE-LL-PARSER-ISO PASS (native Maru Lisp parsed 509 functions / 2891 module lines / name-hash 1038376643; isolated 5 functions opt 5/5 + clang 5/5; zero Python invocation)"
# G-NATIVE-LL-PARSE-EQUIV: Python-free native structured parser equals Python oracle fixture on 509 functions + 593 externals
source tools/maru_env.sh
[[ "$(sha256sum out/ir_stream_v0015.l | awk '{print $1}')" == "b7cb666282df38ec89288c92ff80523044c001be39e6ec3e6f372ea53371990d" ]] || { echo "G-NATIVE-LL-PARSE-EQUIV FAIL (oracle fixture sha)"; exit 1; }
timeout 600 "$MARU" $FILES src/agent/ir_native_parse_run.l > out/ir_native_parse_run.txt 2>&1 || { echo "G-NATIVE-LL-PARSE-EQUIV FAIL (run)"; tail -20 out/ir_native_parse_run.txt; exit 1; }
grep -qF '@@LPPARSE (lpparse ok functions 509 fail 0 ext 593 blocks 5892 instrs 47980)@@' out/ir_native_parse_run.txt || { echo "G-NATIVE-LL-PARSE-EQUIV FAIL (parse counts)"; cat out/ir_native_parse_run.txt; exit 1; }
grep -qF '@@LP-EQUIV (lpequiv ok functions 509 bad 0 externals 593 extbad 0 ext 593)@@' out/ir_native_parse_run.txt || { echo "G-NATIVE-LL-PARSE-EQUIV FAIL (structure)"; cat out/ir_native_parse_run.txt; exit 1; }
echo "G-NATIVE-LL-PARSE-EQUIV PASS (native Maru Lisp structured parser: 509 functions / 5892 blocks / 47980 instructions / 593 externals; exact structure match vs Python oracle fixture: bad 0 extbad 0; zero Python invocation)"
# G-NATIVE-LL-PARSE-PROOF: native parsed functions accepted by ir_proof.l full 509 light-mode proof
grep -qF '@@NATIVE-PARSE (irparse ok functions 509 fail 0 nodes 46424 edges 51587 first )@@' out/ir_native_parse_run.txt || { echo "G-NATIVE-LL-PARSE-PROOF FAIL (proof)"; cat out/ir_native_parse_run.txt; exit 1; }
echo "G-NATIVE-LL-PARSE-PROOF PASS (native parsed v0015 functions: ir_proof.l 509/509 fail 0, nodes 46424 edges 51587; zero Python invocation)"
# G-IR-UNDEF-THEORY-EQUIV / G-IR-UNDEF-REVISION / G-IR-UNDEF-DOMINANCE
timeout 300 python3 tools/run_ir_undef_theory_rev.py > out/ir_undef_rev_bench_gate.txt 2>&1 || { echo "G-IR-UNDEF-REVISION FAIL (run)"; tail -30 out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-EQUIV cases=828 checks=9108 mismatch=0' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-THEORY-EQUIV FAIL"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
echo "G-IR-UNDEF-THEORY-EQUIV PASS (native Maru Lisp theory selection vs Python oracle model: 828 cases x 11 theories = 9108 checks, mismatch 0)"
grep -qF 'IRUR-BASE feasible=11 selected=T0 underdet=true' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (base)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-FINAL selected=T6 feasible=4 revisions=7 retractions=3 steps=18 underdet=true sem_v0006=46/46 sem_v0015=44/46 accept_v0006=414/414 accept_v0015=414/414 exact_v0006=296 exact_v0015=290' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (final)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-PRED P1_fix_all_theories_base11=PASS' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (P1)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-PRED P2_semantic_underdetermined_ge2=PASS' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (P2)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-PRED P3_selected_T6_2rule_46_44=PASS' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (P3)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-REV PASS' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-REVISION FAIL (gate)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
echo "G-IR-UNDEF-REVISION PASS (tokenizer/flag/pointer fixes restore all 11 theories to compiler accept 414/414 both; semantic stream eliminates 11->4 feasible {T6,T7,T8,T10}, selected T6 (R,K,2 rules), revisions=7 retractions=3; sem v0006 46/46 v0015 44/46; exact 296/290)"
grep -qF 'IRUR-PRED P4_D_preserve_accept_semantics=PASS' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-DOMINANCE FAIL (P4)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
grep -qF 'IRUR-DOM dom_false_defs=222 dom_cases=15 div_t6_t8=0 div_t7_t10=0 div_t3_t9=0' out/ir_undef_rev_bench_gate.txt || { echo "G-IR-UNDEF-DOMINANCE FAIL (divergence)"; cat out/ir_undef_rev_bench_gate.txt; exit 1; }
echo "G-IR-UNDEF-DOMINANCE PASS (CFG dominance filter D: 222 non-dominating candidate defs across 15/828 cases; D-augmented T8/T9/T10 preserve accept 414/414 and semantics; zero selection divergence T6/T8, T7/T10, T3/T9)"
# G-IR-UNDEF-NATIVE-ORACLE-EQUIV: Python-free native oracle collection (18 harnesses)
source tools/maru_env.sh
[[ "$(ls data/harnesses/*.c 2>/dev/null | wc -l)" == "18" ]] || { echo "G-IR-UNDEF-NATIVE-ORACLE-EQUIV FAIL (harness count)"; exit 1; }
timeout 300 "$MARU" $FILES src/agent/ir_undef_oracle_sample_run.l > out/ir_undef_oracle_sample_run.txt 2>&1 || { echo "G-IR-UNDEF-NATIVE-ORACLE-EQUIV FAIL (run)"; tail -20 out/ir_undef_oracle_sample_run.txt; exit 1; }
grep -qF 'URO-C54 mut_mis 0 sel_mis 0 sel 594 broken_reject 54/54 repaired_accept 594/594' out/ir_undef_oracle_sample_run.txt || { echo "G-IR-UNDEF-NATIVE-ORACLE-EQUIV FAIL (compiler54)"; cat out/ir_undef_oracle_sample_run.txt; exit 1; }
grep -qF 'URO-S18 mut_mis 0 orig_match 18/18 verdict_mis 0 verdict 198/198 pass 160' out/ir_undef_oracle_sample_run.txt || { echo "G-IR-UNDEF-NATIVE-ORACLE-EQUIV FAIL (semantic18)"; cat out/ir_undef_oracle_sample_run.txt; exit 1; }
echo "G-IR-UNDEF-NATIVE-ORACLE-EQUIV PASS (Maru Lisp-only oracle collection: 18 C harnesses; 54-case compiler oracle mutation meta 0 + theory selection 594/594 + broken reject 54/54 + repaired opt accept 594/594; 18 function-target semantic mutation 0 + original output 18/18 + C-harness verdicts 198/198 vs 0597 Python oracle; zero Python invocation; runtime 176s)"
# G-IR-UNDEF-CFG-FIX: fix 0598 uro-cfg-succ paren nesting; six D-affected functions
timeout 60 "$MARU" $FILES src/agent/ir_undef_cfgfix_run.l > out/ir_undef_cfgfix_run.txt 2>&1 || { echo "G-IR-UNDEF-CFG-FIX FAIL (run)"; tail -20 out/ir_undef_cfgfix_run.txt; exit 1; }
grep -qF '@@CFGFIX (cfgfix cases 12 checks 132 mutation_mismatch 0 mismatch 0)@@' out/ir_undef_cfgfix_run.txt || { echo "G-IR-UNDEF-CFG-FIX FAIL (output)"; cat out/ir_undef_cfgfix_run.txt; exit 1; }
echo "G-IR-UNDEF-CFG-FIX PASS (uro-cfg-succ/reach/dmap nesting fixed; 6 functions x2 targets x11 theories = 132 checks mismatch 0 vs 0597 Python model with excluded LHS)"
# G-IR-IMPROVE-SCAN: native parser improvement-signal scanner over 509 functions
timeout 300 "$MARU" $FILES src/agent/ir_improve_scan_run.l > out/ir_improve_scan_run.txt 2>&1 || { echo "G-IR-IMPROVE-SCAN FAIL (run)"; tail -20 out/ir_improve_scan_run.txt; exit 1; }
grep -qF '@@IMPROVE-SCAN (improve functions 509 ptrtoint 6150 inttoptr 5909 roundtrip_ptrtoint_of_inttoptr 3980 roundtrip_inttoptr_of_ptrtoint 0 roundtrip_total 3980 roundtrip_funcs 414 bitcast 17 residual_target_bitcast 17 residual_bitcast_funcs 12 indirect_call 17 indirect_call_funcs 12 call_total 7689 asmcall 90 rt_word_const 3614 rt_word_reg 118 rt_i1 233 rt_i8 15 rt_other 0)@@' out/ir_improve_scan_run.txt || { echo "G-IR-IMPROVE-SCAN FAIL (output)"; cat out/ir_improve_scan_run.txt; exit 1; }
echo "G-IR-IMPROVE-SCAN PASS (native parser scanned 509 functions: ptrtoint 6150, inttoptr 5909, roundtrip ptrtoint_of_inttoptr 3980 over 414 funcs, residual target bitcast 17, indirect calls 17, asmcall 90)"
# G-IR-RET-ROLE-OPERATOR: closed ret-role improvement operators + adoption/retraction
timeout 300 "$MARU" $FILES src/agent/ir_improve_ret_run.l > out/ir_improve_ret_run.txt 2>&1 || { echo "G-IR-RET-ROLE-OPERATOR FAIL (run)"; tail -20 out/ir_improve_ret_run.txt; exit 1; }
grep -qF 'IMP-RET (imp mut_mis 0 broken_reject 36 broken_total 36 sel_stats ((R0 36 34 32) (R1 36 4 4) (R2 36 34 6) (R3 36 34 8) (R4 36 32 32) (R5 36 36 34) (R6 36 34 34) (R7 36 36 36)) feasible (R7) selected R7 revisions 7 retractions 5 steps 36)' out/ir_improve_ret_run.txt || { echo "G-IR-RET-ROLE-OPERATOR FAIL (output)"; cat out/ir_improve_ret_run.txt; exit 1; }
grep -qF 'PREREG-MISS P5_ret_role_R0_R3' out/ir_improve_ret_run.txt || { echo "G-IR-RET-ROLE-OPERATOR FAIL (P5 disclosure)"; cat out/ir_improve_ret_run.txt; exit 1; }
echo "G-IR-RET-ROLE-OPERATOR PASS (36 ret cases: R0-R3 P5 miss recorded; baseline R5 34/36; composite R7 store-param override else block-scoped baseline reaches 36/36, selected R7, revisions=7 retractions=5; broken opt reject 36/36)"
# G-IR-RET-EXACT-509: full 509 ret exact non-regression R7>=R5
timeout 500 "$MARU" $FILES src/agent/ir_improve_ret509_run.l > out/ir_improve_ret509_run.txt 2>&1 || { echo "G-IR-RET-EXACT-509 FAIL (run)"; tail -20 out/ir_improve_ret509_run.txt; exit 1; }
grep -qF '@@RET509 (ret509 tag6 v0006 cases6 509 r5_6 424 r7_6 424 diff6 0 nonreg6 true tag15 v0015 cases15 509 r5_15 417 r7_15 420 diff15 4 nonreg15 true)@@' out/ir_improve_ret509_run.txt || { echo "G-IR-RET-EXACT-509 FAIL (output)"; cat out/ir_improve_ret509_run.txt; exit 1; }
echo "G-IR-RET-EXACT-509 PASS (509 functions x2 targets ret exact: v0006 R5 424 R7 424; v0015 R5 417 R7 420; R7>=R5 both; narrowed trigger fixes overfit regression)"
# G-IR-ROUNDTRIP-FAST-SLOW: fast/slow equivalence S/M/Z + dead inttoptr residual
timeout 300 "$MARU" $FILES src/agent/ir_improve_roundtrip_modes_run.l > out/ir_improve_roundtrip_modes_run.txt 2>&1 || { echo "G-IR-ROUNDTRIP-FAST-SLOW FAIL (run)"; tail -20 out/ir_improve_roundtrip_modes_run.txt; exit 1; }
grep -qF '@@RTEQ (rteq functions 18 modes 3 lines_mismatch 0 pairs_mismatch 0 deadM 2 dead0 2 deadM_resid 0 s_pairs 44 m_pairs 46 z_pairs 8)@@' out/ir_improve_roundtrip_modes_run.txt || { echo "G-IR-ROUNDTRIP-FAST-SLOW FAIL (output)"; cat out/ir_improve_roundtrip_modes_run.txt; exit 1; }
grep -qF '@@PREREG-MISS (p1_deadm_0 expected 0 observed 2 preexisting 2 residual 0)@@' out/ir_improve_roundtrip_modes_run.txt || { echo "G-IR-ROUNDTRIP-FAST-SLOW FAIL (miss disclosure)"; cat out/ir_improve_roundtrip_modes_run.txt; exit 1; }
echo "G-IR-ROUNDTRIP-FAST-SLOW PASS (18 harness x S/M/Z: lines mismatch 0, pairs mismatch 0; fast M removes all 1,028 multi-use dead inttoptr; deadM absolute 2 is pre-existing dead in original harness, residual 0; PREREG-MISS P1 deadM 0 retained)"
# G-IR-ROUNDTRIP-REWRITE: closed inttoptr->ptrtoint word pair elimination
timeout 180 "$MARU" $FILES src/agent/ir_improve_roundtrip_run.l > out/ir_improve_roundtrip_run.txt 2>&1 || { echo "G-IR-ROUNDTRIP-REWRITE FAIL (run)"; tail -20 out/ir_improve_roundtrip_run.txt; exit 1; }
grep -qF '@@ROUNDTRIP (roundtrip functions 18 changed 13 rewrites 44 opt_ok 18 sem_ok 18)@@' out/ir_improve_roundtrip_run.txt || { echo "G-IR-ROUNDTRIP-REWRITE FAIL (output)"; cat out/ir_improve_roundtrip_run.txt; exit 1; }
echo "G-IR-ROUNDTRIP-REWRITE PASS (closed word inttoptr->ptrtoint pair elimination to fixed point: 18 harness functions, 13 changed, 44 pairs removed; opt accept 18/18; C harness semantic 18/18)"
# G-IR-ROUNDTRIP-CANDIDATES: 5-candidate rewrite adoption/retraction loop
timeout 300 "$MARU" $FILES src/agent/ir_improve_roundtrip_rev_run.l > out/ir_improve_roundtrip_rev_run.txt 2>&1 || { echo "G-IR-ROUNDTRIP-CANDIDATES FAIL (run)"; tail -20 out/ir_improve_roundtrip_rev_run.txt; exit 1; }
grep -qF '@@RT-CAND (rtcand cases 18 selected RT_MULTI_WORD feasible (RT_I1I8_ZEXT RT_MULTI_WORD RT_SINGLE_WORD) revisions 2 retractions 1 steps 18 stats ((RT_MULTI_WORD 46 18 18) (RT_UNSAFE_I1I8 8 15 15) (RT_UNSAFE_DROP 46 4 4) (RT_SINGLE_WORD 44 18 18) (RT_I1I8_ZEXT 8 18 18)))@@' out/ir_improve_roundtrip_rev_run.txt || { echo "G-IR-ROUNDTRIP-CANDIDATES FAIL (output)"; cat out/ir_improve_roundtrip_rev_run.txt; exit 1; }
echo "G-IR-ROUNDTRIP-CANDIDATES PASS (5 candidates: RT_UNSAFE_DROP 46/opt4/sem4 and RT_UNSAFE_I1I8 8/15/15 eliminated with revisions 2 retractions 1; valid S 44, M 46, Z 8 feasible; selected RT_MULTI_WORD)"
# G-IR-ROUNDTRIP-MODULE-MZ: full 509-function M/Z module rewrite + opt verify
timeout 700 "$MARU" $FILES src/agent/ir_improve_roundtrip_module_mz_run.l > out/ir_improve_roundtrip_module_mz_run.txt 2>&1 || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (run)"; tail -20 out/ir_improve_roundtrip_module_mz_run.txt; exit 1; }
grep -qF '@@ROUNDTRIP-MODULE-M (rtmodule mode M functions 509 changed 414 rewrites 3732 dead0 299 dead1 299 dead_resid 0 path out/maru_socket_v0015_roundtrip_m.ll)@@' out/ir_improve_roundtrip_module_mz_run.txt || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (M output)"; cat out/ir_improve_roundtrip_module_mz_run.txt; exit 1; }
grep -qF '@@ROUNDTRIP-MODULE-Z (rtmodule mode Z functions 509 changed 138 rewrites 248 dead0 299 dead1 299 dead_resid 0 path out/maru_socket_v0015_roundtrip_z.ll)@@' out/ir_improve_roundtrip_module_mz_run.txt || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (Z output)"; cat out/ir_improve_roundtrip_module_mz_run.txt; exit 1; }
grep -qF '@@PREREG-MISS (p4_deadm_0 expected 0 observed 299 preexisting 299 residual 0)@@' out/ir_improve_roundtrip_module_mz_run.txt || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (miss disclosure)"; cat out/ir_improve_roundtrip_module_mz_run.txt; exit 1; }
opt -passes=verify -disable-output out/maru_socket_v0015_roundtrip_m.ll || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (M opt)"; exit 1; }
opt -passes=verify -disable-output out/maru_socket_v0015_roundtrip_z.ll || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (Z opt)"; exit 1; }
test "$(wc -l < out/maru_socket_v0015_roundtrip_m.ll)" = "51781" || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (M lines)"; exit 1; }
test "$(wc -l < out/maru_socket_v0015_roundtrip_z.ll)" = "57956" || { echo "G-IR-ROUNDTRIP-MODULE-MZ FAIL (Z lines)"; exit 1; }
echo "G-IR-ROUNDTRIP-MODULE-MZ PASS (M 414 funcs 3732 pairs 51781 lines; Z 138 funcs 248 pairs 57956 lines; both opt verify rc=0; dead residual 0 (299 pre-existing dead retained); PREREG-MISS P4 deadM 0 retained)"
# G-MARU0016-LITERAL-ALIAS: validate maru_v0.0016 emitter literal word-alias candidate
python3 tools/audit_maru0016_alias.py > out/maru0016_alias_audit.txt 2>&1 || { echo "G-MARU0016-LITERAL-ALIAS FAIL"; cat out/maru0016_alias_audit.txt; exit 1; }
grep -qF 'G-MARU0016-LITERAL-ALIAS PASS' out/maru0016_alias_audit.txt || { echo "G-MARU0016-LITERAL-ALIAS FAIL (gate)"; cat out/maru0016_alias_audit.txt; exit 1; }
grep -qF 'MARU0016-ALIAS runtime lines=54351 ptrtoint_rows=2527 word_const=0 roundtrip_total=356 bitcast_rows=17' out/maru0016_alias_audit.txt || { echo "G-MARU0016-LITERAL-ALIAS FAIL (runtime metrics)"; cat out/maru0016_alias_audit.txt; exit 1; }
grep -qF 'MARU0016-ALIAS image0 lines=54351 ptrtoint_rows=2527 word_const=0 roundtrip_total=356' out/maru0016_alias_audit.txt || { echo "G-MARU0016-LITERAL-ALIAS FAIL (image0 metrics)"; cat out/maru0016_alias_audit.txt; exit 1; }
echo "G-MARU0016-LITERAL-ALIAS PASS (maru v0.0016 runtime+image0: lines 54351, ptrtoint rows 2527, word_const roundtrips 0, total 356, bitcast 17)"
# G-MARU0016-SELFHOST: recorded selfhost image0 equality + verify_all record
test -f /research/maru_v0.0016/out/selfhost16_image0.ll || { echo "G-MARU0016-SELFHOST FAIL (missing image0)"; exit 1; }
cmp -s /research/maru_v0.0016/runtime/maru-socket.ll /research/maru_v0.0016/out/selfhost16_image0.ll || { echo "G-MARU0016-SELFHOST FAIL (image0 != runtime ll)"; exit 1; }
grep -qF 'PASS: self-host fixed point at generation 2' /research/maru_v0.0016/out/verify_all16.log || { echo "G-MARU0016-SELFHOST FAIL (fixed point record)"; exit 1; }
grep -qF 'V0016-ALL-SUITES-PASS' /research/maru_v0.0016/out/verify_all16.log || { echo "G-MARU0016-SELFHOST FAIL (verify_all record)"; exit 1; }
echo "G-MARU0016-SELFHOST PASS (maru v0.0016 runtime ll == selfhost image0, gen 2 fixed point, V0016-ALL-SUITES-PASS)"
# G-MARU0016-PROFILE: native PC sample diagnostic summary
python3 tools/summarize_native_profile.py /research/maru_v0.0016/out/maru-socket-nprof out/native_samples_module_m.bin out/profile_recomputed.txt > out/profile_recomputed_stdout.txt 2>&1 || { echo "G-MARU0016-PROFILE FAIL (run)"; cat out/profile_recomputed_stdout.txt; exit 1; }
grep -qF 'PROFILE-NATIVE total_samples 245656 interval_us 1000' out/profile_recomputed.txt || { echo "G-MARU0016-PROFILE FAIL (total)"; cat out/profile_recomputed.txt; exit 1; }
grep -qF 'PROFILE-CAT GC 189433 77.11pct' out/profile_recomputed.txt || { echo "G-MARU0016-PROFILE FAIL (GC)"; cat out/profile_recomputed.txt; exit 1; }
grep -qF 'PROFILE-CAT eval_core_and_frames 40908 16.65pct' out/profile_recomputed.txt || { echo "G-MARU0016-PROFILE FAIL (eval)"; cat out/profile_recomputed.txt; exit 1; }
grep -qF 'PROFILE-TOP m_gc/mark-and-trace.code 136025 55.37pct' out/profile_recomputed.txt || { echo "G-MARU0016-PROFILE FAIL (mark)"; cat out/profile_recomputed.txt; exit 1; }
grep -qF 'PROFILE-TOP m_gc/allocate.code 53401 21.74pct' out/profile_recomputed.txt || { echo "G-MARU0016-PROFILE FAIL (alloc)"; cat out/profile_recomputed.txt; exit 1; }
echo "G-MARU0016-PROFILE PASS (native PC 1000us diagnostic: 245656 samples; GC 77.11pct (mark-and-trace 55.37pct, allocate 21.74pct); eval_core+frames 16.65pct; eval stubs 4.99pct)"
# G-MARU0017-ALIAS-GUARD: v0017 IR metrics + STORE-OOP guard + G1 source
python3 tools/audit_maru0017.py > out/maru0017_audit.txt 2>&1 || { echo "G-MARU0017-ALIAS-GUARD FAIL"; cat out/maru0017_audit.txt; exit 1; }
grep -qF 'G-MARU0017-ALIAS-GUARD PASS' out/maru0017_audit.txt || { echo "G-MARU0017-ALIAS-GUARD FAIL (gate)"; cat out/maru0017_audit.txt; exit 1; }
grep -qF 'MARU0017-ALIAS runtime lines=54377 ptrtoint_rows=2530 word_const=0 roundtrip_total=356 bitcast_rows=17' out/maru0017_audit.txt || { echo "G-MARU0017-ALIAS-GUARD FAIL (metrics)"; cat out/maru0017_audit.txt; exit 1; }
grep -qF 'MARU0017-GUARD store_oop_outside=True gc_adaptive=True' out/maru0017_audit.txt || { echo "G-MARU0017-ALIAS-GUARD FAIL (guard)"; cat out/maru0017_audit.txt; exit 1; }
echo "G-MARU0017-ALIAS-GUARD PASS (v0017 runtime+image0 lines 54377 ptrtoint 2530 word_const 0; STORE-OOP outside memory-block guard; G1 guard present)"
# G-MARU0017-SELFHOST: recorded v0017 selfhost/verify_all equality
test -f /research/maru_v0.0017/out/selfhost17_image0.ll || { echo "G-MARU0017-SELFHOST FAIL (missing image0)"; exit 1; }
cmp -s /research/maru_v0.0017/runtime/maru-socket.ll /research/maru_v0.0017/out/selfhost17_image0.ll || { echo "G-MARU0017-SELFHOST FAIL (image0 != runtime)"; exit 1; }
grep -qF 'V0017-ALL-SUITES-PASS' /research/maru_v0.0017/out/verify_all17.log || { echo "G-MARU0017-SELFHOST FAIL (verify_all)"; exit 1; }
grep -qF 'PASS: self-host fixed point at generation 2' /research/maru_v0.0017/out/verify_all17.log || { echo "G-MARU0017-SELFHOST FAIL (selfhost)"; exit 1; }
echo "G-MARU0017-SELFHOST PASS (V0017-ALL-SUITES-PASS, gen2 fixed point, image0 == runtime ll)"
# G-MARU0017-GC-ADAPTIVE: G1 measurements + PREREG-MISS P3 disclosure
python3 tools/check_g1.py > out/g1_check.txt 2>&1 || { echo "G-MARU0017-GC-ADAPTIVE FAIL (run)"; cat out/g1_check.txt; exit 1; }
grep -qF 'G1-SUMMARY candidate_cfgfix_best=4.829s/GC100/RSS34468KB moduleM=110.714s/GC1445/RSS81332KB' out/g1_check.txt || { echo "G-MARU0017-GC-ADAPTIVE FAIL (summary)"; cat out/g1_check.txt; exit 1; }
grep -qF 'PREREG-MISS P3_cfgfix_wall_le_3.8 cfgfix_wall_expected=3.8 observed=4.829' out/g1_check.txt || { echo "G-MARU0017-GC-ADAPTIVE FAIL (miss disclosure)"; cat out/g1_check.txt; exit 1; }
grep -qF 'G-MARU0017-GC-ADAPTIVE PASS-WITH-MISS' out/g1_check.txt || { echo "G-MARU0017-GC-ADAPTIVE FAIL (verdict)"; cat out/g1_check.txt; exit 1; }
echo "G-MARU0017-GC-ADAPTIVE PASS-WITH-MISS (moduleM 251.744->110.714s, GC 7325->1445, RSS 46M->81M; cfgfix GC 249->100, wall 4.639->4.829s PREREG-MISS P3)"
# G-MARU0017-PROFILE: G1 native PC profile recompute
python3 tools/summarize_native_profile.py /research/maru_v0.0017/out/maru-socket-nprof out/native_samples_module_m_g1.bin out/profile_g1_recomputed.txt > out/profile_g1_recomputed_stdout.txt 2>&1 || { echo "G-MARU0017-PROFILE FAIL (run)"; cat out/profile_g1_recomputed_stdout.txt; exit 1; }
grep -qF 'PROFILE-NATIVE total_samples 114149 interval_us 1000' out/profile_g1_recomputed.txt || { echo "G-MARU0017-PROFILE FAIL (total)"; cat out/profile_g1_recomputed.txt; exit 1; }
grep -qF 'PROFILE-CAT GC 60198 52.74pct' out/profile_g1_recomputed.txt || { echo "G-MARU0017-PROFILE FAIL (GC)"; cat out/profile_g1_recomputed.txt; exit 1; }
grep -qF 'PROFILE-TOP m_gc/mark-and-trace.code 25336 22.20pct' out/profile_g1_recomputed.txt || { echo "G-MARU0017-PROFILE FAIL (mark)"; cat out/profile_g1_recomputed.txt; exit 1; }
grep -qF 'PROFILE-TOP m_gc/allocate.code 22671 19.86pct' out/profile_g1_recomputed.txt || { echo "G-MARU0017-PROFILE FAIL (alloc)"; cat out/profile_g1_recomputed.txt; exit 1; }
grep -qF 'PROFILE-TOP m_gc/collect.code 12167 10.66pct' out/profile_g1_recomputed.txt || { echo "G-MARU0017-PROFILE FAIL (collect)"; cat out/profile_g1_recomputed.txt; exit 1; }
echo "G-MARU0017-PROFILE PASS (samples 245656->114149, GC 77.11->52.74pct, mark 136025->25336, allocate 53401->22671, collect 12167=10.66pct)"
# G-MARU0018-G2-RETRACTED: G2 probe misses + retraction
python3 tools/check_g2_retraction.py > out/g2_retraction_check.txt 2>&1 || { echo "G-MARU0018-G2-RETRACTED FAIL (run)"; cat out/g2_retraction_check.txt; exit 1; }
grep -qF 'G-MARU0018-G2-RETRACTED PASS-WITH-MISS (G2 retracted; final tree keeps G1 v0.0017 baseline)' out/g2_retraction_check.txt || { echo "G-MARU0018-G2-RETRACTED FAIL (verdict)"; cat out/g2_retraction_check.txt; exit 1; }
grep -qF 'PREREG-MISS P3_moduleM_wall' out/g2_retraction_check.txt || { echo "G-MARU0018-G2-RETRACTED FAIL (P3 miss)"; cat out/g2_retraction_check.txt; exit 1; }
echo "G-MARU0018-G2-RETRACTED PASS-WITH-MISS (G2 moduleM 110.714->164.689s, cfgfix 4.829->5.552s, allocate 22671->64961; P2/P3/P4 misses recorded; retracted)"
# G-MARU0018-FINAL-BASE: G1 baseline restored
python3 tools/audit_maru0018_final.py > out/maru0018_final.txt 2>&1 || { echo "G-MARU0018-FINAL-BASE FAIL"; cat out/maru0018_final.txt; exit 1; }
grep -qF 'G-MARU0018-FINAL-BASE PASS' out/maru0018_final.txt || { echo "G-MARU0018-FINAL-BASE FAIL (gate)"; cat out/maru0018_final.txt; exit 1; }
echo "G-MARU0018-FINAL-BASE PASS (v0018 final runtime equals v0017 G1 sha 938120e6, G2 absent, V0018-ALL-SUITES-PASS gen2)"
# G-MARU0019-G3-RETRACTED: G3 probe misses + retraction
python3 tools/check_g3_retraction.py > out/g3_retraction_check.txt 2>&1 || { echo "G-MARU0019-G3-RETRACTED FAIL (run)"; cat out/g3_retraction_check.txt; exit 1; }
grep -qF 'G-MARU0019-G3-RETRACTED PASS-WITH-MISS (G3 retracted; C0 structural gates kept; final G1 baseline)' out/g3_retraction_check.txt || { echo "G-MARU0019-G3-RETRACTED FAIL (verdict)"; cat out/g3_retraction_check.txt; exit 1; }
grep -qF 'PREREG-MISS moduleM_not_regressed' out/g3_retraction_check.txt || { echo "G-MARU0019-G3-RETRACTED FAIL (P2 miss)"; cat out/g3_retraction_check.txt; exit 1; }
echo "G-MARU0019-G3-RETRACTED PASS-WITH-MISS (G3 moduleM 110.714->111.923s, mark 25336->24572, samples 114149->113553; P2/P3 misses recorded; retracted)"
# G-MARU0019-FINAL-STRUCTURAL: final G1 baseline + structural gates kept
python3 tools/audit_maru0019_final.py > out/maru0019_final.txt 2>&1 || { echo "G-MARU0019-FINAL-STRUCTURAL FAIL"; cat out/maru0019_final.txt; exit 1; }
grep -qF 'G-MARU0019-FINAL-STRUCTURAL PASS' out/maru0019_final.txt || { echo "G-MARU0019-FINAL-STRUCTURAL FAIL (gate)"; cat out/maru0019_final.txt; exit 1; }
( cd /research/maru_v0.0019 && bash verify.sh > out/verify19_dlm_recheck.log 2>&1 ) || { echo "G-MARU0019-FINAL-STRUCTURAL FAIL (maru verify recheck)"; tail -10 /research/maru_v0.0019/out/verify19_dlm_recheck.log; exit 1; }
grep -qF 'V0019-MARU-ALL-PASS' /research/maru_v0.0019/out/verify19_dlm_recheck.log || { echo "G-MARU0019-FINAL-STRUCTURAL FAIL (verify marker)"; exit 1; }
echo "G-MARU0019-FINAL-STRUCTURAL PASS (G1 sha938120e6; C0 BRIF/LOGIC-NOT/LITERAL structural gates; G3 absent; maru verify recheck PASS)"
# G-EMITTER-TOKENIZER: Maru ? character-literal tokenizer fix restores word-operand
# helper resolution (ptrtoint present in 20 previously missing emitter op sets)
timeout 1200 "$MARU" $FILES src/agent/ir_emitter_model_run.l > out/ir_emitter_model_run.txt 2>&1 || { echo "G-EMITTER-TOKENIZER FAIL (run)"; tail -20 out/ir_emitter_model_run.txt; exit 1; }
for em in NEG LT LE EQ GE GT ADD SUB MUL DIV AND OR XOR ASL ASR LOAD-I8 LOAD-CELL LOAD-OOP STORE-CELL STORE-OOP; do
  grep -qE "@@EMITTER \(emitter name $em kind (instr|cmp|arith) ops [^)]*ptrtoint" out/ir_emitter_model_run.txt || { echo "G-EMITTER-TOKENIZER FAIL ($em ptrtoint missing)"; exit 1; }
done
echo "G-EMITTER-TOKENIZER PASS (Maru ?\" char literal handled; word-operand in *EM-FUNC-BODIES*; ptrtoint restored on 20 emitters)"
# G-EMITTER-MODEL: native emit-llvm emitter extraction + direct re-parse oracle
python3 tools/compare_emitter_graph.py > out/emitter_model_compare.txt 2>&1 || { echo "G-EMITTER-MODEL FAIL (compare)"; cat out/emitter_model_compare.txt; exit 1; }
grep -qF '@@EMITTER-GRAPH (emittergraph unique 42 forms 43 dups 1 nodes 42)@@' out/ir_emitter_model_run.txt || { echo "G-EMITTER-MODEL FAIL (graph)"; tail -5 out/ir_emitter_model_run.txt; exit 1; }
grep -qF 'ORACLE-EMITTERS 42 forms 43 ptrtoint 21 mismatch 0' out/emitter_model_compare.txt || { echo "G-EMITTER-MODEL FAIL (oracle emitters)"; cat out/emitter_model_compare.txt; exit 1; }
grep -qF "LEGACY-GRAPH-DIFF native=42 graph=40 common=39 native_only=['LOAD-CELL', 'SPONENTRY', 'STORE-CELL'] graph_only=['NE']" out/emitter_model_compare.txt || { echo "G-EMITTER-MODEL FAIL (graph diff)"; cat out/emitter_model_compare.txt; exit 1; }
grep -qF 'G-EMITTER-ORACLE PASS' out/emitter_model_compare.txt || { echo "G-EMITTER-MODEL FAIL (oracle)"; cat out/emitter_model_compare.txt; exit 1; }
echo "G-EMITTER-MODEL PASS (native 42 emitters/43 forms; direct .ll/emit-llvm.l reparse matches all op sets; legacy graph diff documented)"
# G-EMITTER-PROV: residual pattern provenance attribution + multi-use
grep -qF '@@EMITTER-PROVSUM (emprovsum functions 509 dead_lit 2428 dead_all 2667 word_const 0 word_reg 111 i1 233 i8 12 same_i8 3 roundtrip_total 359 bitcast 17 indirect 17 unknown 0 multi_use 3)@@' out/ir_emitter_model_run.txt || { echo "G-EMITTER-PROV FAIL (sum)"; tail -5 out/ir_emitter_model_run.txt; exit 1; }
grep -qF '@@EMITTER-PROV (emprov word_reg|INTTOPTR->ASL 83)@@' out/ir_emitter_model_run.txt || { echo "G-EMITTER-PROV FAIL (pair)"; tail -20 out/ir_emitter_model_run.txt; exit 1; }
test "$(grep -cF '@@EMITTER-MULTI (emmulti same_i8 LOAD-I8' out/ir_emitter_model_run.txt)" = "3" || { echo "G-EMITTER-PROV FAIL (multi records)"; exit 1; }
grep -qF 'ORACLE-PAIRS-MATCH True count 359' out/emitter_model_compare.txt || { echo "G-EMITTER-PROV FAIL (pairs oracle)"; cat out/emitter_model_compare.txt; exit 1; }
grep -qF 'ORACLE-MULTI-MATCH True count 3' out/emitter_model_compare.txt || { echo "G-EMITTER-PROV FAIL (multi oracle)"; cat out/emitter_model_compare.txt; exit 1; }
echo "G-EMITTER-PROV PASS (509 functions: 2428 dead literal inttoptr; 359/359 pairs attributed; 3 same_i8 multi-use records; 0 UNKNOWN)"
# G-EMITTER-CEGIS: non-circular native CEGIS (actual rewrite oracle + retract path)
timeout 1800 "$MARU" $FILES src/agent/ir_emitter_cegis_run.l > out/ir_emitter_cegis_run.txt 2>&1 || { echo "G-EMITTER-CEGIS FAIL (run)"; tail -20 out/ir_emitter_cegis_run.txt; exit 1; }
python3 tools/check_emitter_cegis.py > out/emitter_cegis_compare.txt 2>&1 || { echo "G-EMITTER-CEGIS FAIL (oracle)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF '@@CEGIS-FEATURES (cegisfeatures labels_seen 5895 pair_same_block 359 pair_cross_block 0 pair_total 359)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (features)"; head -5 out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-UNIVERSE (cegisuniverse op O1_DROP_LITERAL real 3555 valid 2428 invalid 1127 invalid_phi 413 invalid_call 241 invalid_ret 17 synth 5)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (universe o1)"; head -5 out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-UNIVERSE (cegisuniverse op PAIR_ALL real 359 valid_o2 114 valid_o3 245 valid_o4 96 synth 6)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (universe pair)"; head -5 out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-UNIVERSE (cegisuniverse op O5_DIRECT_SUBST_NEG real 245 valid 0 invalid 245)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (universe o5)"; head -5 out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-RULE (cegisrule name O1_DROP_LITERAL op O1_DROP_LITERAL premises cons=NONE coverage 2428 revisions 1 retract 0 unsound 0)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (O1)"; cat out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-RULE (cegisrule name O2_PAIR_SUBST op O2_PAIR_SUBST premises width_ok=1 coverage 114 revisions 1 retract 0 unsound 0)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (O2)"; cat out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-RULE (cegisrule name O3_PAIR_ZEXT op O3_PAIR_ZEXT premises small=1,width_ok=0,dsttype=%word coverage 245 revisions 3 retract 0 unsound 0)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (O3)"; cat out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-RULE (cegisrule name O4_PAIR_DROP op O4_PAIR_DROP premises width_ok=1,oop_uses=2 coverage 96 revisions 2 retract 0 unsound 0)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (O4)"; cat out/ir_emitter_cegis_run.txt; exit 1; }
grep -qE '@@CEGIS-RULE \(cegisrule name O5_DIRECT_SUBST_NEG .* retract 1 ' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (O5 retract)"; cat out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF '@@CEGIS-CHECK (cegischeck lit_synth_rejected 4 lit_rej_phi 2 lit_rej_call 1 lit_rej_ret 1 pair_synth_rejected_o2 3 pair_synth_rejected_o3 5 pair_synth_rejected_o4 4 o5_retract 1 o5_tested 245 pair_covered 359 pair_real 359 unsound_total 0)@@' out/ir_emitter_cegis_run.txt || { echo "G-EMITTER-CEGIS FAIL (check)"; tail -5 out/ir_emitter_cegis_run.txt; exit 1; }
grep -qF 'ORACLE-CEGIS-OPT O1_DROP_LITERAL rc 0 instances 2428' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (opt o1)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF 'ORACLE-CEGIS-OPT O2_PAIR_SUBST rc 0 instances 114' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (opt o2)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF 'ORACLE-CEGIS-OPT O3_PAIR_ZEXT rc 0 instances 245' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (opt o3)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF 'ORACLE-CEGIS-OPT O4_PAIR_DROP rc 0 instances 96' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (opt o4)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF 'ORACLE-CEGIS-OPT O5_DIRECT_SUBST_NEG rc 1 instances 245' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (opt o5 negative)"; cat out/emitter_cegis_compare.txt; exit 1; }
grep -qF 'G-EMITTER-CEGIS-ORACLE PASS' out/emitter_cegis_compare.txt || { echo "G-EMITTER-CEGIS FAIL (oracle pass)"; cat out/emitter_cegis_compare.txt; exit 1; }
echo "G-EMITTER-CEGIS PASS (labels 5895/same_block 359 cross 0; actual-rewrite oracle; O1 2428 O2 114 O3 245 O4 96; O5 retract=1 with opt reject; opt verify O1-4 rc0)"
# G-TRANSFER-HELDOUT: frozen 0.0609 rules transferred without re-learning
python3 tools/check_emitter_transfer.py > out/emitter_transfer_compare.txt 2>&1 || { echo "G-TRANSFER-HELDOUT FAIL (oracle)"; cat out/emitter_transfer_compare.txt; exit 1; }
grep -qF 'G-TRANSFER-HELDOUT PASS' out/emitter_transfer_compare.txt || { echo "G-TRANSFER-HELDOUT FAIL (gate)"; cat out/emitter_transfer_compare.txt; exit 1; }
grep -qF 'XFER-v0016 roundtrip=359 dead_lit=2426 dead_all=2665 unknown=0 o1=2426 o2=114 o3=245 o4=96 union=359 bad=0' out/emitter_transfer_compare.txt || { echo "G-TRANSFER-HELDOUT FAIL (v0016)"; cat out/emitter_transfer_compare.txt; exit 1; }
grep -qF 'XFER-v0024 roundtrip=0 dead_lit=0 dead_all=0 unknown=0 o1=0 o2=0 o3=0 o4=0 union=0 bad=0' out/emitter_transfer_compare.txt || { echo "G-TRANSFER-HELDOUT FAIL (v0024)"; cat out/emitter_transfer_compare.txt; exit 1; }
grep -qF 'XFER-v0015 roundtrip=3980 dead_lit=66 dead_all=299 unknown=3621 o1=66 o2=3735 o3=245 o4=1434 union=3980 bad=0' out/emitter_transfer_compare.txt || { echo "G-TRANSFER-HELDOUT FAIL (v0015)"; cat out/emitter_transfer_compare.txt; exit 1; }
echo "G-TRANSFER-HELDOUT PASS (frozen rules: bad=0 missed=0 all versions; v0016 clean unknown=0; v0015 attribution unknown=3621 with sound rewrite coverage; v0024 all zero)"
# G-DED-LANG-ARITY3: variable-arity :dlposn/:dlsayn + arity-2 regression
python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_0611.txt 2>&1 || { echo "G-DED-LANG-ARITY3 FAIL (arity2 bench)"; cat out/ded_lang_bench_0611.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8' out/ded_lang_bench_0611.txt || { echo "G-DED-LANG-ARITY3 FAIL (arity2 score)"; cat out/ded_lang_bench_0611.txt; exit 1; }
python3 tools/run_ded_lang_arity3.py > out/ded_lang_arity3_0611.txt 2>&1 || { echo "G-DED-LANG-ARITY3 FAIL (arity3)"; cat out/ded_lang_arity3_0611.txt; exit 1; }
grep -qF 'G-DED-LANG-ARITY3 PASS' out/ded_lang_arity3_0611.txt || { echo "G-DED-LANG-ARITY3 FAIL (gate)"; cat out/ded_lang_arity3_0611.txt; exit 1; }
echo "G-DED-LANG-ARITY3 PASS (arity-2 8/8 preserved; :dlposn/:dlsayn arity-3 give/send learn2 rules pos5 neg2 rev0, parse3/3 gen2/2 persistence OK)"
# G-DED-LANG-NEG: negated surface arity-3 (:dlnotn/:dlnsayn) + regression
timeout 120 python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_0612.txt 2>&1 || { echo "G-DED-LANG-NEG FAIL (arity2 bench)"; cat out/ded_lang_bench_0612.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8' out/ded_lang_bench_0612.txt || { echo "G-DED-LANG-NEG FAIL (arity2 score)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_arity3.py > out/ded_lang_arity3_0612.txt 2>&1 || { echo "G-DED-LANG-NEG FAIL (arity3 bench)"; cat out/ded_lang_arity3_0612.txt; exit 1; }
grep -qF 'G-DED-LANG-ARITY3 PASS' out/ded_lang_arity3_0612.txt || { echo "G-DED-LANG-NEG FAIL (arity3 gate)"; exit 1; }
python3 tools/run_ded_lang_negation.py > out/ded_lang_neg_0612.txt 2>&1 || { echo "G-DED-LANG-NEG FAIL (negation)"; cat out/ded_lang_neg_0612.txt; exit 1; }
grep -qF 'G-DED-LANG-NEG PASS' out/ded_lang_neg_0612.txt || { echo "G-DED-LANG-NEG FAIL (gate)"; cat out/ded_lang_neg_0612.txt; exit 1; }
echo "G-DED-LANG-NEG PASS (arity2 8/8 + arity3 preserved; negative arity-3 :dlnotn/:dlnsayn parse 3/3 gen 2/2 neg/positive controls abstain; persistence OK)"
# G-DED-LANG-BRIDGE: learned language atoms/prohibitions into kernel state
timeout 120 python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_0613.txt 2>&1 || { echo "G-DED-LANG-BRIDGE FAIL (arity2)"; cat out/ded_lang_bench_0613.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8' out/ded_lang_bench_0613.txt || { echo "G-DED-LANG-BRIDGE FAIL (arity2 score)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_arity3.py > out/ded_lang_arity3_0613.txt 2>&1 || { echo "G-DED-LANG-BRIDGE FAIL (arity3)"; cat out/ded_lang_arity3_0613.txt; exit 1; }
grep -qF 'G-DED-LANG-ARITY3 PASS' out/ded_lang_arity3_0613.txt || { echo "G-DED-LANG-BRIDGE FAIL (arity3 gate)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_negation.py > out/ded_lang_neg_0613.txt 2>&1 || { echo "G-DED-LANG-BRIDGE FAIL (negation)"; cat out/ded_lang_neg_0613.txt; exit 1; }
grep -qF 'G-DED-LANG-NEG PASS' out/ded_lang_neg_0613.txt || { echo "G-DED-LANG-BRIDGE FAIL (neg gate)"; exit 1; }
python3 tools/run_ded_lang_kernel_bridge.py > out/ded_lang_bridge_0613.txt 2>&1 || { echo "G-DED-LANG-BRIDGE FAIL (bridge)"; cat out/ded_lang_bridge_0613.txt; exit 1; }
grep -qF 'G-DED-LANG-BRIDGE PASS' out/ded_lang_bridge_0613.txt || { echo "G-DED-LANG-BRIDGE FAIL (gate)"; cat out/ded_lang_bridge_0613.txt; exit 1; }
echo "G-DED-LANG-BRIDGE PASS (learned positive/negative surfaces -> kernel facts/prohibitions; conflicts rejected; holds true/false; save/load persists facts+prohibitions)"
# G-EMITTER-NEWRESID-B8: new residual IR class audit outside old 359-pair schema
python3 tools/check_emitter_newresid.py > out/emitter_newresid_0614.txt 2>&1 || { echo "G-EMITTER-NEWRESID-B8 FAIL"; cat out/emitter_newresid_0614.txt; exit 1; }
grep -qF 'G-EMITTER-NEWRESID-B8 PASS' out/emitter_newresid_0614.txt || { echo "G-EMITTER-NEWRESID-B8 FAIL (gate)"; cat out/emitter_newresid_0614.txt; exit 1; }
echo "G-EMITTER-NEWRESID-B8 PASS (old schema active v0019 then zero v0024+; residual class tracked; maru v0027 B8 reduces logicnot chains 57->32, lines 48640->48537, inttoptr_i1 332->323, icmp_ne_oop 1586->1570)"
# G-DED-REPL-ITER: iterative DLM REPL input path (long input / 4 facts + 4 prohibitions)
python3 tools/run_ded_lang_long_input.py > out/ded_lang_long_input_0615.txt 2>&1 || { echo "G-DED-REPL-ITER FAIL"; cat out/ded_lang_long_input_0615.txt; exit 1; }
grep -qF 'G-DED-REPL-ITER PASS' out/ded_lang_long_input_0615.txt || { echo "G-DED-REPL-ITER FAIL (gate)"; cat out/ded_lang_long_input_0615.txt; exit 1; }
timeout 120 python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_0615.txt 2>&1 || { echo "G-DED-REPL-ITER FAIL (arity2)"; cat out/ded_lang_bench_0615.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8' out/ded_lang_bench_0615.txt || { echo "G-DED-REPL-ITER FAIL (arity2 score)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_arity3.py > out/ded_lang_arity3_0615.txt 2>&1 || { echo "G-DED-REPL-ITER FAIL (arity3)"; cat out/ded_lang_arity3_0615.txt; exit 1; }
grep -qF 'G-DED-LANG-ARITY3 PASS' out/ded_lang_arity3_0615.txt || { echo "G-DED-REPL-ITER FAIL (arity3 gate)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_negation.py > out/ded_lang_neg_0615.txt 2>&1 || { echo "G-DED-REPL-ITER FAIL (negation)"; cat out/ded_lang_neg_0615.txt; exit 1; }
grep -qF 'G-DED-LANG-NEG PASS' out/ded_lang_neg_0615.txt || { echo "G-DED-REPL-ITER FAIL (neg gate)"; exit 1; }
python3 tools/run_ded_lang_kernel_bridge.py > out/ded_lang_bridge_0615.txt 2>&1 || { echo "G-DED-REPL-ITER FAIL (bridge)"; cat out/ded_lang_bridge_0615.txt; exit 1; }
grep -qF 'G-DED-LANG-BRIDGE PASS' out/ded_lang_bridge_0615.txt || { echo "G-DED-REPL-ITER FAIL (bridge gate)"; exit 1; }
echo "G-DED-REPL-ITER PASS (iterative REPL byte loop + tokenizer: long 9000-space line and 1500 empty lines rc0; 4 facts + 4 prohibitions + 2 negative parses + conflict + holds + reload all pass; arity2/arity3/negation/bridge preserved)"
# G-DED-LANG-RETRACT: bridge fact/prohibition retraction + negative controls
python3 tools/run_ded_lang_retract.py > out/ded_lang_retract_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL"; cat out/ded_lang_retract_0616.txt; exit 1; }
grep -qF 'G-DED-LANG-RETRACT PASS' out/ded_lang_retract_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (gate)"; cat out/ded_lang_retract_0616.txt; exit 1; }
timeout 120 python3 tools/run_ded_lang_bench.py > out/ded_lang_bench_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL (arity2)"; cat out/ded_lang_bench_0616.txt; exit 1; }
grep -qF 'DEDLANG deductive 8/8' out/ded_lang_bench_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (arity2 score)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_arity3.py > out/ded_lang_arity3_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL (arity3)"; cat out/ded_lang_arity3_0616.txt; exit 1; }
grep -qF 'G-DED-LANG-ARITY3 PASS' out/ded_lang_arity3_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (arity3 gate)"; exit 1; }
timeout 120 python3 tools/run_ded_lang_negation.py > out/ded_lang_neg_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL (negation)"; cat out/ded_lang_neg_0616.txt; exit 1; }
grep -qF 'G-DED-LANG-NEG PASS' out/ded_lang_neg_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (neg gate)"; exit 1; }
python3 tools/run_ded_lang_kernel_bridge.py > out/ded_lang_bridge_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL (bridge)"; cat out/ded_lang_bridge_0616.txt; exit 1; }
grep -qF 'G-DED-LANG-BRIDGE PASS' out/ded_lang_bridge_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (bridge gate)"; exit 1; }
python3 tools/run_ded_lang_long_input.py > out/ded_lang_long_input_0616.txt 2>&1 || { echo "G-DED-LANG-RETRACT FAIL (long input)"; cat out/ded_lang_long_input_0616.txt; exit 1; }
grep -qF 'G-DED-REPL-ITER PASS' out/ded_lang_long_input_0616.txt || { echo "G-DED-LANG-RETRACT FAIL (long input gate)"; exit 1; }
echo "G-DED-LANG-RETRACT PASS (:dlretract fact/prohibition -> holds false, conflict cleared; reassert/reprohibit/absent/abstain; save/load persists retracted state; existing arity2/arity3/negation/bridge/long-input preserved)"
# G-WEB-DIALOG-CONV: autonomous nondet live web learning -> multi-turn dialogue
timeout 300 python3 tools/run_web_dialog_bench.py > out/web_dialog_0617.txt 2>&1 || { echo "G-WEB-DIALOG-CONV FAIL"; cat out/web_dialog_0617.txt; exit 1; }
grep -qF 'G-WEB-DIALOG-CONV PASS' out/web_dialog_0617.txt || { echo "G-WEB-DIALOG-CONV FAIL (gate)"; cat out/web_dialog_0617.txt; exit 1; }
echo "G-WEB-DIALOG-CONV PASS (DLM REPL nondet choice stream fetches 4 live simple.wikipedia pages (branches 6, live 4), learns 12 templates/observations, answers 8 multi-turn questions incl. 2 pronoun follow-ups + unknown abstain, cites sources, retracts water, save/load preserves answers/context/retraction)"
# G-SELFCODED-MARU-GATE: DLM synthesizes a Maru Lisp transcript helper and a fresh Maru oracle verifies it
timeout 240 python3 tools/run_selfcode_gate_bench.py > out/selfcode_gate_0618.txt 2>&1 || { echo "G-SELFCODED-MARU-GATE FAIL"; cat out/selfcode_gate_0618.txt; exit 1; }
grep -qF 'G-SELFCODED-MARU-GATE PASS' out/selfcode_gate_0618.txt || { echo "G-SELFCODED-MARU-GATE FAIL (gate)"; cat out/selfcode_gate_0618.txt; exit 1; }
echo "G-SELFCODED-MARU-GATE PASS (DLM synthesized sc-marker-val in Maru Lisp after 10 candidates; fresh Maru oracle held-out parity 10/10 incl. malformed/absent negative controls; generated out/selfcode_sc_marker_val.l)"
# G-WEB-PY2MARU: web-referenced Python->Maru-Lisp translation learning in DLM REPL
timeout 240 python3 tools/run_web_py2maru_bench.py > out/web_py2maru_0619.txt 2>&1 || { echo "G-WEB-PY2MARU FAIL"; cat out/web_py2maru_0619.txt; exit 1; }
grep -qF 'G-WEB-PY2MARU PASS' out/web_py2maru_0619.txt || { echo "G-WEB-PY2MARU FAIL (gate)"; cat out/web_py2maru_0619.txt; exit 1; }
echo "G-WEB-PY2MARU PASS (DLM live web search+refs FizzBuzz/Factorial 4py/4lisp files, 7 learned rules def/if/for_range/print/mod/eq/return; baseline abstains; held-out Python translated to Maru Lisp and fresh-Maru execution parity is_even/triple/fizzbuzz_small; unknown construct abstains)"
# G-MARU-LANG-LEARN: DLM REPL learns Maru token/ngram knowledge and generates novel Maru forms
timeout 600 python3 tools/run_maru_lang_learn_bench.py > out/maru_lang_learn_0620.txt 2>&1 || { echo "G-MARU-LANG-LEARN FAIL"; cat out/maru_lang_learn_0620.txt; exit 1; }
grep -qF 'G-MARU-LANG-LEARN PASS' out/maru_lang_learn_0620.txt || { echo "G-MARU-LANG-LEARN FAIL (gate)"; cat out/maru_lang_learn_0620.txt; exit 1; }
echo "G-MARU-LANG-LEARN PASS (DLM learned 14-file Maru corpus 2875 tokens/217 vocab; heldout top1 145/321 vs uni 77 and reversed 53, top5 211 vs 180/118; accumulation 83->128->145; save/load exact; 5 novel balanced generated forms fresh-Maru parsed; web raw ingest 62 tokens)"
echo "V0620-AGENT-ALL-PASS"
