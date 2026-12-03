"""dlm 0.0285: Tic-Tac-Toe 규칙을 Maru 커널로 실행/철회 검증."""
import hashlib, json, subprocess, sys
from pathlib import Path
import numpy as np

ROOT = Path("/research"); A = ROOT / "active_policy_v0.0001"
HERE = Path(__file__).resolve().parent
MARU = ROOT / "dlm_v0.0285/maru-compiler"
FILES = [str(ROOT / "dlm_v0.0285/src/maru/boot.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/logic.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/infer.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/policy.l"),
         str(HERE / "start_ttt.l")]
d = json.loads((A / "state/w1b-ttt.json").read_text())
man = json.loads((A / "state/w1b-manifest.json").read_text())
W1 = json.loads((A / "logs/w1b.json").read_text())
assert hashlib.sha256((A / "state/w1b-ttt.json").read_text().encode()).hexdigest() == man["json_sha256"]
X = d["X"]; y = np.array(d["y"], int); te = d["test"]
rules = W1["rule_list"]
def preds(rs):
    return np.array([0 if any(all(X[i][f] == v for f, v in r) for r in rs) else 1
                     for i in te])
py = preds(rules)
subprocess.run([sys.executable, str(HERE / "build_ttt.py")], check=True,
               capture_output=True, text=True)
p = subprocess.run([str(MARU)] + FILES, cwd=str(ROOT), capture_output=True, text=True)
if p.returncode != 0:
    raise RuntimeError(p.stdout + p.stderr)
counts, kernel, nec = None, [], []
for line in p.stdout.splitlines():
    t = line.split()
    if t[:1] == ["W1"]:
        counts = {k: int(v) for k, v in (x.split("=") for x in t[1:])}
    elif t[:1] == ["P"]:
        kernel.append((t[1], int(t[2])))
    elif t[:1] == ["N"]:
        nec.append(int(t[2]))
assert counts and len(kernel) == len(te) and len(nec) == len(rules)
kpred = np.array([v for _, v in kernel])
assert [k for k, _ in kernel] == [f"q{k:03d}" for k in range(len(te))]
agree = float((kpred == py).mean())
acc = (counts["tp"] + counts["tn"]) / counts["n"]
assert round(acc, 4) == W1["accuracy"], (acc, W1["accuracy"])
assert counts["tp"] == 97 and counts["fp"] == 3 and counts["fn"] == 3, counts
py_nec = [int((preds([r for j, r in enumerate(rules) if j != i]) != py).sum())
          for i in range(len(rules))]
assert py_nec == nec, (py_nec, nec)
assert agree == 1.0
out = {"n": counts["n"], "tp": counts["tp"], "fp": counts["fp"], "fn": counts["fn"],
       "tn": counts["tn"], "accuracy": round(float(acc), 4), "kernel_agree": agree,
       "necessity_changes": nec, "python_necessity": py_nec, "rules": len(rules)}
(A / "logs/w1b-maru.json").write_text(json.dumps(out, ensure_ascii=False, indent=2))
print(f"W1B-MARU n={counts['n']} tp={counts['tp']} fp={counts['fp']} "
      f"fn={counts['fn']} tn={counts['tn']} acc={acc:.4f}")
print("NECESSITY " + " ".join(map(str, nec)) + " agree=1.000")
print("V-0285-W1B-MARU-PASS (dlm 0.0285 커널이 Tic-Tac-Toe 규칙/철회를 재현)")
