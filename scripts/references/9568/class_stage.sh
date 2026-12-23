#!/bin/bash
# class_stage.sh: the class exercises' 14 cases of YREC's examples/ (the clone at 9568e13) staged in the run files'
# folder with their inputs supplied, in heb/examples-9568-supplied/class_exercises__exercise_{2,4}/, as real copies of
# the namelists with these paths changed and nothing else (each change listed in the folder's CHANGES.txt):
#   exercise 2 (six cases, paths relative to a class's working folder of an older layout):
#     "input/..."                  -> "{YREC_INPUT}/..."  (the clone's input/, where each named table is; the run's
#                                     run_case.sh sets YREC_INPUT)
#     "startmodels/<model>"        -> the class's own model beside the exercises, examples/class_exercises/<model>
#                                     (the class's copies, which differ from startmodels/dbl/'s)
#     "output/samplecases/<file>"  -> "{YREC_OUTPUT}/<file>" (the run's folder)
#   exercise 4 (the four 1 and 2 Msun cases, whose starting models it names at {YREC_INPUT}/models/dbl_grid/, which
#     the clone does not hold): "{YREC_INPUT}/models/dbl_grid/" -> "{YREC_START}/dbl_grid/", where the 4 and 8 Msun
#     cases of the same exercise find theirs; the other four cases are staged unchanged.
# Since a reference's folder is named by the md5 of the staged folder's path, the set made from these cases is tied to
# that path.
set -u
P="${PROJECT:?set PROJECT to the folder that holds this repository, with pyrec/ and yrec/ inside}"
SCRATCH="${PYREC_SCRATCH:?set PYREC_SCRATCH to the folder for the run files}"
Y=$P/yrec/examples/class_exercises
D=$SCRATCH/heb/examples-9568-supplied
rm -rf "$D"; mkdir -p "$D/class_exercises__exercise_2" "$D/class_exercises__exercise_4"
python3 - "$Y" "$D" <<'PY'
import os, re, sys
Y, D = sys.argv[1], sys.argv[2]
for ex, rules in (('exercise_2', [(r'"input/', '"{YREC_INPUT}/'), (r'"startmodels/', f'"{Y}/'),
                                   (r'"output/samplecases/', '"{YREC_OUTPUT}/')]),
                  ('exercise_4', [(r'"\{YREC_INPUT\}/models/dbl_grid/', '"{YREC_START}/dbl_grid/')])):
    out = os.path.join(D, 'class_exercises__' + ex)
    log = []
    for f in sorted(os.listdir(os.path.join(Y, ex))):
        if not f.endswith(('.nml1', '.nml2')):
            continue
        lines = open(os.path.join(Y, ex, f)).read().split('\n')
        for i, x in enumerate(lines):
            if x.lstrip().startswith('!'):
                continue
            y = x
            for a, b in rules:
                y = re.sub(a, b.replace('\\', '\\\\'), y)
            if y != x:
                log.append(f'{f}:{i + 1}: {x.strip()}\n    -> {y.strip()}')
                lines[i] = y
        open(os.path.join(out, f), 'w').write('\n'.join(lines))
    open(os.path.join(out, 'CHANGES.txt'), 'w').write('\n'.join(log) + '\n')
    print(ex, sum(1 for f in os.listdir(out) if f.endswith('.nml1')), 'cases,', len(log), 'lines changed')
PY
