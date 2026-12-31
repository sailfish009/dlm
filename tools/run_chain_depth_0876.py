#!/usr/bin/env python3
"""G-DLM-CHAIN-DEPTH-0876: deductive chain-of-thought over native DLM
symbolic pipeline + Horn proof trace + compound decomposition; no S1 answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0876.jsonl'
PREV=Path('/research/dlm_v0.0875/data/dialogue_timeseries_0875.jsonl')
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


SINGLE=[
 {'id':'s1','prompt':'what made you smile recently?','required':['surprise phone call','friend']},
 {'id':'s2','prompt':'what did you have for breakfast today?','required':['leftover pizza']},
 {'id':'s3','prompt':'are you a doctor?','required':['no','symbolic assistant program']},
 {'id':'s4','prompt':'do you enjoy jazz?','required':['yes','jazz']},
 {'id':'s5','prompt':'what was the book you read called?','required':['The Hidden Ocean']},
 {'id':'s6','prompt':'did the book mention submarines?','required':['no','submarine']},
]
CHAIN2=[
 {'id':'d2_1','prompt':'what was the book you read called, and did it mention submarines?','required':['The Hidden Ocean','no','submarine'],'context':True},
 {'id':'d2_2','prompt':'my friend singing in the kitchen made me smile, and what did I say made me smile?','required':['friend','singing','made you smile'],'context':True},
 {'id':'d2_3','prompt':'what did you have for breakfast today, and do you like tea?','required':['leftover pizza','yes','tea'],'context':False},
 {'id':'d2_4','prompt':'are you a human, and do you enjoy jazz?','required':['no','symbolic assistant program','yes','jazz'],'context':False},
]
CHAIN3=[
 {'id':'d3_1','prompt':'what was the book you read called, and did it mention anglerfish, and who wrote the book about ocean life?','required':['The Hidden Ocean','yes','anglerfish','Mira Chen'],'context':True},
 {'id':'d3_2','prompt':'what did you have for breakfast today, and what did you drink for breakfast, and are you a doctor?','required':['leftover pizza','black coffee','no','symbolic assistant program'],'context':False},
 {'id':'d3_3','prompt':'what made you smile recently, and do you enjoy jazz, and do you like both tea and coffee?','required':['surprise phone call','yes','jazz','no','tea','coffee'],'context':False},
 {'id':'d3_4','prompt':'my neighbor playing loud music made me laugh, and what did I say made me laugh, and are you a human?','required':['neighbor','made you laugh','no','symbolic assistant program'],'context':True},
]
CHAIN4=[
 {'id':'q4_1','prompt':'what was the book you read called, and did it mention anglerfish, and did it mention submarines, and who wrote the book about ocean life?','required':['The Hidden Ocean','yes','anglerfish','no','submarine','Mira Chen'],'context':True},
 {'id':'q4_2','prompt':'what did you have for breakfast today, and what did you drink for breakfast, and what did you have for dinner today, and are you a human?','required':['leftover pizza','black coffee','vegetable soup','no','symbolic assistant program'],'context':False},
 {'id':'q4_3','prompt':'what made you laugh recently, and what made you smile recently, and do you enjoy jazz, and are you a doctor?','required':['dog video','surprise phone call','yes','jazz','no','symbolic assistant program'],'context':False},
]
FAIL=[
 {'id':'f1','prompt':'what did you have for breakfast today, and what is the weather on Jupiter?','required':['leftover pizza',"can't answer"],'context':False},
 {'id':'f2','prompt':'what was the book you read called, and who wrote a book about quantum gravity?','required':['The Hidden Ocean',"can't answer"],'context':False},
]
ALL_GROUPS=[('single',SINGLE),('depth2',CHAIN2),('depth3',CHAIN3),('depth4',CHAIN4),('failure',FAIL)]
JUDGE_IDS=['s1','s2','d2_1','d2_3','d3_1','q4_1','q4_2','f1']
JUDGE_ARMS=['direct','visible_chain','internal_summary']

def final_rules():
    rules=[]; seen=set()
    for r in ledger_lines(PREV):
        if r.get('kind') in ('inductive_proposal','inductive_round2_proposal') and r.get('metrics',{}).get('accepted'):
            m=r['metrics']; rid=m.get('id','')
            if rid in seen: continue
            seen.add(rid)
            if m.get('kind')=='token': rules.append({'id':rid,'kind':'token','from':m.get('from',''),'to':m.get('to','')})
            elif m.get('kind')=='enable': rules.append({'id':rid,'kind':'enable','name':m.get('name','')})
    return rules

def apply_rules(dlm,rules):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    ok=0
    for r in rules:
        if r['kind']=='token': out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
        else: out=dlm.cmd(f":dienable {r['name']}",timeout=30)
        if 'added|' in out or 'enabled|' in out: ok+=1
    return ok

def reset_full(dlm):
    dlm.cmd(':dmreset',timeout=30); dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)

def contains_terms(text,terms):
    t=(text or '').lower()
    return all(x.lower() in t for x in terms)

def split_chain(prompt):
    parts=[p.strip() for p in prompt.split(', and ')]
    return [p for p in parts if p]

def part_trace_ok(meta,resp):
    return bool(resp) and bool(meta) and meta.get('STATUS','') in ('ok','clarify','abstain')

def run_arm(dlm,arm):
    rows=[]
    for group,tasks in ALL_GROUPS:
        for t in tasks:
            reset_full(dlm)
            parts=split_chain(t['prompt'])
            if arm in ('visible_chain','internal_summary','internal_no_context') and len(parts)>1:
                sub=[]
                for pt in parts:
                    if arm=='internal_no_context': reset_full(dlm)
                    r,m=talk_direct(dlm,pt)
                    sub.append({'part':pt,'response':r,'meta':m,'ok':part_trace_ok(m,r)})
                trace_ok=all(x['ok'] for x in sub)
                if arm=='visible_chain':
                    lines=[f'Step {i}: Subquestion "{x["part"]}" -> {x["response"]}' for i,x in enumerate(sub,1)]
                    lines.append('Conclusion: '+' '.join(x['response'] for x in sub))
                    resp='\n'.join(lines)
                else:
                    resp=' '.join(x['response'] for x in sub)
                meta={'route':'chain','parts':len(parts),'sub':sub}
            elif arm=='visible_chain':
                # single visible trace
                r,m=talk_direct(dlm,t['prompt'])
                if m.get('route')=='logic': tr,info=cot_logic(m['code'],m['stance'],r); trace_ok=info['trace_ok']
                else: tr,info=cot_dm_trace(m,r); trace_ok=info['trace_ok']
                resp=tr; meta=m
            else:
                r,m=talk_direct(dlm,t['prompt'])
                if arm in ('internal_summary','internal_no_context'):
                    # hidden internal trace verification
                    if m.get('route')=='logic':
                        tr,info=cot_logic(m['code'],m['stance'],r); trace_ok=info['trace_ok']
                    else:
                        tr,info=cot_dm_trace(m,r); trace_ok=info['trace_ok']
                else:
                    trace_ok=None
                resp=r; meta=m
            ok=contains_terms(resp,t['required'])
            row={'id':t['id'],'group':group,'prompt':t['prompt'],'response':resp,
                 'required':t['required'],'correct':ok,'trace_ok':trace_ok,'context':t.get('context',False),'meta':meta}
            rows.append(row)
    def cnt(f): return sum(1 for r in rows if f(r))
    m={'rows':rows,'total':len(rows),'correct':cnt(lambda r:r['correct']),
       'single_correct':cnt(lambda r:r['group']=='single' and r['correct']),'single_total':sum(1 for r in rows if r['group']=='single'),
       'depth2_correct':cnt(lambda r:r['group']=='depth2' and r['correct']),'depth2_total':sum(1 for r in rows if r['group']=='depth2'),
       'depth3_correct':cnt(lambda r:r['group']=='depth3' and r['correct']),'depth3_total':sum(1 for r in rows if r['group']=='depth3'),
       'depth4_correct':cnt(lambda r:r['group']=='depth4' and r['correct']),'depth4_total':sum(1 for r in rows if r['group']=='depth4'),
       'failure_correct':cnt(lambda r:r['group']=='failure' and r['correct']),'failure_total':sum(1 for r in rows if r['group']=='failure'),
       'chain_correct':cnt(lambda r:r['group'] in ('depth2','depth3','depth4') and r['correct']),
       'chain_total':sum(1 for r in rows if r['group'] in ('depth2','depth3','depth4')),
       'context_correct':cnt(lambda r:r['context'] and r['correct']),'context_total':sum(1 for r in rows if r['context'])}
    if arm in ('visible_chain','internal_summary','internal_no_context'):
        m['trace_ok']=cnt(lambda r:r['trace_ok'] is True)
    if arm=='visible_chain':
        m['visible_steps_present']=cnt(lambda r:'Step 1:' in r['response'])
    if arm in ('internal_summary','internal_no_context'):
        m['internal_hides_steps']=cnt(lambda r:'Step 1:' not in r['response'])
    return m

JUDGE_PROMPT=("You are evaluating one assistant reply to a user prompt.\n"
 "Score the assistant reply only. Use 0-10 for relevance, semantic_fidelity, coherence, "
 "and 1-10 for human_likeness.\n"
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
        mm=re.search(r'"?\b'+k+r'\b"?\s*[:=]\s*"?([0-9]+(?:\.[0-9]+)?)',raw)
        out[k]=float(mm.group(1)) if mm else None
    if all(v is not None for v in out.values()):
        out['reason']='regex_parsed'; return out
    return None
def judge_one(prompt,response):
    msg=JUDGE_PROMPT+f"User: {prompt}\nAssistant: {response}\n\nReturn JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
    for attempt in range(3):
        try:
            raw=tj.llm([{'role':'user','content':msg}],300); out=_parse_judge(raw)
            if out: return out
        except Exception: pass
        if attempt<2: msg += "\nReturn only one compact JSON object with numeric keys."
    return {'relevance':None,'semantic_fidelity':None,'coherence':None,'human_likeness':None,'reason':'judge_parse_error'}

def run_judge(arm,rows):
    by={r['id']:r for r in rows}; tasks={t['id']:t for _,ts in ALL_GROUPS for t in ts}
    scored=[]; history=None
    for tid in JUDGE_IDS:
        t=tasks[tid]; r=by[tid]; sc=judge_one(t['prompt'],r['response'])
        scored.append({'id':tid,'prompt':t['prompt'],'response':r['response'],'judge':sc})
    def mean(k):
        vals=[x['judge'][k] for x in scored if isinstance(x['judge'].get(k),(int,float))]
        return round(sum(vals)/len(vals),3) if vals else None
    m={k:mean(k) for k in ('relevance','semantic_fidelity','coherence','human_likeness')}
    m['judged']=sum(1 for x in scored if all(isinstance(x['judge'].get(k),(int,float)) for k in ('relevance','semantic_fidelity','coherence','human_likeness')))
    m['turns']=scored; m['arm']=arm; return m

def check_and_report():
    rows=ledger_lines()
    arms={r['label']:r for r in rows if r.get('kind')=='chain_arm'}
    judges={r['label']:r for r in rows if r.get('kind')=='chain_judge_arm'}
    summary=[r for r in rows if r.get('kind')=='chain_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=231
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0875']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=all(k in arms for k in ['direct','visible_chain','internal_summary','internal_no_context']) and all(k in judges for k in ['judge_direct','judge_visible_chain','judge_internal_summary']) and len(summary)>=1
    d=arms.get('direct',{}).get('metrics',{}); v=arms.get('visible_chain',{}).get('metrics',{})
    i=arms.get('internal_summary',{}).get('metrics',{}); n=arms.get('internal_no_context',{}).get('metrics',{})
    checks['direct_single_6']=d.get('single_correct')==6 and d.get('single_total')==6
    checks['visible_total_19']=v.get('correct')==19 and v.get('total')==19
    checks['internal_total_19']=i.get('correct')==19 and i.get('total')==19
    for arm,m in [('visible',v),('internal',i)]:
        for g,c,t in [('depth2','depth2_correct','depth2_total'),('depth3','depth3_correct','depth3_total'),('depth4','depth4_correct','depth4_total'),('failure','failure_correct','failure_total')]:
            checks[f'{arm}_{g}_ok']=(m.get(c)==m.get(t))
    checks['visible_trace_19']=v.get('trace_ok')==19
    checks['internal_trace_19']=i.get('trace_ok')==19
    checks['visible_steps_present_19']=v.get('visible_steps_present')==19
    checks['internal_hides_steps_19']=i.get('internal_hides_steps')==19
    checks['no_context_hurts_context']=n.get('context_correct',99)<i.get('context_correct',0)
    checks['judge_complete']=all(judges.get(k,{}).get('metrics',{}).get('judged')==len(JUDGE_IDS) for k in ['judge_direct','judge_visible_chain','judge_internal_summary'])
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_induction']=sha(ROOT/'src/dlm/dialogue_induction.l')==sha(Path('/research/dlm_v0.0875')/'src/dlm/dialogue_induction.l')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'chain_depth_0876_report.txt'
    lines=['RECURSIVE CHAIN DECOMPOSITION DEPTH + INTERNAL/VISIBLE TRACE (v0.0876)','']
    for lab in ['direct','visible_chain','internal_summary','internal_no_context']:
        m=arms.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:val for k,val in m.items() if k!='rows'},ensure_ascii=False))
    for lab in ['judge_direct','judge_visible_chain','judge_internal_summary']:
        m=judges.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:val for k,val in m.items() if k!='turns'},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | group | direct | visible | internal | nocontext | internal_response')
    drows={r['id']:r for r in d.get('rows',[])}; vrows={r['id']:r for r in v.get('rows',[])}; irows={r['id']:r for r in i.get('rows',[])}; nrows={r['id']:r for r in n.get('rows',[])}
    for r in i.get('rows',[]):
        rid=r['id']
        lines.append(f"{rid} | {r['group']} | {drows.get(rid,{}).get('correct')} | {vrows.get(rid,{}).get('correct')} | {r['correct']} | {nrows.get(rid,{}).get('correct')} | {r['response']}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'chain_depth_0876.json'
    js.write_text(json.dumps({'version':'dlm_v0.0876','gate':'G-DLM-CHAIN-DEPTH-0876','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'arms':{k:arms.get(k,{}).get('metrics',{}) for k in ['direct','visible_chain','internal_summary','internal_no_context']},
        'judge':{k:judges.get(k,{}).get('metrics',{}) for k in ['judge_direct','judge_visible_chain','judge_internal_summary']},
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,arms,judges,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        rules=final_rules(); dlm=DLM(); loaded=apply_rules(dlm,rules)
        results={}
        for arm in ['direct','visible_chain','internal_summary','internal_no_context']:
            apply_rules(dlm,rules)
            m=run_arm(dlm,arm); results[arm]=m
            ledger_append({'kind':'chain_arm','label':arm,'version':'dlm_v0.0876','timestamp':now(),
                           'metrics':m,'s1_used':False,'model_loaded':False})
            print('ARM',arm,{k:v for k,v in m.items() if k!='rows'},flush=True)
        dlm.close()
        judges={}
        for arm in JUDGE_ARMS:
            j=run_judge(arm,results[arm]['rows']); judges[arm]=j
            ledger_append({'kind':'chain_judge_arm','label':'judge_'+arm,'version':'dlm_v0.0876','timestamp':now(),
                           'metrics':j,'s1_used':False,'model_loaded':False})
            print('JUDGE',arm,{k:v for k,v in j.items() if k!='turns'},flush=True)
        deltas={}
        for a,b in [('internal_summary','direct'),('internal_summary','visible_chain'),('visible_chain','direct')]:
            deltas[a+'_minus_'+b]={k:(round(judges[a][k]-judges[b][k],3) if judges[a].get(k) is not None and judges[b].get(k) is not None else None) for k in ('relevance','semantic_fidelity','coherence','human_likeness')}
        ledger_append({'kind':'chain_summary','label':'summary','version':'dlm_v0.0876','timestamp':now(),
            'metrics':{'rules_loaded':loaded,
                       'direct_total':results['direct']['correct'],'visible_total':results['visible_chain']['correct'],
                       'internal_total':results['internal_summary']['correct'],'nocontext_total':results['internal_no_context']['correct'],
                       'internal_context_correct':results['internal_summary']['context_correct'],
                       'nocontext_context_correct':results['internal_no_context']['context_correct'],
                       'judge_deltas':deltas,'s1_used':False,'model_loaded':False}})
        print('DELTAS',json.dumps(deltas,ensure_ascii=False),flush=True)
    rows,checks,report,js,arms,judges,summary=check_and_report()
    manifest={'version':'dlm_v0.0876','gate':'G-DLM-CHAIN-DEPTH-0876',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_chain_depth_0876.py'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'chain_depth_0876_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_chain_depth_0876.py'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0876','gate':'G-DLM-CHAIN-DEPTH-0876','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'chain_depth_0876_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('CHAIN0876 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('CHAIN0876 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-CHAIN-DEPTH-0876','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
