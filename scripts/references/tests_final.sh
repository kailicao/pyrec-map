#!/bin/bash
# tests_final.sh J LABEL ...: (Dec 9, 2026) pyrec's full test suite (scripts/run_suite.py, J files at
# once) on each snapshot final/LABEL/src that check_final.sh made, against the final Fortran's tree final/yrec-final
# (the unit tests copy its lines by number) with the recordings and f2py extensions of sapphirerapids-merged (made
# from reorg/yrec-merged, whose code is the same but for main.f, which no replay reads), from a working folder of its
# own, with an empty Numba cache. One suite at a time: two suites at once delete each other's replay files
# (they share one replay folder under BUILD). Logs: final/LABEL/tests/.
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
SAP=$SCRATCH/sapphirerapids-merged
SCR=$SCRATCH/final
# gfortran 13.2 first on PATH (the unit tests compile with it); no module load, which would drop the Intel
# runtime that the f2py extensions link (libintlc, libsvml).
GCC13="${GCC13:-/apps/spack/0.21/cardinal/linux-rhel9-sapphirerapids/gcc/gcc/11.3.1/13.2.0-rtjbv5t/bin}"   # gfortran 13.2's folder (OSC's Cardinal by default)
export PATH=$GCC13:$PATH
export BUILD=$SAP YREC=$SCR/yrec-final PYREC_TABLES=$SCRATCH/tables PYREC_CAP=86400
unset PYREC_FAMILIES PYREC_MODEL PYREC_STAGES PYREC_QUICK PYREC_PLAIN
J=$1; shift
for L in "$@"; do
  W=$SAP/final-tests-$L
  mkdir -p $W $SCR/$L/tests
  export NUMBA_CACHE_DIR=$SCR/$L/tests/numba
  echo "$(date '+%F %T %Z') $L tests start"
  ( cd $W && python3 $SCR/$L/src/scripts/run_suite.py -j $J --out $SCR/$L/tests/logs > $SCR/$L/tests/summary.txt 2>&1 )
  echo "$(date '+%F %T %Z') $L tests end, exit $?: $(tail -n 1 $SCR/$L/tests/summary.txt)"
done
