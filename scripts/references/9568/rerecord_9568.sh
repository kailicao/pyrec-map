#!/bin/bash
# rerecord_9568.sh: the tests' recordings and f2py extensions made at YREC's development head 9568e13 (Dec 17, 2026), by tools/rerecord_copy.sh (scripts/references/rerecord/rerecord.sh
# with startmodels/ a real copy and the project folder written in), into rerecord-9568/ on scratch: the YREC tree rerecord-9568/reorg/yrec-merged (src/ from
# git archive 9568e13, startmodels/ copied from the clone at 9568e13, the rest linked to it), the BUILD
# rerecord-9568/sapphirerapids-9568; the sets and their targets from rerecord-pr/sapphirerapids-pr. Every heavy job
# through the session's job slots; one thread each. Nothing of the older sets is written.
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
R=${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}/rerecord-9568
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMBA_NUM_THREADS=1
[ "$(git -C $P/yrec rev-parse --short=7 HEAD)" = 9568e13 ] || { echo "the clone is not at 9568e13"; exit 2; }
[ -n "$(git -C $P/yrec status --short)" ] && { echo "the clone has changes"; exit 2; }
mkdir -p "$R/src-9568"
[ -d "$R/src-9568/src" ] || git -C $P/yrec archive 9568e13 src | tar -x -C "$R/src-9568"
export PYREC_SCRATCH=$R
export FROM=$PYREC_SCRATCH/rerecord-pr/sapphirerapids-pr
export FIXED_SRC=$R/src-9568/src
export YREC_BASE=$P/yrec
export F2PY_TOOLS=$PYREC_SCRATCH/sapphirerapids/tools/py
export BUILD_NEW=$R/sapphirerapids-9568
export JOBSLOT="${JOBSLOT:-}"
bash "$P/scripts/references/9568/rerecord_copy.sh"
# condopacpint's extension by its recipe (docs/checks/replays-opacity.md: USE IOUNITS_MOD), as for the other sets.
echo "condopacpint: see tools/condopacpint_ext.sh"
