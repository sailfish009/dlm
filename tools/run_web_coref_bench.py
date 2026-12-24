#!/usr/bin/env python3
"""G-DLM-WEB-COREF: multi-turn web pronoun/coreference follow-ups in REPL."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.eval_cases import EVAL_PROMPTS
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
def strict_ok(text,cat):
    ok,why=passes_filters(text,None if cat=='hard_negative' else cat)
    if not ok:return False,why
    if cat not in ('hard_negative','nonsense_questions'):
        ok2,why2=has_required_category_vocab(text,cat)
        if not ok2:return False,why2
    if cat=='hard_negative' and not has_cat_vocab(text):return False,'no_cat'
    if count_words(text)<=6:return False,'short'
    return True,''
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def talks(out):return re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',out)
def parse_web(txt):
    if not txt.startswith('web|'):return None
    p=txt.split('|',4)
    if len(p)<5:return None
    return {'topic':p[1],'facts':int(p[2] or 0),'sources':p[3],'answer':p[4]}
def parse_normal(txt):
    if txt.startswith('web|') or txt.startswith('eval|') or txt.startswith('code|') or txt.startswith('edit|'):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    meow=Path('/research/dlm_v0.0646/out/dual_state_B.l');state=OUT/'web_coref_state.l'
    asksA=['what is water','tell me more about it','where is it',
           'what is atom','tell me about it','where is it','what is zebra']
    linesA=[f':load {meow}',':webreset',':webcycle 4 0',':webcycle 4 0']
    linesA += [f':talk {p}' for p in asksA]
    linesA += [f':talk {p}' for p,c in EVAL_PROMPTS]
    linesA += [':talk what is water',f':save {state}',':webstatus']
    rcA,outA,timeA=run_repl(linesA)
    tA=talks(outA)
    def i_talk(talks_list):
        return [parse_web(t) for t in talks_list]
    first=tA[:7]
    wresp=parse_web(first[0]);wmore=parse_web(first[1]);wwhere=parse_web(first[2])
    aresp=parse_web(first[3]);amore=parse_web(first[4]);awhere=parse_web(first[5])
    zebra=first[6]
    eval_talks=tA[7:7+len(EVAL_PROMPTS)]
    weak=strict=0;cat_ok=0;in_dom=0;hijack=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,eval_talks):
        nr=parse_normal(m)
        if nr is None:
            hijack.append([prompt,m])
            if cat!='hard_negative':in_dom+=1
            continue
        wok,_=passes_filters(nr['answer'],None if cat=='hard_negative' else cat)
        sok,why=strict_ok(nr['answer'],cat)
        weak+=int(wok);strict+=int(sok)
        if cat!='hard_negative':
            in_dom+=1
            if nr['pred']==cat:cat_ok+=1
    # after EVAL prompts: final what is water
    last_water=parse_web(tA[7+len(EVAL_PROMPTS)]) if len(tA)>7+len(EVAL_PROMPTS) else None
    # B load state only
    linesB=[f':load {state}',':talk tell me more about it',':talk where is it',':webstatus',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    tB=talks(outB)
    bmore=parse_web(tB[0]) if tB else None
    bwhere=parse_web(tB[1]) if len(tB)>1 else None
    stB=re.findall(r'@@CMD \(webstatus ([^\n]*?)\)@@',outB)
    # C no web control
    rcC,outC,timeC=run_repl([':webreset',':talk tell me more about it'])
    tC=talks(outC)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_direct_web_water':wresp is not None and wresp['facts']>0 and 'Water' in wresp['sources'] and wresp['topic']=='water',
      'A_followup_more_water':wmore is not None and wmore['facts']>0 and 'Water' in wmore['sources'] and wmore['topic']=='water',
      'A_followup_where_water':wwhere is not None and wwhere['facts']>0 and 'Water' in wwhere['sources'] and wwhere['topic']=='water',
      'A_direct_atom':aresp is not None and aresp['facts']>0 and 'Atom' in aresp['sources'] and aresp['topic']=='atom',
      'A_followup_more_atom':amore is not None and amore['facts']>0 and 'Atom' in amore['sources'] and amore['topic']=='atom',
      'A_followup_where_atom':awhere is not None and awhere['facts']>0 and 'Atom' in awhere['sources'] and awhere['topic']=='atom',
      'A_unknown_fallback':not zebra.startswith('web|'),
      'A_meow_no_hijack':len(hijack)==0,
      'A_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'A_state_saved':state.exists() and 'pv-wd-saved-sfacts' in state.read_text(errors='ignore'),
      'B_persisted_followup_more':bmore is not None and bmore['facts']>0 and 'Water' in bmore['sources'] and bmore['topic']=='water',
      'B_persisted_followup_where':bwhere is not None and bwhere['facts']>0 and 'Water' in bwhere['sources'] and bwhere['topic']=='water',
      'B_no_web_learning_commands':all(':webcycle' not in x and ':wdcollect' not in x for x in linesB),
      'C_control_no_web_route':bool(tC) and not tC[0].startswith('web|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0657','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'first':first,'last_water':last_water,'meow_weak':weak,'meow_strict':strict,
              'meow_cat':cat_ok,'meow_in_dom':in_dom,'hijack':hijack},
         'B':{'talks':tB,'webstatus':stB},'C':{'talks':tC},'checks':checks,'pass':ok}
    (OUT/'web_coref_audit.json').write_text(json.dumps(res,indent=2))
    print('WC timing',res['timing'])
    print('WC A first',first)
    print('WC A last_water',last_water,'meow',weak,strict,cat_ok,'/',in_dom,'hijack',len(hijack))
    print('WC B',tB,stB,'C',tC)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-WEB-COREF','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
