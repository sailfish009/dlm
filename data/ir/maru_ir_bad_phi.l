;;; maru_ir_subset.l — structured S-expression subset of actual Maru LLVM IR.
;;; Source: /research/maru_v0.0006/runtime/maru-socket.ll (snippets in data/ir/maru_subset_source.ll).
(define MARU-IR-EXTERNALS
  (list (list "m_car.code" "ptr" (list "ptr"))))
(define MARU-IR-SUBSET
  (list
(list 'fn "memset" "ptr"
  (list (list "ptr" "%dst") (list "i32" "%val") (list "i64" "%len"))
  (list
    (list 'block "entry"
      (list (list 'gep "%end" "ptr" "%dst" "%len")
            (list 'trunc "%val8" "i32" "i8" "%val")
            (list 'br (list "loop"))))
    (list 'block "loop"
      (list (list 'phi "%cur" "ptr" (list (list "%dst" "entry") (list "%next" "store")))
            (list 'icmp "%done" "i1" "ptr" "eq" "%cur" "%end")
            (list 'br (list "exit" "store") "%done")))
    (list 'block "store"
      (list (list 'store "i8" "%val8" "%cur")
            (list 'gep "%next" "ptr" "%cur" "i64" 1)
            (list 'br (list "loop"))))
    (list 'block "exit"
      (list (list 'ret "ptr" "%dst"))))
  "f89172c2e1e1192c1906dc5c8aae8039c0b42341c2e5fd3d9b862992fba81ad0")
(list 'fn "strlen" "i64"
  (list (list "ptr" "%str"))
  (list
    (list 'block "entry"
      (list (list 'br (list "loop"))))
    (list 'block "loop"
      (list (list 'phi "%cur" "ptr" (list (list "%str" "entry") (list "%next" "store")))
            (list 'load "%ch" "i8" "%cur")
            (list 'icmp "%zero" "i1" "i8" "eq" "%ch" 0)
            (list 'gep "%next" "ptr" "%cur" "i64" 1)
            (list 'br (list "exit" "loop") "%zero")))
    (list 'block "exit"
      (list (list 'phi "%endptr" "ptr" (list (list "%cur" "loop")))
            (list 'ptrtoint "%start" "ptr" "i64" "%str")
            (list 'ptrtoint "%end" "ptr" "i64" "%endptr")
            (list 'sub "%len" "i64" "%end" "%start")
            (list 'ret "i64" "%len"))))
  "5c7d1fe3a51caa667dd5cbf02723efd980ebdad249f27e5a002ca67c2d3adb85")
(list 'fn "m_caar.code" "ptr"
  (list (list "ptr" "%x"))
  (list
    (list 'block "entry"
      (list (list 'call "%r1" "ptr" "m_car.code" (list "%x") "normal")
            (list 'tailcall "%r3" "ptr" "m_car.code" (list "%r1"))
            (list 'ret "ptr" "%r3"))))
  "63e1d088166d338c23f5e24c724973c863e9f3245d0ab15962382c8e65ea425f")
))
