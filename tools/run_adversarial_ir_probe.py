#!/usr/bin/env python3
"""dlm v0.0592 — adversarial soundness-gap probes against ir_proof.l (v0015)."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
FIX = OUT / "adv_cases.l"
FIXTURES = {
 "dominance": r'''
(define MARU-ADV-DOM
  (list 'fn "dom" "i32"
    (list (list "i1" "%c"))
    (list
      (list 'block "entry" (list (list 'br (list "a" "b") "%c")))
      (list 'block "a" (list (list 'add "%x" "i32" 1 2) (list 'br (list "join"))))
      (list 'block "b" (list (list 'br (list "join"))))
      (list 'block "join" (list (list 'add "%y" "i32" "%x" 1) (list 'ret "i32" "%y"))))))
''',
 "null_icmp": r'''
(define MARU-ADV-NULL
  (list 'fn "nullcmp" "i1"
    (list (list "i64" "%x"))
    (list
      (list 'block "entry"
        (list (list 'icmp "%c" "i1" "i64" "eq" "%x" "null")
              (list 'ret "i1" "%c"))))))
''',
 "void_indirect": r'''
(define MARU-ADV-VOID
  (list 'fn "voidind" "i32"
    (list (list "ptr" "%fp"))
    (list
      (list 'block "entry"
        (list (list 'call "%r" "void" "%fp" () "indirect")
              (list 'ret "i32" 0))))))
''',
}
LL = {
 "dominance": '''define i32 @dom(i1 %c) {
entry:
  br i1 %c, label %a, label %b
a:
  %x = add i32 1, 2
  br label %join
b:
  br label %join
join:
  %y = add i32 %x, 1
  ret i32 %y
}
''',
 "null_icmp": '''define i1 @nullcmp(i64 %x) {
entry:
  %c = icmp eq i64 %x, null
  ret i1 %c
}
''',
 "void_indirect": '''define i32 @voidind(ptr %fp) {
entry:
  %r = call void %fp()
  ret i32 0
}
''',
}


def main():
    OUT.mkdir(exist_ok=True)
    lines = ["(define MARU-IR-EXTERNALS ())"]
    for name, body in FIXTURES.items():
        lines.append(body)
    lines.append("(define MARU-ADV-CASES (list " + " ".join(
        '(list "%s" MARU-ADV-%s)' % (name, {"dominance":"DOM","null_icmp":"NULL","void_indirect":"VOID"}[name])
        for name in FIXTURES) + "))")
    FIX.write_text("\n".join(lines) + "\n")
    llpaths = {}
    for name, text in LL.items():
        p = OUT / ("adv_" + name + ".ll")
        p.write_text(text)
        r = subprocess.run(["opt", "-passes=verify", "-disable-output", str(p)],
                           capture_output=True, text=True)
        llpaths[name] = {"path": str(p), "opt_ok": r.returncode == 0,
                         "err": (r.stderr + r.stdout).splitlines()[0] if (r.stderr + r.stdout).strip() else ""}
    cmd = "source tools/maru_env.sh && timeout 60 \"$MARU\" $FILES src/agent/ir_adversarial_run.l"
    p = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True,
                       text=True, timeout=90)
    (OUT / "ir_adversarial_run.txt").write_text(p.stdout + p.stderr)
    if p.returncode != 0:
        print("ADV-PROBE FAIL run rc=%d" % p.returncode); print(p.stdout + p.stderr); sys.exit(1)
    results = {}
    for m in re.finditer(r"@@ADV (\S+) \((.*?)\)@@", p.stdout):
        name, status = m.group(1), m.group(2)
        results[name] = {"proof_reject": ("irbuild fail" in status), "proof_status": status}
    rows = {}
    false_accept = 0
    for name in FIXTURES:
        info = llpaths[name]
        pr = results.get(name, {}).get("proof_reject", False)
        if not info["opt_ok"] and not pr:
            false_accept += 1
        rows[name] = {"opt_ok": info["opt_ok"], "opt_err": info["err"],
                      "proof_reject": pr, "proof_status": results.get(name, {}).get("proof_status", "")}
    out = {"cases": len(FIXTURES), "false_acceptance": false_accept, "rows": rows,
           "pass": false_accept == 0}
    (OUT / "adversarial_ir_probe.json").write_text(json.dumps(out, indent=2))
    for name, r in rows.items():
        print("ADV %s opt_reject=%s proof_reject=%s proof_msg=%s" % (
            name, not r["opt_ok"], r["proof_reject"], r["proof_status"][:120]))
    print("ADV-PROBE false_acceptance=%d PASS=%s" % (false_accept, out["pass"]))
    # report only; gate checks pass outside after proof fix
    sys.exit(0 if out["pass"] else 1)


if __name__ == "__main__":
    main()
