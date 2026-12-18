# Release 0.0518 — web text preprocessing v2 + source provenance

## From the review (priority 1, first part)
- **`<script>`/`<style>` bodies were kept.** `strip-walk` removed only characters between `<` and `>`.
- **No sentence boundary splitting.** A one-line document with four sentences (`v2_oneline.txt`)
  stayed one line and was declined 0/3.
- **No provenance.** `https-read` returned counts only; a document could not be named or withdrawn.

## Changes (`src/agent/agent.l`)
- `clean-html` = `strip-html-loop` (removes `<script>…</script>`, `<style>…</style>`, and normal tags,
  case-insensitive tag names) then `decode-loop` (decodes `&amp; &lt; &gt; &quot; &apos; &nbsp;`).
- `split-sents` / `sents-of-lines`: split on `.` `;` `?` `!` followed by space/EOL.
- `https-read` with `strip=1` now runs `clean-html` → lines → sentence split → `ingest-lines`.
  The `strip=0` path is untouched (all earlier acceptance numbers reproduce unchanged).
- `pv-sources`: each stripped fetch appends `(path bytes lines ok)`; new REPL command `:sources`.

## Measured (new fixture `data/www/v2_script.txt` + existing `v2_oneline.txt`)
    W-SCRIPT  (https bytes 248 lines 6 ok 4 other 2 atoms 4)
    W-HIDDEN-READ  ()      ; "alice can read report" inside <script> is NOT ingested
    W-HIDDEN-WRITE ()      ; "alice can write report" inside <style> is NOT ingested
    W-VISIBLE (true true true true)   ; carol/bob/blocked sentences from one paragraph
    W-ONELINE (https bytes 129 lines 6 ok 4 other 2 atoms 5)   ; was 0 ok before
    W-SOURCES 2

`G-HTML2` added to `verify_tls.sh`. Existing TLS blocks pass unchanged (69 agent gates, V0518 suites,
self-host fixed point generation 1).

## Still open (review priorities)
- Hostname + CA-validated TLS (DNS/SNI/CA chain); current fetch is IP + pinned cert + fixed `Host:`.
- Open-predicate extraction and dynamic round trip ([B]).
- Self-supervised held-out gate on web observations, MDL penalty, mixed/recursive candidate space ([A]).
- Structure-generalising scorer across axes ([C]).
