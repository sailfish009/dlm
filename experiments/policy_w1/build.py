"""W1 규칙/샘플을 dlm 0.0285 커널용 probe로 변환한다."""
import hashlib, json
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[3]
A = ROOT / "active_policy_v0.0001"
DATA = json.loads((A / "state/w1-data.json").read_text())
MAN = json.loads((A / "state/w1-manifest.json").read_text())
W1 = json.loads((A / "logs/w1.json").read_text())
assert hashlib.sha256((A / "state/w1-data.json").read_text().encode()).hexdigest() == MAN["sha256"]

X = np.array(DATA["X"], float); y = np.array(DATA["y"], int)
tr = np.array(DATA["train"]); te = np.array(DATA["test"])
bins = [np.quantile(X[tr, f], [1/3, 2/3]) for f in range(X.shape[1])]
def disc(f, v):
    return 0 if v <= bins[f][0] else (1 if v <= bins[f][1] else 2)
reqs = [(f"q{k:03d}", [str(disc(f, X[i, f])) for f in range(X.shape[1])])
        for k, i in enumerate(te)]
truth = [(f"q{k:03d}", int(y[i])) for k, i in enumerate(te)]
specs = W1["rule_list"]
assert len(specs) == W1["rules"]
lines = ["(define REQS (list"]
for rid, b in reqs:
    lines.append(f'  (list "{rid}" ' + " ".join(f'"{x}"' for x in b) + ")")
lines.append("))")
lines.append("(define RULES (list")
for s in specs:
    conds = dict(s)
    args = []
    for i in range(30):
        if i in conds:
            args.append(f'"{conds[i]}"')
        else:
            args.append(f"(list 'var 'v{i})")
    body = "(l-atom 'rec (list (list 'var 'r) " + " ".join(args) + "))"
    head = "(l-atom 'malig (list (list 'var 'r)))"
    lines.append(f"  (l-rule {head} (list {body}))")
lines.append("))")
lines.append("(define TRUTH (list")
for rid, lab in truth:
    lines.append(f'  (list "{rid}" {lab})')
lines.append("))")
(A / "state/policy_w1.l").write_text("\n".join(lines) + "\n")
print("REQS", len(reqs), "RSPECS", len(specs), "TRUTH", len(truth))
