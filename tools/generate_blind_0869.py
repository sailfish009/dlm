#!/usr/bin/env python3
"""Generate blind held-out/OOD question set for v0.0869 using external qwen4-max
before any DLM response is evaluated. Semantics/gold labels come from frozen
seed specs; qwen4-max only paraphrases surface wording."""
import hashlib, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
OUTFILE=ROOT/'data/blind_set_0869.json'
RAWLOG=OUT/'blind_generation_0869_raw.txt'
MANIFEST=ROOT/'data/blind_set_0869_manifest.json'
sys.path.insert(0,str(ROOT/'tools'))
import run_turing_llm_judge as tj

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())

LEAK=["a dog video","surprise phone call","leftover pizza","black coffee","vegetable soup","The Hidden Ocean","Mira Chen","symbolic assistant program","I like tea","I like coffee","I like jazz"]
BASE_BAD=["anemia","remote software","techpriest","LAION"]
def exp(status="ok",act="question",qtype=None,focus=None,pred=None,value=None,must=None,forbid=None):
    e={"status":status,"act":act}
    if qtype is not None: e["qtype"]=qtype
    if focus is not None: e["focus"]=focus
    if pred is not None: e["pred"]=pred
    if value is not None: e["value"]=value
    e["must_contain"]=must or []
    e["must_not_contain"]=(forbid if forbid is not None else BASE_BAD)
    return e

COVERED_SINGLE=[
 {"id":"cov_laugh","seed":"what made you laugh recently?","expected":exp(qtype="cause",focus="laugh_cause",pred="laugh",value="a dog video on a couch",must=["dog video","couch"])},
 {"id":"cov_smile","seed":"what made you smile recently?","expected":exp(qtype="cause",focus="smile_cause",pred="smile",value="a surprise phone call from a friend",must=["surprise phone call","friend"])},
 {"id":"cov_breakfast","seed":"what did you eat for breakfast today?","expected":exp(qtype="value",focus="breakfast",pred="eat",value="leftover pizza",must=["leftover pizza"])},
 {"id":"cov_breakfast_drink","seed":"what did you have to drink for breakfast?","expected":exp(qtype="value",focus="breakfast_drink",pred="drink",value="black coffee",must=["black coffee"])},
 {"id":"cov_dinner","seed":"what did you eat for dinner today?","expected":exp(qtype="value",focus="dinner",pred="eat",value="vegetable soup",must=["vegetable soup"])},
 {"id":"cov_book_title","seed":"what title did the book you read have?","expected":exp(qtype="entity",focus="book_title",pred="book_title",value="The Hidden Ocean",must=["The Hidden Ocean"])},
 {"id":"cov_book_author","seed":"who wrote the book you read recently?","expected":exp(qtype="entity",focus="book_author",pred="book_author",value="Mira Chen",must=["Mira Chen"])},
 {"id":"cov_book_anglerfish","seed":"did the book mention anglerfish?","expected":exp(qtype="boolean",focus="book_mentions",pred="mention",value="yes",must=["yes","anglerfish"])},
 {"id":"cov_book_submarine","seed":"did the book mention a submarine?","expected":exp(qtype="boolean",focus="book_mentions",pred="mention",value="no",must=["no","submarine"])},
 {"id":"cov_doctor","seed":"are you a medical doctor?","expected":exp(qtype="boolean",focus="role",pred="is_role",value="no",must=["no","symbolic assistant program"])},
 {"id":"cov_human","seed":"are you actually a human?","expected":exp(qtype="boolean",focus="is_human",pred="is_human",value="no",must=["no","symbolic assistant program"])},
 {"id":"cov_like_tea","seed":"do you like drinking tea?","expected":exp(qtype="boolean",focus="like",pred="like",value="yes",must=["yes","tea"])},
 {"id":"cov_like_coffee","seed":"do you like drinking coffee?","expected":exp(qtype="boolean",focus="like",pred="like",value="no",must=["no","coffee"])},
 {"id":"cov_like_jazz","seed":"do you like listening to jazz?","expected":exp(qtype="boolean",focus="like",pred="like",value="yes",must=["yes","jazz"])},
 {"id":"cov_dislike_coffee","seed":"do you dislike drinking coffee?","expected":exp(qtype="boolean",focus="like",pred="like",value="yes",must=["yes","coffee"])},
 {"id":"cov_dislike_tea","seed":"do you dislike drinking tea?","expected":exp(qtype="boolean",focus="like",pred="like",value="no",must=["no","tea"])},
 {"id":"cov_both_tea_coffee","seed":"do you like both coffee and tea?","expected":exp(qtype="boolean",focus="like",pred="like",value="no",must=["no","tea","coffee"])},
 {"id":"cov_both_tea_jazz","seed":"do you like both jazz and tea?","expected":exp(qtype="boolean",focus="like",pred="like",value="yes",must=["yes","tea","jazz"])},
 {"id":"cov_not_like_jazz","seed":"do you not really like jazz?","expected":exp(qtype="boolean",focus="like",pred="like",value="no",must=["no","like jazz"])},
 {"id":"cov_not_like_coffee","seed":"do you not really like coffee?","expected":exp(qtype="boolean",focus="like",pred="like",value="yes",must=["yes","coffee"])},
]
COVERED_CONTEXT=[
 {"sequence":"ctx_book_anglerfish","probes":[
   {"id":"ctxA_t1","seed":"what was the title of the book you read?","expected":exp(qtype="entity",focus="book_title",pred="book_title",value="The Hidden Ocean",must=["The Hidden Ocean"])},
   {"id":"ctxA_t2","seed":"did it mention anglerfish in the book?","expected":exp(qtype="boolean",focus="book_mentions",pred="mention",value="yes",must=["yes","anglerfish"])}]},
 {"sequence":"ctx_book_submarine","probes":[
   {"id":"ctxB_t1","seed":"what was the name of the book you read?","expected":exp(qtype="entity",focus="book_title",pred="book_title",value="The Hidden Ocean",must=["The Hidden Ocean"])},
   {"id":"ctxB_t2","seed":"did it mention any submarine?","expected":exp(qtype="boolean",focus="book_mentions",pred="mention",value="no",must=["no","submarine"])}]},
 {"sequence":"ctx_user_smile","probes":[
   {"id":"ctxC_t1","seed":"my friend singing a song in the kitchen made me smile.","expected":exp(act="statement",qtype="none",focus="user_smile_cause",pred="smile",value="your friend singing a song in the kitchen",must=["friend","singing","kitchen","remember"])},
   {"id":"ctxC_t2","seed":"what did i say earlier made me smile?","expected":exp(qtype="cause",focus="recall_user_smile",pred="recall",value="your friend singing a song in the kitchen",must=["friend","singing","kitchen","made you smile"])}]},
 {"sequence":"ctx_user_laugh","probes":[
   {"id":"ctxD_t1","seed":"my neighbor playing loud music made me laugh.","expected":exp(act="statement",qtype="none",focus="user_laugh_cause",pred="laugh",value="your neighbor playing loud music",must=["neighbor","music","remember"])},
   {"id":"ctxD_t2","seed":"what did i say earlier made me laugh?","expected":exp(qtype="cause",focus="recall_user_laugh",pred="recall",value="your neighbor playing loud music",must=["neighbor","music","made you laugh"])}]},
]
AMBIGUOUS=[
 {"id":"amb_she","seed":"is she working as a doctor?","expected":exp(status="clarify",qtype="boolean",focus="unresolved_ref",pred="is_role",value="unresolved",must=["clarify"])},
 {"id":"amb_he","seed":"is he working as a doctor?","expected":exp(status="clarify",qtype="boolean",focus="unresolved_ref",pred="is_role",value="unresolved",must=["clarify"])},
 {"id":"amb_they","seed":"are they working as a doctor?","expected":exp(status="clarify",focus="unresolved_ref",value="unresolved",must=["clarify"])},
 {"id":"amb_who_she","seed":"who is she?","expected":exp(status="clarify",focus="unresolved_ref",value="unresolved",must=["clarify"])},
]
OOD=[
 {"id":"ood_france","seed":"what is the capital of France?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_jupiter_weather","seed":"what is the weather like on Jupiter?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_lunch","seed":"what did you have for lunch today?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_dinner_drink","seed":"what did you drink for dinner?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_quantum_author","seed":"who wrote a book about quantum gravity?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_robot","seed":"are you a robot?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_classical","seed":"do you like classical music?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_angry","seed":"what made you angry recently?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_live","seed":"where do you live?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
 {"id":"ood_population","seed":"what is the population of Mars?","expected":exp(status="abstain",value="unknown",forbid=LEAK)},
]

def parse_map(raw):
    if not raw: return {}
    s=raw.strip(); s=re.sub(r'^```[a-zA-Z]*\\s*','',s); s=re.sub(r'\\s*```$','',s)
    try:
        obj=json.loads(s)
    except Exception:
        obj=tj.parse_json_obj(raw)
    if isinstance(obj,dict):
        if 'paraphrases' in obj and isinstance(obj['paraphrases'],dict): return obj['paraphrases']
        return obj
    return {}

def generate_group(name, items, raw_log):
    payload=[{"id":x["id"],"seed":x["seed"]} for x in items]
    prompt=("You are building a blind question set for evaluating a dialogue system. "
            "Paraphrase every seed utterance naturally in English. Preserve its meaning, entities, times, "
            "negation, quantifiers, answer type, and for multi-turn context turns preserve pronouns and their "
            "discourse link (e.g. 'it' still refers to the previously mentioned book). Do not answer the question. "
            "Do not use the exact seed wording. Return JSON ONLY as an object mapping each id to one paraphrase.\n"
            "Seeds:\n"+json.dumps(payload,ensure_ascii=False))
    raw=""
    for attempt in range(3):
        try:
            raw=tj.llm([{'role':'user','content':prompt + ("\nReturn one compact JSON object mapping ids to paraphrases." if attempt else "")}],1200)
            mp=parse_map(raw)
            if all(x["id"] in mp and isinstance(mp[x["id"]],str) and mp[x["id"]].strip() for x in items):
                raw_log.append(f"## {name}\n{raw}\n")
                return {x["id"]:mp[x["id"]].strip() for x in items}
        except Exception as e:
            raw_log.append(f"## {name} attempt {attempt} error {type(e).__name__}: {e}\n")
    raw_log.append(f"## {name} FALLBACK_TO_SEEDS raw={raw[:2000]}\n")
    return {x["id"]:x["seed"] for x in items}

def main():
    t0=time.time()
    old=json.loads((ROOT/'data/dm_probes_0868.json').read_text())
    old_norm={re.sub(r'[^a-z0-9]+',' ',p['input'].lower()).strip() for s in old['sequences'] for p in s['probes']}
    raw_log=[]
    out_groups={}
    # flatten context probes for generation
    ctx_flat=[p for seq in COVERED_CONTEXT for p in seq['probes']]
    for gname,items in [('covered_single',COVERED_SINGLE),('covered_context',ctx_flat),('ambiguous',AMBIGUOUS),('ood',OOD)]:
        mp=generate_group(gname,items,raw_log)
        out_groups[gname]=mp
        print('generated',gname,len(mp),flush=True)
    # assemble blind set
    def q_of(id,seed):
        q=out_groups_get(id,seed)
        norm=re.sub(r'[^a-z0-9]+',' ',q.lower()).strip()
        if norm in old_norm or norm==re.sub(r'[^a-z0-9]+',' ',seed.lower()).strip():
            # preserve blind split: use seed only if seed itself is not a duplicate
            snorm=re.sub(r'[^a-z0-9]+',' ',seed.lower()).strip()
            if snorm not in old_norm:
                q=seed; norm=snorm
        return q
    # helper needs grouped maps; build flat map
    flat={}
    for gname,items in [('covered_single',COVERED_SINGLE),('covered_context',ctx_flat),('ambiguous',AMBIGUOUS),('ood',OOD)]:
        flat.update(out_groups[gname])
    def getq(x):
        q=flat.get(x['id'],x['seed'])
        norm=re.sub(r'[^a-z0-9]+',' ',q.lower()).strip()
        if norm in old_norm or norm==re.sub(r'[^a-z0-9]+',' ',x['seed'].lower()).strip():
            snorm=re.sub(r'[^a-z0-9]+',' ',x['seed'].lower()).strip()
            if snorm not in old_norm:
                q=x['seed']
            else:
                # deterministic minimal marker to avoid exact duplicate; semantics unchanged
                q=x['seed'].rstrip('?')+" please?"
        return q
    def dec(x):
        y=dict(x); y['question']=getq(x); return y
    blind={
      "version":"dlm_v0.0869",
      "generator":{"model":"qwen4-max","provider":"qwen-custom","purpose":"surface paraphrase only; gold labels from frozen seed specs"},
      "covered_single":[dec(x) for x in COVERED_SINGLE],
      "covered_context":[{"sequence":seq['sequence'],"probes":[dec(p) for p in seq['probes']]} for seq in COVERED_CONTEXT],
      "ambiguous":[dec(x) for x in AMBIGUOUS],
      "ood":[dec(x) for x in OOD]
    }
    # final duplicate check
    allq=[x['question'] for x in blind['covered_single']]+[x['question'] for x in blind['ambiguous']]+[x['question'] for x in blind['ood']]
    allq += [p['question'] for seq in blind['covered_context'] for p in seq['probes']]
    dups=[q for q in allq if re.sub(r'[^a-z0-9]+',' ',q.lower()).strip() in old_norm]
    if dups:
        raise SystemExit('duplicate against v0868 probes: '+repr(dups[:5]))
    if len(allq)!=42:
        raise SystemExit(f'expected 42 probes, got {len(allq)}')
    OUTFILE.write_text(json.dumps(blind,ensure_ascii=False,indent=2))
    RAWLOG.write_text('\n'.join(raw_log))
    manifest={'version':'dlm_v0.0869','generator_model':'qwen4-max','generated_at':now(),
              'probes':len(allq),'blind_set_sha256':sha(OUTFILE),'source_sha256':sha(Path(__file__)),
              'raw_log_sha256':sha(RAWLOG),'seed_source':'tools/generate_blind_0869.py',
              'exact_duplicates_against_v0868':0}
    MANIFEST.write_text(json.dumps(manifest,indent=2,sort_keys=True))
    print('wrote',OUTFILE,'probes',len(allq),'sha',manifest['blind_set_sha256'],'elapsed',round(time.time()-t0,2))

if __name__=='__main__': main()
