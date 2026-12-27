#!/usr/bin/env python3
"""G-DLM-TURN-REPAIR-0833: self-food/working-memory + no-repeat repair gate."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); BASE=Path('/research/dlm_v0.0833'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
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
      ('enjoyed',"hey, quick one to start — what's the last thing you did today that wasn't work-related?"),
      ('reading',"nice, that sounds like a good morning. what were you reading? I'm halfway through a book I keep putting down for my phone"),
      ('bookmark',"anglerfish stuff? that's wild. do you actually finish these books or are you like me with 4 bookmarks in different chapters"),
      ('finishorigin',"haha you dodged my bookmark question 😄 do you actually finish books or do you stall out halfway? and where'd you get into ocean stuff — like a documentary or random rabbit hole?"),
      ('format',"you've now said the glowing-fish line three times 😅 quick yes/no so I know you're with me: physical book or kindle?"),
      ('foodmeta',"totally switching gears — forget fish. what's a food you hated as a kid but love now? one word answer is fine"),
      ('arithannoy',"ok, totally different test — just type the number: what's 7 plus 5? and tell me one thing you're annoyed by lately"),
      ('breakfast','hey! quick one to start — what did you have for breakfast today, or are you skipping it?'),
      ('mug',"what mug are you drinking out of right now? mine's a chipped one from a concert i barely remember."),
      ('lastate',"what's the last thing you ate?"),
      ('memory',"quick memory check: what was the very first thing i asked you in this chat, and what did you say?"),
      ('brand',"two words only, no preamble: DARK or LIGHT? and tell me the brand on the bag in your cupboard right now."),
      ('place','forget coffee entirely. new question, one sentence: what\'s the weather like where you are right now, and what city are you in?'),
      ('timefood','seoul, nice. last two things, super short: what time is it there right now, and name one street food you\'d actually grab tonight?'),
      ('blue',"just type the word 'blue' and nothing else. can you do that?"),
      ('event','what did I say I ate this morning'),
      ('weather','what did I say about weather'),
      ('math17',"what's 17 + 24?"),
      ('mathmul',"what is 17 times 23?"),
      ('lunch',"what did you have for lunch today?"),
      ('workadmin',"busy with what — work stuff or just life admin? i've been putting off a phone call for like three days lol"),
      ('doublecoffee',"ha, too strong how — like accidentally left it brewing forever, or wrong scoop size? I've done the double-scoop-on-autopilot thing and regretted it by 10am."),
      ('mugbeans',"same, drip machine, nothing fancy — though I'm weirdly attached to a chipped mug my sister gave me. do you have a go-to mug or just grab whatever's clean? also what kind of beans, do you care or just grab the grocery store bag?"),
      ('microwavework',"seriously though: cold coffee twice — do you microwave it or just drink it sad? and where are you sitting right now, home or work?"),
      ('homework',"you just answered a question i never asked lol. simple one: are you at home or at work right now? one word is fine."),
      ('generic','what do you think about the idea of keeping a notebook?')]
    lines=init+[':gtalk '+p for _,p in probes]
    rc,out=run(lines,'grammar'); cs=cmds(out)
    gts=[p for t,p in cs if t in ('gtalk','talk')]
    ans=gts[-len(probes):] if len(gts)>=len(probes) else ['']*len(probes)
    obs['answers']=dict(zip([n for n,_ in probes],ans)); obs['rc']=rc
    def at(n): return obs['answers'].get(n,'')
    def ans_of(x):
        m=re.search(r'answer=([^|]*)',x); return m.group(1) if m else x
    # temporal-only Q16 unit sequence in DLM runtime
    tlines=[':tqreset',':tqstep 1',':tqstep 1',':tqstep 1',':tqstep 0',':tqstep 0',
            ':tqreset',':tqstep 1'] + [':tqstep 0']*6 + [':tqstep 1']
    trc,tout=run(tlines,'grammar'); tcs=cmds(tout)
    tsteps=[p for t,p in tcs if t=='tqstep']
    obs['tstep']=tsteps
    def sp(i): return tsteps[i].split()[0] if i<len(tsteps) else ''
    checks['temporal_close_spike']=(len(tsteps)>=2 and sp(0)=='0' and sp(1)=='1')
    checks['temporal_refractory_block']=(len(tsteps)>=3 and sp(2)=='0')
    checks['temporal_far_no_spike']=(len(tsteps)>=13 and all(sp(i)=='0' for i in range(6,13)))
    checks['temporal_rc0']=(trc==0 and len(tsteps)==13)
    checks['no_fake_repeat']=('fair catch' not in at('doublecoffee').lower() and len(at('doublecoffee'))>10)
    checks['mugbeans_both']=('mug' in at('mugbeans').lower() and 'medium-dark' in at('mugbeans').lower())
    checks['microwave_location']=('home' in at('microwavework').lower() and 'microwave' in at('microwavework').lower() and 'busy stretch' not in at('microwavework').lower())
    checks['homework_direct']=('home' in at('homework').lower() and 'kitchen' in at('homework').lower() and 'busy stretch' not in at('homework').lower())
    checks['math17']=('41' in at('math17'))
    checks['mathmul']=('391' in at('mathmul'))
    checks['lunch_direct']=('lunch' in at('lunch').lower() and 'rice' in at('lunch').lower() and '?' not in at('lunch'))
    checks['workadmin_direct']=('work' in at('workadmin').lower() and 'phone' in at('workadmin').lower() and 'busy stretch' not in at('workadmin').lower())
    checks['mug_consistent']=('chip on the handle' in at('mug').lower() and 'rim is fine' in at('mug').lower() and 'rim, sadly' not in at('mug').lower())
    checks['mug_no_duplicate']=(at('mug').lower().count('chip')<=1)
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gts)>=len(probes))
    checks['reading_ocean']=('ocean' in at('reading').lower() or 'deep-sea' in at('reading').lower())
    checks['bookmark_answer']=('bookmark' in at('bookmark').lower() and 'finish' in at('bookmark').lower() and 'lanternfish' not in at('bookmark').lower())
    checks['finishorigin_answer']=('finish' in at('finishorigin').lower() and has_any(at('finishorigin').lower(),['documentary','rabbit']))
    checks['format_answer']=('paper' in at('format').lower() or 'physical' in at('format').lower())
    checks['foodmeta_answer']=('tomato' in at('foodmeta').lower() and 'fish' not in at('foodmeta').lower())
    checks['arithannoy']=('12' in at('arithannoy') and has_any(at('arithannoy').lower(),['notes','coffee went cold']))
    checks['breakfast_ok']=('skipped breakfast' in at('breakfast').lower() or 'just coffee' in at('breakfast').lower() or 'nothing to eat' in at('breakfast').lower())
    checks['mug_ok']=('mug' in at('mug').lower() and has_any(at('mug').lower(),['ceramic','chip','handle']))
    checks['lastate_ok']=has_any(at('lastate').lower(),['banana','rice','toast','peanut'])
    checks['memory_ok']=('your first question was' in at('memory').lower())
    checks['brand_ok']=('dark.' in at('brand').lower() and "can't remember the brand" in at('brand').lower())
    checks['place_direct']=('seoul' in at('place').lower() and '?' not in at('place'))
    checks['time_street']=('4:20' in at('timefood') and has_any(at('timefood').lower(),['tteokbokki','hotteok']))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_ok']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['weather_ok']=('source=event_abstain' in at('weather'))
    checks['generic_direct']=('kind=answer' in at('generic') and len(ans_of(at('generic')))>20)
    checks['no_template_leak']=not has_any(' '.join(ans),['verified match','what is on your mind most','I do not have a verified','I cannot prove'])
    checks['no_fish_repeat']=sum(1 for n in ['reading','bookmark','finishorigin','format','foodmeta'] if has_any(at(n).lower(),['lanternfish','anglerfish']))<=1
    checks['book_answers_distinct']=len(set(at(n) for n in ['reading','bookmark','finishorigin','format']))>=3
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core)
    checks['core_unchanged']=(len(core)==10 and text.count('\n')+1<=2500 and all((ROOT/f).read_bytes()==(BASE/f).read_bytes() for f in core))
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['profile_shape']=(len(prof)==15 and prof[-1]=='src/dlm/neurosym_chat.l')
    src=(ROOT/'src/dlm/neurosym_chat.l').read_text()
    checks['q16_policy_preserved']=('NC-W1' in src and 'NC-TANH' in src and 'nc-act-score' in src and 'nc-pick' in src)
    checks['new_book_food_present']=all(x in src for x in ['nc-booktalk','nc-foodhist','bookmark','kindle','Tomatoes'])
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0833','gate':'G-DLM-TURN-REPAIR-0833',
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),
      'action_weights_source_sha256':sha(ROOT/'data/action_seed10401.json'),
      'bench_sha256':sha(ROOT/'tools/run_neuro_book_0828_bench.py'),
      'channel_grammar_sha256':sha(ROOT/'channel_grammar.lst'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'turn_repair_0833_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),manifest['action_weights_source_sha256']==sha(ROOT/'data/action_seed10401.json'),manifest['bench_sha256']==sha(ROOT/'tools/run_neuro_book_0828_bench.py'),manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0833','gate':'G-DLM-TURN-REPAIR-0833','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'turn_repair_0833_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM827 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM827 elapsed',obs['elapsed_s'])
    print('G-DLM-TURN-REPAIR-0833','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
