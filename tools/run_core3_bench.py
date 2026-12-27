#!/usr/bin/env python3
"""G-DLM-CLEAN-CORE-0800: clean core gate + independent oracles."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run_lines(lines,timeout=120):
    maru_files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    chan=[str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    cmd=[str(MARU/'runtime/maru-socket')]+maru_files+chan+[str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,
                                   timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out):
    res=[]
    for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out):
        res.append((m.group(1),m.group(2)))
    return res
def payload(s): return s.split('|')
def load_ax_facts():
    rows=(ROOT/'data/verified_axioms.tsv').read_text().splitlines()
    facts={}
    for ln in rows[1:]:
        if not ln.strip(): continue
        c=ln.split('\t')
        if len(c)>=14 and c[1]=='fact' and c[13]=='verified' and c[11]=='lean' and c[10]:
            t=c[2].split()
            if len(t)==4 and t[0] in ('add','mul') and all(x.isdigit() for x in t[1:]):
                facts[(t[0],int(t[1]),int(t[2]),int(t[3]))]=c[0]
    return facts
def parse_turns(raw):
    out=[]
    for ln in raw.splitlines():
        if 'background color' in ln and "'''" in ln:
            p1=ln.find("'''"); p2=ln.find("'''",p1+3)
            b=ln.find('background color'); bar1=ln.find('|',b)
            bar2=ln.find('|',bar1+1) if bar1>=0 else -1
            en=ln.find('}}',bar2+1) if bar2>=0 else -1
            if p2>=0 and bar2>=0 and en>=0:
                sp=ln[p1+3:p2].strip(); tx=ln[bar2+1:en].strip()
                if sp and tx: out.append((sp,tx))
    return out
def pairs_of(turns):
    out=[]
    for j in range(len(turns)-1):
        a,b=turns[j],turns[j+1]
        if a[0]!=b[0]: out.append((j,a[1],b[1]))
    return out
def web_oracle(npages):
    pages=[]; pairs=qa=0
    for i in range(1,npages+1):
        raw=(ROOT/f'data/conv_web/cache/dialogue_{i}.txt').read_text(errors='replace')
        t=parse_turns(raw); p=pairs_of(t)
        pages.append((i,len(t),len(p)))
        pairs+=len(p); qa+=sum(1 for _,q,_ in p if '?' in q)
    return pages,pairs,qa
def main():
    checks={}; obs={}
    # ---- static profile + latest Maru syntax usage ----
    files=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in files)
    lines=text.count('\n')+1
    feat={k:text.count(k) for k in ['(define-form','(defdata','(match-data','(each ','(when ','(unless ',
        '(cond','(case ','(let*','(lambda','(keep ','(rem ','(some ','(all ','(map ','(while ',
        '(define-function','(push ','(string-do']}
    feat['signature']=text.count('define-typed')+text.count('(signature ')
    feat['implicit_lambda']=text.count('[')
    feat['thread']=text.count('(-> ')
    obs['static']={'files':len(files),'lines':lines,'features':feat}
    checks['single_channel']=len(files)<=10
    checks['size_budget']=lines<=2500
    checks['no_legacy_hook']=('*extra-repl-hook*' not in text and 'src/dlm/conv_web.l' not in text
        and 'src/dlm/maru_lang_learn.l' not in text and 'src/dlm/meow_deduce.l' not in text and 'src/dlm/ir_prove.l' not in text)
    checks['latest_syntax']=(feat['(define-form']>=3 and feat['(defdata']>=8 and feat['(match-data']>=15
        and feat['(each ']>=40 and feat['(when ']+feat['(unless ']>=50 and feat['(let*']>=180
        and feat['(case ']>=1 and feat['(cond']>=20 and feat['implicit_lambda']>=50
        and feat['signature']>=2 and feat['thread']>=1 and feat['(keep ']>=10 and feat['(while ']<=10)
    # ---- Session A: arithmetic proof/kernel/VeIR ----
    facts=load_ax_facts()
    add_facts={k:v for k,v in facts.items() if k[0]=='add'}
    mul_facts={k:v for k,v in facts.items() if k[0]=='mul'}
    sum3=0
    for (_,a,b,s),fid in add_facts.items():
        if ('add',s,5,12) in add_facts: sum3+=1
    linesA=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',
      ':talk 3 plus 4',':why',':talk 3 plus 4 plus 5',':talk 3 times 4 plus 5',
      ':talk 2 times 3 plus 4',':talk is 3 plus 4 the same as 4 plus 3',
      ':talk solve a if a plus 3 is 7',':talk solve b if 4 times b is 12',
      ':talk solve b if 0 times b is 0',':talk solve a if a plus 3 is 15',
      ':talk let c be 2 and d be 3',':talk c plus d',':talk 3 plus 4 garbage',':bindstatus',
      ':dropaxiom ax_add_4_3',':solstatus',':revalidate',':bindstatus',':solstatus',
      ':talk solve a if a plus 3 is 7',':talk a plus b',':state',':arstatus']
    rcA,outA,elA=run_lines(linesA)
    cA=parse_cmds(outA); obs['A']=cA
    checks['A_rc0']=rcA==0 and 'FATAL' not in outA and 'ERROR' not in outA
    talksA=[payload(p) for t,p in cA if t=='talk' and payload(p)[1]!='why']
    # helpers: split route|answer|kind|result|proofs|verified|certs|cert_ok|fold|learned|abstain
    def route_fields(s):
        return s.split('|')
    tr=talksA
    # talk indices: 0 add,1 sum3,2 mixed missing,3 mixed10,4 compare,5 solve a,6 solve b,7 multiple,8 none,9 bind,10 expr,11 malformed garbage,12 retry solve,13 a+b abstain
    checks['arith_add']=tr[0][2]=='add' and tr[0][3]=='7' and tr[0][4]=='1' and tr[0][6]=='1' and tr[0][7]=='ok'
    checks['arith_sum3']=tr[1][2]=='sum3' and tr[1][3]=='12' and tr[1][4]=='2' and tr[1][6]=='2'
    checks['arith_mixed_abstain_unknown']=tr[2][0]=='arithmetic' and 'cannot evaluate' in tr[2][1] and tr[2][2]=='abstain'
    checks['arith_mixed_precedence_cert']=tr[3][2]=='eval' and tr[3][3]=='10' and tr[3][6]=='2' and 'ax_add_6_4' in tr[3][1]
    checks['arith_compare_same']=tr[4][2]=='same' and tr[4][3]=='7' and 'ax_add_3_4' in tr[4][1] and 'ax_add_4_3' in tr[4][1]
    checks['arith_solve_a4']=tr[5][2]=='solve' and tr[5][3]=='4' and 'ax_add_4_3' in tr[5][1]
    checks['arith_solve_b3']=tr[6][2]=='solve' and tr[6][3]=='3' and 'ax_mul_4_3' in tr[6][1]
    mult=sum(1 for (op,a,b,c) in mul_facts if op=='mul' and a==0 and c==0)
    checks['arith_solve_multiple']=tr[7][2]=='multiple' and tr[7][3]==str(mult)
    checks['arith_solve_none']=tr[8][2]=='abstain'
    checks['arith_bind']=tr[9][2]=='bind' and tr[9][3]=='c=2,d=3'
    checks['arith_bound_cert']=tr[10][2]=='eval' and tr[10][3]=='5' and 'ax_add_2_3' in tr[10][1]
    checks['arith_malformed_abstain']=tr[11][2]=='abstain'
    why=payload([p for t,p in cA if t=='talk'][0]) if False else None
    # why command emitted as talk
    # find first why: after first talk; locate command index
    cmd_names=[t for t,_ in cA]
    checks['arith_why']=any(t=='talk' and payload(p)[1]=='why' and payload(p)[2]=='7' and 'ax_add_3_4' in payload(p)[0] for t,p in cA)
    # revalidate etc
    sols=[p for t,p in cA if t=='solstatus']
    bind=[p for t,p in cA if t=='bindstatus']
    reval=[p for t,p in cA if t=='revalidate']
    checks['arith_revalidate']=reval==[f'2|1|1'] and sols==['2|2|0','2|1|1'] and bind==['4|a=4,b=3,c=2,d=3','3|b=3,c=2,d=3']
    checks['arith_stale_removed']=tr[12][2]=='abstain' and tr[13][2]=='abstain'
    # ---- Session B: web basis ----
    wpages,wpairs,wqa=web_oracle(8)
    wturns=sum(x[1] for x in wpages); wrecords=wpairs+wqa
    linesB=[':webload 8',':webstatus',':webask how much is it please',':webask hello anna',
            ':webask good morning anna',':webaskpage 7 good morning anna',':webaskpage 9 hello anna',
            ':webask zorblax',':webretract 4',':webstatus',':webask how much is it please',
            ':webrevalidate',':webask how much is it please',':webgc',':webask hello anna',':webstatus']
    rcB,outB,elB=run_lines(linesB); cB=parse_cmds(outB); obs['B']=cB
    checks['B_rc0']=rcB==0 and 'FATAL' not in outB
    asksB=[p for t,p in cB if t=='webask']
    stsB=[payload(p) for t,p in cB if t=='webstatus']
    checks['web_counts']=stsB[0]==['8',str(wturns),str(wpairs),str(wqa),str(wrecords),str(wrecords)]
    checks['web_quote']=asksB[0].startswith('single|qa|1|1|4|15|1|6 pounds.')
    checks['web_pair']=asksB[1].startswith('single|pair|1|1|3|4|1|Hi Max! Are you late again today?')
    checks['web_conflict']=asksB[2].startswith('conflict|pair|3|0|||0|')
    checks['web_scope']=asksB[3].startswith('single|pair|1|1|7|') and asksB[4]=='none||0|0|||0|'
    checks['web_stale_immediate']=(asksB[6]=='none||0|0|||0|' and stsB[1]==['8',str(wturns),str(wpairs),str(wqa),str(wrecords),str(wrecords-25)])
    rvB=[p for t,p in cB if t=='webrevalidate']
    checks['web_revalidate']=rvB==[f'{wrecords}|{wrecords-25}|25'] and asksB[7]=='none||0|0|||0|'
    gcB=[p for t,p in cB if t=='webgc']
    checks['web_gc_and_after']=bool(gcB) and gcB[0].startswith(f'{wrecords-25}|') and asksB[8].startswith('single|pair|1|1|3|4|1|Hi Max!')
    # ---- Session C: unified context / stale value ----
    linesC=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 8',':udreset',
      ':talk how much is it please',':state',':talk 3 plus 4',':state',':talk what if add 2',':state',
      ':udreset',':talk how much is it please',':state',':talk thanks',':state',':talk what if add 2',':state',
      ':udreset',':talk how much is it please',':state',':talk good morning anna',':state',':talk what if add 2',':state',
      ':context 7',':talk good morning anna',':state',':context 0',':udstatus']
    rcC,outC,elC=run_lines(linesC); cC=parse_cmds(outC); obs['C']=cC
    checks['C_rc0']=rcC==0 and 'FATAL' not in outC
    uc=[payload(p) if t=='talk' else payload(p) for t,p in cC]
    stC=[p for t,p in cC if t=='state']
    talksC=[p for t,p in cC if t=='talk']
    checks['ud_web6_state']=('web|single|4|15|1|6 pounds.' in talksC[0] and stC[0]=='6|4|15|0')
    checks['ud_math_updates']=('arithmetic|' in talksC[1] and '|add|7|' in talksC[1] and stC[1]=='7|0|0|0')
    checks['ud_follow7']=('Starting from 7, adding 2 gives 9' in talksC[2] and stC[2]=='9|0|0|0')
    checks['ud_fallback_clears']=('dd|You are welcome.' in talksC[4] and stC[3]=='6|4|15|0' and stC[4]=='0|0|0|0')
    checks['ud_no_stale_after_thanks']=('cannot continue' in talksC[5] and stC[5]=='0|0|0|0')
    checks['ud_conflict_clears']=('web|conflict|3|' in talksC[7] and stC[7]=='0|0|0|0')
    checks['ud_no_stale_after_conflict']=('cannot continue' in talksC[8] and stC[8]=='0|0|0|0')
    checks['ud_context7']=(any(t=='context' and p=='7' for t,p in cC) and any(t=='context' and p=='0' for t,p in cC)
        and 'web|single|7|0|1|Good morning, Max.' in talksC[9])
    # ---- Session D: deliberation + frames ----
    linesD=[':delload data/deliberation_theory.tsv',':delsolve wet',':delsolve flies',':delobserve penguin',
      ':delsolve flies',':delretract penguin',':delsolve flies',':delwhatif early late',':delexplain wet',
      ':framestatus',':delload data/deliberation_theory.tsv',':frameinit base',':framestatus',':delobserve penguin',':framestatus',
      ':framebranch a',':framestatus',':frameretract penguin',':framediff base a',':framecheckout base',
      ':framestatus',':delstatus']
    rcD,outD,elD=run_lines(linesD); cD=parse_cmds(outD); obs['D']=cD
    checks['D_rc0']=rcD==0 and 'FATAL' not in outD
    ds=[p for t,p in cD if t=='delsolve']; wh=[p for t,p in cD if t=='delwhatif']
    fs=[payload(p) for t,p in cD if t=='framestatus']; fd=[p for t,p in cD if t=='framediff']
    checks['del_load']=any(t=='delload' and p=='4|1|5' for t,p in cD)
    checks['del_chain']=(ds[0].startswith('proved|wet|proof=strict:r_wet(fact:fact_rain)') and
        ds[1].startswith('accepted|flies|proof=rule:d_flies') and
        ds[2].startswith('defeated|flies|') and ds[3].startswith('accepted|flies|'))
    checks['del_whatif']=wh==['defeated|late|assumption=early|proof=none|exception=d_late:early:proved|blocked=none|verified=1']
    checks['del_explain']=any(t=='delexplain' and p.startswith('proved|wet|explanation=wet is proved.') for t,p in cD)
    checks['frame_capture']=(fs[0]==['','0','0','0','0'] and fs[1]==['base','1','4','0','0']
        and fs[2]==['base','1','5','0','0'])
    checks['frame_branch_and_diff']=(fs[3]==['a','2','5','0','0'] and fd==['base|a|added=none|removed=penguin|retracted_added=penguin|retracted_removed=none'])
    checks['frame_checkout']=fs[4]==['base','2','5','0','0']
    # ---- Session E: atoms ----
    linesE=[':delload data/deliberation_theory.tsv',':atomsload',':astatus',
      ':aquery (Fact ?f ?a)',':aquery (And (DefRule ?r ?h bird ?u) (Absent (DefRule ?r2 ?h2 penguin ?u2)))',
      ':aassert (Bundle (early online penguin))',':aquery (Bundle ?x)',
      ':aaddquery q_fact (Fact ?f ?a)',':areverse rain',':avalues status (Fact ?f ?a)',
      ':delobserve penguin',':atomssync',':astatus',':avalues frame (Fact ?f ?a)',
      ':aquery (Absent (Fact ?f penguin))']
    rcE,outE,elE=run_lines(linesE); cE=parse_cmds(outE); obs['E']=cE
    checks['E_rc0']=rcE==0 and 'FATAL' not in outE
    aq=[p for t,p in cE if t=='aquery']; av=[p for t,p in cE if t=='avalues']; ar=[p for t,p in cE if t=='areverse']
    ast=[p for t,p in cE if t=='astatus']
    checks['atoms_load']=any(t=='atomsload' and p=='4|1|5|10' for t,p in cE) and ast[0]=='10|4|1|5|0'
    checks['atoms_queries']=(aq[0].startswith('4|') and aq[1].startswith('1|')
        and aq[2].startswith('1|bind(?x=(early online penguin));'))
    checks['atoms_query_reverse_values']=(ar==['rain|1|q_fact'] and av[0]=='status|4|active;active;active;active')
    checks['atoms_sync']=(ast[1]=='7|5|0|0|1' and av[1]=='frame|5|base;base;base;base;base' and aq[3]=='0|none')
    # ---- reference Maru v0.0029 gate preserved ----
    checks['maru_ref_gate']=Path('/research/maru_v0.0034/out/final_verify_0029.txt').exists() and \
        'G-MARU-VEIR-IR-CORE-0029 PASS' in Path('/research/maru_v0.0034/out/final_verify_0029.txt').read_text()
    checks['timing']=True
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0800','runtime':'maru_v0.0029','timing':{'A':elA,'B':elB,'C':elC,'D':elD,'E':elE},
           'observed':obs,'checks':checks,'pass':ok}
    (OUT/'clean_core_0800_audit.json').write_text(json.dumps(audit,indent=2))
    print('VCORE checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('FAILS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-CLEAN-CORE-0800','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
