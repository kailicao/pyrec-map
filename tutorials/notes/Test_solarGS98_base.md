# 1.2 The standard solar model to the Sun's age

Case `Test_solarGS98_base` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** The same star carried on along the main sequence to 4.568 Gyr: YREC's base-case solar model ("No diffusion, no rotation, and with a gray atmosphere," `testsuite.md`). Its helium, metallicity, and mixing length are the solar calibration (namelist comments), so the model is meant to match the Sun's luminosity and radius at that age; the calibration itself is not run here (`LCALS` is off). It also introduces two numerical controls, the inner fitting point moved inward by a Taylor expansion (`LCORE`) and iterations between the structure and the burning (`NITER3`, `NITER4`), as well as pulsation output.

**Length.** 1,199 models (22 to 1220); the Fortran 85–88 s; pyrec 1.07–1.44 times that with `coefft`'s pulsation kernel (`docs/status.md`, The solar model to the Sun's age).

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): the pulsation output (`LPULSE`), the core fitting point and extra iterations (`LCORE`, `NITER3`, `NITER4`), and phase changes without a switch (a brief convective core early on the main sequence).

The notebook: [`tutorials/Test_solarGS98_base.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_solarGS98_base.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

```python
import importlib.util
import os
import sys
from pathlib import Path

# The pyrec to run: $TUTORIAL_PYREC if set, else the installed package, else this repository (the folder above
# tutorials/), which is then put on the path.
if os.environ.get('TUTORIAL_PYREC') or importlib.util.find_spec('pyrec') is None:
    PYREC = os.environ.setdefault('TUTORIAL_PYREC', str(Path('..').resolve()))
    sys.path.insert(0, PYREC)
    os.environ['PYTHONPATH'] = os.pathsep.join([PYREC] + [p for p in os.environ.get('PYTHONPATH', '').split(os.pathsep) if p])
import tutorial_utils as tu

CASE = 'Test_solarGS98_base'
YAML = Path('yaml') / f'{CASE}.yaml'
RUN_DIR = Path(os.environ.get('TUTORIAL_RUNS', 'runs')) / CASE / 'pyrec'
FORTRAN_DIR = Path(os.environ.get('TUTORIAL_RUNS', 'runs')) / CASE / 'fortran'
DRY = os.environ.get('TUTORIAL_DRY') == '1'   # 1: no run; plot a stored run of the case
```

## The configuration

One YAML file holds a run's settings, grouped by family (the equation of state, opacity, atmosphere, network, convection, ...). Settings the schema does not name yet stay under `unmapped`, with YREC's names. The families:

```python
config = tu.load_config(YAML)
tu.show_families(config)
```

### What this case sets

Beyond case 1.1: `ENDAGE(2) = 4.568D9`: stop at 4.568 Gyr (in years; no `END_XCEN`). `LCORE = .TRUE.`, `FCORE = 10.0D0`: the central fitting point moved inward. `NITER3 = NITER4 = 40`. `LPULSE = .TRUE.`, `IPVER = 3`: the `.pmod`, `.penv`, and `.patm` files. `LSENV0A(1) = .FALSE.`. Tolerances about 1,000 times tighter (`HTOLER`) and smaller timestep limits (read from the namelists).

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['ENDAGE', 'END_XCEN', 'LCORE', 'FCORE', 'NITER3', 'NITER4', 'LPULSE', 'IPVER', 'LSENV0A', 'HTOLER']))
```

## The run

`run_case` runs the case into `RUN_DIR` through `pyrec.run(config)` and returns where YREC's output files are, with the run's `Model` (`result.model`), whose `history` holds one row per step as NumPy arrays. With `TUTORIAL_DRY=1` the notebook skips the run and reads a stored run of the case instead.

```python
if DRY:
    TRACK = tu.find_output(CASE)
    if TRACK is None:
        raise FileNotFoundError(f'TUTORIAL_DRY=1: no stored run of {CASE} in tu.OUTPUT_ROOTS or $TUTORIAL_OUTPUTS')
    RUN_DIR = tu.run_folder(TRACK, config)
    MODEL = None
    print('dry: a stored run,', RUN_DIR)
else:
    result = tu.run_case(YAML, RUN_DIR)
    print(result)
    TRACK = result.files['track']
    MODEL = result.model
    if MODEL is not None:
        print(len(MODEL.history.rows), 'steps in the history; its columns:', ', '.join(MODEL.history.names))
```

## Checking against the Fortran

Every output file of the run against a run of YREC's Fortran on the same case, byte for byte (the `.short` file and the screen may differ only in the run folder's path). Set `RUN_FORTRAN = True` to make the Fortran's run first.

```python
RUN_FORTRAN = os.environ.get('TUTORIAL_RUN_FORTRAN') == '1'
if RUN_FORTRAN and not FORTRAN_DIR.exists():
    print(tu.run_case(YAML, FORTRAN_DIR, engine='fortran'))
if FORTRAN_DIR.exists():
    same = tu.compare_outputs(FORTRAN_DIR, RUN_DIR)
else:
    print(f'No Fortran run in {FORTRAN_DIR}')
```

## The history

The run's history (`MODEL.history`) holds one row per step: the age, mass, luminosity, effective temperature, radius, and the central and surface values. YREC's `.track` file holds more: the convection zones, the burning, neutrinos, abundances, and rotation. `history_track` gives each column as an array, under the `.track`'s names: from the history where it has the column, from the `.track` otherwise, and the cases the plots compare with are read beside it (where a run of them is found).

```python
track = tu.history_track(MODEL, TRACK)
print('from the history:', ', '.join(track.meta['from_history']))
STORE = tu.find_output(CASE, '.store', [RUN_DIR])
OTHERS = {'1.1': 'SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS'}
tracks = {'1.2 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** The HR diagram from birthline to 4.568 Gyr, case 1.1 overlaid.

```python
tu.plot_hr(tracks)
```

**2.** `X_cen` and `Y_cen` against `Age_gyr`: core hydrogen burning.

```python
tu.plot_central_abundances(track)
```

**3.** The calibration check: `LogL_lsun` and `LogR_rsun` at the last model, against 0.

```python
tu.last_values(track, ['LogL_lsun', 'LogR_rsun'])
```

**4.** The convection zone's base: `Rco_env` and `Mco_env` against age.

```python
tu.plot_convection(track)
```

**5.** Solar neutrinos: `pp_neut`, `Be7_neut`, `B8_neut`, `Cl_snu`, and `Ga_snu` against age.

```python
tu.plot_vs_age(track, ['pp_neut', 'Be7_neut', 'B8_neut', 'Cl_snu', 'Ga_snu'])
```

## Exercise

Vary `CMIXLA` by $`\pm 0.1`$ and see how far `LogR_rsun` at 4.568 Gyr leaves 0: why a solar model must be calibrated.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
