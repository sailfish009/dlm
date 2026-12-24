#!/usr/bin/env python3
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
MARU_ROOT=Path('/research/maru_v0.0027'); BARE=MARU_ROOT/'runtime/maru-socket'; BOOT=MARU_ROOT/'src/maru/boot.l'
OUT=ROOT/'out'; TMP=OUT/'guide_eval_tmp'
def run_dlm(lines,timeout=300):
    maru=require_runtime()
    cmd=[maru]+channel_files(root=ROOT)+[str(ROOT/'src/agent/maru_eval_learn_run.l')]
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT))
    return {'rc':p.returncode,'out':(p.stdout or '')+(p.stderr or '')}
def eval_fresh(form,idx):
    TMP.mkdir(parents=True,exist_ok=True)
    path=TMP/f'f_{idx}.l'
    path.write_text(f'(print "@@MSEOR " (onerr "ERR" {form}) "@@\\n")\n')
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
def calls_to_collect(forms,classes,target,K):
    got=0;calls=0
    for i,c in enumerate(classes):
        calls+=1
        if c==target:got+=1
        if got>=K:return calls
    return None
def main():
    OUT.mkdir(exist_ok=True)
    if TMP.exists():
        for p in TMP.glob('*.l'):p.unlink()
    for nm in ['mse_base_forms.txt','mse_guide_list.txt','mse_guide_bool.txt']:
        p=OUT/nm
        if p.exists():p.unlink()
    dlm_lines=[':load out/mse_model_state.l',
               ':mslingest data/maru_corpus/train_manifest.txt',
               ':msegen 250 out/mse_base_forms.txt',
               ':mseguide list 30 out/mse_guide_list.txt',
               ':mseguide bool 30 out/mse_guide_bool.txt',':msestatus']
    sess=run_dlm(dlm_lines)
    base=lines(OUT/'mse_base_forms.txt'); gl=lines(OUT/'mse_guide_list.txt'); gb=lines(OUT/'mse_guide_bool.txt')
    base_cls=eval_list(base); gl_cls=eval_list(gl); gb_cls=eval_list(gb)
    K=10
    base_list_calls=calls_to_collect(base,base_cls,'list',K)
    guide_list_calls=calls_to_collect(gl,gl_cls,'list',K)
    base_bool_calls=calls_to_collect(base,base_cls,'bool',K)
    guide_bool_calls=calls_to_collect(gb,gb_cls,'bool',K)
    # fresh-Maru parse check for all guided forms in one script
    parse_lines=[]
    idx=0
    for f in gl+gb:
        parse_lines.append(f'(define gq{idx} \'{f})')
        idx+=1
    parse_lines.append('(print "@@GUIDE-PARSE-OK@@")')
    ppath=OUT/'parse_guided_forms.l';ppath.write_text('\n'.join(parse_lines)+'\n')
    pres=subprocess.run([str(BARE),str(BOOT),str(ppath)],capture_output=True,text=True,timeout=20)
    parse_ok=(pres.returncode==0 and '@@GUIDE-PARSE-OK@@' in (pres.stdout or '')+(pres.stderr or ''))
    from collections import Counter
    checks={
      'rc0':sess['rc']==0,
      'generated_counts':len(base)>=100 and len(gl)>=K and len(gb)>=K,
      'fresh_parse_ok':parse_ok,
      'list_oracle_reduced':guide_list_calls is not None and base_list_calls is not None and guide_list_calls<base_list_calls,
      'bool_oracle_reduced':guide_bool_calls is not None and base_bool_calls is not None and guide_bool_calls<base_bool_calls,
      'no_retrain':all(':mseingest' not in x for x in dlm_lines),
    }
    ok=all(checks.values())
    res={'K':K,'base_forms':len(base),'guide_list':len(gl),'guide_bool':len(gb),
         'base_classes':dict(Counter(base_cls)),'guide_list_classes':dict(Counter(gl_cls)),'guide_bool_classes':dict(Counter(gb_cls)),
         'base_list_calls':base_list_calls,'guide_list_calls':guide_list_calls,
         'base_bool_calls':base_bool_calls,'guide_bool_calls':guide_bool_calls,
         'parse_ok':parse_ok,'dlm_lines':dlm_lines,'checks':checks,'pass':ok}
    (OUT/'diag_guide_gen_audit.json').write_text(json.dumps(res,indent=2))
    print('GUIDE base/list/bool',len(base),len(gl),len(gb),'parse',parse_ok)
    print('GUIDE classes base',dict(Counter(base_cls)),'gl',dict(Counter(gl_cls)),'gb',dict(Counter(gb_cls)))
    print('GUIDE calls K',K,'list base/guide',base_list_calls,guide_list_calls,'bool base/guide',base_bool_calls,guide_bool_calls)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-GUIDE-GEN','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
