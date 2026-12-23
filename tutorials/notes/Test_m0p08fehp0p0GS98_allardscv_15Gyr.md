# 6.3 Building a star at the hydrogen-burning limit

Case `Test_m0p08feh+0p0GS98_allardscv_15Gyr` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** An 80 Jupiter-mass model ("SCV EoS, Allard atmosphere," its `DESCRIP`) built by growing a 0.05 M☉ birthline model: seven zero-timestep rescaling cards raise the mass step by step from 0.0535 to 0.08 M☉ (`L_ZERODT_PREMS = .TRUE.`: "KINDRN=2 is a true zero-timestep rescale for this pre-MS model," namelist comment), then 20 models at a fixed 100 yr step, then evolution to 15 Gyr.

**Length.** 62 models in the first eight cards (from the namelists), then to 15 Gyr.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): Allard atmospheres, another equation of state, rescaling runs, and the triangle time step (`LTRIST`).

The notebook: [`tutorials/Test_m0p08feh+0p0GS98_allardscv_15Gyr.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m0p08feh+0p0GS98_allardscv_15Gyr.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m0p08feh+0p0GS98_allardscv_15Gyr'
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

`NUMRUN = 9`; `KINDRN(1…7) = 2` with `RSCLM` = 0.0535, 0.0572, 0.0612, 0.0654, 0.0699, 0.0748, 0.08, `NMODLS = 6` each; `KINDRN(8) = 1`, `NMODLS(8) = 20`, `SETDT(8) = 100.0` (yr); `KINDRN(9) = 1`, `ENDAGE(9) = 1.5D10`; `LOPALE06 = .FALSE.`; `KTTAU = 4`; `LTRIST = .TRUE.`

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['NUMRUN', 'KINDRN', 'RSCLM', 'NMODLS', 'SETDT', 'ENDAGE', 'LOPALE06', 'KTTAU', 'LTRIST']))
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
OTHERS = {'6.1': 'Test_m0p05feh+0p0GS98_allard_15Gyr', '6.2': 'Test_m0p03feh+0p0GS98_allard_15Gyr'}
tracks = {'6.3 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** `Mass_msun` against model number through the nine cards.

```python
tu.plot_vs_age(track, ['Mass_msun'])
```

**2.** `LogL_lsun` against $`\log`$ age, with 6.1 and 6.2.

```python
tu.plot_vs_age(tracks, ['LogL_lsun'])
```

**3.** `ppI_lsun` against `LogL_lsun`: whether hydrogen burning comes to supply the luminosity (inferred).

```python
tu.plot_xy(track, 'LogL_lsun', ['ppI_lsun'])
```

**4.** `Eta_cen` against age.

```python
tu.plot_vs_age(track, ['Eta_cen'])
```

## Exercise

Stop the mass ladder at 0.0748 M☉ (drop card 7) and compare the late luminosity.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
