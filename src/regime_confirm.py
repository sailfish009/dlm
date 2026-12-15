#!/usr/bin/env python3
"""regime.py — 무개선 국면 탐색(C1-H2 기각의 원인 규명). 사용 시드 160-199 = 탐색 표본(사후)."""
import subprocess, os, re, sys
from pathlib import Path
os.chdir('/research/dlm_v0.0451')
E=["E0","E1","E2","E3","E4","E5"]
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
def pl(t,name):
    m=re.search(rf'^{name} (.*)$',t,re.M)
    return dict(re.findall(r'(\w+)=([-0-9.]+)',m.group(1))) if m else {}
def run(s):
    t=subprocess.run(["out/core","out/r.l"],env=dict(os.environ,SEED=str(s)),capture_output=True,text=True).stdout
    d=defines(Path("out/r.l").read_text()); clean=d["TH-CLEAN"]
    g0=pl(t,"G0-CONTAM"); fn=pl(t,"FD-NET")
    r={"seed":s,"nflip":int(g0["nflip"]),"err0":int(g0["train_err"]),
       "fdnet_bp":int(fn["bp"]),"fdnet_loc":int(fn["local"]),
       "fd_contam":fd(d["TH-CONTAM"],clean),
       "fd_E0":fd(d["TH-BASIS-B0"],clean),"fd_E3":fd(d["TH-BASIS-B3"],clean),
       "fd_E5":fd(d["TH-BASIS-B5"],clean)}
    r["improved"]=1 if r["fd_E3"]<r["fd_E0"] else 0
    return r
lo,hi=int(sys.argv[1]),int(sys.argv[2])
rows=[run(s) for s in range(lo,hi)]
print(f"{'seed':>5} {'nflip':>5} {'err0':>4} {'fdnet':>6} {'fdloc':>6} {'fdC':>5} {'E0':>4} {'E3':>4} {'E5':>4} imp")
for r in rows:
    print(f"{r['seed']:5} {r['nflip']:5} {r['err0']:4} {r['fdnet_bp']:6} {r['fdnet_loc']:6} {r['fd_contam']:5} {r['fd_E0']:4} {r['fd_E3']:4} {r['fd_E5']:4} {r['improved']:3}")
imp=[r for r in rows if r["improved"]]; tie=[r for r in rows if not r["improved"]]
print(f"\nimproved {len(imp)} / no-improve {len(tie)}")
import statistics as st
for k in ["nflip","err0","fdnet_bp","fdnet_loc","fd_contam"]:
    a=[r[k] for r in imp]; b=[r[k] for r in tie]
    print(f"{k:10} improved mean={st.mean(a):7.2f}  no-improve mean={st.mean(b):7.2f}  diff={st.mean(b)-st.mean(a):+7.2f}")

# ---- 사전등록 판정 (00-prereg-0451.sh 의 동결 임계값) ----
import statistics as _st
n=len(rows)
pred=[1 if r["fdnet_bp"]>=120 else 0 for r in rows]
tp=sum(1 for r,p in zip(rows,pred) if p==1 and r["improved"]==1)
fp=sum(1 for r,p in zip(rows,pred) if p==1 and r["improved"]==0)
fn=sum(1 for r,p in zip(rows,pred) if p==0 and r["improved"]==1)
tn=sum(1 for r,p in zip(rows,pred) if p==0 and r["improved"]==0)
acc=(tp+tn)/n
print(f"\n=== 확증 판정 (시드 {lo}-{hi-1}) ===")
print(f"P-C1 fdnet_bp>=120: acc={acc:.3f} TP={tp} FP={fp} FN={fn} TN={tn} -> {'SUPPORTED' if acc>=0.70 else 'REJECTED'}")
for k in ["err0","nflip"]:
    b=None
    for T in range(min(r[k] for r in rows), max(r[k] for r in rows)+1):
        pr=[1 if r[k]>=T else 0 for r in rows]
        a=sum(1 for r,p in zip(rows,pr) if p==r["improved"])/n
        if b is None or a>b[1]: b=(T,a)
    print(f"P-C2 {k}: best T={b[0]} acc={b[1]:.3f} -> {'SUPPORTED(insufficient)' if b[1]<=0.70 else 'REJECTED(sufficient)'}")
mi=_st.mean([r["fdnet_bp"] for r in rows if r["improved"]])
mn=_st.mean([r["fdnet_bp"] for r in rows if not r["improved"]])
print(f"P-C3 mean improved={mi:.2f} no-improve={mn:.2f} -> {'SUPPORTED' if mi>mn else 'REJECTED'}")
print(f"BASELINE majority={max(sum(r['improved'] for r in rows),n-sum(r['improved'] for r in rows))/n:.3f}")
