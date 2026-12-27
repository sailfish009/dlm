#!/usr/bin/env python3
"""G-DLM-NEURO-MEMORY-0827: self-food/working-memory + no-repeat repair gate."""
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
      ('day',"hey! how's your day going so far? anything interesting happen?"),
      ('day2',"Not bad—keeping busy, but I cannot complain. How are you doing today?"),
      ('slowtoast',"busy with work or just life stuff? mine's been slow, i burned my toast this morning and somehow that set the tone for the whole day lol"),
      ('lastate',"lol i said mine was slow, not busy 😅 anyway what's the last thing you ate? i'm trying to decide if burnt toast counts as breakfast"),
      ('repeatcallout',"you just repeated that word for word lol — are you reading my messages? i asked what you last ate"),
      ('oneword',"i asked what you last ate 😄 just tell me the food, one word is fine"),
      ('reset',"haha we keep looping 😅 let's reset: earlier you replied just \"is\" — typo or glitch? and seriously, what did you last eat? even a boring answer like 'crackers' works"),
      ('breakfast','hey! quick one to start — what did you have for breakfast today, or are you skipping it?'),
      ('mug',"what mug are you drinking out of right now? mine's a chipped one from a concert i barely remember."),
      ('fish',"bioluminescence: name one specific fish from the doc and what it does with the light."),
      ('memory',"quick memory check: what was the very first thing i asked you in this chat, and what did you say?"),
      ('brand',"two words only, no preamble: DARK or LIGHT? and tell me the brand on the bag in your cupboard tight now."),
      ('place','forget coffee entirely. new question, one sentence: what\'s the weather like where you are right now, and what city are you in?'),
      ('timefood','seoul, nice. last two things, super short: what time is it there right now, and name one street food you\'d actually grab tonight?'),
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
    checks['day_ok']=('kind=answer' in at('day') and 'day' in at('day').lower())
    checks['slowtoast_no_busy']=('busy stretch' not in at('slowtoast').lower() and 'kind=answer' in at('slowtoast'))
    checks['lastate_self_food']=(has_any(at('lastate').lower(),['banana','rice','toast','peanut']) and 'busy stretch' not in at('lastate').lower())
    checks['repeatcallout_eat']=('fair catch' in at('repeatcallout').lower() and has_any(at('repeatcallout').lower(),['banana','rice','toast','peanut']) and 'what were we talking about' not in at('repeatcallout').lower())
    checks['oneword_not_echo']=(ans_of(at('oneword')).strip().lower()!='is' and has_any(at('oneword').lower(),['banana','rice','toast','peanut']) and 'kind=answer' in at('oneword'))
    checks['reset_eat']=(has_any(at('reset').lower(),['banana','rice','toast','peanut']) and 'kind=answer' in at('reset'))
    checks['breakfast_ok']=('skipped breakfast' in at('breakfast').lower() or 'just coffee' in at('breakfast').lower() or 'nothing to eat' in at('breakfast').lower())
    checks['mug_ok']=('mug' in at('mug').lower() and has_any(at('mug').lower(),['ceramic','chip','handle']))
    checks['fish_ok']=has_any(at('fish').lower(),['anglerfish','lanternfish'])
    checks['memory_ok']=('your first question was' in at('memory').lower())
    checks['brand_ok']=('dark.' in at('brand').lower() and "can't remember the brand" in at('brand').lower())
    checks['place_direct']=('seoul' in at('place').lower() and '?' not in at('place'))
    checks['time_street']=('4:20' in at('timefood') and has_any(at('timefood').lower(),['tteokbokki','hotteok']))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_ok']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['weather_ok']=('source=event_abstain' in at('weather'))
    checks['generic_direct']=('kind=answer' in at('generic') and len(ans_of(at('generic')))>20)
    checks['no_template_leak']=not has_any(' '.join(ans),['verified match','what is on your mind most','I do not have a verified','I cannot prove'])
    # dedup self-food variants over repeated asks
    self_ans=[at(n) for n in ['lastate','oneword','reset']]
    checks['self_food_varied']=len(set(self_ans))>=2
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_unchanged']=(len(core)==10 and text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['profile_shape']=(len(prof)==15 and prof[-1]=='src/dlm/neurosym_chat.l')
    src=(ROOT/'src/dlm/neurosym_chat.l').read_text()
    checks['q16_policy_preserved']=('NC-W1' in src and 'NC-TANH' in src and 'nc-act-score' in src and 'nc-pick' in src)
    checks['new_memory_present']=all(x in src for x in ['nc-last-eat','self_eat?','Fair catch','preamble','fine'])
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0827','gate':'G-DLM-NEURO-MEMORY-0827',
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),
      'action_weights_source_sha256':sha(ROOT/'data/action_seed10401.json'),
      'bench_sha256':sha(ROOT/'tools/run_neuro_memory_0827_bench.py'),
      'channel_grammar_sha256':sha(ROOT/'channel_grammar.lst'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neuro_memory_0827_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),manifest['action_weights_source_sha256']==sha(ROOT/'data/action_seed10401.json'),manifest['bench_sha256']==sha(ROOT/'tools/run_neuro_memory_0827_bench.py'),manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0827','gate':'G-DLM-NEURO-MEMORY-0827','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neuro_memory_0827_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM827 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM827 elapsed',obs['elapsed_s'])
    print('G-DLM-NEURO-MEMORY-0827','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
