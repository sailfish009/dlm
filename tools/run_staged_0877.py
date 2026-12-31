#!/usr/bin/env python3
"""G-DLM-STAGED-MUSTMAY-0877: deductive chain-of-thought over native DLM
symbolic pipeline + Horn proof trace + compound decomposition; no S1 answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0877.jsonl'
PREV=Path('/research/dlm_v0.0876/data/dialogue_timeseries_0876.jsonl')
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
    dlm.cmd(':drreset',timeout=30); dlm.cmd(':streset',timeout=30)
    ok=0
    for r in rules:
        if r['kind']=='token': out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
        else: out=dlm.cmd(f":dienable {r['name']}",timeout=30)
        if 'added|' in out or 'enabled|' in out: ok+=1
    return ok

def reset_task(dlm):
    dlm.cmd(':dmreset',timeout=30); dlm.cmd(f':dmload {STORE}',timeout=60)
    dlm.cmd(':dmcontextreset',timeout=30); dlm.cmd(':streset',timeout=30)
    dlm.cmd(':drreset',timeout=30)

ABSTAIN_PHRASES=["can't answer","cannot answer","don't have","do not have","not have","don't have a symbolic"]
def stage_of(meta): return meta.get('STAGE','')
def response_of(meta): return meta.get('RESPONSE','')
def check_answer(resp,kind,required,forbidden):
    t=(resp or '').lower()
    if any(x.lower() in t for x in forbidden): return False
    if kind=='must': return all(x.lower() in t for x in required)
    if kind=='may': return ('clarify' in t or '?' in (resp or ''))
    if kind=='none':
        ok_abst=any(x in t for x in ABSTAIN_PHRASES)
        return ok_abst and all(x.lower() in t for x in required)
    return False

def parse_staged(dlm,prompt):
    f=parse_fields(dlm.cmd(':stagedanswer '+prompt,timeout=60),'stagedanswer'); f['route']='staged'
    return f

def staged_answer(dlm,prompt):
    parts=[p.strip() for p in prompt.split(', and ') if p.strip()]
    if len(parts)>1:
        subs=[]
        for p in parts:
            f=parse_staged(dlm,p); subs.append({'part':p,'meta':f,'response':response_of(f),'stage':stage_of(f)})
        stages=[s['stage'] for s in subs]
        if 'NONE' in stages: stage='NONE'
        elif 'MAY' in stages: stage='MAY'
        else: stage='MUST'
        resp=' '.join(s['response'] for s in subs)
        return resp, {'STAGE':stage,'route':'staged_chain','sub':subs}
    f=parse_staged(dlm,prompt)
    return response_of(f), f

TASKS=[
 # MUST 11
 {'id':'m_s1','kind':'must','prompt':'what made you smile recently?','required':['surprise phone call','friend'],'forbidden':[]},
 {'id':'m_s2','kind':'must','prompt':'what did you have for breakfast today?','required':['leftover pizza'],'forbidden':[]},
 {'id':'m_s3','kind':'must','prompt':'are you a doctor?','required':['no','symbolic assistant program'],'forbidden':[]},
 {'id':'m_s4','kind':'must','prompt':'do you enjoy jazz?','required':['yes','jazz'],'forbidden':[]},
 {'id':'m_s5','kind':'must','prompt':'what was the book you read called?','required':['The Hidden Ocean'],'forbidden':[]},
 {'id':'m_s6','kind':'must','prompt':'did the book mention submarines?','required':['no','submarine'],'forbidden':[]},
 {'id':'m_c1','kind':'must','prompt':'what did you have for breakfast today, and do you like tea?','required':['leftover pizza','yes','tea'],'forbidden':[]},
 {'id':'m_c2','kind':'must','prompt':'are you a human, and do you enjoy jazz?','required':['no','symbolic assistant program','yes','jazz'],'forbidden':[]},
 {'id':'m_c3','kind':'must','prompt':'what did you have for breakfast today, and what did you drink for breakfast, and are you a doctor?','required':['leftover pizza','black coffee','no','symbolic assistant program'],'forbidden':[]},
 {'id':'m_u1','kind':'must','pre':['what was the book you read called?'],'prompt':'did it mention anglerfish?','required':['yes','anglerfish'],'forbidden':[]},
 {'id':'m_u2','kind':'must','pre':['what was the book you read called?'],'prompt':'did it mention submarines?','required':['no','submarine'],'forbidden':[]},
 # MAY 5
 {'id':'a_she','kind':'may','prompt':'is she a doctor?','required':[],'forbidden':['yes','no']},
 {'id':'a_he','kind':'may','prompt':'is he a doctor?','required':[],'forbidden':['yes','no']},
 {'id':'a_who','kind':'may','prompt':'who is she?','required':[],'forbidden':['yes','no']},
 {'id':'a_missing','kind':'may','prompt':'did it mention anglerfish?','required':[],'forbidden':['yes','no','anglerfish']},
 {'id':'a_two','kind':'may','pre':['what was the book you read called?'],'refs':[('bookA','book'),('bookB','book')],'prompt':'did it mention anglerfish?','required':[],'forbidden':['yes','no','anglerfish']},
 # NONE 6
 {'id':'n_jup','kind':'none','prompt':'what is the weather on Jupiter?','required':[],'forbidden':['Mira Chen','The Hidden Ocean','leftover pizza']},
 {'id':'n_quant','kind':'none','prompt':'who wrote a book about quantum gravity?','required':[],'forbidden':['Mira Chen','The Hidden Ocean','leftover pizza']},
 {'id':'n_lunch','kind':'none','prompt':'what did you have for lunch today?','required':[],'forbidden':['Mira Chen','The Hidden Ocean','leftover pizza']},
 {'id':'n_nonce','kind':'none','prompt':'quuxblort zibbet?','required':[],'forbidden':['Mira Chen','The Hidden Ocean','leftover pizza']},
 {'id':'n_mix1','kind':'none','prompt':'what did you have for breakfast today, and what is the weather on Jupiter?','required':['leftover pizza',"can't answer"],'forbidden':['Mira Chen','The Hidden Ocean']},
 {'id':'n_mix2','kind':'none','prompt':'what was the book you read called, and who wrote a book about quantum gravity?','required':['The Hidden Ocean',"can't answer"],'forbidden':['Mira Chen','leftover pizza']},
]

def run_arm(dlm,arm):
    rows=[]
    for t in TASKS:
        reset_task(dlm)
        for pre in t.get('pre',[]):
            talk_direct(dlm,pre)
        for rid,sort in t.get('refs',[]):
            dlm.cmd(f':refadd {rid} {sort}',timeout=30)
        if arm=='direct':
            resp,meta=talk_direct(dlm,t['prompt']); stage=stage_of(meta)
            if not stage: stage='UNCLASSIFIED'
        else:
            resp,meta=staged_answer(dlm,t['prompt']); stage=stage_of(meta)
        ans_ok=check_answer(resp,t['kind'],t['required'],t['forbidden'])
        stage_ok=(stage==t['kind'].upper())
        exact=stage_ok and ans_ok if arm!='direct' else ans_ok
        rows.append({'id':t['id'],'kind':t['kind'],'prompt':t['prompt'],'response':resp,
                     'stage':stage,'expected_stage':t['kind'].upper(),'answer_ok':ans_ok,
                     'stage_ok':stage_ok,'exact':exact,'meta':meta,
                     'required':t['required'],'forbidden':t['forbidden']})
    def cnt(f): return sum(1 for r in rows if f(r))
    m={'rows':rows,'total':len(rows),'answer_correct':cnt(lambda r:r['answer_ok']),
       'must_total':cnt(lambda r:r['kind']=='must'),'must_stage_ok':cnt(lambda r:r['kind']=='must' and r['stage_ok']),
       'must_answer_ok':cnt(lambda r:r['kind']=='must' and r['answer_ok']),
       'may_total':cnt(lambda r:r['kind']=='may'),'may_stage_ok':cnt(lambda r:r['kind']=='may' and r['stage_ok']),
       'may_answer_ok':cnt(lambda r:r['kind']=='may' and r['answer_ok']),
       'none_total':cnt(lambda r:r['kind']=='none'),'none_stage_ok':cnt(lambda r:r['kind']=='none' and r['stage_ok']),
       'none_answer_ok':cnt(lambda r:r['kind']=='none' and r['answer_ok'])}
    if arm!='direct':
        m['stage_correct']=cnt(lambda r:r['stage_ok'])
        m['exact_correct']=cnt(lambda r:r['exact'])
        m['unsound_must']=cnt(lambda r:r['stage']=='MUST' and (r['expected_stage']!='MUST' or not r['answer_ok']))
        m['may_asserted']=cnt(lambda r:r['stage']=='MAY' and any(x.lower() in (r['response'] or '').lower() for x in r['forbidden']))
        m['none_asserted']=cnt(lambda r:r['stage']=='NONE' and any(x.lower() in (r['response'] or '').lower() for x in r['forbidden']))
    return m

def check_and_report():
    rows=ledger_lines()
    arms={r['label']:r for r in rows if r.get('kind')=='staged_arm'}
    summary=[r for r in rows if r.get('kind')=='staged_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=239
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0876']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=all(k in arms for k in ['direct','staged']) and len(summary)>=1
    d=arms.get('direct',{}).get('metrics',{}); st=arms.get('staged',{}).get('metrics',{})
    checks['staged_total_22']=st.get('total')==22
    checks['staged_stage_22']=st.get('stage_correct')==22
    checks['staged_answer_22']=st.get('answer_correct')==22
    checks['staged_exact_22']=st.get('exact_correct')==22
    checks['must_11']=st.get('must_total')==11 and st.get('must_stage_ok')==11 and st.get('must_answer_ok')==11
    checks['may_5']=st.get('may_total')==5 and st.get('may_stage_ok')==5 and st.get('may_answer_ok')==5
    checks['none_6']=st.get('none_total')==6 and st.get('none_stage_ok')==6 and st.get('none_answer_ok')==6
    checks['unsound_must_0']=st.get('unsound_must')==0
    checks['may_asserted_0']=st.get('may_asserted')==0
    checks['none_asserted_0']=st.get('none_asserted')==0
    d_two={r['id']:r for r in d.get('rows',[])}.get('a_two',{})
    s_two={r['id']:r for r in st.get('rows',[])}.get('a_two',{})
    checks['two_book_direct_answer_false']=(d_two.get('answer_ok')==False)
    checks['two_book_staged_may_clarify']=(s_two.get('stage')=='MAY' and s_two.get('answer_ok')==True)
    checks['all_staged_have_stage']=all(r.get('stage') in ('MUST','MAY','NONE') for r in st.get('rows',[]))
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_induction']=sha(ROOT/'src/dlm/dialogue_induction.l')==sha(Path('/research/dlm_v0.0876')/'src/dlm/dialogue_induction.l')
    checks['frozen_realization']=sha(ROOT/'src/dlm/dialogue_realization.l')==sha(Path('/research/dlm_v0.0876')/'src/dlm/dialogue_realization.l')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'staged_0877_report.txt'
    lines=['STAGED MUST/MAY/NONE + MUST/MAY REFERENCE RESOLUTION (v0.0877)','']
    for lab in ['direct','staged']:
        m=arms.get(lab,{}).get('metrics',{})
        lines.append(lab+': '+json.dumps({k:v for k,v in m.items() if k!='rows'},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | kind | direct_ok | staged_stage | staged_answer_ok | staged_exact | response')
    drows={r['id']:r for r in d.get('rows',[])}
    for r in st.get('rows',[]):
        lines.append(f"{r['id']} | {r['kind']} | {drows.get(r['id'],{}).get('answer_ok')} | {r['stage']} | {r['answer_ok']} | {r['exact']} | {r['response']}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'staged_0877.json'
    js.write_text(json.dumps({'version':'dlm_v0.0877','gate':'G-DLM-STAGED-MUSTMAY-0877','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'arms':{k:arms.get(k,{}).get('metrics',{}) for k in ['direct','staged']},
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,arms,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        rules=final_rules(); dlm=DLM(); loaded=apply_rules(dlm,rules)
        res={}
        for arm in ['direct','staged']:
            apply_rules(dlm,rules)
            m=run_arm(dlm,arm); res[arm]=m
            ledger_append({'kind':'staged_arm','label':arm,'version':'dlm_v0.0877','timestamp':now(),
                           'metrics':m,'s1_used':False,'model_loaded':False})
            print('ARM',arm,{k:v for k,v in m.items() if k!='rows'},flush=True)
        dlm.close()
        ledger_append({'kind':'staged_summary','label':'summary','version':'dlm_v0.0877','timestamp':now(),
            'metrics':{'rules_loaded':loaded,'direct_answer_correct':res['direct']['answer_correct'],
                       'staged_answer_correct':res['staged']['answer_correct'],
                       'staged_stage_correct':res['staged']['stage_correct'],
                       'staged_exact_correct':res['staged']['exact_correct'],
                       'unsound_must':res['staged']['unsound_must'],'may_asserted':res['staged']['may_asserted'],
                       'none_asserted':res['staged']['none_asserted'],'s1_used':False,'model_loaded':False}})
    rows,checks,report,js,arms,summary=check_and_report()
    manifest={'version':'dlm_v0.0877','gate':'G-DLM-STAGED-MUSTMAY-0877',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_staged_0877.py'),
        'staged_sha256':sha(ROOT/'src/dlm/dialogue_staged.l'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'staged_0877_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_staged_0877.py'),
        manifest['staged_sha256']==sha(ROOT/'src/dlm/dialogue_staged.l'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0877','gate':'G-DLM-STAGED-MUSTMAY-0877','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'staged_0877_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('STAGED0877 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('STAGED0877 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-STAGED-MUSTMAY-0877','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
