#!/usr/bin/env bash
# dlm 0.0526 — 실제 네트워크 호스트명 fetch 게이트 (외부 DNS/TCP 필요).
# Maru 단독: DNS A 질의 -> SNI/Host=호스트명 -> ISRG Root X1 앵커로 CA 검증 -> provenance.
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p $OUT
source tools/maru_env.sh
$MARU $FILES src/agent/test_net_host.l > $OUT/net.txt 2>&1 || true
grep -qE '@@NET \(https host raw.githubusercontent.com ip [0-9]+ bytes [0-9]+ x509 32 ' $OUT/net.txt || { echo "V0560-NET FAIL (실제 호스트명 fetch 실패)"; cat $OUT/net.txt; exit 1; }
grep -qE '@@NET-SRC \(\(ok raw.githubusercontent.com /octocat/Hello-World/master/README [0-9]+ 443 [0-9]+ 32 [0-9]+ [0-9]+ [0-9]+\)\)@@' $OUT/net.txt || { echo "V0560-NET FAIL (provenance 없음)"; cat $OUT/net.txt; exit 1; }
grep -qE '@@NET-PROV \(ok raw\.githubusercontent\.com [0-9]+ /octocat/Hello-World/master/README 443 [0-9]+ 32 [0-9]+ [0-9]+ [0-9]+\)@@' $OUT/net.txt || { echo "V0560-NET FAIL (provenance 저널 없음)"; cat $OUT/net.txt; exit 1; }
echo "V0560-NET PASS (실제 DNS+CA 검증 fetch, x509=32 OK, provenance 기록)"

# 0527: 실제 웹 텍스트 -> 오픈 술어 관측
$MARU $FILES src/agent/test_net_open.l > $OUT/net_open.txt 2>&1 || true
grep -qE '@@NO \(https-open host simple\.wikipedia\.org ip [0-9]+ bytes [0-9]+ x509 32 sents [0-9]+ ok [0-9]+ other [0-9]+ atoms [0-9]+ atoms [0-9]+\)@@' $OUT/net_open.txt && true
grep -qE '@@NO \(https-open host simple\.wikipedia\.org ip [0-9]+ bytes [0-9]+ x509 32 sents [0-9]+ ok [1-9][0-9]* other [0-9]+ atoms [0-9]+\)@@' $OUT/net_open.txt || { echo "V0560-NET FAIL (오픈 관측 0)"; cat $OUT/net_open.txt; exit 1; }
grep -q '@@NO-Q true@@' $OUT/net_open.txt || { echo "V0560-NET FAIL (물 관측 질의)"; cat $OUT/net_open.txt; exit 1; }
grep -qE '@@NO-OBS [2-9][0-9]*@@' $OUT/net_open.txt || { echo "V0560-NET FAIL (관측 수)"; cat $OUT/net_open.txt; exit 1; }
grep -qE 'open simple\.wikipedia\.org [0-9]+ /api/rest_v1/page/summary/Water 443 [0-9]+ 32 [0-9]+ [0-9]+ [0-9]+' $OUT/net_open.txt || { echo "V0560-NET FAIL (오픈 provenance)"; cat $OUT/net_open.txt; exit 1; }
echo "V0560-NET PASS (실제 위키 텍스트 -> 오픈 술어 관측 2건, compound(water), provenance 기록)"

# 0528: 웹 관측 코퍼스에서 기저 공리 유도 + 홀드아웃(LOOCV) + 커널 확인
python3 tools/geo_basis.py > $OUT/geo_basis.json
python3 - "$OUT/geo_basis.json" <<'PYEOF'
import json,sys
r=json.load(open(sys.argv[1]))
assert r["facts"]==65 and r["titles"]==26, r
assert r["folds"]==["Japan","India","China"], r["folds"]
assert r["train_rule_first_fold"]==["q","continent"], r["train_rule_first_fold"]
L=r["learned"]
assert (L["tp"],L["fp"],L["fn"])==(3,0,0), L
for t,v in L["per_fold"].items():
    assert v["rule"]==["q","continent"] and v["derived"]==[t.lower()] and v["fp"]==[] and v["fn"]==[], (t,v)
B=r["baselines"]
assert (B["empty"]["tp"],B["empty"]["fp"],B["empty"]["fn"])==(0,0,3), B["empty"]
assert (B["in_static"]["tp"],B["in_static"]["fp"],B["in_static"]["fn"])==(3,30,0), B["in_static"]
print("V0560-BASIS PASS (규칙 country(X):-in(X,Y),continent(Y) LOOCV TP3/FP0/FN0; 기준선 empty 0/0/3, in-static 3/30/0)")
PYEOF
$MARU $FILES src/agent/test_geo_kernel.l > $OUT/geo_kernel.txt 2>&1 || true
grep -q '@@GEO-DERIVE (true true)@@' $OUT/geo_kernel.txt || { echo "V0560-KERNEL FAIL (파생)"; cat $OUT/geo_kernel.txt; exit 1; }
grep -q '@@GEO-NOFP (() ())@@' $OUT/geo_kernel.txt || { echo "V0560-KERNEL FAIL (오파생)"; cat $OUT/geo_kernel.txt; exit 1; }
echo "V0560-KERNEL PASS (커널 n-close 가 country(japan) 파생, country(paris/cairo) 미파생)"
