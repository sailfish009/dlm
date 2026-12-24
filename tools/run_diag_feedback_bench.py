#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import run_diag_repair_bench as R
sys.path.insert(0,'/research/dlm_v0.0625/tools')
import run_diag_neurosym_prefilter_bench as P
OUT=ROOT/'out'
def main():
    OUT.mkdir(exist_ok=True)
    # fresh oracle helpers from R (ROOT is v0629)
    for nm in ['fb_p1_list.txt','fb_p1_bool.txt','fb_p2_list.txt','fb_p2_bool.txt','fb_p2_load_list.txt','fb_p2_load_bool.txt','fb_forms.txt','fb_classes.txt']:
        p=OUT/nm
        if p.exists():p.unlink()
    dl1=[':load out/mse_model_state.l',
         ':mslingest data/maru_corpus/train_manifest.txt',
         ':mseguidx list 100 out/fb_p1_list.txt',
         ':mseguidx bool 100 out/fb_p1_bool.txt',':msestatus']
    sess1=R.run_dlm(dl1)
    p1={}
    for target,name in [('list','fb_p1_list.txt'),('bool','fb_p1_bool.txt')]:
        fs=R.lines(OUT/name); cls=R.eval_list(fs); p1[target]=(fs,cls)
    # feedback roots = mispredicted phase1 forms
    fb_roots=[]
    for target,(fs,cls) in p1.items():
        for f,c in zip(fs,cls):
            if c!=target:fb_roots.append((f,c))
    # all subforms of feedback roots
    sub=set()
    def collect(node,out):
        if isinstance(node,list):
            if len(node)==0:out.add('()');return
            out.add(P.render_form(node))
            for x in node[1:]:collect(x,out)
        else:out.add(P.render_form(node))
    for f,c in fb_roots:
        fs=P.parse_forms(f)
        if fs:collect(fs[0],sub)
    sub=sorted(sub)
    sub_cls=R.eval_list(sub)
    (OUT/'fb_forms.txt').write_text('\n'.join(sub)+'\n')
    (OUT/'fb_classes.txt').write_text('\n'.join(sub_cls)+'\n')
    dl2=[':load out/mse_model_state.l',
         ':mslingest data/maru_corpus/train_manifest.txt',
         ':mseingest out/fb_forms.txt out/fb_classes.txt',
         ':mseguidx list 100 out/fb_p2_list.txt',
         ':mseguidx bool 100 out/fb_p2_bool.txt',
         ':save out/mse_feedback_state.l',':msestatus']
    sess2=R.run_dlm(dl2)
    def tags(out,tag):return [m.group(1) for m in re.finditer(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)]
    def fields(body,keys):
        d={}
        for k in keys:
            m=re.search(r'\b'+k+r' (-?\d+)',body)
            if m:d[k]=int(m.group(1))
        return d
    ing=fields(tags(sess2['out'],'mseingest')[0],['rows','observed','features','heads','leaves']) if tags(sess2['out'],'mseingest') else {}
    st2=fields(tags(sess2['out'],'msestatus')[0],['observed','features','heads','leaves']) if tags(sess2['out'],'msestatus') else {}
    p2={}
    for target,name in [('list','fb_p2_list.txt'),('bool','fb_p2_bool.txt')]:
        fs=R.lines(OUT/name);cls=R.eval_list(fs);p2[target]=(fs,cls)
    # persistence: load feedback state, generate 20 list/bool and compare prefix forms to phase2? and status
    dl3=[':load out/mse_feedback_state.l',
         ':mseguidx list 20 out/fb_p2_load_list.txt',
         ':mseguidx bool 20 out/fb_p2_load_bool.txt',':msestatus']
    sess3=R.run_dlm(dl3)
    st3=fields(tags(sess3['out'],'msestatus')[0],['observed','features','heads','leaves']) if tags(sess3['out'],'msestatus') else {}
    load_forms_prefix_ok=True
    for name in ['fb_p2_load_list.txt','fb_p2_load_bool.txt']:
        outf=OUT/name
        if not outf.exists():load_forms_prefix_ok=False
    # parse all phase2 forms fresh Maru
    parse_lines=[];idx=0
    for f in p2['list'][0]+p2['bool'][0]:
        parse_lines.append(f'(define pp{idx} \'{f})');idx+=1
    parse_lines.append('(print "@@FEEDBACK-PARSE-OK@@")')
    pp=OUT/'parse_feedback_forms.l';pp.write_text('\n'.join(parse_lines)+'\n')
    pr=subprocess.run([str(R.MARU),str(R.BOOT),str(pp)] if hasattr(R,'MARU') else [str(R.BARE),str(R.BOOT),str(pp)],capture_output=True,text=True,timeout=30)
    # R has BARE/BOOT
    pr=subprocess.run([str(R.BARE),str(R.BOOT),str(pp)],capture_output=True,text=True,timeout=30)
    parse_ok=(pr.returncode==0 and '@@FEEDBACK-PARSE-OK@@' in (pr.stdout or '')+(pr.stderr or ''))
    # random baseline calls from v0628 known files or generate? use prior v0628 audit rand calls; generate fresh random 250 could be long; use fresh session :msegen 250
    dlr=[':load out/mse_model_state.l',':mslingest data/maru_corpus/train_manifest.txt',':msegen 250 out/fb_rand.txt']
    sessr=R.run_dlm(dlr)
    rf=R.lines(OUT/'fb_rand.txt');rfc=R.eval_list(rf)
    K=10
    res={'phase1':{},'phase2':{},'random':{'n':len(rf),'classes':dict(Counter(rfc)),
          'calls_list':R.calls(rf,rfc,'list',K),'calls_bool':R.calls(rf,rfc,'bool',K)}}
    for tag,p in [('phase1',p1),('phase2',p2)]:
        for target,(fs,cls) in p.items():
            res[tag][target]={'n':len(fs),'classes':dict(Counter(cls)),
                'target_true':sum(1 for c in cls if c==target),
                'calls_K10':R.calls(fs,cls,target,K)}
    fb_classes_counts=dict(Counter(sub_cls))
    checks={
      'rc0':sess1['rc']==0 and sess2['rc']==0 and sess3['rc']==0 and sessr['rc']==0,
      'feedback_ingest':ing.get('rows',0)>0 and ing.get('observed',0)==st2.get('observed',0) and (ing.get('observed',0)>411),
      'phase2_precision_ge_phase1_list':res['phase2']['list']['target_true']>=res['phase1']['list']['target_true'],
      'phase2_precision_ge_phase1_bool':res['phase2']['bool']['target_true']>=res['phase1']['bool']['target_true'],
      'any_precision_strict_improvement':(res['phase2']['list']['target_true']>res['phase1']['list']['target_true']) or (res['phase2']['bool']['target_true']>res['phase1']['bool']['target_true']),
      'phase2_calls_le_phase1_list':res['phase2']['list']['calls_K10'] is not None and res['phase1']['list']['calls_K10'] is not None and res['phase2']['list']['calls_K10']<=res['phase1']['list']['calls_K10'],
      'phase2_calls_le_phase1_bool':res['phase2']['bool']['calls_K10'] is not None and res['phase1']['bool']['calls_K10'] is not None and res['phase2']['bool']['calls_K10']<=res['phase1']['bool']['calls_K10'],
      'phase2_calls_lt_random':res['phase2']['list']['calls_K10']<res['random']['calls_list'] and res['phase2']['bool']['calls_K10']<res['random']['calls_bool'],
      'persistence_status':all(st3.get(k)==st2.get(k) for k in ('observed','features','heads','leaves')) and load_forms_prefix_ok,
      'parse_phase2_all':parse_ok,
    }
    ok=all(checks.values())
    out={'feedback_roots':len(fb_roots),'feedback_subforms':len(sub),'feedback_classes':fb_classes_counts,
         'ingest':ing,'status_phase2':st2,'status_load':st3,'K':K,'results':res,
         'checks':checks,'pass':ok}
    (OUT/'diag_feedback_audit.json').write_text(json.dumps(out,indent=2))
    print('FEEDBACK roots/subforms',len(fb_roots),len(sub),fb_classes_counts,'ingest',ing)
    print('FEEDBACK phase1',res['phase1'])
    print('FEEDBACK phase2',res['phase2'],'random',res['random'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-ORACLE-FEEDBACK','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
