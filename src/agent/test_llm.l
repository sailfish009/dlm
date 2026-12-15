;; 모의 LLM 왕복 (LLM_MOCK=1 프록시)
(emit "REPLY" (llm-ask "hello"))
(emit "BYTES" (l-len (list (memory-block/at rb 0))))
