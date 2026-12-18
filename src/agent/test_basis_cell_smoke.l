(emit "BC-INIT" (list (bc-cell-count) (bc-active-count) *bc-cap*))
(emit "BC-SCHEMA" (bc-schema-str (l-rule (l-atom 'country (list (l-var 'x))) (list (l-atom 'in (list (l-var 'x) (l-var 'y))) (l-atom 'continent (list (l-var 'y)))))))
