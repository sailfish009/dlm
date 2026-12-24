#!/usr/bin/env python3
import json,re,subprocess,sys
from pathlib import Path
from collections import defaultdict
ROOT=Path(__file__).resolve().parents[1]
NS64=Path('/research/neurosym_v0.0064');NS69=Path('/research/neurosym_v0.0069')
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0027');BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
RECAL=Path('/research/dlm_v0.0631/out/recal_state.l')
FB_STATE=Path('/research/dlm_v0.0636/out/feedback_state.l')
FB_FORMS=Path('/research/dlm_v0.0636/out/feedback_forms.txt')
FB_CLASSES=Path('/research/dlm_v0.0636/out/feedback_classes.txt')
def run_dlm(dlm,lines,timeout=180):
    files=[]
    for l in (MARU/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(MARU/l.strip()))
    for l in (dlm/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(dlm/l.strip()))
    files.append(str(dlm/'src/agent/maru_eval_learn_run.l'))
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(dlm))
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def predict(dlm,state,forms_path,out_path,extra_lines=()):
    lines=list(extra_lines)+[f':load {state}',f':msepredict {forms_path} {out_path}']
    rc,out=run_dlm(dlm,lines)
    preds=[x.strip() for x in Path(out_path).read_text().splitlines() if x.strip()] if Path(out_path).exists() else []
    return rc,preds,lines
def build_funcs(nsroot,has_extra):
    sys.path.insert(0,str(nsroot/'tools'))
    if has_extra:
        import verify_full_fresh_const_nil as M
        V=M.V;S=M.S;F=M;A43=M.A43
    else:
        import verify_full_fresh_render_norm as M
        V=M.V;S=M.S;F=M;A43=M.A43
    sys.path.insert(0,'/research/dlm_v0.0636/tools')
    import run_diag_feedback_repair as R
    defs=A43.build_defs();funcs=[];forms=[]
    grid_old=R.old_grid;grid_blind=R.blind_grid;geval=R.grid_eval;subst=R.subst_ast;render=R.render_ast
    # handle l,n for new target if present
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(nsroot/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                raw=V.parse_forms(s)
                if len(raw)!=len(params):raise RuntimeError('arg-ast')
                ground=subst(cb,{p:v for p,v in zip(cp,raw)})
                form_s=render(ground)
                ff.append(form_s);ee.append(F.exp_class(V.render_exp(exp)))
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,
               'head':cb[0] if isinstance(cb,list) and cb and isinstance(cb[0],str) else None,
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            if kinds=='l,n':
                k['old_grid']=geval(k,['() 0','(list 1) 2','(list 1 2) 3','(list 4 5 6) 7','(list 1 2 3 4) -1','() 9'])
                k['blind_grid']=geval(k,['(list 9) 4','() -2','(list 1 2) 5','(list 3 4 5) 7','(list 7 7) 0'])
            else:
                k['old_grid']=geval(k,grid_old(kinds,arity));k['blind_grid']=geval(k,grid_blind(kinds,arity))
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    return funcs,forms,V,S,F,R
def eclass(form_s,F,V):
    try:
        val=V.ev(V.parse_str(form_s),{},None,[],None)
        return F.exp_class(V.render_exp(val))
    except Exception:return None
def collect_subforms(node,out,R):
    if isinstance(node,list):
        if not node:return
        out.add(R.render_ast(node))
        for x in node[1:]:collect_subforms(x,out,R)
def main():
    # 1) reconstruct exact feedback source mapping from NS64 baseline
    f64,forms64,V64,S64,F64,R=build_funcs(NS64,False)
    fp64=OUT/'forms64.txt';fp64.write_text('\n'.join(forms64)+'\n')
    rc0,po64,lines0=predict(Path('/research/dlm_v0.0636'),OLD,fp64,OUT/'pred64_old.txt')
    rc1,pr64,lines1=predict(Path('/research/dlm_v0.0636'),RECAL,fp64,OUT/'pred64_recal.txt')
    po64=dict(zip(forms64,po64));pn64=dict(zip(forms64,pr64))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_plain(pred,k):
        if not any(e!='nil' for e in k['expected']):return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto64=[k for k in f64 if ok_plain(po64,k)]
    rec_auto64=[k for k in f64 if ok_plain(pn64,k)]
    rec_false64=[k for k in rec_auto64 if not all(k['old_grid'])]
    risk64={(k['head'],k['arity']) for k in rec_false64}
    gate64=[k for k in rec_auto64 if (k in old_auto64) or (k['head'],k['arity']) not in risk64]
    gate_ids64={(k['fold'],k['tid']) for k in gate64}
    feedback_map={};form_sources=defaultdict(set);source_funcs=[]
    for k in f64:
        if (k['fold'],k['tid']) in gate_ids64:continue
        if not (all(k['old_grid']) and all(k['blind_grid'])):continue
        if not any(e!='nil' for e in k['expected']):continue
        mis=[]
        for f,e in zip(k['forms'],k['expected']):
            p=pn64.get(f,'abstain')
            if p=='abstain' or not compat(p,e):mis.append(f)
        if not mis:continue
        source_funcs.append([k['fold'],k['tid']])
        for mf in mis:
            subs=set();collect_subforms(V64.parse_str(mf),subs,R);subs.add(mf)
            for sf in subs:
                if sf.startswith('('):
                    cls=eclass(sf,F64,V64)
                    if cls is not None and cls not in ('other',):
                        feedback_map[sf]=cls;form_sources[sf].add(k['tid'])
    fb_forms_saved=[l.strip() for l in FB_FORMS.read_text().splitlines() if l.strip()]
    fb_classes_saved=[l.strip() for l in FB_CLASSES.read_text().splitlines() if l.strip()]
    saved_map=dict(zip(fb_forms_saved,fb_classes_saved))
    mapping_exact=(feedback_map==saved_map)
    target_ids=sorted(set(t for k in f64 for t in [k['tid']] if any(t in s for s in form_sources.values())))
    # actually source target ids
    source_tids=sorted({t for s in form_sources.values() for t in s})
    forms_by_tid={t:sorted([f for f,ts in form_sources.items() if t in ts]) for t in source_tids}
    # 2) build NS69 functions and full baselines
    f69,forms69,V,S,F,R=build_funcs(NS69,True)
    fp69=OUT/'forms69.txt';fp69.write_text('\n'.join(forms69)+'\n')
    rc_old,pold,lines_old=predict(ROOT,OLD,fp69,OUT/'pred69_old.txt')
    rc_recal,precal,lines_recal=predict(ROOT,RECAL,fp69,OUT/'pred69_recal.txt')
    rc_full,pfull,lines_full=predict(ROOT,FB_STATE,fp69,OUT/'pred69_full.txt')
    pold=dict(zip(forms69,pold));precal=dict(zip(forms69,precal));pfull=dict(zip(forms69,pfull))
    def ok_relaxed(pred,k):
        nonnil=any(e!='nil' for e in k['expected']);const_nil=(isinstance(k['body'],list) and len(k['body'])==0)
        if not nonnil and not const_nil:return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_compat=[k for k in f69 if ok_relaxed(pold,k)]
    old_ids={(k['fold'],k['tid']) for k in old_compat}
    def evaluate(pred):
        compat_auto=[k for k in f69 if ok_relaxed(pred,k)]
        false_keys=[[k['fold'],k['tid'],k['head'],k['arity']] for k in compat_auto if not all(k['old_grid'])]
        risk={(k['head'],k['arity']) for k in compat_auto if not all(k['old_grid'])}
        gate=[k for k in compat_auto if (k['fold'],k['tid']) in old_ids or (str(k['head']),k['arity']) not in risk]
        return {'compat_auto':len(compat_auto),'false_old_grid':len(false_keys),
                'false_keys':false_keys,'risk':sorted([list(x) for x in risk]),
                'gated_auto':len(gate),
                'gate_old_false':sum(1 for k in gate if not all(k['old_grid'])),
                'gate_blind_false':sum(1 for k in gate if not all(k['blind_grid'])),
                'gate_ids':{(k['fold'],k['tid']) for k in gate}}
    base_old=evaluate(pold);base_recal=evaluate(precal);base_full=evaluate(pfull)
    full_ids=base_full['gate_ids']
    m32m33=('m32','m33')
    def has_new(ids):return all(any(tid==t for f,tid in ids) for t in m32m33)
    # 3) LTO states
    lto_dir=OUT/'lto';lto_dir.mkdir(exist_ok=True)
    lto_results={};all_lto_forms_removed=set()
    lto_false_zero=True;lto_new_survive=True;lto_rc_zero=True
    for t in source_tids:
        keep=[f for f in fb_forms_saved if t not in form_sources.get(f,set())]
        remove=[f for f in fb_forms_saved if f not in set(keep)]
        all_lto_forms_removed.update(remove)
        kp=lto_dir/f'keep_{t}_forms.txt';kc=lto_dir/f'keep_{t}_classes.txt'
        kp.write_text('\n'.join(keep)+'\n');kc.write_text('\n'.join(saved_map[f] for f in keep)+'\n')
        outp=lto_dir/f'pred_{t}.txt'
        lines=[f':load {RECAL}',f':mseingest {kp} {kc}',f':msepredict {fp69} {outp}']
        rc,out=run_dlm(ROOT,lines)
        if rc!=0:lto_rc_zero=False
        preds=[x.strip() for x in outp.read_text().splitlines() if x.strip()] if outp.exists() else []
        pred=dict(zip(forms69,preds))
        ev=evaluate(pred)
        target_ids_funcs={f'{k["fold"]}:{k["tid"]}' for k in f69 if k['tid']==t}
        target_auto=sorted([x for x in sorted(ev['gate_ids']) if x[1]==t])
        target_full=sorted([x for x in sorted(full_ids) if x[1]==t])
        if ev['gate_old_false'] or ev['gate_blind_false']:lto_false_zero=False
        if not has_new(ev['gate_ids']):lto_new_survive=False
        lto_results[t]={'forms_removed':len(remove),'forms_kept':len(keep),
                        'gated_auto':ev['gated_auto'],'compat_auto':ev['compat_auto'],
                        'gate_old_false':ev['gate_old_false'],'gate_blind_false':ev['gate_blind_false'],
                        'target_auto':[list(x) for x in target_auto],
                        'target_full_auto':[list(x) for x in target_full],
                        'target_auto_count':len(target_auto),'target_full_count':len(target_full),
                        'lost_vs_full':sorted([list(x) for x in full_ids-ev['gate_ids']]),
                        'm32_m33_auto':has_new(ev['gate_ids']),
                        'pred_len':len(preds)}
    # no-feedback equals recal baseline check
    no_feedback_matches = base_recal['gated_auto']==47
    target_candidates_total=sum(2 for t in source_tids)  # each target has two folds in suite
    target_full_auto_total=sum(v['target_full_count'] for v in lto_results.values())
    target_lto_auto_total=sum(v['target_auto_count'] for v in lto_results.values())
    checks={
      'mapping_exact':mapping_exact and len(fb_forms_saved)==195 and len(source_funcs)==21 and len(source_tids)==11 and all(len(forms_by_tid[t])>0 for t in source_tids),
      'rc_ok':rc0==0 and rc1==0 and rc_old==0 and rc_recal==0 and rc_full==0 and lto_rc_zero,
      'baselines':base_old['gated_auto']==36 and no_feedback_matches and base_full['gated_auto']==64 and base_full['gate_old_false']==0 and base_full['gate_blind_false']==0,
      'm32_m33_full':has_new(full_ids) and has_new(old_ids),
      'lto_all_present':len(lto_results)==len(source_tids) and all(v['pred_len']==len(forms69) for v in lto_results.values()),
      'lto_false_zero':lto_false_zero and all(v['gate_old_false']==0 and v['gate_blind_false']==0 for v in lto_results.values()),
      'lto_m32_m33_survive':lto_new_survive and all(v['m32_m33_auto'] for v in lto_results.values()),
    }
    ok=all(checks.values())
    res={'reconstruction':{'feedback_forms':len(fb_forms_saved),'sources':source_funcs,'source_target_ids':source_tids,
                           'source_target_count':len(source_tids),'forms_per_target':{t:len(forms_by_tid[t]) for t in source_tids},
                           'mapping_exact':mapping_exact},
         'baselines':{'old':{k:v for k,v in base_old.items() if k!='gate_ids'},
                      'recal':{k:v for k,v in base_recal.items() if k!='gate_ids'},
                      'full_feedback':{k:v for k,v in base_full.items() if k!='gate_ids'},
                      'full_feedback_ids':sorted([list(x) for x in full_ids]),
                      'm32_m33_full_auto':has_new(full_ids)},
         'lto':lto_results,
         'summary':{'target_candidates_total':target_candidates_total,
                    'target_full_auto_total':target_full_auto_total,
                    'target_lto_auto_total':target_lto_auto_total,
                    'target_lto_survival_rate':round(target_lto_auto_total/max(1,target_full_auto_total),4),
                    'lto_states':len(lto_results),
                    'm32_m33_survive_all_lto':lto_new_survive,
                    'lto_false_zero':lto_false_zero},
         'checks':checks,'pass':ok}
    (OUT/'diag_lto_audit.json').write_text(json.dumps(res,indent=2))
    print('LTO mapping exact',mapping_exact,'forms',len(fb_forms_saved),'sources',len(source_funcs),'tids',source_tids)
    print('LTO baselines old/recal/full',base_old['gated_auto'],base_recal['gated_auto'],base_full['gated_auto'])
    print('LTO target full auto',target_full_auto_total,'lto auto',target_lto_auto_total,'survival',res['summary']['target_lto_survival_rate'])
    for t in source_tids:
        v=lto_results[t]
        print('LTO',t,'removed',v['forms_removed'],'gate',v['gated_auto'],'target_auto',v['target_auto_count'],'/',v['target_full_count'],'m32m33',v['m32_m33_auto'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-LTO','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
