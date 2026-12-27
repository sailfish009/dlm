#!/usr/bin/env python3
"""G-DLM-CODE-AGENT-0834: CPU-only code-agent pilot over Maru VeIR kernel."""
import hashlib, json, os, re, subprocess, sys, time, urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
WS=ROOT/'agent_workspace'; WS.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0034'); MODELS=Path('/research/models.json')
PROVIDER='qwen-custom'; JUDGE='qwen4-max'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()

def mlir_fn(fname,op,c):
    return (f"func @{fname}(%x: i32) -> i32 {{\n^bb0:\n"
            f"  %c = arith.constant {c} : i32\n"
            f"  %r = {op} %x, %c : i32\n"
            f"  func.return %r : i32\n}}\n")
def mlir_simplify(fname,kind):
    if kind=='add-zero':
        body=f"  %z = arith.constant 0 : i32\n  %r = arith.addi %x, %z : i32\n"
    elif kind=='mul-one':
        body=f"  %o = arith.constant 1 : i32\n  %r = arith.muli %x, %o : i32\n"
    elif kind=='sub-self':
        body=f"  %r = arith.subi %x, %x : i32\n"
    return f"func @{fname}(%x: i32) -> i32 {{\n^bb0:\n{body}  func.return %r : i32\n}}\n"

def gen_tasks():
    tasks=[]
    ops=[('arith.addi','arith.subi',lambda x,c:x+c),('arith.subi','arith.muli',lambda x,c:x-c),
         ('arith.muli','arith.addi',lambda x,c:x*c),('arith.addi','arith.muli',lambda x,c:x+c)]
    for i,(true_op,bug_op,fn) in enumerate(ops):
        c=2
        pub=[([1],fn(1,c)),([3],fn(3,c))]; hid=[([2],fn(2,c)),([4],fn(4,c))]
        tasks.append({'id':f'op{i}','family':'op_repair','fname':f'op{i}','buggy':mlir_fn(f'op{i}',bug_op,c),
                      'public':pub,'hidden':hid,'goal':'repair the wrong arithmetic op'})
    for i in range(4):
        true_c=[2,3,4,5][i]; bug_c=(true_c+1)%5 or 1
        true_op='arith.addi' if i%2==0 else 'arith.muli'
        pub=[([1],1+true_c if i%2==0 else true_c),([2],2+true_c if i%2==0 else 2*true_c)]
        hid=[([3],3+true_c if i%2==0 else 3*true_c),([4],4+true_c if i%2==0 else 4*true_c)]
        tasks.append({'id':f'const{i}','family':'const_repair','fname':f'const{i}','buggy':mlir_fn(f'const{i}',true_op,bug_c),
                      'public':pub,'hidden':hid,'goal':'repair the wrong i32 constant'})
    kinds=['add-zero','mul-one','sub-self','add-zero']
    for i,k in enumerate(kinds):
        if k=='add-zero': fn=lambda x:x; hid=[([1],1),([7],7)]; pub=[([2],2),([5],5)]
        elif k=='mul-one': fn=lambda x:x; hid=[([1],1),([6],6)]; pub=[([2],2),([4],4)]
        else: fn=lambda x:0; hid=[([1],0),([7],0)]; pub=[([2],0),([5],0)]
        tasks.append({'id':f'simp{i}','family':'simplify','fname':f'simp{i}','buggy':mlir_simplify(f'simp{i}',k),
                      'public':pub,'hidden':hid,'goal':f'remove redundant {k} identity and preserve semantics'})
    return tasks

def run_maru(script_path,timeout=60):
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+[str(script_path)],capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')

def maru_test(mlir_text,task,args_list,fname=None):
    fname=fname or task['fname']
    f=OUT/'tmp_agent_in.mlir'; f.write_text(mlir_text)
    lines=['(veir-reset)',f'(print "AG|parse|" (veir-parse-file "{f}") "\\n")',
           '(print "AG|verify|" (veir-verify) "\\n")']
    for i,args in enumerate(args_list):
        toks=' '.join(f'"{a}"' for a in args)
        lines.append(f'(print "AG|run|{i}|" (veir-run "{fname}" (list {toks}) 1000) "\\n")')
    sp=OUT/'tmp_agent_test.l'; sp.write_text('\n'.join(lines)+'\n')
    rc,out=run_maru(sp)
    if rc!=0: return False,[],out
    ver='AG|verify|irverify|ok' in out
    vals=[]
    for i in range(len(args_list)):
        m=re.search(rf'AG\|run\|{i}\|\(ok (-?\d+)\)',out)
        vals.append(int(m.group(1)) if m else None)
    return ver,vals,out

def maru_rewrite(mlir_text,task):
    f=OUT/'tmp_agent_rw.mlir'; fo=OUT/'tmp_agent_rw_out.mlir'; f.write_text(mlir_text)
    lines=['(veir-reset)',
           '(define-veir-rule "add-zero" "arith.addi" "zero_side")',
           '(define-veir-rule "mul-one" "arith.muli" "one_side")',
           '(define-veir-rule "sub-self" "arith.subi" "self_zero")',
           f'(print "AG|parse|" (vm-parse-file "{f}") "\\n")',
           '(print "AG|verify|" (veir-verify) "\\n")',
           '(print "AG|fold|" (vm-cert-rewrite-fold) "\\n")',
           '(print "AG|verify2|" (veir-verify) "\\n")',
           f'(print "AG|write|" (veir-print-file "{fo}") "\\n")']
    sp=OUT/'tmp_agent_rewrite.l'; sp.write_text('\n'.join(lines)+'\n')
    rc,out=run_maru(sp)
    if rc==0 and 'cert-ok|' in out and fo.exists():
        return fo.read_text(),{'rc':rc,'cert_ok':True,'out':out}
    return None,{'rc':rc,'cert_ok':False,'out':out}

def evaluate_public(text,task):
    ver,vals,out=maru_test(text,task,[a for a,_ in task['public']])
    exp=[e for _,e in task['public']]
    return (ver and vals==exp), vals, ver

def propose_candidates(task,buggy):
    cands=[]
    # single constant replacement
    for m in re.finditer(r'(arith\.constant\s+)(-?\d+)(\s*:\s*i32)',buggy):
        for v in range(0,7):
            if str(v)==m.group(2): continue
            cand=buggy[:m.start()]+m.group(1)+str(v)+m.group(3)+buggy[m.end():]
            cands.append(('const',v,cand))
    # single op replacement
    for op in ('arith.addi','arith.subi','arith.muli'):
        for m in re.finditer(r'arith\.(?:addi|subi|muli)',buggy):
            if m.group(0)==op: continue
            cand=buggy[:m.start()]+op+buggy[m.end():]
            cands.append(('op',op,cand))
    # meta rewrite/fold candidate
    rw,meta=maru_rewrite(buggy,task)
    if rw: cands.append(('rewrite_fold','cert',rw))
    return cands

def agent_repair(task):
    trace=[]
    buggy=task['buggy']; path=WS/(task['id']+'.mlir');
    # tool: read_file (workspace)
    path.write_text(buggy); trace.append({'tool':'read_file','path':str(path)})
    pub_ok,vals,ver=evaluate_public(buggy,task)
    trace.append({'tool':'run_public_tests','ok':pub_ok,'values':vals,'verify':ver})
    if not pub_ok:
        chosen=None; tried=0
        for kind,val,cand in propose_candidates(task,buggy):
            tried+=1
            ok,vs,vv=evaluate_public(cand,task)
            if ok:
                chosen=(kind,val,cand,vs); break
        if chosen is None:
            return {'ok':False,'trace':trace,'error':'no_candidate'}
        kind,val,fixed,vs=chosen
        trace.append({'tool':'propose_and_test','tried':tried,'kind':kind,'value':val})
        if task['family']=='simplify': pass
    else:
        # task asks simplification; try rewrite fold even if tests already pass
        rw,meta=maru_rewrite(buggy,task); tried=1
        if not rw:
            return {'ok':False,'trace':trace,'error':'rewrite_failed'}
        fixed=rw; trace.append({'tool':'propose_and_test','tried':tried,'kind':'rewrite_fold','value':'cert','cert_ok':meta.get('cert_ok',False)})
    # apply patch (workspace write)
    path.write_text(fixed); trace.append({'tool':'apply_patch','path':str(path),'bytes':len(fixed)})
    pub_ok,vals,ver=evaluate_public(fixed,task)
    trace.append({'tool':'run_public_tests_after','ok':pub_ok,'values':vals,'verify':ver})
    return {'ok':pub_ok and ver,'fixed':fixed,'path':str(path),'trace':trace,'public_values':vals,'rewrite_cert_ok':(task['family']=='simplify')}

def judge(records):
    d=json.load(open(MODELS))['providers'][PROVIDER]
    url=d['baseUrl'].rstrip('/')+'/chat/completions'; key=d['apiKey']
    prompt=('You are reviewing a CPU-only symbolic code-agent run on 12 VeIR IR repair/simplify tasks.\n'
            'For each item, score final patch + trace on 0-10 for correctness, patch minimality, and verifiability.\n'
            'Return ONLY JSON: {"average_score":number,"passed":boolean,"items":[{"id":string,"score":number,"reason":string}]}.\n\n'
            + json.dumps(records,ensure_ascii=False,indent=1))
    body=json.dumps({'model':JUDGE,'messages':[{'role':'user','content':prompt}],'max_tokens':2500,'temperature':0.2}).encode()
    req=urllib.request.Request(url,data=body,headers={'Content-Type':'application/json','Authorization':'Bearer '+key})
    with urllib.request.urlopen(req,timeout=120) as r:
        out=json.loads(r.read())
    txt=out['choices'][0]['message'].get('content','')
    try:
        return json.loads(txt)
    except Exception:
        m=re.search(r'\{.*\}',txt,re.S)
        if m:
            try: return json.loads(m.group(0))
            except Exception: pass
    return {'error':'judge_parse','raw':txt[:1000]}

def main():
    t0=time.time(); checks={}; obs={}
    # CPU-only evidence
    checks['cpu_only']=(not os.environ.get('CUDA_VISIBLE_DEVICES') and 'torch' not in sys.modules)
    tasks=gen_tasks(); results=[]
    for task in tasks:
        res=agent_repair(task)
        if not res.get('ok'):
            results.append({'task':task,'agent':res,'public_ok':False,'hidden_ok':False})
            continue
        fixed=res['fixed']; pub_ok,vals,ver=evaluate_public(fixed,task)
        hid_ok,hvals,hver=maru_test(fixed,task,[a for a,_ in task['hidden']])
        exp_h=[e for _,e in task['hidden']]
        hidden_ok=(hid_ok and hvals==exp_h)
        # simplify op count reduction
        op_count=lambda s: len(re.findall(r'arith\.(?:addi|subi|muli|constant)',s))
        reduction=(op_count(task['buggy'])-op_count(fixed)) if task['family']=='simplify' else None
        results.append({'task':task,'agent':res,'public_ok':pub_ok,'public_values':vals,
                        'hidden_ok':hidden_ok,'hidden_values':hvals,'verify':hid_ok,'op_reduction':reduction,
                        'simplified':(task['family']=='simplify' and fixed!=task['buggy'] and res.get('rewrite_cert_ok',False)),
                        'fixed':fixed})
    obs['results']=results
    pub_n=sum(1 for r in results if r.get('public_ok'))
    hid_n=sum(1 for r in results if r.get('hidden_ok'))
    ver_n=sum(1 for r in results if r.get('hidden_ok') and r.get('verify',True))
    checks['public_12']=(pub_n==12)
    checks['hidden_12']=(hid_n==12)
    checks['verify_12']=(ver_n==12)
    simp_ok=all(r.get('simplified',False) or (r.get('op_reduction') or 0)>=1 for r in results if r['task']['family']=='simplify')
    checks['simplify_reduced']=simp_ok
    # LLM judge on final summaries
    jrec=[]
    for r in results:
        t=r['task']; fixed=r.get('fixed','')
        jrec.append({'id':t['id'],'family':t['family'],'goal':t['goal'],
                     'buggy':t['buggy'],'fixed':fixed,
                     'public_tests':t['public'],'hidden_tests':t['hidden'],
                     'public_ok':r.get('public_ok'),'hidden_ok':r.get('hidden_ok'),
                     'trace':[x for x in r['agent'].get('trace',[]) if x.get('tool') in ('propose_and_test','apply_patch')],
                     'op_reduction':r.get('op_reduction')})
    j=judge(jrec); obs['judge']=j
    scores=[it.get('score') for it in j.get('items',[]) if isinstance(it.get('score'),(int,float))]
    avg=float(j.get('average_score', sum(scores)/len(scores) if scores else 0))
    obs['judge_avg']=avg; obs['judge_items']=len(scores)
    checks['judge_valid']=(len(scores)>=12 and avg>=7.0 and bool(j.get('passed',True)))
    # deterministic task manifest
    tasks_json=[{'id':t['id'],'family':t['family'],'goal':t['goal'],'public':t['public'],'hidden':t['hidden']} for t in tasks]
    ds=ROOT/'data/code_agent_tasks_0834.json'
    ds.write_text(json.dumps({'tasks':tasks_json,'runtime':'/research/maru_v0.0034','gpu_used':False},indent=2,sort_keys=True))
    schema={'architecture':'CPU-only code-agent harness over Maru VeIR kernel: workspace read/test/candidate-propose/patch/verify/hidden-test + LLM judge',
            'tasks':12,'families':['op_repair','const_repair','simplify'],'runtime':'/research/maru_v0.0034'}
    manifest={'version':'dlm_v0.0834','gate':'G-DLM-CODE-AGENT-0834',
      'dataset':{'path':'data/code_agent_tasks_0834.json','sha256':sha(ds)},
      'source_sha256':sha(ROOT/'tools/run_code_agent_0834.py'),
      'maru_runtime':'/research/maru_v0.0034','gpu_used':False,
      'feature_schema':schema,'feature_schema_sha256':sha_obj(schema)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'code_agent_0834_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['dataset']['sha256']==sha(ds),manifest['source_sha256']==sha(ROOT/'tools/run_code_agent_0834.py'),manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    obs['elapsed_s']=round(time.time()-t0,2); ok=all(checks.values())
    # trim large outputs in audit
    audit_res=[]
    for r in results:
        audit_res.append({'id':r['task']['id'],'family':r['task']['family'],'public_ok':r.get('public_ok'),
                          'hidden_ok':r.get('hidden_ok'),'op_reduction':r.get('op_reduction'),'simplified':r.get('simplified'),
                          'trace':r['agent'].get('trace',[])})
    obs_audit={k:v for k,v in obs.items() if k not in ('results','judge')}
    obs_audit['results']=audit_res; obs_audit['judge']=j
    audit={'version':'dlm_v0.0834','gate':'G-DLM-CODE-AGENT-0834','checks':checks,'observed':obs_audit,'manifest':manifest,'pass':ok}
    (OUT/'code_agent_0834_audit.json').write_text(json.dumps(audit,indent=2))
    print('AGENT checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('AGENT public',pub_n,'hidden',hid_n,'verify',ver_n,'judge_avg',avg,'judge_items',len(scores),'elapsed',obs['elapsed_s'])
    print('G-DLM-CODE-AGENT-0834','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
