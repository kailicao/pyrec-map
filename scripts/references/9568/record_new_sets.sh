#!/bin/bash
# record_new_sets.sh [SET...]: the recording sets for the five test-suite cases YREC's development head 9568e13 adds
# (Dec 17, 2026), into the BUILD rerecord-9568/sapphirerapids-9568
# that rerecord_9568.sh makes (its f2py extensions first), from its YREC tree, as rerecord.sh records a set:
#   ts-ks           Test_solarGS98_KS_TAMS (KTTAU = 1, Krishna Swamy's T-tau: qatm's and envint's branches)
#   ts-kc           Test_solarGS98_KuruczCastelli_TAMS (KTTAU = 5, the Kurucz-Castelli tables: setups', envint's,
#                   and kcsurfp's branches)
#   ts-allard-p05, ts-allard-m05, ts-allard-m10   the Allard cases at [Fe/H] = +0.5, -0.5, and -1.0, with ts-allard's
#                   targets (tests/test_ts_allard.py) and models spread over each run as there.
# Each set's commands are printed in its log (build.log, run.log in BUILD/test-cwd-SET/).
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
R=${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}/rerecord-9568
TOOLS=$PYREC_SCRATCH/sapphirerapids/tools/py
GCC13=$GCC13/bin
export PATH=$GCC13:$TOOLS/bin:$PATH PYTHONPATH=$P/pyrec:$TOOLS FC=gfortran F77=gfortran
export BUILD=$R/sapphirerapids-9568 YREC=$R/reorg/yrec-merged PYREC_TABLES=$R/tables
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMBA_NUM_THREADS=1
JS="${JOBSLOT:-}"
L='~esk,esk2,t6list,xz,captalex06,epl,cappa2,cappa,tablenv,tablex,tabley,tablez'
ALL=(sort_shell@3 alprint@3 altabinit@3 'alfilein+*@3' locate@3 polint@3 alsurfp@3 "surfbc+*@3$L" "setups+*@3$L" alatm01_mod alatm02_mod)
spec() {
  case $1 in
    ts-ks) echo "testsuite/Test_solarGS98_KS_TAMS|qatm+*@4,521$L envint+*@3$L surfbc+*@3$L setups+*@2$L|0,22,23,24,31,51,81,121,171,221,321,521,721,780" ;;
    ts-kc) echo "testsuite/Test_solarGS98_KuruczCastelli_TAMS|kcsurfp+*@3$L envint+*@3$L surfbc+*@3$L setups+*@2$L|0,22,23,24,31,51,81,121,171,221,321,521,721,777" ;;
    ts-allard-p05) echo "testsuite/Test_m0p3feh+0p5GS98_Allard_ZAMS|${ALL[*]}|0,42,43,44,51,71,101,141,191,241,271,276,280" ;;
    ts-allard-m05) echo "testsuite/Test_m0p3feh-0p5GS98_Allard_ZAMS|${ALL[*]}|0,61,62,63,70,90,120,160,210,250,275,282,286" ;;
    ts-allard-m10) echo "testsuite/Test_m0p3feh-1p0GS98_Allard_ZAMS|${ALL[*]}|0,64,65,66,73,93,123,163,213,253,280,287,291" ;;
  esac
}
sets=("$@"); [ ${#sets[@]} -eq 0 ] && sets=(ts-ks ts-kc ts-allard-p05 ts-allard-m05 ts-allard-m10)
for s in "${sets[@]}"; do
  IFS='|' read -r case targets models <<< "$(spec $s)"
  w=$BUILD/test-cwd-$s; mkdir -p $w
  (
    cd $w; export PYREC_CASE=$case
    read -r -a t <<< "$targets"
    echo "PYREC_CASE=$case python3 record_calls.py --set $s build ${t[*]@Q} --models $models" > $w/commands.txt
    $JS python3 $P/pyrec/scripts/record_calls.py --set $s build "${t[@]}" --models $models > $w/build.log 2>&1 \
      && $JS python3 $P/pyrec/scripts/record_calls.py --set $s run > $w/run.log 2>&1
    echo "$(date '+%F %T %Z') set $s: exit $? ($(tail -n 1 $w/run.log 2>/dev/null))"
  ) &
  sleep 1
done
wait
