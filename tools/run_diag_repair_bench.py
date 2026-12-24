#!/usr/bin/env python3
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
MARU_ROOT=Path('/research/maru_v0.0027'); BARE=MARU_ROOT/'runtime/maru-socket'; BOOT=MARU_ROOT/'src/maru/boot.l'
OUT=ROOT/'out'; TMP=OUT/'repair_eval_tmp'
def run_dlm(lines,timeout=300):
    maru=require_runtime(); cmd=[maru]+channel_files(root=ROOT)+[str(ROOT/'src/agent/maru_eval_learn_run.l')]
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT))
    return {'rc':p.returncode,'out':(p.stdout or '')+(p.stderr or '')}
def eval_fresh(form,idx):
    TMP.mkdir(parents=True,exist_ok=True)
    path=TMP/f'f_{idx}.l'; path.write_text(f'(print "@@MSEOR " (onerr "ERR" {form}) "@@\\n")\n')
    try:
        p=subprocess.run([str(BARE),str(BOOT),str(path)],capture_output=True,text=True,timeout=5)
        out=(p.stdout or '')+(p.stderr or '');rc=p.returncode
        if rc!=0:
            if 'encode/symbol' in out or 'failed for' in out:return 'err-symbol'
            if rc in (-11,139):return 'err-segv'
            if rc in (-8,136):return 'err-fpe'
            return 'err-exit'
        m=re.search(r'@@MSEOR (.*?)@@',out,re.S)
        if not m:return 'err-soft'
        v=m.group(1).strip()
        if v=='ERR':return 'err-soft'
        if v=='true':return 'bool'
        if v=='false' or v=='()':return 'nil'
        if re.fullmatch(r'-?\d+',v):return 'num-zero' if v=='0' else 'num'
        if v.startswith('(') and v.endswith(')'):return 'list'
        if v.startswith('"'):return 'str'
        return 'other'
    except subprocess.TimeoutExpired:return 'err-exit'
def eval_list(forms):
    with ThreadPoolExecutor(max_workers=16) as ex:
        return list(ex.map(lambda t:eval_fresh(t[1],t[0]),list(enumerate(forms))))
def lines(path):return [x.strip() for x in Path(path).read_text().splitlines() if x.strip()]
def calls(forms,cls,target,K):
    got=0
    for i,c in enumerate(cls):
        if c==target:got+=1
        if got>=K:return i+1
    return None
def main():
    OUT.mkdir(exist_ok=True)
    if TMP.exists():
        for p in TMP.glob('*.l'):p.unlink()
    for nm in ['base_list.txt','base_bool.txt','rep_list.txt','rep_bool.txt','rand_forms.txt']:
        p=OUT/nm
        if p.exists():p.unlink()
    dl_base=[':load out/mse_model_state.l',
             ':mslingest data/maru_corpus/train_manifest.txt',
             ':mseguide list 100 out/base_list.txt',
             ':mseguide bool 100 out/base_bool.txt']
    dl_rep=[':load out/mse_model_state.l',
            ':mslingest data/maru_corpus/train_manifest.txt',
            ':mseguidx list 100 out/rep_list.txt',
            ':mseguidx bool 100 out/rep_bool.txt']
    dl_rand=[':load out/mse_model_state.l',
             ':mslingest data/maru_corpus/train_manifest.txt',
             ':msegen 250 out/rand_forms.txt']
    sess_b=run_dlm(dl_base); sess_r=run_dlm(dl_rep); sess_u=run_dlm(dl_rand)
    groups={}
    for name,path in [('base_list','out/base_list.txt'),('base_bool','out/base_bool.txt'),
                      ('rep_list','out/rep_list.txt'),('rep_bool','out/rep_bool.txt'),
                      ('rand','out/rand_forms.txt')]:
        groups[name]=lines(ROOT/path)
    allf=[]; offsets={}
    for name in ['base_list','base_bool','rep_list','rep_bool','rand']:
        offsets[name]=(len(allf),len(groups[name]))
        allf.extend(groups[name])
    all_cls=eval_list(allf)
    cls_by={}
    for name,(st,n) in offsets.items():cls_by[name]=all_cls[st:st+n]
    from collections import Counter
    K=10
    res={}
    for name in ['base_list','base_bool','rep_list','rep_bool','rand']:
        fs=groups[name];cls=cls_by[name]
        target='list' if 'list' in name else ('bool' if 'bool' in name else None)
        res[name]={'n':len(fs),'classes':dict(Counter(cls)),
                   'true_list':sum(1 for c in cls if c=='list') if target=='list' else None,
                   'true_bool':sum(1 for c in cls if c=='bool') if target=='bool' else None,
                   'calls_list_K10':calls(fs,cls,'list',K) if name=='rand' else (calls(fs,cls,'list',K) if target=='list' else None),
                   'calls_bool_K10':calls(fs,cls,'bool',K) if name=='rand' else (calls(fs,cls,'bool',K) if target=='bool' else None)}
    # parse repair forms
    parse_ok=True
    parse_lines=[];idx=0
    for f in groups['rep_list']+groups['rep_bool']:
        parse_lines.append(f'(define pp{idx} \'{f})');idx+=1
    parse_lines.append('(print "@@REPAIR-PARSE-OK@@")')
    ppath=OUT/'parse_repair_forms.l';ppath.write_text('\n'.join(parse_lines)+'\n')
    pr=subprocess.run([str(BARE),str(BOOT),str(ppath)],capture_output=True,text=True,timeout=30)
    parse_ok=(pr.returncode==0 and '@@REPAIR-PARSE-OK@@' in (pr.stdout or '')+(pr.stderr or ''))
    checks={
      'rc0':sess_b['rc']==0 and sess_r['rc']==0 and sess_u['rc']==0,
      'generated':all(res[k]['n']>=K for k in ['base_list','base_bool','rep_list','rep_bool','rand']),
      'parse_repair_all':parse_ok,
      'list_repair_precision_ge_base':res['rep_list']['true_list']>=res['base_list']['true_list'],
      'bool_repair_precision_ge_base':res['rep_bool']['true_bool']>=res['base_bool']['true_bool'],
      'list_repair_calls_lt_random':res['rep_list']['calls_list_K10'] is not None and res['rand']['calls_list_K10'] is not None and res['rep_list']['calls_list_K10']<res['rand']['calls_list_K10'],
      'bool_repair_calls_lt_random':res['rep_bool']['calls_bool_K10'] is not None and res['rand']['calls_bool_K10'] is not None and res['rep_bool']['calls_bool_K10']<res['rand']['calls_bool_K10'],
      'no_retrain':all(':mseingest' not in x for x in dl_base+dl_rep+dl_rand),
    }
    ok=all(checks.values())
    (OUT/'diag_repair_audit.json').write_text(json.dumps({'K':K,'results':res,'checks':checks,'pass':ok},indent=2))
    print('REPAIR base_list',res['base_list'],'rep_list',res['rep_list'])
    print('REPAIR base_bool',res['base_bool'],'rep_bool',res['rep_bool'],'rand',res['rand'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-GUIDE-REPAIR','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
