#!/usr/bin/env python3
"""G-DLM-SOAR-CHUNK-0801: Soar impasse + neurosym-learned chunk reflection."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run_session(lines,timeout=60):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
        input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out):
    return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def parse_tsv(path):
    lines=path.read_text().splitlines(); rows=[]
    for ln in lines[1:]:
        if not ln.strip(): continue
        f=ln.split('\t')
        if len(f)>=4: rows.append(f)
    return rows
def body_reaches(atoms):
    # independent oracle: sound iff directed variable graph has X->Y path;
    # useful-minimal iff body is a distinct pure shortest chain length>=2.
    from collections import deque
    adj={}
    for a in atoms: adj.setdefault(a[0],[]).append(a[1])
    q=deque([('X',0)]); seen={'X'}; sp=-1
    while q:
        n,d=q.popleft()
        for m in adj.get(n,[]):
            if m=='Y': sp=d+1; q.clear(); break
            if m not in seen: seen.add(m); q.append((m,d+1))
    minimal=(sp>=2 and len(atoms)==sp and len(set(atoms))==len(atoms))
    return sp,minimal
def parse_atom_str(s):
    # path(X,Y) -> (('X'),('Y')); edge(X,Z) -> ('X','Z')
    m=re.match(r'^([a-zA-Z_]+)\((.*)\)$',s.strip())
    if not m: return (s.strip(),)
    return tuple(x.strip() for x in m.group(2).split(','))
def oracle_chunks(rows):
    ok=0; minimal=0
    for f in rows:
        rid,head,body,status=f[0],parse_atom_str(f[1]),[parse_atom_str(x) for x in f[2].split(';')],f[3]
        sp,mn=body_reaches(body)
        sound=sp>=1
        if sound: ok+=1
        if mn: minimal+=1
    return len(rows),ok,minimal
def main():
    checks={}; obs={}
    chunks_file=ROOT/'data/learned_chunks.tsv'
    rows=parse_tsv(chunks_file); total,sound_chunks,minimal_chunks=oracle_chunks(rows)
    ids=[r[0] for r in rows]
    unsound=OUT/'unsound_chunk.tsv'
    unsound.write_text('id\thead\tbody\tstatus\nbad\tpath(X,Z)\tedge(X,Y)\tverified\n')
    lines=[':chunkload data/learned_chunks.tsv',':chunkverify',':chunkstatus',
      ':chunkload out/unsound_chunk.tsv',':chunkverify',':chunkstatus',
      ':chunkload data/learned_chunks.tsv',
      ':chunkedge 0 1',':chunkedge 1 2',':chunkedge 2 3',':chunkedge 3 4',
      ':chunkstatus',
      ':chunksolve 0 3 2 base',':chunksolve 0 3 2 chunks',
      ':chunksolve 0 4 2 chunks',':chunksolve 0 3 1 chunks',':chunksolve 0 2 1 chunks',
      ':chunksolve 0 1 1 base',':chunksolve 0 1 1 chunks',
      ':chunkimpasse acceptable reject',':chunkimpasse acceptable acceptable',
      ':chunkimpasse',':chunkimpasse constraint_failure',':chunkimpasse acceptable',':chunkimpasse acceptable best']
    rc,out,el=run_session(lines); c=parse_cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['chunk_source_oracle']=total==2 and sound_chunks==total and minimal_chunks==total
    checks['load_verified']=(by.get('chunkload',[])[:1]==[f'{total}|{total}']
        and by.get('chunkverify',[])[:1]==[f'{total}|{total}|0'])
    checks['unsound_rejected']=(by.get('chunkload',[])[1:2]==['1|0']
        and by.get('chunkverify',[])[1:2]==['0|0|0'])
    checks['reload_and_edges']=(by.get('chunkload',[])[2:3]==[f'{total}|{total}']
        and by.get('chunkedge',[])[-4:]==['0|1|1','1|2|2','2|3|3','3|4|4']
        and by.get('chunkstatus',[])[-1].startswith(f'{total}|4|'))
    ss=by.get('chunksolve',[])
    checks['base_no_change']=ss[0].startswith('impasse|no_change|path(0,3)|base|verified=1')
    checks['chunks_solve_03']=(ss[1].startswith('ok|path(0,3)|chunks|verified=1|')
        and any(f'rules={x}' in ss[1] or f',{x}' in ss[1] or f'{x},' in ss[1] for x in ids)
        and 'proof=' in ss[1])
    checks['chunks_solve_04']=(ss[2].startswith('ok|path(0,4)|chunks|verified=1|')
        and any(x in ss[2] for x in ids))
    checks['chunks_depth1']=(ss[3].startswith('ok|path(0,3)|chunks|verified=1|')
        and ss[4].startswith('ok|path(0,2)|chunks|verified=1|'))
    checks['base_vs_chunks_edge']=(ss[5].startswith('ok|path(0,1)|base|verified=1|')
        and ss[6].startswith('ok|path(0,1)|chunks|verified=1|'))
    imp=by.get('chunkimpasse',[])
    checks['impasse_taxonomy']=(imp[0].startswith('conflict|')
        and imp[1].startswith('tie|') and imp[2].startswith('no_change|')
        and imp[3].startswith('constraint_failure|') and imp[4].startswith('select|')
        and imp[5].startswith('select|'))
    # reference regression on v0.0800 core gate
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
                      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['v0800_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    # neurosym source gate artifact check
    ns=Path('/research/neurosym_v0.0071/out/final_verify_0071.txt')
    checks['neurosym_source_gate']=ns.exists() and 'G-NS-SOAR-CHUNK-0071 PASS' in ns.read_text()
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0801','runtime':'maru_v0.0029','timing':el,'source_chunks':rows,
           'checks':checks,'observed':obs,'pass':ok}
    (OUT/'soar_chunk_0801_audit.json').write_text(json.dumps(audit,indent=2))
    print('VSC checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('FAILS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-SOAR-CHUNK-0801','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
