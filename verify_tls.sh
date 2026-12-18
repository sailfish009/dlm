#!/usr/bin/env bash
# dlm 0.0457 — TLS 게이트 (로컬 openssl s_server 필요; 오프라인 verify.sh 와 분리).
# 두 팔: 고정 앵커 -> 핸드셰이크 완료 / 앵커 없음 -> NOT_TRUSTED.
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p $OUT
source tools/maru_env.sh
PORT=4443
start_server() {
  openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
    -tls1_2 -www -quiet -naccept 1 > $OUT/s_server.log 2>&1 &
  SPID=$!
  for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && return 0; sleep 0.1; done
  echo "TLS FAIL: 서버 기동 실패"; cat $OUT/s_server.log; return 1
}
stop_server(){ kill ${SPID:-0} 2>/dev/null || true; wait ${SPID:-0} 2>/dev/null || true; }

start_server
$MARU $FILES src/agent/test_tls_on.l > $OUT/tls_on.txt 2>&1 || true
stop_server
grep -q '@@TLS-ON-ERR 0@@' $OUT/tls_on.txt || { echo "V0560-TLS FAIL (엔진 오류)"; cat $OUT/tls_on.txt; exit 1; }
RESP=$(grep -o '@@TLS-ON-RESP [0-9]*@@' $OUT/tls_on.txt | sed 's/.* //; s/@@//')
if [[ -z "${RESP:-}" || "${RESP:-0}" -eq 0 ]]; then
  echo "V0560-TLS-INCOMPLETE (응답 0바이트)"; cat $OUT/tls_on.txt; exit 1
fi
grep -q '@@TLS-ON-PREFIX (72 84 84 80 47)@@' $OUT/tls_on.txt || { echo "V0560-TLS FAIL (응답이 HTTP/ 로 시작하지 않음)"; cat $OUT/tls_on.txt; exit 1; }
echo "V0560-TLS-ON PASS (고정 앵커 -> HTTP 응답 ${RESP}바이트, 접두 HTTP/, BR_ERR 0)"

# HTTPS -> 문장 투입 (-WWW 는 cwd 기준 파일 제공)
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 1 > $OUT/s_server_www.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_https.l > $OUT/https.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
grep -qE '@@HT-FETCH \(https bytes [0-9]+ lines [0-9]+ ok ([3-9]|[1-9][0-9]+)' $OUT/https.txt || { echo "V0560-HTTPS FAIL (문장 투입 ok<3)"; cat $OUT/https.txt; exit 1; }
grep -q '@@HT-ALICE true@@' $OUT/https.txt || { echo "V0560-HTTPS FAIL (도출 실패)"; cat $OUT/https.txt; exit 1; }
grep -q '@@HT-BUDGET true@@' $OUT/https.txt || { echo "V0560-HTTPS FAIL (규칙 도출 실패)"; cat $OUT/https.txt; exit 1; }
echo "V0560-HTTPS PASS (HTTPS 응답 -> 6줄 중 4줄 수용, 헤더 2줄 기권, 사실·규칙·금지 반영, 도출 true)"

# 0526: 호스트명 fetch — 로컬 UDP DNS + SNI/Host + CA 검증 + provenance
python3 tools/dns_server.py 15353 127.0.0.1 > $OUT/dns.log 2>&1 & DPID=$!
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 4 > $OUT/s_server_host.log 2>&1 & SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_https_host.l > $OUT/https_host.txt 2>&1 || true
$MARU $FILES src/agent/test_https_wrong.l > $OUT/https_wrong.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
kill $DPID 2>/dev/null || true
grep -qE '@@DH-FETCH \(https host maru-test ip 2130706433 bytes [0-9]+ x509 32 lines 6 ok 4 other 2 atoms 3\)@@' $OUT/https_host.txt || { echo "V0560-HOST FAIL (호스트명 fetch/검증)"; cat $OUT/https_host.txt; exit 1; }
grep -q '@@DH-ALICE true@@' $OUT/https_host.txt || { echo "V0560-HOST FAIL (문장 투입)"; cat $OUT/https_host.txt; exit 1; }
grep -q '@@DH-WRONG (https tls-fail 56 x509 56 ip 2130706433 host wrong.local)@@' $OUT/https_host.txt || { echo "V0560-HOST FAIL (호스트명 불일치 거부)"; cat $OUT/https_host.txt; exit 1; }
grep -q '@@DH-SRC2 2@@' $OUT/https_host.txt || { echo "V0560-HOST FAIL (provenance 2건)"; cat $OUT/https_host.txt; exit 1; }
grep -q '@@DW-FETCH (https tls-fail 56 x509 56 ip 2130706433 host wrong.local)@@' $OUT/https_wrong.txt || { echo "V0560-WRONG FAIL"; cat $OUT/https_wrong.txt; exit 1; }
grep -q '@@DW-STATUS (facts 0 derived 0 rules 2)@@' $OUT/https_wrong.txt || { echo "V0560-WRONG FAIL (사실 유입 0)"; cat $OUT/https_wrong.txt; exit 1; }
grep -q '@@DW-SRC 1@@' $OUT/https_wrong.txt || { echo "V0560-WRONG FAIL (실패 provenance 기록)"; cat $OUT/https_wrong.txt; exit 1; }
echo "V0560-HOST PASS (DNS 호스트명 -> SNI/Host/CA 검증 OK, 호스트 불일치 56 거부·사실 0, provenance 기록)"

# 0527: 오픈 술어 추출 — 실제 텍스트 파일(로컬 DNS+HTTPS) -> 커널 관측
python3 tools/dns_server.py 15353 127.0.0.1 > $OUT/dns2.log 2>&1 & DPID=$!
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 2 > $OUT/s_server_open.log 2>&1 & SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_open_host.l > $OUT/open_host.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
kill $DPID 2>/dev/null || true
grep -qE '@@OH \(https-open host maru-test ip 2130706433 bytes [0-9]+ x509 32 sents 8 ok 5 other 3 atoms 5\)@@' $OUT/open_host.txt || { echo "V0560-OPEN FAIL (오픈 추출 수치)"; cat $OUT/open_host.txt; exit 1; }
for w in OH-SKY OH-HAVE OH-CAN OH-BURN OH-NEED; do
  grep -q "@@$w true@@" $OUT/open_host.txt || { echo "V0560-OPEN FAIL ($w)"; cat $OUT/open_host.txt; exit 1; }
done
grep -q '@@OH-OBS (obs 5 ' $OUT/open_host.txt || { echo "V0560-OPEN FAIL (observations)"; cat $OUT/open_host.txt; exit 1; }
echo "V0560-OPEN PASS (실제 텍스트 8문장 중 5개 오픈 원자: blue(sky) have(birds,wings) can(cats,climb) burn(fire,wood) need(plants,sunlight), 기권 3)"

# 수용률 재현 (탐색 수치의 재현만 단언; 가설 지지는 주장하지 않음)
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 4 > $OUT/s_server_acc.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_accept.l > $OUT/accept.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
grep -q '@@A-VOCAB (https bytes 168 lines 6 ok 4 other 2 atoms 4)@@' $OUT/accept.txt || { echo "V0560-ACCEPT FAIL (vocab)"; cat $OUT/accept.txt; exit 1; }
grep -q '@@A-PROSE (https bytes 366 lines 5 ok 0 other 5 atoms 4)@@' $OUT/accept.txt || { echo "V0560-ACCEPT FAIL (prose)"; cat $OUT/accept.txt; exit 1; }
grep -q '@@A-HTML (https bytes 252 lines 8 ok 0 other 8 atoms 4)@@' $OUT/accept.txt || { echo "V0560-ACCEPT FAIL (html)"; cat $OUT/accept.txt; exit 1; }
grep -q '@@A-MIXED (https bytes 207 lines 6 ok 2 other 4 atoms 4)@@' $OUT/accept.txt || { echo "V0560-ACCEPT FAIL (mixed)"; cat $OUT/accept.txt; exit 1; }
echo "V0560-ACCEPT PASS (어휘 4/6, 산문 0/5, 마크업 0/8, 혼합 2/6 — 탐색 수치 재현)"

# 0461 확증: 사전등록된 6문서 예측 (새 코퍼스)
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 6 > $OUT/s_server_acc2.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_accept2.l > $OUT/accept2.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
grep -q '@@B-VOCAB (https bytes 183 lines 7 ok 5 other 2 atoms 5)@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P1 어휘)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-PROSE (https bytes 277 lines 5 ok 0 other 5 atoms 5)@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P2 산문)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-HTML (https bytes 196 lines 8 ok 0 other 8 atoms 5)@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P3 마크업)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-MIXED (https bytes 312 lines 8 ok 3 other 5 atoms 5)@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P4 혼합)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-ONELINE (https bytes 129 lines 3 ok 0 other 3 atoms 5)@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P5 한줄)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-NEGS 3@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P6 금지)"; cat $OUT/accept2.txt; exit 1; }
grep -q '@@B-GUARDS 1@@' $OUT/accept2.txt || { echo "V0560-CONFIRM FAIL (P6 guard)"; cat $OUT/accept2.txt; exit 1; }
echo "V0560-CONFIRM PASS (P1 5/7, P2 0, P3 0, P4 3, P5 0, P6 negs=3 guards=1 — 전 예측 성립)"

# 0462: HTML 태그 제거로 마크업 내부 문장 회수 (사전등록 P1-P4)
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 3 > $OUT/s_server_strip.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_strip.l > $OUT/strip.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
grep -q '@@S-HTML-RAW (https bytes 196 lines 8 ok 0 other 8 atoms 0)@@' $OUT/strip.txt || { echo "V0560-STRIP FAIL (P3 대조)"; cat $OUT/strip.txt; exit 1; }
grep -q '@@S-HTML-STRIP (https bytes 196 lines 6 ok 3 other 3 atoms 3)@@' $OUT/strip.txt || { echo "V0560-STRIP FAIL (P1 회수)"; cat $OUT/strip.txt; exit 1; }
for w in S-CAROL S-BOB S-ALICE; do
  grep -q "@@$w true@@" $OUT/strip.txt || { echo "V0560-STRIP FAIL (P2 동일성: $w)"; cat $OUT/strip.txt; exit 1; }
done
grep -q '@@S-VOCAB-STRIP (https bytes 183 lines 7 ok 5 other 2 atoms 5)@@' $OUT/strip.txt || { echo "V0560-STRIP FAIL (P4 무해성)"; cat $OUT/strip.txt; exit 1; }
echo "V0560-STRIP PASS (마크업 0->3 회수, 회수 문장이 태그 없는 경우와 같은 사실 생성, 태그 없는 문서 무변화)"

# 0463: 태그 제거 경로와 직접 투입 경로의 원자 집합 동일성
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 2 > $OUT/s_server_atoms.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_atoms_a.l > $OUT/atoms_a.txt 2>&1 || true
$MARU $FILES src/agent/test_atoms_d.l > $OUT/atoms_d.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
$MARU $FILES src/agent/test_atoms_b.l > $OUT/atoms_b.txt 2>&1 || true
$MARU $FILES src/agent/test_atoms_c.l > $OUT/atoms_c.txt 2>&1 || true
python3 - "$OUT" <<'PYEOF'
import re, sys
out = sys.argv[1]
def atoms(path, label):
    txt = open(path, encoding="utf-8", errors="replace").read()
    m = re.search(r"@@" + label + r" (.*)@@", txt)
    if not m: raise SystemExit("MISSING " + label + " in " + path)
    body = m.group(1).strip()
    if body in ("", "()"): return []
    parts = re.findall(r"\(atom [^()]*\([^()]*\)\)", body)
    return sorted(parts)
A = atoms(f"{out}/atoms_a.txt", "A-ATOMS")
B = atoms(f"{out}/atoms_b.txt", "B-ATOMS")
C = atoms(f"{out}/atoms_c.txt", "C-ATOMS")
D = atoms(f"{out}/atoms_d.txt", "D-ATOMS")
print(f"0463 |A(strip)={len(A)} |B(direct)={len(B)} |C(reversed)={len(C)} |D(raw)={len(D)}")
ok = True
if len(A) != 3 or len(B) != 3: print("V0560-ATOMS FAIL (P2 크기)"); ok = False
if A != B: print("V0560-ATOMS FAIL (P1 동일성)"); ok = False
if C != A: print("V0560-ATOMS FAIL (P4 순서 무관)"); ok = False
if D != []: print("V0560-ATOMS FAIL (P3 대조)"); ok = False
raise SystemExit(0 if ok else 1)
PYEOF
echo "V0560-ATOMS PASS (태그제거 경로와 직접투입 경로의 폐포 원자 집합 동일, 순서 무관, 원본은 0개)"

# 0464: 재조회 멱등성 (의미 불변 / 구조 팽창)
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 3 > $OUT/s_server_idem.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_idem.l > $OUT/idem.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
for want in 'I-R1 3' 'I-U1 3' 'I-S1 3' 'I-R2 3' 'I-U2 3' 'I-S2 3' 'I-S3 7' 'I-U3 5'; do
  grep -q "@@$want@@" $OUT/idem.txt || { echo "V0560-IDEM FAIL ($want)"; cat $OUT/idem.txt; exit 1; }
done
echo "V0560-IDEM PASS (RAW 3=3, UNIQ 3=3, 로그 3=3 불변: 원자·발화 중복 모두 제거, 이후 문서는 7)"

# 0467: 로그 중복 제거의 영속화 멱등성
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 2 > $OUT/s_server_log.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_log_a.l > $OUT/log_a.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
$MARU $FILES src/agent/test_log_persist.l > $OUT/log_p.txt 2>&1 || true
grep -q '@@P-S 7@@' $OUT/log_a.txt || { echo "V0560-LOG FAIL (P3 문서 2건 등록)"; cat $OUT/log_a.txt; exit 1; }
for want in 'L-S1 7' 'L-S2 7' 'L-NEGS 3' 'L-GUARDS 1'; do
  grep -q "@@$want@@" $OUT/log_p.txt || { echo "V0560-LOG FAIL ($want)"; cat $OUT/log_p.txt; exit 1; }
done
grep -q '@@L-HOLDS true@@' $OUT/log_p.txt || { echo "V0560-LOG FAIL (P5 의미 보존)"; cat $OUT/log_p.txt; exit 1; }
echo "V0560-LOG PASS (save->load 2회: 로그 7 불변, 금지 3·guard 1·도출 true 보존)"

# 0518: HTML v2 — script/style 제거, 엔티티, 문장 분리
openssl s_server -accept $PORT -cert data/tls/cert.pem -key data/tls/key.pem \
  -tls1_2 -WWW -quiet -naccept 2 > $OUT/s_server_w2.log 2>&1 &
SPID=$!
for _ in $(seq 1 40); do ss -ltn 2>/dev/null | grep -q ":$PORT " && break; sleep 0.1; done
$MARU $FILES src/agent/test_strip2.l > $OUT/strip2.txt 2>&1 || true
kill $SPID 2>/dev/null || true; wait $SPID 2>/dev/null || true
for want in 'W-SCRIPT (https bytes 248 lines 6 ok 4 other 2 atoms 4)' 'W-HIDDEN-READ ()' \
            'W-HIDDEN-WRITE ()' 'W-VISIBLE (true true true true)' \
            'W-ONELINE (https bytes 129 lines 6 ok 4 other 2 atoms 5)' 'W-SOURCES 2'; do
  grep -qF "@@$want@@" $OUT/strip2.txt || { echo "V0560-HTML2 FAIL: $want"; cat $OUT/strip2.txt; exit 1; }
done
echo "V0560-HTML2 PASS (script/style 숨은 문장 2개 미수용, 한 줄 4문장 분리 수용, 출처 2건 기록)"

start_server
$MARU $FILES src/agent/test_tls_off.l > $OUT/tls_off.txt 2>&1 || true
stop_server
grep -q '@@TLS-OFF-ERR 62@@' $OUT/tls_off.txt || { echo "V0560-TLS FAIL (대조군: NOT_TRUSTED 아님)"; cat $OUT/tls_off.txt; exit 1; }
echo "V0560-TLS-OFF PASS (앵커 없음 -> BR_ERR_X509_NOT_TRUSTED 62)"
echo "V0560-TLS-ALL-PASS"
