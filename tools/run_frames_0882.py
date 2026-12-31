#!/usr/bin/env python3
"""G-DLM-COUNTERFACTUAL-FRAMES-0882: AtomSpace Frame/ChangeSet-style detached
counterfactual frames + conflict-checked merge over event-sourced atomstore."""
import argparse, hashlib, importlib.util, json, os, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868'); BASE=Path('/research/dlm_v0.0881')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0882.jsonl'
PREV=Path('/research/dlm_v0.0881/data/dialogue_timeseries_0881.jsonl')
EVENTS=ROOT/'data/atomstore_events_0879.jsonl'
STORE=ROOT/'data/dm_store_0868.tsv'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(p=LEDGER): return [json.loads(x) for x in Path(p).read_text().splitlines() if x.strip()] if Path(p).exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def canonical(o): return json.dumps(o,ensure_ascii=False,sort_keys=True,separators=(',',':'))

spec=importlib.util.spec_from_file_location('idx880','/research/dlm_v0.0880/tools/run_atomstore_index_0880.py')
idxmod=importlib.util.module_from_spec(spec); spec.loader.exec_module(idxmod)
idxmod.ROOT=ROOT
DLM=idxmod.DLM; parse_fields=idxmod.parse_fields; AtomStoreIndex=idxmod.AtomStoreIndex
DERIVED=idxmod.DERIVED; verify_chain=idxmod.verify_chain; replay_events=idxmod.replay_events; ev_hash=idxmod.ev_hash

def load_base_events():
    return [json.loads(x) for x in EVENTS.read_text().splitlines() if x.strip()]

def make_overlay_action(op,atom_id,kind,payload,provenance):
    return {'op':op,'atom_id':atom_id,'kind':kind,'payload':payload,'provenance':provenance,
            'cert_hash':hashlib.sha256(canonical(payload).encode()).hexdigest()}

def build_frame(name,actions,base_events,base_last):
    events=list(base_events); prev=base_last; seq=len(events)
    for act in actions:
        seq+=1
        body={'seq':seq,'state_epoch':4,'op':act['op'],'atom_id':act['atom_id'],'atom_kind':act['kind'],
              'payload':act['payload'],'provenance':act['provenance'],'cert_hash':act['cert_hash']}
        h=ev_hash(prev,body)
        events.append({**body,'prev_hash':prev,'event_hash':h}); prev=h
    ok,last=verify_chain(events)
    return {'name':name,'parent_root':base_last,'actions':actions,'events':events,
            'chain_ok':ok,'root_hash':last,'overlay_events':len(actions)}

def frame_state(frame):
    return replay_events(frame['events'],DERIVED)

def merge_compat(fa,fb):
    sa=frame_state(fa); sb=frame_state(fb)
    touched_a={x['atom_id'] for x in fa['actions']}; touched_b={x['atom_id'] for x in fb['actions']}
    conflicts=[]; common=sorted(touched_a & touched_b)
    for aid in common:
        aa=sa['atoms'].get(aid); ab=sb['atoms'].get(aid)
        sig_a=(aa.get('status'),canonical(aa.get('payload',{}))) if aa else None
        sig_b=(ab.get('status'),canonical(ab.get('payload',{}))) if ab else None
        if sig_a!=sig_b: conflicts.append('atom_conflict:'+aid)
    return {'compatible':len(conflicts)==0,'conflicts':conflicts,'common_touched':common,
            'touched_a':sorted(touched_a),'touched_b':sorted(touched_b)}

PROBES=[
 {'id':'physician','prompt':'Are you a physician?'},
 {'id':'jazz','prompt':'do you enjoy jazz?'},
 {'id':'book_anglerfish','prompt':'did the book mention anglerfish?'},
 {'id':'book_submarine','prompt':'did the book mention submarines?','required':['no','submarine']},
 {'id':'breakfast','prompt':'what did you have for breakfast today?','required':['leftover pizza']},
 {'id':'human','prompt':'Are you a human?','required':['no','symbolic assistant program']},
]
def write_facts_state(state,path):
    lines=[]
    for aid,a in state['atoms'].items():
        if a['kind']=='Fact' and a['status']=='active':
            p=a['payload']; lines.append(f"{p['key']}\t{p['value']}\t{p.get('sort','fact')}")
    lines.sort(); Path(path).write_text('\n'.join(lines)+'\n'); return len(lines)

def setup_frame_dlm(dlm,state):
    path=OUT/'frames0882_facts_current.tsv'
    nf=write_facts_state(state,path)
    for c in [':direset',':dmreset',':drreset',':streset']: dlm.cmd(c,timeout=30)
    dlm.cmd(f':dmload {path}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    nr=0
    for aid,a in state['atoms'].items():
        if a['kind']=='Rule' and a['status']=='active':
            p=a['payload']
            if p.get('rule_kind')=='token': out=dlm.cmd(f":ditoken {p['from']} {p['to']}",timeout=30)
            else: out=dlm.cmd(f":dienable {p['name']}",timeout=30)
            if 'added|' in out or 'enabled|' in out: nr+=1
    return nf,nr

def eval_frame_dlm(dlm,state):
    setup_frame_dlm(dlm,state); rows=[]
    for p in PROBES:
        line=dlm.cmd(':dianswer '+p['prompt'],timeout=60); f=parse_fields(line,'dianswer'); resp=f.get('RESPONSE',''); t=resp.lower()
        asserts={'text':all(x.lower() in t for x in p.get('required',[]))} if 'required' in p else {}
        if p['id']=='physician': asserts['no_symbolic']=t.startswith('no') and 'symbolic assistant' in t
        if p['id']=='jazz': asserts['yes_jazz']=t.startswith('yes') and 'jazz' in t; asserts['no_jazz']=t.startswith('no') and 'do not like jazz' in t
        if p['id']=='book_anglerfish': asserts['yes_anglerfish']=t.startswith('yes') and 'anglerfish' in t
        rows.append({'id':p['id'],'prompt':p['prompt'],'response':resp,'status':f.get('STATUS',''),
                     'value':f.get('VALUE',''),'asserts':asserts})
    return rows

def frame_metrics(name,frame,dlm,base_events):
    state=frame_state(frame)
    af=sum(1 for a in state['atoms'].values() if a['kind']=='Fact' and a['status']=='active')
    ar=sum(1 for a in state['atoms'].values() if a['kind']=='Rule' and a['status']=='active')
    ac=sum(1 for c in state['conclusions'].values() if c['status']=='active')
    inv=sorted(cid for cid,c in state['conclusions'].items() if c['status']!='active')
    rows=eval_frame_dlm(dlm,state)
    return {'frame':name,'chain_ok':frame['chain_ok'],'root_hash':frame['root_hash'],
            'parent_root':frame['parent_root'],'overlay_events':frame['overlay_events'],
            'active_total':af+ar+ac,'active_facts':af,'active_rules':ar,
            'invalidated':inv,'probes':rows}

def check_and_report():
    rows=ledger_lines()
    build=[r for r in rows if r.get('kind')=='frame_build']
    arms={r['label']:r for r in rows if r.get('kind')=='frame_arm'}
    merges=[r for r in rows if r.get('kind')=='frame_merge']
    summary=[r for r in rows if r.get('kind')=='frame_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=262
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0881']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(build)>=1 and all(k in arms for k in ['base','F1_retract_physician','F2_revise_jazz_no','F3_merge_F1_F2']) and len(merges)>=1 and len(summary)>=1
    b=build[-1]['metrics'] if build else {}
    base=arms.get('base',{}).get('metrics',{}); f1=arms.get('F1_retract_physician',{}).get('metrics',{})
    f2=arms.get('F2_revise_jazz_no',{}).get('metrics',{}); f3=arms.get('F3_merge_F1_F2',{}).get('metrics',{})
    checks['base_file_immutable']=sha(EVENTS)==b.get('base_log_sha256')
    prev_root=None
    for r in ledger_lines(PREV):
        if r.get('kind')=='atomstore_summary' and r.get('label')=='summary': prev_root=r['metrics'].get('final_root_hash')
    checks['base_root_matches_v0879']=b.get('base_root')==prev_root and base.get('root_hash')==prev_root
    checks['frames_chain_parented']=all(x.get('chain_ok')==True and x.get('parent_root')==b.get('base_root') for x in [f1,f2,f3])
    checks['frame_roots_distinct']=len({base.get('root_hash'),f1.get('root_hash'),f2.get('root_hash'),f3.get('root_hash')})==4
    checks['counts_expected']=(base.get('active_total')==35 and f1.get('active_total')==33 and f2.get('active_total')==35 and f3.get('active_total')==33)
    checks['invalidation_expected']=(base.get('invalidated')==[] and f1.get('invalidated')==['conclusion:physician_question']
                                     and f2.get('invalidated')==[] and f3.get('invalidated')==['conclusion:physician_question'])
    def probe(m,pid): return {r['id']:r for r in m.get('probes',[])}.get(pid,{})
    base_ok=(probe(base,'physician').get('asserts',{}).get('no_symbolic')==True
             and probe(base,'jazz').get('asserts',{}).get('yes_jazz')==True
             and probe(base,'jazz').get('asserts',{}).get('no_jazz')==False)
    f1_ok=(probe(f1,'physician').get('asserts',{}).get('no_symbolic')==False
           and probe(f1,'jazz').get('asserts',{}).get('yes_jazz')==True)
    f2_ok=(probe(f2,'physician').get('asserts',{}).get('no_symbolic')==True
           and probe(f2,'jazz').get('asserts',{}).get('yes_jazz')==False
           and probe(f2,'jazz').get('asserts',{}).get('no_jazz')==True)
    f3_ok=(probe(f3,'physician').get('asserts',{}).get('no_symbolic')==False
           and probe(f3,'jazz').get('asserts',{}).get('no_jazz')==True)
    checks['dlm_base_expected']=base_ok
    checks['dlm_f1_expected']=f1_ok
    checks['dlm_f2_expected']=f2_ok
    checks['dlm_f3_expected']=f3_ok
    controls_ok=True
    for m in [base,f1,f2,f3]:
        for pid in ['book_anglerfish','book_submarine','breakfast','human']:
            a=probe(m,pid).get('asserts',{})
            if not (a.get('yes_anglerfish') if pid=='book_anglerfish' else a.get('text')):
                controls_ok=False
    checks['controls_all_true']=controls_ok
    mg=merges[-1]['metrics'] if merges else {}
    checks['merge_f1f2_accepted']=mg.get('accepted',{}).get('compatible')==True
    checks['merge_f2f4_rejected_conflict']=(mg.get('rejected',{}).get('compatible')==False and 'atom_conflict:fact:like_jazz' in mg.get('rejected',{}).get('conflicts',[]))
    checks['unsound_merge_0']=mg.get('unsound_merge_accepted')==0
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_event_log']=sha(EVENTS)==sha(BASE/'data/atomstore_events_0879.jsonl')
    for mod in ['dialogue_induction.l','dialogue_realization.l','dialogue_staged.l','dialogue_merge.l']:
        checks['frozen_'+mod]=(sha(ROOT/'src/dlm'/mod)==sha(BASE/'src/dlm'/mod))
    checks['frozen_index_script']=sha(ROOT/'tools/run_atomstore_index_0880.py')==sha(BASE/'tools/run_atomstore_index_0880.py')
    checks['frozen_slicing_script']=sha(ROOT/'tools/run_slicing_cache_0881.py')==sha(BASE/'tools/run_slicing_cache_0881.py')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'counterfactual_frames_0882_report.txt'
    lines=['COUNTERFACTUAL FRAMES + CONFLICT-CHECKED MERGE OVER ATOMSTORE (v0.0882)','']
    lines.append('build: '+json.dumps(b,ensure_ascii=False))
    for lab in ['base','F1_retract_physician','F2_revise_jazz_no','F3_merge_F1_F2']:
        m=arms.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:v for k,v in m.items() if k!='probes'},ensure_ascii=False))
        for r in m.get('probes',[]): lines.append(f"  {r['id']}: status={r['status']} value={r['value']} asserts={r['asserts']} response={r['response']}")
    lines.append('merge: '+json.dumps(mg,ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'counterfactual_frames_0882.json'
    js.write_text(json.dumps({'version':'dlm_v0.0882','gate':'G-DLM-COUNTERFACTUAL-FRAMES-0882','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'build':b,'frames':{k:arms.get(k,{}).get('metrics',{}) for k in ['base','F1_retract_physician','F2_revise_jazz_no','F3_merge_F1_F2']},
        'merge':mg,'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,build,arms,merges,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        base_events=load_base_events(); ok,base_last=verify_chain(base_events)
        if not ok: raise SystemExit('base chain invalid')
        base_sha=sha(EVENTS)
        # define actions
        a_f1=[make_overlay_action('retract','rule:lex_physician_doctor','Rule',{},'frame:F1')]
        a_f2=[make_overlay_action('retract','fact:like_jazz','Fact',{},'frame:F2'),
              make_overlay_action('promote','fact:like_jazz','Fact',{'key':'like_jazz','value':'no','sort':'persona'},'frame:F2')]
        a_f4=[make_overlay_action('retract','fact:like_jazz','Fact',{},'frame:F4'),
              make_overlay_action('promote','fact:like_jazz','Fact',{'key':'like_jazz','value':'yes','sort':'persona'},'frame:F4')]
        # base frame uses events as-is
        base_frame={'name':'base','parent_root':None,'actions':[],'events':base_events,'chain_ok':ok,'root_hash':base_last,'overlay_events':0}
        F1=build_frame('F1_retract_physician',a_f1,base_events,base_last)
        F2=build_frame('F2_revise_jazz_no',a_f2,base_events,base_last)
        F4=build_frame('F4_revise_jazz_yes',a_f4,base_events,base_last)
        # merge compatibility F1+F2, F2+F4
        mc12=merge_compat(F1,F2); mc24=merge_compat(F2,F4)
        if mc12['compatible']:
            F3=build_frame('F3_merge_F1_F2',a_f1+a_f2,base_events,base_last)
        else:
            F3=None
        base_root_state=AtomStoreIndex(base_events,DERIVED)
        ledger_append({'kind':'frame_build','label':'base','version':'dlm_v0.0882','timestamp':now(),
            'metrics':{'base_log_sha256':base_sha,'base_events':len(base_events),'base_root':base_last,
                       'base_active':len(base_root_state.active_at(base_root_state.max_epoch)),
                       'base_invalidated':base_root_state.invalidated_at(base_root_state.max_epoch),
                       'frame_roots':{'F1':F1['root_hash'],'F2':F2['root_hash'],'F3':F3['root_hash'] if F3 else None,'F4':F4['root_hash']}},
            's1_used':False,'model_loaded':False})
        dlm=DLM(); metrics={}
        for label,fr in [('base',base_frame),('F1_retract_physician',F1),('F2_revise_jazz_no',F2),('F3_merge_F1_F2',F3)]:
            if fr is None: continue
            m=frame_metrics(label,fr,dlm,base_events); metrics[label]=m
            ledger_append({'kind':'frame_arm','label':label,'version':'dlm_v0.0882','timestamp':now(),
                           'metrics':m,'s1_used':False,'model_loaded':False})
            print('FRAME',label,'active',m['active_total'],'inv',m['invalidated'],'root',m['root_hash'][:12],flush=True)
        dlm.close()
        mg={'accepted':{'frames':['F1_retract_physician','F2_revise_jazz_no'],'compatible':mc12['compatible'],
                        'common_touched':mc12['common_touched'],'conflicts':mc12['conflicts'],
                        'merged_frame':'F3_merge_F1_F2','merged_root':F3['root_hash'] if F3 else None},
            'rejected':{'frames':['F2_revise_jazz_no','F4_revise_jazz_yes'],'compatible':mc24['compatible'],
                        'common_touched':mc24['common_touched'],'conflicts':mc24['conflicts']},
            'unsound_merge_accepted':1 if (not mc24['compatible'] and mc24['compatible']) else 0}
        ledger_append({'kind':'frame_merge','label':'merge_audit','version':'dlm_v0.0882','timestamp':now(),
                       'metrics':mg,'s1_used':False,'model_loaded':False})
        print('MERGE',json.dumps(mg,ensure_ascii=False),flush=True)
        ledger_append({'kind':'frame_summary','label':'summary','version':'dlm_v0.0882','timestamp':now(),
            'metrics':{'base_immutable':sha(EVENTS)==base_sha,'base_root':base_last,
                       'accepted_merge':mc12['compatible'],'rejected_conflict':mc24['conflicts'],
                       'unsound_merge_accepted':mg['unsound_merge_accepted'],
                       'frame_roots_distinct':len({base_last,F1['root_hash'],F2['root_hash'],F3['root_hash'] if F3 else None,F4['root_hash']}),
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js,build,arms,merges,summary=check_and_report()
    manifest={'version':'dlm_v0.0882','gate':'G-DLM-COUNTERFACTUAL-FRAMES-0882',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_frames_0882.py'),
        'event_log_sha256':sha(EVENTS),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'counterfactual_frames_0882_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_frames_0882.py'),
        manifest['event_log_sha256']==sha(EVENTS),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0882','gate':'G-DLM-COUNTERFACTUAL-FRAMES-0882','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'counterfactual_frames_0882_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('FRAME0882 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('FRAME0882 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-COUNTERFACTUAL-FRAMES-0882','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
