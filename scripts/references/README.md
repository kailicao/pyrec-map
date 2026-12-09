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
