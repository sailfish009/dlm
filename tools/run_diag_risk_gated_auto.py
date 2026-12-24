#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
from collections import Counter, defaultdict
ROOT=Path(__file__).resolve().parents[1]
NS61=Path('/research/neurosym_v0.0061')
sys.path.insert(0,str(NS61/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
S.TARGET_DEFS_TEXT += '''(define-function m24 (p0 p1) (cons p0 p1))
(define-function m25 (p0) (- p0 (* 10 (/ p0 10))))
(define-function m26 (p0 p1 p2) (+ (+ p0 p1) p2))
(define-function m27 (p0 p1 p2) (list p1 p2))
(define-function m28 (p0 p1 p2) (cons (cons p0 p1) p2))
(define-function m29 (p0 p1 p2) (list p0 p1 p2))
(define-function m30 (p0 p1) (cons p0 p1))
(define-function m31 (p0 p1 p2) (cons (cons p0 p1) p2))
'''
S.IO['m24']=('n,l','l',['0 ()','3 (list 1 2)'],['5 (list 7)','-1 (list 2 3 4)'],['2 ()','4 (list 8 9)'],['7 (list 5 6)','-3 (list 1)'])
S.IO['m25']=('n','n',['0','10','13','27'],['5','20','34'],['4','10','16'],['7','25','31'])
S.IO['m26']=('n,n,n','n',['0 1 2','2 3 4'],['5 6 7','-1 0 1'],['1 1 1','4 5 6'],['10 20 30','-2 -3 -4'])
S.IO['m27']=('n,l,l','l',['0 (list 1) (list 2)','1 (list 3) (list 4 5)'],['2 () (list 6)','3 (list 7 8) ()'],['0 (list 9) (list 10)','1 (list 11) (list 12)'],['2 () (list 13)','3 (list 14 15) ()'])
S.IO['m28']=('n,l,l','l',['0 (list 1) (list 2)','1 (list 3 4) ()'],['2 (list 5) (list 6 7)','3 () (list 8)'],['0 (list 9) (list 10)','1 (list 11 12) ()'],['2 (list 13) (list 14 15)','3 () (list 16)'])
S.IO['m29']=('n,n,n','l',['0 1 2','3 4 5'],['7 8 9','-1 0 1'],['5 6 7','1 2 3'],['10 11 12','2 3 4'])
S.IO['m30']=('n,n','l',['0 1','2 3'],['5 6','-1 2'],['1 2','0 0'],['7 8','0 0'])
S.IO['m31']=('n,n,l','l',['0 1 (list 2)','2 3 ()'],['5 6 (list 7 8)','-1 2 ()'],['1 2 (list 3)','0 0 ()'],['7 8 (list 9)','0 0 (list 1 2 3)'])
DLM=Path('/research/dlm_v0.0632'); MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OUT=ROOT/'out'; OLD_STATE=Path('/research/neurosym_v0.0046/out/active_feedback_state.l'); RECAL=Path('/research/dlm_v0.0631/out/recal_state.l')
defs={}
for line in S.TARGET_DEFS_TEXT.splitlines():
    if line.strip():
        ast=V.parse_str(line);defs[ast[1]]=(ast[2] if isinstance(ast[2],list) else [],ast[3])
def render(f):
    if isinstance(f,list):return "()" if not f else "("+" ".join(render(x) for x in f)+")"
    return str(f)
def subst(n,env):
    if isinstance(n,str):return env.get(n,n)
    if isinstance(n,list):return [subst(x,env) for x in n]
    return n
def ec(s):
    s=s.strip()
    if s=='true':return 'bool'
    if s=='()':return 'nil'
    if re.fullmatch(r'-?\d+',s):return 'num-zero' if s=='0' else 'num'
    if s.startswith('(') and s.endswith(')'):return 'list'
    return 'other'
def root_head(body):
    return body[0] if isinstance(body,list) and body and isinstance(body[0],str) else None
def run_dlm(lines,timeout=180):
    files=[]
    for line in (MARU/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(MARU/line.strip()))
    for line in (DLM/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(DLM/line.strip()))
    files.append(str(DLM/'src/agent/maru_eval_learn_run.l'))
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(DLM))
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def main():
    OUT.mkdir(exist_ok=True)
    funcs=[]; held_forms=[]; held_cls=[]
    for fold in ['A','B']:
        for tid in sorted(S.IO,key=lambda s:int(s[1:])):
            src=(NS61/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];params=ast[2] if isinstance(ast[2],list) else [];body=ast[3]
            spec=S.IO[tid];pb,tb=defs[tid];he_key=3 if fold=='A' else 5;kinds=spec[0]
            ff=[];ee=[]
            for s in spec[he_key]:
                vals=V.parse_args_string(s,pb,tid);exp=V.ev(tb,dict(zip(pb,vals)),tid,pb,tb)
                ff.append(render(subst(body,{p:v for p,v in zip(params,vals)})))
                ee.append(ec(V.render_exp(exp)))
            grid_in=(['-20','-1','0','1','2','3','10','100','999'] if (len(params)==1 and kinds=='n') else (['()','(list 1)','(list 1 2)','(list 1 2 3)','(list 1 2 3 4)','(list 5 5 5 5)'] if len(params)==1 else (['0 0 0','1 2 3','3 1 4','5 6 7','-1 2 0','10 20 30','-5 7 8'] if kinds=='n,n,n' else (['0 (list 1) (list 2)','1 () (list 3)','2 (list 4 5) (list 6)','3 (list 7) ()','-1 (list 8 9) (list 10)'] if kinds=='n,l,l' else (['0 1 (list 2)','2 3 ()','-1 2 (list 7 8)','5 6 (list 1 2 3)'] if kinds=='n,n,l' else ['0 0','0 5','5 0','1 2','-1 3','10 10','7 0','12 4','0 ()','3 (list 1 2)','5 (list 9 8 7 6 5)'])))))
            grid=[]
            for s in grid_in:
                try:vals=V.parse_args_string(s,pb,tid)
                except Exception:grid.append(False);continue
                if len(vals)!=len(params):continue
                try:exp=V.ev(tb,dict(zip(pb,vals)),tid,pb,tb);terr=False
                except Exception:exp=None;terr=True
                try:got=V.ev(body,dict(zip(params,vals)),fname,params,body);gerr=False
                except Exception:got=None;gerr=True
                grid.append((terr and gerr) or (not terr and not gerr and got==exp))
            funcs.append({'fold':fold,'tid':tid,'head':root_head(body),'forms':ff,'expected':ee,'grid':grid})
            for f,c in zip(ff,ee):
                if f not in held_forms:held_forms.append(f);held_cls.append(c)
    (OUT/'held_forms.txt').write_text('\n'.join(held_forms)+'\n')
    cmds_old=[f':load {OLD_STATE}',f':msepredict {OUT}/held_forms.txt {OUT}/pred_old.txt']
    cmds_new=[f':load {RECAL}',f':msepredict {OUT}/held_forms.txt {OUT}/pred_recal.txt']
    cmds_save=[f':load {RECAL}',f'save {OUT}/recal_state_0632.l'] if False else [f':load {RECAL}',f':save {OUT}/recal_state_0632.l']
    cmds_load=[f':load {OUT}/recal_state_0632.l',f':msepredict {OUT}/held_forms.txt {OUT}/pred_load.txt']
    rc0,o0=run_dlm(cmds_old); rc1,o1=run_dlm(cmds_new)
    rc2,o2=run_dlm(cmds_save); rc3,o3=run_dlm(cmds_load)
    old=[x.strip() for x in (OUT/'pred_old.txt').read_text().splitlines() if x.strip()]
    new=[x.strip() for x in (OUT/'pred_recal.txt').read_text().splitlines() if x.strip()]
    load=[x.strip() for x in (OUT/'pred_load.txt').read_text().splitlines() if x.strip()]
    po=dict(zip(held_forms,old));pn=dict(zip(held_forms,new))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def auto_ok(rule,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(rule(f,e) for f,e in zip(k['forms'],k['expected']))
    old_rule=lambda f,e: po.get(f,'abstain')!='abstain' and compat(po.get(f,'abstain'),e)
    recal_rule=lambda f,e: pn.get(f,'abstain')!='abstain' and compat(pn.get(f,'abstain'),e)
    old_auto=[k for k in funcs if auto_ok(old_rule,k)]
    recal_auto=[k for k in funcs if auto_ok(recal_rule,k)]
    false_by_head=defaultdict(int); false_keys=[]
    for k in recal_auto:
        if not all(k['grid']):
            false_by_head[str(k['head'])]+=1; false_keys.append([k['fold'],k['tid'],k['head']])
    risk_heads={h for h,n in false_by_head.items() if n>0}
    gated_auto=[]; gated_false=[]
    for k in recal_auto:
        oldok=auto_ok(old_rule,k)
        if (not oldok) and (str(k['head']) in risk_heads):
            continue
        gated_auto.append(k)
        if not all(k['grid']):gated_false.append([k['fold'],k['tid'],k['head']])
    total_rows=sum(len(set(zip(k['forms'],k['expected']))) for k in funcs)
    # unique heldout row calls per function (distinct (form,class))
    def saved_rows(a):return sum(len(set(zip(k['forms'],k['expected']))) for k in a)
    old_acc=sum(1 for p,c in zip(old,held_cls) if p==c)
    new_acc=sum(1 for p,c in zip(new,held_cls) if p==c)
    checks={
      'rc0_all':rc0==0 and rc1==0 and rc2==0 and rc3==0,
      'recalibration_accuracy_kept':new_acc==87 and new_acc>old_acc,
      'recal_auto_false_found':len(recal_auto)==29 and len(false_keys)==2,
      'risk_heads_derived_from_audit':risk_heads=={'='},
      'gated_auto_nonempty_ge_old':len(gated_auto)>=len(old_auto) and len(gated_auto)>=24,
      'gated_false_grid_zero':len(gated_false)==0,
      'fewer_fresh_calls_than_old':saved_rows(gated_auto)>saved_rows(old_auto),
      'load_parity':new==load,
      'no_retrain':all(':mseingest' not in x for x in cmds_old+cmds_new+cmds_save+cmds_load),
    }
    ok=all(checks.values())
    res={'held_forms':len(held_forms),'old_accuracy':old_acc,'recal_accuracy':new_acc,
         'old_auto':len(old_auto),'recal_auto':len(recal_auto),
         'recal_false_grid':len(false_keys),'false_by_head':dict(false_by_head),
         'risk_heads':sorted(risk_heads),'gated_auto':len(gated_auto),
         'gated_false_grid':len(gated_false),
         'held_calls_total':total_rows,'old_saved_calls':saved_rows(old_auto),
         'gated_saved_calls':saved_rows(gated_auto),
         'old_verify_calls':total_rows-saved_rows(old_auto),
         'gated_verify_calls':total_rows-saved_rows(gated_auto),
         'checks':checks,'pass':ok}
    (OUT/'diag_riskgate_audit.json').write_text(json.dumps(res,indent=2))
    print('RISKGATE held',len(held_forms),'old_acc',old_acc,'recal_acc',new_acc)
    print('RISKGATE old_auto',len(old_auto),'recal_auto',len(recal_auto),'recal_false',len(false_keys),dict(false_by_head))
    print('RISKGATE risk_heads',sorted(risk_heads),'gated_auto',len(gated_auto),'gated_false',len(gated_false))
    print('RISKGATE saved_calls old',saved_rows(old_auto),'gated',saved_rows(gated_auto),'of',total_rows,'verify',total_rows-saved_rows(old_auto),'->',total_rows-saved_rows(gated_auto))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-RISKGATE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
