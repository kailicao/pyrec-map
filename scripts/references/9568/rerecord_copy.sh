#!/bin/bash
# A copy of the site preview's scripts/references/rerecord/rerecord.sh (startmodels/ a real copy), with the project
# folder written in, since the preview's copy would find it from its own folder (Dec 17, 2026).
# rerecord.sh: the test suite's recordings and f2py extensions made again from YREC's three pull requests merged, for
# the tests after step 8 (the fixes in the Python). A YREC tree of its own (reorg/yrec-merged: the merged src/, a
# copy of startmodels/, every other entry linked to the tests' tree), a BUILD of its own (sapphirerapids-merged), the
# f2py extensions built first (the recordings build missing ones themselves, which would race), then each set the
# tests read (sets.tsv), rebuilt from its own targets.json (specs.py, read from the existing BUILD named by FROM) with
# its case and flags, one set per job slot. FROM may be the BUILD being remade.
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
D=$P/scripts/references/rerecord   # specs.py and sets.tsv, as committed
FROM="${FROM:?the existing BUILD whose sets and extensions are remade}"
BASE="${YREC_BASE:-$P/yrec}"   # a clone of YREC: everything but src/ is linked from it
FIXED="${FIXED_SRC:?the src folder of the fixed YREC}"
TOOLS="${F2PY_TOOLS:?a folder with meson and ninja installed by pip --target}"
SCR=$SCRATCH/reorg
Y=$SCR/yrec-merged
B="${BUILD_NEW:-$SCRATCH/sapphirerapids-merged}"
JS="${JOBSLOT:-}"   # a command prefix that limits how many heavy jobs run at once (empty: each runs directly)
# gfortran 13.2 first; meson and ninja for f2py from the tools' --target install on scratch (as the tests' tree was built).
GCC13="${GCC13:-$GCC13/bin}"   # gfortran 13.2's folder (OSC's Cardinal by default)
export PATH=$GCC13:$TOOLS/bin:$PATH
# The repository first: record_calls.py imports pyrec (its layout).
export PYTHONPATH=$P/pyrec:$TOOLS${PYTHONPATH:+:$PYTHONPATH}
# f2py's Fortran compiler gfortran, which built the objects (the environment's FC and F77 name ifort, which cannot
# read gfortran's module files); its C compiler stays the environment's icc, as for the tests' tree.
export FC=gfortran F77=gfortran
export BUILD=$B YREC=$Y PYREC_TABLES=$SCRATCH/tables
say() { echo "$(date '+%F %T %Z') $*"; }

say "start; files on scratch: $(find $SCRATCH | wc -l)"
if [ ! -d $Y/src ]; then
  mkdir -p $Y
  # startmodels/ a real copy: the TAMS cases write their FLAST there, and through a link they wrote the clone's.
  for e in $BASE/* $BASE/.[a-z]*; do case "$(basename $e)" in src|startmodels) ;; *) ln -s $e $Y/ ;; esac; done
  cp -a $FIXED $Y/src
  cp -a $BASE/startmodels/. $Y/startmodels
fi
say "tree: $(ls $Y/src/*.f | wc -l) sources; main.f has NCUTMX: $(grep -c NCUTMX $Y/src/main.f)"
mkdir -p $B/f2py
# The objects, once (build_f2py.sh builds BUILD/f2py/obj from YREC's src/ when it is missing), then every extension.
first=$(ls $FROM/f2py | grep -v '^obj$\|^parse$\|^build-.*\.log$' | head -1)
ls $B/f2py/$first/${first}_f2py.*.so > /dev/null 2>&1 || bash $P/pyrec/scripts/build_f2py.sh $first > $B/f2py/build-$first.log 2>&1; say "objects and $first: exit $?"
for s in $(ls $FROM/f2py | grep -v '^obj$\|^parse$\|^build-.*\.log$'); do
  ls $B/f2py/$s/${s}_f2py.*.so > /dev/null 2>&1 && continue   # built (sig.pyf comes before meson)
  ( $JS bash $P/pyrec/scripts/build_f2py.sh $s > $B/f2py/build-$s.log 2>&1 || echo "f2py $s failed" ) &
  sleep 0.2
done
wait
say "f2py: $(ls $B/f2py/*/*_f2py.*.so | wc -l) extensions (the tests' tree: $(ls $FROM/f2py/*/*_f2py.*.so | wc -l))"
# The recordings.
while IFS=$'\t' read -r set case bflags rflags; do
  [ "$set" = . ] && opt=() || opt=(--set "$set")
  w=$B/test-cwd-${set//\//-}; [ "$set" = . ] && w=$B/test-cwd-default
  mkdir -p $w
  (
    cd $w
    [ "$case" = - ] && unset PYREC_CASE || export PYREC_CASE=$case
    [ "$bflags" = - ] && bflags=; [ "$rflags" = - ] && rflags=
    mapfile -t spec < <(python3 $D/specs.py $FROM/record/$set/targets.json)
    $JS python3 $P/pyrec/scripts/record_calls.py "${opt[@]}" build "${spec[@]}" $bflags > $w/build.log 2>&1 \
      && $JS python3 $P/pyrec/scripts/record_calls.py "${opt[@]}" run $rflags > $w/run.log 2>&1
    say "set $set: exit $? ($(tail -n 1 $w/run.log 2>/dev/null))"
  ) &
  sleep 1
done < <(grep -v '^#' $D/sets.tsv)
wait
say "end; files on scratch: $(find $SCRATCH | wc -l)"
