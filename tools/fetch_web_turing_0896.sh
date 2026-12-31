#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
DIR=data/web_turing_0896
mkdir -p "$DIR"
fetch(){
  local title="$1" slug="$2"
  local url="https://en.wikipedia.org/w/api.php?action=query&prop=extracts&explaintext=1&redirects=1&format=json&titles=${title}"
  curl -L --max-time 45 -sS "$url" -o "$DIR/${slug}.json"
  jq -r '.query.pages[] | .extract // ""' "$DIR/${slug}.json" > "$DIR/${slug}.txt"
  printf '%s\t%s\n' "$slug" "$url" >> "$DIR/sources.tsv"
}
: > "$DIR/sources.tsv"
fetch 'Turing_test' 'turing_test'
fetch 'ELIZA' 'eliza'
fetch 'Loebner_Prize' 'loebner_prize'
fetch 'Chinese_room' 'chinese_room'
# provenance manifest and hashes
: > "$DIR/manifest.tsv"
for f in turing_test eliza loebner_prize chinese_room; do
  printf '%s\tjson_sha256=%s\ttxt_sha256=%s\tbytes=%s\n' "$f" \
    "$(sha256sum "$DIR/$f.json" | awk '{print $1}')" \
    "$(sha256sum "$DIR/$f.txt" | awk '{print $1}')" \
    "$(wc -c < "$DIR/$f.txt" | tr -d ' ')" >> "$DIR/manifest.tsv"
done
# build QA pairs from fetched text (first matching sentence; provenance kept)
clean(){ tr '\n\t' '  ' | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//'; }
first_sentence(){ (set +o pipefail; grep -oE "$1" "$2" | head -1) | clean; }
q1="What is the Turing test?"
a1=$(first_sentence '[^.]*Turing test[^.]*\.' "$DIR/turing_test.txt")
q2="What is ELIZA?"
a2=$(first_sentence '[^.]*ELIZA is[^.]*\.' "$DIR/eliza.txt")
q3="Who created ELIZA?"
a3=$(first_sentence '[^.]*Joseph Weizenbaum[^.]*\.' "$DIR/eliza.txt")
q4="What is the Loebner Prize?"
a4=$(first_sentence '[^.]*Loebner Prize[^.]*\.' "$DIR/loebner_prize.txt")
q5="What is the Chinese room?"
a5=$(first_sentence '[^.]*Chinese room[^.]*\.' "$DIR/chinese_room.txt")
printf '%s\t%s\n' "$q1" "$a1" > data/web_turing_pairs_0896.tsv
printf '%s\t%s\n' "$q2" "$a2" >> data/web_turing_pairs_0896.tsv
printf '%s\t%s\n' "$q3" "$a3" >> data/web_turing_pairs_0896.tsv
printf '%s\t%s\n' "$q4" "$a4" >> data/web_turing_pairs_0896.tsv
printf '%s\t%s\n' "$q5" "$a5" >> data/web_turing_pairs_0896.tsv
sha256sum data/web_turing_pairs_0896.tsv | awk '{print "pairs_sha256="$1}' >> "$DIR/manifest.tsv"
echo "WEB_FETCH_OK pages=4 pairs=$(wc -l < data/web_turing_pairs_0896.tsv | tr -d ' ')"
