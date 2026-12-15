(emit "CP-F1" (dlm 'read "alice can read report"))
(emit "CP-F2" (dlm 'read "no one can write report"))
(emit "CP-SAVE" (meta-line (ds-tokens ":save out/repl_store.txt")))
(emit "CP-ST" (l-len pv-sentences))
