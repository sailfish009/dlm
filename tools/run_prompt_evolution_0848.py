#!/usr/bin/env python3
"""G-DLM-PROMPT-EVOLUTION-0848: S1 chooses evolving prompt styles/feedback for S1<->DLM Horn dialogue; measures prompt-change effect against fixed plain baseline."""
import argparse, hashlib, importlib.util, json, random, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0847'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0848.jsonl'; PREV=Path('/research/dlm_v0.0847/data/dialogue_timeseries_0847.jsonl')
sys.path.insert(0,str(ROOT/'tools')); import run_superintelligence1_deduction_assist as ded
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
spec2=importlib.util.spec_from_file_location('rep847','/research/dlm_v0.0847/tools/replicate_transfer_0847.py')
rep847=importlib.util.module_from_spec(spec2); spec2.loader.exec_module(rep847)
rep847.ROOT=ROOT; rep847.LEDGER=LEDGER; rep847.OUT=OUT; rep847.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
STYLES={
 'plain':'Choose the rule structure that derives exactly the target positives from the facts and excludes all negatives.',
 'reasoning_steps':'First compare each candidate rule body against every positive target; then reject any candidate that derives a negative target or misses a positive; choose the exact rule.',
 'contrastive':'Avoid one-hop, reversed-edge, or single-atom candidates when the targets require paths of length two or more; prefer recursive/transitive structures that cover all positive targets.',
 'fewshot':'Use this structural example: reach(?x,?z) :- edge(?x,?z); reach(?x,?z) :- edge(?x,?y) & reach(?y,?z). Choose the candidate with the same complete structural role for the task.',
 'feedback_summary':'Use the previous round failure summary below: avoid candidates that caused those missing-positive or forbidden-negative counterexamples; choose the rule that fixes them.',
}
def build_prompt(task,g,style,history_summary):
    parts=[ded.task_prompt(task)]
    parts.append('Prompt style: '+style+'\n'+STYLES[style])
    if history_summary: parts.append('Dialogue history / previous-round counterexamples:\n'+'\n'.join(history_summary))
    else: parts.append('Shared verified rule library is empty.')
    parts.append('DLM guide: '+g)
    return '\n'.join(parts)
def run_round(guide,llm,tasks,label,style,history_summary,add_style_check=False):
    history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
    initial=0; recovered=0; attempts_total=0; final_sound=0; rows=[]; counterexamples=[]; prompt_digests=[]
    for ti,task in enumerate(tasks,1):
        opts=task['options']; g=base.strip_tag(guide.task(ti)); R('DLM-guide',g)
        remaining=list(range(len(opts))); attempts=0; accepted=False; fb=''
        while remaining and attempts<len(opts):
            attempts+=1; attempts_total+=1
            prompt=build_prompt(task,g,style,history_summary)
            if attempts>1: prompt+='\nDLM kernel feedback: '+fb
            prompt_digests.append(hashlib.sha256(prompt.encode()).hexdigest()[:12])
            best,scores=llm.choose(prompt,[ded.canon_ruleset(opts[i]) for i in remaining])
            pick=remaining.pop(best); opt=opts[pick]
            R('Superintelligence-1',f"{label} style={style} task={task['name']} attempt={attempts} candidate_{pick+1} scores={[round(x,3) for x in scores]}")
            ok=ded.HornKernel(opt).satisfies(opt,task['facts'],task['pos'],task['neg'])
            if ok:
                fbt=base.strip_tag(guide.feedback(task['name'],attempts,'verified','none')); R('DLM-guide',fbt)
                final_sound+=1; accepted=True
                if attempts==1: initial+=1
                else: recovered+=1
                break
            code=base.counterexample(task,opt); counterexamples.append({'task':task['name'],'attempt':attempts,'code':code})
            fb=base.strip_tag(guide.feedback(task['name'],attempts,'rejected',code)); R('DLM-guide',fb)
            R('DLM-kernel',f"{label} task={task['name']} rejected counterexample={code}")
        rows.append({'task':task['name'],'attempts':attempts,'first_attempt_correct':(attempts==1),'accepted':accepted})
    tr=OUT/f'prompt_evolution_{label}_transcript.txt'; js=OUT/f'prompt_evolution_{label}_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    js.write_text(json.dumps({'label':label,'style':style,'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'attempts_total':attempts_total,
        'mean_checks':round(attempts_total/len(tasks),3),'prompt_digest_count':len(set(prompt_digests)),'counterexamples':counterexamples,'rows':rows,'history':history},ensure_ascii=False,indent=2))
    rec={'kind':'prompt_evolution_round','label':label,'version':'dlm_v0.0848','timestamp':now(),
         'metrics':{'style':style,'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'tasks':len(tasks),'attempts_total':attempts_total,
                    'mean_checks':round(attempts_total/len(tasks),3),'distinct_prompt_digests':len(set(prompt_digests)),'history_entries':len(history_summary),'counterexample_count':len(counterexamples)},
         'transcript':str(tr),'transcript_sha256':sha(tr),'json_sha256':sha(js)}
    ledger_append(rec); return rec,counterexamples
def choose_style(guide,llm,round_i,prev_metrics,prev_counterexamples):
    descs=[]
    options=list(STYLES.keys())
    hist=('Previous round: first_attempt='+str(prev_metrics.get('initial_correct'))+'/12 mean_checks='+str(prev_metrics.get('mean_checks'))+' counterexamples='+str(prev_counterexamples)) if prev_metrics else 'No previous round yet; choose a prompt style to lead the S1<->DLM dialogue.'
    prompt='You are Superintelligence-1 choosing the next prompt style for a deductive dialogue round '+str(round_i)+'.\n'+hist+'\nChoose the prompt style that should lead the next round.'
    opts=[style+' - '+STYLES[style] for style in options]
    best,scores=llm.choose(prompt,opts)
    style=options[best]
    # DLM guide validation with retry if rejected
    msg=base.strip_tag(guide.cmd(':pecheck '+style)) if False else base.strip_tag(guide.prompt_style(style))
    if 'accepted' not in msg:
        # try remaining styles once
        rem=[s for s in options if s!=style]
        b2,s2=llm.choose(prompt,[s+' - '+STYLES[s] for s in rem])
        style=rem[b2]; msg=base.strip_tag(guide.prompt_style(style))
    return style,msg,[round(x,3) for x in scores],hist
# extend GuideDLM with prompt_style method dynamically
def _prompt_style(self,style): return self.cmd(':pecheck '+style)
base.GuideDLM.prompt_style=_prompt_style
def check_and_report():
    rows=ledger_lines(); pe=[r for r in rows if r.get('kind')=='prompt_evolution_round']; checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=32)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0847']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=['baseline_fixed_plain','adaptive_round1','adaptive_round2','adaptive_round3','adaptive_round4']
    by={r['label']:r for r in pe}
    checks['five_pe_records']=(all(l in by for l in labels))
    checks['all_final_sound_12']=(all(by[l]['metrics'].get('final_sound')==12 for l in labels if l in by))
    checks['adaptive_styles_recorded']=(all(by[l]['metrics'].get('style') in STYLES for l in labels[1:] if l in by))
    checks['prompt_variation_recorded']=(any(by[l]['metrics'].get('distinct_prompt_digests',0)>=2 for l in labels if l in by))
    report=OUT/'prompt_evolution_0848_report.txt'
    lines=['S1-DRIVEN PROMPT EVOLUTION (v0.0848) — fixed plain baseline vs S1-selected evolving prompt styles','']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"  {l}: style={m.get('style')} first_attempt={m.get('initial_correct')}/12 recovered={m.get('recovered')} final={m.get('final_sound')}/12 mean_checks={m.get('mean_checks')} prompt_digests={m.get('distinct_prompt_digests')} hist_entries={m.get('history_entries')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'prompt_evolution_0848.json'
    js.write_text(json.dumps({'version':'dlm_v0.0848','gate':'G-DLM-PROMPT-EVOLUTION-0848','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'rounds':[{'label':l,**by[l]['metrics']} for l in labels if l in by]},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        tasks=rep847.make_tasks()
        guide=base.GuideDLM(); llm=base.LLMChoice()
        rec,ce=run_round(guide,llm,tasks,'baseline_fixed_plain','plain',[])
        print('APPEND baseline_fixed_plain first',rec['metrics']['initial_correct'],'mean',rec['metrics']['mean_checks'])
        prev_metrics=rec['metrics']; prev_ce=ce; history_summary=[]
        for ri in (1,2,3,4):
            style,msg,sc,hist=choose_style(guide,llm,ri,prev_metrics,prev_ce)
            print('STYLE round',ri,'=',style,'guide=',msg[:80])
            # dynamic history summary: include abbreviated counterexamples from previous round, plus previous style/metrics
            history_summary=[f"Previous style={prev_metrics.get('style')} first={prev_metrics.get('initial_correct')}/12 mean_checks={prev_metrics.get('mean_checks')}"]
            if prev_ce: history_summary.append('Previous counterexamples: '+', '.join(c['code'] for c in prev_ce[:6]))
            rec,ce=run_round(guide,llm,tasks,f'adaptive_round{ri}',style,history_summary)
            print('APPEND adaptive_round',ri,'style',style,'first',rec['metrics']['initial_correct'],'mean',rec['metrics']['mean_checks'],'prompt_digests',rec['metrics']['distinct_prompt_digests'])
            prev_metrics=rec['metrics']; prev_ce=ce
        guide.close()
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0848','gate':'G-DLM-PROMPT-EVOLUTION-0848','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_prompt_evolution_0848.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'prompt_evolution_0848_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_prompt_evolution_0848.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0848','gate':'G-DLM-PROMPT-EVOLUTION-0848','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'prompt_evolution_0848_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('PROMPT checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('PROMPT manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-PROMPT-EVOLUTION-0848','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
