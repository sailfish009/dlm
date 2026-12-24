#!/usr/bin/env python3
"""G-DLM-VEIR-IR-CORE: Maru-native VeIR-shaped IR core + self-host check."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
FIX=ROOT/'data/veir_ir'
SELFHOST=Path('/research/maru_v0.0027/tools/selfhost_fixedpoint.sh')

def run_cmd(args,timeout=500,cwd=None):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout,cwd=cwd)
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=120,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_payload(out,tag):
    res=[]
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out):
        parts=m.split('|')
        if parts and parts[0]!=tag: parts=[tag]+parts
        res.append(parts)
    return res

# ---------- independent Python IR oracle (subset parser/validator/eval/fold) ----------
def tok(s):
    s=re.sub(r'//.*','',s)
    out=[]; i=0
    while i<len(s):
        c=s[i]
        if c.isspace(): i+=1; continue
        if s.startswith('->',i): out.append('->'); i+=2; continue
        if c in ',:(){}=': out.append(c); i+=1; continue
        j=i
        while j<len(s) and not s[j].isspace() and s[j] not in ',:(){}=' and not s.startswith('->',j): j+=1
        out.append(s[i:j]); i=j
    return out

def parse_file(path):
    lines=Path(path).read_text().splitlines()
    funcs=[]; cur=None; blk=None; i=0
    def parse_params(ts):
        ps=[]; k=0
        while k<len(ts):
            if ts[k].startswith('%'):
                ty=ts[k+2] if k+2<len(ts) and ts[k+1]==':' else '?'
                ps.append((ts[k],ty)); k+=3
            else: k+=1
        return ps
    for raw in lines:
        s=raw.strip()
        if not s or s.startswith('//'): continue
        t=tok(s)
        if t[0]=='func':
            name=t[1][1:]; lp=t.index('('); rp=t.index(')')
            params=parse_params(t[lp+1:rp])
            ret=t[t.index('->')+1] if '->' in t else ''
            cur={'name':name,'params':params,'ret':ret,'blocks':[]}; blk=None
            funcs.append(cur)
        elif t[0].startswith('^'):
            lbl=t[0]
            bparams=[]
            if 'p' in []: pass
            if '(' in t:
                lp=t.index('('); rp=t.index(')'); bparams=parse_params(t[lp+1:rp])
            blk={'label':lbl,'params':bparams,'ops':[]}; cur['blocks'].append(blk)
        elif t[0]=='}':
            cur=None; blk=None
        else:
            assign=(len(t)>1 and t[1]=='=')
            res=t[0] if assign else ''
            op=t[2] if assign else t[0]
            r=t[3:] if assign else t[1:]
            if op=='arith.constant':
                o={'op':op,'res':res,'rtype':r[2],'args':[],'attrs':[int(r[0])]}
            elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                o={'op':op,'res':res,'rtype':r[4],'args':[r[0],r[2]],'attrs':[]}
            elif op=='arith.cmpi':
                o={'op':op,'res':res,'rtype':'i1','args':[r[2],r[4]],'attrs':[r[0],r[6]]}
            elif op=='cf.br':
                o={'op':op,'res':'','rtype':'','args':[],'attrs':[r[0]]}
            elif op=='cf.cond_br':
                o={'op':op,'res':'','rtype':'','args':[r[0]],'attrs':[r[2],r[4]]}
            elif op=='func.return':
                o={'op':op,'res':'','rtype':'','args':[r[0]] if r else [],'attrs':[r[2]] if len(r)>=3 else []}
            else: raise ValueError('unknown op '+op)
            blk['ops'].append(o)
    return funcs

def validate(funcs):
    types={'i1','i32','i64'}
    for f in funcs:
        labels=[b['label'] for b in f['blocks']]
        if not f['blocks'] or len(set(labels))!=len(labels): return False,'bad_blocks'
        entry=labels[0]; defs={}
        for p,ty in f['params']:
            if ty not in types: return False,'bad_type'
            if p in defs: return False,'duplicate_def'
            defs[p]=(ty,entry,-1)
        for b in f['blocks']:
            for idx,o in enumerate(b['ops']):
                if o['res']:
                    if o['res'] in defs: return False,'duplicate_def'
                    defs[o['res']]=(o['rtype'],b['label'],idx)
        # preds/dominators
        preds={l:set() for l in labels}
        for b in f['blocks']:
            if not b['ops']: return False,'missing_terminator'
            for idx,o in enumerate(b['ops']):
                term=o['op'] in ('cf.br','cf.cond_br','func.return')
                if term and idx!=len(b['ops'])-1: return False,'terminator_not_last'
                if not term and idx==len(b['ops'])-1: return False,'missing_terminator'
            last=b['ops'][-1]
            if last['op']=='cf.br':
                if last['attrs'][0] not in labels: return False,'br_bad'
                preds[last['attrs'][0]].add(b['label'])
            elif last['op']=='cf.cond_br':
                for t in last['attrs']:
                    if t not in labels: return False,'cond_br_bad'
                    preds[t].add(b['label'])
        dom={l:set(labels) for l in labels}; dom[entry]={entry}
        changed=True
        while changed:
            changed=False
            for l in labels:
                if l==entry: continue
                nd={l}|set.intersection(*(dom[p] for p in preds[l])) if preds[l] else {l}
                if nd!=dom[l]: dom[l]=nd; changed=True
        for b in f['blocks']:
            for idx,o in enumerate(b['ops']):
                for a in o['args']:
                    if a not in defs: return False,'undefined_operand:'+a
                    ty,db,dp=defs[a]
                    if db==b['label']:
                        if dp>=idx: return False,'use_before_def'
                    elif db not in dom[b['label']]: return False,'dominance'
                if o['op'] in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                    if len(o['args'])!=2 or o['rtype'] not in types: return False,'binop_shape'
                    if defs[o['args'][0]][0]!=o['rtype'] or defs[o['args'][1]][0]!=o['rtype']: return False,'binop_type'
                elif o['op']=='arith.cmpi':
                    if o['rtype']!='i1' or defs[o['args'][0]][0]!=defs[o['args'][1]][0]: return False,'cmpi_type'
                elif o['op']=='cf.cond_br':
                    if defs[o['args'][0]][0]!='i1': return False,'cond_type'
                elif o['op']=='func.return':
                    if f['ret']:
                        if len(o['args'])!=1 or defs[o['args'][0]][0]!=f['ret']: return False,'return_type'
                        if o.get('attrs') and o['attrs'][0]!=f['ret']: return False,'return_attr_type'
    return True,'ok'

def eval_ir(funcs,name,args,fuel=1000):
    f=next(x for x in funcs if x['name']==name)
    env={p:a for (p,ty),a in zip(f['params'],args)}
    blocks={b['label']:b for b in f['blocks']}; lbl=f['blocks'][0]['label']; pc=0; steps=0
    while steps<fuel:
        ops=blocks[lbl]['ops']
        o=ops[pc]
        op=o['op']
        if op=='arith.constant': env[o['res']]=o['attrs'][0]; pc+=1
        elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
            a=env[o['args'][0]]; b=env[o['args'][1]]
            if op=='arith.divsi' and b==0: return ('ub','div0')
            if op=='arith.addi': v=a+b
            elif op=='arith.subi': v=a-b
            elif op=='arith.muli': v=a*b
            else: v=int(a/b)
            env[o['res']]=v; pc+=1
        elif op=='arith.cmpi':
            a=env[o['args'][0]]; b=env[o['args'][1]]; p=o['attrs'][0]
            v={'eq':a==b,'ne':a!=b,'slt':a<b,'sle':a<=b,'sgt':a>b,'sge':a>=b}[p]
            env[o['res']]=v; pc+=1
        elif op=='cf.br': lbl=o['attrs'][0]; pc=0
        elif op=='cf.cond_br': lbl=o['attrs'][0] if env[o['args'][0]] else o['attrs'][1]; pc=0
        elif op=='func.return': return ('ok',env[o['args'][0]] if o['args'] else None)
        steps+=1
    return ('fuel',fuel)

def fold_ir(funcs):
    total=0
    out=[]
    for f in funcs:
        newblocks=[]
        for b in f['blocks']:
            consts={}; newops=[]
            for o in b['ops']:
                op=o['op']
                if op=='arith.constant':
                    consts[o['res']]=o['attrs'][0]; newops.append(o)
                elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                    av=consts.get(o['args'][0]); bv=consts.get(o['args'][1])
                    if av is not None and bv is not None and not (op=='arith.divsi' and bv==0):
                        v={'arith.addi':av+bv,'arith.subi':av-bv,'arith.muli':av*bv,'arith.divsi':int(av/bv) if bv else 0}[op]
                        newops.append({'op':'arith.constant','res':o['res'],'rtype':o['rtype'],'args':[],'attrs':[v]})
                        consts[o['res']]=v; total+=1
                    else: newops.append(o)
                elif op=='arith.cmpi':
                    av=consts.get(o['args'][0]); bv=consts.get(o['args'][1])
                    if av is not None and bv is not None:
                        p=o['attrs'][0]; v={'eq':av==bv,'ne':av!=bv,'slt':av<bv,'sle':av<=bv,'sgt':av>bv,'sge':av>=bv}[p]
                        newops.append({'op':'arith.constant','res':o['res'],'rtype':o['rtype'],'args':[],'attrs':[1 if v else 0]})
                        consts[o['res']]=1 if v else 0; total+=1
                    else: newops.append(o)
                elif op=='cf.cond_br':
                    c=consts.get(o['args'][0])
                    if c is not None:
                        newops.append({'op':'cf.br','res':'','rtype':'','args':[],'attrs':[o['attrs'][0] if c else o['attrs'][1]]})
                        total+=1
                    else: newops.append(o)
                else: newops.append(o)
            newblocks.append({'label':b['label'],'params':b['params'],'ops':newops})
        # reachability
        reach={newblocks[0]['label']}; changed=True
        while changed:
            changed=False
            for b in newblocks:
                if b['label'] not in reach: continue
                last=b['ops'][-1]
                tg=[]
                if last['op']=='cf.br': tg=[last['attrs'][0]]
                elif last['op']=='cf.cond_br': tg=last['attrs']
                for t in tg:
                    if t not in reach: reach.add(t); changed=True
        f2=dict(f); f2['blocks']=[b for b in newblocks if b['label'] in reach]
        out.append(f2)
    return out,total

def main():
    checks={}
    # 1. self-host fixed point requirement
    sh_rc,sh_out=run_cmd(['bash',str(SELFHOST)],timeout=500,cwd='/research/maru_v0.0027')
    (OUT/'selfhost_0672.log').write_text(sh_out)
    checks['selfhost_fixedpoint']=sh_rc==0 and 'PASS: self-host fixed point at generation 2' in sh_out
    # 2. DLM functional session on fixtures
    valid=['add.mlir','fold.mlir','branch.mlir','branch_arg.mlir','divub.mlir','loopfuel.mlir']
    malformed={'bad_term.mlir':'terminator_not_last','bad_use.mlir':'use_before_def',
               'bad_type.mlir':'return_type','bad_target.mlir':'br_bad',
               'bad_undef.mlir':'undefined_operand:%q'}
    lines=[]; case_info=[]
    def add_case(rel):
        lines.append(f':veirload {FIX/rel}'); lines.append(':veirverify'); lines.append(f':veirprint {OUT/(rel+".canon.mlir")}')
    add_case('add.mlir')
    lines += [':veirrun add 3 4',':veirrun add -2 5',':veirreset']
    add_case('fold.mlir')
    lines += [':veirrun fold 5',':veirfold',':veirverify',':veirrun fold 5',f':veirprint {OUT/"fold.folded.mlir"}',':veirreset']
    add_case('branch.mlir')
    lines += [':veirrun branch 0',':veirfold',':veirverify',':veirrun branch 0',f':veirprint {OUT/"branch.folded.mlir"}',':veirreset']
    add_case('branch_arg.mlir')
    lines += [':veirrun pick 5 2',':veirrun pick 0 5',':veirfold',':veirverify',':veirrun pick 5 2',':veirrun pick 0 5',f':veirprint {OUT/"branch_arg.folded.mlir"}',':veirreset']
    add_case('divub.mlir')
    lines += [':veirrun div 8 2',':veirrun div 8 0',':veirreset']
    add_case('loopfuel.mlir')
    lines += [':veirrunf loop 10',':veirreset']
    for rel in malformed:
        lines += [f':veirload {FIX/rel}',':veirverify',':veirreset']
    rc,out,el=run_repl(lines)
    checks['repl_rc0']=rc==0
    loads=parse_payload(out,'irload'); verifies=parse_payload(out,'irverify')
    runs=parse_payload(out,'irrun'); folds=parse_payload(out,'irfold')
    prints=parse_payload(out,'irprint')
    checks['valid_loads']=len(loads)==len(valid)+len(malformed) and all(x[0]=='irload' and x[1]=='ok' for x in loads[:len(valid)])
    checks['valid_verifies']=len(verifies)==len(valid)+3+len(malformed) and all(x[0]=='irverify' and x[1]=='ok' for x in verifies[:len(valid)+3])
    exp_runs=[('add','3','4',49),('add','-2','5',21),('fold','5',None,190),('fold','5',None,190),
              ('branch','0',None,10),('branch','0',None,10),('pick','5','2',7),('pick','0','5',-5),
              ('pick','5','2',7),('pick','0','5',-5),('div','8','2',4)]
    ok_runs=True
    ri=0
    for r in runs:
        if r[0]=='irrun' and r[2]=='ok':
            fn=r[1]; val=int(r[3]); exp=exp_runs[ri]; ri+=1
            if fn!=exp[0] or val!=exp[3]: ok_runs=False
        elif r[0]=='irrun' and r[2]=='ub':
            if not (r[1]=='div' and r[3]=='div0'): ok_runs=False
        elif r[0]=='irrun' and r[2]=='fuel':
            if not (r[1]=='loop' and r[3]=='10'): ok_runs=False
        else: ok_runs=False
    checks['run_outputs']=ok_runs and ri==len(exp_runs)
    checks['fold_counts']=folds==[['irfold','3','1'],['irfold','2','2'],['irfold','0','3']]
    # malformed verifies are last 5 of verifies list?
    mal_ver=verifies[len(valid)+3:len(valid)+3+len(malformed)]
    mal_ok=len(mal_ver)==len(malformed)
    for got,rel in zip(mal_ver,malformed):
        if not (got[0]=='irverify' and got[1]=='error' and got[2]==malformed[rel]): mal_ok=False
    checks['malformed_rejected']=mal_ok
    # 3. oracle parse/validate/eval/fold + roundtrip check
    oracle_ok=True
    oracle_log={}
    for rel in valid:
        orig=parse_file(FIX/rel); ovalid,oreason=validate(orig)
        if not ovalid: oracle_ok=False; oracle_log[rel]='oracle_invalid:'+oreason; continue
        folded,totalrw=fold_ir(orig); fvalid,freason=validate(folded)
        if not fvalid: oracle_ok=False; oracle_log[rel]='oracle_fold_invalid:'+freason; continue
        # compare DLM printed canonical and folded parse validity
        for p in [OUT/(rel+'.canon.mlir')]:
            if not p.exists(): oracle_ok=False; oracle_log[rel]='missing_print'; continue
            pf=parse_file(p); okc,_=validate(pf)
            if not okc: oracle_ok=False; oracle_log[rel]='printed_invalid'
        folded_path=OUT/(rel.replace('.mlir','')+'.folded.mlir')
        if rel in ('fold.mlir','branch.mlir','branch_arg.mlir'):
            if not folded_path.exists(): oracle_ok=False; oracle_log[rel]='missing_folded'
            else:
                pf=parse_file(folded_path); okf,_=validate(pf)
                if not okf: oracle_ok=False; oracle_log[rel]='folded_invalid'
                # semantic equivalence over selected inputs
                inputs={'fold.mlir':[5,0],'branch.mlir':[0],'branch_arg.mlir':[[5,2],[0,5]]}[rel]
                for inp in inputs:
                    a=[inp] if isinstance(inp,int) else inp
                    nm='fold' if rel=='fold.mlir' else ('branch' if rel=='branch.mlir' else 'pick')
                    if eval_ir(orig,nm,a)!=eval_ir(pf,nm,a): oracle_ok=False; oracle_log[rel]='semantic_diff'
        oracle_log[rel]={'rw':totalrw,'blocks':len(folded[0]['blocks'])}
    checks['oracle_parse_validate_fold']=oracle_ok
    # oracle error detection agreement for malformed
    oracle_mal=True
    for rel,expect in malformed.items():
        okm,reason=validate(parse_file(FIX/rel))
        if okm or reason!=expect: oracle_mal=False
    checks['oracle_malformed_agreement']=oracle_mal
    # 4. canonical roundtrip byte-identical (current session printed canon; run reload/print)
    linesR=[]
    for rel in valid:
        linesR += [f':veirload {OUT/(rel+".canon.mlir")}',':veirverify',f':veirprint {OUT/(rel+".canon2.mlir")}',':veirreset']
    rcR,outR,elR=run_repl(linesR)
    checks['roundtrip_rc0']=rcR==0
    rt_ok=True
    for rel in valid:
        a=OUT/(rel+'.canon.mlir'); b=OUT/(rel+'.canon2.mlir')
        if not (a.exists() and b.exists() and a.read_bytes()==b.read_bytes()): rt_ok=False
    checks['canonical_roundtrip']=rt_ok and len(parse_payload(outR,'irverify'))==len(valid) and all(x[1]=='ok' for x in parse_payload(outR,'irverify'))
    checks['no_learning_commands']=all(':meow' not in x and ':wax' not in x for x in lines+linesR)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0672','timing':{'repl':el,'roundtrip':elR,'selfhost':round(0,2)},
         'observed':{'loads':loads,'verifies':verifies,'runs':runs,'folds':folds,'prints':prints},
         'oracle_log':oracle_log,'selfhost_pass':checks['selfhost_fixedpoint'],
         'checks':checks,'pass':ok}
    (OUT/'veir_core_audit.json').write_text(json.dumps(res,indent=2))
    print('VEIR counts loads/verifies/runs/folds',len(loads),len(verifies),len(runs),len(folds))
    print('VEIR runs',runs)
    print('VEIR folds',folds)
    print('VEIR checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-IR-CORE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
