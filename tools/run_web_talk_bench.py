#!/usr/bin/env python3
"""G-DLM-WEBTALK: web-grounded NL dialogue routing in dual REPL."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.eval_cases import EVAL_PROMPTS
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
STATE_IN=Path('/research/dlm_v0.0646/out/dual_state_B.l')
STATE_OUT=OUT/'webtalk_state.l'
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
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/web_cycle_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_web(txt):
    if not txt.startswith('web|'):return None
    p=txt.split('|',4)
    if len(p)<5:return None
    return {'topic':p[1],'facts':int(p[2] or 0),'sources':p[3],'answer':p[4]}
def parse_normal(txt):
    if txt.startswith('web|'):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    linesA=[f':load {STATE_IN}',':webreset',':talk what is atom',
            ':webcycle 4 0',':webcycle 4 0',
            ':talk what is atom',':talk tell me about water',':talk what is zebra',
            ':talk what did it return',':talk hey miso are you there',':webstatus']
    linesA += [f':talk {p}' for p,c in EVAL_PROMPTS]
    linesA += [f':save {STATE_OUT}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    talksA=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outA)
    cycles=re.findall(r'@@CMD \(webcycle k (\d+) pages (\d+) newobs (\d+) tests (\d+) pass (\d+) failed (\d+) failtopics \(([^)]*)\) live (\d+) cache (\d+)\)@@',outA)
    stA=re.findall(r'@@CMD \(webstatus ([^\n]*?)\)@@',outA)
    if len(talksA)<6+len(EVAL_PROMPTS):
        print('missing talks',len(talksA));print(outA[-2000:]);sys.exit(1)
    before=parse_normal(talksA[0]); atom_w=parse_web(talksA[1]) or parse_normal(talksA[1])
    water_w=parse_web(talksA[2]) or parse_normal(talksA[2])
    zebra=parse_normal(talksA[3]) or parse_web(talksA[3])
    context=talksA[4];persona=parse_normal(talksA[5]) or parse_web(talksA[5])
    meow_talks=talksA[6:6+len(EVAL_PROMPTS)]
    weak=strict=0;cat_ok=0;in_dom=0
    for (prompt,cat),m in zip(EVAL_PROMPTS,meow_talks):
        nr=parse_normal(m)
        if nr is None: # web route hit an eval prompt unexpectedly
            weak+=0;strict+=0
            if cat!='hard_negative':in_dom+=1
            continue
        wok,_=passes_filters(nr['answer'],None if cat=='hard_negative' else cat)
        sok,why=strict_ok(nr['answer'],cat)
        weak+=int(wok);strict+=int(sok)
        if cat!='hard_negative':
            in_dom+=1
            if nr['pred']==cat:cat_ok+=1
    linesB=[f':load {STATE_OUT}',':webstatus',':talk what is atom',':talk tell me about water',
            ':talk what did it return',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    talksB=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outB)
    stB=re.findall(r'@@CMD \(webstatus ([^\n]*?)\)@@',outB)
    statusB=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outB)
    linesC=[':webstatus',':talk what is atom',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    talksC=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outC)
    stC=re.findall(r'@@CMD \(webstatus ([^\n]*?)\)@@',outC)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'before_cycle_fallback':before is not None and not talksA[0].startswith('web|') and before['support']>0,
      'cycle_two_selftests':len(cycles)>=2 and cycles[0][1]=='4' and cycles[1][1]=='8' and int(cycles[1][3])==int(cycles[1][2]) and int(cycles[1][4])>=int(cycles[1][3])-1,
      'after_cycles_atom_web':parse_web(talksA[1]) is not None and parse_web(talksA[1])['facts']>0 and 'Atom' in parse_web(talksA[1])['sources'] and parse_web(talksA[1])['topic']=='atom',
      'after_cycles_water_web':parse_web(talksA[2]) is not None and parse_web(talksA[2])['facts']>0 and 'Water' in parse_web(talksA[2])['sources'] and parse_web(talksA[2])['topic']=='water',
      'unknown_topic_fallback':not talksA[3].startswith('web|') and zebra is not None,
      'context_followup':context=='it returned 3.',
      'persona_fallback':not talksA[5].startswith('web|') and persona is not None and persona['support']>0,
      'meow_38_unchanged':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'A_webstatus':bool(stA and stA[-1].startswith('2|29|28|8|29|29')),
      'B_load_persists_web':bool(stB and stB[0].startswith('2|29|28|8|29|29')) and len(talksB)>=3 and parse_web(talksB[0]) is not None and 'Atom' in parse_web(talksB[0])['sources'] and parse_web(talksB[1]) is not None and 'Water' in parse_web(talksB[1])['sources'],
      'B_context_persists':len(talksB)>=3 and talksB[2]=='it returned 3.',
      'B_dual_history_persists':bool(statusB and int(statusB[-1].split('|')[2])>=4),
      'B_no_web_learning_commands':all(':webcycle' not in x and ':wdcollect' not in x for x in linesB),
      'C_control_empty_fallback':bool(stC and stC[0].startswith('0|')) and bool(talksC) and talksC[0]=='hello.',
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0648','timing':{'A':timeA,'B':timeB,'C':timeC},
         'cycles':cycles,'A':{'before':talksA[0],'after_atom':talksA[1],'after_water':talksA[2],
                              'zebra':talksA[3],'context':context,'persona':talksA[5],
                              'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,
                              'meow_in_dom':in_dom,'webstatus':stA},
         'B':{'talk':talksB,'webstatus':stB,'dualstatus':statusB},
         'C':{'talk':talksC,'webstatus':stC},
         'checks':checks,'pass':ok}
    (OUT/'webtalk_audit.json').write_text(json.dumps(res,indent=2))
    print('WEBTALK timing',res['timing'],'cycles',cycles)
    print('WEBTALK A before',talksA[0][:80],'atom',talksA[1][:90],'water',talksA[2][:90],'zebra',talksA[3][:60])
    print('WEBTALK A meow weak/strict/cat',weak,strict,cat_ok,'/',in_dom,'webstatus',stA[-1] if stA else None)
    print('WEBTALK B',talksB,'status',stB,statusB)
    print('WEBTALK C',talksC,stC)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-WEBTALK','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
