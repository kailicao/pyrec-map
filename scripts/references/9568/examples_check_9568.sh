#!/bin/bash
# examples_check_9568.sh LABEL REF [FOLDER...]: YREC's example cases (staged by examples_stage_9568.sh in
# heb/examples-9568/), each run by YREC at 9568e13 (heb/dev9568) as a reference, made once into the reference set, and
# by pyrec at its commit REF (a branch or commit of pyrec/, exported with git archive, so that the working tree may
# change meanwhile), every output file compared (bench's compare.py), as check_suite_9568.sh does for the test suite.
# The reference set: references/9568e13_cardinal/examples/ in the run files' folder (lib.sh's key folders); pyrec's
# runs and the comparisons: heb/check-LABEL/<folder>/. Each case's line in heb/check-LABEL/<folder>/survey/results.tsv:
# case, Fortran's seconds, pyrec's seconds, Fortran's exit, pyrec's exit, verdict, files the same, files differing.
# A case with a line is not run again (the script resumes after a cut). With STAGED set to class_stage.sh's folder
# (heb/examples-9568-supplied), the same on the class exercises staged with their inputs supplied.
set -u
label=$1; ref=$2; shift 2
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
H=$SCRATCH/heb
SCR=$H/check-$label
export BENCH_REF=$SCRATCH/references/9568e13_cardinal/examples
mkdir -p "$SCR/numba" "$BENCH_REF"
if [ ! -d "$SCR/src/pyrec" ]; then
  mkdir -p "$SCR/src"
  git -C "$P/pyrec" archive "$ref" | tar -x -C "$SCR/src"
  git -C "$P/pyrec" rev-parse "$ref" > "$SCR/src-commit.txt"
fi
JS="${JOBSLOT:-}"   # a command prefix that limits how many heavy jobs run at once (empty: each runs directly)
cat > "$SCR/fortran.sh" <<EOT
#!/bin/bash
exec $JS $H/dev9568/src/yrec "\$@"
EOT
chmod +x "$SCR/fortran.sh"
export OMP_NUM_THREADS=1
export YREC=$P/yrec YREC_EXE=$SCR/fortran.sh PYREC_TABLES=$SCRATCH/tables NUMBA_CACHE_DIR=$SCR/numba PYREC_CAP=21600
export BENCH_JOBS=${BENCH_JOBS:-30}
unset PYREC_FAMILIES PYREC_MODEL PYREC_STAGES PYREC_QUICK PYREC_PLAIN
. "$SCR/src/bench/lib.sh"
E="${STAGED:-$H/examples-9568}"   # the staged cases; for the class exercises with their inputs supplied, class_stage.sh's folder
folders=${*:-$(ls "$E")}
for name in $folders; do
  D=$E/$name
  BENCH_OUT=$SCR/$name; T=$BENCH_OUT/survey; R=$BENCH_OUT/runs
  mkdir -p "$T" "$R"; touch "$T/results.tsv"
  runner "$R/pyrec.sh" $JS timeout $PYREC_CAP python3 -m $MAIN
  one() {
    local c=$1 n f p fe fs pe ps
    n=$(key "$D" "$c"); p=$R/p-$n
    f=$( { flock 9; reference "$D" "$c"; } 9> "$BENCH_REF/.$n.lock") || return
    bash "$RUN" "$R/pyrec.sh" "$D/$c.nml1" "$D/$c.nml2" "$p" > /dev/null 2>&1
    read -r _ fe _ fs < "$f/status.txt"; read -r _ pe _ ps < "$p/status.txt"
    $CMP "$f" "$p" > "$T/$c.txt"
    { echo "--- the screen's last lines"; tail -n 15 "$p/stdout.txt"; } >> "$T/$c.txt"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$c" "$fs" "$ps" "$fe" "$pe" "$(verdict "$T/$c.txt" "$fe" "$pe")" \
      "$(grep -c '^same' "$T/$c.txt")" "$(grep -c -E '^(DIFFERS|MISSING)' "$T/$c.txt")" >> "$T/results.tsv"
  }
  echo "$(date '+%F %T %Z') $label $name starts"
  for c in $(cases "$D"); do
    grep -q "^$c	" "$T/results.tsv" && continue
    throttle; one "$c" &
  done
  wait
  echo "$(date '+%F %T %Z') $label $name: $(grep -c '	identical	' "$T/results.tsv") identical to the Fortran of $(wc -l < "$T/results.tsv")"
done
