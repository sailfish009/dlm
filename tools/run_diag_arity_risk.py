#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
from collections import defaultdict
ROOT=Path(__file__).resolve().parents[1]
NS62=Path('/research/neurosym_v0.0062')
sys.path.insert(0,str(NS62/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
# load extended defs/IO exactly as in v0062 driver
import verify_full_fresh_riskgate as F
A43=F.A43; OUT=ROOT/'out'
DLM=Path('/research/dlm_v0.0634'); MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
RECAL=Path('/research/dlm_v0.0631/out/recal_state.l')
NS62_AUDIT=NS62/'out/full_fresh_riskgate_audit.json'
def render(f):
    if isinstance(f,list):return "()" if not f else "("+" ".join(render(x) for x in f)+")"
    return str(f)
def subst(n,env):
    if isinstance(n,str):return env.get(n,n)
    if isinstance(n,list):return [subst(x,env) for x in n]
    return n
def root_head(body):return body[0] if isinstance(body,list) and body and isinstance(body[0],str) else None
def run_dlm(state,forms_path,out_path,timeout=180):
    files=[]
    for line in (MARU/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(MARU/line.strip()))
    for line in (DLM/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(DLM/line.strip()))
    files.append(str(DLM/'src/agent/maru_eval_learn_run.l'))
    lines=[f':load {state}',f':msepredict {forms_path} {out_path}']
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(DLM))
    preds=[x.strip() for x in out_path.read_text().splitlines() if x.strip()] if out_path.exists() else []
    return p.returncode,preds,lines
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
def main():
    OUT.mkdir(exist_ok=True); defs=A43.build_defs()
    funcs=[];forms=[];cls=[]
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS62/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                ff.append(F.P.render_form(F.P.subst(cb,{p:v for p,v in zip(cp,vals)})))
                ee.append(F.exp_class(V.render_exp(exp)))
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,'head':root_head(cb),'arity':len(cp),
               'pb':params,'tb':body,'forms':ff,'expected':ee,'tid':tid,'kinds':kinds}
            k['old_grid']=grid_eval(k,old_grid(kinds,arity))
            k['blind_grid']=grid_eval(k,blind_grid(kinds,arity))
            funcs.append(k)
            for f,c in zip(ff,ee):
                if f not in forms:forms.append(f);cls.append(c)
    fp=OUT/'full_forms.txt';fp.write_text('\n'.join(forms)+'\n')
    rc0,old,lines0=run_dlm(OLD,fp,OUT/'pred_old.txt')
    rc1,new,lines1=run_dlm(RECAL,fp,OUT/'pred_recal.txt')
    po=dict(zip(forms,old));pn=dict(zip(forms,new))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)]
    rec_auto=[k for k in funcs if ok_rule(pn,k)]
    rec_false=[k for k in rec_auto if not all(k['old_grid'])]
    risk_arity={(str(k['head']),k['arity']) for k in rec_false}
    risk_head={str(k['head']) for k in rec_false}
    def gate(keys):
        return [k for k in rec_auto if (k in old_auto) or (str(k['head']),k['arity']) not in keys]
    # head-only policy equivalent: risk keys per head all arities
    head_gate=[k for k in rec_auto if (k in old_auto) or str(k['head']) not in risk_head]
    arity_gate=gate(risk_arity)
    rec_ids={(k['fold'],k['tid']) for k in rec_auto};old_ids={(k['fold'],k['tid']) for k in old_auto}
    recovered=sorted([[k['fold'],k['tid']] for k in arity_gate if (k['fold'],k['tid']) not in {(x['fold'],x['tid']) for x in head_gate}])
    def false_keys(A,grid):return [[k['fold'],k['tid'],k['head'],k['arity']] for k in A if not all(k[grid])]
    old_f=false_keys(old_auto,'old_grid');old_b=false_keys(old_auto,'blind_grid')
    rec_old=false_keys(rec_auto,'old_grid');rec_blind=false_keys(rec_auto,'blind_grid')
    head_old=fake_all=[None]
    head_old=false_keys(head_gate,'old_grid');head_blind=false_keys(head_gate,'blind_grid')
    ar_old=false_keys(arity_gate,'old_grid');ar_blind=false_keys(arity_gate,'blind_grid')
    total_v=2*len(funcs)
    def vcalls(A):return total_v-2*len(A)
    def saved(A):return 2*len(A)
    ns62=json.loads(NS62_AUDIT.read_text())
    checks={
      'rc0_all':rc0==0 and rc1==0,
      'counts_hold':len(old_auto)==20 and len(rec_auto)==29,
      'recal_false_arity_equals':sorted(rec_old)==sorted([['A','m16','=',2],['B','m16','=',2]]) and risk_arity=={('=',2)},
      'head_gate_25':len(head_gate)==25 and not head_old and not head_blind,
      'arity_gate_27':len(arity_gate)==27 and not ar_old and not ar_blind,
      'recovered_safe_equality':recovered==[['A','m2'],['B','m2']],
      'fresh_calls_improved':vcalls(arity_gate)==74 and vcalls(arity_gate)<vcalls(head_gate)==78,
      'integrated_vs_v0062':7+vcalls(arity_gate)==81 and ns62.get('integrated_total_calls')==85 and 81<85,
      'blind_gate_false_zero':len(ar_blind)==0,
      'no_retrain':all(':mseingest' not in x and ':mslingest' not in x for x in lines0+lines1),
    }
    ok=all(checks.values())
    res={'old_auto':len(old_auto),'recal_auto':len(rec_auto),'recal_old_grid_false':rec_old,
         'recal_blind_grid_false':rec_blind,'risk_head':sorted(risk_head),'risk_arity':sorted([list(x) for x in risk_arity]),
         'head_gated_auto':len(head_gate),'head_gated_old_false':len(head_old),'head_gated_blind_false':len(head_blind),
         'arity_gated_auto':len(arity_gate),'arity_gated_old_false':len(ar_old),'arity_gated_blind_false':len(ar_blind),
         'recovered':recovered,'fresh_verify_calls_old':vcalls(old_auto),'fresh_verify_calls_head':vcalls(head_gate),
         'fresh_verify_calls_arity':vcalls(arity_gate),'baseline_verify_calls':total_v,
         'integrated_total_calls_arity':7+vcalls(arity_gate),
         'v0062_integrated_total_calls':ns62.get('integrated_total_calls'),
         'checks':checks,'pass':ok}
    (OUT/'diag_arity_risk_audit.json').write_text(json.dumps(res,indent=2))
    print('ARITY old_auto',len(old_auto),'recal_auto',len(rec_auto),'rec_false_old',rec_old,'rec_false_blind',rec_blind)
    print('ARITY risk_head',sorted(risk_head),'risk_arity',sorted([list(x) for x in risk_arity]))
    print('ARITY head_gate',len(head_gate),'old_false',head_old,'blind_false',head_blind)
    print('ARITY arity_gate',len(arity_gate),'old_false',ar_old,'blind_false',ar_blind,'recovered',recovered)
    print('ARITY fresh_calls',total_v,'old',vcalls(old_auto),'head',vcalls(head_gate),'arity',vcalls(arity_gate),'integrated',7+vcalls(arity_gate))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-ARITY-RISK','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
