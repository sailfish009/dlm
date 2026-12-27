#!/usr/bin/env python3
"""G-DLM-PROOF-EVENTS-0818: proof-carrying typed patterns + episodic events."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0, str(ROOT/'tools'))
import turing_state_manifest as tsm
def run(lines,timeout=90):
    maru_files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    gram=[str(ROOT/l.strip()) for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    cmd=[str(MARU/'runtime/maru-socket')]+maru_files+gram+[str(ROOT/'src/agent/run_grammar.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def fields(payload):
    d={}
    for item in payload.split('|'):
        if '=' in item:
            k,v=item.split('=',1); d[k]=v
    return d
# Independent Python oracle for lexicon/tagging.
lex_lines=[ln for ln in (ROOT/'data/nl_lexicon.tsv').read_text().splitlines() if ln.strip() and not ln.lstrip().startswith('#')]
lex_n=len(lex_lines)
lex={}
for ln in lex_lines:
    p=ln.split('\t')
    w=re.sub(r'[^a-z0-9]','',p[0].lower())
    if w and w not in lex: lex[w]=(re.sub(r'[^a-z0-9]','',p[1].lower()), re.sub(r'[^a-z0-9]','',p[2].lower()) if len(p)>2 else 'any')
def tag_ref(s):
    toks=re.findall(r'[a-z0-9]+',s.lower()); tags=[]; prev=''
    for w in toks:
        if w in lex: pos=lex[w][0]
        elif w.endswith('ly'): pos='adv'
        elif w.endswith('ing') or w.endswith('ed'): pos='verb'
        elif prev in ('det','adj'): pos='noun'
        elif prev in ('noun','proper','pron') and w.endswith('s'): pos='verb'
        else: pos='noun'
        tags.append(f'{w}:{pos}'); prev=pos
    return ' '.join(tags)
gold=[
 ("the cat chased the mouse", {'type':'declarative','subject':'the cat','verb':'chased','object':'the mouse','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("I like coffee", {'type':'declarative','subject':'i','verb':'like','object':'coffee','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("the cat sat on the mat", {'type':'declarative','subject':'the cat','verb':'sat','object':'none','aux':'none','neg':'none','prep':'on the mat','comp':'none','object2':'none'}),
 ("the cat is happy", {'type':'declarative','subject':'the cat','verb':'is','object':'none','aux':'none','neg':'none','prep':'none','comp':'happy','object2':'none'}),
 ("the big cat chased the small dog", {'type':'declarative','subject':'the big cat','verb':'chased','object':'the small dog','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("the cat did not chase the mouse", {'type':'declarative','subject':'the cat','verb':'chase','object':'the mouse','aux':'did','neg':'not','prep':'none','comp':'none','object2':'none'}),
 ("open the door", {'type':'imperative','subject':'implicit-you','verb':'open','object':'the door','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("do you like coffee", {'type':'question','subject':'you','verb':'like','object':'coffee','aux':'do','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("what did the cat chase", {'type':'question','subject':'the cat','verb':'chase','object':'what','aux':'did','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("who chased the cat", {'type':'question','subject':'who','verb':'chased','object':'the cat','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("who did you see", {'type':'question','subject':'you','verb':'see','object':'who','aux':'did','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("Alice reads a book", {'type':'declarative','subject':'alice','verb':'reads','object':'a book','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("Zorg eats a mango", {'type':'declarative','subject':'zorg','verb':'eats','object':'a mango','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("the cat saw the dog in the park", {'type':'declarative','subject':'the cat','verb':'saw','object':'the dog','aux':'none','neg':'none','prep':'in the park','comp':'none','object2':'none'}),
 ("I gave the dog a bone", {'type':'declarative','subject':'i','verb':'gave','object':'the dog','aux':'none','neg':'none','prep':'none','comp':'none','object2':'a bone'}),
 ("where is the cat", {'type':'question','subject':'the cat','verb':'is','object':'none','aux':'none','neg':'none','prep':'none','comp':'where','object2':'none'}),
 ("the cat quickly chased the mouse", {'type':'declarative','subject':'the cat','verb':'chased','object':'the mouse','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
 ("the cat", {'type':'phrase','subject':'the cat','verb':'none','object':'none','aux':'none','neg':'none','prep':'none','comp':'none','object2':'none'}),
]
def main():
    checks={}; obs={}
    lines=[':lexstatus']
    for s,_ in gold: lines.append(':svo '+s)
    lines += [':pos the cat chased the mouse',':pos I like coffee',':lexload data/nl_lexicon.tsv',':lexstatus',':svo']
    rc,out,el=run(lines); cmds=parse_cmds(out); obs['session']=cmds; obs['elapsed']=el
    by={}
    for t,p in cmds: by.setdefault(t,[]).append(p)
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['lexload_count']=bool(by.get('lexstatus')) and by['lexstatus'][0]==f'{lex_n}|{lex_n}' and by['lexstatus'][-1]==f'{lex_n}|{lex_n}'
    checks['lexload_reload']=bool(any(t=='lexload' and p==f'{lex_n}|{lex_n}' for t,p in cmds))
    svo=[p for t,p in cmds if t=='svo']
    pos=[p for t,p in cmds if t=='pos']
    ok_fields=True; fails=[]
    for i,(s,g) in enumerate(gold):
        if i>=len(svo): ok_fields=False; fails.append(('missing',s)); continue
        f=fields(svo[i])
        for k,v in g.items():
            if f.get(k)!=v: ok_fields=False; fails.append((s,k,v,f.get(k)))
        if f.get('tokens')!=tag_ref(s): ok_fields=False; fails.append((s,'tokens',tag_ref(s),f.get('tokens')))
    checks['svo_gold_all']=ok_fields
    checks['svo_empty']=bool(svo and len(svo)==len(gold)+1 and fields(svo[-1]).get('type')=='empty' and fields(svo[-1]).get('subject')=='none')
    pos_ok=(len(pos)>=2 and pos[0]==tag_ref('the cat chased the mouse') and pos[1]==tag_ref('I like coffee'))
    checks['pos_tags']=pos_ok
    # grammar is optional profile; core channel unchanged, budget preserved
    core_files=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    prof_files=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in core_files)
    checks['core_channel_unchanged']=(len(core_files)==10 and text.count('\n')+1<=2500 and 'grammar.l' not in text and 'grammar_dialogue.l' not in text and 'pattern_index.l' not in text and 'proof_patterns.l' not in text and 'src/dlm/grammar.l' in prof_files and 'src/dlm/grammar_dialogue.l' in prof_files and 'src/dlm/pattern_index.l' in prof_files and prof_files[-1]=='src/dlm/proof_patterns.l' and len(prof_files)==14)
    checks['grammar_loaded_in_profile']=bool((ROOT/'src/dlm/grammar.l').exists() and (ROOT/'src/agent/run_grammar.l').exists())
    # determinism: rerun same two probes in fresh session
    rc2,out2,_=run([':svo the cat chased the mouse',':svo do you like coffee',':svo what did the cat chase'])
    c2=[p for t,p in parse_cmds(out2) if t=='svo']
    checks['deterministic_replay']=rc2==0 and len(c2)==3 and c2==[svo[0],svo[7],svo[8]]

    # ---- v0811: grammar role memory + role-based QA ----
    gd_lines=[':greset',
      ':gremember the cat chased the mouse',
      ':gremember the dog chased the cat',
      ':gremember the cat waited on the mat',
      ':gremember Alice likes coffee',
      ':glist',
      ':gquery what did the cat chase',
      ':gquery who chased the mouse',
      ':gquery who chased the cat',
      ':gquery what does Alice like',
      ':gquery where did the cat wait',
      ':gquery did the cat chase the mouse',
      ':gquery did the cat chase the dog',
      ':gquery what did the cat eat',
      ':gremember what did the cat chase',
      ':glist',
      ':greset',
      ':glist',
      ':gtalk the cat chased the mouse',
      ':gtalk what did the cat chase',
      ':greset']
    gd_rc,gd_out,gd_el=run(gd_lines); gd_cmds=parse_cmds(gd_out); obs['dialogue_session']=gd_cmds
    gd_by={}
    for t,p in gd_cmds: gd_by.setdefault(t,[]).append(p)
    checks['gd_rc0']=gd_rc==0 and 'FATAL' not in gd_out and 'ERROR' not in gd_out
    rem=gd_by.get('gremember',[])
    checks['gd_remember_four']=bool(len(rem)>=4 and all(p.startswith('ok|') for p in rem[:4]) and 'subject=the cat|verb=chased|object=the mouse' in rem[0] and 'subject=the dog|verb=chased|object=the cat' in rem[1] and 'subject=the cat|verb=waited|object=none|prep=on the mat' in rem[2] and 'subject=alice|verb=likes|object=coffee' in rem[3])
    gl=gd_by.get('glist',[])
    checks['gd_list_counts']=bool(len(gl)>=3 and gl[0]=='count=4' and gl[1]=='count=4' and gl[2]=='count=0')
    checks['gd_remember_skip']=bool(len(rem)>=5 and rem[4].startswith('skip|'))
    qs=gd_by.get('gquery',[])
    exp=[('what did the cat chase','the mouse',1),
         ('who chased the mouse','the cat',1),
         ('who chased the cat','the dog',1),
         ('what does Alice like','coffee',1),
         ('where did the cat wait','on the mat',1),
         ('did the cat chase the mouse','yes',1),
         ('did the cat chase the dog','no',0),
         ('what did the cat eat','none',0)]
    qok=len(qs)>=len(exp); qfails=[]
    for i,(sent,ans,mt) in enumerate(exp):
        if i>=len(qs): qok=False; break
        f=fields(qs[i])
        if f.get('answer')!=ans or f.get('matched')!=str(mt): qok=False; qfails.append((sent,ans,mt,f.get('answer'),f.get('matched')))
    checks['gd_query_answers']=qok
    gt=gd_by.get('gtalk',[])
    checks['gd_gtalk_roles']=bool(len(gt)>=2 and gt[0].startswith('kind=remember|ok|subject=the cat|verb=chased|object=the mouse') and gt[1].startswith('kind=answer|answer=the mouse|matched=1|source=the cat chased the mouse'))
    # fallback/answer on reset: gquery after reset -> none
    gr_lines=[':greset',':gquery what did the cat chase',':gremember the cat chased the mouse',':gquery what did the cat chase']
    gr_rc,gr_out,_=run(gr_lines); gr_c=[p for t,p in parse_cmds(gr_out) if t=='gquery']
    checks['gd_reset_forgets']=bool(gr_rc==0 and len(gr_c)==2 and fields(gr_c[0]).get('answer')=='none' and fields(gr_c[1]).get('answer')=='the mouse')
    # old grammar behavior must remain intact: lexicon + pos + svo gold already checked above

    # ---- v0812: grammar profile manifest + harness transport probe ----
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def run_harness(args,timeout=120):
        r=subprocess.run([sys.executable,str(ROOT/'tools/run_turing_llm_judge.py')]+args,cwd=str(ROOT),capture_output=True,text=True,timeout=timeout)
        return r.returncode,(r.stdout or '')+(r.stderr or '')
    gm=OUT/'grammar_manifest_3812.json'; gp=OUT/'grammar_preflight_3812.json'
    cm=OUT/'core_manifest_3812.json'; cp=OUT/'core_preflight_3812.json'
    rc_gm,out_gm=run_harness(['--manifest-only','--profile','grammar','--web-pages','10','--manifest-out',str(gm),'--preflight-out',str(gp)])
    rc_cm,out_cm=run_harness(['--manifest-only','--profile','core','--web-pages','10','--manifest-out',str(cm),'--preflight-out',str(cp)])
    man_g=json.loads(gm.read_text()) if gm.exists() else {}
    man_c=json.loads(cm.read_text()) if cm.exists() else {}
    prof_g=man_g.get('profile',{}); prof_c=man_c.get('profile',{})
    checks['turing_grammar_preflight']=(rc_gm==0 and 'TURING-STATE-PREFLIGHT PASS' in out_gm and prof_g.get('name')=='grammar' and prof_g.get('channel_list')=='channel_grammar.lst' and prof_g.get('dialogue_transport')==':gtalk' and prof_g.get('file_count')==len((ROOT/'channel_grammar.lst').read_text().splitlines()) and tsm.verify_manifest(man_g,ROOT,MARU)==[] and man_g.get('manifest_sha256')==tsm.manifest_digest(man_g))
    checks['turing_core_preflight']=(rc_cm==0 and 'TURING-STATE-PREFLIGHT PASS' in out_cm and prof_c.get('name')=='core' and prof_c.get('channel_list')=='channel.lst' and prof_c.get('dialogue_transport')==':talk' and prof_c.get('file_count')==len((ROOT/'channel.lst').read_text().splitlines()) and tsm.verify_manifest(man_c,ROOT,MARU)==[] and man_c.get('manifest_sha256')==tsm.manifest_digest(man_c))
    checks['turing_profile_manifests_differ']=bool(man_g.get('manifest_sha256') and man_c.get('manifest_sha256') and man_g['manifest_sha256']!=man_c['manifest_sha256'])
    chg={e['path']:e['sha256'] for e in man_g.get('channel',{}).get('files',[])}
    checks['turing_grammar_modules_hashed']=bool('src/dlm/grammar.l' in chg and 'src/dlm/grammar_dialogue.l' in chg and chg['src/dlm/grammar.l']==sha(ROOT/'src/dlm/grammar.l') and chg['src/dlm/grammar_dialogue.l']==sha(ROOT/'src/dlm/grammar_dialogue.l') and 'src/dlm/grammar.l' not in {e['path'] for e in man_c.get('channel',{}).get('files',[])})
    df={e['path']:e['sha256'] for e in man_g.get('data',{}).get('files',[])}
    checks['turing_data_has_lexicon']=bool('data/nl_lexicon.tsv' in df and df['data/nl_lexicon.tsv']==sha(ROOT/'data/nl_lexicon.tsv'))
    # probes through real harness transport
    pg=OUT/'profile_probe.json'; pgm=OUT/'probe_manifest.json'; pgp=OUT/'probe_preflight.json'
    rc_pg,out_pg=run_harness(['--profile','grammar','--web-pages','10','--remember','the cat chased the mouse','--probe','what did the cat chase','--manifest-out',str(pgm),'--preflight-out',str(pgp),'--probe-out',str(pg)])
    pj=json.loads(pg.read_text()) if pg.exists() else {}
    checks['turing_grammar_probe']=(rc_pg==0 and 'TURING-PROBE PASS grammar :gtalk the mouse' in out_pg and pj.get('profile')=='grammar' and pj.get('dialogue_transport')==':gtalk' and pj.get('probe_answer')=='the mouse' and pj.get('state_manifest_sha256')==man_g.get('manifest_sha256'))
    pc=OUT/'profile_probe_core.json'; pcm=OUT/'probe_core_manifest.json'; pcp=OUT/'probe_core_preflight.json'
    rc_pc,out_pc=run_harness(['--profile','core','--web-pages','10','--probe','2 plus 2','--manifest-out',str(pcm),'--preflight-out',str(pcp),'--probe-out',str(pc)])
    pcj=json.loads(pc.read_text()) if pc.exists() else {}
    checks['turing_core_probe']=(rc_pc==0 and pcj.get('profile')=='core' and pcj.get('dialogue_transport')==':talk' and '2 plus 2 is 4' in pcj.get('probe_answer',''))
    obs['turing_profiles']={'grammar_manifest_sha256':man_g.get('manifest_sha256'),'core_manifest_sha256':man_c.get('manifest_sha256'),
      'grammar_probe':pj,'core_probe':pcj}
    # ---- v0813: parse-confidence/admissibility gate + fallback ----
    sent_bad="Let's do the proof-backed thing then, since you offered: a shirt is $24 after a 20% discount."
    cf_lines=[':greset', ':gconfidence '+sent_bad, ':gconfidence let s',
      ':gconfidence the cat chased the mouse',
      ':gremember '+sent_bad, ':glist', ':gremember let s', ':glist',
      ':gremember the cat chased the mouse', ':glist',
      ':gquery what did the cat chase', ':gtalk '+sent_bad, ':glist',
      ':gtalk the dog chased the cat', ':gtalk who chased the cat',
      ':gtalk the cat chased the mouse', ':gtalk what did the cat chase', ':glist']
    cf_rc,cf_out,cf_el=run(cf_lines); cf_cmds=parse_cmds(cf_out); obs['confidence_session']=cf_cmds
    cf_by={}
    for t,p in cf_cmds: cf_by.setdefault(t,[]).append(p)
    confs=cf_by.get('gconfidence',[]); rems=cf_by.get('gremember',[]); gls=cf_by.get('glist',[]); gts=cf_by.get('gtalk',[]); qs=cf_by.get('gquery',[])
    checks['conf_rc0']=cf_rc==0 and 'FATAL' not in cf_out and 'ERROR' not in cf_out
    checks['conf_rejects_malformed']=bool(len(confs)>=3 and confs[0].startswith('reject|reason=mixed_punctuation|') and confs[1].startswith('reject|reason=verb_too_short|') and confs[2].startswith('ok|reason=ok|'))
    checks['conf_remember_skip']=bool(len(rems)>=3 and rems[0].startswith('skip|type=declarative|reason=mixed_punctuation|') and rems[1].startswith('skip|type=declarative|reason=verb_too_short|') and rems[2].startswith('ok|subject=the cat|verb=chased|object=the mouse'))
    checks['conf_glist_counts']=bool(len(gls)>=5 and gls[0]=='count=0' and gls[1]=='count=0' and gls[2]=='count=1' and gls[3]=='count=1' and gls[4]=='count=3')
    checks['conf_query_preserved']=bool(len(qs)>=1 and fields(qs[0]).get('answer')=='the mouse')
    checks['conf_gtalk_fallback_no_let']=bool(len(gts)>=4 and gts[0].startswith('kind=remember|ok|subject=the dog|verb=chased|object=the cat') and gts[1].startswith('kind=answer|answer=the dog|matched=1') and gts[2].startswith('kind=remember|ok|subject=the cat|verb=chased|object=the mouse') and gts[3].startswith('kind=answer|answer=the mouse|matched=2') and not any('let s' in (p or '') for t,p in cf_cmds if t!='gconfidence' and t!='gremember' and t!='gtalk'))
    # malformed gtalk must be a core fallback command tag talk, not gtalk
    talks_after_bad=[p for t,p in cf_cmds if t=='talk']
    checks['conf_gtalk_fallback_tag']=bool(len(talks_after_bad)>=1 and 'let s' not in talks_after_bad[0])
    # ---- v0814: strict core binding syntax guard ----
    sent_bad="let's take you up on that then — proof-backed: is 391 divisible by 17? show me the steps, I'm curious how you'd do it"
    br_lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':udreset',
      ':talk let c be 2 and d be 3',':talk c plus d',':bindstatus',
      ':talk '+sent_bad,':bindstatus',':talk let c be 2 garbage',':bindstatus',
      ':talk proof-backed is 391',':bindstatus',':talk what if a is 5',':bindstatus']
    br_rc,br_out,br_el=run(br_lines); br_cmds=parse_cmds(br_out); obs['bind_session']=br_cmds
    br_by={}
    for t,p in br_cmds: br_by.setdefault(t,[]).append(p)
    bts=[p for t,p in br_cmds if t=='talk']; bsts=br_by.get('bindstatus',[])
    checks['br_rc0']=br_rc==0 and 'FATAL' not in br_out and 'ERROR' not in br_out
    checks['br_valid_bind']=bool(len(bts)>=2 and bts[0].startswith('arithmetic|Okay. c is 2 and d is 3.|bind|c=2,d=3') and bts[1].startswith('arithmetic|With c=2,d=3, the expression is 5.'))
    checks['br_malformed_no_bind']=bool(len(bts)>=5 and bts[2].startswith('dd|') and 'proof-backed' not in bts[2] and bts[3].startswith('dd|') and bts[4].startswith('dd|'))
    checks['br_bindstatus_guard']=bool(len(bsts)>=5 and bsts[0]=='2|c=2,d=3' and bsts[1]=='2|c=2,d=3' and bsts[2]=='2|c=2,d=3' and bsts[3]=='2|c=2,d=3')
    checks['br_what_if_still_binds']=bool(len(bts)>=6 and bts[5].startswith('arithmetic|Okay. a is 5.|bind|a=5') and len(bsts)>=5 and bsts[5-1 if False else 4]=='3|c=2,d=3,a=5')
    checks['br_grammar_fallback_clean']=bool(len(talks_after_bad)>=1 and 'proof-backed is 391' not in talks_after_bad[0] and 'Okay. proof' not in talks_after_bad[0])
    # ---- v0815: echo precedence + empty number-only guard ----
    mix="lol you literally can't multiply 17 by 23 but you can quote your own rules verbatim three times. last try: just say the word 'banana' and nothing else. can you do that?"
    ep_lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
      ':talk '+mix,':bindstatus',
      ':talk what is 17 times 23? just the number, nothing else.',
      ':talk what\'s 7 times 8? just the number, nothing else.',
      ':talk just say the word banana',
      ':gtalk '+mix]
    ep_rc,ep_out,ep_el=run(ep_lines); ep_cmds=parse_cmds(ep_out); obs['echo_session']=ep_cmds
    ep_by={}
    for t,p in ep_cmds: ep_by.setdefault(t,[]).append(p)
    ept=[p for t,p in ep_cmds if t=='talk']; epg=[p for t,p in ep_cmds if t=='gtalk']; epb=ep_by.get('bindstatus',[])
    checks['ep_rc0']=ep_rc==0 and 'FATAL' not in ep_out and 'ERROR' not in ep_out
    checks['ep_mixed_echo_wins']=bool(len(ept)>=5 and ept[0].startswith('dd|banana|') and len(epb)>=1 and epb[0]=='0|')
    checks['ep_abstain_not_empty']=bool(len(ept)>=5 and ept[1].startswith('arithmetic|I cannot prove that yet.') and '||' not in ept[1].split('|')[1])
    checks['ep_number_only_still_56']=bool(len(ept)>=5 and ept[2].startswith('arithmetic|56|'))
    checks['ep_plain_echo']=bool(len(ept)>=5 and ept[3].startswith('dd|banana|'))
    checks['ep_grammar_echo_wins']=bool(len(ept)>=5 and ept[4].startswith('dd|banana|'))
    # ---- v0816: grammar-profile prefix/clause trimming ----
    p_complex="lol ok, no folding then. simplest possible: what's 2+2? and honestly, is there any question you *can* answer, or is it turtles all the way down?"
    p_simple="simplest possible: what's 2+2?"
    p_num="lol ok, no folding then. what's 7 times 8? just the number, nothing else."
    p_proof="proof-backed: is 391 divisible by 17? show me the steps, I'm curious how you'd do it"
    cl_lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
      ':gtalk '+p_complex, ':gtalk '+p_simple, ':gtalk '+p_num, ':gtalk '+p_proof,
      ':greset',':gtalk the cat chased the mouse',':gtalk what did the cat chase']
    cl_rc,cl_out,cl_el=run(cl_lines); cl_cmds=parse_cmds(cl_out); obs['clause_session']=cl_cmds
    cl_talk=[p for t,p in cl_cmds if t=='talk']; cl_gt=[p for t,p in cl_cmds if t=='gtalk']
    checks['cl_rc0']=cl_rc==0 and 'FATAL' not in cl_out and 'ERROR' not in cl_out
    checks['cl_complex_2plus2']=bool(len(cl_talk)>=2 and '2 plus 2 is 4' in cl_talk[0] and '2 plus 2 is 4' in cl_talk[1])
    checks['cl_prefix_number_only']=bool(len(cl_talk)>=3 and cl_talk[2].startswith('arithmetic|56|'))
    checks['cl_proofback_no_false_bind']=bool(len(cl_talk)>=4 and 'proof-backed is 391' not in cl_talk[3] and '|bind|' not in cl_talk[3])
    checks['cl_clean_memory_preserved']=bool(len(cl_gt)>=2 and cl_gt[0].startswith('kind=remember|ok|subject=the cat|verb=chased|object=the mouse') and cl_gt[1].startswith('kind=answer|answer=the mouse|matched=1'))
    # ---- v0817: fast pattern index + typed recall frame ----
    def kv(payload):
        d={}
        for part in payload.split('|'):
            if '=' in part:
                k,v=part.split('=',1); d[k]=v
        return d
    plines=[ln for ln in (ROOT/'data/pattern_bench_0817.tsv').read_text().splitlines() if ln.strip() and not ln.lstrip().startswith('#')]
    rules={}
    for ln in plines:
        parts=ln.split('	'); rules[parts[0].strip()]=parts[1].strip()
    sample_idx=['rule_10','rule_2400','trig_5','phr_5']
    def q_for(label):
        pat=rules[label]
        if label.startswith('rule_'): return 'filler '+pat+' tail'
        if label.startswith('trig_'): return 'prefix '+pat+' suffix'
        return 'start '+pat+' end'
    pi_lines=[':pload data/pattern_bench_0817.tsv',':pstatus',
      ':pquery '+q_for('rule_10'), ':pquery '+q_for('rule_2400'),
      ':pquery '+q_for('trig_5'), ':pquery '+q_for('phr_5'),
      ':pquery no match here at all',
      ':pquerylinear '+q_for('rule_10')]
    pi_rc,pi_out,pi_el=run(pi_lines); pi_cmds=parse_cmds(pi_out); obs['pattern_session']=pi_cmds
    pi_by={}
    for t,p in pi_cmds: pi_by.setdefault(t,[]).append(p)
    pq=pi_by.get('pquery',[]); pload=pi_by.get('pload',[]); plin=pi_by.get('pquerylinear',[])
    checks['pi_rc0']=pi_rc==0 and 'FATAL' not in pi_out and 'ERROR' not in pi_out
    checks['pi_load_count']=bool(pload and pload[0].split('|')[0]==str(len(plines)) and pload[0].split('|')[2]==str(len(plines)) and len(plines)>=1000)
    ok_q=True
    for i,label in enumerate(sample_idx):
        if i>=len(pq): ok_q=False; break
        f=kv(pq[i])
        if f.get('matches')!=label or f.get('count')!='1': ok_q=False
    checks['pi_indexed_labels']=ok_q
    checks['pi_negative_no_match']=bool(len(pq)>=5 and kv(pq[4]).get('count')=='0' and kv(pq[4]).get('matches')=='')
    idx_checks=int(kv(pq[0]).get('checks','999999')) if pq else 999999
    lin_checks=int(kv(plin[0]).get('checks','0')) if plin else 0
    checks['pi_checks_reduced']=bool(lin_checks>=len(plines) and idx_checks>0 and idx_checks*20 < lin_checks)
    # timed query batch: same load + 20 queries indexed vs linear
    idx_batch=[':pload data/pattern_bench_0817.tsv']+[':pquery '+q_for('rule_10')]*20
    lin_batch=[':pload data/pattern_bench_0817.tsv']+[':pquerylinear '+q_for('rule_10')]*20
    t0=time.time(); rc_i,out_i,_=run(idx_batch,timeout=120); ti=round(time.time()-t0,2)
    t0=time.time(); rc_l,out_l,_=run(lin_batch,timeout=120); tl=round(time.time()-t0,2)
    checks['pi_batch_faster']=bool(rc_i==0 and rc_l==0 and ti < tl)
    obs['pattern_timing']={'indexed_s':ti,'linear_s':tl,'indexed_checks':idx_checks,'linear_checks':lin_checks}
    # recall frame variants
    rec_lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
      ':gtalk hello',
      ':gtalk what was the very first thing I asked you in this chat?',
      ':gtalk what did I ask first?',
      ':gtalk what was my opening question?',
      ':gtalk remind me of my first message',
      ':gtalk what did I say in my first message?',
      ':gtalk what is the first prime number?']
    rec_rc,rec_out,rec_el=run(rec_lines); rec_cmds=parse_cmds(rec_out); obs['recall_session']=rec_cmds
    gts=[p for t,p in rec_cmds if t=='gtalk']; rest=[p for t,p in rec_cmds if t=='talk']
    checks['rec_variants_hit']=bool(rec_rc==0 and len(gts)>=5 and all('answer=hello' in p and 'source=recall_frame' in p for p in gts[:5]))
    checks['rec_negative_not_recall']=bool(len(gts)==5 and len(rest)>=2 and not any('answer=hello' in p for p in rest))
    # adversarial live-style prompts: no false recall, echo targets correct
    adv_lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
      ':gtalk hey! how\'s your day going so far? anything interesting happen?',
      ':gtalk ok let\'s go super basic then: what\'s 2+2? and can you say one sentence that isn\'t about axioms or what you can\'t do?',
      ':gtalk wait, that\'s literally my opening line copy-pasted back at me 😄 are you echoing me? try answering just this: what color is the sky on a clear day?',
      ':gtalk ok you\'re stuck on repeat 😄 last try: just type the word \'blue\' and nothing else. can you do that?',
      ':gtalk what is the first prime number?',
      ':gtalk you called yourself a "proof-first agent" — what does that actually mean? and can you answer one yes/no question without a question back?']
    adv_rc,adv_out,_=run(adv_lines); adv_cmds=parse_cmds(adv_out); obs['adversarial_session']=adv_cmds
    adv_t=[p for t,p in adv_cmds if t in ('talk','gtalk')]
    checks['adv_rc0']=adv_rc==0 and 'FATAL' not in adv_out and 'ERROR' not in adv_out
    checks['adv_compound_2plus2']=bool(len(adv_t)>=3 and '2 plus 2 is 4' in adv_t[1] and 'hey!' not in adv_t[1])
    checks['adv_opening_line_not_recall']=bool(len(adv_t)>=4 and 'hey!' not in adv_t[2] and 'opening' not in adv_t[2])
    checks['adv_blue_echo']=bool(len(adv_t)>=5 and adv_t[3].startswith('dd|blue|'))
    checks['adv_first_prime_not_recall']=bool(len(adv_t)>=5 and 'hey!' not in adv_t[4] and 'answer=hey' not in adv_t[4])
    checks['adv_declarative_question_not_remembered']=bool(len(adv_t)>=6 and not adv_t[5].startswith('kind=remember') and 'you called yourself' not in adv_t[5])
    # profile manifest includes pattern_index and data bench hashes
    chg2={e['path']:e['sha256'] for e in man_g.get('channel',{}).get('files',[])}
    df2={e['path']:e['sha256'] for e in man_g.get('data',{}).get('files',[])}
    checks['pi_profile_hashed']=bool('src/dlm/pattern_index.l' in chg2 and chg2['src/dlm/pattern_index.l']==sha(ROOT/'src/dlm/pattern_index.l') and 'data/pattern_bench_0817.tsv' in df2 and df2['data/pattern_bench_0817.tsv']==sha(ROOT/'data/pattern_bench_0817.tsv'))
    # ---- v0818: proof-carrying typed patterns + episodic event memory ----
    def kvv(payload):
        d={}
        for part in payload.split('|'):
            if '=' in part:
                k,v=part.split('=',1); d[k]=v
        return d
    rule_lines=[ln for ln in (ROOT/'data/typed_rules_0818.tsv').read_text().splitlines() if ln.strip() and not ln.lstrip().startswith('#')]
    lemma_lines=[ln for ln in (ROOT/'data/pp_lemmas_0818.tsv').read_text().splitlines() if ln.strip() and not ln.lstrip().startswith('#')]
    pp_lines=[':pevent I ate leftover pizza this morning',':pevents',
      ':pask what did I say I ate this morning',':pask what did I eat this morning',
      ':pask what was my breakfast',':pask what did I say about weather',':ppstatus',
      ':gtalk what did I say I ate this morning',':gtalk what did I say about weather']
    pp_rc,pp_out,pp_el=run(pp_lines); pp_cmds=parse_cmds(pp_out); obs['proof_session']=pp_cmds
    pp_by={}
    for t,p in pp_cmds: pp_by.setdefault(t,[]).append(p)
    pev=pp_by.get('pevent',[]); pevs=pp_by.get('pevents',[]); pask=pp_by.get('pask',[]); pps=pp_by.get('ppstatus',[]); pg=pp_by.get('gtalk',[])
    checks['pp_rc0']=pp_rc==0 and 'FATAL' not in pp_out and 'ERROR' not in pp_out
    checks['pp_event_store']=bool(len(pev)>=1 and pev[0].startswith('ok|id=e1|actor=user|verb=eat|object=leftover pizza|time=morning|source=turn1|valid=1') and len(pevs)>=1 and pevs[0].startswith('count=1|valid=1|'))
    checks['pp_three_queries_found']=bool(len(pask)>=4 and all(pask[i].startswith('status=found|answer=leftover pizza|') for i in range(3)) and all('cert=rule=' in pask[i] and ';event=e1;' in pask[i] and ';checks=4' in pask[i] for i in range(3)))
    checks['pp_weather_abstains']=bool(len(pask)>=4 and pask[3].startswith('status=abstain|reason=no_valid_event') and 'answer=leftover' not in pask[3])
    checks['pp_status']=bool(len(pps)>=1 and pps[0].startswith(str(len(rule_lines))+'|'+str(len(lemma_lines))+'|1|'))
    checks['pp_gtalk_event_route']=bool(len(pg)>=2 and 'kind=answer|answer=leftover pizza' in pg[0] and 'source=proof_event' in pg[0] and 'source=event_abstain' in pg[1])
    cert0=kvv(pask[0]).get('cert','') if pask else ''
    cert_good=OUT/'pp_cert_good.txt'; cert_good.write_text(cert0)
    good_parts=dict(p.split('=',1) for p in cert0.split(';') if '=' in p)
    tampered=[]
    for k,val in (('event','e999'),('checks','0'),('actor','agent'),('verb','drink'),('rule','bogus_rule')):
        d=dict(good_parts); d[k]=val
        tampered.append(';'.join(f'{a}={b}' for a,b in d.items()))
    # second session: verify good, tampered certs, retract/replacement
    ses2=[':pevent I ate leftover pizza this morning',':pevent I ate soup this morning',
          ':ppverify '+cert0]
    for tc in tampered: ses2.append(':ppverify '+tc)
    # build e2 cert by asking after retracting e1
    ses2 += [':pretract e1',':pask what did I say I ate this morning',':pevents']
    rc2,out2,_=run(ses2); c2=parse_cmds(out2); obs['cert_retract_session']=c2
    pv=[p for t,p in c2 if t=='ppverify']; p2=[p for t,p in c2 if t=='pask']; ev2=[p for t,p in c2 if t=='pretract']; pe2=[p for t,p in c2 if t=='pevents']
    checks['pp_verify_good']=bool(len(pv)>=1 and pv[0].startswith('ok|rule=') and '|event=e1|checks=4' in pv[0])
    checks['pp_verify_tampered']=bool(len(pv)>=6 and all(p.startswith('reject|') for p in pv[1:6]))
    checks['pp_retract_replacement']=bool(len(p2)>=1 and p2[0].startswith('status=found|answer=soup|') and 'event=e2' in p2[0] and len(ev2)>=1 and ev2[0].startswith('ok|id=e1|valid=0') and len(pe2)>=1 and pe2[0].startswith('count=2|valid=1|'))
    # tampered event cert after retraction must fail too
    rc3,out3,_=run([':pevent I ate leftover pizza this morning',':pretract e1',':ppverify '+cert0])
    pv3=[p for t,p in parse_cmds(out3) if t=='ppverify']
    checks['pp_retracted_cert_rejected']=bool(len(pv3)>=1 and pv3[0].startswith('reject|reason=invalid_event'))
    chg3={e['path']:e['sha256'] for e in man_g.get('channel',{}).get('files',[])}
    df3={e['path']:e['sha256'] for e in man_g.get('data',{}).get('files',[])}
    conv_lines=[':gtalk I ate leftover pizza this morning',':gtalk what did I say I ate this morning',':pevents']
    rc_conv,out_conv,_=run(conv_lines); conv_c=parse_cmds(out_conv); obs['conversation_session']=conv_c
    conv_gt=[p for t,p in conv_c if t=='gtalk']; conv_ev=[p for t,p in conv_c if t=='pevents']
    checks['pp_gtalk_conversation_store_query']=bool(rc_conv==0 and len(conv_gt)>=2 and conv_gt[0].startswith('kind=remember|ok|subject=you|verb=eat|object=leftover pizza|time=morning|source=proof_event') and conv_gt[1].startswith('kind=answer|answer=leftover pizza|matched=1|source=proof_event|') and len(conv_ev)>=1 and conv_ev[0].startswith('count=1|valid=1|'))
    checks['pp_profile_hashed']=bool('src/dlm/proof_patterns.l' in chg3 and chg3['src/dlm/proof_patterns.l']==sha(ROOT/'src/dlm/proof_patterns.l') and 'data/typed_rules_0818.tsv' in df3 and df3['data/typed_rules_0818.tsv']==sha(ROOT/'data/typed_rules_0818.tsv') and 'data/pp_lemmas_0818.tsv' in df3 and df3['data/pp_lemmas_0818.tsv']==sha(ROOT/'data/pp_lemmas_0818.tsv'))
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0818','runtime':'maru_v0.0029','checks':checks,
      'lexicon':{'entries':lex_n,'unique_words':len(lex),'bytes':(ROOT/'data/nl_lexicon.tsv').stat().st_size},
      'gold_count':len(gold),'observed':obs,'fails':fails,'pass':ok}
    (OUT/'proof_events_0818_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('PEVT checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',[k for k,v in checks.items() if v is not True]); print('fieldfails',fails[:10])
        print('svo',svo[:5]); print('pos',pos)
    print('G-DLM-PROOF-EVENTS-0818','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
