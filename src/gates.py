#!/usr/bin/env python3
"""gates.py — C5 판정 엔진. 퇴화 지표를 기계적으로 거부한다.
R1 천장==기준선  R2 무이득  R3 변이수용  R4 유의성(p>=0.05)  R5 상수출력
사용: gates.py (자가검사) | gates.py --check NAME METRIC CEIL BASE WINS N MUT_OK [VAR]"""
import math, sys
def p1(w, n): return 1.0 if n <= 0 else sum(math.comb(n, i) for i in range(w, n+1)) / 2**n
def verdict(nm, m, ceil, base, w, n, mut, var=1.0):
    p = p1(w, n)
    if ceil == base: return f"GATE {nm} REJECT degenerate-metric"
    if var == 0.0:   return f"GATE {nm} REJECT constant-output"
    if m <= base:    return f"GATE {nm} REJECT no-gain {m}<={base}"
    if not mut:      return f"GATE {nm} REJECT mutation-accepted"
    if p >= 0.05:    return f"GATE {nm} REJECT not-significant p={p:.4f}"
    return f"GATE {nm} PASS metric={m}>base={base} wins={w}/{n} p={p:.4f}"
def selftest():
    cs = [("degen",11,11,11,7,7,True,1.0,"REJECT"),("const",47,90,40,7,7,True,0.0,"REJECT"),
          ("nogain",40,90,40,7,7,True,1.0,"REJECT"),("mut",47,90,40,7,7,False,1.0,"REJECT"),
          ("weak",41,90,40,2,7,True,1.0,"REJECT"),("good",47,90,40,7,7,True,1.0,"PASS")]
    bad = 0
    for nm,m,c,b,w,n,mu,v,want in cs:
        got = verdict(nm,m,c,b,w,n,mu,v).split()[2]; ok = got == want; bad += 0 if ok else 1
        print(f"SELFTEST {nm}: want={want} got={got} {'OK' if ok else 'FAIL'}")
    print(f"GATES-SELFTEST cases={len(cs)} fail={bad}")
    return bad
if __name__ == "__main__":
    if len(sys.argv) >= 9 and sys.argv[1] == "--check":
        a = sys.argv[2:]
        print(verdict(a[0],float(a[1]),float(a[2]),float(a[3]),int(a[4]),int(a[5]),a[6]=="1",float(a[7]) if len(a)>7 else 1.0))
    else: sys.exit(1 if selftest() else 0)
