#!/usr/bin/env python3
"""G-DLM-SOAR-LONGCHUNK-0802: long chunk transfer + impasse/substate."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def parse_atom(s):
    m=re.match(r'^([a-zA-Z_]+)\((.*)\)$',s.strip())
    return (s.strip(),) if not m else tuple([m.group(1)]+[x.strip() for x in m.group(2).split(',')])
def parse_chunks():
    rows=ROOT/'data/learned_chunks.tsv'
    out=[]; lines=rows.read_text().splitlines()
    for ln in lines[1:]:
        if not ln.strip(): continue
        f=ln.split('\t')
        if len(f)>=4: out.append(f)
    return out
def structural_ok(f):
    # body must be a simple directed chain from X to Y with distinct atoms
    body=[parse_atom(x) for x in f[2].split(';')]
    if not all(len(a)==3 and a[0]=='edge' for a in body): return False
    edges=[(a[1],a[2]) for a in body]
    # reachability X->Y with distinct edges; length equals body len (simple)
    seen=set(); cur='X'; n=0
    for u,v in edges:
        pass
    # independent DFS reachability plus distinct edge condition
    def reach(cur,target,seen):
        if cur==target: return True
        for u,v in edges:
            if u==cur and (u,v) not in seen:
                if reach(v,target,seen|{(u,v)}): return True
        return False
    return len(set(edges))==len(edges) and reach('X','Y',set())
def run_session(lines,timeout=60):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
      input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def cmds(out):
    return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def main():
    checks={}; obs={}
    chunks=parse_chunks(); okay=sum(1 for c in chunks if structural_ok(c))
    id_by_len={len(c[2].split(';')):c[0] for c in chunks}
    unsound=OUT/'unsound_long.tsv'
    unsound.write_text('id\thead\tbody\tstatus\nbad\tpath(X,Z)\tedge(X,Y)\tverified\n')
    edges_cmds=[f':chunkedge {i} {i+1}' for i in range(8)]
    lines=[':chunkload data/learned_chunks.tsv',':chunkverify',':chunkstatus',
      ':chunkload out/unsound_long.tsv',':chunkverify',
      ':chunkload data/learned_chunks.tsv',':chunkdomain 9',':chunkreset',
      *edges_cmds,':chunkstatus',
      ':chunksolve 0 5 2 base',':chunksolve 0 5 2 chunks',':chunksolve 0 6 2 chunks',
      ':chunksolve 0 7 2 chunks',':chunksolve 0 8 2 chunks',
      ':chunksolve 0 5 2 auto',':chunksolve 0 8 2 auto',':chunksolve 0 1 1 auto',
      ':chunkimpasse acceptable reject',':chunkimpasse acceptable acceptable']
    rc,out,el=run_session(lines); c=cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['source_chunks_5_lengths']=(len(chunks)==5 and okay==5 and
       sorted(len(x[2].split(';')) for x in chunks)==[2,3,5,6,7])
    checks['load_verify']=(by.get('chunkload',[])[:1]==['5|5'] and by.get('chunkverify',[])[:1]==['5|5|0'])
    checks['unsound_rejected']=(by.get('chunkload',[])[1:2]==['1|0'] and by.get('chunkverify',[])[1:2]==['0|0|0'])
    checks['domain_edges']=(by.get('chunkdomain',[])[:1]==['9|0,1,2,3,4,5,6,7,8']
       and by.get('chunkedge',[])[-8:]==[f'{i}|{i+1}|{i+1}' for i in range(8)]
       and by.get('chunkstatus',[])[-1].startswith('5|8|'))
    ss=by.get('chunksolve',[])
    checks['base_no_change']=ss[0].startswith('impasse|no_change|path(0,5)|base|verified=1')
    checks['chunks_05']=(ss[1].startswith('ok|path(0,5)|chunks|verified=1|')
       and id_by_len[5] in ss[1] and 'proof=' in ss[1])
    checks['chunks_06_07_08']=(ss[2].startswith('ok|path(0,6)|chunks|verified=1|')
       and ss[3].startswith('ok|path(0,7)|chunks|verified=1|') and ss[4].startswith('ok|path(0,8)|chunks|verified=1|')
       and id_by_len[5] in ss[2] and id_by_len[6] in ss[3] and id_by_len[7] in ss[4])
    checks['auto_impasse_substate']=(ss[5].startswith('ok|path(0,5)|auto|verified=1|')
       and 'phase=substate' in ss[5] and 'impasse=no_change' in ss[5] and 'substate=resolved' in ss[5]
       and id_by_len[5] in ss[5] and 'proof=' in ss[5])
    checks['auto_long_08']=(ss[6].startswith('ok|path(0,8)|auto|verified=1|')
       and 'phase=substate' in ss[6] and 'impasse=no_change' in ss[6]
       and id_by_len[7] in ss[6])
    checks['auto_base_phase']=(ss[7].startswith('ok|path(0,1)|auto|verified=1|')
       and 'phase=base' in ss[7] and 'impasse=none' in ss[7])
    imp=by.get('chunkimpasse',[])
    checks['impasse_taxonomy']=imp[0].startswith('conflict|') and imp[1].startswith('tie|')
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ns=Path('/research/neurosym_v0.0072/out/final_verify_0072.txt')
    checks['neurosym_source_gate']=ns.exists() and 'G-NS-SOAR-LONGCHUNK-0072 PASS' in ns.read_text()
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0802','runtime':'maru_v0.0029','timing':el,'source_chunks':chunks,
      'checks':checks,'observed':obs,'pass':ok}
    (OUT/'soar_longchunk_0802_audit.json').write_text(json.dumps(audit,indent=2))
    print('VSLC checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('FAILS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-SOAR-LONGCHUNK-0802','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
