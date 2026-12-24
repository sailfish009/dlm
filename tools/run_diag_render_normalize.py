#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS63=Path('/research/neurosym_v0.0063')
sys.path.insert(0,str(NS63/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
import verify_full_fresh_arity_risk as F
A43=F.A43
DLM=ROOT; MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
RECAL=Path('/research/dlm_v0.0631/out/recal_state.l')
NS63_AUDIT=NS63/'out/full_fresh_arity_risk_audit.json'
OUT=ROOT/'out'
def render_ast(f):
    if isinstance(f,list):return "()" if not f else "("+" ".join(render_ast(x) for x in f)+")"
    return str(f)
def subst_ast(node,env):
    if isinstance(node,str):return env.get(node,node)
    if isinstance(node,list):return [subst_ast(x,env) for x in node]
    return node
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
    OUT.mkdir(exist_ok=True); defs=A43.build_defs(); funcs=[]; forms=[]
    consistent=0;total_ground=0
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS63/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid)
                exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                exp_s=V.render_exp(exp);cls=F.exp_class(exp_s)
                ast_vals=V.parse_forms(s)
                if len(ast_vals)!=len(params):raise RuntimeError(f'arg ast arity {tid} {fold} {s}')
                ground=subst_ast(cb,{p:v for p,v in zip(cp,ast_vals)})
                form_s=render_ast(ground)
                # independent consistency: rendered ground form evaluates to same class as oracle expected
                gf=V.parse_str(form_s)
                try:gval=V.ev(gf,{},fname,cp,cb);gcls=F.exp_class(V.render_exp(gval))
                except Exception:gcls='err'
                total_ground+=1
                if gcls==cls:consistent+=1
                ff.append(form_s);ee.append(cls)
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,'head':root_head(cb),
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            k['old_grid']=grid_eval(k,old_grid(kinds,arity))
            k['blind_grid']=grid_eval(k,blind_grid(kinds,arity))
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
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
    old_false_old=[[k['fold'],k['tid'],k['head'],k['arity']] for k in old_auto if not all(k['old_grid'])]
    old_false_blind=[[k['fold'],k['tid'],k['head'],k['arity']] for k in old_auto if not all(k['blind_grid'])]
    rec_false_old=[[k['fold'],k['tid'],k['head'],k['arity']] for k in rec_auto if not all(k['old_grid'])]
    rec_false_blind=[[k['fold'],k['tid'],k['head'],k['arity']] for k in rec_auto if not all(k['blind_grid'])]
    risk_arity={(str(k['head']),k['arity']) for k in rec_auto if not all(k['old_grid'])}
    gate=[k for k in rec_auto if (k in old_auto) or (str(k['head']),k['arity']) not in risk_arity]
    gate_ids={(k['fold'],k['tid']) for k in gate}
    v634_gate={('A','m4'),('B','m4'),('A','m5'),('B','m5'),('A','m7'),('B','m7'),('A','m10'),('B','m10'),('A','m12'),('B','m12'),('A','m15'),('B','m15'),('A','m17'),('B','m17'),('A','m20'),('B','m20'),('A','m22'),('B','m22'),('A','m23'),('B','m23'),('B','m26'),('A','m29'),('B','m29'),('A','m30'),('B','m30'),('A','m2'),('B','m2')}
    recovered=sorted([[f,t] for f,t in gate_ids-v634_gate])
    gate_old_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in gate if not all(k['old_grid'])]
    gate_blind_false=[[k['fold'],k['tid'],k['head'],k['arity']] for k in gate if not all(k['blind_grid'])]
    total_v=2*len(funcs)
    def vcalls(A):return total_v-2*len(A)
    ns63=json.loads(NS63_AUDIT.read_text())
    checks={
      'rc0_all':rc0==0 and rc1==0,
      'ground_form_consistency':consistent==total_ground,
      'counts_hold':len(old_auto)==30 and len(rec_auto)==39,
      'old_auto_false_zero':not old_false_old and not old_false_blind,
      'recal_false_calibration':rec_false_old==[['A','m16','=',2],['B','m16','=',2]] and rec_false_blind==[['A','m16','=',2],['B','m16','=',2]] and risk_arity=={('=',2)},
      'arity_gate_37':len(gate)==37 and not gate_old_false and not gate_blind_false,
      'recovered_expected':recovered==sorted([['A','m3'],['B','m3'],['A','m24'],['B','m24'],['A','m27'],['B','m27'],['A','m28'],['B','m28'],['A','m31'],['B','m31']]),
      'fresh_calls_improved':vcalls(gate)==54 and ns63.get('fresh_verify_calls')==74 and 54<74,
      'integrated_improved':7+vcalls(gate)==61 and ns63.get('integrated_total_calls')==81 and 61<81,
      'no_retrain':all(':mseingest' not in x and ':mslingest' not in x for x in lines0+lines1),
    }
    ok=all(checks.values())
    res={'old_auto':len(old_auto),'recal_auto':len(rec_auto),'old_auto_old_false':old_false_old,
         'old_auto_blind_false':old_false_blind,'recal_old_grid_false':rec_false_old,
         'recal_blind_grid_false':rec_false_blind,'risk_arity':sorted([list(x) for x in risk_arity]),
         'arity_gated_auto':len(gate),'arity_gated_old_false':gate_old_false,
         'arity_gated_blind_false':gate_blind_false,'recovered':recovered,
         'ground_consistency':consistent,'ground_total':total_ground,
         'fresh_verify_calls':vcalls(gate),'baseline_verify_calls':total_v,
         'integrated_total_calls':7+vcalls(gate),
         'v0063_fresh_verify_calls':ns63.get('fresh_verify_calls'),
         'v0063_integrated_total_calls':ns63.get('integrated_total_calls'),
         'checks':checks,'pass':ok}
    (OUT/'diag_render_norm_audit.json').write_text(json.dumps(res,indent=2))
    print('RENDER old_auto',len(old_auto),'recal_auto',len(rec_auto),'rec_false_old',rec_false_old,'rec_false_blind',rec_false_blind)
    print('RENDER risk',sorted([list(x) for x in risk_arity]),'gate',len(gate),'old_false',gate_old_false,'blind_false',gate_blind_false)
    print('RENDER recovered',recovered)
    print('RENDER ground_consistency',consistent,'/',total_ground,'fresh_calls',vcalls(gate),'/',total_v,'integrated',7+vcalls(gate))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-RENDER-NORM','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
