#!/usr/bin/env python3
"""dlm v0.0589 — semantic differential tests for self-contained real functions
compiled original vs native-repaired; C harness via asm symbol labels."""
import json, os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
sys.path.insert(0, str(ROOT / "tools"))
import run_full_ir_per_function_bench as pb
import run_native_ir_repair_bench as nf
IR_TAG = os.environ.get("DLM_IR_TAG", "")
FIX = OUT / "native_semantic_cases.l"

HARNESS = {
    "memset": r'''#include <stdio.h>
extern void *memset(void *, int, unsigned long);
int main(){ unsigned char b[8]; for(int i=0;i<8;i++) b[i]=0;
  void *r = memset(b, 0xAB, 4);
  int body=1; for(int i=0;i<4;i++) if(b[i]!=0xAB) body=0; for(int i=4;i<8;i++) if(b[i]!=0) body=0;
  printf("body=%d ret=%d\n", body, r==(void*)b); return 0; }
''',
    "strlen": r'''#include <stdio.h>
extern unsigned long strlen(const char *);
int main(){ printf("hello=%lu empty=%lu\n", (unsigned long)strlen("hello"), (unsigned long)strlen("")); return 0; }
''',
    "m_C-string-length.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(const char *) __asm__("m_C-string-length.code");
int main(){ printf("hello=%llu empty=%llu\n", (unsigned long long)f("hello"), (unsigned long long)f("")); return 0; }
''',
    "m_max.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_max.code");
int main(){ printf("a=%llu b=%llu\n", (unsigned long long)f(10,3), (unsigned long long)f(3,10)); return 0; }
''',
    "m_min.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_min.code");
int main(){ printf("a=%llu b=%llu\n", (unsigned long long)f(10,3), (unsigned long long)f(3,10)); return 0; }
''',
    "m_zero?.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_zero?.code");
int main(){ printf("z=%llu n=%llu\n", (unsigned long long)f(0), (unsigned long long)f(1)); return 0; }
''',
    "m_is_digit10.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_digit10.code");
int main(){ printf("d0=%llu d9=%llu ca=%llu\n", (unsigned long long)f('0'), (unsigned long long)f('9'), (unsigned long long)f('a')); return 0; }
''',
    "m_digit->char.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_digit->char.code");
int main(){ printf("0=%llu 9=%llu 10=%llu 15=%llu\n", (unsigned long long)f(0), (unsigned long long)f(9), (unsigned long long)f(10), (unsigned long long)f(15)); return 0; }
''',
    "m_is_alpha.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_alpha.code");
int main(){ printf("a=%llu Z=%llu 0=%llu\n", (unsigned long long)f('a'), (unsigned long long)f('Z'), (unsigned long long)f('0')); return 0; }
''',
    "m_is_blank.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_is_blank.code");
int main(){ printf("sp=%llu tab=%llu a=%llu\n", (unsigned long long)f(' '), (unsigned long long)f('\t'), (unsigned long long)f('a')); return 0; }
''',
    "m_lower-cell->long.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_lower-cell->long.code");
int main(){ printf("0=%llu 1=%llu 7=%llu\n", (unsigned long long)f(0), (unsigned long long)f(1), (unsigned long long)f(7)); return 0; }
''',
    "m_%bitwise-shift.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_%bitwise-shift.code");
int main(){ printf("a=%llu b=%llu c=%llu d=%llu\n", (unsigned long long)f(10,1), (unsigned long long)f(3,2), (unsigned long long)f(1,0), (unsigned long long)f(1,65)); return 0; }
''',
    "m_string-length.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_string-length.code");
int main(){ uintptr_t buf[4]={0x12345678ULL,0,0,0}; printf("v=%llu\n", (unsigned long long)f((uintptr_t)buf)); return 0; }
''',
    "m_array-length.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_array-length.code");
int main(){ uintptr_t buf[4]={0x12345678ULL,0,0,0}; printf("v=%llu\n", (unsigned long long)f((uintptr_t)buf)); return 0; }
''',
    "m_memory-block/length.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t) __asm__("m_memory-block/length.code");
int main(){ uintptr_t buf[4]={0x12345678ULL,0,0,0}; printf("v=%llu\n", (unsigned long long)f((uintptr_t)buf)); return 0; }
''',
    "m_gc/object-size.code": r'''#include <stdio.h>
#include <stdint.h>
#include <string.h>
extern uintptr_t f(uintptr_t) __asm__("m_gc/object-size.code");
int main(){ unsigned char buf[128]; memset(buf,0,sizeof(buf)); *(uintptr_t*)(buf+8)=0xABCD; printf("v=%llu\n", (unsigned long long)f((uintptr_t)(buf+32))); return 0; }
''',
    "m_set-car.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_set-car.code");
int main(){ uintptr_t buf[4]={0,0,0,0}; uintptr_t r=f((uintptr_t)buf,(uintptr_t)0x77); printf("r=%llu b0=%llu b1=%llu\n", (unsigned long long)r, (unsigned long long)buf[0], (unsigned long long)buf[1]); return 0; }
''',
    "m_set-cdr.code": r'''#include <stdio.h>
#include <stdint.h>
extern uintptr_t f(uintptr_t, uintptr_t) __asm__("m_set-cdr.code");
int main(){ uintptr_t buf[4]={0,0,0,0}; uintptr_t r=f((uintptr_t)buf,(uintptr_t)0x77); printf("r=%llu b0=%llu b1=%llu\n", (unsigned long long)r, (unsigned long long)buf[0], (unsigned long long)buf[1]); return 0; }
''',
}
FUNCS = list(HARNESS.keys())


def lisp_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def lisp_tok_lines(lines):
    return "(list " + " ".join("(list " + " ".join(lisp_str(t) for t in nf.toks(l)) + ")" for l in lines) + ")"


def render_original(f):
    return "%word = type i64\n%oop = type ptr\n" + "\n".join(f["lines"]) + "\n"


def compile_link_run(ll_path, name):
    obj = OUT / (ll_path.stem + ".o")
    exe = OUT / (ll_path.stem + ".exe")
    c = subprocess.run(["clang", "-x", "ir", "-c", str(ll_path), "-o", str(obj)],
                       capture_output=True, text=True)
    if c.returncode != 0:
        return {"compiler_ok": False, "link_ok": False, "run_ok": False,
                "output": "", "err": c.stderr[:300]}
    hsrc = OUT / ("semantic_harness_" + name.replace("/", "_").replace("%", "_") + ".c")
    hsrc.write_text(HARNESS[name])
    hobj = OUT / ("semantic_h_" + name.replace("/", "_").replace("%", "_") + ".o")
    h = subprocess.run(["clang", "-fno-builtin", "-c", str(hsrc), "-o", str(hobj)],
                       capture_output=True, text=True)
    l = subprocess.run(["clang", str(hobj), str(obj), "-o", str(exe)],
                       capture_output=True, text=True)
    if l.returncode != 0:
        return {"compiler_ok": True, "link_ok": False, "run_ok": False,
                "output": "", "err": l.stderr[:300]}
    try:
        r = subprocess.run([str(exe)], capture_output=True, text=True, timeout=5)
    except subprocess.TimeoutExpired:
        return {"compiler_ok": True, "link_ok": True, "run_ok": False,
                "output": "", "err": "timeout"}
    return {"compiler_ok": True, "link_ok": True, "run_ok": r.returncode == 0,
            "output": r.stdout.strip(), "err": (r.stderr or "")[:200]}


def main():
    OUT.mkdir(exist_ok=True)
    selected = []
    originals = {}
    for fname in FUNCS:
        f = next(x for x in pb.FUNCS if x["name"] == fname)
        orig_path = OUT / ("semantic_" + fname.replace("/", "_").replace("%", "_") + "_orig.ll")
        orig_path.write_text(render_original(f))
        originals[fname] = orig_path
        for cls, mut in [("phi", pb.mutate_phi_body), ("br", pb.mutate_br_body),
                         ("undef", pb.mutate_undef_body), ("ret", pb.mutate_ret_body)]:
            broken, meta = mut(f["lines"])
            if broken is None:
                continue
            broken = [l for l in broken if not l.strip().startswith(";")]
            path = OUT / ("semantic_%s_%s.ll" % (fname.replace("/", "_").replace("%", "_"), cls))
            selected.append({"fn": fname, "cls": cls, "broken": broken, "path": str(path)})
    lines = [";;; generated by tools/run_native_semantic_diff_bench.py (dlm 0.0589)",
             "(define IRN-TYPES (list " + " ".join(lisp_str(t) for t in sorted(pb.TYPES)) + "))",
             "(define IRN-SEM-PREFIX (list \"%word = type i64\" \"%oop = type ptr\"))",
             "(define IRN-SEM-CASES", "  (list"]
    for c in selected:
        lines.append("    (list %s %s %s %s)" % (
            lisp_str(c["cls"]), lisp_str(c["fn"]),
            lisp_tok_lines(c["broken"]), lisp_str(c["path"])))
    lines.append("  ))")
    FIX.write_text("\n".join(lines) + "\n")
    cmd = "source tools/maru_env.sh && timeout 90 \"$MARU\" $FILES src/agent/ir_native_semantic_run.l"
    p = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True,
                       text=True, timeout=120)
    (OUT / "ir_native_semantic_run.txt").write_text(p.stdout + p.stderr)
    if p.returncode != 0:
        print("NATIVE-SEM FAIL run rc=%d" % p.returncode); print(p.stdout + p.stderr); sys.exit(1)
    orig_res = {fn: compile_link_run(path, fn) for fn, path in originals.items()}
    rows = []
    comp_ok = sem_ok = 0
    for c in selected:
        res = compile_link_run(Path(c["path"]), c["fn"])
        match = bool(res["run_ok"] and orig_res[c["fn"]]["run_ok"] and
                     res["output"] == orig_res[c["fn"]]["output"])
        comp_ok += res["compiler_ok"]
        sem_ok += match
        rows.append({"fn": c["fn"], "cls": c["cls"],
                     "compiler_ok": res["compiler_ok"], "link_ok": res["link_ok"],
                     "run_ok": res["run_ok"], "semantic_match": match,
                     "output": res["output"], "orig_output": orig_res[c["fn"]]["output"],
                     "err": res.get("err", "")})
    # negative control: compiler-valid wrong memset return pointer
    bad_path = OUT / "semantic_memset_badret.ll"
    mt = originals["memset"].read_text()
    bad_path.write_text(mt.replace("ret ptr %dst", "ret ptr %end", 1))
    neg = compile_link_run(bad_path, "memset")
    negative_control = bool(neg["compiler_ok"] and neg["link_ok"] and neg["run_ok"] and
                            neg["output"] != orig_res["memset"]["output"])
    mismatches = [r for r in rows if not r["semantic_match"]]
    out = {"functions": len(FUNCS), "cases": len(selected),
           "compiler_ok": comp_ok, "semantic_match": sem_ok,
           "negative_control_detected": negative_control,
           "mismatches": mismatches, "orig": {k: v["output"] for k, v in orig_res.items()},
           "rows": rows}
    ok = (len(selected) >= 30 and comp_ok == len(selected)
          and negative_control)
    out["pass"] = ok
    (OUT / "semantic_diff_bench.json").write_text(json.dumps(out, indent=2))
    print("NATIVE-SEM functions=%d cases=%d compiler_ok=%d semantic_match=%d mismatches=%d negative_control_detected=%s" % (
        len(FUNCS), len(selected), comp_ok, sem_ok, len(mismatches), negative_control))
    for r in rows:
        print("SEM %s %s compiler=%s match=%s out=%s orig=%s" % (
            r["fn"], r["cls"], r["compiler_ok"], r["semantic_match"],
            r["output"], r["orig_output"]))
    if mismatches:
        for r in mismatches:
            print("NATIVE-SEM FINDING %s %s compiler_ok=%s semantic_match=False" % (
                r["fn"], r["cls"], r["compiler_ok"]))
    print("NATIVE-SEM", "PASS" if ok else "FAIL")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
