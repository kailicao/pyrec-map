#!/bin/bash
# version_ext_9568.sh: the f2py objects' version.o in rerecord-9568's BUILD made again with REPO_HASH=7be4133 (as
# record_calls.py stamps the recorded runs; build_f2py.sh took the clone's HEAD, 9568e13, when the BUILD was made),
# libyrec.a updated, and the version extension built again against it. Only main.f calls SETVERSION, so no other
# extension holds the stamp.
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
R=${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}/rerecord-9568
B=$R/sapphirerapids-9568
TOOLS=$PYREC_SCRATCH/sapphirerapids/tools/py
export PATH=$GCC13/bin:$TOOLS/bin:$PATH
export PYTHONPATH=$P/pyrec:$TOOLS${PYTHONPATH:+:$PYTHONPATH}
export FC=gfortran F77=gfortran OMP_NUM_THREADS=1
export BUILD=$B YREC=$R/reorg/yrec-merged
cd "$B/f2py/obj" || exit 3
rm -f version.o
# The release build's line for version.f (the Makefile's GNU_BASE_FFLAGS and build_f2py.sh's release flags);
# make version.o alone would leave out the release flags.
gfortran -ffixed-line-length-132 -Wall -cpp -J. -DGIT_HASH="'7be4133'" -O3 -fPIC -c -o version.o version.f \
  > version-make.log 2>&1 || { echo "compile failed"; exit 1; }
ar rcs libyrec.a version.o || exit 1
[ -d "$B/f2py/version.9568-stamp" ] || mv "$B/f2py/version" "$B/f2py/version.9568-stamp" || exit 1
bash "$P/pyrec/scripts/build_f2py.sh" version > "$B/f2py/build-version.log" 2>&1 || { echo "build_f2py failed"; exit 1; }
python3 -c "import sys; sys.path.insert(0, '$B/f2py/version'); import version_f2py as v; print(v.setversion('', ''))"
