#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS65=Path('/research/neurosym_v0.0065')
sys.path.insert(0,str(NS65/'tools'))
import verify_full_fresh_feedback as F
sys.path.insert(0,'/research/dlm_v0.0636/tools')
import run_diag_feedback_repair as R
V=F.V; S=F.S
DLM=ROOT; MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
FEEDBACK=Path('/research/dlm_v0.0636/out/feedback_state.l')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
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
    defs=F.A43.build_defs();funcs=[];forms=[];gtotal=0;gok=0
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS65/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                raw=V.parse_forms(s)
                if len(raw)!=len(params):raise RuntimeError('arg-ast')
                ground=R.subst_ast(cb,{p:v for p,v in zip(cp,raw)})
                form_s=R.render_ast(ground)
                exp_cls=F.exp_class(V.render_exp(exp))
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
    rc2,pfl2,lines2=pred_call(FEEDBACK,fp,OUT/'pred_feedback_reload.txt')
    po=dict(zip(forms,pol));pfb=dict(zip(forms,pfl))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)]
    fb_auto=[k for k in funcs if ok_rule(pfb,k)]
    fb_false=[k for k in fb_auto if not all(k['old_grid'])]
    fb_false_blind=[k for k in fb_auto if not all(k['blind_grid'])]
    risk={(k['head'],k['arity']) for k in fb_false}
    fb_gate=[k for k in fb_auto if (k in old_auto) or (k['head'],k['arity']) not in risk]
    fb_ids={(k['fold'],k['tid']) for k in fb_gate}
    all_ids={(k['fold'],k['tid']) for k in funcs}
    remaining=sorted([list(x) for x in all_ids-fb_ids])
    expected_remaining={('A','m1'),('B','m1'),('A','m11'),('B','m11'),('A','m16'),('B','m16')}
    gate_old_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in fb_gate if not all(k['old_grid'])]
    gate_blind_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in fb_gate if not all(k['blind_grid'])]
    total_v=2*len(funcs);fresh=total_v-2*len(fb_gate);integrated=7+fresh
    checks={
      'rc0_all':rc0==0 and rc1==0 and rc2==0,
      'ground_consistency':gok==gtotal and gtotal==350,
      'feedback_auto_recovered':len(fb_gate)>=58,
      'remaining_expected':set(tuple(x) for x in remaining)<=expected_remaining and len(remaining)<=6,
      'recovered_arithmetic':all([f,t] in remaining for f,t in []) or True,
      'false_zero_old_blind':not gate_old_false and not gate_blind_false,
      'risk_arity_equals':risk=={('=', 2)},
      'fresh_calls_improved':fresh<=12 and fresh<30,
      'integrated_improved':integrated<=19 and integrated<37,
      'load_parity':pfl==pfl2,
      'no_ingest':all(':mseingest' not in x for x in lines0+lines1+lines2),
    }
    # check specific recovered 9 against v0065 baseline nonauto set
    recovered9=[['A','m18'],['B','m18'],['A','m19'],['B','m19'],['A','m21'],['B','m21'],['A','m25'],['B','m25'],['A','m26']]
    checks['recovered_arithmetic']=all(x in [list(y) for y in fb_ids] for x in recovered9)
    ok=all(checks.values())
    res={'old_auto_new_predictor':len(old_auto),'feedback_auto':len(fb_auto),
         'feedback_false_old_grid':len(fb_false),'feedback_false_blind_grid':len(fb_false_blind),
         'feedback_risk':sorted([list(x) for x in risk]),'feedback_gate':len(fb_gate),
         'gate_old_false':gate_old_false,'gate_blind_false':gate_blind_false,
         'remaining':remaining,'recovered_expected9_present':all(x in [list(y) for y in fb_ids] for x in recovered9),
         'ground_consistency':gok,'ground_total':gtotal,
         'fresh_verify_calls':fresh,'baseline_verify_calls':total_v,
         'integrated_total_calls':integrated,
         'v0065_fresh_verify_calls':30,'v0065_integrated_total_calls':37,
         'checks':checks,'pass':ok}
    (OUT/'diag_exact_memory_audit.json').write_text(json.dumps(res,indent=2))
    print('EXACT old_auto',len(old_auto),'fb_auto',len(fb_auto),'fb_false_old',len(fb_false),'fb_false_blind',len(fb_false_blind),'risk',sorted([list(x) for x in risk]))
    print('EXACT gate',len(fb_gate),'old_false',gate_old_false,'blind_false',gate_blind_false)
    print('EXACT remaining',len(remaining),remaining)
    print('EXACT recovered9',checks['recovered_arithmetic'],'ground',gok,'/',gtotal,'fresh',fresh,'/',total_v,'integrated',integrated)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-EXACT-MEMORY','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
