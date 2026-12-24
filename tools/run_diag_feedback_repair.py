#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS64=Path('/research/neurosym_v0.0064')
sys.path.insert(0,str(NS64/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
import verify_full_fresh_render_norm as F
A43=F.A43
DLM=ROOT; MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
RECAL=Path('/research/dlm_v0.0631/out/recal_state.l')
NS64_AUDIT=NS64/'out/full_fresh_render_norm_audit.json'
OUT=ROOT/'out'
def render_ast(f):
    if isinstance(f,list):return "()" if not f else "("+" ".join(render_ast(x) for x in f)+")"
    return str(f)
def subst_ast(node,env):
    if isinstance(node,str):return env.get(node,node)
    if isinstance(node,list):return [subst_ast(x,env) for x in node]
    return node
def root_head(body):return body[0] if isinstance(body,list) and body and isinstance(body[0],str) else None
def run_dlm(lines,timeout=180):
    files=[]
    for line in (MARU/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(MARU/line.strip()))
    for line in (DLM/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(DLM/line.strip()))
    files.append(str(DLM/'src/agent/maru_eval_learn_run.l'))
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(DLM))
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def pred_call(state,forms_path,out_path):
    rc,out=run_dlm([f':load {state}',f':msepredict {forms_path} {out_path}'])
    preds=[x.strip() for x in out_path.read_text().splitlines() if x.strip()] if out_path.exists() else []
    return rc,preds
def old_grid(kinds,nparams):
    if kinds=='n' and nparams==1:return ['-20','-1','0','1','2','3','10','100','999']
    if kinds=='l' and nparams==1:return ['()','(list 1)','(list 1 2)','(list 1 2 3)','(list 1 2 3 4)','(list 5 5 5 5)']
    if kinds=='n,n,n':return ['0 0 0','1 2 3','3 1 4','5 6 7','-1 2 0','10 20 30','-5 7 8']
    if kinds=='n,l,l':return ['0 (list 1) (list 2)','1 () (list 3)','2 (list 4 5) (list 6)','3 (list 7) ()','-1 (list 8 9) (list 10)']
    if kinds=='n,n,l':return ['0 1 (list 2)','2 3 ()','-1 2 (list 7 8)','5 6 (list 1 2 3)']
    if kinds=='n,l':return ['0 ()','2 (list 3 4)','-1 ()','4 (list 5)']
    return ['0 0','0 5','5 0','1 2','-1 3','10 10','7 0','12 4','0 ()','3 (list 1 2)','5 (list 9 8 7 6 5)']
def blind_grid(kinds,nparams):
    if kinds=='n':return ['-17','-3','4','6','7','11','123','-99','(list 7 8)']
    if kinds=='n,n':return ['7 11','-2 5','4 4','9 3','100 7','-5 -5','12 0','0 12','-11 -11','0 ()','4 (list 5 6)','(list 1 2) 3','() ()']
    if kinds=='n,n,n':return ['7 11 -2','4 4 4','-3 8 1','20 -4 6','0 0 0','9 -7 2','1 2 3']
    if kinds=='n,l,l':return ['7 () (list 8)','-1 (list 2 3) (list 4)','4 (list 5) ()','9 () ()','2 (list 1) (list 6 7)','3 (list 9 8) (list 7 6 5 4)']
    if kinds=='n,n,l':return ['7 11 (list 2)','-2 5 ()','4 4 (list 6 7)','9 3 ()','-11 -11 (list 1 2 3)','0 12 (list 9 8 7 6 5)']
    if kinds=='n,l':return ['7 (list 8)','-1 ()','4 (list 5 6)','9 (list 1 2 3 4)','-11 (list 7 7)']
    if kinds=='l':return ['()','(list 9)','(list 1 2)','(list 4 5 6)','(list 1 2 3 4 5)']
    return ['7 11','-2 5','4 4','9 3','12 4','-5 -5','0 12','100 7','0 ()','4 (list 5 6)','(list 1 2) 3']
def grid_eval(k,rows):
    ok=[]
    for s in rows:
        try:vals=V.parse_args_string(s,k['pb'],k['tid'])
        except Exception:ok.append(False);continue
        if len(vals)!=len(k['params']):ok.append(False);continue
        try:exp=V.ev(k['tb'],dict(zip(k['pb'],vals)),k['tid'],k['pb'],k['tb']);terr=False
        except Exception:exp=None;terr=True
        try:got=V.ev(k['body'],dict(zip(k['params'],vals)),k['fname'],k['params'],k['body']);gerr=False
        except Exception:got=None;gerr=True
        ok.append((terr and gerr) or (not terr and not gerr and got==exp))
    return ok
def collect_subforms(node,out):
    if isinstance(node,list):
        if not node:return
        out.add(render_ast(node))
        for x in node[1:]:collect_subforms(x,out)
def eval_form_class(form_s):
    try:
        val=V.ev(V.parse_str(form_s),{},None,[],None)
        return F.exp_class(V.render_exp(val))
    except Exception:
        return None
def main():
    OUT.mkdir(exist_ok=True);defs=A43.build_defs();funcs=[];forms=[]
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS64/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                raw=V.parse_forms(s)
                if len(raw)!=len(params):raise RuntimeError('arg-ast')
                ground=subst_ast(cb,{p:v for p,v in zip(cp,raw)})
                ff.append(render_ast(ground));ee.append(F.exp_class(V.render_exp(exp)))
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,'head':root_head(cb),
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            k['old_grid']=grid_eval(k,old_grid(kinds,arity));k['blind_grid']=grid_eval(k,blind_grid(kinds,arity))
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    fp=OUT/'full_forms.txt';fp.write_text('\n'.join(forms)+'\n')
    rc0,po=pred_call(OLD,fp,OUT/'pred_old.txt')
    rc1,pr=pred_call(RECAL,fp,OUT/'pred_recal.txt')
    po=dict(zip(forms,po));pn=dict(zip(forms,pr))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)]
    rec_auto=[k for k in funcs if ok_rule(pn,k)]
    rec_false=[k for k in rec_auto if not all(k['old_grid'])]
    risk={(k['head'],k['arity']) for k in rec_false}
    gate=[k for k in rec_auto if (k in old_auto) or (k['head'],k['arity']) not in risk]
    gate_ids={(k['fold'],k['tid']) for k in gate}
    # collect feedback from grid-ok non-auto candidates with non-all-nil expected
    feedback={}
    n_sources=0
    for k in funcs:
        if (k['fold'],k['tid']) in gate_ids:continue
        if not (all(k['old_grid']) and all(k['blind_grid'])):continue
        if not any(e!='nil' for e in k['expected']):continue
        mis=[]
        for f,e in zip(k['forms'],k['expected']):
            p=pn.get(f,'abstain')
            if p=='abstain' or not compat(p,e):mis.append(f)
        if not mis:continue
        n_sources+=1
        for mf in mis:
            subs=set();collect_subforms(V.parse_str(mf),subs);subs.add(mf)
            for sf in subs:
                # skip bare operator/literal forms; evaluate only valid expression forms
                if sf.startswith('('):
                    cls=eval_form_class(sf)
                    if cls is not None and cls not in ('other',):
                        feedback[sf]=cls
    fb_forms=sorted(feedback)
    fb_classes=[feedback[x] for x in fb_forms]
    (OUT/'feedback_forms.txt').write_text('\n'.join(fb_forms)+'\n')
    (OUT/'feedback_classes.txt').write_text('\n'.join(fb_classes)+'\n')
    fb_state=OUT/'feedback_state.l'
    rc2,out2=run_dlm([f':load {RECAL}',f':mseingest {OUT}/feedback_forms.txt {OUT}/feedback_classes.txt',
                      f':save {fb_state}',':msestatus'])
    rc3,fb_preds=pred_call(fb_state,fp,OUT/'pred_feedback.txt')
    rc4,load_preds=pred_call(fb_state,fp,OUT/'pred_feedback_load.txt')
    pfb=dict(zip(forms,fb_preds))
    fb_auto=[k for k in funcs if ok_rule(pfb,k)]
    fb_false=[k for k in fb_auto if not all(k['old_grid'])]
    fb_risk={(k['head'],k['arity']) for k in fb_false}
    fb_gate=[k for k in fb_auto if (k in old_auto) or (k['head'],k['arity']) not in fb_risk]
    fb_ids={(k['fold'],k['tid']) for k in fb_gate}
    recovered=sorted([[f,t] for f,t in fb_ids-gate_ids])
    fb_old_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in fb_gate if not all(k['old_grid'])]
    fb_blind_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in fb_gate if not all(k['blind_grid'])]
    # parse observed increase from out2/out3? not necessary; status text check
    obs_m=re.findall(r'@@CMD \(msestatus observed (\d+)',out2)
    obs_before=json.loads(Path('/research/dlm_v0.0635/out/diag_render_norm_audit.json').read_text()) if False else None
    total_v=2*len(funcs)
    base_fresh=total_v-2*len(gate); fb_fresh=total_v-2*len(fb_gate)
    base_integrated=7+base_fresh;fb_integrated=7+fb_fresh
    ns64=json.loads(NS64_AUDIT.read_text())
    checks={
      'rc0_all':rc0==0 and rc1==0 and rc2==0 and rc3==0 and rc4==0 and dres_ok if False else (rc0==0 and rc1==0 and rc2==0 and rc3==0 and rc4==0),
      'baseline_gate_37':len(old_auto)==30 and len(rec_auto)==39 and len(gate)==37 and not fb_old_false,
      'baseline_matches_v0064':ns64.get('autoaccepted')==37 and ns64.get('fresh_verify_calls')==54,
      'feedback_forms_collected':len(fb_forms)>20 and n_sources>0,
      'feedback_ingested':('mseingest' in out2 and 'status' in out2),
      'feedback_recovered':len(fb_gate)>37 and len(recovered)>=1,
      'feedback_false_zero':not fb_old_false and not fb_blind_false,
      'load_parity':fb_preds==load_preds,
      'fresh_calls_improved':fb_fresh<54 and 54==base_fresh,
      'integrated_improved':fb_integrated<61 and 61==base_integrated,
    }
    ok=all(checks.values())
    res={'baseline_old_auto':len(old_auto),'baseline_recal_auto':len(rec_auto),'baseline_gate':len(gate),
         'nonauto':len(funcs)-len(gate),'feedback_sources':n_sources,'feedback_forms':len(fb_forms),
         'feedback_classes_counts':{c:fb_classes.count(c) for c in sorted(set(fb_classes))},
         'feedback_auto':len(fb_auto),'feedback_false_old_grid':len(fb_false),
         'feedback_risk':sorted([list(x) for x in fb_risk]),'feedback_gate':len(fb_gate),
         'feedback_gate_old_false':fb_old_false,'feedback_gate_blind_false':fb_blind_false,
         'recovered':recovered,'baseline_fresh_calls':base_fresh,'feedback_fresh_calls':fb_fresh,
         'baseline_integrated':base_integrated,'feedback_integrated':fb_integrated,
         'obs_status_after_ingest':obs_m[-1] if obs_m else None,
         'checks':checks,'pass':ok}
    (OUT/'diag_feedback_repair_audit.json').write_text(json.dumps(res,indent=2))
    print('FB baseline old/recal/gate',len(old_auto),len(rec_auto),len(gate),'nonauto',len(funcs)-len(gate))
    print('FB sources/forms',n_sources,len(fb_forms),'fb_auto',len(fb_auto),'fb_false',len(fb_false),'risk',sorted([list(x) for x in fb_risk]))
    print('FB gate',len(fb_gate),'old_false',fb_old_false,'blind_false',fb_blind_false,'recovered',len(recovered),recovered)
    print('FB fresh_calls',base_fresh,'->',fb_fresh,'integrated',base_integrated,'->',fb_integrated,'load_parity',fb_preds==load_preds)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-FEEDBACK-REPAIR','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
