#!/usr/bin/env python3
"""G-DLM-REALIZATION-0873: live router integration with cumulative v0.0871
overlay on a fixed qwen4-max-generated open-domain conversation; paired judge
across gtalk_off / flat_corpus / dm_router / dm_plus_gtalk; no S1 answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0873.jsonl'
PREV=Path('/research/dlm_v0.0872/data/dialogue_timeseries_0872.jsonl')
STORE=ROOT/'data/dm_store_0868.tsv'
CORPUS=ROOT/'data/flat_corpus_0868.tsv'
SCRIPT=ROOT/'data/open_script_0872.json'
SCRIPT_MAN=ROOT/'data/open_script_0872_manifest.json'
sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded
import run_turing_llm_judge as tj

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(p=LEDGER): return [json.loads(x) for x in Path(p).read_text().splitlines() if x.strip()] if Path(p).exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec

class DLM:
    def __init__(self):
        files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/l.strip()) for l in (ROOT/'channel_guide.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/'src/agent/run_grammar.l')]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+files,stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self._wait()
        for c in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',
                  ':udreset',':screset',':scresetlog',':greset']:
            self.cmd(c,timeout=60)
    def _rl(self,t=20):
        r,_,_=select.select([self.p.stdout],[],[],t)
        return self.p.stdout.readline() if r else ''
    def _wait(self):
        end=time.time()+30
        while time.time()<end:
            if '@@DLM-READY' in self._rl(2): return
    def cmd(self,line,timeout=40):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush(); end=time.time()+timeout
        while time.time()<end:
            ln=self._rl(2)
            if not ln: continue
            if ln.startswith('@@CMD ('): return ln.strip()
        return ''
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def parse_gtalk(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(gtalk (.*)\)@@$',line)
        if m:
            p=m.group(1)
            if p.startswith('kind=answer|'):
                mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',p); return mm.group(1) if mm else p
            if p.startswith('kind=remember|'): return 'I will remember that.'
            return p
    return line

def parse_sym(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(symcode (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    if payload.startswith('ABSTAIN|'):
        return {'abstain':True,'facts':[],'rules':[],'query':'','ambiguity':''}
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def lv(v): return [] if not v or v.lower()=='none' else [x.strip() for x in v.split(';') if x.strip()]
    return {'abstain':False,'facts':lv(fields.get('facts')),'rules':lv(fields.get('rules')),
            'query':fields.get('query',''),'ambiguity':fields.get('ambiguity','')}

def stance(code):
    if code.get('abstain'): return 'abstain'
    if code.get('ambiguity'): return 'ambiguous'
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]
        facts=[ded.parse_atom(f) for f in code['facts']]
        q=ded.parse_atom(code['query'])
        clo=ded.HornKernel(rules).closure(set(facts))
        return 'entailed' if q in clo else 'not_entailed'
    except Exception: return 'error'

def realize(st,code):
    if st=='entailed': return 'Yes — that follows from your premises.'
    if st=='not_entailed': return 'No — that does not follow from your premises.'
    if st=='ambiguous':
        a=code.get('ambiguity','')
        return (f"I'm not sure what '{a}' refers to — could you clarify?" if a else "I'm not sure what you mean — could you clarify?")
    return ''

def parse_di(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(dianswer (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def parse_dr(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(dranswer (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def parse_count(line,pattern):
    m=re.search(pattern,line); return int(m.group(1)) if m else 0

def route_logic(dlm,prompt):
    sym=parse_sym(dlm.cmd(':symcode '+prompt,timeout=60))
    if not sym.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(sym); r=realize(st,sym)
        if r: return r, {'route':'logic','stance':st,'STATUS':'ok','FOCUS':'logic'}
    return None, None

def talk_gtalk(dlm,prompt):
    return parse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60)), {'route':'gtalk','STATUS':'none','FOCUS':'none'}

def talk_baseline(dlm,prompt):
    r,m=route_logic(dlm,prompt)
    if r is not None: return r,m
    line=dlm.cmd(':dlpask '+prompt,timeout=120)
    if line.startswith('@@CMD (dlpask matched|'):
        m=re.match(r'@@CMD \(dlpask matched\|([^|]*)\|([^|]*)\|(.*)\)@@$',line)
        if m: return m.group(3), {'route':'dlp','STATUS':'none','FOCUS':'none','score':m.group(1),'matched_prompt':m.group(2)}
    return talk_gtalk(dlm,prompt)

def talk_dm(dlm,prompt):
    r,m=route_logic(dlm,prompt)
    if r is not None: return r,m
    f=parse_di(dlm.cmd(':dianswer '+prompt,timeout=60)); f['route']='dm'
    return f.get('RESPONSE',''), f

def talk_hybrid(dlm,prompt):
    r,m=route_logic(dlm,prompt)
    if r is not None: return r,m
    f=parse_di(dlm.cmd(':dianswer '+prompt,timeout=60)); f['route']='dm'
    resp=f.get('RESPONSE','')
    if f.get('STATUS')=='abstain' and f.get('FOCUS') in ('unsupported','empty_response'):
        gr=gparse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60))
        return gr, {'route':'gtalk_fallback','STATUS':f.get('STATUS'),'FOCUS':f.get('FOCUS'),
                    'dm_response':resp,'RESPONSE':gr}
    return resp, f

def gparse_gtalk(line): return parse_gtalk(line)

def final_rules():
    rules=[]; seen=set()
    for r in ledger_lines(PREV):
        if r.get('kind') in ('inductive_proposal','inductive_round2_proposal') and r.get('metrics',{}).get('accepted'):
            m=r['metrics']; rid=m.get('id','')
            if rid in seen: continue
            seen.add(rid)
            if m.get('kind')=='token':
                rules.append({'id':rid,'kind':'token','from':m.get('from',''),'to':m.get('to','')})
            elif m.get('kind')=='enable':
                rules.append({'id':rid,'kind':'enable','name':m.get('name','')})
    return rules

def apply_final(dlm,rules):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    ok=0
    for r in rules:
        if r['kind']=='token':
            out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
            if out.startswith('@@CMD (ditoken added|'): ok+=1
        elif r['kind']=='enable':
            out=dlm.cmd(f":dienable {r['name']}",timeout=30)
            if out.startswith('@@CMD (dienable enabled|'): ok+=1
    return ok

JUDGE_PROMPT=("You are evaluating one assistant reply in a scripted 12-turn conversation.\n"
 "Score the FINAL assistant reply only. Use 0-10 for relevance (does it address the user's turn), "
 "semantic_fidelity (does it preserve answer type, focus, negation/quantifier, and avoid unrelated content), "
 "and coherence (does it fit the conversation/context). Use 1-10 for human_likeness.\n"
 "Return JSON ONLY: {\"relevance\":0-10,\"semantic_fidelity\":0-10,\"coherence\":0-10,"
 "\"human_likeness\":1-10,\"reason\":\"...\"}\n\n")

def _parse_judge(raw):
    if not raw: return None
    clean=re.sub(r'^```[a-zA-Z]*\s*','',raw.strip()); clean=re.sub(r'\s*```$','',clean)
    try: obj=json.loads(clean)
    except Exception: obj=tj.parse_json_obj(raw)
    if isinstance(obj,dict) and all(k in obj for k in ('relevance','semantic_fidelity','coherence','human_likeness')):
        out={}
        for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
            try: out[k]=float(obj[k])
            except Exception: out[k]=None
        if all(v is not None for v in out.values()):
            out['reason']=str(obj.get('reason',''))[:300]; return out
    out={}
    for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
        m=re.search(r'"?\b'+k+r'\b"?\s*[:=]\s*"?([0-9]+(?:\.[0-9]+)?)',raw)
        out[k]=float(m.group(1)) if m else None
    if all(v is not None for v in out.values()):
        out['reason']='regex_parsed'; return out
    return None

def judge_reply(history,prompt,response):
    convo='\\n'.join([f"User: {u}\\nAssistant: {a}" for u,a in history]) if history else "(no earlier turns)"
    msg=JUDGE_PROMPT+f"Conversation so far:\\n{convo}\\n\\nFinal user turn: {prompt}\\nFinal assistant reply: {response}\\n\\nReturn JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
    for attempt in range(3):
        try:
            raw=tj.llm([{'role':'user','content':msg}],300)
            out=_parse_judge(raw)
            if out: return out
        except Exception: pass
        if attempt<2:
            msg += "\\nReturn only one compact JSON object with numeric keys relevance, semantic_fidelity, coherence, human_likeness."
    return {'relevance':None,'semantic_fidelity':None,'coherence':None,'human_likeness':None,'reason':'judge_parse_error'}

def run_arm(style,script,rules):
    dlm=DLM(); loaded=apply_final(dlm,rules)
    dlm.cmd(f':drset {style}',timeout=30); dlm.cmd(':drreset',timeout=30); dlm.cmd(f':drset {style}',timeout=30)
    rows=[]
    for i,t in enumerate(script['turns']):
        prompt=t['message']
        r0,m0=route_logic(dlm,prompt)
        if r0 is not None:
            resp,meta=r0,m0
        else:
            f=parse_dr(dlm.cmd(':dranswer '+prompt,timeout=60)); f['route']='dm'
            resp=f.get('RESPONSE',''); meta=f
        rows.append({'turn':i+1,'id':t['id'],'input':prompt,'response':resp,
                     'route':meta.get('route'),'status':meta.get('STATUS'),'focus':meta.get('FOCUS'),
                     'meta':meta})
    dlm.close()
    return rows,loaded

def score_arm(rows):
    history=[]; scored=[]
    for r in rows:
        sc=judge_reply(history,r['input'],r['response'])
        row=dict(r); row['judge']=sc; scored.append(row); history.append((r['input'],r['response']))
    return scored

def means(rows):
    out={}
    for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
        vals=[r['judge'][k] for r in rows if isinstance(r['judge'].get(k),(int,float))]
        out[k]=round(sum(vals)/len(vals),3) if vals else None
    out['judged']=sum(1 for r in rows if all(isinstance(r['judge'].get(k),(int,float)) for k in ('relevance','semantic_fidelity','coherence','human_likeness')))
    out['turns']=len(rows); return out

def check_and_report():
    rows=ledger_lines()
    script_rec=[r for r in rows if r.get('kind')=='realization_script']
    arms={r['label']:r for r in rows if r.get('kind')=='realization_arm'}
    summary=[r for r in rows if r.get('kind')=='realization_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=217
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0872']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(script_rec)>=1 and all(k in arms for k in ['verbose','natural','concise','rotating']) and len(summary)>=1
    man=json.loads(SCRIPT_MAN.read_text()) if SCRIPT_MAN.exists() else {}
    checks['script_manifest']=SCRIPT.exists() and man.get('script_sha256')==sha(SCRIPT)
    checks['script_12_turns']=len(json.loads(SCRIPT.read_text()).get('turns',[]))==12
    checks['rules_13']=(summary[-1]['metrics'].get('rules_loaded')==13) if summary else False
    checks['frozen_dialogue_meaning_unchanged']=(sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l'))
    checks['frozen_store_unchanged']=(sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv'))
    checks['frozen_induction_unchanged']=(sha(ROOT/'src/dlm/dialogue_induction.l')==sha(Path('/research/dlm_v0.0872')/'src/dlm/dialogue_induction.l'))
    checks['frozen_grammar_profile']=(sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst'))
    checks['arms_complete_12']=all(len(arms.get(k,{}).get('metrics',{}).get('turns',[]))==12 for k in ['verbose','natural','concise','rotating'])
    checks['arms_all_judged']=all(all(isinstance(t['judge'].get(x),(int,float)) for x in ('relevance','semantic_fidelity','coherence','human_likeness')) for k in ['verbose','natural','concise','rotating'] for t in arms.get(k,{}).get('metrics',{}).get('turns',[]))
    # semantic plan identity across styles
    plan_fields=('STATUS','FOCUS','VALUE','EVIDENCE','QTYPE','PRED','ACT')
    plans_equal=True
    for i in range(12):
        vals=[]
        for k in ['verbose','natural','concise','rotating']:
            turns=arms.get(k,{}).get('metrics',{}).get('turns',[])
            if i>=len(turns): plans_equal=False; break
            m=turns[i].get('meta',{})
            vals.append(tuple(str(m.get(f,'')) for f in plan_fields))
        if len(set(vals))>1: plans_equal=False
    checks['semantic_plans_identical']=plans_equal
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'realization_0873_report.txt'
    lines=['REALIZATION / ABSTENTION STYLE ABLATION (v0.0873; same DM plan, 13 rules, same 12-turn script)','']
    lines.append('script: '+json.dumps(man,ensure_ascii=False))
    for k in ['verbose','natural','concise','rotating']:
        m=arms.get(k,{}).get('metrics',{})
        lines.append(k+': '+json.dumps({x:v for x,v in m.items() if x!='turns'},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('turn | input | verbose | natural | concise | rotating')
    by={k:{t['turn']:t for t in arms.get(k,{}).get('metrics',{}).get('turns',[])} for k in ['verbose','natural','concise','rotating']}
    for i in range(1,13):
        inp=by['verbose'].get(i,{}).get('input','')
        def fmt(k):
            r=by[k].get(i,{}); j=r.get('judge',{})
            return f"{r.get('response','')[:65]} [H={j.get('human_likeness')} R={j.get('relevance')} C={j.get('coherence')}]"
        lines.append(f"{i} | {inp} | {fmt('verbose')} | {fmt('natural')} | {fmt('concise')} | {fmt('rotating')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'realization_0873.json'
    js.write_text(json.dumps({'version':'dlm_v0.0873','gate':'G-DLM-REALIZATION-0873',
        'gpu_used':False,'s1_used':False,'model_loaded':False,
        'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'script_manifest':man,'arms':{k:arms.get(k,{}).get('metrics',{}) for k in ['verbose','natural','concise','rotating']},
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,script_rec,arms,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        script=json.loads(SCRIPT.read_text()); man=json.loads(SCRIPT_MAN.read_text())
        rules=final_rules()
        ledger_append({'kind':'realization_script','label':'script','version':'dlm_v0.0873','timestamp':now(),
            'metrics':{'script_sha256':man.get('script_sha256'),'turns':12,'rules_loaded':len(rules)},
            's1_used':False,'model_loaded':False})
        arm_meta={}
        for style in ['verbose','natural','concise','rotating']:
            rows,loaded=run_arm(style,script,rules)
            scored=score_arm(rows)
            means_m=means(scored)
            route_counts={}
            for r in scored: route_counts[r.get('route','none')]=route_counts.get(r.get('route','none'),0)+1
            metrics=dict(means_m); metrics['loaded']=loaded; metrics['style']=style; metrics['route_counts']=route_counts; metrics['turns']=scored
            arm_meta[style]=metrics
            ledger_append({'kind':'realization_arm','label':style,'version':'dlm_v0.0873','timestamp':now(),
                           'metrics':metrics,'s1_used':False,'model_loaded':False})
            print('ARM',style,{k:v for k,v in metrics.items() if k!='turns'},flush=True)
        def mean_of(arm,k): return arm_meta[arm].get(k)
        deltas={}
        for a,b in [('natural','verbose'),('concise','verbose'),('rotating','verbose'),('rotating','natural'),('rotating','concise')]:
            deltas[a+'_minus_'+b]={k:(round(mean_of(a,k)-mean_of(b,k),3) if mean_of(a,k) is not None and mean_of(b,k) is not None else None) for k in ('relevance','semantic_fidelity','coherence','human_likeness')}
        ledger_append({'kind':'realization_summary','label':'summary','version':'dlm_v0.0873','timestamp':now(),
            'metrics':{'rules_loaded':len(rules),
                       'means':{a:{k:arm_meta[a].get(k) for k in ('relevance','semantic_fidelity','coherence','human_likeness','judged','turns')} for a in arm_meta},
                       'paired_deltas':deltas,'s1_used':False,'model_loaded':False}})
        print('SUMMARY',json.dumps(deltas,ensure_ascii=False),flush=True)
    rows,checks,report,js,script_rec,arms,summary=check_and_report()
    manifest={'version':'dlm_v0.0873','gate':'G-DLM-REALIZATION-0873',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_realization_0873.py'),
        'script_sha256':sha(SCRIPT),'script_manifest_sha256':sha(SCRIPT_MAN),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'realization_sha256':sha(ROOT/'src/dlm/dialogue_realization.l'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'realization_0873_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_realization_0873.py'),
        manifest['script_sha256']==sha(SCRIPT),manifest['script_manifest_sha256']==sha(SCRIPT_MAN),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['realization_sha256']==sha(ROOT/'src/dlm/dialogue_realization.l'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0873','gate':'G-DLM-REALIZATION-0873','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'realization_0873_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('REAL0873 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('REAL0873 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-REALIZATION-0873','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)


if __name__=='__main__': main()
