#!/usr/bin/env python3
"""G-DLM-NEURAL-HORN-0820: optional Q16 neural Horn proposer profile inside DLM."""
import hashlib, json, math, random, re, subprocess, sys, time
from collections import deque
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034')
BASE=Path('/research/dlm_v0.0819'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(ROOT/'../neurosym_v0.0097/tools'))
import run_horn_cond_bench as hc

Q=65536
def q16(v): return int(round(v*Q))
def bq_mul(a,b):
    x=a*b
    return (x+32768)//Q if x>=0 else -((-x+32768)//Q)
def make_lut(): return [q16(math.tanh(-4.0+i/128.0)) for i in range(1025)]
def forward_q16(x,W1,b1,W2,b2,lut):
    xq=[v*Q for v in x]; raw=[]
    for i in range(len(W1)):
        s=0
        for j in range(len(xq)): s+=bq_mul(W1[i][j],xq[j])
        raw.append(s+b1[i])
    h=[]
    for a in raw:
        v=max(-4*Q,min(4*Q,a)); idx=((v+4*Q)*128)//Q
        h.append(lut[idx])
    z=[]
    for o in range(len(W2)):
        s=b2[o]
        for i in range(len(h)): s+=bq_mul(W2[o][i],h[i])
        z.append(s)
    return z
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()

def main():
    t0=time.time(); checks={}; obs={}
    # run DLM profile (Maru channel + optional profile files + tasks + driver)
    script=OUT/'tmp_nh_run_0820.l'; script.write_text('(nh-run)\n(nh-dump-graph)\n')
    def run_nh(outname):
        maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        prof=[str(ROOT/l.strip()) for l in (ROOT/'channel_neural.lst').read_text().splitlines() if l.strip()]
        cmd=[str(MARU/'runtime/maru-socket')]+maru+prof+[str(ROOT/'data/neural_horn_tasks_0820.l'),str(script)]
        p=subprocess.run(cmd,capture_output=True,text=True,timeout=180,cwd=str(ROOT),errors='replace')
        out=(p.stdout or '')+(p.stderr or ''); (OUT/outname).write_text(out); return p.returncode,out
    rc1,out1=run_nh('nh_run1.txt'); rc2,out2=run_nh('nh_run2.txt')
    rows={}; edges={}
    for m in re.finditer(r'@@NH-ROW \(nh (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)\)@@',out1):
        pid=int(m.group(1)); rows[pid]={'plan_len':int(m.group(2)),'oracle':int(m.group(3)),'ok':int(m.group(4)),
                                        'size':int(m.group(5)),'base_ok':int(m.group(6)),'base_size':int(m.group(7))}
    for m in re.finditer(r'@@NH-EDGE \(edge (\d+) (\d+) (\d+)\)@@',out1):
        edges[(int(m.group(1)),int(m.group(2)))]=int(m.group(3))
    obs['n_rows']=len(rows); obs['n_edges']=len(edges)
    # load weights and tasks/rules
    W=json.loads(Path('/research/neurosym_v0.0097/data/gated_seed9601.json').read_text())
    W1=[[q16(v) for v in r] for r in W['W1']]; b1=[q16(v) for v in W['b1']]
    W2=[[q16(v) for v in r] for r in W['W2']]; b2=[q16(v) for v in W['b2']]
    lut=make_lut()
    rng=random.Random(9700); raw_rules=[hc.gen_rule(rng,6) for _ in range(6)]
    DESC=(1,0,1)
    def pred_q(st,ri):
        rule=raw_rules[ri]
        ns=0
        for j in range(6):
            x=[int(v) for v in hc.feat(st,rule,DESC,j,'gated')]
            z=forward_q16(x,W1,b1,W2,b2,lut)
            if max(range(2),key=lambda k:z[k])==1: ns|=1<<j
        return ns
    py_edges={}
    for st in range(64):
        for ri in range(6): py_edges[(st,ri)]=pred_q(st,ri)
    checks['maru_rc_rows']=(rc1==0 and len(rows)==12)
    checks['edges_rows']=(len(edges)==384)
    checks['q16_graph_parity']=(edges==py_edges)
    checks['neural_verified']=all(rows[p]['ok']==1 for p in range(12)) and len(rows)==12
    checks['plan_len_oracle']=all(rows[p]['plan_len']==rows[p]['oracle'] for p in range(12)) and len(rows)==12
    checks['baseline_verified']=all(rows[p]['base_ok']==1 for p in range(12)) and len(rows)==12
    tot_neural=sum(rows[p]['size'] for p in rows); tot_base=sum(rows[p]['base_size'] for p in rows)
    obs['proof_size_neural_total']=tot_neural; obs['proof_size_baseline_total']=tot_base
    obs['rows']=rows
    checks['neural_not_worse_size']=(tot_neural<=tot_base)
    checks['neural_strict_better_some']=any(rows[p]['size']<rows[p]['base_size'] for p in rows)
    checks['deterministic']=(rc2==0 and out1==out2)
    # static core/profile shape
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    core_text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_budget']=(len(core)==10 and core_text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof_old=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['grammar_profile_unchanged']=(len(prof_old)==14 and (ROOT/'channel_grammar.lst').read_bytes()==(BASE/'channel_grammar.lst').read_bytes())
    neural_prof=[l.strip() for l in (ROOT/'channel_neural.lst').read_text().splitlines() if l.strip()]
    checks['neural_profile_shape']=(len(neural_prof)==11 and neural_prof[-1]=='src/dlm/neural_horn.l' and neural_prof[:-1]==core)
    # manifest
    profile_path=ROOT/'src/dlm/neural_horn.l'; data_path=ROOT/'data/neural_horn_tasks_0820.l'
    schema={'architecture':'DLM optional profile neural_horn.l: embedded Q16 gated Horn MLP (16->24->2), 64x6 model transition graph, BFS plan, DLM FACT/RULE/PROOF tree, DLM pf-check; baseline core pf-prove-one',
            'rules_seed':9700,'desc':list(DESC),'tasks':12,'profile_channel_list':neural_prof}
    manifest={'version':'dlm_v0.0820','gate':'G-DLM-NEURAL-HORN-0820',
      'profile_source_sha256':sha(profile_path),
      'data_sha256':sha(data_path),
      'bench_sha256':sha(ROOT/'tools/run_neural_horn_0820_bench.py'),
      'base_core_channel_sha256':sha(ROOT/'channel.lst'),
      'base_grammar_channel_sha256':sha(ROOT/'channel_grammar.lst'),
      'feature_schema':schema,'feature_schema_sha256':sha_obj(schema)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neural_horn_0820_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['profile_source_sha256']==sha(profile_path),manifest['data_sha256']==sha(data_path),
      manifest['bench_sha256']==sha(ROOT/'tools/run_neural_horn_0820_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0820','gate':'G-DLM-NEURAL-HORN-0820','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neural_horn_0820_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM820 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM820 neural_size',tot_neural,'baseline_size',tot_base,'elapsed',obs['elapsed_s'])
    print('G-DLM-NEURAL-HORN-0820','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
