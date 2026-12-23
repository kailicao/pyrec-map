#!/bin/bash
# condopacpint_ext_9568.sh: condopacpint's f2py extension in the BUILD at 9568e13 (rerecord-9568), built as docs/checks/
# replays-opacity.md gives it: with USE IOUNITS_MOD put after its SUBROUTINE line (its routine has no USE line, so
# the extension would not hold iounits_mod, and test_opacity refuses it). The edit is made in a copy of the merged
# tree's src/ on scratch; the remade BUILD's objects are linked against, as for every other extension.
set -u
R=${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}/rerecord-9568
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
T=$R/yrec-condopacpint
export PATH=$GCC13/bin:$PYREC_SCRATCH/sapphirerapids/tools/py/bin:$PATH
export PYTHONPATH=$P/pyrec:$PYREC_SCRATCH/sapphirerapids/tools/py
export FC=gfortran F77=gfortran OMP_NUM_THREADS=1
if [ ! -d "$T/src" ]; then
  mkdir -p "$T"
  for e in "$R"/reorg/yrec-merged/*; do [ "$(basename "$e")" = src ] || ln -s "$e" "$T/"; done
  cp -a "$R/reorg/yrec-merged/src" "$T/src"
  python3 - "$T/src/condopacpint.f" <<'EOF'
import re, sys
p = sys.argv[1]
s = open(p).read()
m = re.search(r"^ {6}SUBROUTINE CONDOPACPINT\b.*\n(?:^ {5}\S.*\n)*", s, re.M | re.I)
assert m and "USE IOUNITS_MOD" not in s.upper()
open(p, "w").write(s[:m.end()] + "      USE IOUNITS_MOD\n" + s[m.end():])
EOF
fi
grep -n 'SUBROUTINE CONDOPACPINT\|USE IOUNITS_MOD' "$T/src/condopacpint.f" | head -3
mv "$R/sapphirerapids-9568/f2py/condopacpint" "$R/sapphirerapids-9568/f2py/condopacpint.without-iounits"
export YREC=$T BUILD=$R/sapphirerapids-9568
bash "$P/pyrec/scripts/build_f2py.sh" condopacpint > "$R/sapphirerapids-9568/f2py/build-condopacpint-use.log" 2>&1
echo "build exit $?"
cat "$R/sapphirerapids-9568/f2py/condopacpint/files.txt"; echo
diff <(sed 1d $PYREC_SCRATCH/sapphirerapids-merged/f2py/condopacpint/orig.pyf) <(sed 1d "$R/sapphirerapids-9568/f2py/condopacpint/orig.pyf") > /dev/null && echo "orig.pyf as the old set's"
