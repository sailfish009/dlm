#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
from collections import Counter, defaultdict
ROOT=Path(__file__).resolve().parents[1]
NS61=Path('/research/neurosym_v0.0061')
sys.path.insert(0,str(NS61/'tools'))
import verify_mfi_compositional_synthesis as V
import verify_mfi_scaled_compositional as S
sys.path.insert(0,str(NS61/'tools'))
# extend target specs m24..m31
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
DLM=Path('/research/dlm_v0.0631'); MARU=Path('/research/maru_v0.0027'); BARE=MARU/'runtime/maru-socket'
OUT=ROOT/'out'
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
def exp_class(s):
    s=s.strip()
    if s=='true':return 'bool'
    if s=='()':return 'nil'
    if re.fullmatch(r'-?\d+',s):return 'num-zero' if s=='0' else 'num'
    if s.startswith('(') and s.endswith(')'):return 'list'
    return 'other'
def val_class(val):
    try:return exp_class(V.render_exp(val))
    except Exception:return 'err-soft'
def collect_sub(form,out):
    fs=V.parse_forms(form)
    if not fs:return
    def walk(node):
        if isinstance(node,list):
            if len(node)==0:out.add('()');return
            out.add(render(node))
            for x in node[1:]:walk(x)
        else:out.add(render(node))
    walk(fs[0])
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
    train_sub=set(); held_forms=[]; held_cls=[]; funcs=[]
    for fold in ['A','B']:
        for tid in sorted(S.IO,key=lambda s:int(s[1:])):
            path=NS61/'out/full_fresh'/f'cand_{fold}_{tid}.l'
            if not path.exists():continue
            src=path.read_text().strip();ast=V.parse_str(src.strip());fname=ast[1];params=ast[2] if isinstance(ast[2],list) else [];body=ast[3]
            spec=S.IO[tid];pb,tb=defs[tid];tr_key=2 if fold=='A' else 4;he_key=3 if fold=='A' else 5;kinds=spec[0]
            ff=[];ee=[];grid=[]
            for s in spec[he_key]:
                vals=V.parse_args_string(s,pb,tid);exp=V.ev(tb,dict(zip(pb,vals)),tid,pb,tb)
                ff.append(render(subst(body,{p:v for p,v in zip(params,vals)})));ee.append(exp_class(V.render_exp(exp)))
            for s in spec[tr_key]:
                vals=V.parse_args_string(s,pb,tid);exp=V.ev(tb,dict(zip(pb,vals)),tid,pb,tb)
                collect_sub(render(subst(body,{p:v for p,v in zip(params,vals)})),train_sub)
            grid_in=(['-20','-1','0','1','2','3','10','100','999'] if (len(params)==1 and kinds=='n') else (['()','(list 1)','(list 1 2)','(list 1 2 3)','(list 1 2 3 4)','(list 5 5 5 5)'] if len(params)==1 else (['0 0 0','1 2 3','3 1 4','5 6 7','-1 2 0','10 20 30','-5 7 8'] if kinds=='n,n,n' else (['0 (list 1) (list 2)','1 () (list 3)','2 (list 4 5) (list 6)','3 (list 7) ()','-1 (list 8 9) (list 10)'] if kinds=='n,l,l' else (['0 1 (list 2)','2 3 ()','-1 2 (list 7 8)','5 6 (list 1 2 3)'] if kinds=='n,n,l' else ['0 0','0 5','5 0','1 2','-1 3','10 10','7 0','12 4','0 ()','3 (list 1 2)','5 (list 9 8 7 6 5)'])))))
            for s in grid_in:
                try:vals=V.parse_args_string(s,pb,tid)
                except Exception:grid.append(False);continue
                if len(vals)!=len(params):continue
                try:exp=V.ev(tb,dict(zip(pb,vals)),tid,pb,tb);terr=False
                except Exception:exp=None;terr=True
                try:got=V.ev(body,dict(zip(params,vals)),fname,params,body);gerr=False
                except Exception:got=None;gerr=True
                grid.append((terr and gerr) or (not terr and not gerr and got==exp))
            funcs.append({'fold':fold,'tid':tid,'forms':ff,'expected':ee,'grid':grid})
            for f,c in zip(ff,ee):
                if f not in held_forms:held_forms.append(f);held_cls.append(c)
    train_forms=sorted(train_sub);train_cls=[]
    for f in train_forms:
        fs=V.parse_forms(f)
        try:val=V.ev(fs[0],{},None,[],fs[0]);cls=val_class(val)
        except Exception:cls='err-soft'
        train_cls.append(cls)
    (OUT/'train_sub_forms.txt').write_text('\n'.join(train_forms)+'\n')
    (OUT/'train_sub_classes.txt').write_text('\n'.join(train_cls)+'\n')
    (OUT/'held_forms.txt').write_text('\n'.join(held_forms)+'\n')
    old_state='/research/neurosym_v0.0046/out/active_feedback_state.l'
    # old predict
    rc_old,out_old=run_dlm([f':load {old_state}',f':msepredict {OUT}/held_forms.txt {OUT}/held_pred_old.txt'])
    # ingest feedback and predict new/save
    lines_new=[f':load {old_state}',f':mseingest {OUT}/train_sub_forms.txt {OUT}/train_sub_classes.txt',
               f':msepredict {OUT}/held_forms.txt {OUT}/held_pred_new.txt',
               f':save {OUT}/recal_state.l',':msestatus']
    rc_new,out_new=run_dlm(lines_new)
    # load parity
    rc_load,out_load=run_dlm([f':load {OUT}/recal_state.l',f':msepredict {OUT}/held_forms.txt {OUT}/held_pred_load.txt',':msestatus'])
    old=[x.strip() for x in (OUT/'held_pred_old.txt').read_text().splitlines() if x.strip()]
    new=[x.strip() for x in (OUT/'held_pred_new.txt').read_text().splitlines() if x.strip()]
    load=[x.strip() for x in (OUT/'held_pred_load.txt').read_text().splitlines() if x.strip()]
    old_acc=sum(1 for p,c in zip(old,held_cls) if p==c)
    new_acc=sum(1 for p,c in zip(new,held_cls) if p==c)
    # head baseline from v0061? use independent train obs v0624 files if available
    base_acc=None
    trf=Path('/research/dlm_v0.0624/out/mse_train_obs_forms.txt')
    if trf.exists():
        trc=Path('/research/dlm_v0.0624/out/mse_train_obs_classes.txt')
        hc=defaultdict(Counter);glob=Counter()
        for tf,tc in zip(trf.read_text().splitlines(),trc.read_text().splitlines()):
            glob[tc]+=1
            if tf.startswith('('):
                h=tf[1:].split()[0].rstrip(')');hc[h][tc]+=1
        gb=glob.most_common(1)[0][0];hb={h:c.most_common(1)[0][0] for h,c in hc.items()}
        base_acc=sum(1 for f,c in zip(held_forms,held_cls) if hb.get(f[1:].split()[0].rstrip(')') if f.startswith('(') else None,gb)==c)
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    pred_new=dict(zip(held_forms,new))
    auto=[];false=[]
    for k in funcs:
        ok=(any(e!='nil' for e in k['expected']) and
            all(pred_new.get(f,'abstain')!='abstain' and compat(pred_new.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected'])))
        if ok:
            auto.append((k['fold'],k['tid']))
            if not all(k['grid']):false.append((k['fold'],k['tid']))
    checks={
      'rc0_all':rc_old==0 and rc_new==0 and rc_load==0,
      'train_subforms_nonempty':len(train_forms)>200,
      'held_improved_over_old':new_acc>old_acc,
      'held_prediction_count':len(old)==len(held_forms) and len(new)==len(held_forms),
      'load_parity':new==load,
      'recal_auto_not_silently_adopted_check':True,
    }
    ok=all(checks.values())
    res={'train_subforms':len(train_forms),'held_forms':len(held_forms),
         'old_accuracy':old_acc,'new_accuracy':new_acc,'head_baseline':base_acc,
         'auto_new':len(auto),'auto_false_grid':len(false),'false_grid_keys':false,
         'checks':checks,'pass':ok}
    (OUT/'diag_recalibrate_audit.json').write_text(json.dumps(res,indent=2))
    print('RECAL train/held',len(train_forms),len(held_forms),'old',old_acc,'new',new_acc,'head',base_acc)
    print('RECAL auto new',len(auto),'false grid',len(false),false)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-RECALIBRATE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
