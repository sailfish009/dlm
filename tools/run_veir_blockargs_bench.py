#!/usr/bin/env python3
"""G-DLM-VEIR-BLOCK-ARGS: block arguments / branch operands in VeIR-like IR."""
import json, os, re, subprocess, sys, time, importlib.util
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; FIX=ROOT/'data/veir_ir'; STORE=OUT/'verified_axioms_v2.tsv'
SELFHOST=Path('/research/maru_v0.0027/tools/selfhost_fixedpoint.sh')
# load v0673 cert oracle / v0672 IR oracle for regression cert expected
spec=importlib.util.spec_from_file_location('veir_cert_oracle',ROOT/'tools/run_veir_cert_bench.py')
VC=importlib.util.module_from_spec(spec); spec.loader.exec_module(VC)
VO=VC.VO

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

# ---------- independent oracle with block args/branch operands ----------
def tok(s):
    s=re.sub(r'//.*','',s); out=[]; i=0
    while i<len(s):
        c=s[i]
        if c.isspace(): i+=1; continue
        if s.startswith('->',i): out.append('->'); i+=2; continue
        if c in ',:(){}=': out.append(c); i+=1; continue
        j=i
        while j<len(s) and not s[j].isspace() and s[j] not in ',:(){}=' and not s.startswith('->',j): j+=1
        out.append(s[i:j]); i=j
    return out
def parse_params(ts):
    ps=[]; k=0
    while k<len(ts):
        if ts[k].startswith('%'):
            ty=ts[k+2] if k+2<len(ts) and ts[k+1]==':' else '?'
            ps.append((ts[k],ty)); k+=3
        else: k+=1
    return ps
def parse_bpart(ts):
    if not ts: return '',[],ts
    lbl=ts[0]; cur=ts[1:]; args=[]
    if cur and cur[0]=='(':
        cur=cur[1:]
        while cur and cur[0]!=')':
            if cur[0]!=',': args.append(cur[0])
            cur=cur[1:]
        if cur: cur=cur[1:]
    return lbl,args,cur
def parse_ir(path):
    funcs=[]; cur=None; blk=None
    for raw in Path(path).read_text().splitlines():
        s=raw.strip()
        if not s or s.startswith('//'): continue
        t=tok(s)
        if t[0]=='func':
            name=t[1][1:]; lp=t.index('('); rp=t.index(')')
            params=parse_params(t[lp+1:rp])
            ret=t[t.index('->')+1] if '->' in t else ''
            cur={'name':name,'params':params,'ret':ret,'blocks':[]}; blk=None; funcs.append(cur)
        elif t[0].startswith('^'):
            lbl=t[0]; bp=[]
            if '(' in t:
                lp=t.index('('); rp=t.index(')'); bp=parse_params(t[lp+1:rp])
            blk={'label':lbl,'params':bp,'ops':[]}; cur['blocks'].append(blk)
        elif t[0]=='}': cur=None; blk=None
        else:
            assign=(len(t)>1 and t[1]=='=')
            res=t[0] if assign else ''
            op=t[2] if assign else t[0]
            r=t[3:] if assign else t[1:]
            if op=='arith.constant': o={'op':op,'res':res,'rtype':r[2],'args':[],'attrs':[int(r[0])]}
            elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                o={'op':op,'res':res,'rtype':r[4],'args':[r[0],r[2]],'attrs':[]}
            elif op=='arith.cmpi': o={'op':op,'res':res,'rtype':'i1','args':[r[2],r[4]],'attrs':[r[0],r[6]]}
            elif op=='cf.br':
                lbl,args,_=parse_bpart(r)
                o={'op':op,'res':'','rtype':'','args':args,'attrs':[lbl]}
            elif op=='cf.cond_br':
                cond=r[0]; lbl1,a1,rem=parse_bpart(r[2:])
                if rem and rem[0]==',': lbl2,a2,_=parse_bpart(rem[1:])
                else: lbl2,a2='',[]
                o={'op':op,'res':'','rtype':'','args':[cond]+a1+a2,'attrs':[lbl1,lbl2,len(a1),len(a2)]}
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
        bylabel={b['label']:b for b in f['blocks']}
        entry=labels[0]; defs={}
        for p,ty in f['params']:
            if ty not in types: return False,'bad_type'
            if p in defs: return False,'duplicate_def'
            defs[p]=(ty,entry,-1)
        for b in f['blocks']:
            for p,ty in b['params']:
                if ty not in types: return False,'bad_block_arg_type'
                if p in defs: return False,'duplicate_def'
                defs[p]=(ty,b['label'],-1)
        for b in f['blocks']:
            for idx,o in enumerate(b['ops']):
                if o['res']:
                    if o['res'] in defs: return False,'duplicate_def'
                    defs[o['res']]=(o['rtype'],b['label'],idx)
        preds={l:set() for l in labels}
        for b in f['blocks']:
            if not b['ops']: return False,'missing_terminator'
            for idx,o in enumerate(b['ops']):
                term=o['op'] in ('cf.br','cf.cond_br','func.return')
                if term and idx!=len(b['ops'])-1: return False,'terminator_not_last'
                if not term and idx==len(b['ops'])-1: return False,'missing_terminator'
            last=b['ops'][-1]
            if last['op']=='cf.br':
                t=last['attrs'][0]
                if t not in labels: return False,'br_bad'
                preds[t].add(b['label'])
            elif last['op']=='cf.cond_br':
                for t in last['attrs'][:2]:
                    if t not in labels: return False,'cond_br_bad'
                    preds[t].add(b['label'])
        dom={l:set(labels) for l in labels}; dom[entry]={entry}; changed=True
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
                op=o['op']
                if op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
                    if len(o['args'])!=2 or o['rtype'] not in types: return False,'binop_shape'
                    if defs[o['args'][0]][0]!=o['rtype'] or defs[o['args'][1]][0]!=o['rtype']: return False,'binop_type'
                elif op=='arith.cmpi':
                    if o['rtype']!='i1' or defs[o['args'][0]][0]!=defs[o['args'][1]][0]: return False,'cmpi_type'
                elif op=='cf.br':
                    tgt=o['attrs'][0]; bps=bylabel[tgt]['params']
                    if len(o['args'])!=len(bps): return False,'branch_arity'
                    for a,(p,ty) in zip(o['args'],bps):
                        if defs[a][0]!=ty: return False,'branch_type'
                elif op=='cf.cond_br':
                    t1,t2,nt,nf=o['attrs']
                    if len(o['args'])!=1+nt+nf: return False,'cond_br_bad'
                    if defs[o['args'][0]][0]!='i1': return False,'cond_type'
                    ta=o['args'][1:1+nt]; fa=o['args'][1+nt:]
                    for tgt,args in [(t1,ta),(t2,fa)]:
                        bps=bylabel[tgt]['params']
                        if len(args)!=len(bps): return False,'branch_arity'
                        for a,(p,ty) in zip(args,bps):
                            if defs[a][0]!=ty: return False,'branch_type'
                elif op=='func.return':
                    if f['ret']:
                        if len(o['args'])!=1 or defs[o['args'][0]][0]!=f['ret']: return False,'return_type'
                        if o['attrs'] and o['attrs'][0]!=f['ret']: return False,'return_attr_type'
    return True,'ok'

def eval_ir(funcs,name,args,fuel=1000):
    f=next(x for x in funcs if x['name']==name)
    env={p:a for (p,ty),a in zip(f['params'],args)}
    blocks={b['label']:b for b in f['blocks']}; lbl=f['blocks'][0]['label']; pc=0; steps=0
    def bind(tgt,vals):
        nonlocal env
        for (p,ty),v in zip(blocks[tgt]['params'],vals): env[p]=v
    while steps<fuel:
        o=blocks[lbl]['ops'][pc]; op=o['op']
        if op=='arith.constant': env[o['res']]=o['attrs'][0]; pc+=1
        elif op in ('arith.addi','arith.subi','arith.muli','arith.divsi'):
            a=env[o['args'][0]]; b=env[o['args'][1]]
            if op=='arith.divsi' and b==0: return 'ub','div0'
            env[o['res']]={'arith.addi':a+b,'arith.subi':a-b,'arith.muli':a*b,'arith.divsi':int(a/b) if b else 0}[op]; pc+=1
        elif op=='arith.cmpi':
            a=env[o['args'][0]]; b=env[o['args'][1]]; p=o['attrs'][0]
            env[o['res']]={'eq':a==b,'ne':a!=b,'slt':a<b,'sle':a<=b,'sgt':a>b,'sge':a>=b}[p]; pc+=1
        elif op=='cf.br':
            tgt=o['attrs'][0]; vals=[env[a] for a in o['args']]; bind(tgt,vals); lbl=tgt; pc=0
        elif op=='cf.cond_br':
            cv=env[o['args'][0]]; t1,t2,nt,nf=o['attrs']
            tgt=t1 if cv else t2; vals=[env[a] for a in (o['args'][1:1+nt] if cv else o['args'][1+nt:])]
            bind(tgt,vals); lbl=tgt; pc=0
        elif op=='func.return':
            return 'ok',(env[o['args'][0]] if o['args'] else None)
        steps+=1
    return 'fuel',fuel

def main():
    checks={}
    # store line
    rows=[]
    if STORE.exists():
        for line in STORE.read_text().splitlines()[1:]:
            if line.strip(): rows.append(line.split('\t'))
    claims={r[2] for r in rows if len(r)>=14}
    checks['store_ok']=len(rows)>0 and all(len(r)>=14 and r[11]=='lean' and r[13]=='verified' for r in rows)
    # selfhost
    sh_rc,sh_out=run_cmd(['bash',str(SELFHOST)],timeout=500,cwd='/research/maru_v0.0027')
    (OUT/'selfhost_0674.log').write_text(sh_out)
    checks['selfhost_fixedpoint']=sh_rc==0 and 'PASS: self-host fixed point at generation 2' in sh_out
    lines=[f':waxload {STORE}',
      f':veirload {FIX/"loop_sum.mlir"}',':veirverify',':veirrun sum 5',':veirrun sum 0',':veirrun sum 10',':veirfoldc',':veirverify',':veircertcheck',':veirrun sum 5',f':veirprint {OUT/"loop_sum.canon.mlir"}',':veirreset',
      f':veirload {FIX/"branch_args.mlir"}',':veirverify',':veirrun ba 0',':veirrun ba 3',':veirfoldc',':veirverify',':veirrun ba 0',':veirrun ba 3',f':veirprint {OUT/"branch_args.canon.mlir"}',':veirreset',
      f':veirload {FIX/"bad_branch_arity.mlir"}',':veirverify',':veirreset',
      f':veirload {FIX/"bad_branch_type.mlir"}',':veirverify',':veirreset',
      f':veirload {FIX/"branch.mlir"}',':veirverify',':veirrun branch 0',':veirfoldc',':veirverify',':veircertcheck',':veircertlist_dummy' if False else ':veirrun branch 0',f':veirprint {OUT/"branch.reg.mlir"}',':veirreset',
      f':veirload {FIX/"fold_verified.mlir"}',':veirverify',':veirrun foldv 5',':veirfoldc',':veircertcheck',':veirrun foldv 5',f':veirprint {OUT/"fold_verified.reg.mlir"}',':veirreset']
    rc,out,el=run_repl(lines)
    checks['repl_rc0']=rc==0
    loads=parse_payload(out,'irload'); verifies=parse_payload(out,'irverify')
    runs=parse_payload(out,'irrun'); folds=parse_payload(out,'irfoldc')
    cchecks=parse_payload(out,'ircertcheck')
    # expected runs: sum 15,0,55,15; ba 0,8,0,8; branch 10,10; foldv 140,140
    exp_runs=[['irrun','sum','ok','15'],['irrun','sum','ok','0'],['irrun','sum','ok','55'],['irrun','sum','ok','15'],
              ['irrun','ba','ok','0'],['irrun','ba','ok','8'],['irrun','ba','ok','0'],['irrun','ba','ok','8'],
              ['irrun','branch','ok','10'],['irrun','branch','ok','10'],
              ['irrun','foldv','ok','140'],['irrun','foldv','ok','140']]
    checks['runs_exact']=runs==exp_runs
    checks['folds_exact']=folds==[['irfoldc','0','4'],['irfoldc','0','3'],['irfoldc','2','2'],['irfoldc','3','1']]
    checks['certchecks_exact']=cchecks==[['ircertcheck','ok','0'],['ircertcheck','ok','2'],['ircertcheck','ok','3']]
    # error verifies last 4? verifies counts: loop sum (2), branch_args(2), bad_arity1, bad_type1, branch(2), foldv(1) total9
    ver_errors=[]
    for v in verifies:
        if v[1]=='error': ver_errors.append(v[2])
    checks['malformed_error']=ver_errors==['branch_arity','branch_type']
    # independent oracle parse/validate/eval/roundtrip + cert regression oracle
    oracle_ok=True
    for rel,name,cases in [('loop_sum.mlir','sum',[[5],[0],[10]]),('branch_args.mlir','ba',[[0],[3]])]:
        funcs=parse_ir(FIX/rel); ok,why=validate(funcs)
        if not ok: oracle_ok=False
        for a in cases:
            exp=eval_ir(funcs,name,a)
            if exp[0]!='ok': oracle_ok=False
        # printed canonical parse/validate/eval
        p=OUT/(rel.replace('.mlir','')+'.canon.mlir')
        if not p.exists(): oracle_ok=False
        else:
            pf=parse_ir(p); ok2,_=validate(pf)
            if not ok2: oracle_ok=False
            for a in cases:
                if eval_ir(pf,name,a)!=eval_ir(funcs,name,a): oracle_ok=False
    for rel,nm in [('bad_branch_arity.mlir','branch_arity'),('bad_branch_type.mlir','branch_type')]:
        ok,why=validate(parse_ir(FIX/rel))
        if ok or why!=nm: oracle_ok=False
    checks['oracle_blockargs']=oracle_ok
    o_br,o_brw,o_brc=VC.oracle_cert_fold(VO.parse_file(FIX/'branch.mlir'),claims)
    o_fv,o_fvrw,o_fvc=VC.oracle_cert_fold(VO.parse_file(FIX/'fold_verified.mlir'),claims)
    checks['regression_oracle']=(o_brw==2 and o_fvrw==3)
    # printed regression semantics via python oracle
    reg_ok=True
    for rel,name,cases in [('branch.mlir','branch',[[0]]),('fold_verified.mlir','foldv',[[5]])]:
        p=OUT/(rel.replace('.mlir','')+'.reg.mlir')
        if not p.exists(): reg_ok=False; continue
        pf=VO.parse_file(p); ok,_=VO.validate(pf)
        if not ok: reg_ok=False
        orig=VO.parse_file(FIX/rel)
        for a in cases:
            if VO.eval_ir(pf,name,a)!=VO.eval_ir(orig,name,a): reg_ok=False
    checks['regression_printed']=reg_ok
    checks['no_learning_commands']=all(':meow' not in x and ':waxaccumulate' not in x for x in lines)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0674','timing':{'repl':el},'observed':{'loads':loads,'verifies':verifies,'runs':runs,'folds':folds,'certchecks':cchecks},
         'checks':checks,'pass':ok}
    (OUT/'veir_blockargs_audit.json').write_text(json.dumps(res,indent=2))
    print('VBA runs',len(runs),'folds',folds,'certchecks',cchecks)
    print('VBA checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-BLOCK-ARGS','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
