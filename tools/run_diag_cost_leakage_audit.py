#!/usr/bin/env python3
import json,re,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS69=Path('/research/neurosym_v0.0069')
sys.path.insert(0,str(NS69/'tools'))
import verify_full_fresh_const_nil as F
sys.path.insert(0,'/research/dlm_v0.0636/tools')
import run_diag_feedback_repair as R
V=F.V;S=F.S;A43=F.A43
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0027');BARE=MARU/'runtime/maru-socket'
OLD_STATE=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
RECAL_STATE=Path('/research/dlm_v0.0631/out/recal_state.l')
FB_STATE=Path('/research/dlm_v0.0636/out/feedback_state.l')
FB_FORMS=Path('/research/dlm_v0.0636/out/feedback_forms.txt')
def obs_from_state(path):
    txt=Path(path).read_text()
    lines=[l for l in txt.splitlines() if l.startswith('(set pv-mse-saved-obs ')]
    if not lines:raise RuntimeError('no saved obs '+str(path))
    body=lines[0][len('(set pv-mse-saved-obs (list '):-2]
    pairs=re.findall(r'\(list "((?:\\.|[^"\\])*)" "((?:\\.|[^"\\])*)"\)',body)
    def unq(s):return bytes(s,'utf-8').decode('unicode_escape')
    return {unq(a):unq(b) for a,b in pairs}
def run_pred(dlm,state,forms_path,out_path):
    files=[]
    for l in (MARU/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(MARU/l.strip()))
    for l in (dlm/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(dlm/l.strip()))
    files.append(str(dlm/'src/agent/maru_eval_learn_run.l'))
    lines=[f':load {state}',f':msepredict {forms_path} {out_path}']
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(dlm))
    preds=[x.strip() for x in Path(out_path).read_text().splitlines() if x.strip()]
    return p.returncode,preds,lines
def main():
    old_obs=obs_from_state(OLD_STATE);recal_obs=obs_from_state(RECAL_STATE);fb_obs=obs_from_state(FB_STATE)
    oldset=set(old_obs);recalset=set(recal_obs);fbset=set(fb_obs)
    fb_forms=[l.strip() for l in FB_FORMS.read_text().splitlines() if l.strip()]
    fb_new=int(len(set(fb_forms)-recalset));fb_old=int(len(set(fb_forms)&recalset))
    defs=A43.build_defs();funcs=[];forms=[]
    for tid in sorted(S.IO,key=lambda s:int(s[1:])):
        spec=S.IO[tid];kinds=spec[0];params,body=defs[tid];arity=len(params)
        for fold,trk,hek in [('A',2,3),('B',4,5)]:
            src=(NS69/'out/full_fresh'/f'cand_{fold}_{tid}.l').read_text().strip()
            ast=V.parse_str(src);fname=ast[1];cp=ast[2] if isinstance(ast[2],list) else [];cb=ast[3]
            ff=[];ee=[]
            for s in spec[trk]+spec[hek]:
                vals=V.parse_args_string(s,params,tid);exp=V.ev(body,dict(zip(params,vals)),tid,params,body)
                raw=V.parse_forms(s);ground=R.subst_ast(cb,{p:v for p,v in zip(cp,raw)})
                ff.append(R.render_ast(ground));ee.append(F.exp_class(V.render_exp(exp)))
            k={'fold':fold,'tid':tid,'fname':fname,'params':cp,'body':cb,
               'head':cb[0] if isinstance(cb,list) and cb and isinstance(cb[0],str) else None,
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            k['old_grid']=R.grid_eval(k,R.old_grid(kinds,arity))
            k['blind_grid']=R.grid_eval(k,R.blind_grid(kinds,arity))
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    fp=OUT/'all_forms.txt';fp.write_text('\n'.join(forms)+'\n')
    variants={}
    specs=[('old',ROOT,OLD_STATE),('recal',ROOT,RECAL_STATE),('feedback_noexact',Path('/research/dlm_v0.0636'),FB_STATE),('feedback_exact',ROOT,FB_STATE)]
    preds={}
    lines_all=[]
    for name,dlm,state in specs:
        rc,ps,lines=run_pred(dlm,state,fp,OUT/f'pred_{name}.txt')
        lines_all+=lines
        if rc!=0 or len(ps)!=len(forms):raise RuntimeError('pred fail '+name)
        preds[name]=dict(zip(forms,ps))
        variants[name]=rc
    po=preds['old']
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        nonnil=any(e!='nil' for e in k['expected']);const_nil=(isinstance(k['body'],list) and len(k['body'])==0)
        if not nonnil and not const_nil:return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_compat=[k for k in funcs if ok_rule(po,k)]
    old_ids={(k['fold'],k['tid']) for k in old_compat}
    stats={}
    for name in ['recal','feedback_noexact','feedback_exact']:
        pred=preds[name]
        compat_auto=[k for k in funcs if ok_rule(pred,k)]
        false_keys=[[k['fold'],k['tid'],k['head'],k['arity']] for k in compat_auto if not all(k['old_grid'])]
        risk={(k['head'],k['arity']) for k in compat_auto if not all(k['old_grid'])}
        gate=[k for k in compat_auto if (k in old_compat) or (k['head'],k['arity']) not in risk]
        gate_old_false=[k for k in gate if not all(k['old_grid'])]
        gate_blind_false=[k for k in gate if not all(k['blind_grid'])]
        stats[name]={'compat_auto':len(compat_auto),'false_old_grid':len(false_keys),
                     'false_keys':false_keys,'risk':sorted([list(x) for x in risk]),
                     'gated_auto':len(gate),'gate_old_false':len(gate_old_false),
                     'gate_blind_false':len(gate_blind_false),
                     'fresh_verify_calls':2*(len(funcs)-len(gate)),
                     'integrated_total_calls':7+2*(len(funcs)-len(gate))}
    # old standalone info
    stats['old']={'compat_auto':len(old_compat),'gated_auto':len(old_compat),
                  'fresh_verify_calls':2*(len(funcs)-len(old_compat)),
                  'integrated_total_calls':7+2*(len(funcs)-len(old_compat))}
    exact_gate_funcs=[k for k in funcs if ok_rule(preds['feedback_exact'],k) and ((k in old_compat) or (str(k['head']),k['arity']) not in {('=',2)})]
    auto=exact_gate_funcs
    auto_form_occ=[f for k in auto for f in k['forms']]
    auto_unique=set(auto_form_occ)
    hit_occ=[f for f in auto_form_occ if f in fbset]
    hit_unique=auto_unique & fbset
    func_hits=[];allhit=anyhit=0
    for k in auto:
        h=sum(1 for f in k['forms'] if f in fbset);t=len(k['forms'])
        if h==t:allhit+=1
        if h>0:anyhit+=1
        func_hits.append({'fold':k['fold'],'tid':k['tid'],'hits':h,'total':t})
    direct_fb=len(set(fb_forms)&auto_unique)
    # accounting
    auto_rows=len(auto_form_occ);total_rows=sum(len(k['forms']) for k in funcs)
    baseline_process=2*len(funcs);final_process=stats['feedback_exact']['fresh_verify_calls']
    saved_process=baseline_process-final_process
    offline_labels=len(fb_obs)
    label_balance=auto_rows-offline_labels
    process_balance=saved_process-offline_labels
    amortization={
        'full_state_labels':offline_labels,
        'saved_rows_final_run':auto_rows,
        'net_row_balance_single_run':label_balance,
        'saved_process_calls_final_run':saved_process,
        'net_process_balance_single_run':process_balance,
        'breakeven_runs_full_state_rows': (offline_labels+auto_rows-1)//auto_rows,
        'breakeven_runs_full_state_process': (offline_labels+saved_process-1)//saved_process,
        'marginal_feedback_submitted_forms':len(fb_forms),
        'marginal_feedback_new_state_keys':fb_new,
        'breakeven_runs_marginal_forms_rows': (len(fb_forms)+auto_rows-1)//auto_rows,
        'breakeven_runs_marginal_forms_process': (len(fb_forms)+saved_process-1)//saved_process,
        'notes':'old state 500 observations are prior/sunk offline labels; recal adds 359 keys; feedback adds 170 keys from 195 submitted forms.'
    }
    checks={
      'rc_zero':all(v==0 for v in variants.values()),
      'state_counts':len(old_obs)==500 and len(recal_obs)==859 and len(fb_obs)==1029,
      'feedback_form_counts':len(fb_forms)==195 and fb_new==170 and fb_old==25,
      'auto_rows':auto_rows==342 and total_rows==370 and len(auto)==64,
      'exact_hit_rates':len(hit_occ)==234 and len(hit_unique)==164 and len(auto_unique)==266,
      'func_hit_pattern':allhit==23 and anyhit==50 and (len(auto)-anyhit)==14,
      'direct_feedback_overlap':direct_fb==61,
      'negative_label_accounting':label_balance<0 and process_balance<0 and amortization['breakeven_runs_full_state_process']>1,
      'variants_present':all(k in stats for k in ['old','recal','feedback_noexact','feedback_exact']) and stats['feedback_exact']['gated_auto']==64 and stats['feedback_exact']['gate_old_false']==0 and stats['feedback_exact']['gate_blind_false']==0,
      'no_ingest':all(':mseingest' not in x for x in lines_all),
    }
    ok=all(checks.values())
    res={'state_observations':{'old':len(old_obs),'recal':len(recal_obs),'feedback':len(fb_obs)},
         'state_additions':{'recal_added':len(recalset-oldset),'feedback_added':len(fbset-recalset)},
         'feedback_forms':{'total':len(fb_forms),'new_keys':fb_new,'already_known':fb_old},
         'variants':stats,
         'exact_lookup':{'auto_form_occurrences':auto_rows,'hit_occurrences':len(hit_occ),
                         'hit_rate_occurrences':round(len(hit_occ)/auto_rows,4),
                         'auto_unique_forms':len(auto_unique),'hit_unique':len(hit_unique),
                         'hit_rate_unique':round(len(hit_unique)/len(auto_unique),4),
                         'funcs_all_hit':allhit,'funcs_any_hit':anyhit,'funcs_no_hit':len(auto)-anyhit,
                         'func_hits':func_hits,'direct_feedback_forms_in_auto_forms':direct_fb,
                         'feedback_forms_not_direct':len(set(fb_forms))-direct_fb},
         'accounting':amortization,'checks':checks,'pass':ok}
    (OUT/'diag_cost_leakage_audit.json').write_text(json.dumps(res,indent=2))
    print('COST states',len(old_obs),len(recal_obs),len(fb_obs),'fb',len(fb_forms),'new',fb_new,'old',fb_old)
    print('COST auto',len(auto),'rows',auto_rows,'/',total_rows,'exact hits',len(hit_occ),'/',auto_rows,'unique',len(hit_unique),'/',len(auto_unique))
    print('COST func hits all/any/none',allhit,anyhit,len(auto)-anyhit,'direct fb',direct_fb,'/',len(fb_forms))
    print('COST variants',{k:{kk:v[kk] for kk in ['compat_auto','gated_auto','fresh_verify_calls','integrated_total_calls'] if kk in v} for k,v in stats.items()})
    print('COST accounting label_balance',label_balance,'process_balance',process_balance,'breakeven_runs_rows/process',amortization['breakeven_runs_full_state_rows'],amortization['breakeven_runs_full_state_process'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-COST-LEAKAGE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
