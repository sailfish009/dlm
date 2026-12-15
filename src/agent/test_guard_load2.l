;;; 재적재 멱등: 같은 프로세스에서 load 를 두 번 해도 guard 가 누적되지 않는다.
(emit "GL-RULE" (dlm 'ingest "t0" (list "if" "someone" "can" "read" "summary" "then" "someone" "can" "read" "budget")))
(emit "GL-FACT" (dlm 'ingest "t1" (list "bob" "can" "read" "summary")))
(emit "GL-GUARD" (dlm 'ingest "t2" (list "someone" "can" "read" "budget" "unless" "someone" "is" "blocked")))
(emit "GL-SAVE" (dlm 'save "out/gl_store.txt"))
(emit "GL-L1" (dlm 'load "out/gl_store.txt"))
(emit "GL-L1G" (l-len pv-sguards))
(emit "GL-L2" (dlm 'load "out/gl_store.txt"))
(emit "GL-L2G" (l-len pv-sguards))
