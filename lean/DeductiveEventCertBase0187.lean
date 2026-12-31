-- neurosym v0.0187 / DLM v0.0900 — transition/event certificate replay base.
-- Intended to be concatenated after lean/MaruTraceBase0887.lean (reuses applyWrites
-- and dlm_proof_store_writes_preserve_answers). Structural replay only; SHA-256
-- hash binding is an opaque String equality, not a proven cryptographic primitive.
inductive CertOp | promote | retract deriving DecidableEq, Repr
structure CertEvent where
  seq : Nat
  op : CertOp
  key : Nat
  deriving DecidableEq, Repr

def certMem (k : Nat) (xs : List Nat) : Bool := xs.any (fun x => x == k)

def certInsert (k : Nat) (xs : List Nat) : List Nat :=
  if certMem k xs then xs else k :: xs

def certRemove (k : Nat) (xs : List Nat) : List Nat :=
  xs.filter (fun x => x != k)

def certReplayActive (evs : List CertEvent) : List Nat :=
  evs.foldl (fun acc e =>
    match e.op with
    | .promote => certInsert e.key acc
    | .retract => certRemove e.key acc) []

def certReplayRetracted (evs : List CertEvent) : List Nat :=
  evs.foldl (fun acc e =>
    match e.op with
    | .promote => certRemove e.key acc
    | .retract => certInsert e.key acc) []

def certSeqOkFrom (i : Nat) : List CertEvent → Bool
  | [] => true
  | e :: es => (e.seq == i) && certSeqOkFrom (i + 1) es

def certSeqOk (evs : List CertEvent) : Bool := certSeqOkFrom 1 evs
