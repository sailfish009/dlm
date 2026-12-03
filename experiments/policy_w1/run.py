"""dlm 0.0285: W1에서 학습한 규칙을 Maru 커널로 실행/철회 검증한다."""
import hashlib, json, subprocess, sys
from pathlib import Path
import numpy as np

ROOT = Path("/research")
A = ROOT / "active_policy_v0.0001"
HERE = Path(__file__).resolve().parent
MARU = ROOT / "dlm_v0.0285/maru-compiler"
FILES = [str(ROOT / "dlm_v0.0285/src/maru/boot.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/logic.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/infer.l"),
         str(ROOT / "dlm_v0.0285/src/dlm/policy.l"),
         str(HERE / "start.l")]

DATA = json.loads((A / "state/w1-data.json").read_text())
W1 = json.loads((A / "logs/w1.json").read_text())
X = np.array(DATA["X"], float); y = np.array(DATA["y"], int)
tr = np.array(DATA["train"]); te = np.array(DATA["test"])
bins = [np.quantile(X[tr, f], [1/3, 2/3]) for f in range(X.shape[1])]
def disc(f, v):
    return 0 if v <= bins[f][0] else (1 if v <= bins[f][1] else 2)
rules = W1["rule_list"]
def preds(rs):
    out = []
    for i in te:
        hit = any(all(disc(f, X[i, f]) == b for f, b in r) for r in rs)
        out.append(0 if hit else 1)
    return np.array(out)
py = preds(rules)

subprocess.run([sys.executable, str(HERE / "build.py")], check=True,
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

assert counts and len(kernel) == len(te) and len(nec) == len(rules), (counts, len(kernel), len(nec))
kids = [k for k, _ in kernel]; kpred = np.array([v for _, v in kernel])
assert kids == [f"q{k:03d}" for k in range(len(te))]
agree = float((kpred == py).mean())
acc = (counts["tp"] + counts["tn"]) / counts["n"]
assert round(acc, 4) == W1["accuracy"], (acc, W1["accuracy"])
assert counts["tp"] == 64 and counts["fp"] == 11 and counts["fn"] == 0, counts
# 철회: 규칙 i를 제거했을 때 Python과 Maru의 예측 변화 수가 같아야 한다
py_nec = [int((preds([r for j, r in enumerate(rules) if j != i]) != py).sum())
          for i in range(len(rules))]
assert py_nec == nec, (py_nec, nec)
assert agree == 1.0
out = {"n": counts["n"], "tp": counts["tp"], "fp": counts["fp"],
       "fn": counts["fn"], "tn": counts["tn"], "accuracy": round(float(acc), 4),
       "kernel_agree": agree, "necessity_changes": nec,
       "python_necessity": py_nec, "rules": len(rules)}
(A / "logs/w1-maru.json").write_text(json.dumps(out, ensure_ascii=False, indent=2))
print(f"W1-MARU n={counts['n']} tp={counts['tp']} fp={counts['fp']} "
      f"fn={counts['fn']} tn={counts['tn']} acc={acc:.4f}")
print("NECESSITY " + " ".join(map(str, nec)) + " agree=1.000")
print("V-0285-W1-MARU-PASS (dlm 0.0285 커널이 W1 규칙/철회를 재현)")
