#!/bin/bash
# rerecord_one_9568.sh SET: one set of the tests' recordings at 9568e13 made again, as rerecord_copy.sh makes each set
# (its environment and its loop's body), after a failure that was not the set's own: ts-phase's build met another
# set's build of the same f2py extension (oversh) at the same moment. The set's working folder is emptied first.
set -u
set_name=$1
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
R=${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}/rerecord-9568
D=$P/scripts/references/rerecord
FROM=$PYREC_SCRATCH/rerecord-pr/sapphirerapids-pr
TOOLS=$PYREC_SCRATCH/sapphirerapids/tools/py
B=$R/sapphirerapids-9568
JS="${JOBSLOT:-}"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMBA_NUM_THREADS=1
export PATH=$GCC13/bin:$TOOLS/bin:$PATH
export PYTHONPATH=$P/pyrec:$TOOLS${PYTHONPATH:+:$PYTHONPATH}
export FC=gfortran F77=gfortran
export BUILD=$B YREC=$R/reorg/yrec-merged PYREC_TABLES=$R/tables
line=$(grep -v '^#' $D/sets.tsv | awk -F'\t' -v s="$set_name" '$1 == s')
[ -n "$line" ] || { echo "no set $set_name in sets.tsv"; exit 2; }
IFS=$'\t' read -r set case bflags rflags <<< "$line"
[ "$set" = . ] && opt=() || opt=(--set "$set")
w=$B/test-cwd-${set//\//-}; [ "$set" = . ] && w=$B/test-cwd-default
[ -d "$B/record/$set" ] && { echo "$B/record/$set exists: remove it first"; exit 2; }
mkdir -p "$w"
cd "$w" || exit 3
[ "$case" = - ] && unset PYREC_CASE || export PYREC_CASE=$case
[ "$bflags" = - ] && bflags=; [ "$rflags" = - ] && rflags=
mapfile -t spec < <(python3 $D/specs.py $FROM/record/$set/targets.json)
$JS python3 $P/pyrec/scripts/record_calls.py "${opt[@]}" build "${spec[@]}" $bflags > $w/build.log 2>&1 \
  && $JS python3 $P/pyrec/scripts/record_calls.py "${opt[@]}" run $rflags > $w/run.log 2>&1
echo "$(date '+%F %T %Z') set $set: exit $? ($(tail -n 1 $w/run.log 2>/dev/null))"
