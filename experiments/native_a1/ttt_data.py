"""Tic-Tac-Toe 데이터를 Maru 사실로 변환한다(학습은 Maru에서)."""
import hashlib, json
from pathlib import Path

ROOT = Path("/research"); A = ROOT / "active_policy_v0.0001"
raw = (A / "state/w1b-ttt.csv").read_bytes()
man = json.loads((A / "state/w1b-manifest.json").read_text())
assert hashlib.sha256(raw).hexdigest() == man["raw_sha256"]
d = json.loads((A / "state/w1b-ttt.json").read_text())
X, y = d["X"], d["y"]
def val(v): return "positive" if v == 1 else "negative"
def rows(idx):
    return [(X[i], val(y[i])) for i in idx]
def emit(name, rows_):
    out = [f"(define {name} (list"]
    for xs, lab in rows_:
        out.append('  (list (list "_" ' + " ".join(f'"{v}"' for v in xs) + f') "{lab}")')
    out.append("))")
    return "\n".join(out)
head = ["(define NARITY 9)",
        "(define NDOM (list () " + " ".join(['(list "x" "o" "b")'] * 9) + "))",
        '(define NBAD "negative")', '(define NGOOD "positive")',
        '(define NDEFAULT "negative")']
text = "\n".join(head + [emit("TTT-TRAIN", rows(d["train"])),
                          emit("TTT-TEST", rows(d["test"]))]) + "\n"
(A / "state/ttt-native.l").write_text(text)
print("TRAIN", len(d["train"]), "TEST", len(d["test"]))
