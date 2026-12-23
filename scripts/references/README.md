# The reference sets and the tests' recordings: how they were made

The scripts that made pyrec's Fortran reference and its tests' recordings on Dec 8 and 9, 2026, kept so that the sets can be made again. They ran on OSC's Cardinal from a project folder holding this repository with `pyrec/` and `yrec/` inside it. Their paths are now variables; **they have not been rerun since that change** (syntax-checked only), so read a script before running it.

| Script | What it makes |
|---|---|
| `make_refs.sh REFDIR FORTRAN` | The Fortran's runs of the 51 test-suite cases and the 9 made-up cases of `bugs/namelists/`, one folder per case, through pyrec's `bench/lib.sh`. |
| `ref_final.sh` | The final reference (`final/ref-final`): `make_refs.sh`, then YREC's sample case. The Fortran is YREC at 7be4133 with the three pull requests merged, built with gfortran 13.2 and `-O3`, and run by a wrapper `final/fortran.sh`. |
| `check_final.sh LABEL REPO` | The whole-run check: a snapshot of the pyrec checkout `REPO`, every case through pyrec, each compared with the reference. |
| `tests_final.sh J LABEL ...` | pyrec's full test suite on such a snapshot, against the recordings. |
| `rerecord/rerecord.sh` | The tests' recordings and f2py extensions from the fixed sources: a YREC tree with the fixed `src/`, the extensions, then each set of `sets.tsv`, built from the `targets.json` of the same set in an existing build (`specs.py`). `recipes.txt` holds the recording commands of the test files' docstrings (`extract.py`), and `map_lines.py` maps the tests' cited line ranges to the fixed files. |

**Variables.** `PYREC_SCRATCH`: the folder for the run files (required; the sets go under `final/`, `reorg/`, and `sapphirerapids-merged/` there). `PYREC`: the pyrec checkout whose `bench/lib.sh` is used (default `pyrec/` in the project folder). `GCC13`: the folder of gfortran 13.2. `JOBSLOT`: a command prefix that limits how many heavy jobs run at once (empty: each job runs directly). For `rerecord.sh`: `FROM` (the existing build whose sets and extensions are remade), `FIXED_SRC` (the fixed YREC's `src/`), `YREC_BASE` (a clone of YREC), `F2PY_TOOLS` (meson and ninja, installed with `pip --target`), `BUILD_NEW` (the build to write).

## The sets at 9568e13

`9568/` holds the scripts that made the reference and the recordings again on Dec 17, 2026, at YREC's development head 9568e13, which has the three pull requests merged and 56 test-suite cases. They too ran on Cardinal, and **have not been rerun since their paths became variables** (syntax-checked only).

| Script | What it makes |
|---|---|
| `check_suite_9568.sh LABEL REPO` | The whole-run check at 9568e13: every suite and made-up case through pyrec against the Fortran's, whose runs are made where missing. |
| `rerecord_9568.sh` | The recordings and f2py extensions at 9568e13 (`rerecord-9568/`), by `rerecord_copy.sh`, which is `rerecord/rerecord.sh` with the project folder given. |
| `rerecord_one_9568.sh SET` | One of those sets made again. |
| `record_new_sets.sh` | The sets of the five cases that 9568e13 adds. |
| `condopacpint_ext_9568.sh`, `version_ext_9568.sh` | Two f2py extensions that need a step of their own. |

The whole check of a branch of pyrec at 9568e13, and what it rests on (in the repository since Dec 23, 2026, with the same caution):

| Script | What it does |
|---|---|
| `full_check_9568.sh LABEL REPO REF` | A branch's whole check: the suite and the made-up cases (`check_suite_9568.sh`), every test file on the recordings at 9568e13 (`pytest_files_9568.sh`), and every example case (`examples_check_9568.sh`). As run on Dec 17 and 22, 2026, the test files went in two steps of their own, on the earlier recordings and then on those at 9568e13; here they run once, on the current ones. |
| `examples_stage_9568.sh` | YREC's example cases staged as namelist pairs (`heb/examples-9568/`), 260 cases in nine folders. |
| `examples_check_9568.sh LABEL REF [FOLDER...]` | Every example case through pyrec at its commit `REF` against the Fortran's, whose runs are made where missing (`references/9568e13_cardinal/examples/`). |
| `class_stage.sh` | The class exercises' 14 cases staged with their inputs supplied (`heb/examples-9568-supplied/`, each changed line in its `CHANGES.txt`); `examples_check_9568.sh` runs them with `STAGED` set to that folder. |
| `pytest_files_9568.sh LABEL [--root DIR] [FILE...]`, `pytest_one_9568.sh` | Each of pyrec's test files in a pytest of its own, with the recordings and YREC at 9568e13. Two runs never share the recordings at once. |
| `fixed_vs_refs.sh EXE LABEL SET` | A build of YREC with a fix on every suite or made-up case, each against its reference at 9568e13. |
| `eos_tables.sh OUT Z...` | OPAL 2006 equation-of-state tables at each Z, by YREC's own interpolator. |

**Variables,** beside those above: `PROJECT`, the folder that holds this repository with `pyrec/` and `yrec/` inside it (required); for the whole check, `CHECK_LOGS`, `TEST_LOGS`, and `TEST_WORK` (the folders for its logs and the tests' working folder; by default in the run files' folder, under `heb/`), and `PYREC_MESA_DIR` with `PYREC_MESA_LIB`, with which the tests of MESA's wrappers run.
