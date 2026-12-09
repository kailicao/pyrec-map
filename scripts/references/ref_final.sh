#!/bin/bash
# ref_final.sh: the final Fortran reference (Dec 8, 2026): the three pushed pull-request
# branches merged (final/yrec-final, uncommitted merge), built with gfortran 13.2 in sapphirerapids/release-final and run by the wrapper final/fortran.sh;
# the 51 suite cases and 9 made-up cases by make_refs.sh, then YREC's sample case, one run per case, into final/ref-final.
set -u
P="$(cd "$(dirname "$0")/../.." && pwd)"   # the project folder: this repository, with pyrec/ and yrec/ inside
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
F=$SCRATCH/final
bash "$(dirname "$0")/make_refs.sh" $F/ref-final $F/fortran.sh
export PYREC=${PYREC:-$P/pyrec} YREC=$P/yrec YREC_EXE=$F/fortran.sh BENCH_REF=$F/ref-final BENCH_JOBS=${BENCH_JOBS:-22}
. "$PYREC/bench/lib.sh"
reference $YREC/sample_cases/lowerMS SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS > /dev/null
echo "$(date '+%F %T %Z') sample done; $(ls $F/ref-final/*/status.txt | wc -l) references"
