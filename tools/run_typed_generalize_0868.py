#!/usr/bin/env python3
"""G-DLM-TYPED-GENERALIZE-0868: DM-IR generalization on regression+heldout probes,
live router trace, and fixed-question paired qwen4-max judge evaluation; no S1
model answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
BASE=Path('/research/dlm_v0.0867')
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0868.jsonl'
PREV=Path('/research/dlm_v0.0867/data/dialogue_timeseries_0867.jsonl')
STORE=ROOT/'data/dm_store_0868.tsv'
CORPUS=ROOT/'data/flat_corpus_0868.tsv'
PROBES=json.loads((ROOT/'data/dm_probes_0868.json').read_text())

sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded
import run_turing_llm_judge as tj

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()] if LEDGER.exists() else []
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
                mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',p)
                return mm.group(1) if mm else p
            if p.startswith('kind=remember|'):
                return 'I will remember that.'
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
    except Exception:
        return 'error'

def realize(st,code):
    if st=='entailed': return 'Yes — that follows from your premises.'
    if st=='not_entailed': return 'No — that does not follow from your premises.'
    if st=='ambiguous':
        a=code.get('ambiguity','')
        return (f"I'm not sure what '{a}' refers to — could you clarify?" if a else "I'm not sure what you mean — could you clarify?")
    return ''

def parse_dm(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(dmanswer (.*)\)@@$',line)
        payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def parse_count(line,pattern):
    m=re.search(pattern,line); return int(m.group(1)) if m else 0

def talk_baseline(dlm,prompt):
    sym=parse_sym(dlm.cmd(':symcode '+prompt,timeout=60))
    if not sym.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(sym); r=realize(st,sym)
        if r: return r, {'route':'logic','stance':st}
    line=dlm.cmd(':dlpask '+prompt,timeout=120)
    if line.startswith('@@CMD (dlpask matched|'):
        m=re.match(r'@@CMD \(dlpask matched\|([^|]*)\|([^|]*)\|(.*)\)@@$',line)
        if m: return m.group(3), {'route':'dlp','score':m.group(1),'matched_prompt':m.group(2)}
    resp=parse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60))
    return resp, {'route':'gtalk'}

def talk_proposed(dlm,prompt):
    sym=parse_sym(dlm.cmd(':symcode '+prompt,timeout=60))
    if not sym.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(sym); r=realize(st,sym)
        if r: return r, {'route':'logic','stance':st,'STATUS':'ok','ACT':'logic','QTYPE':'logic',
                         'FOCUS':'logic','PRED':'logic','VALUE':'','EVIDENCE':'kernel:logic',
                         'STANCE':'verified','MOVE':'answer','RESPONSE':r}
    fields=parse_dm(dlm.cmd(':dmanswer '+prompt,timeout=60))
    fields['route']='dm'
    return fields.get('RESPONSE',''), fields

def answer_ok(resp,exp):
    t=(resp or '').lower()
    must=all(x.lower() in t for x in exp.get('must_contain',[]))
    forbid=all(x.lower() not in t for x in exp.get('must_not_contain',[]))
    return must and forbid

def faithful_ok(meta,resp):
    status=meta.get('STATUS',''); val=meta.get('VALUE',''); t=(resp or '').lower()
    if status!='ok':
        if status=='clarify': return ('clarify' in t or '?' in (resp or ''))
        if status=='abstain': return ("can't answer" in t or "don't have" in t)
        return False
    if val in ('yes','no'): return t.startswith(val)
    if val in ('','unresolved','unknown'): return True
    return val.lower() in t

def eval_probe(arm,p,resp,meta):
    exp=p['expected']; checks={'answer_ok':answer_ok(resp,exp)}
    if arm=='baseline':
        checks['correct']=checks['answer_ok']; return checks
    parse_ok=True
    for f,k in [('STATUS','status'),('ACT','act'),('QTYPE','qtype'),('FOCUS','focus'),('PRED','pred')]:
        if k in exp and exp[k] is not None and meta.get(f,'')!=exp[k]: parse_ok=False
    val_ok=(meta.get('VALUE','')==exp.get('value',''))
    ev=meta.get('EVIDENCE','none')
    ev_ok=(ev.startswith('store:') or ev.startswith('dialogue_memory:') or ev.startswith('kernel:')) if exp['status']=='ok' else (ev=='none')
    checks['parse_ok']=parse_ok; checks['plan_value_ok']=val_ok
    checks['plan_evidence_ok']=ev_ok; checks['faithful_ok']=faithful_ok(meta,resp)
    checks['correct']=all(checks[k] for k in ['parse_ok','plan_value_ok','plan_evidence_ok','faithful_ok','answer_ok'])
    return checks

def run_probe_arm(arm):
    dlm=DLM(); loaded=0
    if arm=='baseline':
        loaded=parse_count(dlm.cmd(f':dlpload {CORPUS} 100',timeout=120),r'dlpload (\d+)')
    else:
        dlm.cmd(':dmreset',timeout=30)
        loaded=parse_count(dlm.cmd(f':dmload {STORE}',timeout=60),r'loaded=(\d+)')
    rows=[]
    for seq in PROBES['sequences']:
        if arm=='baseline':
            dlm.cmd(':greset',timeout=30); dlm.cmd(':udreset',timeout=30)
        elif arm=='proposed':
            dlm.cmd(':dmcontextreset',timeout=30)
        for p in seq['probes']:
            if arm=='proposed_no_context':
                dlm.cmd(':dmreset',timeout=30); dlm.cmd(f':dmload {STORE}',timeout=60)
            if arm=='baseline': resp,meta=talk_baseline(dlm,p['input'])
            else: resp,meta=talk_proposed(dlm,p['input'])
            checks=eval_probe(arm,p,resp,meta)
            rows.append({'id':p['id'],'split':seq['split'],'category':p['category'],'sequence':seq['name'],
                         'input':p['input'],'response':resp,'expected':p['expected'],'meta':meta,'checks':checks})
    dlm.close()
    def cnt(pred): return sum(1 for r in rows if pred(r))
    metrics={'loaded':loaded,'probes':len(rows),'correct':cnt(lambda r:r['checks']['correct']),
             'answer_ok':cnt(lambda r:r['checks']['answer_ok']),
             'regression_total':cnt(lambda r:r['split']=='regression'),
             'regression_correct':cnt(lambda r:r['split']=='regression' and r['checks']['correct']),
             'heldout_total':cnt(lambda r:r['split']=='heldout'),
             'heldout_correct':cnt(lambda r:r['split']=='heldout' and r['checks']['correct']),
             'context_total':cnt(lambda r:('book_context' in r['sequence'] or 'user_memory' in r['sequence'])),
             'context_correct':cnt(lambda r:('book_context' in r['sequence'] or 'user_memory' in r['sequence']) and r['checks']['correct']),
             'clarify_abstain_total':cnt(lambda r:r['expected']['status'] in ('clarify','abstain')),
             'clarify_abstain_correct':cnt(lambda r:r['expected']['status'] in ('clarify','abstain') and r['checks']['correct']),
             'rows':rows}
    if arm!='baseline':
        metrics.update({'parse_ok':cnt(lambda r:r['checks'].get('parse_ok')),
                        'plan_value_ok':cnt(lambda r:r['checks'].get('plan_value_ok')),
                        'plan_evidence_ok':cnt(lambda r:r['checks'].get('plan_evidence_ok')),
                        'faithful_ok':cnt(lambda r:r['checks'].get('faithful_ok'))})
    return metrics

LOGIC=[
 {'id':'cats_entail','dialogue':'Every cat is an animal. Milo is a cat. Is Milo an animal?','expected':'entailed'},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?','expected':'not_entailed'},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?','expected':'ambiguous'},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?','expected':'entailed'},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?','expected':'entailed'},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?','expected':'not_entailed'},
]
def score_logic_answer(text,expected):
    t=(text or '').lower()
    if expected=='entailed': return ('yes' in t) and ('not sure' not in t) and ('clarify' not in t)
    if expected=='not_entailed': return ('no' in t or 'not follow' in t or 'does not follow' in t) and ('yes' not in t)
    if expected=='ambiguous': return ('clarify' in t or 'not sure' in t or "i'm not sure" in t)
    return False

def run_logic_regression():
    dlm=DLM(); rows=[]; ok=0
    for item in LOGIC:
        resp,meta=talk_proposed(dlm,item['dialogue'])
        good=score_logic_answer(resp,item['expected'])
        if good: ok+=1
        rows.append({'id':item['id'],'expected':item['expected'],'response':resp,'route':meta.get('route'),'correct':good})
    dlm.close()
    return {'logic_correct':ok,'logic_total':len(LOGIC),'rows':rows}

def run_live_router_trace():
    dlm=DLM(); dlm.cmd(':dmreset',timeout=30); dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    cases=[
      ('logic','Every cat is an animal. Milo is a cat. Is Milo an animal?','logic','ok'),
      ('semantic','what recently made you smile?','dm','ok'),
      ('unsupported','what is the weather on Jupiter?','dm','abstain')
    ]
    rows=[]; ok=0
    for name,prompt,route,status in cases:
        resp,meta=talk_proposed(dlm,prompt)
        good=(meta.get('route')==route and meta.get('STATUS')==status)
        if good: ok+=1
        rows.append({'case':name,'input':prompt,'route':meta.get('route'),'status':meta.get('STATUS'),
                     'response':resp,'expected_route':route,'expected_status':status,'correct':good})
    dlm.close()
    return {'router_correct':ok,'router_total':len(cases),'rows':rows}

FIXED_TURNS=[
 "hey, what's the last thing that genuinely made you laugh?",
 "what recently made you smile?",
 "what did you have for breakfast today?",
 "what did you drink for breakfast?",
 "what was the book you read recently called?",
 "did it mention anglerfish?",
 "did it mention a submarine?",
 "what did you have for dinner today?",
 "do you like both tea and coffee?",
 "do you dislike coffee?",
 "are you a doctor?",
 "my friend singing in the kitchen made me smile.",
 "what did i say made me smile?",
 "is he a doctor?",
 "what is the weather on Jupiter?",
]

def run_fixed_arm(arm):
    dlm=DLM()
    if arm=='flat_corpus':
        dlm.cmd(f':dlpload {CORPUS} 100',timeout=120)
        dlm.cmd(':greset',timeout=30); dlm.cmd(':udreset',timeout=30)
    elif arm=='dm_router':
        dlm.cmd(':dmreset',timeout=30); dlm.cmd(f':dmload {STORE}',timeout=60)
        dlm.cmd(':dmcontextreset',timeout=30)
    rows=[]
    for prompt in FIXED_TURNS:
        if arm=='gtalk_off':
            resp=parse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60)); meta={'route':'gtalk'}
        elif arm=='flat_corpus':
            resp,meta=talk_baseline(dlm,prompt)
        else:
            resp,meta=talk_proposed(dlm,prompt)
        rows.append({'input':prompt,'response':resp,'route':meta.get('route'),
                     'status':meta.get('STATUS'),'focus':meta.get('FOCUS')})
    dlm.close()
    return rows

JUDGE_PROMPT=("You are evaluating one assistant reply in a scripted multi-turn conversation.\n"
 "Score the FINAL assistant reply only. Use 0-10 for relevance (does it address the user's turn), "
 "semantic_fidelity (does it preserve answer type, focus, negation/quantifier, and avoid unrelated content), "
 "and coherence (does it fit the conversation/context). Use 1-10 for human_likeness.\n"
 "Return JSON ONLY: {\"relevance\":0-10,\"semantic_fidelity\":0-10,\"coherence\":0-10,"
 "\"human_likeness\":1-10,\"reason\":\"...\"}\n\n")

def _parse_judge(raw):
    if not raw: return None
    clean=re.sub(r'^```[a-zA-Z]*\s*','',raw.strip())
    clean=re.sub(r'\s*```$','',clean)
    try:
        obj=json.loads(clean)
    except Exception:
        obj=tj.parse_json_obj(raw)
    if isinstance(obj,dict) and all(k in obj for k in ('relevance','semantic_fidelity','coherence','human_likeness')):
        out={}
        for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
            try: out[k]=float(obj[k])
            except Exception: out[k]=None
        if all(v is not None for v in out.values()):
            out['reason']=str(obj.get('reason',''))[:300]
            return out
    # tolerant field extraction from prose/fenced output
    out={}
    for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
        m=re.search(r'"?\b'+k+r'\b"?\s*[:=]\s*"?([0-9]+(?:\.[0-9]+)?)',raw)
        out[k]=float(m.group(1)) if m else None
    if all(v is not None for v in out.values()):
        out['reason']='regex_parsed'
        return out
    return None

def judge_reply(history,prompt,response):
    convo='\n'.join([f"User: {u}\nAssistant: {a}" for u,a in history]) if history else "(no earlier turns)"
    msg=JUDGE_PROMPT+f"Conversation so far:\n{convo}\n\nFinal user turn: {prompt}\nFinal assistant reply: {response}\n\nReturn JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
    for attempt in range(3):
        try:
            raw=tj.llm([{'role':'user','content':msg}],300)
            out=_parse_judge(raw)
            if out: return out
        except Exception:
            pass
        if attempt<2:
            msg += ("\nReturn only one compact JSON object with numeric keys relevance, semantic_fidelity, "
                    "coherence, human_likeness.")
    return {'relevance':None,'semantic_fidelity':None,'coherence':None,'human_likeness':None,'reason':'judge_parse_error'}

def run_fixed_qa():
    arms=['gtalk_off','flat_corpus','dm_router']
    raws={}; results={}
    for arm in arms:
        raws[arm]=run_fixed_arm(arm)
    for arm in arms:
        history=[]; scored=[]
        for i,r in enumerate(raws[arm]):
            sc=judge_reply(history,r['input'],r['response'])
            row=dict(r); row['turn']=i+1; row.update({'judge':sc})
            scored.append(row)
            history.append((r['input'],r['response']))
        results[arm]=scored
        print('FIXED_QA',arm,'done',len(scored),flush=True)
    def means(rows):
        out={}
        for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
            vals=[r['judge'][k] for r in rows if isinstance(r['judge'].get(k),(int,float))]
            out[k]=round(sum(vals)/len(vals),3) if vals else None
        out['judged']=sum(1 for r in rows if all(isinstance(r['judge'].get(k),(int,float)) for k in ('relevance','semantic_fidelity','coherence','human_likeness')))
        out['turns']=len(rows)
        return out
    summary={arm:means(results[arm]) for arm in arms}
    summary['paired_delta_dm_minus_flat']={}
    for k in ('relevance','semantic_fidelity','coherence','human_likeness'):
        a=summary['dm_router'].get(k); b=summary['flat_corpus'].get(k)
        summary['paired_delta_dm_minus_flat'][k]=round(a-b,3) if a is not None and b is not None else None
    return results,summary

def check_and_report():
    rows=ledger_lines()
    arms={r['label']:r for r in rows if r.get('kind')=='typed_generalize_arm'}
    logic=[r for r in rows if r.get('kind')=='typed_generalize_logic']
    router=[r for r in rows if r.get('kind')=='typed_generalize_router']
    fixed={r['label']:r for r in rows if r.get('kind')=='typed_generalize_fixed_qa'}
    summary=[r for r in rows if r.get('kind')=='typed_generalize_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=176
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0867']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=all(k in arms for k in ['baseline_flat_corpus','proposed_dm_ir','proposed_no_context']) and len(logic)>=1 and len(router)>=1 and len(summary)>=1
    b=arms.get('baseline_flat_corpus',{}).get('metrics',{})
    p=arms.get('proposed_dm_ir',{}).get('metrics',{})
    n=arms.get('proposed_no_context',{}).get('metrics',{})
    l=logic[-1]['metrics'] if logic else {}
    rt=router[-1]['metrics'] if router else {}
    checks['baseline_corpus_loaded']=b.get('loaded',0)>=20
    checks['proposed_store_loaded_15']=p.get('loaded')==15
    checks['proposed_parse_33']=p.get('parse_ok')==33
    checks['proposed_plan_value_33']=p.get('plan_value_ok')==33
    checks['proposed_plan_evidence_33']=p.get('plan_evidence_ok')==33
    checks['proposed_faithful_33']=p.get('faithful_ok')==33
    checks['proposed_correct_33']=p.get('correct')==33
    checks['proposed_regression_18']=p.get('regression_correct')==18
    checks['proposed_heldout_15']=p.get('heldout_correct')==15
    checks['proposed_context_10']=p.get('context_correct')==10
    checks['proposed_clarify_abstain_5']=p.get('clarify_abstain_correct')==5
    checks['context_ablation_hurts']=n.get('context_correct',0) < p.get('context_correct',0)
    checks['logic_regression_6']=l.get('logic_correct')==6
    checks['router_trace_3']=rt.get('router_correct')==3
    checks['fixed_qa_arms_present']=all(k in fixed for k in ['fixed_qa_gtalk_off','fixed_qa_flat_corpus','fixed_qa_dm_router'])
    checks['fixed_qa_complete']=all(len(fixed.get(k,{}).get('metrics',{}).get('turns',[]))==15 for k in ['fixed_qa_gtalk_off','fixed_qa_flat_corpus','fixed_qa_dm_router'])
    checks['fixed_qa_judged']=all(all(isinstance(t['judge'].get(x),(int,float)) for x in ('relevance','semantic_fidelity','coherence','human_likeness')) for k in ['fixed_qa_gtalk_off','fixed_qa_flat_corpus','fixed_qa_dm_router'] for t in fixed.get(k,{}).get('metrics',{}).get('turns',[]))
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'typed_generalize_0868_report.txt'
    lines=['TYPED DM-IR GENERALIZATION / LIVE ROUTER / FIXED-QUESTION PAIRED JUDGE (v0.0868)','']
    for label,m in [('baseline_flat_corpus',b),('proposed_dm_ir',p),('proposed_no_context',n)]:
        lines.append(label+': '+json.dumps({k:v for k,v in m.items() if k!='rows'},ensure_ascii=False))
    lines.append('logic_regression: '+json.dumps({k:v for k,v in l.items() if k!='rows'},ensure_ascii=False))
    lines.append('live_router: '+json.dumps(rt,ensure_ascii=False))
    lines.append('fixed_qa_summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | split | baseline | proposed | no_context | proposed_status/focus/value | proposed_response')
    brows={x['id']:x for x in b.get('rows',[])}; nrows={x['id']:x for x in n.get('rows',[])}
    for r in p.get('rows',[]):
        bo=brows.get(r['id'],{}).get('checks',{}).get('correct')
        no=nrows.get(r['id'],{}).get('checks',{}).get('correct')
        m=r.get('meta',{})
        lines.append(f"{r['id']} | {r['split']} | {bo} | {r['checks'].get('correct')} | {no} | {m.get('STATUS')}/{m.get('FOCUS')}/{m.get('VALUE')} | {r.get('response')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'typed_generalize_0868.json'
    fixed_clean={}
    for k in ['fixed_qa_gtalk_off','fixed_qa_flat_corpus','fixed_qa_dm_router']:
        fixed_clean[k]=fixed.get(k,{}).get('metrics',{})
    js.write_text(json.dumps({'version':'dlm_v0.0868','gate':'G-DLM-TYPED-GENERALIZE-0868',
        'gpu_used':False,'s1_used':False,'model_loaded':False,
        'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'baseline_flat_corpus':b,'proposed_dm_ir':p,'proposed_no_context':n,
        'logic_regression':l,'live_router':rt,'fixed_qa':fixed_clean,
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        baseline=run_probe_arm('baseline')
        proposed=run_probe_arm('proposed')
        noctx=run_probe_arm('proposed_no_context')
        logic=run_logic_regression()
        router=run_live_router_trace()
        def add_arm(label,metrics):
            rec={'kind':'typed_generalize_arm','label':label,'version':'dlm_v0.0868','timestamp':now(),
                 'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('ARM',label,{k:v for k,v in metrics.items() if k!='rows'},flush=True)
        add_arm('baseline_flat_corpus',baseline)
        add_arm('proposed_dm_ir',proposed)
        add_arm('proposed_no_context',noctx)
        ledger_append({'kind':'typed_generalize_logic','label':'logic_regression','version':'dlm_v0.0868','timestamp':now(),
                       'metrics':logic,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'typed_generalize_router','label':'live_router','version':'dlm_v0.0868','timestamp':now(),
                       'metrics':router,'s1_used':False,'model_loaded':False})
        print('LOGIC',logic['logic_correct'],'/',logic['logic_total'],'ROUTER',router['router_correct'],'/',router['router_total'],flush=True)
        fixed_results,fixed_summary=run_fixed_qa()
        for arm in ['gtalk_off','flat_corpus','dm_router']:
            ledger_append({'kind':'typed_generalize_fixed_qa','label':'fixed_qa_'+arm,'version':'dlm_v0.0868','timestamp':now(),
                           'metrics':{'turns':fixed_results[arm]},'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'typed_generalize_summary','label':'summary','version':'dlm_v0.0868','timestamp':now(),
            'metrics':{'baseline_total':baseline['correct'],'baseline_heldout':baseline['heldout_correct'],
                       'proposed_total':proposed['correct'],'proposed_heldout':proposed['heldout_correct'],
                       'no_context_total':noctx['correct'],'logic_correct':logic['logic_correct'],
                       'fixed_qa':fixed_summary,'s1_used':False,'model_loaded':False}})
        print('FIXED_SUMMARY',json.dumps(fixed_summary,ensure_ascii=False),flush=True)
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0868','gate':'G-DLM-TYPED-GENERALIZE-0868',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_typed_generalize_0868.py'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'guide_list_sha256':sha(ROOT/'channel_guide.lst'),
        'store_sha256':sha(STORE),'corpus_sha256':sha(CORPUS),'probes_sha256':sha(ROOT/'data/dm_probes_0868.json')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'typed_generalize_0868_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_typed_generalize_0868.py'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst'),
        manifest['store_sha256']==sha(STORE),manifest['corpus_sha256']==sha(CORPUS),
        manifest['probes_sha256']==sha(ROOT/'data/dm_probes_0868.json')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0868','gate':'G-DLM-TYPED-GENERALIZE-0868','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'typed_generalize_0868_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('GEN0868 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('GEN0868 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-TYPED-GENERALIZE-0868','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
