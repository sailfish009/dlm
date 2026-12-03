#!/usr/bin/env bash
# 다양한 주제의 Wikipedia 문서를 고정 목록으로 캐시한다(결정적, 1회).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p corpus/pages
UA='dlm-research-corpus/1.0 (offline cache)'
PAGES=(
  Causality Feedback Mechanism_engineering Thermodynamics Entropy Photosynthesis
  Enzyme Immune_system Vaccination Antibiotic_resistance Evolution Natural_selection
  Plate_tectonics Volcano Earthquake Erosion Climate_change Greenhouse_effect
  Inflation Interest_rate Supply_and_demand Recession Bank_run
  Neuron Neurotransmitter Memory Sleep_deprivation
  Cellular_respiration Mutation Gene_expression
  Oxidation Combustion Rust Catalysis Corrosion
  Population_growth Predation Carrying_capacity Ecosystem
  # 0.0284: 개념-원인-결과가 반복되는 문서쌍을 의도적으로 함께 수집
  Global_warming Climate_change Greenhouse_gas Carbon_dioxide Deforestation
  Antibiotic_resistance Antimicrobial_resistance Antibiotic Vaccine Vaccination
  Immunity_medical Immune_system Infection Pathogen
  Inflation Monetary_policy Interest_rate Central_bank Recession
  Subduction Fault_geology Plate_tectonics Earthquake Tsunami
  Cellular_respiration Chlorophyll Photosynthesis Adenosine_triphosphate
  Evolution Mutation Natural_selection Speciation Gene
  Synapse Neurotransmitter Neuron Dopamine Action_potential
  Combustion Corrosion Rust Oxidation Catalysis
  Predation Carrying_capacity Population_growth Ecosystem Extinction
  Bank_run Recession Liquidity_crisis Deposit_insurance
)
: > corpus/manifest.tsv
for p in "${PAGES[@]}"; do
  url="https://en.wikipedia.org/wiki/${p}"
  out="corpus/pages/${p}.html"
  if [ ! -s "$out" ]; then
    code=$(curl -sS -m 25 -A "$UA" -o "$out" -w '%{http_code}' "$url" || echo 000)
    if [ "$code" != "200" ]; then rm -f "$out"; echo "SKIP $code $url" >&2; continue; fi
  fi
  bytes=$(stat -c %s "$out")
  sha=$(sha256sum "$out" | cut -d' ' -f1)
  printf "%s\t%s\t%s\t%s\n" "$url" "$sha" "$bytes" "$(date -u +%FT%TZ)" >> corpus/manifest.tsv
done
sort -u corpus/manifest.tsv -o corpus/manifest.tsv
echo "FETCHED $(wc -l < corpus/manifest.tsv) pages"
