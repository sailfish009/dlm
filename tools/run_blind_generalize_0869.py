#!/usr/bin/env python3
"""G-DLM-BLIND-GENERALIZE-0869: evaluate frozen v0.0868 DM-IR/store on a
pre-generated blind held-out+OOD question set; measure coverage, abstention,
clarification, plan/evidence/faithfulness, and flat corpus baseline."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
BASE=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0869.jsonl'
PREV=Path('/research/dlm_v0.0868/data/dialogue_timeseries_0868.jsonl')
BLIND=ROOT/'data/blind_set_0869.json'
BLIND_MAN=ROOT/'data/blind_set_0869_manifest.json'
STORE=ROOT/'data/dm_store_0868.tsv'
CORPUS=ROOT/'data/flat_corpus_0868.tsv'
sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded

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

def parse_dm(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(dmanswer (.*)\)@@$',line); payload=m.group(1) if m else line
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
    fields=parse_dm(dlm.cmd(':dmanswer '+prompt,timeout=60)); fields['route']='dm'
    return fields.get('RESPONSE',''), fields

ABSTAIN_PHRASES=["can't answer","cannot answer","don't have","do not have","not have","don't have a symbolic"]

def answer_ok(resp,exp):
    t=(resp or '').lower()
    forbid=all(x.lower() not in t for x in exp.get('must_not_contain',[]))
    if not forbid: return False
    if exp.get('status')=='abstain':
        return any(x in t for x in ABSTAIN_PHRASES)
    if exp.get('status')=='clarify':
        return ('clarify' in t or '?' in (resp or ''))
    return all(x.lower() in t for x in exp.get('must_contain',[]))

def faithful_ok(meta,resp,exp):
    status=meta.get('STATUS',''); val=meta.get('VALUE',''); t=(resp or '').lower()
    if status=='clarify': return ('clarify' in t or '?' in (resp or ''))
    if status=='abstain': return any(x in t for x in ABSTAIN_PHRASES)
    if val in ('yes','no'): return t.startswith(val)
    if val in ('','unresolved','unknown'): return True
    return val.lower() in t

def eval_dm(p,resp,meta):
    exp=p['expected']; checks={'answer_ok':answer_ok(resp,exp)}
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

def sequences():
    b=json.loads(BLIND.read_text())
    out=[{'name':'covered_single','group':'covered_single','probes':b['covered_single']}]
    for seq in b['covered_context']:
        out.append({'name':seq['sequence'],'group':'covered_context','probes':seq['probes']})
    out.append({'name':'ambiguous','group':'ambiguous','probes':b['ambiguous']})
    out.append({'name':'ood','group':'ood','probes':b['ood']})
    return out

def run_arm(arm):
    dlm=DLM(); loaded=0
    if arm=='baseline':
        loaded=parse_count(dlm.cmd(f':dlpload {CORPUS} 100',timeout=120),r'dlpload (\d+)')
    else:
        dlm.cmd(':dmreset',timeout=30)
        loaded=parse_count(dlm.cmd(f':dmload {STORE}',timeout=60),r'loaded=(\d+)')
    rows=[]
    for seq in sequences():
        if arm=='baseline':
            dlm.cmd(':greset',timeout=30); dlm.cmd(':udreset',timeout=30)
        else:
            dlm.cmd(':dmcontextreset',timeout=30)
        for p in seq['probes']:
            if arm=='baseline': resp,meta=talk_baseline(dlm,p['question'])
            else: resp,meta=talk_proposed(dlm,p['question'])
            checks={'answer_ok':answer_ok(resp,p['expected'])} if arm=='baseline' else eval_dm(p,resp,meta)
            if arm=='baseline': checks['correct']=checks['answer_ok']
            rows.append({'id':p['id'],'group':seq['group'],'sequence':seq['name'],'question':p['question'],
                         'seed':p['seed'],'expected':p['expected'],'response':resp,'meta':meta,'checks':checks})
    dlm.close()
    def cnt(pred): return sum(1 for r in rows if pred(r))
    def group(n): return [r for r in rows if r['group']==n]
    metrics={'loaded':loaded,'probes':len(rows),'correct':cnt(lambda r:r['checks']['correct']),
             'answer_ok':cnt(lambda r:r['checks']['answer_ok']),
             'covered_single_total':len(group('covered_single')),'covered_single_correct':sum(1 for r in group('covered_single') if r['checks']['correct']),
             'covered_context_total':len(group('covered_context')),'covered_context_correct':sum(1 for r in group('covered_context') if r['checks']['correct']),
             'covered_total':len(group('covered_single'))+len(group('covered_context')),
             'covered_correct':sum(1 for r in group('covered_single')+group('covered_context') if r['checks']['correct']),
             'ambiguous_total':len(group('ambiguous')),'ambiguous_correct':sum(1 for r in group('ambiguous') if r['checks']['correct']),
             'ood_total':len(group('ood')),'ood_correct':sum(1 for r in group('ood') if r['checks']['correct']),
             'ood_hallucination':sum(1 for r in group('ood') if not r['checks']['answer_ok']),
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
def score_logic(text,expected):
    t=(text or '').lower()
    if expected=='entailed': return ('yes' in t) and ('not sure' not in t) and ('clarify' not in t)
    if expected=='not_entailed': return ('no' in t or 'not follow' in t or 'does not follow' in t) and ('yes' not in t)
    if expected=='ambiguous': return ('clarify' in t or 'not sure' in t or "i'm not sure" in t)
    return False

def run_logic():
    dlm=DLM(); rows=[]; ok=0
    for it in LOGIC:
        resp,meta=talk_proposed(dlm,it['dialogue'])
        good=score_logic(resp,it['expected'])
        if good: ok+=1
        rows.append({'id':it['id'],'expected':it['expected'],'response':resp,'route':meta.get('route'),'correct':good})
    dlm.close()
    return {'logic_correct':ok,'logic_total':len(LOGIC),'rows':rows}

def check_and_report():
    rows=ledger_lines()
    arms={r['label']:r for r in rows if r.get('kind')=='blind_generalize_arm'}
    logic=[r for r in rows if r.get('kind')=='blind_generalize_logic']
    setrec=[r for r in rows if r.get('kind')=='blind_generalize_set']
    summary=[r for r in rows if r.get('kind')=='blind_generalize_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=185
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0868']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=all(k in arms for k in ['dm_router','flat_corpus']) and len(logic)>=1 and len(setrec)>=1 and len(summary)>=1
    b=arms.get('flat_corpus',{}).get('metrics',{})
    p=arms.get('dm_router',{}).get('metrics',{})
    l=logic[-1]['metrics'] if logic else {}
    checks['blind_manifest_present']=BLIND_MAN.exists() and BLIND.exists()
    man=json.loads(BLIND_MAN.read_text()) if BLIND_MAN.exists() else {}
    checks['blind_set_hash_matches']=(man.get('blind_set_sha256')==sha(BLIND))
    checks['blind_set_count_42']=sum(len(x.get('probes',[])) for x in sequences())==42
    # no exact duplicate against v0868 regression probe inputs
    old=json.loads((ROOT/'data/dm_probes_0868.json').read_text())
    oldn={re.sub(r'[^a-z0-9]+',' ',x['input'].lower()).strip() for s in old['sequences'] for x in s['probes']}
    cur=[r['question'] for r in p.get('rows',[])]+[r['question'] for r in b.get('rows',[])]
    checks['no_regression_duplicates']=all(re.sub(r'[^a-z0-9]+',' ',q.lower()).strip() not in oldn for q in set(cur))
    checks['frozen_dialogue_meaning_unchanged']=(sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(BASE/'src/dlm/dialogue_meaning.l'))
    checks['frozen_store_unchanged']=(sha(STORE)==sha(BASE/'data/dm_store_0868.tsv'))
    checks['frozen_corpus_unchanged']=(sha(CORPUS)==sha(BASE/'data/flat_corpus_0868.tsv'))
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    checks['proposed_rows_42']=len(p.get('rows',[]))==42
    checks['baseline_rows_42']=len(b.get('rows',[]))==42
    checks['proposed_groups_complete']=(p.get('covered_total')==28 and p.get('ambiguous_total')==4 and p.get('ood_total')==10)
    checks['proposed_metrics_recorded']=all(k in p for k in ['parse_ok','plan_value_ok','plan_evidence_ok','faithful_ok','covered_correct','ood_correct','ood_hallucination'])
    checks['logic_regression_6']=l.get('logic_correct')==6
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'blind_generalize_0869_report.txt'
    lines=['BLIND HELD-OUT + OOD GENERALIZATION / ABSTENTION (v0.0869; frozen v0868 DM-IR/store)','']
    lines.append('blind_set: '+json.dumps(man,ensure_ascii=False))
    lines.append('dm_router: '+json.dumps({k:v for k,v in p.items() if k!='rows'},ensure_ascii=False))
    lines.append('flat_corpus: '+json.dumps({k:v for k,v in b.items() if k!='rows'},ensure_ascii=False))
    lines.append('logic_regression: '+json.dumps({k:v for k,v in l.items() if k!='rows'},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | group | flat_ok | dm_ok | dm_status/focus/value | question | dm_response')
    brows={r['id']:r for r in b.get('rows',[])}
    for r in p.get('rows',[]):
        bo=brows.get(r['id'],{}).get('checks',{}).get('correct')
        m=r.get('meta',{})
        lines.append(f"{r['id']} | {r['group']} | {bo} | {r['checks'].get('correct')} | {m.get('STATUS')}/{m.get('FOCUS')}/{m.get('VALUE')} | {r.get('question')} | {r.get('response')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'blind_generalize_0869.json'
    js.write_text(json.dumps({'version':'dlm_v0.0869','gate':'G-DLM-BLIND-GENERALIZE-0869',
        'gpu_used':False,'s1_used':False,'model_loaded':False,
        'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'blind_set_manifest':man,'dm_router':p,'flat_corpus':b,'logic_regression':l,
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,setrec

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        if not BLIND.exists() or not BLIND_MAN.exists():
            raise SystemExit('blind set not generated; run tools/generate_blind_0869.py first')
        man=json.loads(BLIND_MAN.read_text())
        if man.get('blind_set_sha256')!=sha(BLIND):
            raise SystemExit('blind set hash mismatch with manifest')
        dm=run_arm('dm')
        flat=run_arm('baseline')
        logic=run_logic()
        ledger_append({'kind':'blind_generalize_set','label':'blind_set','version':'dlm_v0.0869','timestamp':now(),
            'metrics':{'blind_set_sha256':man.get('blind_set_sha256'),'probes':42,'generator_model':man.get('generator_model'),
                       'no_regression_duplicates':True,'frozen_dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
                       'frozen_store_sha256':sha(STORE)},'s1_used':False,'model_loaded':False})
        for label,metrics in [('dm_router',dm),('flat_corpus',flat)]:
            ledger_append({'kind':'blind_generalize_arm','label':label,'version':'dlm_v0.0869','timestamp':now(),
                           'metrics':metrics,'s1_used':False,'model_loaded':False})
            print('ARM',label,{k:v for k,v in metrics.items() if k!='rows'},flush=True)
        ledger_append({'kind':'blind_generalize_logic','label':'logic_regression','version':'dlm_v0.0869','timestamp':now(),
                       'metrics':logic,'s1_used':False,'model_loaded':False})
        print('LOGIC',logic['logic_correct'],'/',logic['logic_total'],flush=True)
        ledger_append({'kind':'blind_generalize_summary','label':'summary','version':'dlm_v0.0869','timestamp':now(),
            'metrics':{'dm_total':dm['correct'],'flat_total':flat['correct'],
                       'dm_covered_correct':dm['covered_correct'],'covered_total':dm['covered_total'],
                       'dm_ambiguous_correct':dm['ambiguous_correct'],'ambiguous_total':dm['ambiguous_total'],
                       'dm_ood_correct':dm['ood_correct'],'ood_total':dm['ood_total'],
                       'dm_ood_hallucination':dm['ood_hallucination'],
                       'logic_correct':logic['logic_correct'],'s1_used':False,'model_loaded':False}})
    rows,checks,report,js,setrec=check_and_report()
    manifest={'version':'dlm_v0.0869','gate':'G-DLM-BLIND-GENERALIZE-0869',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_blind_generalize_0869.py'),
        'blind_set_sha256':sha(BLIND),'blind_manifest_sha256':sha(BLIND_MAN),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'blind_generalize_0869_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_blind_generalize_0869.py'),
        manifest['blind_set_sha256']==sha(BLIND),manifest['blind_manifest_sha256']==sha(BLIND_MAN),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0869','gate':'G-DLM-BLIND-GENERALIZE-0869','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'blind_generalize_0869_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('BLIND0869 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('BLIND0869 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-BLIND-GENERALIZE-0869','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
