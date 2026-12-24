#!/usr/bin/env python3
"""G-DLM-VEIR-CERTIFIED-FOLD: IR fold certificates backed by verified web axioms."""
import importlib.util, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; FIX=ROOT/'data/veir_ir'; STORE=OUT/'verified_axioms_v2.tsv'
SELFHOST=Path('/research/maru_v0.0027/tools/selfhost_fixedpoint.sh')
# independent IR oracle from v0.0672
spec=importlib.util.spec_from_file_location('veir_oracle',ROOT/'tools/run_veir_core_bench.py')
VO=importlib.util.module_from_spec(spec); spec.loader.exec_module(VO)

def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def run_cmd(args,timeout=500,cwd=None):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout,cwd=cwd)
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def parse_payload(out,tag):
    res=[]
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out):
        parts=m.split('|')
        if parts and parts[0]!=tag: parts=[tag]+parts
        res.append(parts)
    return res
def parse_certlist(out):
    res=[]
    for m in re.findall(r'@@CMD \(ircerts ([^\n]*?)\)@@',out):
        parts=m.split('|',2)
        if parts[0]!='ircerts': parts=['ircerts']+parts
        n=int(parts[1]); recs=[]
        if n>0 and len(parts)>2 and parts[2]:
            for r in parts[2].split('~'):
                recs.append(r.split('|'))
        res.append({'n':n,'records':recs})
    return res

def oracle_cert_fold(funcs,claims):
    certs=[]; total=0; outfuncs=[]
    for f in funcs:
        # deep-ish copy
        nf={'name':f['name'],'params':f['params'],'ret':f['ret'],'blocks':[]}
        for b in f['blocks']:
            consts={}; newops=[]
            for o in b['ops']:
                op=o['op']; res=o.get('res',''); rtype=o.get('rtype',''); args=o.get('args',[]); attrs=o.get('attrs',[])
                if op=='arith.constant':
                    consts[res]=attrs[0]; newops.append(dict(o))
                elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                    av=consts.get(args[0]); bv=consts.get(args[1])
                    if av is not None and bv is not None and not (op=='arith.divsi' and bv==0):
                        v={'arith.addi':av+bv,'arith.subi':av-bv,'arith.muli':av*bv,'arith.divsi':int(av/bv) if bv else 0}[op]
                        kind=None; cid=''; claim=''
                        if op=='arith.addi':
                            cid=f'ax_add_{av}_{bv}'; claim=f'add {av} {bv} {v}'
                            if claim in claims: kind='web'
                        elif op=='arith.muli':
                            cid=f'ax_mul_{av}_{bv}'; claim=f'mul {av} {bv} {v}'
                            if claim in claims: kind='web'
                        if kind=='web':
                            newops.append({'op':'arith.constant','res':res,'rtype':rtype,'args':[],'attrs':[v]})
                            consts[res]=v; total+=1
                            certs.append([res,op,'web',cid,'lean',claim])
                        else: newops.append(dict(o))
                    else: newops.append(dict(o))
                elif op=='arith.cmpi':
                    av=consts.get(args[0]); bv=consts.get(args[1])
                    if av is not None and bv is not None:
                        pred=attrs[0]; resb={'eq':av==bv,'ne':av!=bv,'slt':av<bv,'sle':av<=bv,'sgt':av>bv,'sge':av>=bv}[pred]
                        v=1 if resb else 0
                        newops.append({'op':'arith.constant','res':res,'rtype':rtype,'args':[],'attrs':[v]})
                        consts[res]=v; total+=1
                        certs.append([res,op,'builtin',f'cmpi:{pred}:{av}:{bv}:{v}','maru-kernel',f'cmpi {pred} {av} {bv} {v}'])
                    else: newops.append(dict(o))
                elif op=='cf.cond_br':
                    cv=consts.get(args[0])
                    if cv is not None:
                        tgt=attrs[0] if cv else attrs[1]
                        newops.append({'op':'cf.br','res':'','rtype':'','args':[],'attrs':[tgt]})
                        total+=1
                        certs.append([res,op,'builtin',f'branch:{cv}:{tgt}','maru-kernel',f'branch {cv} {tgt}'])
                    else: newops.append(dict(o))
                else: newops.append(dict(o))
            nf['blocks'].append({'label':b['label'],'params':b['params'],'ops':newops})
        # prune reachable
        reach={nf['blocks'][0]['label']}; changed=True
        while changed:
            changed=False
            for b in nf['blocks']:
                if b['label'] not in reach: continue
                last=b['ops'][-1]; tg=[]
                if last['op']=='cf.br': tg=[last['attrs'][0]]
                elif last['op']=='cf.cond_br': tg=last['attrs']
                for t in tg:
                    if t not in reach: reach.add(t); changed=True
        nf['blocks']=[b for b in nf['blocks'] if b['label'] in reach]
        outfuncs.append(nf)
    return outfuncs,total,certs

def main():
    checks={}
    # store provenance
    rows=[]
    if STORE.exists():
        for line in STORE.read_text().splitlines()[1:]:
            if line.strip(): rows.append(line.split('\t'))
    claims={r[2] for r in rows if len(r)>=14}
    checks['store_loaded']=len(rows)>0 and all(len(r)>=14 and r[11]=='lean' and r[13]=='verified' and len(r[10])>0 for r in rows)
    # selfhost
    sh_rc,sh_out=run_cmd(['bash',str(SELFHOST)],timeout=500,cwd='/research/maru_v0.0027')
    (OUT/'selfhost_0673.log').write_text(sh_out)
    checks['selfhost_fixedpoint']=sh_rc==0 and 'PASS: self-host fixed point at generation 2' in sh_out
    # DLM session
    lines=[f':waxload {STORE}',
      f':veirload {FIX/"fold_verified.mlir"}',':veirverify',':veirrun foldv 5',':veirfoldc',':veirverify',':veircertcheck',':veircertlist',':veirrun foldv 5',f':veirprint {OUT/"fold_verified.cert.mlir"}',':veirreset',
      f':veirload {FIX/"fold_unverified.mlir"}',':veirverify',':veirrun unv',':veirfoldc',':veirverify',':veircertcheck',':veircertlist',':veirrun unv',f':veirprint {OUT/"fold_unverified.cert.mlir"}',':veirreset',
      f':veirload {FIX/"branch.mlir"}',':veirverify',':veirrun branch 0',':veirfoldc',':veirverify',':veircertcheck',':veircertlist',':veirrun branch 0',f':veirprint {OUT/"branch.cert.mlir"}',':veirreset',
      f':veirload {FIX/"fold_verified.mlir"}',':veirfoldc',':veircertcheck',':waxdrop ax_add_2_3',':veircertcheck',f':veirload {FIX/"fold_verified.mlir"}',':veirfoldc',':veircertcheck',':veirrun foldv 5',':veirreset']
    rc,out,el=run_repl(lines)
    checks['repl_rc0']=rc==0
    loads=parse_payload(out,'irload'); verifies=parse_payload(out,'irverify')
    runs=parse_payload(out,'irrun'); folds=parse_payload(out,'irfoldc')
    cchecks=parse_payload(out,'ircertcheck'); clists=parse_certlist(out); drops=parse_payload(out,'waxdrop')
    # run sequence expected: foldv 140,foldv140,unv23,unv23,branch10,branch10,foldv140
    checks['runs_exact']=(len(runs)==7 and runs[0]==['irrun','foldv','ok','140'] and runs[1]==['irrun','foldv','ok','140']
        and runs[2]==['irrun','unv','ok','23'] and runs[3]==['irrun','unv','ok','23']
        and runs[4]==['irrun','branch','ok','10'] and runs[5]==['irrun','branch','ok','10']
        and runs[6]==['irrun','foldv','ok','140'])
    checks['folds_exact']=(folds==[['irfoldc','3','1'],['irfoldc','0','1'],['irfoldc','2','2'],['irfoldc','3','1'],['irfoldc','0','1']])
    checks['certcheck_sequence']=(len(cchecks)==6
        and cchecks[0]==['ircertcheck','ok','3'] and cchecks[1]==['ircertcheck','ok','0']
        and cchecks[2]==['ircertcheck','ok','2'] and cchecks[3]==['ircertcheck','ok','3']
        and cchecks[4]==['ircertcheck','error','missing_web_axiom:ax_add_2_3']
        and cchecks[5]==['ircertcheck','ok','0'])
    # oracle expectations
    o_fv,o_fvrw,o_fvc=oracle_cert_fold(VO.parse_file(FIX/'fold_verified.mlir'),claims)
    o_unv,o_urw,o_uc=oracle_cert_fold(VO.parse_file(FIX/'fold_unverified.mlir'),claims)
    o_br,o_brw,o_brc=oracle_cert_fold(VO.parse_file(FIX/'branch.mlir'),claims)
    claims_after=set(claims); claims_after.discard('add 2 3 5')
    o_fv_after,o_fvarw,o_fvac=oracle_cert_fold(VO.parse_file(FIX/'fold_verified.mlir'),claims_after)
    checks['oracle_cert_lists']=(len(clists)==3
        and clists[0]['n']==3 and clists[0]['records']==o_fvc
        and clists[1]['n']==0 and clists[1]['records']==o_uc
        and clists[2]['n']==2 and clists[2]['records']==o_brc)
    checks['oracle_counts_match']=(o_fvrw==3 and o_urw==0 and o_brw==2 and o_fvarw==0)
    # validate DLM folded/printed artifacts and semantics with independent oracle
    sem_ok=True
    for src,printed,nm,inputs in [
        ('fold_verified.mlir','fold_verified.cert.mlir','foldv',[5]),
        ('fold_unverified.mlir','fold_unverified.cert.mlir','unv',[None]),
        ('branch.mlir','branch.cert.mlir','branch',[0])]:
        p=OUT/printed
        if not p.exists(): sem_ok=False; continue
        pf=VO.parse_file(p); ok,reason=VO.validate(pf)
        if not ok: sem_ok=False; continue
        orig=VO.parse_file(FIX/src)
        for inp in inputs:
            a=[] if inp is None else [inp]
            if VO.eval_ir(orig,nm,a)!=VO.eval_ir(pf,nm,a): sem_ok=False
    checks['printed_folded_valid_semantics']=sem_ok
    checks['drop_line']=len(drops)==1 and drops[0][0]=='waxdrop' and drops[0][1]=='ax_add_2_3'
    checks['no_learning_commands']=all(':meow' not in x and ':waxaccumulate' not in x for x in lines)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0673','store_rows':len(rows),'timing':{'repl':el},
         'oracle':{'fold_verified':o_fvc,'fold_unverified':o_uc,'branch':o_brc,'after_drop_rw':o_fvarw},
         'observed':{'loads':loads,'verifies':verifies,'runs':runs,'folds':folds,
                     'certchecks':cchecks,'certlists':clists,'drops':drops},
         'checks':checks,'pass':ok}
    (OUT/'veir_cert_audit.json').write_text(json.dumps(res,indent=2))
    print('VEC counts runs/folds',len(runs),len(folds),'certcheck',cchecks)
    print('VEC checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-CERTIFIED-FOLD','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
