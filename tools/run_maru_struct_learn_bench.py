#!/usr/bin/env python3
"""G-MARU-STRUCT-LEARN: Maru structure learning benchmark (DLM REPL stdin)."""
import json, re, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
TRAIN='data/maru_corpus/train_manifest.txt'
HELD='data/maru_corpus/heldout_manifest.txt'
def run_dlm(lines,timeout=240):
    maru=require_runtime()
    cmd=[maru]+channel_files(root=ROOT)+[str(ROOT/'src/agent/maru_struct_learn_run.l')]
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT))
    return {'rc':p.returncode,'out':(p.stdout or '')+(p.stderr or '')}
def parse_tag(out,tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)]
def fields(body,keys):
    d={}
    for k in keys:
        m=re.search(r'\b'+k+r' (-?\d+)',body)
        if m:d[k]=int(m.group(1))
    return d
def parse_eval(out):
    return [fields(b,['files','forms','seen','correct','baseline','unseen']) for b in parse_tag(out,'msleval')]
def py_tokenize(s):
    toks=[];i=0;n=len(s);delim=set('()[]{}'+"'`,"+';'+'"');ws=set(' \t\n\r')
    while i<n:
        c=s[i]
        if c in ws:i+=1;continue
        if c==';':
            while i<n and s[i]!='\n':i+=1
            continue
        if c=='"':
            i+=1;closed=False
            while i<n and not closed:
                if s[i]=='\\':i+=2
                elif s[i]=='"':closed=True;i+=1
                else:i+=1
            toks.append('"<str>"');continue
        if c=='?':
            st=i;i+=1
            if i<n and s[i]=='\\':i+=2
            elif i<n:i+=1
            toks.append(s[st:i]);continue
        if c in delim:toks.append(c);i+=1;continue
        st=i
        while i<n and s[i] not in ws and s[i] not in delim:i+=1
        if i==st:i+=1
        toks.append(s[st:i])
    return toks
def parse_forms(s):
    toks=py_tokenize(s);i=0;out=[]
    def one():
        nonlocal i
        if i>=len(toks):return None
        t=toks[i];i+=1
        if t=='(':
            a=[]
            while i<len(toks) and toks[i]!=')':
                nd=one()
                if nd is not None:a.append(nd)
            if i<len(toks):i+=1
            return a
        return None if t==')' else t
    while i<len(toks):
        nd=one()
        if nd is not None:out.append(nd)
    return out
def train_form_pairs():
    pairs=set(); heads={}; arity_tot={}; forms=0
    def walk(f):
        nonlocal forms
        if isinstance(f,list) and f:
            h=f[0]
            if isinstance(h,str):
                a=len(f)-1; pairs.add((h,a))
                heads.setdefault(h,{})[a]=heads.get(h,{}).get(a,0)+1
                arity_tot[a]=arity_tot.get(a,0)+1
            for x in f:walk(x)
    for rel in (ROOT/TRAIN).read_text().splitlines():
        if rel.strip():
            for f in parse_forms((ROOT/rel.strip()).read_text(errors='ignore')):walk(f)
    return pairs,heads,arity_tot
def independent_eval(heads,arity_tot):
    best={h:max(d.items(),key=lambda kv:(kv[1],-kv[0]))[0] for h,d in heads.items()}
    gbest=max(arity_tot.items(),key=lambda kv:(kv[1],-kv[0]))[0]
    seen=correct=baseline=forms=unseen=0
    def walk(f):
        nonlocal seen,correct,baseline,forms,unseen
        if isinstance(f,list) and f:
            h=f[0]
            if isinstance(h,str):
                forms+=1;a=len(f)-1
                if h in best:
                    seen+=1
                    if a==best[h]:correct+=1
                    if a==gbest:baseline+=1
                else:unseen+=1
            for x in f:walk(x)
    for rel in (ROOT/HELD).read_text().splitlines():
        if rel.strip():
            for f in parse_forms((ROOT/rel.strip()).read_text(errors='ignore')):walk(f)
    return {'forms':forms,'seen':seen,'correct':correct,'baseline':baseline,'unseen':unseen,'global_best':gbest}
def struct_valid(form,pairs):
    if not isinstance(form,list):return True
    if len(form)==0:return True
    h=form[0]
    if not isinstance(h,str):return False
    if (h,len(form)-1) not in pairs:return False
    return all(struct_valid(x,pairs) for x in form[1:])
def occurs(seq,toks):
    L=len(seq)
    if L==0:return True
    for i in range(0,len(toks)-L+1):
        if toks[i:i+L]==seq:return True
    return False
def main():
    OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
    for p in ['out/msl_generated.l','out/msl_gen_before.l','out/msl_model_state.l',
              'out/msl_retracted_state.l','out/msl_after_reset.l','out/msl_baseline_mll.l']:
        q=ROOT/p
        if q.exists():q.unlink()
    before=run_dlm([':mslstatus',f':msleval {HELD}',':mslgen 3 out/msl_gen_before.l'])
    learned=run_dlm([':mslreset',f':mslingest {TRAIN}',f':msleval {HELD}',
                     ':mslgen 10 out/msl_generated.l',':save out/msl_model_state.l',':mslstatus'])
    load=run_dlm([':load out/msl_model_state.l',f':msleval {HELD}',':mslstatus'])
    retract=run_dlm([':mslreset',f':mslingest {TRAIN}',f':msleval {HELD}',
                     ':mslretract emit',f':msleval {HELD}',':save out/msl_retracted_state.l'])
    relload=run_dlm([':load out/msl_retracted_state.l',f':msleval {HELD}'])
    reset=run_dlm([':mslreset',f':msleval {HELD}',':mslgen 2 out/msl_after_reset.l'])
    baseline_dlm=run_dlm([':mllreset',f':mllingest {TRAIN}',':mllgen 5 out/msl_baseline_mll.l'])
    for name,r in [('before',before),('learned',learned),('load',load),('retract',retract),
                   ('relload',relload),('reset',reset),('baseline',baseline_dlm)]:
        (OUT/f'msl_{name}_raw.txt').write_text(r['out'])
    le=parse_eval(learned['out'])[0]
    ld=parse_eval(load['out'])[0]
    rv=parse_eval(retract['out'])
    rl=parse_eval(relload['out'])[0]
    be=parse_eval(before['out'])[0]
    rs=parse_eval(reset['out'])[0]
    ing=fields(parse_tag(learned['out'],'mslingest')[0],['files','forms','topforms','heads','defs','templates','atoms'])
    st=fields(parse_tag(learned['out'],'mslstatus')[0],['files','forms','heads','defs','templates','atoms'])
    ldst=fields(parse_tag(load['out'],'mslstatus')[0],['files','forms','heads','defs','templates','atoms'])
    gen_b=parse_tag(before['out'],'mslgen')[0]
    gen_before_ok=('status abstain' in gen_b and 'no-model' in gen_b)
    reset_gen=parse_tag(reset['out'],'mslgen')[0]
    reset_gen_ok=('status abstain' in reset_gen and 'no-model' in reset_gen)
    gen_learned=parse_tag(learned['out'],'mslgen')[0]
    gen_count=int(re.search(r'count (\d+)',gen_learned).group(1)) if re.search(r'count (\d+)',gen_learned) else 0
    gen_ok=('status ok' in gen_learned and gen_count>=10)
    retr=parse_tag(retract['out'],'mslretract')[0]
    retr_ok=('status retracted' in retr)
    # fresh Maru parse of generated forms
    def fresh_forms(path,oracle):
        maru=require_runtime()
        p=subprocess.run([maru]+channel_files(root=ROOT)+[str(path),str(ROOT/oracle)],
                         capture_output=True,text=True,timeout=120,cwd=str(ROOT))
        out=(p.stdout or '')+(p.stderr or '')
        return p.returncode,out
    gen_rc,gen_out=fresh_forms(ROOT/'out/msl_generated.l','src/agent/msl_generated_oracle_run.l')
    parsed_forms=[m.group(1).strip() for m in re.finditer(r'@@MSL-GEN (.*?)@@',gen_out)]
    base_rc,base_out=fresh_forms(ROOT/'out/msl_baseline_mll.l','src/agent/mll_generated_oracle_run.l')
    base_forms=[m.group(1).strip() for m in re.finditer(r'@@MLL-GEN (.*?)@@',base_out)]
    pairs,heads,arity_tot=train_form_pairs()
    ind=independent_eval(heads,arity_tot)
    def parse_one_form(s):
        fs=parse_forms(s)
        return fs[0] if fs else None
    gen_parsed=[parse_one_form(x) for x in parsed_forms]
    gen_struct_ok=sum(1 for f in gen_parsed if f is not None and struct_valid(f,pairs))
    base_parsed=[parse_one_form(x) for x in base_forms]
    base_struct_ok=sum(1 for f in base_parsed if f is not None and struct_valid(f,pairs))
    # novelty vs train tokens
    train_tokens=[]
    for rel in (ROOT/TRAIN).read_text().splitlines():
        if rel.strip():train_tokens.extend(py_tokenize((ROOT/rel.strip()).read_text(errors='ignore')))
    gen_novel=sum(1 for f in parsed_forms if not occurs(py_tokenize(f),train_tokens))
    checks={
      'all_rc0':all(r['rc']==0 for r in (before,learned,load,retract,relload,reset,baseline_dlm)),
      'before_abstains':gen_before_ok and be.get('seen')==0,
      'learned_ingest':ing.get('files')==14 and ing.get('forms',0)>=100 and ing.get('heads',0)>=100 and ing.get('defs',0)>=30 and ing.get('templates',0)>=50 and ing.get('atoms',0)>=100,
      'eval_matches_independent':all(le.get(k)==ind.get(k) for k in ('forms','seen','correct','baseline','unseen')),
      'eval_beats_baseline':le.get('correct',0)>le.get('baseline',0) and le.get('seen',0)>0,
      'persistence_eval_parity':all(ld.get(k)==le.get(k) for k in ('files','forms','seen','correct','baseline','unseen')),
      'persistence_status_parity':all(ldst.get(k)==st.get(k) for k in ('files','forms','heads','defs','templates','atoms')),
      'retraction_changes_eval':rv[0]['seen']>rv[1]['seen'] and rv[1]['unseen']>rv[0]['unseen'],
      'retraction_persists':all(rl.get(k)==rv[1].get(k) for k in ('files','forms','seen','correct','baseline','unseen')),
      'reset_abstains':rs.get('seen')==0 and reset_gen_ok,
      'generation_ok':gen_ok,
      'fresh_parse_all':gen_rc==0 and len(parsed_forms)==gen_count and gen_count>0,
      'struct_valid_all':gen_struct_ok==gen_count and gen_count>0,
      'struct_beats_v0620_baseline':base_rc==0 and len(base_forms)>=5 and gen_struct_ok>base_struct_ok,
      'novel_generated':gen_novel>=gen_count-2 and gen_count>0,
    }
    ok=all(checks.values())
    res={'ingest':ing,'status':st,'eval':le,'independent':ind,'load_eval':ld,
         'retract_evals':rv,'retract_reload':rl,'reset_eval':rs,
         'generated_forms':parsed_forms,'gen_struct_ok':gen_struct_ok,
         'baseline_forms':base_forms,'baseline_struct_ok':base_struct_ok,
         'gen_novel':gen_novel,'checks':checks,'pass':ok}
    (OUT/'maru_struct_learn_bench.json').write_text(json.dumps(res,indent=2))
    print('MSL eval',le,'indep',ind)
    print('MSL generated',gen_count,'parsed',len(parsed_forms),'struct_ok',gen_struct_ok,'baseline_struct',base_struct_ok,'novel',gen_novel)
    print('MSL retract',rv,'load',rl)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-MARU-STRUCT-LEARN','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
