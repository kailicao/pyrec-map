#!/bin/bash
# make_refs.sh REFDIR FORTRAN: the Fortran's runs of the 51 suite cases and the 9 made-up cases, one run per case, into
# REFDIR (lib.sh's reference(): REFDIR/<key of the case>), FORTRAN the run command (YREC's executable, or a
# wrapper that runs it through a job limiter). One run per case, so that no two checks write a case's folder at once.
# PYREC names the pyrec checkout whose bench/lib.sh is used (default: pyrec/ in the project folder).
set -u
P="$(cd "$(dirname "$0")/../.." && pwd)"   # the project folder: this repository, with pyrec/ and yrec/ inside
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
export PYREC=${PYREC:-$P/pyrec} YREC=$P/yrec YREC_EXE=$2 BENCH_REF=$1 BENCH_JOBS=${BENCH_JOBS:-22}
mkdir -p "$BENCH_REF"
. "$PYREC/bench/lib.sh"
for D in $YREC/testsuite $P/bugs/namelists; do
  for c in $(cases "$D"); do throttle; reference "$D" "$c" > /dev/null & done
done
wait
echo "$(date '+%F %T %Z') $(ls "$BENCH_REF"/*/status.txt | wc -l) references in $BENCH_REF"
