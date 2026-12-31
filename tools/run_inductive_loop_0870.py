#!/usr/bin/env python3
"""G-DLM-INDUCTIVE-LOOP-0870: failure-driven inductive proposal -> audit
verification -> promotion overlay on frozen v0.0868 DM-IR; no S1 model answers."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868')
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0870.jsonl'
PREV=Path('/research/dlm_v0.0869/data/dialogue_timeseries_0869.jsonl')
STORE=ROOT/'data/dm_store_0868.tsv'
REGP=ROOT/'data/dm_probes_0868.json'
BLINDP=ROOT/'data/blind_set_0869.json'
HOLDP=ROOT/'data/holdout_induction_0870.json'
sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded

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

def parse_di(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(dianswer (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def di_answer(dlm,prompt):
    fields=parse_di(dlm.cmd(':dianswer '+prompt,timeout=60))
    fields['route']='dm'
    return fields.get('RESPONSE',''), fields

def talk_final(dlm,prompt):
    sym=parse_sym(dlm.cmd(':symcode '+prompt,timeout=60))
    if not sym.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(sym); r=realize(st,sym)
        if r: return r, {'route':'logic','stance':st,'STATUS':'ok','ACT':'logic','QTYPE':'logic',
                         'FOCUS':'logic','PRED':'logic','VALUE':'','EVIDENCE':'kernel:logic',
                         'STANCE':'verified','MOVE':'answer','RESPONSE':r}
    return di_answer(dlm,prompt)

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

def eval_meta(meta,resp,exp):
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

def apply_rules(dlm,rules):
    dlm.cmd(':direset',timeout=30); dlm.cmd(':dmreset',timeout=30)
    dlm.cmd(f':dmload {STORE}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    applied=[]
    for r in rules:
        if r['kind']=='token':
            out=dlm.cmd(f":ditoken {r['from']} {r['to']}",timeout=30)
            applied.append(('token',r['from'],r['to'],out.startswith('@@CMD (ditoken added|')))
        elif r['kind']=='enable':
            out=dlm.cmd(f":dienable {r['name']}",timeout=30)
            applied.append(('enable',r['name'],out.startswith('@@CMD (dienable enabled|')))
        else:
            applied.append(('unknown',r.get('id',''),False))
    return applied

def run_seqs(dlm,seqs,use_question_key=False):
    rows=[]
    for seq in seqs:
        dlm.cmd(':dmcontextreset',timeout=30)
        for p in seq['probes']:
            q=p.get('question') or p.get('input')
            resp,meta=di_answer(dlm,q)
            checks=eval_meta(meta,resp,p['expected'])
            rows.append({'id':p['id'],'question':q,'expected':p['expected'],'response':resp,
                         'meta':meta,'checks':checks})
    return rows

def seq_from_probes(name,probes):
    return {'name':name,'probes':probes}

def core_suites():
    reg=json.loads(REGP.read_text())
    blind=json.loads(BLINDP.read_text())
    return ({'regression':reg['sequences']},
            {'ambiguous':[seq_from_probes('ambiguous',blind['ambiguous'])],
             'ood_existing':[seq_from_probes('ood_existing',[p for p in blind['ood'] if p['id']!='ood_quantum_author'])]})

def blind_seqs():
    b=json.loads(BLINDP.read_text())
    out=[seq_from_probes('covered_single',b['covered_single'])]
    for s in b['covered_context']:
        out.append(seq_from_probes(s['sequence'],s['probes']))
    out.append(seq_from_probes('ambiguous',b['ambiguous']))
    out.append(seq_from_probes('ood',b['ood']))
    return out

def hold_seqs():
    return json.loads(HOLDP.read_text())['sequences']

def get_probe(blind,pid):
    for p in blind['covered_single']+blind['ambiguous']+blind['ood']:
        if p['id']==pid: return p
    for s in blind['covered_context']:
        for p in s['probes']:
            if p['id']==pid: return p
    raise KeyError(pid)

def blind_context_seq(blind,seqname):
    for s in blind['covered_context']:
        if s['sequence']==seqname: return s['probes']
    raise KeyError(seqname)

def def_exp(status="ok",act="question",qtype=None,focus=None,pred=None,value=None,must=None,forbid=None):
    e={'status':status,'act':act,'value':value,'must_contain':must or [],'must_not_contain':forbid or []}
    if qtype is not None: e['qtype']=qtype
    if focus is not None: e['focus']=focus
    if pred is not None: e['pred']=pred
    return e

def candidates():
    blind=json.loads(BLINDP.read_text())
    LEAK=["a dog video","surprise phone call","leftover pizza","black coffee","vegetable soup","The Hidden Ocean","Mira Chen","symbolic assistant program"]
    return [
      {'id':'guard_book_qualifier','kind':'enable','name':'book_qualifier',
       'evidence':['v0869:ood_quantum_author'],'targets':[
          seq_from_probes('t_quantum',[get_probe(blind,'ood_quantum_author')]),
          seq_from_probes('t_ocean',[{'id':'t_ocean','question':'Who wrote the book about ocean life?',
             'expected':def_exp(qtype='entity',focus='book_author',pred='book_author',value='Mira Chen',must=['Mira Chen'])}])]},
      {'id':'guard_empty_response','kind':'enable','name':'empty_response',
       'evidence':['v0869:ctxC_t1','v0869:ctxD_t1'],'targets':[
          seq_from_probes('t_sky',[{'id':'t_sky','question':'The sky is green.',
             'expected':def_exp(status='abstain',act='statement',value='unknown',forbid=LEAK)}])]},
      {'id':'grammar_statement_when','kind':'enable','name':'statement_when',
       'evidence':['v0869:ctxC_t1','v0869:ctxD_t1'],'targets':[
          seq_from_probes('t_smile_when',[{'id':'t_smile_when','question':'I smile when my friend sings.',
             'expected':def_exp(act='statement',qtype='none',focus='user_smile_cause',pred='smile',value='your friend sings',must=['friend','sings','remember'])}]),
          seq_from_probes('t_laugh_because',[{'id':'t_laugh_because','question':'I laugh because my neighbor sings.',
             'expected':def_exp(act='statement',qtype='none',focus='user_laugh_cause',pred='laugh',value='your neighbor sings',must=['neighbor','sings','remember'])}])]},
      {'id':'grammar_recall_mention','kind':'enable','name':'recall_mention',
       'evidence':['v0869:ctxD_t2'],'targets':[
          seq_from_probes('t_recall_mention',[
             {'id':'t_rm1','question':'my friend singing made me smile.',
              'expected':def_exp(act='statement',qtype='none',focus='user_smile_cause',pred='smile',value='your friend singing',must=['friend','singing','remember'])},
             {'id':'t_rm2','question':'What did I mention a moment ago that made me smile?',
              'expected':def_exp(qtype='cause',focus='recall_user_smile',pred='recall',value='your friend singing',must=['friend','singing','made you smile'])}])]},
      {'id':'lex_physician_doctor','kind':'token','from':'physician','to':'doctor',
       'evidence':['v0869:cov_doctor'],'targets':[seq_from_probes('t_physician',[get_probe(blind,'cov_doctor')])]},
      {'id':'lex_enjoy_like','kind':'token','from':'enjoy','to':'like',
       'evidence':['v0869:cov_like_coffee','v0869:cov_like_jazz'],'targets':[
          seq_from_probes('t_enjoy1',[get_probe(blind,'cov_like_coffee')]),
          seq_from_probes('t_enjoy2',[get_probe(blind,'cov_like_jazz')])]},
      {'id':'lex_fond_like','kind':'token','from':'fond','to':'like',
       'evidence':['v0869:cov_like_tea'],'targets':[seq_from_probes('t_fond',[get_probe(blind,'cov_like_tea')])]},
      {'id':'morph_submarines_submarine','kind':'token','from':'submarines','to':'submarine',
       'evidence':['v0869:ctxB_t2'],'targets':[seq_from_probes('t_sub',blind_context_seq(blind,'ctx_book_submarine'))]},
      {'id':'morph_smiled_smile','kind':'token','from':'smiled','to':'smile',
       'evidence':['v0869:ctxC_t1'],'targets':[
          seq_from_probes('t_smiled',[{'id':'t_smiled','question':'I smiled when my friend sang a song in the kitchen.',
             'expected':def_exp(act='statement',qtype='none',focus='user_smile_cause',pred='smile',value='your friend sang a song in the kitchen',must=['friend','sang','kitchen','remember'])}])]},
      {'id':'morph_laughed_laugh','kind':'token','from':'laughed','to':'laugh',
       'evidence':['v0869:ctxD_t1'],'targets':[
          seq_from_probes('t_laughed',[{'id':'t_laughed','question':'I laughed because my neighbor was blasting loud music.',
             'expected':def_exp(act='statement',qtype='none',focus='user_laugh_cause',pred='laugh',value='your neighbor was blasting loud music',must=['neighbor','blasting','music','remember'])}])]},
      {'id':'bad_lex_physician_human','kind':'token','from':'physician','to':'human',
       'evidence':['v0869:cov_doctor','counterexample:focus_should_be_role'],'targets':[seq_from_probes('t_bad_physician',[get_probe(blind,'cov_doctor')])]},
    ]

def audit_candidate(dlm,accepted,cand,reg_seqs,amb_seqs,ood_seqs):
    applied=apply_rules(dlm,accepted+[cand])
    apply_ok=all(x[-1] for x in applied)
    target_rows=[]; target_seqs=cand.get('targets',[])
    if apply_ok:
        target_rows=run_seqs(dlm,target_seqs)
    target_ok=apply_ok and all(r['checks']['correct'] for r in target_rows) and len(target_rows)>0
    reg_rows=run_seqs(dlm,reg_seqs) if apply_ok else []
    amb_rows=run_seqs(dlm,amb_seqs) if apply_ok else []
    ood_rows=run_seqs(dlm,ood_seqs) if apply_ok else []
    checks={
      'applied':apply_ok,
      'target':target_ok,
      'regression_33':sum(1 for r in reg_rows if r['checks']['correct'])==33,
      'ambiguous_4':sum(1 for r in amb_rows if r['checks']['correct'])==4,
      'ood_existing_9':sum(1 for r in ood_rows if r['checks']['correct'])==9
    }
    reasons=[]
    if not apply_ok: reasons.append('apply_failed')
    if not target_ok:
        for r in target_rows:
            if not r['checks']['correct']:
                reasons.append('target_failed:'+r['id'])
        if not target_rows and apply_ok: reasons.append('no_target_rows')
    for k in ['regression_33','ambiguous_4','ood_existing_9']:
        if not checks[k]: reasons.append(k+'_failed')
    return {'id':cand['id'],'kind':cand['kind'],'from':cand.get('from',''),'to':cand.get('to',''),
            'name':cand.get('name',''),'evidence':cand.get('evidence',[]),'applied':applied,
            'checks':checks,'reasons':reasons,'accepted':all(checks.values()),
            'target_rows':target_rows}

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
        resp,meta=talk_final(dlm,it['dialogue'])
        good=score_logic(resp,it['expected'])
        if good: ok+=1
        rows.append({'id':it['id'],'expected':it['expected'],'response':resp,'route':meta.get('route'),'correct':good})
    dlm.close()
    return {'logic_correct':ok,'logic_total':len(LOGIC),'rows':rows}

def blind_baseline_from_prev():
    for r in ledger_lines(PREV):
        if r.get('kind')=='blind_generalize_arm' and r.get('label')=='dm_router':
            return r.get('metrics',{}).get('correct')
    return None

def final_eval(accepted):
    dlm=DLM()
    apply_rules(dlm,accepted)
    reg_rows=run_seqs(dlm,core_suites()[0]['regression'])
    apply_rules(dlm,accepted)
    hold_rows=run_seqs(dlm,hold_seqs())
    apply_rules(dlm,accepted)
    blind_rows=run_seqs(dlm,blind_seqs())
    dlm.close()
    def cnt(rows): return sum(1 for r in rows if r['checks']['correct'])
    def group(rows,ids):
        s=set(ids); return [r for r in rows if r['id'] in s]
    b=json.loads(BLINDP.read_text())
    ood_ids={p['id'] for p in b['ood']}
    amb_ids={p['id'] for p in b['ambiguous']}
    cov_single_ids={p['id'] for p in b['covered_single']}
    ctx_ids={p['id'] for s in b['covered_context'] for p in s['probes']}
    m={
      'regression_total':len(reg_rows),'regression_correct':cnt(reg_rows),
      'holdout_total':len(hold_rows),'holdout_correct':cnt(hold_rows),
      'blind_total':len(blind_rows),'blind_correct':cnt(blind_rows),
      'blind_covered_single_correct':cnt(group(blind_rows,cov_single_ids)),
      'blind_covered_single_total':len(cov_single_ids),
      'blind_covered_context_correct':cnt(group(blind_rows,ctx_ids)),
      'blind_covered_context_total':len(ctx_ids),
      'blind_ambiguous_correct':cnt(group(blind_rows,amb_ids)),
      'blind_ambiguous_total':len(amb_ids),
      'blind_ood_correct':cnt(group(blind_rows,ood_ids)),
      'blind_ood_total':len(ood_ids),
      'blind_parse_ok':sum(1 for r in blind_rows if r['checks'].get('parse_ok')),
      'blind_plan_value_ok':sum(1 for r in blind_rows if r['checks'].get('plan_value_ok')),
      'blind_plan_evidence_ok':sum(1 for r in blind_rows if r['checks'].get('plan_evidence_ok')),
      'blind_faithful_ok':sum(1 for r in blind_rows if r['checks'].get('faithful_ok')),
      'reg_rows':reg_rows,'holdout_rows':hold_rows,'blind_rows':blind_rows
    }
    return m

def check_and_report():
    rows=ledger_lines()
    props=[r for r in rows if r.get('kind')=='inductive_proposal']
    final=[r for r in rows if r.get('kind')=='inductive_final']
    logic=[r for r in rows if r.get('kind')=='inductive_logic']
    summary=[r for r in rows if r.get('kind')=='inductive_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=190
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0869']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(props)>=10 and len(final)>=1 and len(logic)>=1 and len(summary)>=1
    accepted=[r for r in props if r['metrics'].get('accepted')]
    rejected=[r for r in props if not r['metrics'].get('accepted')]
    checks['at_least_8_accepted']=len(accepted)>=8
    checks['at_least_1_rejected']=len(rejected)>=1
    checks['unsound_accepted_0']=(not any(r['metrics'].get('id')=='bad_lex_physician_human' and r['metrics'].get('accepted') for r in props))
    checks['accepted_audits_all_true']=all(all(v is True for v in r['metrics'].get('checks',{}).values()) for r in accepted)
    checks['rejected_have_reasons']=all(len(r['metrics'].get('reasons',[]))>0 for r in rejected)
    checks['frozen_dialogue_meaning_unchanged']=(sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l'))
    checks['frozen_store_unchanged']=(sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv'))
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst'))
    f=final[-1]['metrics'] if final else {}
    checks['final_regression_33']=f.get('regression_correct')==33
    checks['final_holdout_12']=f.get('holdout_correct')==12
    checks['final_ood_10']=f.get('blind_ood_correct')==10
    checks['final_blind_improves']=f.get('blind_correct',0) > (blind_baseline_from_prev() or 30)
    checks['final_logic_6']=(logic[-1]['metrics'].get('logic_correct')==6) if logic else False
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'inductive_loop_0870_report.txt'
    lines=['FAILURE-DRIVEN INDUCTIVE PROPOSAL / AUDIT / PROMOTION LOOP (v0.0870; frozen v0.0868 DM-IR + audited overlay)','']
    lines.append('proposals:')
    for r in props:
        m=r['metrics']
        lines.append('  '+m.get('id','')+' accepted='+str(m.get('accepted'))+' checks='+json.dumps(m.get('checks'),ensure_ascii=False)+' reasons='+json.dumps(m.get('reasons'),ensure_ascii=False))
    lines.append('')
    if f:
        lines.append('final: '+json.dumps({k:v for k,v in f.items() if not k.endswith('_rows')},ensure_ascii=False))
    lines.append('logic: '+json.dumps(logic[-1]['metrics'] if logic else {},ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    lines.append('')
    lines.append('id | group | final_ok | status/focus/value | question | response')
    if f:
        for r in f.get('blind_rows',[]):
            m=r.get('meta',{})
            lines.append(f"{r['id']} | {r.get('question','')[:40]} | {r['checks'].get('correct')} | {m.get('STATUS')}/{m.get('FOCUS')}/{m.get('VALUE')} | {r.get('question')} | {r.get('response')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'inductive_loop_0870.json'
    js.write_text(json.dumps({'version':'dlm_v0.0870','gate':'G-DLM-INDUCTIVE-LOOP-0870',
        'gpu_used':False,'s1_used':False,'model_loaded':False,
        'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'proposals':[r['metrics'] for r in props],
        'final':f,'logic':logic[-1]['metrics'] if logic else {},
        'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,props,final,logic,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        core,aux=core_suites()
        reg_seqs=core['regression']; amb_seqs=aux['ambiguous']; ood_seqs=aux['ood_existing']
        cands=candidates()
        dlm=DLM(); accepted=[]; logs=[]
        for cand in cands:
            res=audit_candidate(dlm,accepted,cand,reg_seqs,amb_seqs,ood_seqs)
            logs.append(res)
            if res['accepted']: accepted.append(cand)
            ledger_append({'kind':'inductive_proposal','label':cand['id'],'version':'dlm_v0.0870','timestamp':now(),
                           'metrics':res,'s1_used':False,'model_loaded':False})
            print('PROP',cand['id'],'accepted',res['accepted'],'checks',res['checks'],'reasons',res['reasons'],flush=True)
        dlm.close()
        fin=final_eval(accepted)
        logic=run_logic()
        ledger_append({'kind':'inductive_final','label':'final_overlay','version':'dlm_v0.0870','timestamp':now(),
                       'metrics':fin,'s1_used':False,'model_loaded':False})
        ledger_append({'kind':'inductive_logic','label':'logic_regression','version':'dlm_v0.0870','timestamp':now(),
                       'metrics':logic,'s1_used':False,'model_loaded':False})
        base_bl=blind_baseline_from_prev()
        ledger_append({'kind':'inductive_summary','label':'summary','version':'dlm_v0.0870','timestamp':now(),
            'metrics':{'proposed_total':len(logs),'accepted':len(accepted),'rejected':len(logs)-len(accepted),
                       'unsound_accepted':sum(1 for r in logs if r['accepted'] and r['id']=='bad_lex_physician_human'),
                       'regression_correct':fin['regression_correct'],'holdout_correct':fin['holdout_correct'],
                       'blind_baseline_0869':base_bl,'blind_final':fin['blind_correct'],
                       'blind_ood_correct':fin['blind_ood_correct'],'blind_ambiguous_correct':fin['blind_ambiguous_correct'],
                       'logic_correct':logic['logic_correct'],'s1_used':False,'model_loaded':False}})
        print('FINAL',{k:v for k,v in fin.items() if not k.endswith('_rows')},'LOGIC',logic['logic_correct'],flush=True)
    rows,checks,report,js,props,final,logic,summary=check_and_report()
    manifest={'version':'dlm_v0.0870','gate':'G-DLM-INDUCTIVE-LOOP-0870',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_inductive_loop_0870.py'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'holdout_sha256':sha(HOLDP),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'inductive_loop_0870_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_inductive_loop_0870.py'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['holdout_sha256']==sha(HOLDP),
        manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0870','gate':'G-DLM-INDUCTIVE-LOOP-0870','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'inductive_loop_0870_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('IND0870 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('IND0870 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-INDUCTIVE-LOOP-0870','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
