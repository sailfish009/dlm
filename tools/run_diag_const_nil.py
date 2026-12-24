#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS68=Path('/research/neurosym_v0.0068')
sys.path.insert(0,str(NS68/'tools'))
import verify_full_fresh_newtarget2 as F
sys.path.insert(0,'/research/dlm_v0.0636/tools')
import run_diag_feedback_repair as R
V=F.V; S=F.S; A43=F.A43
DLM=ROOT; MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
FEEDBACK=Path('/research/dlm_v0.0636/out/feedback_state.l')
OUT=ROOT/'out'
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
    lines=[f':load {state}',f':msepredict {forms_path} {out_path}']
    rc,out=run_dlm(lines)
    preds=[x.strip() for x in out_path.read_text().splitlines() if x.strip()] if out_path.exists() else []
    return rc,preds,lines
def main():
    defs=A43.build_defs();funcs=[];forms=[];gtotal=0;gok=0
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS68/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                raw=V.parse_forms(s)
                if len(raw)!=len(params):raise RuntimeError('arg-ast')
                ground=R.subst_ast(cb,{p:v for p,v in zip(cp,raw)})
                form_s=R.render_ast(ground);exp_cls=F.exp_class(V.render_exp(exp))
                try:gcls=F.exp_class(V.render_exp(V.ev(V.parse_str(form_s),{},fname,cp,cb)))
                except Exception:gcls='err'
                gtotal+=1
                if gcls==exp_cls:gok+=1
                ff.append(form_s);ee.append(exp_cls)
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,
               'head':cb[0] if isinstance(cb,list) and cb and isinstance(cb[0],str) else None,
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            k['old_grid']=R.grid_eval(k,R.old_grid(kinds,arity))
            k['blind_grid']=R.grid_eval(k,R.blind_grid(kinds,arity))
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    fp=OUT/'full_forms.txt';fp.write_text('\n'.join(forms)+'\n')
    rc0,pol,lines0=pred_call(OLD,fp,OUT/'pred_old.txt')
    rc1,pfl,lines1=pred_call(FEEDBACK,fp,OUT/'pred_feedback.txt')
    po=dict(zip(forms,pol));pfb=dict(zip(forms,pfl))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k,allow_const_nil=False):
        nonnil=any(e!='nil' for e in k['expected'])
        const_nil=(isinstance(k['body'],list) and len(k['body'])==0)
        if not nonnil and not (allow_const_nil and const_nil):return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)]
    fb_auto=[k for k in funcs if ok_rule(pfb,k)]
    fb_false=[k for k in fb_auto if not all(k['old_grid'])]
    risk={(k['head'],k['arity']) for k in fb_false}
    baseline=[k for k in fb_auto if (k in old_auto) or (k['head'],k['arity']) not in risk]
    # relaxed const-nil
    old_auto_r=[k for k in funcs if ok_rule(po,k,True)]
    fb_auto_r=[k for k in funcs if ok_rule(pfb,k,True)]
    fb_false_r=[k for k in fb_auto_r if not all(k['old_grid'])]
    risk_r={(k['head'],k['arity']) for k in fb_false_r}
    relaxed=[k for k in fb_auto_r if (k in old_auto_r) or (k['head'],k['arity']) not in risk_r]
    base_ids={(k['fold'],k['tid']) for k in baseline};rel_ids={(k['fold'],k['tid']) for k in relaxed}
    recovered=sorted([list(x) for x in rel_ids-base_ids])
    all_ids={(k['fold'],k['tid']) for k in funcs}
    remaining=sorted([list(x) for x in all_ids-rel_ids])
    gate_old_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in relaxed if not all(k['old_grid'])]
    gate_blind_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in relaxed if not all(k['blind_grid'])]
    total_v=2*len(funcs)
    base_fresh=total_v-2*len(baseline);rel_fresh=total_v-2*len(relaxed)
    base_integrated=7+base_fresh;rel_integrated=7+rel_fresh
    checks={
      'rc0_all':rc0==0 and rc1==0,
      'ground_consistency':gok==gtotal and gtotal==370,
      'baseline_gate_62':len(baseline)==62 and base_fresh==12 and base_integrated==19,
      'relaxed_gate_64':len(relaxed)==64 and rel_fresh==8 and rel_integrated==15,
      'recovered_m11_pair':recovered==[['A','m11'],['B','m11']],
      'remaining_m1_m16':remaining==[['A','m1'],['A','m16'],['B','m1'],['B','m16']],
      'false_zero_old_blind':not gate_old_false and not gate_blind_false,
      'risk_arity_equals':risk_r=={('=', 2)},
      'no_ingest':all(':mseingest' not in x for x in lines0+lines1),
    }
    ok=all(checks.values())
    res={'baseline_gate':len(baseline),'relaxed_gate':len(relaxed),
         'recovered':recovered,'remaining':remaining,
         'relaxed_old_false':gate_old_false,'relaxed_blind_false':gate_blind_false,
         'risk_arity':sorted([list(x) for x in risk_r]),
         'ground_consistency':gok,'ground_total':gtotal,
         'baseline_fresh_calls':base_fresh,'relaxed_fresh_calls':rel_fresh,
         'baseline_integrated':base_integrated,'relaxed_integrated':rel_integrated,
         'checks':checks,'pass':ok}
    (OUT/'diag_const_nil_audit.json').write_text(json.dumps(res,indent=2))
    print('CONSTNIL baseline',len(baseline),'relaxed',len(relaxed),'recovered',recovered,'remaining',remaining)
    print('CONSTNIL old_false',gate_old_false,'blind_false',gate_blind_false,'risk',sorted([list(x) for x in risk_r]))
    print('CONSTNIL fresh_calls',base_fresh,'->',rel_fresh,'integrated',base_integrated,'->',rel_integrated,'ground',gok,'/',gtotal)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-CONST-NIL','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
