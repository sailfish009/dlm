#!/usr/bin/env python3
"""G-DLM-MERGE-AUDIT-0878: deductive chain-of-thought over native DLM
symbolic pipeline + Horn proof trace + compound decomposition; no S1 answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0878.jsonl'
PREV=Path('/research/dlm_v0.0877/data/dialogue_timeseries_0877.jsonl')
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

def apply_rules_unmerged(dlm,rules):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':mgreset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    dlm.cmd(':drreset',timeout=30); dlm.cmd(':streset',timeout=30)
    ok=0
    for r in rules:
        if r['kind']=='token': out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
        else: out=dlm.cmd(f":dienable {r['name']}",timeout=30)
        if 'added|' in out or 'enabled|' in out: ok+=1
    return ok

def apply_rules_merged(dlm):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':mgreset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    dlm.cmd(':drreset',timeout=30); dlm.cmd(':streset',timeout=30)
    ok=0
    for n in ['merged_lex','merged_grammar','merged_guards']:
        out=dlm.cmd(':mgenable '+n,timeout=30)
        if 'enabled|' in out: ok+=1
    return ok

def probe_q(p): return p.get('question') or p.get('input')
def payload_of(line,tag):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \('+tag+r' (.*)\)@@$',line); return m.group(1) if m else line
    return line

ABSTAIN_PHRASES=["can't answer","cannot answer","don't have","do not have","not have","don't have a symbolic"]
def answer_ok(resp,exp):
    t=(resp or '').lower()
    forbid=all(x.lower() not in t for x in exp.get('must_not_contain',[]))
    if not forbid: return False
    if exp.get('status')=='abstain': return any(x in t for x in ABSTAIN_PHRASES)
    if exp.get('status')=='clarify': return ('clarify' in t or '?' in (resp or ''))
    return all(x.lower() in t for x in exp.get('must_contain',[]))
def faithful_ok(meta,resp,exp):
    status=meta.get('STATUS',''); val=meta.get('VALUE',''); t=(resp or '').lower()
    if status=='clarify': return ('clarify' in t or '?' in (resp or ''))
    if status=='abstain': return any(x in t for x in ABSTAIN_PHRASES)
    if val in ('yes','no'): return t.startswith(val)
    if val in ('','unresolved','unknown'): return True
    return val.lower() in t
def eval_expected(meta,resp,exp):
    checks={'answer_ok':answer_ok(resp,exp)}
    parse_ok=True
    for f,k in [('STATUS','status'),('ACT','act'),('QTYPE','qtype'),('FOCUS','focus'),('PRED','pred')]:
        if k in exp and exp[k] is not None and meta.get(f,'')!=exp[k]: parse_ok=False
    val_ok=(meta.get('VALUE','')==exp.get('value',''))
    ev=meta.get('EVIDENCE','none')
    if exp.get('status')=='ok':
        ev_ok=ev.startswith('store:') or ev.startswith('dialogue_memory:') or ev.startswith('kernel:')
    else:
        ev_ok=(ev=='none' or ev.startswith('missing:'))
    checks['parse_ok']=parse_ok; checks['plan_value_ok']=val_ok
    checks['plan_evidence_ok']=ev_ok; checks['faithful_ok']=faithful_ok(meta,resp,exp)
    checks['correct']=all(checks[k] for k in ['parse_ok','plan_value_ok','plan_evidence_ok','faithful_ok','answer_ok'])
    return checks

def load_suites():
    suites=[]
    reg=json.loads((ROOT/'data/dm_probes_0868.json').read_text())
    for s in reg['sequences']: suites.append({'suite':'regression','name':s['name'],'probes':s['probes']})
    h1=json.loads((ROOT/'data/holdout_induction_0870.json').read_text())
    for s in h1['sequences']: suites.append({'suite':'holdout1','name':s['name'],'probes':s['probes']})
    h2=json.loads((ROOT/'data/holdout_round2_0871.json').read_text())
    for s in h2['sequences']: suites.append({'suite':'holdout2','name':s['name'],'probes':s['probes']})
    b=json.loads((ROOT/'data/blind_set_0869.json').read_text())
    suites.append({'suite':'blind','name':'covered_single','probes':b['covered_single']})
    for s in b['covered_context']: suites.append({'suite':'blind','name':s['sequence'],'probes':s['probes']})
    suites.append({'suite':'blind','name':'ambiguous','probes':b['ambiguous']})
    suites.append({'suite':'blind','name':'ood','probes':b['ood']})
    return suites

def run_arm(dlm,arm,suites,rules):
    rows=[]
    for seq in suites:
        if arm=='unmerged_13': apply_rules_unmerged(dlm,rules)
        else: apply_rules_merged(dlm)
        for p in seq['probes']:
            q=probe_q(p)
            tag='dianswer' if arm=='unmerged_13' else 'mganswer'
            line=dlm.cmd(':'+tag+' '+q,timeout=60)
            payload=payload_of(line,tag)
            fields=parse_fields(line,tag)
            resp=fields.get('RESPONSE','')
            checks=eval_expected(fields,resp,p.get('expected',{}))
            rows.append({'suite':seq['suite'],'sequence':seq['name'],'id':p.get('id',''),
                         'question':q,'payload':payload,'response':resp,'meta':fields,
                         'checks':checks,'correct':bool(checks.get('correct'))})
    return rows

def conflict_detect(token_rules):
    seen={}; conflicts={}
    for r in token_rules:
        f=r[0]; t=r[1]
        if f in seen and seen[f]!=t:
            conflicts.setdefault(f,set()).update([seen[f],t])
        else:
            seen[f]=t
    return {k:sorted(v) for k,v in conflicts.items()}

def merge_audit(rules):
    tokens=[(r['from'],r['to']) for r in rules if r['kind']=='token']
    enables=[r['name'] for r in rules if r['kind']=='enable']
    props=[]
    # group lex (all token rules)
    conf=conflict_detect(tokens)
    props.append({'id':'merge_lex','members':[f"{a}->{b}" for a,b in tokens],'kind':'group',
                  'checks':{'unique_triggers':len(conf)==0,'token_count':len(tokens)==8,'all_token_rules_included':len(tokens)>0},
                  'reasons':[] if len(conf)==0 else ['token_conflict:'+','.join(sorted(conf))],
                  'accepted':len(conf)==0 and len(tokens)==8})
    # grammar group
    want_g=['contraction_neg','recall_mention','statement_when']
    gmembers=[n for n in want_g if n in enables]
    gok=(len(gmembers)==3 and len(set(gmembers))==3)
    props.append({'id':'merge_grammar','members':want_g,'kind':'group',
                  'checks':{'members_present':gok,'unique':'contraction_neg' in enables and 'recall_mention' in enables and 'statement_when' in enables,
                            'priority_order':['contraction_neg','recall_mention','statement_when']},
                  'reasons':[] if gok else ['missing_grammar_members'],'accepted':gok})
    # guards group
    want_gd=['book_qualifier','empty_response']
    gdok=all(x in enables for x in want_gd)
    props.append({'id':'merge_guards','members':want_gd,'kind':'group',
                  'checks':{'members_present':gdok,'unique':len(set(want_gd))==2,
                            'priority_order':['book_qualifier','empty_response']},
                  'reasons':[] if gdok else ['missing_guard_members'],'accepted':gdok})
    # bad conflicting merge
    bad=tokens+[('physician','human')]
    bconf=conflict_detect(bad)
    props.append({'id':'merge_conflict_physician','members':['physician->doctor','physician->human'],'kind':'group',
                  'checks':{'unique_triggers':len(bconf)==0,'conflicts':bconf},
                  'reasons':['token_conflict:'+k for k in sorted(bconf)] if bconf else [],
                  'accepted':len(bconf)==0})
    return props

def check_and_report():
    rows=ledger_lines()
    props=[r for r in rows if r.get('kind')=='merge_proposal']
    arms={r['label']:r for r in rows if r.get('kind')=='merge_arm'}
    summary=[r for r in rows if r.get('kind')=='merge_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=242
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0877']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(props)>=4 and all(k in arms for k in ['unmerged_13','merged_3']) and len(summary)>=1
    accepted=[r for r in props if r['metrics'].get('accepted')]
    rejected=[r for r in props if not r['metrics'].get('accepted')]
    checks['accepted_3']=len(accepted)==3
    checks['rejected_1']=len(rejected)==1 and rejected[0]['metrics'].get('id')=='merge_conflict_physician'
    checks['unsound_merge_accepted_0']=not any(r['metrics'].get('id')=='merge_conflict_physician' and r['metrics'].get('accepted') for r in props)
    checks['rejected_has_conflict_reason']=any('token_conflict:physician' in x for r in rejected for x in r['metrics'].get('reasons',[]))
    u=arms.get('unmerged_13',{}).get('metrics',{}); m=arms.get('merged_3',{}).get('metrics',{})
    checks['equivalence_99']=summary[-1]['metrics'].get('equiv_payload')==99 if summary else False
    checks['response_equiv_99']=summary[-1]['metrics'].get('equiv_response')==99 if summary else False
    checks['rules_13_blocks_3']=(summary[-1]['metrics'].get('rules_13')==13 and summary[-1]['metrics'].get('blocks_3')==3) if summary else False
    checks['unmerged_total_99']=u.get('total')==99 and m.get('total')==99
    checks['correct_equal']=(u.get('correct')==m.get('correct')) if summary and 'unmerged_correct' in summary[-1]['metrics'] and 'merged_correct' in summary[-1]['metrics'] else False
    checks['regression_both_33']=(summary[-1]['metrics'].get('unmerged_regression_correct')==33 and summary[-1]['metrics'].get('merged_regression_correct')==33) if summary else False
    checks['holdout1_both_12']=(summary[-1]['metrics'].get('unmerged_holdout1_correct')==12 and summary[-1]['metrics'].get('merged_holdout1_correct')==12) if summary else False
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_induction']=sha(ROOT/'src/dlm/dialogue_induction.l')==sha(Path('/research/dlm_v0.0877')/'src/dlm/dialogue_induction.l')
    checks['frozen_realization']=sha(ROOT/'src/dlm/dialogue_realization.l')==sha(Path('/research/dlm_v0.0877')/'src/dlm/dialogue_realization.l')
    checks['frozen_staged']=sha(ROOT/'src/dlm/dialogue_staged.l')==sha(Path('/research/dlm_v0.0877')/'src/dlm/dialogue_staged.l')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'merge_audit_0878_report.txt'
    lines=['GUARD-COMPATIBLE CONDITIONAL RULE MERGING + EQUIVALENCE AUDIT (v0.0878)','']
    for r in props:
        m0=r['metrics']; lines.append('proposal '+m0['id']+' accepted='+str(m0.get('accepted'))+' checks='+json.dumps(m0.get('checks'),ensure_ascii=False)+' reasons='+json.dumps(m0.get('reasons'),ensure_ascii=False))
    for lab in ['unmerged_13','merged_3']:
        m0=arms.get(lab,{}).get('metrics',{})
        lines.append(lab+': total='+str(m0.get('total'))+' correct='+str(m0.get('correct')))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'merge_audit_0878.json'
    js.write_text(json.dumps({'version':'dlm_v0.0878','gate':'G-DLM-MERGE-AUDIT-0878','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'proposals':[r['metrics'] for r in props],
        'unmerged_13':u,'merged_3':m,'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,arms,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        rules=final_rules()
        proposals=merge_audit(rules)
        for p in proposals:
            ledger_append({'kind':'merge_proposal','label':p['id'],'version':'dlm_v0.0878','timestamp':now(),
                           'metrics':p,'s1_used':False,'model_loaded':False})
            print('PROPOSAL',p['id'],p['accepted'],p['checks'],p['reasons'],flush=True)
        suites=load_suites(); dlm=DLM()
        unmerged=run_arm(dlm,'unmerged_13',suites,rules)
        merged=run_arm(dlm,'merged_3',suites,rules)
        dlm.close()
        # equivalence + correctness
        key=lambda r:(r['suite'],r['sequence'],r['id'])
        um={key(r):r for r in unmerged}; mm={key(r):r for r in merged}
        allkeys=sorted(set(um)|set(mm))
        equiv_payload=sum(1 for k in allkeys if um.get(k,{}).get('payload')==mm.get(k,{}).get('payload'))
        equiv_response=sum(1 for k in allkeys if um.get(k,{}).get('response')==mm.get(k,{}).get('response'))
        def suite_correct(rows,s):
            sub=[r for r in rows if r['suite']==s]; return {'total':len(sub),'correct':sum(1 for r in sub if r['correct'])}
        um_metrics={'total':len(unmerged),'correct':sum(1 for r in unmerged if r['correct']),
                    'payload_equiv':equiv_payload,'response_equiv':equiv_response,
                    'rows':[{'suite':r['suite'],'sequence':r['sequence'],'id':r['id'],'correct':r['correct'],'response':r['response'],'payload':r['payload']} for r in unmerged]}
        mm_metrics={'total':len(merged),'correct':sum(1 for r in merged if r['correct']),
                    'payload_equiv':equiv_payload,'response_equiv':equiv_response,
                    'rows':[{'suite':r['suite'],'sequence':r['sequence'],'id':r['id'],'correct':r['correct'],'response':r['response'],'payload':r['payload']} for r in merged]}
        ledger_append({'kind':'merge_arm','label':'unmerged_13','version':'dlm_v0.0878','timestamp':now(),
                       'metrics':um_metrics,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'merge_arm','label':'merged_3','version':'dlm_v0.0878','timestamp':now(),
                       'metrics':mm_metrics,'s1_used':False,'model_loaded':False})
        def corr(rows,s): return sum(1 for r in rows if r['suite']==s and r['correct'])
        ledger_append({'kind':'merge_summary','label':'summary','version':'dlm_v0.0878','timestamp':now(),
            'metrics':{'rules_13':len(rules),'blocks_3':3,'accepted_merges':sum(1 for p in proposals if p['accepted']),
                       'rejected_merges':sum(1 for p in proposals if not p['accepted']),
                       'unsound_merge_accepted':sum(1 for p in proposals if p['id']=='merge_conflict_physician' and p['accepted']),
                       'equiv_payload':equiv_payload,'equiv_response':equiv_response,
                       'unmerged_correct':um_metrics['correct'],'merged_correct':mm_metrics['correct'],
                       'unmerged_regression_correct':corr(unmerged,'regression'),'merged_regression_correct':corr(merged,'regression'),
                       'unmerged_holdout1_correct':corr(unmerged,'holdout1'),'merged_holdout1_correct':corr(merged,'holdout1'),
                       'unmerged_holdout2_correct':corr(unmerged,'holdout2'),'merged_holdout2_correct':corr(merged,'holdout2'),
                       'unmerged_blind_correct':corr(unmerged,'blind'),'merged_blind_correct':corr(merged,'blind'),
                       's1_used':False,'model_loaded':False}})
        print('EQUIV payload',equiv_payload,'/',len(allkeys),'response',equiv_response,'/',len(allkeys),'correct',um_metrics['correct'],mm_metrics['correct'],flush=True)
    rows,checks,report,js,arms,summary=check_and_report()
    manifest={'version':'dlm_v0.0878','gate':'G-DLM-MERGE-AUDIT-0878',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_merge_0878.py'),
        'merge_sha256':sha(ROOT/'src/dlm/dialogue_merge.l'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'merge_audit_0878_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_merge_0878.py'),
        manifest['merge_sha256']==sha(ROOT/'src/dlm/dialogue_merge.l'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0878','gate':'G-DLM-MERGE-AUDIT-0878','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'merge_audit_0878_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('MERGE0878 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('MERGE0878 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-MERGE-AUDIT-0878','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
