#!/usr/bin/env python3
"""G-DLM-WEBCYCLE: recursive web acquisition + self-test + persistence."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/web_cycle_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_ask(out):
    vals=[]
    for m in re.findall(r'@@CMD \(webask ([^\n]*?)\)@@',out):
        p=m.split('|',4)
        while len(p)<5:p.append('')
        vals.append({'topic':p[0],'facts':int(p[1] or 0),'abstain':p[2],'sources':p[3],'answer':p[4]})
    return vals
def parse_status(out):
    return re.findall(r'@@CMD \(webstatus ([^\n]*?)\)@@',out)
def main():
    state=OUT/'webcycle_state.l'
    # A: web cycles
    linesA=[':webreset',':webstatus',':webask what is atom',
            ':webcycle 4 0',':webstatus',':webask what is water',':webask what is atom',
            ':webcycle 4 0',':webstatus',':webask what is atom',':webask what is water',
            ':webask what is zebra',f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    asksA=parse_ask(outA);stsA=parse_status(outA)
    cycles=re.findall(r'@@CMD \(webcycle k (\d+) pages (\d+) newobs (\d+) tests (\d+) pass (\d+) failed (\d+) failtopics \(([^)]*)\) live (\d+) cache (\d+)\)@@',outA)
    # B: load state only
    linesB=[f':load {state}',':webstatus',':webask what is atom',':webask what is water',
            ':wdretract atom',':webask what is atom',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    asksB=parse_ask(outB);stsB=parse_status(outB)
    loadB=re.search(r'@@CMD \(loaded ([^\n]*?)\)@@',outB)
    # C: fresh control
    linesC=[':webstatus',':webask what is atom',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    asksC=parse_ask(outC);stsC=parse_status(outC)
    # helper indices A: asks before atom(0), water(1), atom after first(2), atom after second(3), water(4), zebra(5)
    def ask(lst,i):return lst[i] if i<len(lst) else {'topic':'','facts':0,'abstain':'','sources':'','answer':''}
    a_before_atom=ask(asksA,0);a_water1=ask(asksA,1);a_atom1=ask(asksA,2);a_atom2=ask(asksA,3);a_water2=ask(asksA,4);a_zebra=ask(asksA,5)
    cyc1_ok=bool(cycles and cycles[0][1]=='4' and int(cycles[0][2])>0 and int(cycles[0][3])==int(cycles[0][2]))
    cyc2_ok=bool(len(cycles)>=2 and cycles[1][1]=='8' and int(cycles[1][2])>0 and int(cycles[1][3])==int(cycles[1][2]))
    selftests_total=sum(int(c[3]) for c in cycles)
    pass_total=sum(int(c[4]) for c in cycles)
    fail_total=sum(int(c[5]) for c in cycles)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_two_cycles_pages8':len(cycles)>=2 and cycles[0][1]=='4' and cycles[1][1]=='8' and cyc1_ok and cyc2_ok,
      'A_obs_and_selftests':bool(stsA and len(stsA)>=3 and int(stsA[-1].split('|')[4])>=20 and selftests_total>=20 and pass_total>=0.9*selftests_total and fail_total==selftests_total-pass_total),
      'A_first_abstains':a_before_atom['facts']==0 and a_before_atom['abstain']=='yes',
      'A_after_first_water_answer':a_water1['facts']>0 and a_water1['abstain']=='no' and 'Water' in a_water1['sources'] and a_atom1['facts']==0,
      'A_after_second_atom_answer':a_atom2['facts']>0 and a_atom2['abstain']=='no' and 'Atom' in a_atom2['sources'] and a_water2['facts']>0,
      'A_unknown_abstains':a_zebra['facts']==0 and a_zebra['abstain']=='yes' and 'do not know' in a_zebra['answer'].lower(),
      'A_state_saved':state.exists() and state.stat().st_size>1000 and 'pv-wd-saved-sfacts' in state.read_text(errors='ignore'),
      'B_loads_state':bool(loadB) and bool(stsB) and stsB[0].split('|')[:2]==['2','29'] or (bool(stsB) and stsB[0].startswith('2|')),
      'B_persisted_answers':len(asksB)>=3 and ask(asksB,0)['facts']>0 and 'Atom' in ask(asksB,0)['sources'] and ask(asksB,1)['facts']>0 and 'Water' in ask(asksB,1)['sources'],
      'B_retraction_abstains':ask(asksB,2)['facts']==0 and ask(asksB,2)['abstain']=='yes',
      'B_dual_history_persisted':bool(re.search(r'@@CMD \(dualstatus (\d+)\|[^|]*\|(\d+)\|',outB)) and int(re.search(r'@@CMD \(dualstatus (\d+)\|[^|]*\|(\d+)\|',outB).group(2))>=2,
      'B_no_web_learning_commands':all(':webcycle' not in x and ':wdcollect' not in x for x in linesB),
      'C_control_empty_abstains':bool(stsC and stsC[0].startswith('0|')) and ask(asksC,0)['facts']==0 and ask(asksC,0)['abstain']=='yes',
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0647','timing':{'A':timeA,'B':timeB,'C':timeC},
         'cycles':cycles,'selftests_total':selftests_total,'pass_total':pass_total,'fail_total':fail_total,
         'A':{'asks':asksA,'webstatus':stsA},'B':{'load':loadB.group(0) if loadB else None,'asks':asksB,'webstatus':stsB},
         'C':{'asks':asksC,'webstatus':stsC},'checks':checks,'pass':ok}
    (OUT/'webcycle_audit.json').write_text(json.dumps(res,indent=2))
    print('WEBCYCLE timing',res['timing'],'cycles',cycles,'tests/pass/fail',selftests_total,pass_total,fail_total)
    print('WEBCYCLE A asks',[(x['topic'],x['facts'],x['abstain'],x['sources']) for x in asksA])
    print('WEBCYCLE B asks',[(x['topic'],x['facts'],x['abstain'],x['sources']) for x in asksB],'statusB',stsB[:1])
    print('WEBCYCLE C asks',[(x['topic'],x['facts'],x['abstain']) for x in asksC],'statusC',stsC[:1])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-WEBCYCLE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
