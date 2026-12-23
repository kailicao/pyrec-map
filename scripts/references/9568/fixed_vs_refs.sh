#!/bin/bash
# fixed_vs_refs.sh EXE LABEL SET: runs every case of SET (suite: YREC's testsuite; mu: the made-up cases) with the
# Fortran EXE, a build of YREC with a fix, and compares each with its reference at 9568e13
# (references/9568e13_cardinal/suite, made by the whole checks); results in heb/fixed/LABEL-SET/results.tsv (case,
# identical or not, the differing files' count).
set -u
exe=$1; label=$2; set=$3
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
B=$P/pyrec/bench
JS="${JOBSLOT:-}"   # a command prefix that limits how many heavy jobs run at once (empty: each runs directly)
if [ "$set" = suite ]; then D=$P/yrec/testsuite; else D=$P/bugs/namelists; fi
REF=$SCRATCH/references/9568e13_cardinal/suite
O=$SCRATCH/heb/fixed/$label-$set
[ -e "$O" ] && { echo "$O exists"; exit 2; }
mkdir -p "$O"
cd "$D" || exit 1
for c in $(ls *.nml1 | sed 's/\.nml1$//'); do
  n=$(echo "$D/$c" | md5sum | cut -c1-8)
  ( $JS timeout 7200 bash $B/run_case.sh "$exe" "$D/$c.nml1" "$D/$c.nml2" "$O/f-$n" > /dev/null 2>&1
    if [ -d "$REF/$n" ]; then
      python3 $B/compare.py "$REF/$n" "$O/f-$n" > "$O/$c.txt"
      d=$(grep -c -E '^(DIFFERS|MISSING)' "$O/$c.txt")
      [ "$d" = 0 ] && cmp -s <(cut -d' ' -f2 "$REF/$n/status.txt") <(cut -d' ' -f2 "$O/f-$n/status.txt") && v=identical || v=differs
    else v=noref; d=-; fi
    printf '%s\t%s\t%s\n' "$c" "$v" "$d" >> "$O/results.tsv" ) &
  while [ "$(jobs -rp | wc -l)" -ge 24 ]; do wait -n; done
done
wait
echo "$label $set: $(grep -c '	identical	' "$O/results.tsv") identical of $(wc -l < "$O/results.tsv")"
