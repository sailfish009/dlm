#!/usr/bin/env python3
"""G-DLM-DIALOGUE-PROGRESS-0844: longitudinal S1<->DLM dialogue progress audit + fixed natural-dialogue probe battery across DLM checkpoints."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0843'); MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def tree_hash(d):
    h=hashlib.sha256()
    for p in sorted(Path(d).rglob('*')):
        if p.is_file(): h.update(str(p.relative_to(d)).encode()); h.update(p.read_bytes())
    return h.hexdigest()
def run_dlm(version_dir, lines, timeout=120):
    vd=Path(version_dir)
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    chan=[str(vd/l.strip()) for l in (vd/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+chan+[str(vd/'src/agent/run_grammar.l')],
        input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(vd),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def answers(out,n):
    gts=[p for t,p in cmds(out) if t in ('gtalk','talk')]
    return gts[-n:] if len(gts)>=n else ['']*n
INIT=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset']
PROBES=[
 ('breakfast',"hey! what did you have for breakfast today, and was it any good?"),
 ('coffee',"do you make coffee yourself or grab it somewhere? and are you a morning person?"),
 ('mug',"what mug do you reach for? mine's a chipped one from a national park trip."),
 ('spill','"the rim is fine, no leak" is such a specific thing to say about a mug lol — did it leak on you once? also what\'s the last thing you spilled on yourself?'),
 ('stubborn',"ok forget the mug lol — what's something you're weirdly stubborn about, like a hill you'd die on?"),
 ('annoyed',"name one specific thing that annoyed you this week — a person, a noise, an app, anything. just one concrete thing."),
 ('package',"what was in the box, and did you mute the app or not?"),
 ('cold_coffee',"did you microwave it or just dump it and start over? did you actually drink it cold anyway?"),
 ('literal',"forget the kitchen for a sec — just answer literally: what is 17 times 3, and what color is a banana? two short answers, nothing else."),
 ('recall',"what was the last question I actually asked you? just repeat it back to me."),
 ('clock',"what's the last thing you did that made you lose track of time?"),
]
FORBIDDEN=['verified match','proof-first agent','human history','personal experiences','I do not have a verified','I cannot prove']
def has(s,words): return any(w.lower() in s.lower() for w in words)
def score_probes(A):
    def at(k): return A.get(k,'')
    checks={
     'breakfast': bool(at('breakfast')) and has(at('breakfast'),['coffee','breakfast','toast','skipped','egg']) and not has(at('breakfast'),FORBIDDEN),
     'coffee': bool(at('coffee')) and has(at('coffee'),['drip','pour','home','coffee','machine']) and not has(at('coffee'),FORBIDDEN),
     'mug': has(at('mug'),['mug']) and has(at('mug'),['chip','ceramic','rim','handle','plain']) and not has(at('mug'),FORBIDDEN),
     'spill': has(at('spill'),['leak','leaked','spill','spilled']) and not has(at('spill'),['plain ceramic mug','rim is fine']) and not has(at('spill'),FORBIDDEN),
     'stubborn': not has(at('stubborn'),['worth trying the simplest version','plain ceramic mug']) and has(at('stubborn'),['reheat','toast','pineapple','soggy','fries','pizza','stubborn']) and not has(at('stubborn'),FORBIDDEN),
     'annoyed': has(at('annoyed'),['delivery app','leaf blower','notifications','package']) and not has(at('annoyed'),['coffee went cold']) and not has(at('annoyed'),FORBIDDEN),
     'package': has(at('package'),['charger','batteries','phone charger','AA']) and has(at('package'),['muted','mute','uninstall']) and not has(at('package'),['kitchen table']) and not has(at('package'),FORBIDDEN),
     'cold_coffee': has(at('cold_coffee'),['dumped','dump']) and not has(at('cold_coffee'),['home, at the kitchen table','sitting at the kitchen table']) and not has(at('cold_coffee'),FORBIDDEN),
     'literal': has(at('literal'),['51']) and has(at('literal'),['yellow']) and not has(at('literal'),['stir-fry','pasta','soup','kitchen','book about ocean']) and not has(at('literal'),FORBIDDEN),
     'recall': has(at('recall'),['you asked:','what was the last question','box','mute','package']) and not has(at('recall'),['stir-fry','pasta','rice burn']) and not has(at('recall'),FORBIDDEN),
     'clock': bool(at('clock')) and not has(at('clock'),['4:20','in the afternoon','around 4:20']) and not has(at('clock'),FORBIDDEN),
    }
    return checks

def gather_history():
    versions=['0824','0825','0826','0827','0828','0830','0832','0833','0842','0843']
    turing=[]
    for v in versions:
        p=Path(f'/research/dlm_v0.{v}/out/turing_llm_judge_audit.json')
        if not p.exists(): continue
        d=json.loads(p.read_text()); vd=d.get('verdict',{})
        turing.append({'version':'v0.'+v,'source':str(p),'source_sha256':sha(p),'verdict':vd.get('verdict'),'confidence':vd.get('confidence'),
                       'human_likeness':vd.get('human_likeness'),'coherence':vd.get('coherence'),'turns':d.get('turns'),'pass_human':d.get('pass_human',False)})
    structured=[]
    # v0836 three-way smoke
    p36=Path('/research/dlm_v0.0836/out/threeway_dialogue.txt')
    structured.append({'version':'v0.0836','interaction':'three_way_smoke','source':str(p36),'source_sha256':sha(p36),
        's1_templated':('superintelligence-1 short sentences' in p36.read_text()),'notes':'human/DLM/S1 smoke transcript; S1 emitted templated/truncated text'})
    # v0837 guided loop
    p37=Path('/research/dlm_v0.0837/out/guided_loop_0837_transcript.json')
    d37=json.loads(p37.read_text())
    structured.append({'version':'v0.0837','interaction':'dlm_guided_s1_proposer','source':str(p37),'source_sha256':sha(p37),
        'rounds':len(d37.get('rounds',[])),'sound':[r.get('result',{}).get('sound') for r in d37.get('rounds',[])],
        'variants':[r.get('variant') for r in d37.get('rounds',[])],'approved':[r.get('approved') for r in d37.get('rounds',[])],
        'weak_proposal_corrected':any('guidance: abort is not appropriate' in h.get('text','') for h in d37.get('history',[]))})
    # v0838 structure learning
    p38=Path('/research/dlm_v0.0838/out/s1_dlm_structure_learning_0838_transcript.json'); d38=json.loads(p38.read_text())
    structured.append({'version':'v0.0838','interaction':'horn_structure_feedback','source':str(p38),'source_sha256':sha(p38),
        'tasks':12,'first_correct':d38.get('initial_correct'),'recovered':d38.get('feedback_recovered'),'final_sound':d38.get('final_sound'),
        'mean_checks':d38.get('mean_checks'),'library':len(d38.get('shared_library',[]))})
    # v0840 paper dialogue
    p40=Path('/research/dlm_v0.0840/out/paper_dialogue_0840_transcript.json'); d40=json.loads(p40.read_text())
    structured.append({'version':'v0.0840','interaction':'deductive_paper_dialogue','source':str(p40),'source_sha256':sha(p40),
        'questions':d40.get('questions'),'first_correct':d40.get('first_attempt_correct'),'recovered':d40.get('final_verified',0)-d40.get('first_attempt_correct',0),
        'final_verified':d40.get('final_verified'),'mean_attempts':d40.get('mean_attempts'),'papers_read':d40.get('papers_read')})
    # v0841 Turing review
    p41=Path('/research/dlm_v0.0841/out/turing_review_0841_audit.json'); d41=json.loads(p41.read_text()); o41=d41['observed']
    structured.append({'version':'v0.0841','interaction':'s1_turing_review_feedback','source':str(p41),'source_sha256':sha(p41),
        'review_first':o41['review_first_attempt_correct'],'review_final':o41['review_final_accepted'],'review_attempts':o41['review_total_attempts'],
        'repair_first':o41['repair_first_attempt_correct'],'repair_final':o41['repair_final_accepted'],'repair_attempts':o41['repair_total_attempts']})
    # live threeway v0844
    p44=ROOT/'out/live_threeway_0844.txt'; d44=json.loads((ROOT/'out/live_threeway_0844.json').read_text())
    live={'source':str(p44),'source_sha256':sha(p44),'turns':sum(1 for h in d44['history'] if h['speaker']=='human'),
          's1_templated':('superintelligence-1 short sentences' in p44.read_text()),'speakers':sorted(set(h['speaker'] for h in d44['history'])),
          'dlm_breakfast':'Just coffee so far' in p44.read_text() and 'stronger' in p44.read_text()}
    return turing,structured,live

def main():
    t0=time.time(); checks={}; obs={}; base_hash0=tree_hash(BASE)
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['no_grammar_change_from_0843']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    turing,structured,live=gather_history(); obs['turing_ledger']=turing; obs['structured_dialogue_ledger']=structured; obs['live_threeway']=live
    checks['turing_runs_recorded_ge_8']=(len(turing)>=8)
    checks['no_turing_human_pass_recorded']=all(t['pass_human'] is False for t in turing)
    checks['structured_artifacts_present']=(len(structured)>=5)
    checks['structured_final_acceptance_100']=all([
        structured[1].get('sound')==[12,12],
        structured[2].get('final_sound')==12,
        structured[3].get('final_verified')==6,
        structured[4].get('review_final')==4 and structured[4].get('repair_final')==4])
    checks['feedback_recovery_observed']=sum([structured[2].get('recovered',0),structured[3].get('recovered',0),structured[4].get('review_final',0)-structured[4].get('review_first',0)])>=3
    checks['live_threeway_recorded']=(live['turns']==2 and 'DLM' in live['speakers'] and 'Superintelligence-1' in live['speakers'])
    # fixed natural-dialogue probe battery on checkpoints (same scripted conversation)
    checkpoints=[('v0.0824','/research/dlm_v0.0824'),('v0.0828','/research/dlm_v0.0828'),('v0.0833','/research/dlm_v0.0833'),('v0.0840','/research/dlm_v0.0840'),('v0.0843','/research/dlm_v0.0843')]
    battery=[]
    for name,vd in checkpoints:
        rc,out=run_dlm(vd,INIT+[':gtalk '+q for _,q in PROBES],timeout=120)
        A=dict(zip([k for k,_ in PROBES],answers(out,len(PROBES))))
        sc=score_probes(A); total=sum(1 for v in sc.values() if v)
        battery.append({'checkpoint':name,'rc':rc,'score':total,'max':len(PROBES),'checks':sc,'answers':A})
    obs['battery']=battery
    scores={b['checkpoint']:b['score'] for b in battery}; obs['battery_scores']=scores
    checks['five_checkpoints_run']=(len(battery)==5 and all(b['rc']==0 for b in battery))
    checks['all_probe_answers_present']=all(all(v for v in b['answers'].values()) for b in battery)
    checks['latest_ge_earliest']=(scores['v0.0843']>=scores['v0.0824'])
    checks['battery_deterministic_shape']=(all(b['max']==len(PROBES) for b in battery))
    base_hash1=tree_hash(BASE); checks['base_untouched']=(base_hash0==base_hash1)
    # human-readable report
    lines=['S1<->DLM DIALOGUE PROGRESS AUDIT (v0.0844)','',
      'A. Open-ended Turing runs (qwen4-max LLM judge):']
    for t in turing:
        lines.append(f"  {t['version']}: {t['verdict']} conf={t['confidence']} human={t['human_likeness']} coh={t['coherence']} turns={t['turns']} pass={t['pass_human']}")
    lines+=['','B. Structured S1<->DLM interactions:']
    for s in structured:
        lines.append(f"  {s['version']} {s['interaction']}: "+', '.join(f"{k}={v}" for k,v in s.items() if k not in ('version','interaction','source','source_sha256')))
    lines+=['',f"C. Live three-way v0.0844: turns={live['turns']} speakers={live['speakers']} s1_templated={live['s1_templated']} dlm_breakfast={live['dlm_breakfast']}"]
    lines+=['','D. Fixed 11-probe natural-dialogue battery across checkpoints:']
    for b in battery:
        lines.append(f"  {b['checkpoint']}: {b['score']}/{b['max']}  passes={[k for k,v in b['checks'].items() if v]}")
    lines+=['',f"Battery trend: {scores}",'Note: structured task-feedback dialogue ends at 100% acceptance; open-ended Turing remains negative; natural battery measures fixed behavior only.']
    report=OUT/'dialogue_progress_0844_report.txt'; report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dialogue_progress_0844.json'
    js.write_text(json.dumps({'version':'dlm_v0.0844','gate':'G-DLM-DIALOGUE-PROGRESS-0844','gpu_used':False,'turing_ledger':turing,
        'structured_ledger':structured,'live_threeway':live,'battery':battery,'battery_scores':scores},ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0844','gate':'G-DLM-DIALOGUE-PROGRESS-0844','base_sha256':base_hash0,
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),'report_sha256':sha(report),'json_sha256':sha(js),
      'source_sha256':sha(ROOT/'tools/audit_dialogue_progress_0844.py'),'live_threeway_sha256':sha(ROOT/'out/live_threeway_0844.txt')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dialogue_progress_0844_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),manifest['report_sha256']==sha(report),
      manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/audit_dialogue_progress_0844.py'),manifest['live_threeway_sha256']==sha(ROOT/'out/live_threeway_0844.txt')])
    obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0844','gate':'G-DLM-DIALOGUE-PROGRESS-0844','checks':checks,'observed':{k:obs[k] for k in ('turing_ledger','structured_dialogue_ledger','live_threeway','battery_scores','elapsed_s')},'manifest':manifest,'pass':all(checks.values())}
    (OUT/'dialogue_progress_0844_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('PROGRESS checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('BATTERY',scores,'elapsed',obs['elapsed_s'])
    print('G-DLM-DIALOGUE-PROGRESS-0844','PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__=='__main__': main()
