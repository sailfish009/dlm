#!/usr/bin/env python3
import itertools,json,random,re,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
NS69=Path('/research/neurosym_v0.0069')
sys.path.insert(0,str(NS69/'tools'))
import verify_full_fresh_const_nil as F
sys.path.insert(0,'/research/dlm_v0.0641/tools')
import run_diag_stress_grid_audit as SGA
sys.path.insert(0,'/research/dlm_v0.0636/tools')
import run_diag_feedback_repair as R
V=F.V;S=F.S;A43=F.A43
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0027');BARE=MARU/'runtime/maru-socket'
OLD=Path('/research/neurosym_v0.0046/out/active_feedback_state.l')
FB=Path('/research/dlm_v0.0636/out/feedback_state.l')
def run_pred(state,forms_path,out_path):
    files=[]
    for l in (MARU/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(MARU/l.strip()))
    for l in (ROOT/'channel.lst').read_text().splitlines():
        if l.strip():files.append(str(ROOT/l.strip()))
    files.append(str(ROOT/'src/agent/maru_eval_learn_run.l'))
    lines=[f':load {state}',f':msepredict {forms_path} {out_path}']
    p=subprocess.run([str(BARE)]+files,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT))
    return p.returncode,[x.strip() for x in Path(out_path).read_text().splitlines() if x.strip()],lines
def obs_from_state(path):
    txt=Path(path).read_text();line=[l for l in txt.splitlines() if l.startswith('(set pv-mse-saved-obs ')][0]
    body=line[len('(set pv-mse-saved-obs (list '):-2]
    pairs=re.findall(r'\(list "((?:\\.|[^"\\])*)" "((?:\\.|[^"\\])*)"\)',body)
    def u(s):return bytes(s,'utf-8').decode('unicode_escape')
    return {u(a):u(b) for a,b in pairs}
def parity(k,s):
    try:vals=V.parse_args_string(s,k['pb'],k['tid'])
    except Exception:return False,'argparse'
    if len(vals)!=len(k['pb']):return False,'arity'
    try:exp=V.ev(k['tb'],dict(zip(k['pb'],vals)),k['tid'],k['pb'],k['tb']);terr=False
    except Exception:exp=None;terr=True
    try:got=V.ev(k['body'],dict(zip(k['params'],vals)),k['fname'],k['params'],k['body']);gerr=False
    except Exception:got=None;gerr=True
    if terr and gerr:return True,'both-err'
    if (not terr) and (not gerr) and got==exp:return True,'exact'
    return False,(('terr' if terr else 'exp='+V.render_exp(exp))+ ';' +('gerr' if gerr else 'got='+V.render_exp(got)))
def grid_summary(k,rows):
    bad=[]
    for s in rows:
        ok,why=parity(k,s)
        if not ok:bad.append({'input':s,'diff':why})
    return {'rows':len(rows),'fail':len(bad),'examples':bad[:4]}
def main():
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
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds,'src':src}
            k['old_grid']=R.grid_eval(k,R.old_grid(kinds,arity))
            blind=(['(list 9) 4','() -2','(list 1 2) 5','(list 3 4 5) 7','(list 7 7) 0'] if kinds=='l,n' else R.blind_grid(kinds,arity))
            k['blind_grid']=R.grid_eval(k,blind)
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    fp=OUT/'forms.txt';fp.write_text('\n'.join(forms)+'\n')
    rc_old,po_l,lines0=run_pred(OLD,fp,OUT/'pred_old.txt')
    rc_fb,pf_l,lines1=run_pred(FB,fp,OUT/'pred_fb.txt')
    po=dict(zip(forms,po_l));pf=dict(zip(forms,pf_l))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        nonnil=any(e!='nil' for e in k['expected']);const_nil=(isinstance(k['body'],list) and len(k['body'])==0)
        if not nonnil and not const_nil:return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)];old_ids={(k['fold'],k['tid']) for k in old_auto}
    fb_auto=[k for k in funcs if ok_rule(pf,k)]
    fb_false=[k for k in fb_auto if not all(k['old_grid'])]
    risk={(k['head'],k['arity']) for k in fb_false}
    base=[k for k in fb_auto if (k['fold'],k['tid']) in old_ids or (str(k['head']),k['arity']) not in risk]
    base_ids={(k['fold'],k['tid']) for k in base}
    stress_auto=[k for k in base if (str(k['head']),k['arity']) not in {('not',1)}]
    fbset=set(obs_from_state(FB))
    # m1/m16 boundary
    boundary={}
    m1m16=[k for k in funcs if k['tid'] in ('m1','m16')]
    for k in m1m16:
        key=f"{k['fold']}:{k['tid']}"
        nums=['-5 2','2 1','2 0','2 2','2 1','0 0','4 2','4 4','10 5','7 3']
        mism=['() 0','0 ()','(list 1 2) 0','0 (list 1 2)','() ()','(list 1) (list 1)']
        # active probe rows for n,n
        probes=A43.probe_inputs(k['kinds'],k['arity'])
        ext_probes=probes+['() 0','0 ()','2 1','4 2','(list 1) 2','3 (list 4 5)']
        root_hits=[f for f in k['forms'] if f in fbset]
        boundary[key]={'candidate':k['src'],'target':R.render_ast(k['tb']),
                       'observed_classes':list(zip(k['forms'],k['expected'])),
                       'observed_predictions':{f:pf.get(f) for f in k['forms']},
                       'old_grid_pass':all(k['old_grid']),'blind_grid_pass':all(k['blind_grid']),
                       'old_grid_detail':grid_summary(k,R.old_grid(k['kinds'],k['arity'])),
                       'blind_grid_detail':grid_summary(k, (['(list 9) 4','() -2','(list 1 2) 5','(list 3 4 5) 7','(list 7 7) 0'] if k['kinds']=='l,n' else R.blind_grid(k['kinds'],k['arity']))),
                       'numeric_typed':grid_summary(k,nums),
                       'type_mismatch':grid_summary(k,mism),
                       'active_probe_nn':grid_summary(k,probes),
                       'active_probe_ext':grid_summary(k,ext_probes),
                       'exact_hits_observed_forms':root_hits,
                       'observed_forms_total':len(k['forms'])}
    # probe-exactness guard over all candidates (using A43 probe inputs, extended mismatch for n,n)
    probe_guard_fail=[];ext_guard_fail=[]
    for k in funcs:
        probes=A43.probe_inputs(k['kinds'],k['arity'])
        rows=probes+ (['() 0','0 ()','2 1','4 2','(list 1) 2'] if k['kinds']=='n,n' else [])
        s1=grid_summary(k,probes);s2=grid_summary(k,rows)
        if s1['fail']>0:probe_guard_fail.append([k['fold'],k['tid'],k['head'],k['arity'],s1['fail']])
        if s2['fail']>0:ext_guard_fail.append([k['fold'],k['tid'],k['head'],k['arity'],s2['fail']])
    # checks
    def bget(fold,tid):return boundary[f'{fold}:{tid}']
    m1_both=[bget(f,'m1') for f in ['A','B']]
    m16_both=[bget(f,'m16') for f in ['A','B']]
    type_total_reject_m1=all(x['type_mismatch']['fail']>0 for x in m1_both)
    m16_numeric_fail=all(x['numeric_typed']['fail']>0 for x in m16_both)
    oldblind_pass_all=all(x['old_grid_pass'] and x['blind_grid_pass'] for x in boundary.values())
    active_probe_m16_fail=all(x['active_probe_nn']['fail']>0 for x in m16_both)
    ext_probe_m1_fail=all(x['active_probe_ext']['fail']>0 for x in m1_both)
    base_nonauto=all(f'{fold}:{tid}' not in {f'{k["fold"]}:{k["tid"]}' for k in base} for fold in ['A','B'] for tid in ['m1','m16'])
    stress_cal_auto=len(stress_auto)
    # probe guard effects on auto sets
    auto64_ext_fail=[x for x in ext_guard_fail if (x[0],x[1]) in base_ids]
    auto62_ext_fail=[x for x in ext_guard_fail if (x[0],x[1]) in {(k['fold'],k['tid']) for k in stress_auto}]
    checks={
      'rc_ok':rc_old==0 and rc_fb==0,
      'base64_withholds_m1_m16':len(base)==64 and base_nonauto and risk=={('=',2)},
      'old_blind_pass_all_m1_m16':oldblind_pass_all,
      'm1_type_mismatch_fails':type_total_reject_m1,
      'm16_numeric_fails':m16_numeric_fail,
      'active_probe_detects_m16':active_probe_m16_fail,
      'extended_probe_detects_m1':ext_probe_m1_fail,
      'stress_calibrated_auto62':stress_cal_auto==62 and len(auto62_ext_fail)==0,
      'no_ingest':all(':mseingest' not in x for x in lines0+lines1),
    }
    ok=all(checks.values())
    res={'baseline_auto':len(base),'stress_calibrated_auto':stress_cal_auto,
         'risk_initial':sorted([list(x) for x in risk]),
         'boundary':boundary,
         'probe_guard':{'probe_fail_count':len(probe_guard_fail),'probe_fail_list':probe_guard_fail,
                        'extended_probe_fail_count':len(ext_guard_fail),'extended_probe_fail_list':ext_guard_fail,
                        'auto64_extended_probe_fail':auto64_ext_fail,'auto62_extended_probe_fail':auto62_ext_fail},
         'checks':checks,'pass':ok}
    (OUT/'diag_equality_boundary_audit.json').write_text(json.dumps(res,indent=2))
    print('BOUND base64',len(base),'stress_cal_auto',stress_cal_auto,'risk',risk,'m1m16_nonauto',base_nonauto)
    for key,x in boundary.items():
        print('BOUND',key,'old',x['old_grid_pass'],'blind',x['blind_grid_pass'],
              'num_fail',x['numeric_typed']['fail'],'mismatch_fail',x['type_mismatch']['fail'],
              'probe_fail',x['active_probe_nn']['fail'],'ext_probe_fail',x['active_probe_ext']['fail'],
              'exact_hits',len(x['exact_hits_observed_forms']),'/',x['observed_forms_total'])
        if x['numeric_typed']['examples']:print('  num ex',x['numeric_typed']['examples'][:1])
        if x['type_mismatch']['examples']:print('  mism ex',x['type_mismatch']['examples'][:1])
    print('BOUND probe_guard_fail',probe_guard_fail,'ext_guard_fail',ext_guard_fail)
    print('BOUND auto64_ext_fail',auto64_ext_fail,'auto62_ext_fail',auto62_ext_fail)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-EQUALITY-BOUNDARY','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
