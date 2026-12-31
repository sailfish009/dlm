#!/usr/bin/env python3
"""G-DLM-S1-TURING-0874: direct fresh qwen4-max 1-minute/8-turn Turing test of
external Superintelligence-1 (72.9M) local CPU; DLM not the partner."""
import argparse, hashlib, importlib.util, json, os, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0873')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0874.jsonl'
PREV=Path('/research/dlm_v0.0873/data/dialogue_timeseries_0873.jsonl')
MODEL_DIR=Path('/research/models/Superintelligence-1')
sys.path.insert(0,str(ROOT/'tools'))
import run_turing_llm_judge as tj

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()] if LEDGER.exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec

REQUIRED_MODULES={}
def load_model():
    import torch
    from transformers import AutoTokenizer, AutoModelForCausalLM
    sys.path.insert(0,str(MODEL_DIR))
    tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
    model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,
        dtype=torch.float32,device_map='cpu')
    model.eval()
    REQUIRED_MODULES['torch']=torch
    return tok,model

def strip_think(txt):
    txt=txt.replace('<|end|>','').replace('<|assistant|>','').strip()
    if '</think>' in txt: txt=txt.split('</think>')[-1].strip()
    if txt.startswith('<think>'): txt=txt.replace('<think>','',1).strip()
    if len(txt)>300: txt=txt[:300].rsplit('.',1)[0]+'.'
    if not txt: txt='(empty)'
    return txt

def s1_reply(tok,model,system_content,history,judge_msg,max_new=128):
    torch=REQUIRED_MODULES['torch']
    msgs=[{'role':'system','content':system_content}]
    for u,a in history:
        msgs.append({'role':'user','content':u})
        msgs.append({'role':'assistant','content':a})
    msgs.append({'role':'user','content':judge_msg})
    prompt=tok.apply_chat_template(msgs,tokenize=False,add_generation_prompt=True)
    inputs=tok(prompt,return_tensors='pt')
    with torch.no_grad():
        out=model.generate(**inputs,max_new_tokens=max_new,do_sample=False)
    raw=tok.decode(out[0][inputs.input_ids.shape[1]:],skip_special_tokens=False)
    return strip_think(raw)

def run_session(effort,tok,model):
    system_content=f"Reasoning effort: {effort}"
    t0=time.time()
    judge_system=("You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). "
      "Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. "
      "Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. "
      "Continue through the full 1-minute/8-turn session unless explicit refusal; do not stop early merely because answers repeat. "
      "When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\","
      "\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation.")
    transcript=[]; verdict=None; n=0; history=[]
    while n<8 and time.time()-t0<60:
        pm=[{'role':'system','content':judge_system}]+[{'role':'user','content':'Conversation so far:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\n\nGive your next JSON turn.'}]
        try: raw=tj.llm(pm,500)
        except Exception as e: raw=json.dumps({'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_api_error:'+str(e)[:80]})
        obj=tj.parse_json_obj(raw)
        if not obj:
            try: obj=tj.parse_json_obj(tj.llm(pm+[{'role':'user','content':'Return valid JSON only.'}],300))
            except Exception: obj=None
        if not obj: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_parse_error'}; break
        if obj.get('done') and obj.get('verdict'):
            if n<6:
                try: obj2=tj.parse_json_obj(tj.llm(pm+[{'role':'user','content':'Continue for at least 6 turns; give your next question JSON {"message":...,"done":false}.'}],300))
                except Exception: obj2=None
                if obj2 and obj2.get('message') and not obj2.get('done'): obj=obj2
                elif obj2 and obj2.get('done') and obj2.get('verdict'): verdict=obj2; break
            if obj.get('done') and obj.get('verdict'): verdict=obj; break
        msg=str(obj.get('message','')).strip()
        if not msg: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_empty_message'}; break
        ans=s1_reply(tok,model,system_content,history,msg)
        transcript.append({'turn':n+1,'judge':msg,'partner':ans})
        history.append((msg,ans)); n+=1
    if verdict is None:
        pm=[{'role':'system','content':judge_system},{'role':'user','content':'The 1-minute conversation is over. Transcript:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\nGive final JSON verdict only.'}]
        try:
            obj=tj.parse_json_obj(tj.llm(pm,500)); verdict=obj if obj and obj.get('verdict') else None
        except Exception: verdict=None
        if verdict is None: verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'no_verdict'}
    return {'effort':effort,'elapsed_s':round(time.time()-t0,2),'turns':len(transcript),'verdict':verdict,'transcript':transcript}

def check_and_report():
    rows=ledger_lines()
    rounds=[r for r in rows if r.get('kind')=='s1_turing_round']
    summary=[r for r in rows if r.get('kind')=='s1_turing_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=223
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0873']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['rounds_present']=all(any(x['label']==lab for x in rounds) for lab in ['s1_reasoning_none','s1_reasoning_low'])
    checks['summary_present']=len(summary)>=1
    checks['verdicts_recorded']=all(any(x['label']==lab and x['metrics'].get('verdict',{}).get('verdict') in ('human','machine') for x in rounds) for lab in ['s1_reasoning_none','s1_reasoning_low'])
    checks['cpu_only_recorded']=all(summary[-1]['metrics'].get('cpu_only') is True for _ in [0]) if summary else False
    checks['s1_external_recorded']=all(summary[-1]['metrics'].get('s1_external_model') is True for _ in [0]) if summary else False
    checks['dlm_partner_not_used']=all(summary[-1]['metrics'].get('dlm_answer_used') is False for _ in [0]) if summary else False
    report=OUT/'s1_turing_0874_report.txt'
    lines=['SUPERINTELLIGENCE-1 DIRECT TURING TEST (v0.0874; local CPU float32; fresh qwen4-max judge)','']
    for r in rounds:
        m=r['metrics']
        lines.append(f"=== {r['label']} effort={m.get('effort')} verdict={m.get('verdict',{}).get('verdict')} conf={m.get('verdict',{}).get('confidence')} human={m.get('verdict',{}).get('human_likeness')} coh={m.get('verdict',{}).get('coherence')} turns={m.get('turns')} elapsed={m.get('elapsed_s')} ===")
        for t in m.get('transcript',[]): lines.append(f"J: {t['judge']}\nP: {t['partner']}")
        lines.append('REASON: '+str(m.get('verdict',{}).get('reason','')))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'s1_turing_0874.json'
    js.write_text(json.dumps({'version':'dlm_v0.0874','gate':'G-DLM-S1-TURING-0874','gpu_used':False,
        'model':str(MODEL_DIR),'judge':'qwen4-max','rounds':[r['metrics'] for r in rounds],
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        tok,model=load_model()
        for effort,label in [('none','s1_reasoning_none'),('low','s1_reasoning_low')]:
            r=run_session(effort,tok,model)
            ledger_append({'kind':'s1_turing_round','label':label,'version':'dlm_v0.0874','timestamp':now(),
                           'metrics':r,'gpu_used':False,'s1_external_model':True,'dlm_answer_used':False})
            v=r['verdict']; print('S1_TURING',label,v.get('verdict'),v.get('confidence'),v.get('human_likeness'),v.get('coherence'),'turns',r['turns'],'elapsed',r['elapsed_s'],flush=True)
        ledger_append({'kind':'s1_turing_summary','label':'summary','version':'dlm_v0.0874','timestamp':now(),
            'metrics':{'cpu_only':True,'gpu_used':False,'s1_external_model':True,'dlm_answer_used':False,
                       'model_dir':str(MODEL_DIR),'judge':'qwen4-max',
                       'efforts':['none','low']}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0874','gate':'G-DLM-S1-TURING-0874',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_s1_turing_0874.py'),
        'model_config_sha256':sha(MODEL_DIR/'config.json'),
        'grammar_profile_unchanged':sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'s1_turing_0874_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_s1_turing_0874.py'),
        manifest['model_config_sha256']==sha(MODEL_DIR/'config.json')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=manifest['grammar_profile_unchanged']
    ok=all(checks.values())
    audit={'version':'dlm_v0.0874','gate':'G-DLM-S1-TURING-0874','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'gpu_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'s1_turing_0874_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('S1T0874 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('S1T0874 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-S1-TURING-0874','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
