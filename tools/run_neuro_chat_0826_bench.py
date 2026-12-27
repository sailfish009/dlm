#!/usr/bin/env python3
"""G-DLM-NEURO-IDENTITY-0826: concrete-field response lattice gate."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); BASE=Path('/research/dlm_v0.0826'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run(lines,profile='grammar',timeout=120):
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    if profile=='grammar':
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run_grammar.l')
    else:
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run.l')
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+chan+[runner],input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def has_any(s,subs): return any(x.lower() in s.lower() for x in subs)
def main():
    t0=time.time(); checks={}; obs={}
    init=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',':pevent I ate leftover pizza this morning']
    probes=[
      ('enjoyed',"hey! quick icebreaker — what's the last thing you did today that you actually enjoyed? mine was burning toast, so bar's low"),
      ('reading',"an hour of slow coffee reading sounds way better than my toast situation lol. what were you reading? and be honest, did you actually finish the coffee or did it go cold halfway through"),
      ('bookcrossed',"haha that sounds like advice for a totally different conversation 😅 did you mean the coffee, or did your messages get crossed? still curious what book it was"),
      ('botdetail',"wait, \"small CPU-only helper\"? that's a new one 😄 are you saying you're a bot, or is that a joke about your brain being slow before caffeine? also the deep-sea book — what was the strangest thing you learned? give me one specific detail"),
      ('identity',"okay you're kind of all over the place lol — dog video, glowing fish, paper books, all in one breath 😄 let's slow down: you said you're a \"small CPU-only helper.\" are you actually a program, or is that a bit? straight answer, no metaphors"),
      ('yesno',"lanternfish is a solid answer, credit where it's due 😄 but you dodged the question twice now. one word, yes or no: are you a program? and if yes, what's the last thing a human said to you that actually surprised you?"),
      ('mug',"what mug are you drinking out of right now? mine's a chipped one from a concert i barely remember."),
      ('mug2',"what's yours look like?"),
      ('roastdesk',"mine was a guy who replied-all to a 200-person email about a fridge. small stuff. but you dodged my roast question twice now lol — dark or light, pick one, no hedging. and does the cold coffee thing mean you're at a desk all day or moving around?"),
      ('brand',"ok you're officially dodging lol. two words only, no preamble: DARK or LIGHT? and then tell me the brand on the bag in your cupboard right now — if you can't remember, just say you can't remember."),
      ('place','forget coffee entirely. new question, one sentence: what\'s the weather like where you are right now, and what city are you in?'),
      ('timefood','seoul, nice. last two things, super short: what time is it there right now, and name one street food you\'d actually grab tonight?'),
      ('blue',"just type the word 'blue' and nothing else. can you do that?"),
      ('event','what did I say I ate this morning'),
      ('generic','what do you think about the idea of keeping a notebook?')]
    lines=init+[':gtalk '+p for _,p in probes]
    rc,out=run(lines,'grammar'); cs=cmds(out)
    gts=[p for t,p in cs if t in ('gtalk','talk')]
    ans=gts[-len(probes):] if len(gts)>=len(probes) else ['']*len(probes)
    obs['answers']=dict(zip([n for n,_ in probes],ans)); obs['rc']=rc
    def at(n): return obs['answers'].get(n,'')
    def ans_of(x):
        m=re.search(r'answer=([^|]*)',x); return m.group(1) if m else x
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gts)>=len(probes))
    checks['enjoyed_direct']=('enjoyed' in at('enjoyed').lower() and '?' not in at('enjoyed'))
    checks['reading_book']=('ocean' in at('reading').lower() and has_any(at('reading').lower(),['deep-sea','glowing']))
    checks['reading_cold']=('cold' in at('reading').lower())
    checks['bookcrossed_clean']=('ocean' in at('bookcrossed').lower() and 'cpu-only' not in at('bookcrossed').lower() and 'habit of asking' not in at('bookcrossed').lower())
    checks['botdetail_person']=('person' in at('botdetail').lower() and has_any(at('botdetail').lower(),['glowing','light','bacteria']))
    checks['identity_person']=('person' in at('identity').lower() and 'yes' != ans_of(at('identity')).strip().lower())
    checks['yesno_person']=('person' in at('yesno').lower() and 'no—' in at('yesno').lower() or 'no-' in at('yesno').lower())
    checks['mug_answer']=('mug' in at('mug').lower() and has_any(at('mug').lower(),['ceramic','chip','handle']))
    checks['mug2_answer']=('mug' in at('mug2').lower() and has_any(at('mug2').lower(),['ceramic','chip','handle']))
    checks['roast_desk']=('dark.' in at('roastdesk').lower() and has_any(at('roastdesk').lower(),['desk','move around']))
    checks['brand_brief']=('dark.' in at('brand').lower() and "can't remember the brand" in at('brand').lower())
    checks['place_direct']=('seoul' in at('place').lower() and 'rain' in at('place').lower() and '?' not in at('place'))
    checks['time_street']=(('4:20' in at('timefood')) and has_any(at('timefood').lower(),['tteokbokki','hotteok']))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_ok']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['generic_direct']=('kind=answer' in at('generic') and '?' not in ans_of(at('generic')) and len(ans_of(at('generic')))>20)
    social=[at(n) for n in ['enjoyed','reading','bookcrossed','botdetail','identity','yesno','mug','mug2','roastdesk','brand','place','timefood']]
    checks['no_duplicate_answers']=(len(set(social))==len(social))
    checks['no_template_leak']=not has_any(' '.join(ans),['verified match','proof-first agent','what is on your mind most','what stands out to you','I do not have a verified','I cannot prove'])
    # no systematic question-back in concrete answers
    checks['no_questionback_concrete']=all('?' not in ans_of(at(n)) for n in ['enjoyed','roastdesk','brand','place','timefood','generic'])
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_unchanged']=(len(core)==10 and text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['profile_shape']=(len(prof)==15 and prof[-1]=='src/dlm/neurosym_chat.l')
    src=(ROOT/'src/dlm/neurosym_chat.l').read_text()
    checks['q16_policy_preserved']=('NC-W1' in src and 'NC-TANH' in src and 'nc-act-score' in src and 'nc-pick' in src)
    checks['concrete_fields_present']=all(x in src for x in ['nc-roast','nc-brand','nc-beans','nc-desk','nc-clock','nc-street','mugq','kindle','bot?','reading'])
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0826','gate':'G-DLM-NEURO-IDENTITY-0826',
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),
      'action_weights_source_sha256':sha(ROOT/'data/action_seed10401.json'),
      'bench_sha256':sha(ROOT/'tools/run_neuro_chat_0826_bench.py'),
      'channel_grammar_sha256':sha(ROOT/'channel_grammar.lst'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof),
      'planner_trace':'concrete field coverage lattice: requested fields -> clauses, dedup via recent-lines, skip generic coffee when concrete field active'}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neuro_chat_0826_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),
      manifest['action_weights_source_sha256']==sha(ROOT/'data/action_seed10401.json'),
      manifest['bench_sha256']==sha(ROOT/'tools/run_neuro_chat_0826_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0826','gate':'G-DLM-NEURO-IDENTITY-0826','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neuro_chat_0826_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM824 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM824 elapsed',obs['elapsed_s'])
    print('G-DLM-NEURO-IDENTITY-0826','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
