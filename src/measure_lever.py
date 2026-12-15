#!/usr/bin/env python3
"""measure_lever.py — 0452 C2: bp 훈련 레버 4팔. 시드 240-279. 주지표 fd(기저,CLEAN) 1024입력."""
import subprocess, os, re, statistics as st
from pathlib import Path
R=Path('/research/dlm_v0.0452'); os.chdir(R)
E=["E0","E1","E2","E3","E4","E5"]
ANT=[[0,1,2],[3,4],[5,6,7],[8,9],[10,11,12,13]]
SEEDS=list(range(240,280)); N=len(SEEDS)
ARMS=[("L0",0.0,0.0),("L1",0.01,0.0),("L2",0.05,0.0),("L3",0.0,0.9)]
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
data={a[0]:{} for a in ARMS}
for name,wd,mom in ARMS:
    for s in SEEDS:
        env=dict(os.environ,SEED=str(s),WD=str(wd),MOM=str(mom))
        t=subprocess.run(["out/core","out/lv.l"],env=env,capture_output=True,text=True).stdout
        d=defines(Path("out/lv.l").read_text()); clean=d["TH-CLEAN"]
        fdnet=int(pl(t,"FD-NET")["bp"])
        rec={"fdnet":fdnet}
        for i,e in enumerate(E): rec[e]=fd(d[f"TH-BASIS-B{i}"],clean)
        data[name][s]=rec
print(f"=== C2 훈련 레버 (시드 240-279, {N}시드, 지표 fd(기저,CLEAN)) ===")
print(f"{'arm':4} {'wd':>5} {'mom':>4} {'fdnet':>7} {'E0':>6} {'E3':>6} {'E5':>6} {'E5-E3':>7} {'fd0_E3':>6}")
for name,wd,mom in ARMS:
    r=data[name]
    g=lambda k: st.mean([r[s][k] for s in SEEDS])
    z=sum(1 for s in SEEDS if r[s]["E3"]==0)/N
    print(f"{name:4} {wd:5.2f} {mom:4.1f} {g('fdnet'):7.1f} {g('E0'):6.1f} {g('E3'):6.1f} {g('E5'):6.1f} {g('E5')-g('E3'):+7.1f} {z:6.2f}")
# 동일성 검증: 독립 Python 재계산이 EXTRACT 와 일치하는지 (한 팔·한 시드 표본)
s0=SEEDS[0]
t=subprocess.run(["out/core","out/lv.l"],env=dict(os.environ,SEED=str(s0),WD="0",MOM="0"),capture_output=True,text=True).stdout
m=re.search(r'^EXTRACT-E3 bp=(-?\d+)',t,re.M)
print(f"PY-PARITY seed={s0} E3: emit={m.group(1)} python={data['L0'][s0]['E3']} {'OK' if int(m.group(1))==data['L0'][s0]['E3'] else 'MISMATCH'}")
base=data["L0"]
h1=[(n,st.mean([data[n][s]['fdnet'] for s in SEEDS])) for n,_,_ in ARMS[1:]]
b0=st.mean([base[s]['fdnet'] for s in SEEDS])
best=min(h1,key=lambda x:x[1])
print(f"\nC2-H1 fdnet: L0={b0:.1f}; 최소 팔 {best[0]}={best[1]:.1f} ({100*(1-best[1]/b0):.1f}% 감소) -> {'SUPPORTED' if best[1]<=0.85*b0 else 'REJECTED'}")
e3_0=st.mean([base[s]['E3'] for s in SEEDS])
ok=all(st.mean([data[n][s]['E3'] for s in SEEDS])<=e3_0+10 for n,_,_ in ARMS[1:])
print(f"C2-H2 E3 비악화 (<= {e3_0+10:.1f}): {'SUPPORTED' if ok else 'REJECTED'} ; " +
      ", ".join(f"{n}={st.mean([data[n][s]['E3'] for s in SEEDS]):.1f}" for n,_,_ in ARMS))
T=[s for s in SEEDS if base[s]["E3"]==base[s]["E0"]]
moved=[s for s in T if any(data[n][s]["E3"]<data[n][s]["E0"] for n,_,_ in ARMS[1:])]
frac=len(moved)/len(T) if T else 0
print(f"C2-H3 무개선 국면 |T|={len(T)}, 레버로 개선된 시드 {len(moved)} ({frac:.2f}) -> {'SUPPORTED' if frac<0.30 else 'REJECTED'}")
lo=[s for s in SEEDS if base[s]["fdnet"]<120]; hi=[s for s in SEEDS if base[s]["fdnet"]>=120]
print(f"C2-H4 국면별 E5-E3 (L0): fdnet<120 n={len(lo)} gap={st.mean([base[s]['E5']-base[s]['E3'] for s in lo]) if lo else 0:+.1f} ; "
      f">=120 n={len(hi)} gap={st.mean([base[s]['E5']-base[s]['E3'] for s in hi]) if hi else 0:+.1f}")
