# DLM v0.0911 - final REPL code retrieval integration

Base: `/research/dlm_v0.0910` (all pre-existing files preserved byte-identical).
Approved additions (only these files are new/modified):
- `src/dlm/cyclic_0911.l` (from cyclic_v0.0001 checker, pinned)
- `src/dlm/nd_0911.l` (from cyclicsearch_v0.0001 Screamer-core subset, pinned)
- `src/dlm/search_0911.l` (from cyclicsearch_v0.0001 bounded/resumable search, pinned)
- `src/dlm/replcode_0911.l` (from replcode_v0.0005 final retrieval module, pinned)
- `channel_guide.lst` (append four approved modules)
- `README.md` (add v0.0911 section)
- `docs/release-0911.md`, `00-prereg-0911.sh`

Runtime dependency disclosure: code retrieval requires the public material pack
`/research/models/replcode_material_0002` and frozen v4 weights
`/research/models/replcode_material_0004/frozen_weights_0004.txt`; no oracle or
request/answer labels are read by runtime. Capability is extractive only and
inherits v5 mixed/limited results (top1 122/134, topK recall 123/129, six
diagnostic v1-style acceptance false abstains).
