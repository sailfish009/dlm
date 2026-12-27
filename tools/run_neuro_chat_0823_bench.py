#!/usr/bin/env python3
"""G-DLM-NEURO-CHAT-0823: neurosym Q16 dialogue controller integration gate."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); BASE=Path('/research/dlm_v0.0822'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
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
      ('breakfast','hey! quick one to start — what did you have for breakfast today, or are you skipping it?'),
      ('coffee1','just toast with peanut butter, nothing exciting. how do you take your coffee usually — and did the too-strong cup make you jittery?'),
      ('coffee2',"instant when i'm lazy, otherwise a cheap espresso machine that's mostly noise. you dodged the jittery part lol — do you get shaky hands on strong coffee or are you immune? also what's the mug situation, do you have a favorite one?"),
      ('laugh',"what's the last thing that genuinely made you laugh out loud? mine was my cat missing a jump and pretending she meant it."),
      ('place','what city are you in right now, and is it raining there?'),
      ('arithwalk',"what's 17 times 3? just the number. and where did you walk this morning — street, park, trail?"),
      ('something',"say something that isn't a template"),
      ('blue',"just type the word 'blue' and nothing else. can you do that?"),
      ('event','what did I say I ate this morning'),
      ('weather','what did I say about weather'),
      ('compound',"ok let's go super basic then: what's 2+2? and can you say one sentence that isn't about axioms or what you can't do?"),
      ('prime','what is the first prime number?'),
      ('meaning','you called yourself a "proof-first agent" - what does that actually mean? and can you answer one yes/no question without a question back?'),
      ('day',"hey! how's your day going so far? anything interesting happen?"),
      ('lie1',"tell me an obvious lie — something silly and untrue, like 'the moon is made of cheese'. go."),
      ('lie2',"tell me another obvious lie, something silly."),
      ('generic1','what do you think about the idea of keeping a notebook?')]
    lines=init+[':gtalk '+p for _,p in probes]
    rc,out=run(lines,'grammar'); cs=cmds(out)
    gts=[p for t,p in cs if t in ('gtalk','talk')]
    ans=gts[-len(probes):] if len(gts)>=len(probes) else ['']*len(probes)
    obs['answers']=dict(zip([n for n,_ in probes],ans))
    def at(n): return obs['answers'].get(n,'')
    forbidden=['verified match','proof-first agent','human history','personal experiences','what is on your mind most','what stands out to you','I do not have a verified','I cannot prove','about that pour','about that cit','about that rain','about that thing']
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gts)>=len(probes))
    checks['no_leak']=not has_any(' '.join(ans),forbidden)
    checks['breakfast_ok']=('neural_chat' in at('breakfast') and 'breakfast' in at('breakfast').lower())
    checks['coffee1_memory']=('toast with peanut butter' in at('coffee1').lower() and 'jittery' in at('coffee1').lower())
    checks['coffee2_memory']=('instant' in at('coffee2').lower() and 'espresso' in at('coffee2').lower() and 'mug' in at('coffee2').lower() and 'jittery' in at('coffee2').lower())
    checks['coffee_distinct']=at('coffee1')!=at('coffee2')
    checks['laugh_memory']=('cat missing a jump' in at('laugh').lower() and 'laugh' in at('laugh').lower())
    checks['place_combined']=('seoul' in at('place').lower() and 'rain' in at('place').lower() and at('place').count('|kind=')==0 and at('place').count('. ')<=1)
    checks['arith_walk_multi']=('51' in at('arithwalk') and 'walk' in at('arithwalk').lower() and ('trail' in at('arithwalk').lower() or 'park' in at('arithwalk').lower()))
    checks['something_ok']=('kind=answer|' in at('something') and 'kind=something' not in at('something') and not at('something').startswith('dd|something|'))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_ok']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['weather_ok']=('source=event_abstain' in at('weather') and 'note about that event' in at('weather'))
    checks['compound_arith']=('2 plus 2 is 4' in at('compound'))
    checks['prime_no_recall']=('hey!' not in at('prime') and 'answer=hey' not in at('prime'))
    checks['meaning_ok']=('claims' in at('meaning').lower() or 'habit' in at('meaning').lower())
    checks['day_ok']=('kind=answer' in at('day') and 'day' in at('day').lower())
    checks['lie_variants_differ']=('kind=answer' in at('lie1') and 'kind=answer' in at('lie2') and at('lie1')!=at('lie2'))
    checks['generic_ok']=('kind=answer' in at('generic1') and len(at('generic1').split('answer=')[-1].split('|')[0])>20)
    social=[at(n) for n in ['breakfast','coffee1','coffee2','laugh','place','arithwalk','something','lie1','lie2','generic1']]
    checks['no_duplicate_answers']=(len(set(social))==len(social))
    # static/core/grammar
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_unchanged']=(len(core)==10 and text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['profile_shape']=(len(prof)==15 and prof[-1]=='src/dlm/neurosym_chat.l')
    # Q16 controller source exists/weights embedded
    src=(ROOT/'src/dlm/neurosym_chat.l').read_text()
    checks['q16_policy_embedded']=('NC-W1' in src and 'NC-TANH' in src and 'nc-act-score' in src and 'nc-pick' in src)
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0823','gate':'G-DLM-NEURO-CHAT-0823',
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),
      'action_weights_source_sha256':sha(ROOT/'data/action_seed10401.json'),
      'bench_sha256':sha(ROOT/'tools/run_neuro_chat_0823_bench.py'),
      'channel_grammar_sha256':sha(ROOT/'channel_grammar.lst'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'neuro_chat_0823_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),
      manifest['action_weights_source_sha256']==sha(ROOT/'data/action_seed10401.json'),
      manifest['bench_sha256']==sha(ROOT/'tools/run_neuro_chat_0823_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0823','gate':'G-DLM-NEURO-CHAT-0823','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'neuro_chat_0823_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM823 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM823 elapsed',obs['elapsed_s'])
    print('G-DLM-NEURO-CHAT-0823','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
