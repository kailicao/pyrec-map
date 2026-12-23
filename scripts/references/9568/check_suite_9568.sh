#!/bin/bash
# check_suite_9568.sh LABEL REPO: scripts/references/check_final.sh at YREC 9568e13 (the clone moved there; the
# Fortran heb/dev9568; references made on demand into references/9568e13_cardinal/suite). check_final.sh:
# the whole-run check (Dec 9, 2026): every suite case and made-up case through pyrec
# against the final Fortran (the three pushed pull-request branches merged, sapphirerapids/release-final) and its reference
# final/ref-final, made before (so nothing is made on demand); results in final/LABEL. Without PREV.
# REPO is snapshotted first (its tracked and untracked files), so it may change while the runs go on. Results as
# check_survey.sh's: final/LABEL/{suite,mu}/survey/results.tsv.
set -u
label=$1; repo=$2; prev=${3:-}
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
SCR=$SCRATCH/final
S=$SCRATCH/sapphirerapids
[ -e "$SCR/$label" ] && { echo "$SCR/$label exists"; exit 2; }
mkdir -p "$SCR/$label/numba" "$SCR/$label/src"
mkdir -p "$SCRATCH/references/9568e13_cardinal/suite"
(cd "$repo" && git ls-files -co --exclude-standard -z | python3 -c "import os,sys; sys.stdout.write(''.join(f+chr(0) for f in sys.stdin.read().split(chr(0)) if f and os.path.lexists(f)))" | xargs -0 tar -cf - ) | tar -xf - -C "$SCR/$label/src"
git -C "$repo" status --short > "$SCR/$label/status-at-snapshot.txt"
JS="${JOBSLOT:-}"   # a command prefix that limits how many heavy jobs run at once (empty: each runs directly)
cat > "$SCR/$label/fortran.sh" <<EOT
#!/bin/bash
exec $JS $SCRATCH/heb/dev9568/src/yrec "\$@"
EOT
chmod +x "$SCR/$label/fortran.sh"
# WAIT_REFS=FILE: the snapshot is taken at once, the runs wait for make_refs.sh's last line in FILE (its references are
# made without the lock).
[ -n "${WAIT_REFS:-}" ] && while ! grep -q ' references in ' "$WAIT_REFS" 2>/dev/null; do sleep 60; done
export YREC=$P/yrec YREC_EXE=$SCR/$label/fortran.sh BENCH_REF=$SCRATCH/references/9568e13_cardinal/suite PYREC_TABLES=$SCRATCH/tables
export NUMBA_CACHE_DIR=$SCR/$label/numba PYREC_CAP=86400 BENCH_JOBS=22
unset PYREC_FAMILIES PYREC_MODEL PYREC_STAGES
. "$SCR/$label/src/bench/lib.sh"
for set in suite mu; do
  if [ $set = suite ]; then D=$YREC/testsuite; else D=$P/bugs/namelists; fi
  BENCH_OUT=$SCR/$label/$set; T=$BENCH_OUT/survey; W=$BENCH_OUT/runs
  mkdir -p "$T" "$W"; touch "$T/results.tsv"; runner "$W/pyrec.sh" $JS timeout 7200 python3 -m $MAIN
  one() {
    local c=$1 n f p fe fs pe ps
    n=$(key "$D" "$c"); p=$W/p-$n
    # One Fortran run per reference, whatever else runs at once (a lock per case).
    f=$( { flock 9; reference "$D" "$c"; } 9> "$BENCH_REF/.$n.lock") || return
    bash "$RUN" "$W/pyrec.sh" "$D/$c.nml1" "$D/$c.nml2" "$p" > /dev/null 2>&1
    read -r _ fe _ fs < "$f/status.txt"; read -r _ pe _ ps < "$p/status.txt"
    $CMP "$f" "$p" > "$T/$c.txt"
    { echo "--- the screen's last lines"; tail -n 15 "$p/stdout.txt"; } >> "$T/$c.txt"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$c" "$fs" "$ps" "$fe" "$pe" "$(verdict "$T/$c.txt" "$fe" "$pe")" \
      "$(grep -c '^same' "$T/$c.txt")" "$(grep -c -E '^(DIFFERS|MISSING)' "$T/$c.txt")" >> "$T/results.tsv"
  }
  echo "$(date '+%F %T %Z') $label $set starts ($MAIN)"
  for c in $(cases "$D"); do throttle; one "$c" & done
  wait
  echo "$(date '+%F %T %Z') $label $set: $(grep -c '	identical	' "$T/results.tsv") identical to the Fortran of $(wc -l < "$T/results.tsv")"
  if [ -n "$prev" ]; then   # PREV's own runs of this set must have ended (it may still be running)
    want=$(cases "$D" | wc -w)
    while [ "$(cat "$SCR/$prev/$set/survey/results.tsv" 2>/dev/null | wc -l)" -lt "$want" ]; do sleep 60; done
    for c in $(cases "$D"); do
      n=$(key "$D" "$c"); a=$SCR/$prev/$set/runs/p-$n; b=$W/p-$n
      r=$($CMP "$a" "$b" | grep -c -E '^(DIFFERS|MISSING)'); s=$($CMP "$a" "$b" | grep -c '^same')
      cmp -s <(cut -d' ' -f2 "$a/status.txt") <(cut -d' ' -f2 "$b/status.txt") || r="$r exit"
      printf '%s\t%s\t%s\t%s\n' "$set" "$c" "$s" "$r"
    done >> "$SCR/$label/vs-$prev.txt"
    echo "$label $set against $prev: $(awk -F'\t' -v s=$set '$1==s && $4=="0"' "$SCR/$label/vs-$prev.txt" | wc -l) cases with every file the same of $(cases "$D" | wc -w)"
  fi
done
