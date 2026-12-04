# The solar case: what was run (Nov 14, 2026)

How `path.csv` and `queue.csv` were made; pyrec's scripts read the two tables from `build/solar/`, where a copy of each goes. The paths below are those of the runs' working folder, `build/solar/`, which is not kept. The case is the clone's `sample_cases/lowerMS/SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS` (.nml1/.nml2), YREC at 7be4133, gfortran 13.3.0, on the main computer (8 cores, WSL2). The summary is in pyrec's `tests/results.md` (Nov 14, 2026).

## Builds (each a copy of the clone's `src/`, built with its Makefile; the clone is untouched)

| Folder | Flags | Use |
| --- | --- | --- |
| `build/release/` | `make REPO_HASH=7be4133` (-O3, the default) | the reference run |
| `build/cov/` | `GNU_REL_FFLAGS="-O0 --coverage" LDFLAGS=--coverage` | the path (gcov) |
| `build/prof/` | `GNU_REL_FFLAGS="-O3 -g -pg" LDFLAGS=-pg` | where the time goes (gprof) |
| `build/f2py/obj/` | `GNU_REL_FFLAGS="-O3 -fPIC"`, then `libyrec.a` (all objects but `main.o`) | linked into the f2py extensions |
| `build/f2py/<file>/` | pyrec's `scripts/build_f2py.sh <file>` | one extension per file (esac06, quadeos06, eos06misc_mod; interp and kspline only to check the intents) |
| `build/record/src/` | pyrec's `scripts/record_calls.py build ...` (-O3) | the instrumented run; dumps in `build/record/dumps/` |

`REPO_HASH` is given because a copy outside git has none (an empty one stops the run at its first write: pyrec-map's `scripts/bugcheck_tree.sh`). Every build takes 6-10 s with `make -j8`.

## Runs

All with pyrec-map's `scripts/bugcheck_run.sh EXE NML1 NML2 OUTDIR` (`YREC_INPUT` = the clone's `input/`, `YREC_START` = a private tree of links to its start models, `YREC_OUTPUT` = OUTDIR; OUTDIR's `samplecases/` made first, since the namelist writes there).

- `ref/`: the reference. Exit 0, 10 s wall (9.2 s user). 268 models (22 to 289: 2 relaxing the rescaled model, then 266 evolving), stopped at model 289 when the central X, 0.7134, fell below 0.7146, at 0.178 Gyr. Outputs in `ref/samplecases/`: `.last` (the final model), `.track`, `.store`, `.short`, `stdout.txt`.
- `covrun/`: the -O0 coverage build, 26 s, the same 268 models; its track is not identical to the reference: The largest relative differences, over the run, are 6e-4 in log R, 8e-5 in log L, and 3e-7 in central X, and at the last model 2e-6, 3e-6, and 3e-7. Optimization level alone moves the track at this level, so an end-to-end comparison of the Python run cannot be bit for bit; routine by routine it can (below).
- `profrun/`: the gprof build, 13 s; its track is byte-identical to the reference. `gprof_flat.txt`, `gprof_graph.txt`. gprof samples 5.5 s of the 10 (the rest is reading tables, I/O, and libm).
- `build/record/run/`: the instrumented build, 12 s; its track is byte-identical to the reference.

## The path

`path.csv`, from `gcov --json-format` (`gcov/`) and the gprof flat profile, made by `path.py` (here). One row per routine reached (calls > 0), with its lines executed and instrumented, its file's, whether the file is a module, the pyrec file, and gprof's self seconds; one row per module file the reached files USE, marked `(module data)`: All 68 hold data only (no executable line).

- 100 routine files (107 rows: 105 routines and main's two entries: the program, and the C `main` gfortran makes), plus 68 module files: 168 of YREC's 282 source files; 114 are not on the path.
- Lines: 6,381 of the 9,021 instrumented lines of the 100 files run (71%); 24,695 source lines in the 100 files, 2,849 in the 68 modules; pyrec's 100 matching files hold 18,358 lines. Every file on the path has its pyrec file.
- Calls: 39 routines are called over 100,000 times, 25 at most twice (setup, reading tables, writing).
- Time (gprof self time, of 5.5 s): The OPAL 2006 EOS chain takes 76% (esac06 32%, quadeos06 31% in 5.6e8 calls, t6rinteos06 9%, gmass06, rhoofp06, oeqos06, eqstat2); the conductive opacities 5% (cinterp3, condopacp, hunt); the Saha and SCV EOS 5% (eqsaha, eqrelv, eqscvg, eqscve); kspline and ksplint 3%; engeb 2%; coefft 1%. 19 routines have at least 0.5% of the time.

## Issues

- The release log in the clone (`Run_Sample_base.log`) is from an older version (X = 0.719600, 297 models); it is not a reference for 7be4133.
- `Csound.dat` is written into the working directory (empty here).
- f2py and the recording: pyrec's `tests/results.md`.

## The EOS block (Nov 14, 2026)

What was run for pyrec's Assignment 3 (summary in pyrec's `tests/results.md`, "Nov 14, 2026: the EOS block"):

- `build/record/`: rebuilt and rerun (the prototype's dumps of models 30, 150, and 285 replaced), from pyrec's folder:
  `python scripts/record_calls.py build 'seteos06@1' aeos06_mod eeeos06_mod eos06misc_mod 'esac06@200,149~xz,t6list,esk,esk2,epl' 't6rinteos06@40,1999~xz,t6list,esk2' 'quadeos06:t6rinteos06@12' 'gmass06@50,601' 'radsub06@50,113' 'rhoofp06+eeeos06_mod@50,113~xz,t6list,esk,esk2,epl' 'oeqos06+aeos06_mod+eeeos06_mod+comp_mod@50,113~xz,t6list,esk,esk2,epl' 'eqbound06@50,113~xz,t6list,esk,esk2' --models 0,23,30,60,100,150,200,240,270,289`, then `run`: 31 s, exit 0, track byte-identical to `ref/`; 7,255 dumps, 450 MB (compressed `.npz`).
- `build/record/step150/`: `python scripts/record_calls.py --set step150 build 'oeqos06+aeos06_mod+eeeos06_mod+comp_mod@100000,1~xz,t6list,esk,esk2,epl' 'eqbound06@100000,1~xz,t6list,esk,esk2' --models 150`, then `--set step150 run`: every call of the two in model 150, 7,452 dumps, 187 MB.
- `build/f2py/`: new extensions for `oeqos06`, `rhoofp06` (both exposing their callees' modules, parsed from links in `build/f2py/parse/<file>/src/`), `t6rinteos06`, `gmass06`, `radsub06`, `eqbound06`, and the modules `aeos06_mod`, `eeeos06_mod`, and `comp_mod`; all with `FFLAGS=-ffixed-line-length-none` (set by `record_calls.py`).
- `build/bench/`: the Fortran timing driver (`bench.f`, generated by `python tests/test_eos06.py --bench`, linked to `build/f2py/obj/libyrec.a`) and its input files.
- Coverage of branches: `gcov -b -t` on `build/cov/`'s `esac06`, `rhoofp06`, and `oeqos06` (run from `build/cov/`, output not kept), to see whether the one-line IFs' branches were taken in the full run: None was.
- Tests: `python tests/test_eos06.py --f2py` and `python -m pytest tests/test_eos06.py` (24 passed, 76 s).

## The memory guard

While heavy jobs run, the main session logs free memory every 10 s in the background, from the project folder: `while true; do echo "$(date -u +%H:%M:%S),$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)" >> build/solar/results/memlog.csv; sleep 10; done`. Helpers wait while it reads under 1,500 MB; under 1,000 MB, back to two heavy jobs at once. A restart of Claude Code ends the loop, so it is restarted after one.
