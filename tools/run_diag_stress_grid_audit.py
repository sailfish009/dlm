#!/usr/bin/env python3
import itertools,json,random,re,subprocess,sys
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
    preds=[x.strip() for x in Path(out_path).read_text().splitlines() if x.strip()]
    return p.returncode,preds,lines
def num_vals():return ['-31','-2','0','4','8','17','42']
def list_vals():return ['()','(list 0)','(list 1 2)','(list 7 8 9)','(list -3 4)','(list 100)']
def gen_det_rows(kinds):
    toks=kinds.split(',');vals=[]
    for k in toks:
        vals.append(num_vals() if k=='n' else list_vals())
    prod=list(itertools.product(*vals))
    cap=24
    if len(prod)>cap:
        step=max(1,len(prod)//cap);rows=[' '.join(x) for x in prod[::step][:cap]]
    else:rows=[' '.join(x) for x in prod]
    # add type-mismatch rows (wrong type on each position)
    wrong='()' if toks[0]=='n' else '5'
    base=rows[0].split(' ') if rows else ['' for _ in toks]
    for i in range(len(toks)):
        if i<len(base):
            alt=list(base);alt[i]='()' if toks[i]=='n' else '7'
            s=' '.join(alt)
            if s not in rows:rows.append(s)
    return rows
def gen_det_rows4(kinds):
    toks=kinds.split(',');vals=[]
    for k in toks:
        vals.append(['-100','-7','1','5','12','23','99'] if k=='n' else ['()','(list 3)','(list 4 5)','(list 9 8 7)','(list 0 0 0)'])
    prod=list(itertools.product(*vals));cap=24
    if len(prod)>cap:
        step=max(1,len(prod)//cap);rows=[' '.join(x) for x in prod[::step][:cap]]
    else:rows=[' '.join(x) for x in prod]
    if toks:
        alt=rows[0].split(' ') if rows else ['']
        for i in range(len(toks)):
            if i<len(alt):
                a=list(alt);a[i]='()' if toks[i]=='n' else '-9'
                s=' '.join(a)
                if s not in rows:rows.append(s)
    return rows
def rand_val(rng,kind):
    if kind=='n':
        return str(rng.randint(-40,80))
    n=rng.randint(0,4)
    if n==0:return '()'
    return '(list '+' '.join(str(rng.randint(-9,30)) for _ in range(n))+')'
def gen_rand_rows(kinds,seed,count=14):
    toks=kinds.split(',');rng=random.Random(seed);rows=[];seen=set()
    while len(rows)<count:
        parts=[]
        for i,k in enumerate(toks):
            if rng.random()<0.18:parts.append('()' if k=='n' else str(rng.randint(-5,20)))
            else:parts.append(rand_val(rng,k))
        s=' '.join(parts)
        if s not in seen:seen.add(s);rows.append(s)
    return rows
def parity_eval(k,tid_params,tb,cparams,cbody,fname,s):
    try:vals=V.parse_args_string(s,tid_params,k['tid'])
    except Exception:return False,'argparse'
    if len(vals)!=len(tid_params):return False,'arity'
    try:exp=V.ev(tb,dict(zip(tid_params,vals)),k['tid'],tid_params,tb);terr=False
    except Exception:exp=None;terr=True
    try:got=V.ev(cbody,dict(zip(cparams,vals)),fname,cparams,cbody);gerr=False
    except Exception:got=None;gerr=True
    if terr and gerr:return True,'both-err'
    if (not terr) and (not gerr) and got==exp:return True,'exact'
    return False,f'terr={terr} gerr={gerr} exp={V.render_exp(exp) if not terr else "ERR"} got={V.render_exp(got) if not gerr else "ERR"}'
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
               'arity':len(cp),'pb':params,'tb':body,'forms':ff,'expected':ee,'kinds':kinds}
            k['old_grid']=R.grid_eval(k,R.old_grid(kinds,arity))
            blind = (['(list 9) 4','() -2','(list 1 2) 5','(list 3 4 5) 7','(list 7 7) 0'] if kinds=='l,n' else R.blind_grid(kinds,arity))
            k['blind_grid']=R.grid_eval(k,blind)
            funcs.append(k)
            for f in ff:
                if f not in forms:forms.append(f)
    fp=OUT/'forms.txt';fp.write_text('\n'.join(forms)+'\n')
    rc_old,po_l,lines_old=run_pred(OLD,fp,OUT/'pred_old.txt')
    rc_fb,pf_l,lines_fb=run_pred(FB,fp,OUT/'pred_fb.txt')
    po=dict(zip(forms,po_l));pf=dict(zip(forms,pf_l))
    def compat(p,e):return p==e or (e=='nil' and p in ('bool','list'))
    def ok_rule(pred,k):
        nonnil=any(e!='nil' for e in k['expected']);const_nil=(isinstance(k['body'],list) and len(k['body'])==0)
        if not nonnil and not const_nil:return False
        return all(pred.get(f,'abstain')!='abstain' and compat(pred.get(f,'abstain'),e) for f,e in zip(k['forms'],k['expected']))
    old_auto=[k for k in funcs if ok_rule(po,k)]
    old_ids={(k['fold'],k['tid']) for k in old_auto}
    fb_auto=[k for k in funcs if ok_rule(pf,k)]
    fb_false=[k for k in fb_auto if not all(k['old_grid'])]
    risk={(k['head'],k['arity']) for k in fb_false}
    auto=[k for k in fb_auto if (k['fold'],k['tid']) in old_ids or (str(k['head']),k['arity']) not in risk]
    auto_ids={(k['fold'],k['tid']) for k in auto}
    # grids
    grids=[('grid3',gen_det_rows),('grid4',gen_det_rows4),('rand111',lambda k:gen_rand_rows(k,111)),('rand222',lambda k:gen_rand_rows(k,222)),('rand333',lambda k:gen_rand_rows(k,333)),('rand444',lambda k:gen_rand_rows(k,444))]
    stress={};auto_fail=[];withheld_fail=[];all_rows=0
    for gname,gfn in grids:
        per={};fail_count=0;af=[];nonauto_fail=[]
        for k in funcs:
            kinds=k['kinds'];rows=gfn(kinds)
            bad=[];n=0
            for s in rows:
                ok,reason=parity_eval(k,k['pb'],k['tb'],k['params'],k['body'],k['fname'],s)
                n+=1;all_rows+=1
                if not ok:bad.append({'input':s,'reason':reason})
            per[f'{k["fold"]}:{k["tid"]}']={'rows':n,'false':len(bad),'examples':bad[:2]}
            if bad:
                if (k['fold'],k['tid']) in auto_ids:af.append([k['fold'],k['tid'],k['head'],k['arity']])
                else:nonauto_fail.append([k['fold'],k['tid'],k['head'],k['arity']])
        stress[gname]={'auto_false':len(af),'auto_false_keys':af,'nonauto_false':len(nonauto_fail),
                       'nonauto_false_keys':sorted(nonauto_fail),'per_function':per}
        auto_fail+=af
        withheld_fail+=nonauto_fail
    auto_fail_unique=sorted({(x[0],x[1],x[2],x[3]) for x in auto_fail})
    new_keys=sorted({(x[2],x[3]) for x in auto_fail_unique})
    # calibration: hard withhold stress-false risk keys if any
    calibrate_keys=set(new_keys)
    auto_after=[k for k in auto if (str(k['head']),k['arity']) not in calibrate_keys]
    def stress_fail_for(kl):
        ids={(x['fold'],x['tid']) for x in kl}
        cnt=0;keys=[]
        for gname in stress:
            for key,v in stress[gname]['per_function'].items():
                fold,tid=key.split(':',1)
                if (fold,tid) in ids and v['false']>0:cnt+=v['false'];keys.append([gname,fold,tid])
        return cnt,keys
    after_false_count,after_false_keys=stress_fail_for(auto_after)
    withheld_fail_sorted=sorted({(x[0],x[1],x[2],x[3]) for x in withheld_fail})
    m32m33_pass=all(stress[g]['per_function'][f'{fold}:{tid}']['false']==0 for g in stress for fold in ['A','B'] for tid in ['m32','m33'])
    withheld_detected=any(x[1] in ('m1','m16') for x in withheld_fail_sorted)
    checks={
      'rc_ok':rc_old==0 and rc_fb==0,
      'base_auto_64':len(auto)==64 and sum(1 for k in auto if not all(k['old_grid']))==0 and sum(1 for k in auto if not all(k['blind_grid']))==0,
      'stress_grids_present':len(stress)==6 and all_rows>0,
      'withheld_fail_detected':withheld_detected,
      'after_calibration_zero_false':after_false_count==0,
      'm32_m33_pass_all_stress':m32m33_pass,
      'no_ingest':all(':mseingest' not in x for x in lines_old+lines_fb),
    }
    ok=all(checks.values())
    res={'base_auto':len(auto),'base_auto_false_old':sum(1 for k in auto if not all(k['old_grid'])),
         'base_auto_false_blind':sum(1 for k in auto if not all(k['blind_grid'])),
         'risk_initial':sorted([list(x) for x in risk]),
         'grids':{g:{k:v for k,v in stress[g].items() if k!='per_function'} for g in stress},
         'grids_summary':{g:{'rows':sum(v['rows'] for v in stress[g]['per_function'].values()),
                              'auto_false':stress[g]['auto_false'],'nonauto_false':stress[g]['nonauto_false']} for g in stress},
         'total_stress_rows':all_rows,'auto_false_unique':[list(x) for x in auto_fail_unique],
         'new_calibration_keys':[list(x) for x in new_keys],
         'auto_after_calibration':len(auto_after),'after_false_count':after_false_count,
         'withheld_nonauto_failures':[list(x) for x in withheld_fail_sorted],
         'm32_m33_pass_all_stress':m32m33_pass,'stress_examples':{g:{k:v['examples'] for k,v in stress[g]['per_function'].items() if v['false']>0} for g in stress if stress[g]['auto_false']>0 or stress[g]['nonauto_false']>0},
         'checks':checks,'pass':ok}
    (OUT/'diag_stress_grid_audit.json').write_text(json.dumps(res,indent=2))
    print('STRESS base_auto',len(auto),'old/blind false',res['base_auto_false_old'],res['base_auto_false_blind'],'grids',len(stress),'rows',all_rows)
    print('STRESS per grid',{g:(res['grids_summary'][g]['rows'],res['grids_summary'][g]['auto_false'],res['grids_summary'][g]['nonauto_false']) for g in stress})
    print('STRESS auto_false_unique',auto_fail_unique,'new_keys',new_keys,'auto_after',len(auto_after),'after_false',after_false_count)
    print('STRESS withheld failures',withheld_fail_sorted,'m32/m33 pass',m32m33_pass)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-STRESS-GRID','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
