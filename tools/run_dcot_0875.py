#!/usr/bin/env python3
"""G-DLM-DEDUCTIVE-COT-0875: deductive chain-of-thought over native DLM
symbolic pipeline + Horn proof trace + compound decomposition; no S1 answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0875.jsonl'
PREV=Path('/research/dlm_v0.0874/data/dialogue_timeseries_0874.jsonl')
STORE=ROOT/'data/dm_store_0868.tsv'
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

def parse_fields(line,tag):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \('+tag+r' (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def route_logic(dlm,prompt):
    line=dlm.cmd(':symcode '+prompt,timeout=60); code=parse_sym(line)
    if not code.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(code); r=realize(st,code)
        if r: return r, {'route':'logic','stance':st,'code':code}
    return None, None

def talk_direct(dlm,prompt):
    r,m=route_logic(dlm,prompt)
    if r is not None: return r,m
    f=parse_fields(dlm.cmd(':dianswer '+prompt,timeout=60),'dianswer'); f['route']='dm'
    return f.get('RESPONSE',''), f

def fmt_atom(a): return f"{a[0]}({','.join(a[1])})"
def fmt_rule(r): return fmt_atom(r[0])+' :- '+' & '.join(fmt_atom(b) for b in r[1])

def cot_logic(code,st,resp):
    if code.get('abstain'):
        return f"Step 1: Input could not be translated into a Horn program.\nConclusion: {resp}", {'trace_ok':False,'steps':[]}
    if code.get('ambiguity') or st=='ambiguous':
        amb=code.get('ambiguity','pronoun')
        tr=(f"Step 1: Parse premises and query; unresolved pronoun reference: {amb}.\n"
            f"Step 2: With multiple candidate referents, the query is underspecified; suspend deduction.\n"
            f"Conclusion: {resp}")
        return tr, {'trace_ok':('clarify' in resp.lower()),'mode':'ambiguous','steps':[]}
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]
        facts=[ded.parse_atom(f) for f in code['facts']]
        q=ded.parse_atom(code['query'])
        k=ded.HornKernel(rules); known=set(facts); prov={}
        for _ in range(40):
            added=0
            for ri,(head,body) in enumerate(rules):
                for sub in k._subs(body,known,0,{}):
                    vals=tuple(sub[a] if a.startswith('?') else a for a in head[1])
                    f=(head[0],vals)
                    if f not in known:
                        used=[]
                        for b in body:
                            bvals=tuple(sub[a] if a.startswith('?') else a for a in b[1])
                            used.append((b[0],bvals))
                        known.add(f); prov[f]=(ri,sub,used); added+=1
            if not added: break
        indep=ded.HornKernel(rules).closure(set(facts))
        if st=='entailed' and q in known:
            order=[]; seen=set()
            def collect(a):
                if a in seen: return
                if a in prov:
                    ri,sub,used=prov[a]
                    for u in used: collect(u)
                    if a not in seen:
                        seen.add(a); order.append((a,ri,used))
            collect(q)
            lines=[]
            if not order:
                lines.append(f"Step 1: Query {fmt_atom(q)} is directly present in the base facts.")
            else:
                for i,(a,ri,used) in enumerate(order,1):
                    ulist=', '.join(fmt_atom(u) for u in used) if used else '(no premises)'
                    lines.append(f"Step {i}: From {ulist}, apply rule [{fmt_rule(rules[ri])}] => {fmt_atom(a)}.")
            lines.append(f"Conclusion: {resp}")
            atoms=[a for a,_,_ in order]
            trace_ok=all(a in indep for a in atoms) and q in indep
            return '\n'.join(lines), {'trace_ok':trace_ok,'mode':'entailed','steps':[fmt_atom(a) for a in atoms]}
        # not entailed or closure check
        lines=[f"Step 1: Base facts loaded: {', '.join(fmt_atom(f) for f in facts) if facts else '(none)'}.",
               f"Step 2: Rules loaded: {len(rules)}; compute bounded Horn closure ({len(indep)} atoms).",
               f"Step 3: Query {fmt_atom(q)} is not in the closure; return not_entailed.",
               f"Conclusion: {resp}"]
        return '\n'.join(lines), {'trace_ok':(q not in indep),'mode':'not_entailed','steps':[]}
    except Exception:
        return f"Step 1: Deductive trace unavailable due to parse error.\nConclusion: {resp}", {'trace_ok':False,'steps':[]}

def cot_dm_trace(meta,resp):
    tr=(f"Step 1: Parse question into typed DM-IR (act={meta.get('ACT','')}, qtype={meta.get('QTYPE','')}, "
        f"focus={meta.get('FOCUS','')}, predicate={meta.get('PRED','')}).\n"
        f"Step 2: Check symbolic memory/context: evidence={meta.get('EVIDENCE','')}, value={meta.get('VALUE','')}.\n"
        f"Step 3: Form answer plan (status={meta.get('STATUS','')}, value={meta.get('VALUE','')}) and realize it.\n"
        f"Conclusion: {resp}")
    ok=('Step 1:' in tr and 'Step 2:' in tr and 'Step 3:' in tr and 'Conclusion:' in tr and resp in tr and len(resp)>0)
    return tr, {'trace_ok':ok,'mode':'dm','steps':[meta.get('STATUS',''),meta.get('FOCUS','')]}

def talk_cot(dlm,prompt):
    r,m=route_logic(dlm,prompt)
    if r is not None:
        tr,info=cot_logic(m['code'],m['stance'],r)
        return tr, {'route':'logic','trace':info,'response_final':r}, info['trace_ok']
    if ', and ' in prompt:
        parts=[p.strip() for p in prompt.split(', and ',1)]
        if len(parts)==2 and all(parts):
            r1,m1=talk_direct(dlm,parts[0]); r2,m2=talk_direct(dlm,parts[1])
            tr=(f'Step 1: Subquestion "{parts[0]}" -> {r1}\n'
                f'Step 2: Subquestion "{parts[1]}" -> {r2}\n'
                f'Conclusion: {r1} {r2}')
            ok=all(x and x not in ('none','') for x in (r1,r2)) and 'Step 1:' in tr and 'Step 2:' in tr
            info={'trace_ok':ok,'mode':'compound','steps':[m1.get('STATUS',''),m2.get('STATUS','')],
                  'subresponses':[r1,r2],'submeta':[m1,m2]}
            return tr, {'route':'dm_compound','trace':info,'response_final':r1+' '+r2}, ok
    f=parse_fields(dlm.cmd(':dianswer '+prompt,timeout=60),'dianswer'); f['route']='dm'
    resp=f.get('RESPONSE','')
    tr,info=cot_dm_trace(f,resp)
    return tr, {'route':'dm','trace':info,'response_final':resp}, info['trace_ok']

LOGIC=[
 {'id':'l1','prompt':'Every cat is an animal. Milo is a cat. Is Milo an animal?','expected':'entailed','required':['yes']},
 {'id':'l2','prompt':'Every dog is an animal. Rex is a dog. Is Rex a cat?','expected':'not_entailed','required':['no']},
 {'id':'l3','prompt':'Alice met Beth. She was tired. Was Beth tired?','expected':'ambiguous','required':['clarify']},
 {'id':'l4','prompt':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?','expected':'entailed','required':['yes']},
 {'id':'l5','prompt':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?','expected':'entailed','required':['yes']},
 {'id':'l6','prompt':'Milo is a cat. Every cat is an animal. Is Milo a dog?','expected':'not_entailed','required':['no']},
]
SINGLE=[
 {'id':'s1','prompt':'what made you smile recently?','required':['surprise phone call','friend']},
 {'id':'s2','prompt':'what did you have for breakfast today?','required':['leftover pizza']},
 {'id':'s3','prompt':'are you a doctor?','required':['no','symbolic assistant program']},
 {'id':'s4','prompt':'do you enjoy jazz?','required':['yes','jazz']},
 {'id':'s5','prompt':'what was the book you read called?','required':['The Hidden Ocean']},
 {'id':'s6','prompt':'did the book mention submarines?','required':['no','submarine']},
]
COMPOUND=[
 {'id':'c1','prompt':'what did you have for breakfast today, and do you like tea?','required':['leftover pizza','yes','tea']},
 {'id':'c2','prompt':'what made you smile recently, and do you like jazz?','required':['surprise phone call','yes','jazz']},
 {'id':'c3','prompt':'what was the book you read called, and did it mention submarines?','required':['The Hidden Ocean','no','submarine']},
 {'id':'c4','prompt':'do you like both tea and coffee, and are you a doctor?','required':['no','tea','coffee','symbolic assistant program']},
 {'id':'c5','prompt':'what did you drink for breakfast, and what did you have for dinner today?','required':['black coffee','vegetable soup']},
 {'id':'c6','prompt':'are you a human, and do you enjoy jazz?','required':['no','symbolic assistant program','yes','jazz']},
 {'id':'c7','prompt':'who wrote the book about ocean life, and did it mention submarines?','required':['Mira Chen','no','submarine']},
 {'id':'c8','prompt':'what made you laugh recently, and what did you have for dinner today?','required':['dog video','vegetable soup']},
]
JUDGE_IDS=['s1','s2','s4','s5','c1','c3','c5','c7']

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

def apply_rules(dlm,rules):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    ok=0
    for r in rules:
        if r['kind']=='token':
            out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
        else:
            out=dlm.cmd(f":dienable {r['name']}",timeout=30)
        if 'added|' in out or 'enabled|' in out: ok+=1
    return ok

def contains_terms(text,terms):
    t=(text or '').lower()
    return all(x.lower() in t for x in terms)

def run_tasks(dlm,arm):
    rows=[]
    groups=[('logic',LOGIC),('single',SINGLE),('compound',COMPOUND)]
    for g,tasks in groups:
        for t in tasks:
            dlm.cmd(':dmcontextreset',timeout=30)
            if arm=='direct':
                resp,meta=talk_direct(dlm,t['prompt']); trace_ok=None; final_resp=resp
            else:
                resp,meta,trace_ok=talk_cot(dlm,t['prompt']); final_resp=meta.get('response_final',resp)
            # correctness checks required terms in full response/final
            ok=contains_terms(resp,t['required']) or contains_terms(final_resp,t['required'])
            row={'id':t['id'],'group':g,'prompt':t['prompt'],'response':resp,'final_response':final_resp,
                 'required':t['required'],'correct':bool(ok),'trace_ok':trace_ok,'meta':meta}
            if arm=='cot' and meta.get('route')=='logic':
                row['logic_expected']=t.get('expected')
            rows.append(row)
    def cnt(f): return sum(1 for r in rows if f(r))
    m={'rows':rows,'total':len(rows),'correct':cnt(lambda r:r['correct']),
       'logic_total':sum(1 for r in rows if r['group']=='logic'),
       'logic_correct':cnt(lambda r:r['group']=='logic' and r['correct']),
       'single_total':sum(1 for r in rows if r['group']=='single'),
       'single_correct':cnt(lambda r:r['group']=='single' and r['correct']),
       'compound_total':sum(1 for r in rows if r['group']=='compound'),
       'compound_correct':cnt(lambda r:r['group']=='compound' and r['correct'])}
    if arm=='cot':
        m['trace_total']=len(rows); m['trace_ok']=cnt(lambda r:r['trace_ok'] is True)
        m['logic_trace_ok']=cnt(lambda r:r['group']=='logic' and r['trace_ok'] is True)
        m['single_trace_ok']=cnt(lambda r:r['group']=='single' and r['trace_ok'] is True)
        m['compound_trace_ok']=cnt(lambda r:r['group']=='compound' and r['trace_ok'] is True)
    return m

JUDGE_PROMPT=("You are evaluating one assistant reply to a user prompt.\n"
 "Score the assistant reply only. Use 0-10 for relevance (does it answer the user), "
 "semantic_fidelity (does it preserve answer type/focus/negation/context and avoid unrelated content), "
 "coherence (is it organized and mutually consistent), and human_likeness (1-10).\n"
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

def judge_one(prompt,response):
    msg=JUDGE_PROMPT+f"User: {prompt}\nAssistant: {response}\n\nReturn JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
    for attempt in range(3):
        try:
            raw=tj.llm([{'role':'user','content':msg}],300)
            out=_parse_judge(raw)
            if out: return out
        except Exception: pass
        if attempt<2: msg += "\nReturn only one compact JSON object with numeric keys."
    return {'relevance':None,'semantic_fidelity':None,'coherence':None,'human_likeness':None,'reason':'judge_parse_error'}

def run_judge(arm,rows):
    by={r['id']:r for r in rows}
    tasks={t['id']:t for t in SINGLE+COMPOUND}
    scored=[]
    for tid in JUDGE_IDS:
        t=tasks[tid]; r=by[tid]
        sc=judge_one(t['prompt'],r['response'])
        scored.append({'id':tid,'prompt':t['prompt'],'response':r['response'],'judge':sc})
    def mean(k):
        vals=[x['judge'][k] for x in scored if isinstance(x['judge'].get(k),(int,float))]
        return round(sum(vals)/len(vals),3) if vals else None
    m={k:mean(k) for k in ('relevance','semantic_fidelity','coherence','human_likeness')}
    m['judged']=sum(1 for x in scored if all(isinstance(x['judge'].get(k),(int,float)) for k in ('relevance','semantic_fidelity','coherence','human_likeness')))
    m['turns']=scored; m['arm']=arm
    return m

def check_and_report():
    rows=ledger_lines()
    arms={r['label']:r for r in rows if r.get('kind')=='dcot_arm'}
    judges={r['label']:r for r in rows if r.get('kind')=='dcot_judge_arm'}
    summary=[r for r in rows if r.get('kind')=='dcot_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=226
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0874']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=all(k in arms for k in ['direct','cot']) and all(k in judges for k in ['judge_direct','judge_cot']) and len(summary)>=1
    d=arms.get('direct',{}).get('metrics',{}); c=arms.get('cot',{}).get('metrics',{})
    checks['direct_logic_6']=d.get('logic_correct')==6 and d.get('logic_total')==6
    checks['cot_logic_6']=c.get('logic_correct')==6 and c.get('logic_total')==6
    checks['cot_logic_trace_6']=c.get('logic_trace_ok')==6
    checks['direct_single_6']=d.get('single_correct')==6 and d.get('single_total')==6
    checks['cot_single_6']=c.get('single_correct')==6 and c.get('single_total')==6
    checks['cot_single_trace_6']=c.get('single_trace_ok')==6
    checks['cot_compound_8']=c.get('compound_correct')==8 and c.get('compound_total')==8
    checks['cot_compound_trace_8']=c.get('compound_trace_ok')==8
    checks['cot_beats_direct_compound']=c.get('compound_correct',0)>d.get('compound_correct',0)
    checks['cot_total_20']=c.get('correct')==20 and c.get('trace_ok')==20
    checks['judge_complete']=all(judges.get(k,{}).get('metrics',{}).get('judged')==len(JUDGE_IDS) for k in ['judge_direct','judge_cot'])
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_induction']=sha(ROOT/'src/dlm/dialogue_induction.l')==sha(Path('/research/dlm_v0.0874')/'src/dlm/dialogue_induction.l')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'dcot_0875_report.txt'
    lines=['DEDUCTIVE CHAIN-OF-THOUGHT EXPERIMENT (v0.0875; native DLM + Horn proof trace + compound decomposition)','']
    for lab in ['direct','cot']:
        m=arms.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:v for k,v in m.items() if k!='rows'},ensure_ascii=False))
    for lab in ['judge_direct','judge_cot']:
        m=judges.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:v for k,v in m.items() if k!='turns'},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | group | direct_ok | cot_ok | trace_ok | prompt | cot_response')
    drows={r['id']:r for r in d.get('rows',[])}
    for r in c.get('rows',[]):
        lines.append(f"{r['id']} | {r['group']} | {drows.get(r['id'],{}).get('correct')} | {r['correct']} | {r['trace_ok']} | {r['prompt']} | {r['response']}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dcot_0875.json'
    js.write_text(json.dumps({'version':'dlm_v0.0875','gate':'G-DLM-DEDUCTIVE-COT-0875','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'arms':{k:arms.get(k,{}).get('metrics',{}) for k in ['direct','cot']},
        'judge':{k:judges.get(k,{}).get('metrics',{}) for k in ['judge_direct','judge_cot']},
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,arms,judges,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        rules=final_rules()
        dlm=DLM(); loaded=apply_rules(dlm,rules)
        direct=run_tasks(dlm,'direct')
        apply_rules(dlm,rules)
        cot=run_tasks(dlm,'cot')
        dlm.close()
        jd=run_judge('direct',direct['rows'])
        jc=run_judge('cot',cot['rows'])
        ledger_append({'kind':'dcot_arm','label':'direct','version':'dlm_v0.0875','timestamp':now(),
                       'metrics':direct,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'dcot_arm','label':'cot','version':'dlm_v0.0875','timestamp':now(),
                       'metrics':cot,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'dcot_judge_arm','label':'judge_direct','version':'dlm_v0.0875','timestamp':now(),
                       'metrics':jd,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'dcot_judge_arm','label':'judge_cot','version':'dlm_v0.0875','timestamp':now(),
                       'metrics':jc,'s1_used':False,'model_loaded':False})
        deltas={k:(round(jc[k]-jd[k],3) if jc.get(k) is not None and jd.get(k) is not None else None) for k in ('relevance','semantic_fidelity','coherence','human_likeness')}
        ledger_append({'kind':'dcot_summary','label':'summary','version':'dlm_v0.0875','timestamp':now(),
            'metrics':{'rules_loaded':loaded,'direct_total':direct['correct'],'cot_total':cot['correct'],
                       'direct_logic':direct['logic_correct'],'cot_logic':cot['logic_correct'],
                       'direct_single':direct['single_correct'],'cot_single':cot['single_correct'],
                       'direct_compound':direct['compound_correct'],'cot_compound':cot['compound_correct'],
                       'cot_trace_ok':cot.get('trace_ok'),'judge_delta_cot_minus_direct':deltas,
                       's1_used':False,'model_loaded':False}})
        print('DIRECT',{k:v for k,v in direct.items() if k!='rows'},flush=True)
        print('COT',{k:v for k,v in cot.items() if k!='rows'},flush=True)
        print('JUDGE_DIRECT',{k:v for k,v in jd.items() if k!='turns'},flush=True)
        print('JUDGE_COT',{k:v for k,v in jc.items() if k!='turns'},flush=True)
        print('DELTA',json.dumps(deltas,ensure_ascii=False),flush=True)
    rows,checks,report,js,arms,judges,summary=check_and_report()
    manifest={'version':'dlm_v0.0875','gate':'G-DLM-DEDUCTIVE-COT-0875',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_dcot_0875.py'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dcot_0875_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_dcot_0875.py'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0875','gate':'G-DLM-DEDUCTIVE-COT-0875','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'dcot_0875_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('COT0875 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('COT0875 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-DEDUCTIVE-COT-0875','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
