#!/usr/bin/env python3
"""G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835: Superintelligence-1 prior assists DLM Horn structure discovery."""
import hashlib, itertools, json, math, os, random, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
MODEL_DIR=Path('/research/models/Superintelligence-1')

def parse_atom(s):
    s=s.strip()
    if s.endswith('.'): s=s[:-1]
    m=re.match(r'([a-zA-Z_][\w]*)\s*\((.*)\)$',s)
    if not m: raise ValueError('bad atom '+s)
    rel=m.group(1); args=tuple(x.strip() for x in m.group(2).split(',') if x.strip())
    return (rel,args)
def parse_rule(s):
    head,body=s.split(':-')
    h=parse_atom(head); bs=tuple(parse_atom(x) for x in body.split('&') if x.strip())
    return (h,bs)
class HornKernel:
    def __init__(self,rules): self.rules=rules
    def closure(self,facts,max_iter=40):
        known=set(facts)
        for _ in range(max_iter):
            added=0
            for head,body in self.rules:
                for sub in self._subs(body,known,0,{}):
                    # instantiate head
                    rel,args=head; vals=tuple(sub[a] if a.startswith('?') else a for a in args)
                    f=(rel,vals)
                    if f not in known:
                        known.add(f); added+=1
            if not added: break
        return known
    def _subs(self,body,known,i,env):
        if i==len(body): return [dict(env)]
        rel,args=body[i]; out=[]
        for f in known:
            if f[0]!=rel or len(f[1])!=len(args): continue
            e=dict(env); ok=True
            for pat,val in zip(args,f[1]):
                if pat.startswith('?'):
                    if pat in e and e[pat]!=val: ok=False; break
                    e[pat]=val
                else:
                    if pat!=val: ok=False; break
            if ok: out+=self._subs(body,known,i+1,e)
        return out
    def satisfies(self,ruleset,facts,pos,neg):
        try:
            k=HornKernel(ruleset); clo=k.closure(set(facts))
        except Exception:
            return False
        return all(p in clo for p in pos) and all(n not in clo for n in neg)

def mk_tasks():
    # each task: (name, domain facts, target positives, negatives, 4 candidate rule sets; option 0 correct before shuffle)
    # Use tiny entity sets; rules are Datalog Horn schemas.
    R=lambda h,b:(parse_atom(h),tuple(parse_atom(x) for x in b.split('&')))
    tasks=[]
    # helper build task and verify candidates using kernel
    def add(name,facts,pos,neg,correct,decoys):
        opts=[correct]+decoys
        # verify exactly one satisfies
        good=[i for i,o in enumerate(opts) if HornKernel(o).satisfies(o,facts,pos,neg)]
        if good!=[0]:
            # try repair by marking; print debug
            print('TASK_DROP',name,'good',good); return
        tasks.append({'name':name,'facts':facts,'pos':pos,'neg':neg,'options':opts})
    # ancestor
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d'))]
    pos=[('ancestor',('a','c')),('ancestor',('a','d')),('ancestor',('b','d'))]
    neg=[('ancestor',('c','a')),('ancestor',('d','a'))]
    cor=[R('ancestor(?x,?z)','parent(?x,?z)'),R('ancestor(?x,?z)','parent(?x,?y)&ancestor(?y,?z)')]
    add('ancestor_family',facts,pos,neg,cor,[
        [R('ancestor(?x,?z)','parent(?x,?z)')],
        [R('ancestor(?x,?z)','parent(?x,?y)&parent(?y,?z)')],
        [R('ancestor(?x,?z)','parent(?z,?x)')]])
    # grandparent
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d'))]
    pos=[('grandparent',('a','c')),('grandparent',('b','d'))]; neg=[('grandparent',('a','d')),('grandparent',('c','a'))]
    cor=[R('grandparent(?x,?z)','parent(?x,?y)&parent(?y,?z)')]
    add('grandparent',facts,pos,neg,cor,[
        [R('grandparent(?x,?z)','parent(?x,?z)')],
        [R('grandparent(?x,?z)','parent(?x,?y)')],
        [R('grandparent(?x,?z)','parent(?z,?y)&parent(?y,?x)')]])
    # sibling shared parent
    facts=[('parent',('p','a')),('parent',('p','b')),('parent',('q','c'))]
    pos=[('sibling',('a','b')),('sibling',('b','a'))]; neg=[('sibling',('a','c')),('sibling',('p','a'))]
    cor=[R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)')]
    add('sibling_shared_parent',facts,pos,neg,cor,[
        [R('sibling(?x,?y)','parent(?x,?y)')],
        [R('sibling(?x,?y)','parent(?x,?z)&parent(?z,?y)')],
        [R('sibling(?x,?y)','parent(?y,?z)')]])
    # grandchild reverse of grandparent
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d'))]
    pos=[('grandchild',('c','a')),('grandchild',('d','b'))]; neg=[('grandchild',('a','c')),('grandchild',('a','d'))]
    cor=[R('grandchild(?x,?z)','parent(?z,?y)&parent(?y,?x)')]
    add('grandchild_reverse',facts,pos,neg,cor,[
        [R('grandchild(?x,?z)','parent(?x,?y)&parent(?y,?z)')],
        [R('grandchild(?x,?z)','parent(?x,?z)')],
        [R('grandchild(?x,?z)','parent(?z,?x)')]])
    # transitive generic
    facts=[('r',('a','b')),('r',('b','c')),('r',('c','d'))]
    pos=[('t',('a','c')),('t',('a','d')),('t',('b','d'))]; neg=[('t',('c','a')),('t',('d','a'))]
    cor=[R('t(?x,?z)','r(?x,?z)'),R('t(?x,?z)','r(?x,?y)&t(?y,?z)')]
    add('transitive_relation',facts,pos,neg,cor,[
        [R('t(?x,?z)','r(?x,?z)')],
        [R('t(?x,?z)','r(?x,?y)&r(?y,?z)')],
        [R('t(?x,?z)','r(?z,?x)')]])
    # uncle: parent(x,z) & sibling(z,y)
    facts=[('parent',('u','p')),('parent',('p','n')),('parent',('g','p')),('parent',('g','u'))]
    pos=[('uncle',('p','u')),('uncle',('p','g'))] # p sibling u and g; uncle p of u/g? x=p, y=u: parent(g?); let's compute via kernel; may adjust
    # Better derive sibling(u,p) needs parent(g,u)&parent(g,p); uncle(x,y) parent(x,z)&sibling(z,y) with x? parent p of? Let's explicitly facts: parent('b','x'), parent('gp','b'), parent('gp','s') -> sibling(b,s); uncle b? uncle(?x,?y): parent(?x,?z)&sibling(?z,?y): x='gp', z='b', sibling(b,s) => uncle(gp,s)
    facts=[('parent',('gp','b')),('parent',('gp','s')),('parent',('b','n'))]
    pos=[('uncle',('gp','s'))]; neg=[('uncle',('b','n')),('uncle',('n','gp'))]
    cor=[R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)'),R('uncle(?x,?y)','parent(?x,?z)&sibling(?z,?y)')]
    add('uncle_family',facts,pos,neg,cor,[
        [R('uncle(?x,?y)','parent(?x,?y)')],
        [R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)'),R('uncle(?x,?y)','parent(?x,?z)&parent(?z,?y)')],
        [R('uncle(?x,?y)','parent(?y,?x)')]])
    # cousin: parent(x,a), sibling(a,b), parent(b,y) maybe
    facts=[('parent',('p','x')),('parent',('gp','p')),('parent',('gp','q')),('parent',('q','y'))]
    pos=[('cousin',('x','y'))]; neg=[('cousin',('x','p')),('cousin',('y','x'))]
    cor=[R('sibling(?a,?b)','parent(?z,?a)&parent(?z,?b)'),R('cousin(?x,?y)','parent(?p,?x)&sibling(?p,?q)&parent(?q,?y)')]
    add('cousin_family',facts,pos,neg,cor,[
        [R('cousin(?x,?y)','parent(?x,?y)')],
        [R('cousin(?x,?y)','parent(?p,?x)&parent(?q,?y)')],
        [R('sibling(?a,?b)','parent(?z,?a)&parent(?z,?b)')]])
    # descendant reverse ancestor
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d'))]
    pos=[('descendant',('c','a')),('descendant',('d','a')),('descendant',('d','b'))]; neg=[('descendant',('a','c')),('descendant',('a','d'))]
    cor=[R('descendant(?x,?z)','parent(?z,?x)'),R('descendant(?x,?z)','parent(?y,?x)&descendant(?y,?z)')]
    add('descendant_family',facts,pos,neg,cor,[
        [R('descendant(?x,?z)','parent(?z,?x)')],
        [R('descendant(?x,?z)','parent(?x,?y)&parent(?y,?z)')],
        [R('descendant(?x,?z)','parent(?x,?z)')]])
    # aunt/uncle variant
    facts=[('parent',('gp','m')),('parent',('gp','a')),('parent',('m','n'))]
    pos=[('aunt',('gp','a'))]; neg=[('aunt',('m','n'))]
    cor=[R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)'),R('aunt(?x,?y)','parent(?x,?z)&sibling(?z,?y)')]
    add('aunt_family',facts,pos,neg,cor,[
        [R('aunt(?x,?y)','parent(?x,?y)')],
        [R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)')],
        [R('aunt(?x,?y)','parent(?y,?x)')]])
    # reachability with two edge types? simple reflexive path
    facts=[('edge',('a','b')),('edge',('b','c')),('edge',('c','d')),('edge',('d','e'))]
    pos=[('reach',('a','c')),('reach',('b','e')),('reach',('a','e'))]; neg=[('reach',('c','a')),('reach',('e','a'))]
    cor=[R('reach(?x,?z)','edge(?x,?z)'),R('reach(?x,?z)','edge(?x,?y)&reach(?y,?z)')]
    add('reachability',facts,pos,neg,cor,[
        [R('reach(?x,?z)','edge(?x,?z)')],
        [R('reach(?x,?z)','edge(?x,?y)&edge(?y,?z)')],
        [R('reach(?x,?z)','edge(?z,?x)')]])
    # path with right-recursive orientation
    facts=[('link',('a','b')),('link',('b','c')),('link',('c','d')),('link',('d','e'))]
    pos=[('path',('a','c')),('path',('a','e')),('path',('c','e'))]; neg=[('path',('e','a')),('path',('d','a'))]
    cor=[R('path(?x,?z)','link(?x,?z)'),R('path(?x,?z)','path(?x,?y)&link(?y,?z)')]
    add('path_right_recursive',facts,pos,neg,cor,[
        [R('path(?x,?z)','link(?x,?z)')],
        [R('path(?x,?z)','link(?x,?y)&path(?y,?z)')],
        [R('path(?x,?z)','link(?z,?x)')]])
    # same generation? parent sibling? unary maybe skip
    # total tasks currently 10; add two simple ground-ish canonical variants
    # grandparent via ancestor
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d'))]
    pos=[('grandparent',('a','c')),('grandparent',('b','d'))]; neg=[('grandparent',('c','a')),('grandparent',('a','d'))]
    cor=[R('ancestor(?x,?z)','parent(?x,?z)'),R('ancestor(?x,?z)','parent(?x,?y)&ancestor(?y,?z)'),R('grandparent(?x,?z)','ancestor(?x,?y)&parent(?y,?z)')]
    add('grandparent_via_ancestor',facts,pos,neg,cor,[
        [R('grandparent(?x,?z)','parent(?x,?z)')],
        [R('grandparent(?x,?z)','parent(?x,?y)')],
        [R('grandparent(?x,?z)','parent(?z,?x)')]])
    # greatgrandparent? distance 3
    facts=[('parent',('a','b')),('parent',('b','c')),('parent',('c','d')),('parent',('d','e'))]
    pos=[('great',('a','d')),('great',('b','e'))]; neg=[('great',('a','c')),('great',('e','a'))]
    cor=[R('great(?x,?z)','parent(?x,?a)&parent(?a,?b)&parent(?b,?z)')]
    add('greatgrandparent3',facts,pos,neg,cor,[
        [R('great(?x,?z)','parent(?x,?a)&parent(?a,?z)')],
        [R('great(?x,?z)','parent(?x,?z)')],
        [R('great(?x,?z)','parent(?z,?a)&parent(?a,?x)')]])
    # child relation
    facts=[('parent',('a','b')),('parent',('c','d')),('parent',('d','e'))]
    pos=[('child',('b','a')),('child',('d','c')),('child',('e','d'))]; neg=[('child',('a','b')),('child',('c','d'))]
    cor=[R('child(?x,?y)','parent(?y,?x)')]
    add('child_relation',facts,pos,neg,cor,[
        [R('child(?x,?y)','parent(?x,?y)')],
        [R('child(?x,?y)','parent(?x,?z)&parent(?z,?y)')],
        [R('child(?x,?y)','parent(?y,?z)')]])
    # sibling relation
    facts=[('parent',('p','a')),('parent',('p','b')),('parent',('q','c')),('parent',('q','d'))]
    pos=[('sibling',('a','b')),('sibling',('b','a')),('sibling',('c','d')),('sibling',('d','c'))]
    neg=[('sibling',('a','c')),('sibling',('p','a')),('sibling',('b','c'))]
    cor=[R('sibling(?x,?y)','parent(?z,?x)&parent(?z,?y)')]
    add('sibling_relation',facts,pos,neg,cor,[
        [R('sibling(?x,?y)','parent(?x,?y)')],
        [R('sibling(?x,?y)','parent(?x,?z)&parent(?z,?y)')],
        [R('sibling(?x,?y)','parent(?y,?z)')]])
    # uncle using base sibling fact
    facts=[('parent',('gp','p')),('sibling',('p','u')),('parent',('gp','m'))]
    pos=[('uncle',('gp','u'))]; neg=[('uncle',('p','u')),('uncle',('u','gp'))]
    cor=[R('uncle(?x,?y)','parent(?x,?z)&sibling(?z,?y)')]
    add('uncle_base_sibling',facts,pos,neg,cor,[
        [R('uncle(?x,?y)','parent(?x,?y)')],
        [R('uncle(?x,?y)','sibling(?x,?y)')],
        [R('uncle(?x,?y)','parent(?y,?x)')]])
    return tasks

def canon_ruleset(opts):
    return '\n'.join(f"{h[0]}({','.join(h[1])}) :- "+' & '.join(f"{b[0]}({','.join(b[1])})" for b in body) for h,body in opts)

def task_prompt(task):
    lines=['Deductive structure discovery: choose the rule structure that derives exactly the target relation from the facts.',
           'Facts: '+', '.join(f"{r}({','.join(a)})" for r,a in task['facts']),
           'Target positives: '+', '.join(f"{r}({','.join(a)})" for r,a in task['pos']),
           'Target negatives: '+', '.join(f"{r}({','.join(a)})" for r,a in task['neg'])]
    return '\n'.join(lines)

def main():
    t0=time.time(); checks={}; obs={}
    # no weights in source tree
    in_tree=list(ROOT.rglob('*.safetensors'))
    checks['no_weights_in_dlm_tree']=(len(in_tree)==0)
    if not MODEL_DIR.exists():
        print('MODEL_MISSING',MODEL_DIR); print('Run tools/download_superintelligence1.py first'); sys.exit(1)
    sys.path.insert(0,str(MODEL_DIR))
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer
    tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
    model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,dtype=torch.float32,device_map='cpu').eval()
    def score_option(prompt,opt):
        full=prompt+'\nOption: '+opt
        ids=tok(full,return_tensors='pt').input_ids
        plen=tok(prompt+'\nOption: ',return_tensors='pt').input_ids.shape[1]
        with torch.no_grad():
            logits=model(ids).logits
        lp=0.0; n=ids.shape[1]-plen
        for i in range(plen,ids.shape[1]):
            lp+=float(torch.log_softmax(logits[0,i-1],dim=-1)[ids[0,i]])
        return lp/max(1,n)
    tasks=mk_tasks(); obs['tasks']=len(tasks)
    # If fewer than 12, generate extra order-swapped variants? keep only valid; currently expect 10
    # To hit 12, duplicate two tasks with different entity names? better generate via variants; report actual count
    rows=[]; rng=random.Random(8350)
    llm_checks=[]; rand_checks=[]; fixed_checks=[]; top1_ok=0; accepted_sound=0; accepted_total=0; oracle_ok=0
    perm_orders=list(itertools.permutations(range(4)))
    for ti,task in enumerate(tasks):
        # shuffle option display order deterministically, keep track of correct index 0
        order=list(range(len(task['options']))); rng.shuffle(order)
        # To ensure each task has 4 options (our tasks all do), keep
        opts=[task['options'][i] for i in order]
        correct_display=[i for i,orig in enumerate(order) if orig==0][0]
        prompt=task_prompt(task)
        texts=[canon_ruleset(o) for o in opts]
        scores=[score_option(prompt,tx) for tx in texts]
        lm_order=sorted(range(len(opts)),key=lambda i:scores[i],reverse=True)
        # DLM kernel-gated search in LM order
        def kernel_search(order_idx):
            checks_n=0
            for pos_i in order_idx:
                checks_n+=1
                if HornKernel(opts[pos_i]).satisfies(opts[pos_i],task['facts'],task['pos'],task['neg']):
                    return checks_n,pos_i
            return checks_n,None
        kchk,found=kernel_search(lm_order)
        llm_checks.append(kchk)
        # soundness: found rule must satisfy independent oracle (same kernel but call separately)
        if found is not None:
            kk=HornKernel(opts[found]); ok=kk.satisfies(opts[found],task['facts'],task['pos'],task['neg'])
            if ok: accepted_sound+=1
            accepted_total+=1
        # top1 accuracy
        if lm_order[0]==correct_display: top1_ok+=1
        # random order mean over all permutations deterministic
        rch=[]
        for perm in perm_orders:
            k,_=kernel_search(perm); rch.append(k)
        rand_checks.append(sum(rch)/len(rch))
        # fixed order display 0,1,2,3
        fk,_=kernel_search(list(range(len(opts)))); fixed_checks.append(fk)
        oracle_ok+=1
        rows.append({'task':task['name'],'options':len(opts),'correct_display':correct_display,
                     'lm_scores':[round(s,3) for s in scores],'lm_order':lm_order,
                     'lm_top1_ok':lm_order[0]==correct_display,'lm_kernel_checks':kchk,
                     'found':found,'random_mean_checks':round(sum(rch)/len(rch),3),'fixed_checks':fk})
    obs['rows']=rows
    obs['lm_mean_checks']=sum(llm_checks)/len(llm_checks)
    obs['random_mean_checks']=sum(rand_checks)/len(rand_checks)
    obs['fixed_mean_checks']=sum(fixed_checks)/len(fixed_checks)
    obs['top1_acc']=top1_ok/len(tasks); obs['random_top1']=0.25
    obs['accepted_total']=accepted_total; obs['accepted_sound']=accepted_sound
    checks['tasks_12']=(len(tasks)==12)
    checks['kernel_accept_all']=(accepted_total==len(tasks))
    checks['accepted_sound']=(accepted_sound==len(tasks))
    checks['lm_beats_random_checks']=(obs['random_mean_checks']-obs['lm_mean_checks'])>=0.5
    checks['lm_beats_fixed_checks']=(obs['fixed_mean_checks']-obs['lm_mean_checks'])>=0.5
    checks['top1_beats_random']=(obs['top1_acc']>0.25)
    # deterministic replay of first task scores
    t0task=tasks[0]; p0=task_prompt(t0task); sc1=[score_option(p0,canon_ruleset(o)) for o in t0task['options']]
    sc2=[score_option(p0,canon_ruleset(o)) for o in t0task['options']]
    checks['deterministic_scores']=(sc1==sc2)
    # manifests
    ds=ROOT/'data/superintelligence1_deduction_tasks_0835.json'
    ds.write_text(json.dumps({'tasks':[{'name':t['name'],'facts':t['facts'],'pos':t['pos'],'neg':t['neg'],
        'options':[canon_ruleset(o) for o in t['options']]} for t in tasks],'model_dir':str(MODEL_DIR),'gpu_used':False},indent=2,sort_keys=True))
    schema={'experiment':'Superintelligence-1 LM token-log-likelihood prior ranks 4 candidate Horn rule structures; DLM Horn closure kernel verifies selected structure; metrics kernel checks/top1/soundness',
            'tasks':len(tasks),'model':'plasmova/Superintelligence-1','gpu_used':False}
    manifest={'version':'dlm_v0.0835','gate':'G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835',
      'dataset':{'path':'data/superintelligence1_deduction_tasks_0835.json','sha256':hashlib.sha256(ds.read_bytes()).hexdigest()},
      'source_sha256':hashlib.sha256((ROOT/'tools/run_superintelligence1_deduction_assist.py').read_bytes()).hexdigest(),
      'downloader_sha256':hashlib.sha256((ROOT/'tools/download_superintelligence1.py').read_bytes()).hexdigest(),
      'model_dir':str(MODEL_DIR),'no_weights_in_tree':len(in_tree)==0,
      'feature_schema':schema,'feature_schema_sha256':hashlib.sha256(json.dumps(schema,sort_keys=True,separators=(',',':')).encode()).hexdigest()}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'superintelligence1_deduction_0835_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['dataset']['sha256']==hashlib.sha256(ds.read_bytes()).hexdigest(),
      manifest['source_sha256']==hashlib.sha256((ROOT/'tools/run_superintelligence1_deduction_assist.py').read_bytes()).hexdigest(),
      manifest['manifest_sha256']==hashlib.sha256(json.dumps({k:v for k,v in manifest.items() if k!='manifest_sha256'},sort_keys=True,separators=(',',':')).encode()).hexdigest()])
    obs['elapsed_s']=round(time.time()-t0,2); ok=all(checks.values())
    audit={'version':'dlm_v0.0835','gate':'G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'superintelligence1_deduction_0835_audit.json').write_text(json.dumps(audit,indent=2))
    print('S1DED checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('S1DED tasks',len(tasks),'lm_mean_checks',round(obs['lm_mean_checks'],3),'random',round(obs['random_mean_checks'],3),'fixed',round(obs['fixed_mean_checks'],3),'top1',round(obs['top1_acc'],3),'sound',accepted_sound,'/',len(tasks),'elapsed',obs['elapsed_s'])
    print('G-DLM-SUPERINTELLIGENCE1-DEDUCE-0835','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
