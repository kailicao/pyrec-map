#!/bin/bash
# full_check_9568.sh LABEL REPO REF: a branch's whole check at YREC 9568e13: the suite and the made-up cases on a
# snapshot of the pyrec checkout REPO (check_suite_9568.sh, final/LABEL), every test file on that snapshot with the
# recordings made at 9568e13 (pytest_files_9568.sh), and every example case at pyrec's REF (examples_check_9568.sh,
# after examples_stage_9568.sh). The Fortran's references are made on demand into references/9568e13_cardinal/ by
# heb/dev9568. Logs in CHECK_LOGS (default: heb/check-logs in the run files' folder). As run on Dec 17 and 22, 2026,
# the test files went in two steps of their own (on the earlier recordings, then on those at 9568e13); here they run
# once, on the current ones.
set -u
label=$1; repo=$2; ref=$3
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
here=$(cd "$(dirname "$0")" && pwd)
W="${CHECK_LOGS:-$SCRATCH/heb/check-logs}"
mkdir -p "$W"
export OMP_NUM_THREADS=1 TEST_LOGS=$W
bash "$here/check_suite_9568.sh" "$label" "$repo" > "$W/suite-$label.log" 2>&1 &
until [ -d "$SCRATCH/final/$label/src/pyrec" ]; do sleep 5; done
sleep 20
bash "$here/pytest_files_9568.sh" "$label" --root "$SCRATCH/final/$label/src" > "$W/tests-$label.log" 2>&1 &
bash "$here/examples_check_9568.sh" "$label" "$ref" > "$W/examples-$label.log" 2>&1 &
wait
echo "suite: $(tail -n 3 "$W/suite-$label.log" | grep -o '[0-9]* identical.*' | tr '\n' ' ')"
echo "tests: $(cut -f2 "$W/tests-$label/summary.tsv" | grep -c passed) of $(wc -l < "$W/tests-$label/summary.tsv") files passed"
grep -v starts "$W/examples-$label.log"
