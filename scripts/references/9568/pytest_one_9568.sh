#!/bin/bash
# pytest_one_9568.sh [--root DIR] [--build BUILD] TESTS...: pyrec's tests named (pytest node ids or files, relative to
# pyrec/), on pyrec's working tree (or DIR, an export of a commit), with Numba's cache in the run files' folder
# (heb/numba), the tables of its tables/, YREC the tree rerecord-9568/reorg/yrec-merged (YREC at 9568e13, the
# development head that holds the three pull requests, since the unit tests copy YREC's lines by the numbers pyrec
# cites), BUILD the recordings and f2py extensions of rerecord-9568/sapphirerapids-9568 (the replays; the set made at
# 9568e13, Dec 17, 2026), and gfortran 13.2 first on PATH; one thread. The tests run from TEST_WORK (default:
# heb/pytest-work in the run files' folder). The tests of MESA's wrappers run where PYREC_MESA_DIR and PYREC_MESA_LIB
# are set, and are skipped otherwise.
set -u
export OMP_NUM_THREADS=1
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
GCC13="${GCC13:-/apps/spack/0.21/cardinal/linux-rhel9-sapphirerapids/gcc/gcc/11.3.1/13.2.0-rtjbv5t/bin}"   # gfortran 13.2's folder (OSC's Cardinal by default)
root=$P/pyrec
if [ "${1:-}" = --root ]; then root=$2; shift 2; fi
build=$SCRATCH/rerecord-9568/sapphirerapids-9568
if [ "${1:-}" = --build ]; then build=$2; shift 2; fi
export PYTHONPATH=$root YREC=$SCRATCH/rerecord-9568/reorg/yrec-merged
export NUMBA_CACHE_DIR=$SCRATCH/heb/numba BUILD=$build
export PYREC_TABLES=$SCRATCH/tables
export PATH=$GCC13:$PATH
unset PYREC_FAMILIES PYREC_MODEL PYREC_STAGES PYREC_QUICK PYREC_PLAIN
work="${TEST_WORK:-$SCRATCH/heb/pytest-work}"
mkdir -p "$work"
cd "$work" || exit 9
args=()
for t in "$@"; do args+=("$root/$t"); done
exec python3 -m pytest -q -p no:cacheprovider "${args[@]}"
