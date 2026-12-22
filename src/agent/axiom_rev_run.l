;;; G-COMPETING-AXIOM-REVISION driver: actual DLM REPL stdin.
(emit "AXR-READY" (dlm 'status))
(emit "AXR-OUT" (dlm 'repl))
(emit "AXR-END" (axr-close-status))
