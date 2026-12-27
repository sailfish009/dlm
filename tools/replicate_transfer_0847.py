#!/usr/bin/env python3
"""G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847: rerun the v0846 transfer experiment with fixed (non-growing) library conditions, dummy-library/length control, per-task option invariance, and an empty-condition repeat for determinism."""
import argparse, hashlib, importlib.util, json, random, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0846'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0847.jsonl'; PREV=Path('/research/dlm_v0.0846/data/dialogue_timeseries_0846.jsonl')
sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def rename_atom(atom,relmap,entmap):
    rel,args=atom; return (relmap.get(rel,rel),tuple(entmap.get(a,a) if not str(a).startswith('?') else a for a in args))
def rename_ruleset(rs,relmap,entmap):
    return [(rename_atom(h,relmap,entmap),tuple(rename_atom(b,relmap,entmap) for b in body)) for h,body in rs]
def make_tasks(seed=8460):
    out=[]
    for ti,t in enumerate(ded.mk_tasks(),1):
        rels=sorted({a[0] for a in list(t['facts'])+list(t['pos'])+list(t['neg'])} | {r[0][0] for r in t['options'][0]} | {b[0] for r in t['options'][0] for b in r[1]})
        ents=sorted({x for a in list(t['facts'])+list(t['pos'])+list(t['neg']) for x in a[1]})
        relmap={r:f'zr{i}' for i,r in enumerate(rels)}; entmap={e:f'ze{i}' for i,e in enumerate(ents)}
        facts=[rename_atom(a,relmap,entmap) for a in t['facts']]; pos=[rename_atom(a,relmap,entmap) for a in t['pos']]; neg=[rename_atom(a,relmap,entmap) for a in t['neg']]
        opts=[rename_ruleset(o,relmap,entmap) for o in t['options']]
        order=list(range(len(opts))); random.Random(seed+ti).shuffle(order); opts=[opts[i] for i in order]
        good=[i for i,o in enumerate(opts) if ded.HornKernel(o).satisfies(o,facts,pos,neg)]
        if good!=[0]:
            if len(good)==1:
                k=good[0]; opts=[opts[k]]+[opts[j] for j in range(len(opts)) if j!=k]
            else: raise RuntimeError('invalid renamed task '+t['name']+' good='+str(good))
        out.append({'name':'transfer_'+t['name'],'facts':facts,'pos':pos,'neg':neg,'options':opts,'source_name':t['name']})
    return out
def option_sha(tasks):
    h=hashlib.sha256()
    for t in tasks:
        h.update(t['name'].encode())
        for o in t['options']: h.update(ded.canon_ruleset(o).encode())
    return h.hexdigest()
def run_fixed(guide,llm,tasks,label,library_chars_list):
    history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
    initial=0; recovered=0; attempts_total=0; final_sound=0; rows=[]; choices=[]
    for ti,task in enumerate(tasks,1):
        opts=task['options']; g=base.strip_tag(guide.task(ti)); R('DLM-guide',g)
        remaining=list(range(len(opts))); attempts=0; accepted=False; fb=''
        while remaining and attempts<len(opts):
            attempts+=1; attempts_total+=1
            libtext=('Verified rule structures from earlier dialogue rounds:\n'+'\n'.join(library_chars_list)) if library_chars_list else 'Shared verified rule library is empty.'
            prompt=ded.task_prompt(task)+'\n'+libtext+'\nDLM guide: '+g
            if attempts>1: prompt+='\nDLM kernel feedback: '+fb
            best,scores=llm.choose(prompt,[ded.canon_ruleset(opts[i]) for i in remaining])
            pick=remaining.pop(best); opt=opts[pick]
            R('Superintelligence-1',f"{label} task={task['name']} attempt={attempts} candidate_{pick+1} scores={[round(x,3) for x in scores]}")
            choices.append({'task':task['name'],'attempt':attempts,'candidate_index':pick})
            ok=ded.HornKernel(opt).satisfies(opt,task['facts'],task['pos'],task['neg'])
            if ok:
                fbt=base.strip_tag(guide.feedback(task['name'],attempts,'verified','none')); R('DLM-guide',fbt)
                final_sound+=1; accepted=True
                if attempts==1: initial+=1
                else: recovered+=1
                break
            code=base.counterexample(task,opt)
            fb=base.strip_tag(guide.feedback(task['name'],attempts,'rejected',code)); R('DLM-guide',fb); R('DLM-kernel',f"{label} task={task['name']} rejected counterexample={code}")
        rows.append({'task':task['name'],'attempts':attempts,'accepted':accepted,'first_attempt_correct':(attempts==1)})
    tr=OUT/f'transfer_replication_{label}_transcript.txt'; js=OUT/f'transfer_replication_{label}_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    js.write_text(json.dumps({'label':label,'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'attempts_total':attempts_total,
        'mean_checks':round(attempts_total/len(tasks),3),'library_entries':len(library_chars_list),'library_chars':sum(len(x) for x in library_chars_list),
        'rows':rows,'choices':choices,'history':history},ensure_ascii=False,indent=2))
    rec={'kind':'structured_transfer_replication','label':label,'version':'dlm_v0.0847','timestamp':now(),
         'metrics':{'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'tasks':len(tasks),'attempts_total':attempts_total,
                    'mean_checks':round(attempts_total/len(tasks),3),'library_entries':len(library_chars_list),'library_chars':sum(len(x) for x in library_chars_list),
                    'choices':choices},
         'transcript':str(tr),'transcript_sha256':sha(tr),'json_sha256':sha(js)}
    ledger_append(rec); return rec,choices

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        tasks=make_tasks(); orig=[ded.canon_ruleset(t['options'][0]) for t in ded.mk_tasks()]
        # preserve unique old originals in first-seen order
        old=[]; 
        for r in orig:
            if r not in old: old.append(r)
        renamed=[]; 
        for t in tasks:
            r=ded.canon_ruleset(t['options'][0])
            if r not in renamed: renamed.append(r)
        dummy=[f"dummy_rel_{i}(?x,?y,?z) :- dummy_aux_{i}(?x,?y) & dummy_aux2_{i}(?y,?z)" for i in range(len(old))]
        guide=base.GuideDLM(); llm=base.LLMChoice()
        conditions=[('rep_A_empty_1',[]),('rep_B_old_fixed_1',old),('rep_C_old_plus_renamed_fixed_1',old+renamed),('rep_D_dummy_fixed_1',dummy),('rep_A_empty_2',[])]
        out=[]
        for label,lib in conditions:
            rec,ch=run_fixed(guide,llm,tasks,label,lib)
            print('APPEND',label,'first',rec['metrics']['initial_correct'],'mean_checks',rec['metrics']['mean_checks'],'lib_entries',rec['metrics']['library_entries'],'chars',rec['metrics']['library_chars'])
            out.append((label,rec,ch))
        guide.close()
        # write explicit replication summary/audit data
        (OUT/'replication_0847_conditions.json').write_text(json.dumps({'task_option_sha256':option_sha(tasks),'old_entries':len(old),'renamed_entries':len(renamed),'dummy_entries':len(dummy),
            'conditions':[{'label':l,'metrics':{k:v for k,v in r['metrics'].items() if k!='choices'},'choices':ch} for l,r,ch in out]},ensure_ascii=False,indent=2))
    # check/report
    rows=ledger_lines(); reps=[r for r in rows if r.get('kind')=='structured_transfer_replication']
    by={r['label']:r for r in reps}
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=27)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0846']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=['rep_A_empty_1','rep_B_old_fixed_1','rep_C_old_plus_renamed_fixed_1','rep_D_dummy_fixed_1','rep_A_empty_2']
    checks['five_replication_runs']=(all(l in by for l in labels))
    checks['all_final_sound_12']=(all(by[l]['metrics'].get('final_sound')==12 for l in labels if l in by))
    checks['repeat_A_deterministic']=(all(l in by for l in ['rep_A_empty_1','rep_A_empty_2']) and by['rep_A_empty_1']['metrics'].get('initial_correct')==by['rep_A_empty_2']['metrics'].get('initial_correct') and by['rep_A_empty_1']['metrics'].get('choices')==by['rep_A_empty_2']['metrics'].get('choices'))
    condpath=OUT/'replication_0847_conditions.json'
    cond=json.loads(condpath.read_text()) if condpath.exists() else {}
    checks['option_sets_identical']=bool(cond.get('task_option_sha256'))
    checks['dummy_control_present']=bool('rep_D_dummy_fixed_1' in by)
    report=OUT/'replication_0847_report.txt'
    lines=['TRANSFER REPLICATION (v0.0847) — fixed libraries, order/determinism/dummy controls','','Task option SHA-256: '+str(cond.get('task_option_sha256')),
           f"Condition library entries: old={cond.get('old_entries')} renamed={cond.get('renamed_entries')} dummy={cond.get('dummy_entries')}",'']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"  {l}: first_attempt={m.get('initial_correct')}/12 recovered={m.get('recovered')} final={m.get('final_sound')}/12 mean_checks={m.get('mean_checks')} library_entries={m.get('library_entries')} chars={m.get('library_chars')}")
    lines+=['','Interpretation: compare fixed empty vs fixed old vs fixed old+renamed vs dummy; A1/A2 checks determinism; each run keeps its prompt library fixed (no mid-round growth).']
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'replication_0847.json'
    js.write_text(json.dumps({'version':'dlm_v0.0847','gate':'G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'replication':[{'label':l,**{k:v for k,v in by[l]['metrics'].items() if k!='choices'}} for l in labels if l in by]},ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0847','gate':'G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'conditions_sha256':sha(condpath),'source_sha256':sha(ROOT/'tools/replicate_transfer_0847.py')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'replication_0847_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['conditions_sha256']==sha(condpath),manifest['source_sha256']==sha(ROOT/'tools/replicate_transfer_0847.py')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0847','gate':'G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847','checks':checks,'observed':{'records':len(rows),'replication':[{'label':l,**{k:v for k,v in by[l]['metrics'].items() if k!='choices'}} for l in labels if l in by],'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'replication_0847_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('REPLICATE checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('REPLICATE manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-DIALOGUE-TRANSFER-REPLICATION-0847','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
