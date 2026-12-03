"""W1b Tic-Tac-Toe 규칙/샘플을 dlm 0.0285 probe로 변환."""
import hashlib, json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
A = ROOT / "active_policy_v0.0001"
d = json.loads((A / "state/w1b-ttt.json").read_text())
man = json.loads((A / "state/w1b-manifest.json").read_text())
W1 = json.loads((A / "logs/w1b.json").read_text())
assert hashlib.sha256((A / "state/w1b-ttt.json").read_text().encode()).hexdigest() == man["json_sha256"]
te = d["test"]; X = d["X"]; y = d["y"]
reqs = [(f"q{k:03d}", [X[i][f] for f in range(9)]) for k, i in enumerate(te)]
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
    args = [f'"{conds[i]}"' if i in conds else f"(list 'var 'v{i})" for i in range(9)]
    body = "(l-atom 'rec (list (list 'var 'r) " + " ".join(args) + "))"
    head = "(l-atom 'neg (list (list 'var 'r)))"
    lines.append(f"  (l-rule {head} (list {body}))")
lines.append("))")
lines.append("(define TRUTH (list")
for rid, lab in truth:
    lines.append(f'  (list "{rid}" {lab})')
lines.append("))")
(A / "state/policy_w1b.l").write_text("\n".join(lines) + "\n")
print("REQS", len(reqs), "RULES", len(specs), "TRUTH", len(truth))
