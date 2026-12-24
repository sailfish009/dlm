#!/usr/bin/env python3
"""G-MARU-DIAG-LEARN: finer Maru evaluation diagnostics + arity perturbations."""
import json, re, subprocess, sys, os
from concurrent.futures import ThreadPoolExecutor
from collections import Counter, defaultdict
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
MARU_ROOT=Path(os.environ.get('MARU_ROOT','/research/maru_v0.0027'))
BARE=MARU_ROOT/'runtime/maru-socket'; BOOT=MARU_ROOT/'src/maru/boot.l'
TRAIN='data/maru_corpus/train_manifest.txt'
OUT=ROOT/'out'; TMP=OUT/'mse_eval_tmp'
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
def collect_subforms(node,out):
    if isinstance(node,list):
        if len(node)==0:
            out.add("()");return
        out.add(render_form(node))
        for x in node[1:]:collect_subforms(x,out)
    else:
        out.add(render_form(node))
def eval_fresh(form,idx):
    TMP.mkdir(parents=True,exist_ok=True)
    path=TMP/f'f_{idx}.l'
    path.write_text(f'(print "@@MSEOR " (onerr "ERR" {form}) "@@\\n")\n')
    try:
        p=subprocess.run([str(BARE),str(BOOT),str(path)],capture_output=True,text=True,timeout=5)
        out=(p.stdout or '')+(p.stderr or '')
        rc=p.returncode
        if rc!=0:
            if 'encode/symbol' in out or 'failed for' in out: return 'err-symbol'
            if rc in (-11,139): return 'err-segv'
            if rc in (-8,136): return 'err-fpe'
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
def eval_forms_parallel(forms):
    with ThreadPoolExecutor(max_workers=16) as ex:
        return list(ex.map(lambda t:eval_fresh(t[1],t[0]),list(enumerate(forms))))
def line_forms(path):
    return [x.strip() for x in path.read_text().splitlines() if x.strip()]
def train_head_majority():
    # independent majority arity per head from train corpus
    counts=defaultdict(Counter)
    for rel in (ROOT/TRAIN).read_text().splitlines():
        if not rel.strip():continue
        for f in parse_forms((ROOT/rel.strip()).read_text(errors='ignore')):
            def walk(n):
                if isinstance(n,list) and n and isinstance(n[0],str):
                    counts[n[0]][len(n)-1]+=1
                    for x in n:walk(x)
            walk(f)
    return {h:c.most_common(1)[0][0] for h,c in counts.items()}
def main():
    OUT.mkdir(exist_ok=True)
    if TMP.exists():
        for p in TMP.glob('*.l'):p.unlink()
    for nm in ['mse_train_forms.txt','mse_held_forms.txt','mse_held_forms_clean.txt',
               'mse_train_obs_forms.txt','mse_train_obs_classes.txt','mse_held_pred.txt',
               'mse_held_pred_load.txt','mse_model_state.l','mse_retracted_state.l',
               'mse_after_reset_forms.txt']:
        p=OUT/nm
        if p.exists():p.unlink()
    gen=run_dlm([':mslreset',f':mslingest {TRAIN}',':msegen 180 out/mse_train_forms.txt',
                 ':msegen 130 out/mse_held_forms.txt',':msestatus'])
    train_forms=line_forms(OUT/'mse_train_forms.txt'); held_raw=line_forms(OUT/'mse_held_forms.txt')
    sub_set=set()
    for s in train_forms:
        fs=parse_forms(s)
        if fs:collect_subforms(fs[0],sub_set)
    train_obs_forms=sorted(sub_set)
    train_obs_classes=eval_forms_parallel(train_obs_forms)
    (OUT/'mse_train_obs_forms.txt').write_text('\n'.join(train_obs_forms)+'\n')
    (OUT/'mse_train_obs_classes.txt').write_text('\n'.join(train_obs_classes)+'\n')
    held_forms=[]
    for s in held_raw:
        fs=parse_forms(s)
        if not fs:continue
        can=render_form(fs[0])
        if can in sub_set:continue
        if can not in held_forms:held_forms.append(can)
    if len(held_forms)<20:
        for s in held_raw:
            fs=parse_forms(s)
            if fs:
                can=render_form(fs[0])
                if can not in held_forms:held_forms.append(can)
    (OUT/'mse_held_forms_clean.txt').write_text('\n'.join(held_forms)+'\n')
    held_classes=eval_forms_parallel(held_forms)
    learned=run_dlm([':mseingest out/mse_train_obs_forms.txt out/mse_train_obs_classes.txt',
                     ':msepredict out/mse_held_forms_clean.txt out/mse_held_pred.txt',
                     ':save out/mse_model_state.l',':msestatus'])
    ing=fields(parse_tag(learned['out'],'mseingest')[0],['rows','observed','features','heads','leaves'])
    st=fields(parse_tag(learned['out'],'msestatus')[0],['observed','features','heads','leaves'])
    load=run_dlm([':load out/mse_model_state.l',':msepredict out/mse_held_forms_clean.txt out/mse_held_pred_load.txt',':msestatus'])
    st_load=fields(parse_tag(load['out'],'msestatus')[0],['observed','features','heads','leaves'])
    leaf_key='true' if 'true' in train_obs_forms else next((f for f in train_obs_forms if not f.startswith('(')),'0')
    retract=run_dlm([':mseingest out/mse_train_obs_forms.txt out/mse_train_obs_classes.txt',
                     f':mseretract {leaf_key}',':msestatus',':save out/mse_retracted_state.l'])
    retr=parse_tag(retract['out'],'mseretract')[0] if parse_tag(retract['out'],'mseretract') else ''
    st_retract=fields(parse_tag(retract['out'],'msestatus')[0],['observed','features','heads','leaves'])
    relload=run_dlm([':load out/mse_retracted_state.l',':msestatus'])
    st_relload=fields(parse_tag(relload['out'],'msestatus')[0],['observed','features','heads','leaves'])
    reset=run_dlm([':mslreset',':msereset',':msestatus',':msegen 2 out/mse_after_reset_forms.txt'])
    st_reset=fields(parse_tag(reset['out'],'msestatus')[0],['observed','features','heads','leaves'])
    gen_reset=parse_tag(reset['out'],'msegen')[0] if parse_tag(reset['out'],'msegen') else ''
    preds=line_forms(OUT/'mse_held_pred.txt'); preds_load=line_forms(OUT/'mse_held_pred_load.txt')
    # baselines
    headc=defaultdict(Counter); glob=Counter()
    for f,c in zip(train_obs_forms,train_obs_classes):
        glob[c]+=1
        fs=parse_forms(f)
        if fs and isinstance(fs[0],list) and fs[0] and isinstance(fs[0][0],str):
            headc[fs[0][0]][c]+=1
    gbest=glob.most_common(1)[0][0] if glob else 'err-exit'
    hbest={h:c.most_common(1)[0][0] for h,c in headc.items()}
    head_base=[]; glob_base=[gbest]*len(held_forms)
    for f in held_forms:
        fs=parse_forms(f); h=fs[0][0] if (fs and isinstance(fs[0],list) and fs[0] and isinstance(fs[0][0],str)) else None
        head_base.append(hbest.get(h,gbest))
    dlm_ok=sum(1 for p,t in zip(preds,held_classes) if p==t)
    head_ok=sum(1 for p,t in zip(head_base,held_classes) if p==t)
    glob_ok=sum(1 for p,t in zip(glob_base,held_classes) if p==t)
    acc=dlm_ok/max(1,len(held_forms)); head_acc=head_ok/max(1,len(held_forms)); glob_acc=glob_ok/max(1,len(held_forms))
    # arity-malformed subset
    hmaj=train_head_majority(); mal_idx=[]
    for i,f in enumerate(held_forms):
        fs=parse_forms(f)
        if fs and isinstance(fs[0],list) and fs[0] and isinstance(fs[0][0],str):
            h=fs[0][0]; ar=len(fs[0])-1
            if h in hmaj and ar!=hmaj[h]: mal_idx.append(i)
    mal_dlm=sum(1 for i in mal_idx if i<len(preds) and preds[i]==held_classes[i])
    mal_head=sum(1 for i in mal_idx if head_base[i]==held_classes[i])
    # error-cause coverage
    err_classes=sorted({c for c in held_classes if c.startswith('err-')})
    malformed_present=len(mal_idx)>0
    disjoint=len(set(held_forms)&sub_set)==0
    checks={
      'all_rc0':all(r['rc']==0 for r in (gen,learned,load,retract,relload,reset)),
      'generation_ok':len(train_forms)>=50 and len(held_forms)>=20,
      'ingest_ok':ing.get('rows',0)>0 and ing.get('observed',0)==len(train_obs_forms) and ing.get('features',0)>0,
      'prediction_count':len(preds)==len(held_forms) and len(preds)==len(held_classes),
      'beats_head_baseline':dlm_ok>head_ok,
      'beats_global_baseline':dlm_ok>glob_ok,
      'error_causes_present':len(err_classes)>=2,
      'malformed_present':malformed_present,
      'save_load_predictions':preds==preds_load,
      'save_load_status':all(st_load.get(k)==st.get(k) for k in ('observed','features','heads','leaves')),
      'retract_changes':('status retracted' in retr) and st_retract.get('observed',999)<st.get('observed',0),
      'retract_persists':all(st_relload.get(k)==st_retract.get(k) for k in ('observed','features','heads','leaves')),
      'reset_abstains':st_reset.get('observed')==0 and ('status abstain' in gen_reset and 'no-model' in gen_reset),
      'held_disjoint_train_obs':disjoint,
    }
    ok=all(checks.values())
    res={'train_forms':len(train_forms),'train_obs':len(train_obs_forms),'held_forms':len(held_forms),
         'held_classes':dict(Counter(held_classes)),'error_classes':err_classes,
         'malformed_held':len(mal_idx),'malformed_dlm_correct':mal_dlm,'malformed_head_correct':mal_head,
         'ingest':ing,'status':st,'accuracy':acc,'dlm_correct':dlm_ok,
         'head_baseline':head_acc,'head_correct':head_ok,'global_baseline':glob_acc,'global_correct':glob_ok,
         'leaf_retracted':leaf_key,'retract_status':retr,'retract_after':st_retract,
         'predictions':list(zip(held_forms,preds,held_classes)),'checks':checks,'pass':ok}
    (OUT/'maru_diag_learn_bench.json').write_text(json.dumps(res,indent=2))
    print('DIAG train forms/obs',len(train_forms),len(train_obs_forms),'held',len(held_forms),'classes',dict(Counter(held_classes)))
    print('DIAG accuracy',round(acc,3),dlm_ok,'head',round(head_acc,3),head_ok,'global',round(glob_acc,3),glob_ok)
    print('DIAG err_classes',err_classes,'malformed',len(mal_idx),'mal_dlm',mal_dlm,'mal_head',mal_head)
    print('DIAG ingest',ing,'status',st,'retract',st_retract,'reset',st_reset)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-MARU-DIAG-LEARN','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
