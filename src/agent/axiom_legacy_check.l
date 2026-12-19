;;; old-format save compatibility: no axiom lines -> empty axiom state.
(emit "PX-L-READY" (dlm 'status))
(emit "PX-L-OUT" (dlm 'repl))
(emit "PX-L-AX" (list (l-len pv-axioms) (ax-log-count) pv-ax-turn pv-ax-sources))
