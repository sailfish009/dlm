#!/usr/bin/env python3
"""G-DLM-NEURO-CONCRETE-0824: concrete-field response lattice gate."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); BASE=Path('/research/dlm_v0.0823'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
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
      ('breakfast','hey! quick one to start — what did you have for breakfast today, and was it any good?'),
      ('coffeehome',"haha the accidental rocket fuel coffee, I know it well. I had leftover cold pizza, no regrets. Do you make your coffee at home or grab it somewhere?"),
      ('beans',"cold pizza is elite, honestly. what beans do you use? i've been on a cheap grocery store blend for months and i'm curious if it's worth upgrading"),
      ('roastannoyed',"haha fair, my take is the cheap stuff tastes like burnt pennies but i'm lazy. give me one concrete thing: dark roast or light, and why? also what's the last thing that genuinely annoyed you today?"),
      ('roastdesk',"mine was a guy who replied-all to a 200-person email about a fridge. small stuff. but you dodged my roast question twice now lol — dark or light, pick one, no hedging. and does the cold coffee thing mean you're at a desk all day or moving around?"),
      ('briefbrand',"ok you're officially dodging lol. two words only, no preamble: DARK or LIGHT? and then tell me the brand on the bag in your cupboard right now — if you can't remember, just say you can't remember."),
      ('place','forget coffee entirely. new question, one sentence: what\'s the weather like where you are right now, and what city are you in?'),
      ('timefood','seoul, nice. last two things, super short: what time is it there right now, and name one street food you\'d actually grab tonight?'),
      ('meaning','you called yourself a "proof-first agent" - what does that actually mean? and can you answer one yes/no question without a question back?'),
      ('arithwalk',"what's 17 times 3? just the number. and where did you walk this morning — street, park, trail?"),
      ('blue',"just type the word 'blue' and nothing else. can you do that?"),
      ('event','what did I say I ate this morning'),
      ('weather','what did I say about weather'),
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
    checks['breakfast_ok']=('skipped breakfast' in at('breakfast').lower() and 'coffee' in at('breakfast').lower())
    checks['coffeehome_single']=(at('coffeehome').lower().count('drip')>=1 and at('coffeehome').lower().count('at home i use a drip machine')==0 and 'cold pizza' in at('coffeehome').lower())
    checks['beans_concrete']=has_any(at('beans'),['medium-dark','grocery-store blend','freshly roasted beans'])
    checks['roast_why']=('dark roast' in at('roastannoyed').lower() and has_any(at('roastannoyed').lower(),['chocolatey','sharp']) and has_any(at('roastannoyed').lower(),['coffee went cold','syncing']))
    checks['roast_brief_and_desk']=('dark.' in at('roastdesk').lower() and 'two words' not in at('roastdesk').lower() and has_any(at('roastdesk').lower(),['desk','move around']))
    checks['brand_brief']=('dark.' in at('briefbrand').lower() and "can't remember the brand" in at('briefbrand').lower() and 'plain brown' in at('briefbrand').lower())
    checks['place_direct']=('seoul' in at('place').lower() and 'rain' in at('place').lower() and '?' not in at('place'))
    checks['time_street']=(('4:20' in at('timefood')) and has_any(at('timefood').lower(),['tteokbokki','hotteok']))
    checks['meaning_ok']=('claims' in at('meaning').lower() or 'habit' in at('meaning').lower())
    checks['arith_walk_multi']=('51' in at('arithwalk') and 'walk' in at('arithwalk').lower() and ('trail' in at('arithwalk').lower() or 'park' in at('arithwalk').lower()))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_ok']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['weather_ok']=('source=event_abstain' in at('weather') and 'note about that event' in at('weather'))
    checks['generic_direct']=('kind=answer' in at('generic') and '?' not in ans_of(at('generic')) and has_any(ans_of(at('generic')).lower(),['notebook','simplest version','concrete details','start small','need a little more detail']))
    social=[at(n) for n in ['breakfast','coffeehome','beans','roastannoyed','roastdesk','briefbrand','place','timefood']]
    checks['no_duplicate_answers']=(len(set(social))==len(social))
    checks['no_template_leak']=not has_any(' '.join(ans),['verified match','proof-first agent','what is on your mind most','what stands out to you','I do not have a verified','I cannot prove'])
    # no systematic question-back in concrete answers
    checks['no_questionback_concrete']=all('?' not in ans_of(at(n)) for n in ['breakfast','coffeehome','beans','roastannoyed','roastdesk','briefbrand','place','timefood','generic'])
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_unchanged']=(len(core)==10 and text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['profile_shape']=(len(prof)==15 and prof[-1]=='src/dlm/neurosym_chat.l')
    src=(ROOT/'src/dlm/neurosym_chat.l').read_text()
    checks['q16_policy_preserved']=('NC-W1' in src and 'NC-TANH' in src and 'nc-act-score' in src and 'nc-pick' in src)
    checks['concrete_fields_present']=all(x in src for x in ['nc-roast','nc-brand','nc-beans','nc-desk','nc-clock','nc-street','skipmug','(not style)'])
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0824','gate':'G-DLM-NEURO-CONCRETE-0824',
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),
      'action_weights_source_sha256':sha(ROOT/'data/action_seed10401.json'),
      'bench_sha256':sha(ROOT/'tools/run_neuro_chat_0824_bench.py'),
      'channel_grammar_sha256':sha(ROOT/'channel_grammar.lst'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof),
      'planner_trace':'concrete field coverage lattice: requested fields -> clauses, dedup via recent-lines, skip generic coffee when concrete field active'}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neuro_chat_0824_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),
      manifest['action_weights_source_sha256']==sha(ROOT/'data/action_seed10401.json'),
      manifest['bench_sha256']==sha(ROOT/'tools/run_neuro_chat_0824_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0824','gate':'G-DLM-NEURO-CONCRETE-0824','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neuro_chat_0824_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM824 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM824 elapsed',obs['elapsed_s'])
    print('G-DLM-NEURO-CONCRETE-0824','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
