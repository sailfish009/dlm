;;; dlm 0.0476: :ask 가 모델 응답을 커널에 투입하는 경로 (모의 LLM)
(emit "ASK-1" (ask-ingest "bob can read summary"))
(emit "ASK-N" (l-len pv-sentences))
(emit "ASK-ATOMS" (l-len (pv-closed)))
