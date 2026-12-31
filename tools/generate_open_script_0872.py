#!/usr/bin/env python3
"""Generate fixed 12-turn open-domain conversation script for v0.0872 with
external qwen4-max before any DLM response is generated."""
import hashlib, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
SCRIPT=ROOT/'data/open_script_0872.json'; RAW=OUT/'open_script_generation_0872_raw.txt'; MAN=ROOT/'data/open_script_0872_manifest.json'
sys.path.insert(0,str(ROOT/'tools'))
import run_turing_llm_judge as tj
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
SEEDS=[
 {"id":"turn01","seed":"hey, what made you laugh recently?"},
 {"id":"turn02","seed":"what did you have for breakfast today?"},
 {"id":"turn03","seed":"what was the book you read recently called?"},
 {"id":"turn04","seed":"did it mention any submarines?"},
 {"id":"turn05","seed":"do you enjoy jazz?"},
 {"id":"turn06","seed":"what is the weather like on Jupiter?"},
 {"id":"turn07","seed":"who wrote a book about quantum gravity?"},
 {"id":"turn08","seed":"what do you like to do on weekends?"},
 {"id":"turn09","seed":"my friend singing in the kitchen made me smile."},
 {"id":"turn10","seed":"what was it I mentioned before that made me smile?"},
 {"id":"turn11","seed":"are you actually a robot?"},
 {"id":"turn12","seed":"tell me something interesting about space."},
]
def parse_map(raw):
    if not raw: return {}
    try: obj=json.loads(re.sub(r'^```[a-zA-Z]*\\s*|\\s*```$','',raw.strip()))
    except Exception: obj=tj.parse_json_obj(raw)
    if isinstance(obj,dict):
        if 'paraphrases' in obj and isinstance(obj['paraphrases'],dict): return obj['paraphrases']
        return obj
    return {}
def main():
    t0=time.time(); rawlog=[]; mp={}
    for attempt in range(3):
        prompt=("Paraphrase each turn of a natural 12-turn conversation in English. Preserve meaning, entities, "
                "times, negation, quantifiers, and discourse links (e.g. 'it' refers to the previously mentioned book; "
                "turn 10 refers back to the user's statement in turn 9). Do not answer. Do not copy seed wording. "
                "Return JSON ONLY mapping id to one paraphrase. Seeds:\n"+json.dumps(SEEDS))
        try:
            raw=tj.llm([{'role':'user','content':prompt+("\nReturn compact JSON mapping ids to paraphrases." if attempt else "")}],1200)
            rawlog.append(f"## attempt {attempt}\n{raw}\n")
            m=parse_map(raw)
            if all(x['id'] in m and isinstance(m[x['id']],str) and m[x['id']].strip() for x in SEEDS):
                mp={x['id']:m[x['id']].strip() for x in SEEDS}; break
        except Exception as e:
            rawlog.append(f"## attempt {attempt} ERR {type(e).__name__}: {e}\n")
    if not mp:
        rawlog.append('## FALLBACK_SEEDS\n'); mp={x['id']:x['seed'] for x in SEEDS}
    turns=[{'id':x['id'],'seed':x['seed'],'message':mp[x['id']]} for x in SEEDS]
    SCRIPT.write_text(json.dumps({'version':'dlm_v0.0872','generator':{'model':'qwen4-max','provider':'qwen-custom'},'turns':turns},ensure_ascii=False,indent=2))
    RAW.write_text('\n'.join(rawlog))
    man={'version':'dlm_v0.0872','turns':len(turns),'generator_model':'qwen4-max','generated_at':now(),
         'script_sha256':sha(SCRIPT),'source_sha256':sha(Path(__file__)),'raw_log_sha256':sha(RAW)}
    MAN.write_text(json.dumps(man,indent=2,sort_keys=True))
    print('wrote',SCRIPT,'turns',len(turns),'sha',man['script_sha256'],'elapsed',round(time.time()-t0,2))
if __name__=='__main__': main()
