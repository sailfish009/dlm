#!/usr/bin/env python3
"""G-DLM-REWRITE-CERT-LIFECYCLE: certificate invalidation/revalidation."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; CACHE=ROOT/'data/web_axioms_cache'; STORE=OUT/'verified_axioms_v3.tsv'; MARU28=Path('/research/maru_v0.0028')
def sha(b): return hashlib.sha256(b).hexdigest()
def run_repl(lines):
    env=dict(os.environ); env['MARU_ROOT']=str(MARU28)
    cmd=[require_runtime()]+channel_files(root=ROOT,maru_root=MARU28)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env=env)
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_payload(out,tag):
    res=[]
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' (.*)\)@@',out):
        parts=m.split('|')
        if parts and parts[0]!=tag: parts=[tag]+parts
        res.append(parts)
    return res
def parse_cert_rec(rec):
    # id:kind:status:proofs:deps=a,b
    f=rec.split(':')
    if len(f)<5: return None
    deps=f[4][len('deps='):] if f[4].startswith('deps=') else ''
    return {'id':f[0],'kind':f[1],'status':f[2],'proofs':int(f[3]),
            'deps':set(x for x in deps.split(',') if x)}
def parse_certlist(out,tag):
    res=[]
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' (.*)\)@@',out):
        if m.startswith(tag+'|'): m=m[len(tag)+1:]
        parts=m.split('|',1)
        n=int(parts[0]); recs=[]
        if n>0 and len(parts)>1 and parts[1]:
            for r in parts[1].split('~'):
                c=parse_cert_rec(r)
                if c: recs.append(c)
        res.append(recs)
    return res
def main():
    checks={}
    checks['maru28_selfhost']=(MARU28/'out/final_verify_0028.txt').exists() and 'G-MARU-VEIR-IR-CORE PASS' in (MARU28/'out/final_verify_0028.txt').read_text()
    meta=json.loads((CACHE/'sources.json').read_text())
    checks['source_hashes']=all(sha((ROOT/v['path']).read_bytes())==v['sha256'] for v in meta.values())
    def extract(name):
        d=json.loads((CACHE/f'{name}.json').read_text())['query']['pages']
        return re.sub(r'\s+',' ',list(d.values())[0].get('extract',''))
    texts={k:extract(k) for k in ['add_page','mul_page','assoc_page','distrib_page','comm_page']}
    prov_rows=[l.split('\t') for l in (ROOT/'data/axiom_provenance.tsv').read_text().splitlines()[1:] if l.strip()]
    prov_ok=len(prov_rows)==9
    for r in prov_rows:
        claim,src,url,h,quote=r
        if quote.lower() not in ' '.join(texts.values()).lower(): prov_ok=False
        if h not in {meta[k]['sha256'] for k in meta}: prov_ok=False
    checks['provenance9']=prov_ok and {r[0] for r in prov_rows}=={'ax_add_comm','ax_mul_comm','ax_add_assoc','ax_mul_assoc','ax_mul_distrib_left','ax_mul_distrib_right'}
    checks['store_v3']=STORE.exists() and len(STORE.read_text().splitlines())-1==557
    certfile=OUT/'rewrite_certs.tsv'
    linesA=[f':waxload {STORE}',f':rwprov {ROOT/"data/axiom_provenance.tsv"}',':rwbuildcorrob',
      ':rvcert cert_compose multi',':rvcert cert_single single',':rvcerts',
      f':rvsave {certfile}',
      ':pintretract fact_source_add_page',':rvrevalidate',
      ':pintretract fact_source_comm_page',':rvrevalidate']
    rcA,outA,elA=run_repl(linesA)
    checks['main_rc0']=rcA==0
    builds=parse_payload(outA,'rwbuildcorrob'); certs_out=parse_payload(outA,'rvcert')
    clists=parse_certlist(outA,'rvcerts'); rv=parse_certlist(outA,'rvrevalidate')
    saves=parse_payload(outA,'rvsave')
    checks['build']=builds==[['rwbuildcorrob','3','5','8']]
    # initial cert records parsed from rvcerts
    def certmap(recs): return {c['id']:c for c in recs}
    c0=certmap(clists[0]) if clists else {}
    def cm_ok(c,kind,status,proofs,deps):
        return c is not None and c['kind']==kind and c['status']==status and c['proofs']==proofs and c['deps']==deps
    all_src={'fact_source_add_page','fact_source_assoc_page','fact_source_comm_page'}
    checks['initial_certs']=len(clists)==1 and cm_ok(c0.get('cert_compose'),'multi','valid',4,all_src) and cm_ok(c0.get('cert_single'),'single','valid',1,{'fact_source_add_page'})
    checks['save_two']=saves==[['rvsave',str(certfile),'2']] and certfile.exists()
    # after retractions: rv list count 2 entries
    rv1=certmap(rv[0]) if len(rv)>0 else {}
    rv2=certmap(rv[1]) if len(rv)>1 else {}
    checks['after_add_retract']=cm_ok(rv1.get('cert_compose'),'multi','revalidated',1,{'fact_source_comm_page','fact_source_assoc_page'}) and cm_ok(rv1.get('cert_single'),'single','invalid',0,{'fact_source_add_page'})
    checks['after_comm_retract']=cm_ok(rv2.get('cert_compose'),'multi','invalid',0,set()) and cm_ok(rv2.get('cert_single'),'single','invalid',0,{'fact_source_add_page'})
    # fresh persistence session with full store
    linesB=[f':waxload {STORE}',f':rwprov {ROOT/"data/axiom_provenance.tsv"}',':rwbuildcorrob',
            f':rvload {certfile}',':rvrevalidate',':rvcerts']
    rcB,outB,elB=run_repl(linesB)
    checks['persist_rc0']=rcB==0
    rvB=parse_certlist(outB,'rvrevalidate'); listB=parse_certlist(outB,'rvcerts')
    cvB=certmap(rvB[0]) if rvB else {}
    checks['persist_revalidated']=cm_ok(cvB.get('cert_compose'),'multi','valid',4,all_src) and cm_ok(cvB.get('cert_single'),'single','valid',1,{'fact_source_add_page'})
    lvB=certmap(listB[0]) if listB else {}
    checks['persist_list']=cm_ok(lvB.get('cert_compose'),'multi','valid',4,all_src) and cm_ok(lvB.get('cert_single'),'single','valid',1,{'fact_source_add_page'})
    checks['persist_no_newcert']=all(not x.startswith(':rvcert ') for x in linesB)
    checks['no_meow_learning']=all(':meow' not in x and ':waxaccumulate' not in x for x in linesA+linesB)
    ok=all(v is True for k,v in checks.items())
    def jrecs(xss):
        return [[{**c,'deps':sorted(c['deps'])} for c in xs] for xs in xss]
    res={'version':'dlm_v0.0680','timing':{'main':elA,'persist':elB},
         'observed':{'certlist_initial':jrecs(clists),'revalidate':jrecs(rv),'persist_revalidate':jrecs(rvB)},
         'checks':checks,'pass':ok}
    (OUT/'rewrite_cert_audit.json').write_text(json.dumps(res,indent=2))
    print('VCERT checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-REWRITE-CERT-LIFECYCLE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
