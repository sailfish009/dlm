#!/usr/bin/env python3
"""measure.py — 0450 C1: 0443 추출 연산자 외삽. 미사용 시드 160-199 (40시드).
주지표 fd(basis,CLEAN) 1024입력 정수. 이중모드 대비 평균·중앙값·fd==0·fd>=200 비율 병기. 순수 Python 독립 재계산."""
import subprocess, os, re, statistics as st
from pathlib import Path
R=Path(__file__).resolve().parents[1]; os.chdir(R)
E=["E0","E1","E2","E3","E4","E5"]
SEEDS=list(range(160,200)); N=len(SEEDS); BIN="out/core"
ANT=[[0,1,2],[3,4],[5,6,7],[8,9],[10,11,12,13]]
def sexp(s):
    toks=re.findall(r'\(|\)|[^\s()]+', s.replace('(list','(')); pos=0
    def parse():
        nonlocal pos
        t=toks[pos]; pos+=1
        if t=='(':
            out=[]
            while toks[pos]!=')': out.append(parse())
            pos+=1; return out
        return float(t) if ('.' in t or 'e' in t.lower()) else int(t)
    return parse()
def defines(txt):
    d={}
    for line in txt.splitlines():
        m=re.match(r'\(define (\S+) (.*)\)$',line)
        if m and (m.group(2).startswith('(') or re.match(r'^-?[\d.]',m.group(2))): d[m.group(1)]=sexp(m.group(2))
    return d
def sev(pol,x):
    v=list(x)
    for u,ants in enumerate(ANT):
        lv=[v[a] if pol[a]>0 else 1-v[a] for a in ants]
        o=all(lv) if u in (0,3) else (any(lv) if u==1 else sum(lv)>=2)
        v.append(1 if o else 0)
    return v[-1]
X=[[(m>>v)&1 for v in range(10)] for m in range(1024)]
def fd(pol,clean): return sum(1 for x in X if sev(pol,x)!=sev(clean,x))
def terr(pol,data): return sum(1 for x,y in data if sev(pol,x)!=y)
def flip(pol,a):
    q=list(pol); q[a]=-q[a]; return q
def pl(t,name):
    m=re.search(rf'^{name} (.*)$',t,re.M)
    return dict(re.findall(r'(\w+)=([-0-9.]+)',m.group(1))) if m else {}

res={e:{"bp":[],"local":[]} for e in E}; fdnet={"bp":[],"local":[]}; py_ok=0
for s in SEEDS:
    t=subprocess.run([BIN,"out/e.l"],env=dict(os.environ,SEED=str(s)),capture_output=True,text=True).stdout
    d=defines(Path("out/e.l").read_text()); clean=d["TH-CLEAN"]
    fn=pl(t,"FD-NET"); fdnet["bp"].append(int(fn["bp"])); fdnet["local"].append(int(fn["local"]))
    ok=True
    for i,e in enumerate(E):
        m=re.search(rf'^EXTRACT-{e} bp=(-?\d+) local=(-?\d+)',t,re.M)
        cb,cl=int(m.group(1)),int(m.group(2))
        res[e]["bp"].append(cb); res[e]["local"].append(cl)
        ok&= (fd(d[f"TH-BASIS-B{i}"],clean)==cb) and (fd(d[f"TH-BASIS-L{i}"],clean)==cl)
    py_ok+=ok

def st4(v):
    return st.mean(v), st.median(v), sum(1 for x in v if x==0)/len(v), sum(1 for x in v if x>=200)/len(v)
print(f"=== fd(basis,CLEAN) 1024입력 (시드 160-199, {N}시드) ===")
print(f"{'net':6} {'arm':4} {'mean':>7} {'median':>7} {'fd=0':>6} {'fd>=200':>8}")
for net in ("bp","local"):
    for e in E:
        mu,md,z,b=st4(res[e][net])
        print(f"{net:6} {e:4} {mu:7.1f} {md:7.0f} {z:6.2f} {b:8.2f}")
print(f"\nFD-NET(CLEAN): bp mean={st.mean(fdnet['bp']):.1f} median={st.median(fdnet['bp']):.0f} ; "
      f"local mean={st.mean(fdnet['local']):.1f}")
print(f"INDEP-PY: {py_ok}/{N} 시드에서 6팔 1024입력 재계산 일치")

wins=sum(1 for i in range(N) if res["E3"]["bp"][i]<res["E0"]["bp"][i])
ties=sum(1 for i in range(N) if res["E3"]["bp"][i]==res["E0"]["bp"][i])
w5=sum(1 for i in range(N) if res["E3"]["bp"][i]<res["E5"]["bp"][i])
d53=st.mean(res["E5"]["bp"])-st.mean(res["E3"]["bp"])
mu3,md3,z3,_=st4(res["E3"]["bp"])
print(f"\nE3 vs E0: 승 {wins} 무 {ties} 패 {N-wins-ties} ({wins}/{N})")
print(f"E5 - E3 (양수=E3 우세): {d53:+.1f}   E3가 E5보다 나은 시드 {w5}/{N}")
print(f"E3 fd==0 비율 {z3:.2f}, median {md3:.0f}, mean {mu3:.1f}")
print(f"C1-H1 (E5-E3 >= +20): {'SUPPORTED' if d53>=20 else 'REJECTED'} ({d53:+.1f})")
print(f"C1-H2 (E3<E0 28/40 이상): {'SUPPORTED' if wins>=28 else 'REJECTED'} ({wins}/40)")
print(f"C1-H3 (fd==0>=0.25 AND median<=60): {'SUPPORTED' if (z3>=0.25 and md3<=60) else 'REJECTED'} (fd0 {z3:.2f}, median {md3:.0f})")
