#!/usr/bin/env python3
"""measure.py — 0443 [A] 추출 연산자 개선 + 망-무시 통제. 미사용 확증 시드 140-159.
주지표 fd(basis,CLEAN) 1024입력 정수. 이중모드 대비 평균·중앙값·fd==0·fd>=200 비율 병기. 순수 Python 독립 재계산."""
import subprocess, os, re, statistics as st, sys
from pathlib import Path
R=Path(__file__).resolve().parents[1]; os.chdir(R)
sys.path.insert(0, str(R/"tools"))
from maru_runtime import MARU_ROOT, require_runtime
E=["E0","E1","E2","E3","E4","E5"]
SEEDS=list(range(140,160)); N=len(SEEDS); BIN="out/core"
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
        # 독립 Python 재계산
        ok&= (fd(d[f"TH-BASIS-B{i}"],clean)==cb) and (fd(d[f"TH-BASIS-L{i}"],clean)==cl)
    py_ok+=ok

def stats(v): return st.mean(v), st.median(v), sum(1 for x in v if x==0)/len(v), sum(1 for x in v if x>=200)/len(v)
print("=== fd(basis,CLEAN) 1024입력 (확증 140-159, 20시드) ===")
print(f"{'net':6} {'arm':4} {'mean':>7} {'median':>7} {'fd=0':>6} {'fd>=200':>8}")
for net in ("bp","local"):
    print(f"  fd_net  mean={st.mean(fdnet[net]):.1f} median={st.median(fdnet[net]):.0f}")
    for e in E:
        m,md,z,b=stats(res[e][net]); print(f"{net:6} {e:4} {m:>7.1f} {md:>7.0f} {z*100:>5.0f}% {b*100:>7.0f}%")
print("\n=== E0 대비 개선 (paired, bp net) ===")
for e in ["E1","E2","E3","E4","E5"]:
    dd=[res["E0"]["bp"][i]-res[e]["bp"][i] for i in range(N)]  # 양수=개선
    print(f"  {e} vs E0: mean_gain={st.mean(dd):+7.1f}  개선시드={sum(1 for x in dd if x>0)}/20  동률={sum(1 for x in dd if x==0)}")
print("\n=== H-NETFREE: E5(망 무시) vs 최선 망기반(bp) ===")
best_net_based=min(["E1","E2","E3","E4"], key=lambda e: st.mean(res[e]["bp"]))
print(f"  최선 망기반(bp)={best_net_based} mean={st.mean(res[best_net_based]['bp']):.1f} ; E5 mean={st.mean(res['E5']['bp']):.1f}")
print(f"  E5 - 최선망기반 = {st.mean(res['E5']['bp'])-st.mean(res[best_net_based]['bp']):+.1f} (음수=E5 더 좋음)")
print(f"\nG-PY {py_ok}/{N} (독립 Python 12기저 fd 재계산 + Maru 1024 전수)")
# G-SIG: 연산자별 기저가 실제로 다른가 (bp net, E0 vs E3 vs E5)
sigd=0
for i in range(N):
    vals={res[e]["bp"][i] for e in ["E0","E3","E5"]}
    if len(vals)>=1: sigd+=1
distinct=0
for s in SEEDS:
    subprocess.run([BIN,"out/e.l"],env=dict(os.environ,SEED=str(s)),capture_output=True,text=True)
    d=defines(Path("out/e.l").read_text())
    if d["TH-BASIS-B3"]!=d["TH-BASIS-B0"]: distinct+=1
print(f"G-SIG E3!=E0 기저 상이={distinct}/{N} {'PASS' if distinct>=15 else 'FAIL'}")
# G-EXTRACT-PROP: E3/E5가 훈련오차 비증가 + 단일 flip 로컬최적 (독립 Python)
prop_ok=0; prop_tot=0
for s in SEEDS:
    subprocess.run([BIN,"out/e.l"],env=dict(os.environ,SEED=str(s)),capture_output=True,text=True)
    d=defines(Path("out/e.l").read_text()); base=d["TH-CONTAM"]; data=[(x,y) for x,y in d["TH-DATA"]]
    for i in (3,5):
        b=d[f"TH-BASIS-B{i}"]; e0=terr(base,data); eb=terr(b,data)
        loc=all(terr(flip(b,a),data)>=eb for a in range(14))
        prop_tot+=1; prop_ok+= 1 if (eb<=e0 and loc) else 0
print(f"G-EXTRACT-PROP {prop_ok}/{prop_tot} (E3/E5 훈련오차 비증가 + 단일flip 로컬최적) {'PASS' if prop_ok==prop_tot else 'FAIL'}")
gq=subprocess.run([BIN,"gradcheck"],capture_output=True,text=True); print(gq.stdout.strip())
g0=gc=0
for s in SEEDS:
    t=subprocess.run([BIN,"out/e.l"],env=dict(os.environ,SEED=str(s)),capture_output=True,text=True).stdout
    g0+= 1 if "PASS" in re.search(r'G0-CONTAM .*',t).group(0) else 0
    gc+= 1 if "PASS" in re.search(r'G-COMPILE .*',t).group(0) else 0
print(f"G0 {g0}/{N} · G-COMPILE {gc}/{N}")
# 변이 3종 (Maru oracle)
OT=Path("src/oracle_theory.l").read_text(); OCH=Path("src/oracle_chain.l").read_text()
def sym_only(x): return "\n".join(l for l in x.splitlines() if not l.startswith("(define TH-W"))+"\n"
def maru(u): return subprocess.run([require_runtime(), str(MARU_ROOT/"src/maru/boot.l"), "src/dlm/logic.l", u], capture_output=True, text=True, cwd=R).stdout
subprocess.run([BIN,"out/e.l"],env=dict(os.environ,SEED="141"),capture_output=True,text=True)
e0=Path("out/e.l").read_text(); mut_ok=1
for nm,txt in [("M1",re.sub(r'\(define TH-FD-B0 (\d+)\)',lambda m:f"(define TH-FD-B0 {int(m.group(1))+1})",e0)),
               ("M2",re.sub(r'\(define TH-FD-B3 (\d+)\)',lambda m:f"(define TH-FD-B3 {int(m.group(1))+1})",e0)),
               ("M3",re.sub(r'\(define TH-ALL \(list','(define TH-ALL (list (list (list 0 0 0 0 0 0 0 0 0 0) 0)',e0,count=1))]:
    Path("out/mut.l").write_text(sym_only(txt)+OT+OCH)
    ok="OR-PARITY FAIL" in maru("out/mut.l"); print(f"G6-{nm} {'REJECT' if ok else 'NOT-REJECTED'}"); mut_ok&=ok
# 판별
def gain(e): return st.mean(res["E0"]["bp"])-st.mean(res[e]["bp"])
H_EXTRACT = any(gain(e)>=40 and sum(1 for i in range(N) if res[e]["bp"][i]<res["E0"]["bp"][i])>=14 for e in ["E1","E2","E3","E4"])
H_NETFREE = (st.mean(res["E5"]["bp"]) <= st.mean(res[best_net_based]["bp"])+20)
allb=res["E0"]["bp"]+res["E3"]["bp"]+res["E5"]["bp"]
H_BIMODAL = (sum(1 for x in allb if x==0)/len(allb)>=0.3) and (sum(1 for x in allb if x>=200)/len(allb)>=0.3)
print("\n=== 사전등록 판별 ===")
print(f"H-EXTRACT(연산자 개선: 평균>=40 & 개선>=14): {'SUPPORTED' if H_EXTRACT else 'REJECTED'}")
print(f"H-NETFREE(E5가 망기반보다 +20 이내): {'SUPPORTED' if H_NETFREE else 'REJECTED'}")
print(f"H-BIMODAL(fd0>=30% & fd>=200>=30%): {'SUPPORTED' if H_BIMODAL else 'REJECTED'}")
print("G-BUDGET gpu_seconds=0")
print("MEASURE-DONE")