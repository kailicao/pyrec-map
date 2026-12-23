#!/bin/bash
# examples_stage_9568.sh: every case of YREC's examples/ (the clone yrec/, at 9568e13) as a namelist pair, staged in
# the run files' folder (heb/examples-9568/<folder>/, one folder per folder of examples/ that holds .nml1 files; nested
# ones as a__b), so that pyrec's bench scripts (lib.sh's cases(), run_case.sh) take them as they take testsuite/:
# CASE.nml1 a link to the case's file, CASE.nml2 a link to the case's own .nml2 or, where it has none, to the folder's
# shared one (<folder>.nml2, as the folder's runs use it). The namelists are YREC's own, unchanged; the class exercise
# of exercise_2 names its files relative to the working folder in an older layout (input/, startmodels/), so it is
# staged as it is and its runs show what YREC does with it. Prints the folders and their counts.
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
Y=$P/yrec/examples
D=$SCRATCH/heb/examples-9568
rm -rf "$D"; mkdir -p "$D"
find "$Y" -name '*.nml1' -printf '%h\n' | sort -u | while read -r dir; do
  rel=${dir#"$Y"/}; name=${rel//\//__}
  mkdir -p "$D/$name"
  shared="$dir/$(basename "$dir").nml2"
  n=0; missing=0
  for f in "$dir"/*.nml1; do
    c=$(basename "$f" .nml1)
    ln -s "$f" "$D/$name/$c.nml1"
    if [ -f "$dir/$c.nml2" ]; then ln -s "$dir/$c.nml2" "$D/$name/$c.nml2"
    elif [ -f "$shared" ]; then ln -s "$shared" "$D/$name/$c.nml2"
    else missing=$((missing + 1)); rm "$D/$name/$c.nml1"; echo "no .nml2 for $rel/$c" >&2; continue; fi
    n=$((n + 1))
  done
  printf '%s\t%d\n' "$name" "$n"
done
