# 8.10 A rotating solar model

Case `Test_solarGS98_difrotmixper18p4d1p0` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** The base case "with diffusion turned on, and rotation turned on" (`testsuite.md`, `Test_solarGS98_dif_rot`; the mapping of its name to this file is inferred from `TDISK` and `FC`): disk locking at an 18.4-day period (`PDISK = 3.95e-6` rad/s, inferred from the name) for 1 Myr (`TDISK = 1.00D-3` Gyr), rotational mixing with settling, to 4.568 Gyr, with `FK` and `FC` calibrated (inferred from their many digits).

**Length.** To 4.568 Gyr.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): the pulsation output (`LPULSE`), the core fitting point and extra iterations (`LCORE`, `NITER3`, `NITER4`), phase changes without a switch (a brief convective core early on the main sequence), diffusion and settling, and rotation.

The notebook: [`tutorials/Test_solarGS98_difrotmixper18p4d1p0.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_solarGS98_difrotmixper18p4d1p0.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_solarGS98_difrotmixper18p4d1p0'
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

`LROT = LNEW0 = LWNEW = LDISK = .TRUE.`; `WNEW = PDISK = 3.95D-6`; `TDISK = 1.00D-3`; `FK = 7.248789`; `FC = 0.447662`; `LCODM = .TRUE.`, `CODM = 9.0D4` ("matches the solar core rotation constraints"); diffusion on; `RSCLX = 0.71243890`, `RSCLZ = 0.01808838`, `CMIXLA = 1.82379224`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['LROT', 'LNEW0', 'LWNEW', 'LDISK', 'WNEW', 'PDISK', 'TDISK', 'LCODM', 'CODM', 'RSCLX', 'RSCLZ', 'CMIXLA']))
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
OTHERS = {'7.1': 'Test_solarGS98_dif'}
tracks = {'8.10 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** `Prot_sur_d` against age, ending near the Sun's period (inferred).

```python
tu.plot_vs_age(track, ['Prot_sur_d'])
```

**2.** `Li7_sur` against age, with 7.1.

```python
tu.plot_vs_age(tracks, ['Li7_sur'])
```

**3.** $`\Omega`$ against radius at the last model, from `.store`.

```python
if STORE:
    profiles = tu.read_store_profiles(STORE)
    display(tu.plot_profile(profiles, 'RADIUS', ['OMEGA'], models=[max(profiles)]))
else:
    print('No .store file in', RUN_DIR)
```

**4.** `Y_sur` against age, with 7.1: rotational mixing slowing settling (inferred).

```python
tu.plot_vs_age(tracks, ['Y_sur'])
```

## Exercise

Make `FK` an axis ($`\pm 20\%`$) and read off which value gives the solar period at 4.568 Gyr.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
