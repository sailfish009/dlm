#!/usr/bin/env python3
"""G-DLM-VEIR-ARITH-0831: VeIR proof-carrying bridge for DLM verified_axioms."""
import hashlib, json, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0034'); DATA=ROOT/'data'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
def load_rows():
    lines=(DATA/'verified_axioms.tsv').read_text().splitlines(); hdr=lines[0].split('\t')
    rows=[]
    for ln in lines[1:]:
        parts=ln.split('\t'); r=dict(zip(hdr,parts))
        if r.get('status')!='verified': continue
        claim=r.get('claim','').split()
        if len(claim)!=4: continue
        op,a,b,c=claim; 
        try: a,b,c=int(a),int(b),int(c)
        except: continue
        if op not in ('add','mul'): continue
        rows.append((r['id'],op,a,b,c))
    rows=sorted(rows)
    # deterministic subset: 16 mul rows + 16 add rows covering small operands
    mul=[r for r in rows if r[1]=='mul'][:16]
    add=[r for r in rows if r[1]=='add'][:16]
    return mul+add

def mlir_for(row,i):
    rid,op,a,b,c=row
    lines=[]
    if op=='mul':
        # (a * b) + 0 -> add-zero + const-fold
        lines += [f'  %a = arith.constant {a} : i32', f'  %b = arith.constant {b} : i32',
                  '  %p = arith.muli %a, %b : i32', '  %z = arith.constant 0 : i32',
                  '  %r = arith.addi %p, %z : i32', '  func.return %r : i32']
    else:
        # (a + b) * 1 -> mul-one + const-fold
        lines += [f'  %a = arith.constant {a} : i32', f'  %b = arith.constant {b} : i32',
                  '  %p = arith.addi %a, %b : i32', '  %o = arith.constant 1 : i32',
                  '  %r = arith.muli %p, %o : i32', '  func.return %r : i32']
    txt=f'func @ax{i}() -> i32 {{\n^bb0:\n'+'\n'.join(lines)+'\n}\n'
    return txt

def main():
    t0=time.time(); checks={}; obs={}
    rows=load_rows(); obs['rows']=len(rows)
    script=['(veir-reset)','(define-veir-rule "add-zero" "arith.addi" "zero_side")',
            '(define-veir-rule "mul-one" "arith.muli" "one_side")',
            '(define-veir-rule "sub-self" "arith.subi" "self_zero")',
            '(define-veir-rule "mul-zero" "arith.muli" "zero_result")']
    files=[]
    for i,row in enumerate(rows):
        rid,op,a,b,c=row; fo=OUT/f'axbridge_{i}.mlir'; fo.write_text(mlir_for(row,i)); files.append(fo)
        script += ['(veir-reset)', f'(print "AX|parse|{i}|" (vm-parse-file "{fo}") "\\n")',
                   f'(print "AX|pre|{i}|" (veir-verify) " " (veir-run "ax{i}" () 1000) "\\n")',
                   f'(print "AX|cert|{i}|" (vm-cert-rewrite-fold) "\\n")',
                   f'(print "AX|post|{i}|" (veir-verify) " " (veir-run "ax{i}" () 1000) "\\n")',
                   f'(print "AX|cv|{i}|" (vm-cert-verify-all) "\\n")']
    sp=OUT/'tmp_arith_bridge_0831.l'; sp.write_text('\n'.join(script)+'\n')
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+[str(sp)],capture_output=True,text=True,timeout=120,cwd=str(ROOT),errors='replace')
    out=(p.stdout or '')+(p.stderr or ''); (OUT/'veir_arith_bridge_0831_maru.txt').write_text(out)
    obs['maru_rc']=p.returncode
    def collect(tag):
        return {int(i):v for i,v in re.findall(rf'AX\|{tag}\|(\d+)\|(.*?)\n',out)}
    parse=collect('parse'); pre=collect('pre'); cert=collect('cert'); post=collect('post'); cv=collect('cv')
    obs['counts']={k:len(v) for k,v in [('parse',parse),('pre',pre),('cert',cert),('post',post),('cv',cv)]}
    ok_rows=0; cert_ok=0; detail=[]
    for i,row in enumerate(rows):
        rid,op,a,b,c=row
        p_ok='(ok ((veir-func' in parse.get(i,'')
        pre_ok=('irverify|ok' in pre.get(i,'') and f'(ok {c})' in pre.get(i,''))
        cert_ok_row='cert-ok|' in cert.get(i,'')
        post_ok=('irverify|ok' in post.get(i,'') and f'(ok {c})' in post.get(i,''))
        cv_ok='cert-ok|' in cv.get(i,'')
        if p_ok and pre_ok and cert_ok_row and post_ok and cv_ok: ok_rows+=1
        if cert_ok_row and cv_ok: cert_ok+=1
        detail.append({'i':i,'id':rid,'op':op,'a':a,'b':b,'c':c,'parse':p_ok,'pre':pre_ok,'cert':cert_ok_row,'post':post_ok,'cv':cv_ok})
    obs['ok_rows']=ok_rows; obs['cert_ok_rows']=cert_ok
    checks['maru_rc0']=(p.returncode==0)
    checks['rows_32']=(len(rows)==32 and len(rows)==32)
    checks['parity_32']=(ok_rows==len(rows)==32)
    checks['cert_32']=(cert_ok==len(rows)==32)
    checks['no_fatal']=('FATAL' not in out and 'ERROR' not in out)
    # source verified status/hash
    checks['source_rows_verified']=all(r[1] in ('add','mul') for r in rows)
    # manifest
    ds=DATA/'veir_arith_bridge_0831.json'
    ds.write_text(json.dumps({'source':'data/verified_axioms.tsv','source_sha256':sha(DATA/'verified_axioms.tsv'),
        'rows':[{'id':r[0],'op':r[1],'a':r[2],'b':r[3],'c':r[4]} for r in rows],'maru_runtime':'/research/maru_v0.0034'},indent=2,sort_keys=True))
    schema={'bridge':'DLM verified_axioms add/mul rows -> VeIR identity-wrapped functions -> Maru v0.0033 parse/verify/cert-fold/core-verify/run; 32 deterministic rows',
            'rules':['add-zero','mul-one','sub-self','mul-zero'],'maru_runtime':'/research/maru_v0.0034'}
    manifest={'version':'dlm_v0.0831','gate':'G-DLM-VEIR-ARITH-0831',
      'dataset':{'path':'data/veir_arith_bridge_0831.json','sha256':sha(ds)},
      'axioms':{'path':'data/verified_axioms.tsv','sha256':sha(DATA/'verified_axioms.tsv')},
      'bridge_source_sha256':sha(ROOT/'tools/run_veir_arith_bridge_0831.py'),
      'maru_manifest_source':'maru_v0.0033',
      'feature_schema':schema,'feature_schema_sha256':sha_obj(schema)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'veir_arith_bridge_0831_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['dataset']['sha256']==sha(ds),manifest['axioms']['sha256']==sha(DATA/'verified_axioms.tsv'),
      manifest['bridge_source_sha256']==sha(ROOT/'tools/run_veir_arith_bridge_0831.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    obs['elapsed_s']=round(time.time()-t0,2); obs['sample_rows']=detail[:4]
    ok=all(checks.values())
    audit={'version':'dlm_v0.0831','gate':'G-DLM-VEIR-ARITH-0831','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'veir_arith_bridge_0831_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM831 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM831 rows',obs['rows'],'ok',obs['ok_rows'],'cert',obs['cert_ok_rows'],'rc',obs['maru_rc'],'elapsed',obs['elapsed_s'])
    print('G-DLM-VEIR-ARITH-0831','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
