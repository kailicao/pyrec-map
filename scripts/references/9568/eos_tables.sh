#!/bin/bash
# eos_tables.sh OUT Z...: OPAL 2006 equation-of-state tables at each Z, by YREC's own interpolator
# (input/eos/opal2006/base/ZFS_interp_EOS5_2025.f), compiled in OUT from copies (it unpacks the base tables where it
# runs), each Z in a folder of its own, at once. A few seconds. Made at Z = 0.016492, a table differs from YREC's own
# in the last printed digits (2 parts in 10^5 at most).
set -eu
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
GCC13="${GCC13:-/apps/spack/0.21/cardinal/linux-rhel9-sapphirerapids/gcc/gcc/11.3.1/13.2.0-rtjbv5t/bin}"   # gfortran 13.2's folder (OSC's Cardinal by default)
out=$1; shift
B=$P/yrec/input/eos/opal2006/base
mkdir -p "$out"; cd "$out"
"$GCC13/gfortran" -ffixed-line-length-132 -O3 -w -static-libgfortran -o interp "$B/ZFS_interp_EOS5_2025.f"
for z in "$@"; do
  [ -s "EOSOPAL06Z$z" ] && continue
  ( mkdir -p "w$z" && cd "w$z" && cp "$B"/EOS5_0[024]z[02468]x.gz . && chmod u+w ./*.gz && ../interp "$z" > log.txt 2>&1 && mv "EOSOPAL06Z$z" .. ) &
done
wait
ls -la EOSOPAL06Z*
