#!/bin/bash
# pytest_files_9568.sh LABEL [--root DIR] [FILE...]: each of pyrec's test files (default: every tests/test_*.py) in its
# own pytest, one job each, on pyrec's working tree or DIR, with the recordings and YREC at 9568e13
# (pytest_one_9568.sh); logs in TEST_LOGS/tests-LABEL/<file>.log (TEST_LOGS: default heb/pytest-logs in the run files'
# folder), and a summary line per file in its summary.tsv (file, pytest's own last summary line: a Fortran routine's
# print can come after it). Two runs never share the recordings at once, since each test file's working folder is in
# the recordings' folder.
set -u
label=$1; shift
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
here=$(cd "$(dirname "$0")" && pwd)
root=$P/pyrec
if [ "${1:-}" = --root ]; then root=$2; shift 2; fi
L="${TEST_LOGS:-$SCRATCH/heb/pytest-logs}/tests-$label"
mkdir -p "$L"
J="${JOBSLOT:-}"   # a command prefix that limits how many heavy jobs run at once (empty: each runs directly)
files=("$@")
[ ${#files[@]} -eq 0 ] && files=($(cd "$root" && ls tests/test_*.py))
for f in "${files[@]}"; do
  b=$(basename "$f" .py)
  $J bash "$here/pytest_one_9568.sh" --root "$root" "$f" > "$L/$b.log" 2>&1 &
done
wait
for f in "${files[@]}"; do
  b=$(basename "$f" .py)
  s=$(grep -E '^(=+ )?[0-9]+ (passed|failed|skipped|error)|no tests ran|^ERROR|^FAILED' "$L/$b.log" | tail -n 1)
  printf '%s\t%s\n' "$b" "${s:-$(tail -n 1 "$L/$b.log")}"
done > "$L/summary.tsv"
cat "$L/summary.tsv"
