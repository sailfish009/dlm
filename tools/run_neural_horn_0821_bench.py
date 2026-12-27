#!/usr/bin/env python3
"""G-DLM-NEURAL-HORN-0821: generalized ground-Horn Q16 profile + fallback."""
import hashlib, json, math, random, re, subprocess, sys, time
from collections import deque
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); BASE=Path('/research/dlm_v0.0820')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,'/research/neurosym_v0.0096/tools')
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
    script=OUT/'tmp_nh2_run_0821.l'; script.write_text('(nh-run-all)\n')
    def run_nh(outname):
        maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        prof=[str(ROOT/l.strip()) for l in (ROOT/'channel_neural.lst').read_text().splitlines() if l.strip()]
        cmd=[str(MARU/'runtime/maru-socket')]+maru+prof+[str(ROOT/'data/neural_horn_theories_0821.l'),str(script)]
        p=subprocess.run(cmd,capture_output=True,text=True,timeout=240,cwd=str(ROOT),errors='replace')
        out=(p.stdout or '')+(p.stderr or ''); (OUT/outname).write_text(out); return p.returncode,out
    rc1,out1=run_nh('nh2_run1.txt'); rc2,out2=run_nh('nh2_run2.txt')
    rows={}; edges={}
    for m in re.finditer(r'@@NH2-ROW \(nh2 (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)\)@@',out1):
        key=(int(m.group(1)),int(m.group(2)))
        rows[key]={'plan_len':int(m.group(3)),'oracle':int(m.group(4)),'ok':int(m.group(5)),
                   'size':int(m.group(6)),'base_ok':int(m.group(7)),'base_size':int(m.group(8)),'fallback':int(m.group(9))}
    for m in re.finditer(r'@@NH2-EDGE \(edge (\d+) (\d+) (\d+) (\d+)\)@@',out1):
        edges[(int(m.group(1)),int(m.group(2)),int(m.group(3)))]=int(m.group(4))
    obs['n_rows']=len(rows); obs['n_edges']=len(edges)
    # generate theories same as data generator
    DESC=(1,1,0)
    theories={}
    for tid,seed in [(9800,9800),(9802,9802)]:
        rng=random.Random(seed); rules=[hc.gen_rule(rng,6) for _ in range(6)]
        theories[tid]=(6,rules)
    # independent Python Q16 graph reference for supported theories
    W=json.loads(Path('/research/neurosym_v0.0097/data/gated_seed9601.json').read_text())
    W1=[[q16(v) for v in r] for r in W['W1']]; b1=[q16(v) for v in W['b1']]
    W2=[[q16(v) for v in r] for r in W['W2']]; b2=[q16(v) for v in W['b2']]
    lut=make_lut()
    py_edges={}
    for tid,(N,rules) in theories.items():
        for st in range(1<<N):
            for ri,rule in enumerate(rules):
                ns=0
                for j in range(N):
                    x=[int(v) for v in hc.feat(st,rule,DESC,j,'gated')]
                    z=forward_q16(x,W1,b1,W2,b2,lut)
                    if max(range(2),key=lambda k:z[k])==1: ns|=1<<j
                py_edges[(tid,st,ri)]=ns
    checks['maru_rc_rows']=(rc1==0 and len(rows)==19)
    checks['edges_rows']=(len(edges)==768)
    checks['q16_graph_parity']=(edges==py_edges)
    supported=[k for k in rows if k[0] in (9800,9802)]
    fallback=[k for k in rows if k[0]==9900]
    checks['supported_count']=(len(supported)==18 and len(fallback)==1)
    checks['neural_verified']=all(rows[k]['ok']==1 for k in supported)
    checks['neural_plan_oracle']=all(rows[k]['plan_len']==rows[k]['oracle'] for k in supported)
    checks['baseline_verified']=all(rows[k]['base_ok']==1 for k in rows)
    checks['fallback_safe']=(len(fallback)==1 and rows[fallback[0]]['fallback']==1 and rows[fallback[0]]['ok']==0 and rows[fallback[0]]['base_ok']==1 and rows[fallback[0]]['plan_len']==0)
    tot_n=sum(rows[k]['size'] for k in supported); tot_b=sum(rows[k]['base_size'] for k in supported)
    obs['neural_size_total']=tot_n; obs['baseline_size_total']=tot_b
    obs['rows']={str(k[0])+':'+str(k[1]):v for k,v in rows.items()}
    checks['neural_not_worse_size']=(tot_n<=tot_b)
    checks['deterministic']=(rc2==0 and out1==out2)
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    core_text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_shape_unchanged']=(len(core)==10 and core_text.count('\n')+1<=2500 and (ROOT/'channel.lst').read_bytes()==(BASE/'channel.lst').read_bytes() and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    checks['grammar_unchanged']=(len([l for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()])==14 and (ROOT/'channel_grammar.lst').read_bytes()==(BASE/'channel_grammar.lst').read_bytes())
    prof=[l.strip() for l in (ROOT/'channel_neural.lst').read_text().splitlines() if l.strip()]
    checks['neural_profile_shape']=(len(prof)==11 and prof[-1]=='src/dlm/neural_horn.l' and prof[:-1]==core)
    profile_path=ROOT/'src/dlm/neural_horn.l'; data_path=ROOT/'data/neural_horn_theories_0821.l'
    schema={'architecture':'DLM optional neural_horn.l generalized: Q16 gated Horn MLP with standard Horn descriptor (1,1,0), variable N, arbitrary ground rules arity1-2; dynamic graph+BFS+DLM PROOF+pf-check; fail-closed fallback for arity>2',
            'theories':{str(k):{'N':v[0],'rules':v[1]} for k,v in theories.items()},'fallback_theory':9900}
    manifest={'version':'dlm_v0.0821','gate':'G-DLM-NEURAL-HORN-0821',
      'profile_source_sha256':sha(profile_path),'data_sha256':sha(data_path),
      'bench_sha256':sha(ROOT/'tools/run_neural_horn_0821_bench.py'),
      'base_profile_source_sha256':sha(BASE/'src/dlm/neural_horn.l'),
      'base_core_channel_sha256':sha(ROOT/'channel.lst'),
      'base_grammar_channel_sha256':sha(ROOT/'channel_grammar.lst'),
      'feature_schema':schema,'feature_schema_sha256':sha_obj(schema)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neural_horn_0821_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['profile_source_sha256']==sha(profile_path),manifest['data_sha256']==sha(data_path),
      manifest['bench_sha256']==sha(ROOT/'tools/run_neural_horn_0821_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0821','gate':'G-DLM-NEURAL-HORN-0821','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neural_horn_0821_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM821 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM821 neural_size',tot_n,'baseline_size',tot_b,'elapsed',obs['elapsed_s'],'rows',len(rows),'edges',len(edges))
    print('G-DLM-NEURAL-HORN-0821','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
