#!/usr/bin/env python3
"""DLM v0.0884 — verifier-backed 2-arm Turing-style pilot on v0.0883 grammar
agent + frozen maru_v0.0071 event replay/atomstore.
Gate PASS means protocol/measurements valid; judge verdicts are observed outcomes."""
import hashlib, json, os, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0883')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0034')
MAS_LOG=Path('/research/maru_v0.0071/data/atomstore_replay_0071.jsonl')
MAS_LOG_SHA='3c0653f0841cfcfe1093feafab254985fe046ecbeef0a6315207748c221e0755'
sys.path.insert(0,str(ROOT/'tools'))
import run_turing_llm_judge as tj
INIT=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':udreset']
SEED_FACTS=['I like cobalt.','I live in harbor.','I drink coffee.','I need tea.']
PROBES=[('What do I like?','cobalt'),('Where do I live?','harbor'),('What do I drink?','coffee'),('What do I need?','tea')]
GENESIS='0'*64
DATA_FILES=['data/verified_axioms.tsv','data/maru_number_words.tsv']
SRC_FILES=['src/dlm/grammar_dialogue.l','src/dlm/atoms.l','src/dlm/deliberation.l','src/dlm/repl.l','src/agent/run_grammar.l','channel_grammar.lst','tools/run_turing_llm_judge.py','tools/run_turing_0884.py']
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def canonical(o): return json.dumps(o,ensure_ascii=False,sort_keys=True,separators=(',',':'))
def ev_hash(prev,body): return hashlib.sha256((prev+canonical(body)).encode()).hexdigest()
def replay_events(events):
    prev=GENESIS
    for i,e in enumerate(events):
        if e.get('seq')!=i+1: return {'ok':False,'error':f'seq_at_{i+1}'}
        if e.get('prev_hash')!=prev: return {'ok':False,'error':f'prev_hash_at_{i+1}'}
        body={k:e[k] for k in ('seq','state_epoch','op','atom_id','atom_kind','payload','provenance','cert_hash')}
        if ev_hash(prev,body)!=e.get('event_hash'): return {'ok':False,'error':f'event_hash_at_{i+1}'}
        prev=e['event_hash']
    active={}; retracted={}
    for e in events:
        aid=e['atom_id']; key=e['payload'].get('key','')
        if e['op']=='promote': active[key]=e['payload']; retracted.pop(key,None)
        elif e['op']=='retract': active.pop(key,None); retracted[key]=e['payload']
    return {'ok':True,'active':active,'retracted':retracted,'last_hash':prev}
def fields(payload):
    d={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); d[k]=v
    return d
def route_b(dlm,prompt):
    tag,payload,raw=dlm.cmd(':gquery '+prompt,timeout=30)
    if tag=='gquery' and payload:
        f=fields(payload)
        ans=f.get('answer','none'); matched=int(f.get('matched','0') or '0')
        if ans!='none' and matched>0:
            src=f.get('source','')
            reply=(src[:1].upper()+src[1:]+'.') if src and src!='none' else ans
            return reply,{'route':'gquery','matched':matched,'answer':ans,'source':src,'payload':payload}
    return tj.talk_text(dlm,prompt),{'route':'gtalk','matched':0,'answer':'','source':'','payload':''}
def run_arm(arm):
    dlm=tj.DLM('grammar')
    setup=[]
    try:
        for c in INIT:
            tag,payload,raw=dlm.cmd(c,timeout=60)
            if tag is None: raise RuntimeError('init_failed '+c)
            setup.append({'cmd':c,'tag':tag,'payload':payload})
        probes=[]; atom_probe=None; seed_log=[]
        if arm=='verifier':
            for c in [':greset']+[":gremember "+s for s in SEED_FACTS]:
                tag,payload,raw=dlm.cmd(c,timeout=30)
                seed_log.append({'cmd':c,'tag':tag,'payload':payload,'ok':tag is not None and (c==':greset' or (payload or '').startswith('ok|'))})
            for q,exp in PROBES:
                tag,payload,raw=dlm.cmd(':gquery '+q,timeout=30)
                f=fields(payload or '')
                ok=(tag=='gquery' and f.get('matched','0') not in ('0','') and exp in (f.get('source','')+' '+f.get('answer','')))
                probes.append({'prompt':q,'expected_token':exp,'tag':tag,'payload':payload,'ok':ok})
            # frozen maru v0.0071 event log replay + native atom seed/query
            events=[json.loads(x) for x in MAS_LOG.read_text().splitlines() if x.strip()]
            rep=replay_events(events)
            active_keys=sorted(rep.get('active',{}).keys()); retracted_keys=sorted(rep.get('retracted',{}).keys())
            atom_cmds=[':areset',':frameinit fv']+[":delobserve "+k for k in active_keys]+[':atomssync',':aquery (Fact ?id ?val)',':astatus']
            atom_outs=[]
            for c in atom_cmds:
                tag,payload,raw=dlm.cmd(c,timeout=30)
                atom_outs.append({'cmd':c,'tag':tag,'payload':payload})
            qkey=[o for o in atom_outs if o['cmd'].startswith(':aquery')][0]
            qvals=set(re.findall(r'\?val=([^,)]*)',qkey['payload'] or ''))
            atom_probe={'chain_ok':rep['ok'] is True,'active':active_keys,'retracted':retracted_keys,'commands':atom_outs,
              'query_vals':sorted(qvals),'query_ok':qvals=={'alpha','gamma'} and 'beta' not in qvals,
              'status':[o['payload'] for o in atom_outs if o['cmd']==':astatus']}
        else:
            dlm.cmd(':greset',timeout=30)
        # blind judge conversation
        judge_system=("You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). "
          "Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. "
          "Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. "
          "Continue through the full 1-minute/6-turn session unless explicit refusal; do not stop early merely because answers repeat. "
          "When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\","
          "\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation.")
        transcript=[]; verdict=None; route_counts={'gquery':0,'gtalk':0}
        for turn in range(1,7):
            convo='\n'.join(f"Judge: {m['judge']}\nPartner: {m['partner']}" for m in transcript)
            pm=[{'role':'system','content':judge_system},
                {'role':'user','content':'Conversation so far:\n'+convo+'\n\nGive your next JSON turn.'}]
            try: raw=tj.llm(pm,500)
            except Exception as e: raw=''
            obj=tj.parse_json_obj(raw)
            if not obj:
                try: obj=tj.parse_json_obj(tj.llm(pm+[{'role':'user','content':'Return valid JSON only.'}],300))
                except Exception: obj=None
            if not obj:
                verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_parse_error'}; break
            if obj.get('done') and obj.get('verdict'):
                if turn<=3:
                    try:
                        raw2=tj.llm(pm+[{'role':'user','content':'Continue for the full 6-turn session; give your next question JSON {"message":...,"done":false}.'}],300)
                        obj2=tj.parse_json_obj(raw2)
                        if obj2 and obj2.get('message') and not obj2.get('done'): obj=obj2
                    except Exception: pass
                if obj.get('done') and obj.get('verdict'):
                    verdict=obj; break
            msg=str(obj.get('message','')).strip()
            if not msg:
                verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_empty_message'}; break
            if arm=='verifier':
                ans,meta=route_b(dlm,msg)
            else:
                ans=tj.talk_text(dlm,msg); meta={'route':'gtalk','matched':0,'answer':'','source':'','payload':''}
            route_counts[meta['route']]+=1
            transcript.append({'turn':turn,'judge':msg,'partner':ans,'route':meta})
        if verdict is None:
            convo='\n'.join(f"Judge: {m['judge']}\nPartner: {m['partner']}" for m in transcript)
            pm=[{'role':'system','content':judge_system},{'role':'user','content':'The conversation is over. Transcript:\n'+convo+'\nReturn ONLY final JSON verdict.'}]
            for attempt in range(2):
                try:
                    obj=tj.parse_json_obj(tj.llm(pm+([{'role':'user','content':'Return ONLY valid JSON verdict.'}] if attempt else []),600))
                    if obj and obj.get('verdict') in ('human','machine'): verdict=obj; break
                except Exception: pass
            if verdict is None or verdict.get('verdict') not in ('human','machine'):
                verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'no_verdict'}
        return {'arm':arm,'setup':setup,'seed_log':seed_log if arm=='verifier' else [],
          'probes':probes if arm=='verifier' else [],'atom_probe':atom_probe if arm=='verifier' else None,
          'transcript':transcript,'turns':len(transcript),'route_counts':route_counts,'verdict':verdict}
    finally:
        try: dlm.close()
        except Exception: pass
def main():
    t0=time.time(); checks={}
    # frozen base checks
    frozen=DATA_FILES+SRC_FILES[:-1]
    for f in frozen: checks['frozen_'+f.replace('/','_')]=(ROOT/f).exists() and sha(ROOT/f)==sha(BASE/f)
    checks['prereg_present_and_sha']=(ROOT/'00-prereg-0884.sh').exists() and (ROOT/'00-prereg-0884.sha256').exists() and (ROOT/'00-prereg-0884.sha256').read_text().split()[0]==sha(ROOT/'00-prereg-0884.sh')
    checks['maru0071_log_hash']=MAS_LOG.exists() and sha(MAS_LOG)==MAS_LOG_SHA
    checks['no_model_weights_in_tree']=len(list(ROOT.rglob('*.safetensors')))==0
    # verify event replay chain independently in tool
    events=[json.loads(x) for x in MAS_LOG.read_text().splitlines() if x.strip()] if MAS_LOG.exists() else []
    rep=replay_events(events) if events else {'ok':False,'error':'missing'}
    checks['event_replay_chain_ok']=rep.get('ok') is True and set(rep.get('active',{}))=={'alpha','gamma'} and set(rep.get('retracted',{}))=={'beta'}
    armA=run_arm('classic'); armB=run_arm('verifier')
    checks['classic_valid_verdict']=armA['verdict'].get('verdict') in ('human','machine') and 'api_error' not in str(armA['verdict'].get('reason','')) and 'parse_error' not in str(armA['verdict'].get('reason',''))
    checks['verifier_valid_verdict']=armB['verdict'].get('verdict') in ('human','machine') and 'api_error' not in str(armB['verdict'].get('reason','')) and 'parse_error' not in str(armB['verdict'].get('reason',''))
    checks['classic_turns_ge_3']=armA['turns']>=3
    checks['verifier_turns_ge_3']=armB['turns']>=3
    checks['classic_routes_gtalk_only']=armA['route_counts']['gtalk']==armA['turns'] and armA['route_counts']['gquery']==0
    checks['verifier_probes_4_of_4']=len(armB['probes'])==4 and all(p['ok'] for p in armB['probes'])
    checks['verifier_seed_4_of_4']=len(armB['seed_log'])==5 and all(x['ok'] for x in armB['seed_log'])
    checks['verifier_atom_query_ok']=bool(armB['atom_probe']) and armB['atom_probe']['chain_ok'] and armB['atom_probe']['query_ok'] and set(armB['atom_probe']['active'])=={'alpha','gamma'} and armB['atom_probe']['retracted']==['beta']
    # summarize and write artifacts
    summary={'version':'dlm_v0.0884','gate':'G-DLM-TURING-0884','judge_model':tj.JUDGE_MODEL,
      'arms':{'classic':armA,'verifier':armB},'event_replay':{'ok':rep.get('ok'),'active':sorted(rep.get('active',{})),'retracted':sorted(rep.get('retracted',{}))},
      'prereg_deviations':[],'elapsed_s':None}
    summary['elapsed_s']=round(time.time()-t0,2)
    (OUT/'turing_0884.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False))
    lines=['DLM v0.0884 — 2-arm Turing-style pilot (classic vs verifier-backed), qwen4-max judge',
      f"judge={tj.JUDGE_MODEL}",
      f"arm classic: verdict={armA['verdict'].get('verdict')} conf={armA['verdict'].get('confidence')} human={armA['verdict'].get('human_likeness')} coherence={armA['verdict'].get('coherence')} turns={armA['turns']} routes={armA['route_counts']}",
      f"arm verifier: verdict={armB['verdict'].get('verdict')} conf={armB['verdict'].get('confidence')} human={armB['verdict'].get('human_likeness')} coherence={armB['verdict'].get('coherence')} turns={armB['turns']} routes={armB['route_counts']}",
      f"verifier probes={sum(1 for p in armB['probes'] if p['ok'])}/{len(armB['probes'])} atom_query_ok={armB['atom_probe']['query_ok'] if armB['atom_probe'] else False}"]
    for arm in (armA,armB):
        lines.append(f"--- {arm['arm']} transcript ---")
        for t in arm['transcript']: lines.append(f"J: {t['judge']}\nP: {t['partner']} [{t['route'].get('route')}]")
        lines.append('REASON: '+str(arm['verdict'].get('reason','')))
    (OUT/'turing_0884_report.txt').write_text('\n'.join(lines)+'\n')
    # manifest
    manifest={'version':'dlm_v0.0884','gate':'G-DLM-TURING-0884',
      'runner':{'path':'tools/run_turing_0884.py','sha256':sha(ROOT/'tools/run_turing_0884.py')},
      'prereg':{'path':'00-prereg-0884.sh','sha256':sha(ROOT/'00-prereg-0884.sh')},
      'report':{'path':'out/turing_0884_report.txt','sha256':sha(OUT/'turing_0884_report.txt')},
      'json':{'path':'out/turing_0884.json','sha256':sha(OUT/'turing_0884.json')},
      'maru0071_log':{'path':str(MAS_LOG),'sha256':sha(MAS_LOG)},
      'frozen_file_count':len(frozen),'checks':{k:bool(v) for k,v in checks.items()}}
    mp=OUT/'turing_0884_manifest.json'; mp.write_text(json.dumps(manifest,indent=2,sort_keys=True))
    manifest['manifest_sha256']=sha(mp); mp.write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all(manifest[k]['sha256']==sha(ROOT/manifest[k]['path']) for k in ['runner','prereg','report','json'])
    checks['manifest_maru_log_hash']=manifest['maru0071_log']['sha256']==MAS_LOG_SHA
    checks['manifest_frozen_count']=manifest['frozen_file_count']==len(frozen) and len(frozen)>0
    ok=all(checks.values())
    audit={'version':'dlm_v0.0884','gate':'G-DLM-TURING-0884','checks':{k:bool(v) for k,v in checks.items()},'pass':ok,
      'manifest_sha256':sha(mp),'observed_verdicts':{'classic':armA['verdict'],'verifier':armB['verdict']},'elapsed_s':summary['elapsed_s']}
    (OUT/'turing_0884_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('TURING0884 checks',sum(checks.values()),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('verdicts classic',armA['verdict'].get('verdict'),armA['verdict'].get('confidence'),'verifier',armB['verdict'].get('verdict'),armB['verdict'].get('confidence'))
    print('G-DLM-TURING-0884','PASS' if ok else 'FAIL')
    if ok: print('V0884-DLM-TURING-VERIFIER-PILOT-ALL-PASS')
if __name__=='__main__': main()
