#!/bin/bash
# =============================================================================
# run_lec.sh <genus_run_dir> <tag>
#   Conformal LEC: RTL (golden) vs Genus netlist (revised) with the
#   Genus-generated two-stage dofile (RTL -> fv_map -> final netlist).
#   bash scripts/cds.sh bash scripts/lec/run_lec.sh <dir> <tag>
# =============================================================================
run=$1; tag=$2
out=results_cadence/lec/$tag
mkdir -p "$out"
lec -XL -nogui -64 -dofile "$run/rtl2final.lec.do" > "$out/lec_console.log" 2>&1
cp "$run/lec.log" "$run/rtl2final.lec.do" "$out/" 2>/dev/null
grep -E "Compare Results|Compare result|Non-equivalent points|Total Equivalent|Hierarchical Compare Result" \
     "$out/lec_console.log" | sort -u > "$out/lec_summary.txt"
echo "$tag: $(grep -c 'Compare Results:.*PASS' $out/lec_console.log) PASS lines, $(grep -c 'Non-equivalent points do not exist' $out/lec_console.log) 'no non-equivalent'"
