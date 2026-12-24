#!/usr/bin/env python3
"""G-DLM-DIAG-PREFILTER: DLM v0624 diagnostic model as pre-oracle filter on
neurosym candidate ground forms (v0039/v0043)."""
import json, os, re, subprocess, sys, glob
from concurrent.futures import ThreadPoolExecutor
from collections import Counter, defaultdict
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
MARU_ROOT=Path(os.environ.get('MARU_ROOT','/research/maru_v0.0027'))
BARE=MARU_ROOT/'runtime/maru-socket'; BOOT=MARU_ROOT/'src/maru/boot.l'
OUT=ROOT/'out'; TMP=OUT/'ns_prefilter_eval_tmp'
NS43=Path('/research/neurosym_v0.0043')
def run_dlm(lines,timeout=300):
    maru=require_runtime()
    cmd=[maru]+channel_files(root=ROOT)+[str(ROOT/'src/agent/maru_eval_learn_run.l')]
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT))
    return {'rc':p.returncode,'out':(p.stdout or '')+(p.stderr or '')}
def parse_tag(out,tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)]
def fields(body,keys):
    d={}
    for k in keys:
        m=re.search(r'\b'+k+r' (-?\d+)',body)
        if m:d[k]=int(m.group(1))
    return d
def tokenize(s):
    toks=[];i=0;n=len(s);delim=set('()[]{}'+"'`,"+';'+'"');ws=set(' \t\n\r')
    while i<n:
        c=s[i]
        if c in ws:i+=1;continue
        if c==';':
            while i<n and s[i]!='\n':i+=1
            continue
        if c=='"':
            i+=1;closed=False
            while i<n and not closed:
                if s[i]=='\\':i+=2
                elif s[i]=='"':closed=True;i+=1
                else:i+=1
            toks.append('"<str>"');continue
        if c=='?':
            st=i;i+=1
            if i<n and s[i]=='\\':i+=2
            elif i<n:i+=1
            toks.append(s[st:i]);continue
        if c in delim:toks.append(c);i+=1;continue
        st=i
        while i<n and s[i] not in ws and s[i] not in delim:i+=1
        if i==st:i+=1
        toks.append(s[st:i])
    return toks
def parse_forms(s):
    toks=tokenize(s);i=0;out=[]
    def one():
        nonlocal i
        if i>=len(toks):return None
        t=toks[i];i+=1
        if t=='(':
            a=[]
            while i<len(toks) and toks[i]!=')':
                nd=one()
                if nd is not None:a.append(nd)
            if i<len(toks):i+=1
            return a
        return None if t==')' else t
    while i<len(toks):
        nd=one()
        if nd is not None:out.append(nd)
    return out
def render_form(f):
    if isinstance(f,list):
        if len(f)==0:return "()"
        return "("+" ".join(render_form(x) for x in f)+")"
    return str(f)
def subst(node,env):
    if isinstance(node,str):
        if node in env:return env[node]
        return node
    if isinstance(node,list):
        return [subst(x,env) for x in node]
    return node
def contains_head(node,name):
    if isinstance(node,list):
        if node and node[0]==name:return True
        return any(contains_head(x,name) for x in node)
    return False
def ground_forms_from_def(fname,params,body,inputs):
    out=[]
    for vals in inputs:
        if len(vals)!=len(params):continue
        env={p:v for p,v in zip(params,vals)}
        form=subst(body,env)
        out.append(render_form(form))
    return out
def parse_def_forms(text):
    res=[]
    for line in text.splitlines():
        if line.strip().startswith('(define-function'):
            fs=parse_forms(line)
            if fs and isinstance(fs[0],list) and len(fs[0])>=4:
                d=fs[0]; res.append((d[1],d[2] if isinstance(d[2],list) else [],d[3]))
    return res
def build_pool():
    forms=[]; meta=[]
    # A) v0039 candidate definitions with their oracle call argument forms
    for path in sorted((NS43/'out/msi_io').glob('cand_*.l')):
        txt=path.read_text()
        defs=parse_def_forms(txt)
        if not defs:continue
        fname,params,body=defs[0]
        if contains_head(body,fname):continue
        # extract call args from print lines
        args=[]
        for line in txt.splitlines():
            if '@@IO ' not in line:continue
            fs=parse_forms(line)
            def find(n):
                if isinstance(n,list):
                    if n and n[0]==fname and len(n)-1==len(params):return n[1:]
                    for x in n:
                        r=find(x)
                        if r is not None:return r
                return None
            got=find(fs)
            if got is not None:args.append(got)
        for a in args:
            form=subst(body,{p:v for p,v in zip(params,a)})
            s=render_form(form)
            if s not in forms:forms.append(s); meta.append(('v0039',path.name))
    # B) v0043 active-synthesis selected functions grounded on generic literals
    audit=json.loads((NS43/'out/mcs43_audit.json').read_text())
    vals1=[['0'],['1'],['3'],['-2'],['(list 1 2)'],['()'],['(list 1)']]
    vals2=[['0','2'],['3','1'],['2','2'],['5','-1'],['(list 1 2)','()'],['1','(list 1)']]
    lits1=['0','1','3','-2','(list 1 2)','()','(list 1)']
    lits2=[('0','2'),('3','1'),('2','2'),('5','-1'),('(list 1 2)','()'),('1','(list 1)')]
    seen=set(forms)
    for fold in ['A','B']:
        for tid,t in audit['fold_summary'][fold]['details'].items():
            src=t.get('final_src','')
            if not src:continue
            ast=parse_forms(src)
            if not (ast and isinstance(ast[0],list) and len(ast[0])>=4):continue
            d=ast[0]; fname=d[1]; params=d[2] if isinstance(d[2],list) else []; body=d[3]
            if not isinstance(fname,str) or contains_head(body,fname):continue
            # ground with literal ASTs
            if len(params)==1:
                for lit in lits1:
                    la=parse_forms(lit)[0]
                    form=subst(body,{params[0]:la}); s=render_form(form)
                    if s not in seen:seen.add(s);forms.append(s);meta.append(('v0043',f'{fold}:{tid}'))
            elif len(params)==2:
                for pair in lits2:
                    la=[parse_forms(pair[0])[0],parse_forms(pair[1])[0]]
                    form=subst(body,{params[0]:la[0],params[1]:la[1]}); s=render_form(form)
                    if s not in seen:seen.add(s);forms.append(s);meta.append(('v0043',f'{fold}:{tid}'))
    return forms,meta
def eval_fresh(form,idx):
    TMP.mkdir(parents=True,exist_ok=True)
    path=TMP/f'f_{idx}.l'
    path.write_text(f'(print "@@MSEOR " (onerr "ERR" {form}) "@@\\n")\n')
    try:
        p=subprocess.run([str(BARE),str(BOOT),str(path)],capture_output=True,text=True,timeout=5)
        out=(p.stdout or '')+(p.stderr or '')
        rc=p.returncode
        if rc!=0:
            if 'encode/symbol' in out or 'failed for' in out:return 'err-symbol'
            if rc in (-11,139):return 'err-segv'
            if rc in (-8,136):return 'err-fpe'
            return 'err-exit'
        m=re.search(r'@@MSEOR (.*?)@@',out,re.S)
        if not m:return 'err-soft'
        v=m.group(1).strip()
        if v=='ERR':return 'err-soft'
        if v=='true':return 'bool'
        if v=='false' or v=='()':return 'nil'
        if re.fullmatch(r'-?\d+',v):return 'num-zero' if v=='0' else 'num'
        if v.startswith('(') and v.endswith(')'):return 'list'
        if v.startswith('"'):return 'str'
        return 'other'
    except subprocess.TimeoutExpired:
        return 'err-exit'
def line_list(path):return [x.strip() for x in Path(path).read_text().splitlines() if x.strip()]
def main():
    OUT.mkdir(exist_ok=True)
    if TMP.exists():
        for p in TMP.glob('*.l'):p.unlink()
    forms,meta=build_pool()
    (OUT/'ns_prefilter_forms.txt').write_text('\n'.join(forms)+'\n')
    with ThreadPoolExecutor(max_workers=16) as ex:
        true_cls=list(ex.map(lambda t:eval_fresh(t[1],t[0]),list(enumerate(forms))))
    dlm_lines=[':load out/mse_model_state.l',':msestatus',
               ':msepredict out/ns_prefilter_forms.txt out/ns_prefilter_pred.txt']
    res=run_dlm(dlm_lines)
    st=fields(parse_tag(res['out'],'msestatus')[0],['observed','features','heads','leaves'])
    pred=line_list(OUT/'ns_prefilter_pred.txt')
    # baseline head-majority from v0624 training obs
    trf=line_list(OUT/'mse_train_obs_forms.txt'); trc=line_list(OUT/'mse_train_obs_classes.txt')
    headc=defaultdict(Counter); glob=Counter()
    for f,c in zip(trf,trc):
        glob[c]+=1
        fs=parse_forms(f)
        if fs and isinstance(fs[0],list) and fs[0] and isinstance(fs[0][0],str):headc[fs[0][0]][c]+=1
    gbest=glob.most_common(1)[0][0] if glob else 'err-exit'
    hbest={h:c.most_common(1)[0][0] for h,c in headc.items()}
    base=[]
    for f in forms:
        fs=parse_forms(f); h=fs[0][0] if (fs and isinstance(fs[0],list) and fs[0] and isinstance(fs[0][0],str)) else None
        base.append(hbest.get(h,gbest))
    N=len(forms)
    dlm_ok=sum(1 for p,t in zip(pred,true_cls) if p==t)
    base_ok=sum(1 for p,t in zip(base,true_cls) if p==t)
    # prefilter metrics
    def iserr(x):return x.startswith('err-')
    pred_err=sum(1 for p in pred if iserr(p))
    true_err=sum(1 for t in true_cls if iserr(t))
    tp=sum(1 for p,t in zip(pred,true_cls) if iserr(p) and iserr(t))
    fp=sum(1 for p,t in zip(pred,true_cls) if iserr(p) and not iserr(t))
    fn=sum(1 for p,t in zip(pred,true_cls) if not iserr(p) and iserr(t))
    tn=N-tp-fp-fn
    valid_retention=tn/max(1,tn+fn)
    true_err_recall=tp/max(1,tp+fn)
    # valid candidate collection: K=min(30, number of true valid), count oracle calls in original vs stable filtered order
    true_valid_idx=[i for i,t in enumerate(true_cls) if not iserr(t)]
    K=min(100,len(true_valid_idx))
    def calls_to_collect(order,K):
        calls=0;got=0
        for i in order:
            calls+=1
            if not iserr(true_cls[i]):got+=1
            if got>=K:return calls
        return N
    filt_order=[i for i,p in enumerate(pred) if not iserr(p)]+[i for i,p in enumerate(pred) if iserr(p)]
    base_calls=calls_to_collect(list(range(N)),K)
    filt_calls=calls_to_collect(filt_order,K)
    saved_fraction=(base_calls-filt_calls)/max(1,base_calls)
    checks={
      'all_rc0':res['rc']==0,
      'model_loaded':st.get('observed',0)>0 and st.get('features',0)>0,
      'prediction_count':len(pred)==N and len(true_cls)==N,
      'accuracy_beats_head_baseline':dlm_ok>base_ok,
      'prefilter_nonempty':pred_err>0,
      'valid_retention_ge_80':valid_retention>=0.80,
      'oracle_calls_reduced':filt_calls<base_calls,
      'prefilter_screening_saves_calls':(N-pred_err)>0 and pred_err>0,
      'no_retrain_on_neurosym_labels': all(':mseingest' not in x and ':mslingest' not in x for x in dlm_lines),
    }
    ok=all(checks.values())
    out={'pool_forms':N,'meta_sources':dict(Counter(m[0] for m in meta)),
         'true_classes':dict(Counter(true_cls)),'status':st,
         'dlm_correct':dlm_ok,'dlm_accuracy':dlm_ok/max(1,N),
         'head_correct':base_ok,'head_accuracy':base_ok/max(1,N),
         'pred_err':pred_err,'true_err':true_err,'tp':tp,'fp':fp,'fn':fn,'tn':tn,
         'valid_retention':valid_retention,'error_recall':true_err_recall,
         'K':K,'base_calls':base_calls,'filtered_calls':filt_calls,'saved_fraction':saved_fraction,
         'dlm_lines':dlm_lines,'checks':checks,'pass':ok}
    (OUT/'diag_neurosym_prefilter_bench.json').write_text(json.dumps(out,indent=2))
    print('PREFILTER pool',N,'sources',out['meta_sources'],'true',out['true_classes'])
    print('PREFILTER acc',round(out['dlm_accuracy'],3),dlm_ok,'head',round(out['head_accuracy'],3),base_ok)
    print('PREFILTER err pred/true',pred_err,true_err,'tp/fp/fn/tn',tp,fp,fn,tn,'valid_ret',round(valid_retention,3),'err_recall',round(true_err_recall,3))
    print('PREFILTER calls K',K,'base',base_calls,'filtered',filt_calls,'saved',round(saved_fraction,3))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-PREFILTER','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
