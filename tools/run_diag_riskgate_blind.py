#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
from collections import defaultdict
ROOT=Path(__file__).resolve().parents[1]
NS61=Path('/research/neurosym_v0.0061')
sys.path.insert(0,str(NS61/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
# reuse target extension block from v0632 prereg context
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
DLM=Path('/research/dlm_v0.0633'); MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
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
def old_grid(kinds,nparams):
    return (['-20','-1','0','1','2','3','10','100','999'] if (nparams==1 and kinds=='n') else
            (['()','(list 1)','(list 1 2)','(list 1 2 3)','(list 1 2 3 4)','(list 5 5 5 5)'] if nparams==1 else
             (['0 0 0','1 2 3','3 1 4','5 6 7','-1 2 0','10 20 30','-5 7 8'] if kinds=='n,n,n' else
              (['0 (list 1) (list 2)','1 () (list 3)','2 (list 4 5) (list 6)','3 (list 7) ()','-1 (list 8 9) (list 10)'] if kinds=='n,l,l' else
               (['0 1 (list 2)','2 3 ()','-1 2 (list 7 8)','5 6 (list 1 2 3)'] if kinds=='n,n,l' else
                (['0 ()','2 (list 3 4)','-1 ()','4 (list 5)'] if kinds=='n,l' else
                 ['0 0','0 5','5 0','1 2','-1 3','10 10','7 0','12 4','0 ()','3 (list 1 2)','5 (list 9 8 7 6 5)']))))))
def blind_grid(kinds,nparams):
    if kinds=='n':
        return ['-17','-3','4','6','7','11','123','-99','(list 7 8)']
    if kinds=='n,n':
        return ['7 11','-2 5','4 4','9 3','100 7','-5 -5','12 0','0 12','-11 -11',
                '0 ()','4 (list 5 6)','(list 1 2) 3','() ()']
    if kinds=='n,n,n':
        return ['7 11 -2','4 4 4','-3 8 1','20 -4 6','0 0 0','9 -7 2','1 2 3']
    if kinds=='n,l,l':
        return ['7 () (list 8)','-1 (list 2 3) (list 4)','4 (list 5) ()','9 () ()','2 (list 1) (list 6 7)','3 (list 9 8) (list 7 6 5 4)']
    if kinds=='n,n,l':
        return ['7 11 (list 2)','-2 5 ()','4 4 (list 6 7)','9 3 ()','-11 -11 (list 1 2 3)','0 12 (list 9 8 7 6 5)']
    if kinds=='n,l':
        return ['7 (list 8)','-1 ()','4 (list 5 6)','9 (list 1 2 3 4)','-11 (list 7 7)']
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
            k={'fold':fold,'tid':tid,'fname':fname,'params':params,'body':body,
               'pb':pb,'tb':tb,'head':root_head(body),'kinds':kinds,'forms':ff,'expected':ee}
            n=len(params)
            og=grid_eval(k,old_grid(kinds,n)); bg=grid_eval(k,blind_grid(kinds,n))
            k['old_grid']=og; k['blind_grid']=bg
            funcs.append(k)
            for f,c in zip(ff,ee):
                if f not in held_forms:held_forms.append(f);held_cls.append(c)
    (OUT/'held_forms.txt').write_text('\n'.join(held_forms)+'\n')
    cmds_old=[f':load {OLD_STATE}',f':msepredict {OUT}/held_forms.txt {OUT}/pred_old.txt']
    cmds_new=[f':load {RECAL}',f':msepredict {OUT}/held_forms.txt {OUT}/pred_recal.txt']
    rc0,o0=run_dlm(cmds_old); rc1,o1=run_dlm(cmds_new)
    old=[x.strip() for x in (OUT/'pred_old.txt').read_text().splitlines() if x.strip()]
    new=[x.strip() for x in (OUT/'pred_recal.txt').read_text().splitlines() if x.strip()]
    po=dict(zip(held_forms,old));pn=dict(zip(held_forms,new))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(rule,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(rule(f,e) for f,e in zip(k['forms'],k['expected']))
    old_rule=lambda f,e: po.get(f,'abstain')!='abstain' and compat(po.get(f,'abstain'),e)
    recal_rule=lambda f,e: pn.get(f,'abstain')!='abstain' and compat(pn.get(f,'abstain'),e)
    old_auto=[k for k in funcs if ok_rule(old_rule,k)]
    recal_auto=[k for k in funcs if ok_rule(recal_rule,k)]
    # derive risk heads ONLY from original grid false accepts of recal_auto
    cal_false=[k for k in recal_auto if not all(k['old_grid'])]
    risk_heads={str(k['head']) for k in cal_false}
    gated_auto=[k for k in recal_auto if ok_rule(old_rule,k) or str(k['head']) not in risk_heads]
    blind_recal_false=[[k['fold'],k['tid'],k['head']] for k in recal_auto if not all(k['blind_grid'])]
    blind_recal_false_heads={str(k['head']) for k in recal_auto if not all(k['blind_grid'])}
    blind_old_false=[[k['fold'],k['tid'],k['head']] for k in old_auto if not all(k['blind_grid'])]
    blind_gated_false=[[k['fold'],k['tid'],k['head']] for k in gated_auto if not all(k['blind_grid'])]
    def saved(a):return sum(len(set(zip(k['forms'],k['expected']))) for k in a)
    total=sum(len(set(zip(k['forms'],k['expected']))) for k in funcs)
    old_acc=sum(1 for p,c in zip(old,held_cls) if p==c);new_acc=sum(1 for p,c in zip(new,held_cls) if p==c)
    checks={
      'rc0_all':rc0==0 and rc1==0,
      'accuracy_kept':new_acc==87 and old_acc==65,
      'auto_counts_hold':len(old_auto)==22 and len(recal_auto)==29 and len(gated_auto)==26,
      'risk_heads_old_grid_equals':risk_heads=={'='},
      'recal_blind_false_only_risk_head':len(blind_recal_false)>=1 and blind_recal_false_heads<=risk_heads,
      'gated_blind_false_zero':len(blind_gated_false)==0,
      'old_blind_false_zero':len(blind_old_false)==0,
      'saved_calls_hold':saved(gated_auto)==70 and saved(old_auto)==58 and total==160 and total-saved(gated_auto)<total-saved(old_auto),
      'no_retrain':all(':mseingest' not in x for x in cmds_old+cmds_new),
    }
    ok=all(checks.values())
    res={'held_forms':len(held_forms),'old_accuracy':old_acc,'recal_accuracy':new_acc,
         'old_auto':len(old_auto),'recal_auto':len(recal_auto),'gated_auto':len(gated_auto),
         'risk_heads':sorted(risk_heads),'recal_old_grid_false':len(cal_false),
         'recal_blind_false':len(blind_recal_false),'recal_blind_false_heads':sorted(blind_recal_false_heads),
         'old_blind_false':len(blind_old_false),'gated_blind_false':len(blind_gated_false),
         'blind_recal_false_keys':blind_recal_false,'blind_gated_false_keys':blind_gated_false,
         'held_calls_total':total,'saved_calls_old':saved(old_auto),'saved_calls_gated':saved(gated_auto),
         'verify_calls_old':total-saved(old_auto),'verify_calls_gated':total-saved(gated_auto),
         'checks':checks,'pass':ok}
    (OUT/'diag_riskgate_blind_audit.json').write_text(json.dumps(res,indent=2))
    print('BLIND held',len(held_forms),'old_acc',old_acc,'recal_acc',new_acc)
    print('BLIND auto old',len(old_auto),'recal',len(recal_auto),'gated',len(gated_auto),'risk_heads',sorted(risk_heads))
    print('BLIND old_grid recal_false',len(cal_false),'blind recal_false',len(blind_recal_false),sorted(blind_recal_false_heads),
          'blind old_false',len(blind_old_false),'blind gated_false',len(blind_gated_false))
    print('BLIND held_calls',total,'saved old',saved(old_auto),'gated',saved(gated_auto),
          'verify',total-saved(old_auto),'->',total-saved(gated_auto))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-RISKGATE-BLIND','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
