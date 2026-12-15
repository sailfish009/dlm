(emit "CP-LOAD" (meta-line (ds-tokens ":load out/repl_store.txt")))
(emit "CP-SENTS" (l-len pv-sentences))
(emit "CP-NEGS" (l-len pv-negs))
(emit "CP-HOLDS" (dlm 'holds "can" "alice" "read" "report"))
