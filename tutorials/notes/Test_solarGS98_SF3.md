# 2.1 Nuclear cross sections from Solar Fusion III

Case `Test_solarGS98_SF3` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** The base solar model "with custom cross sections from Solar Fusion III" (`testsuite.md`): The 13 astrophysical S-factors, set in the physics namelist, replace the default Solar Fusion II rates. Only data changes; no new code runs (read from the namelists and YREC's source).

**Length.** To 4.568 Gyr (`ENDAGE(2)`); about 1,200–1,700 models, as the nine pulsation runs (pyrec-map's page of `wrtmod.f`: 1,186 to 1,701 calls a run).

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): the pulsation output (`LPULSE`), the core fitting point and extra iterations (`LCORE`, `NITER3`, `NITER4`), and phase changes without a switch (a brief convective core early on the main sequence); the cross sections themselves are data only.

The notebook: [`tutorials/Test_solarGS98_SF3.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_solarGS98_SF3.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_solarGS98_SF3'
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

`S0_1_1 = 4.09D-22`, `S0_3_3 = 5.21D3`, `S0_3_4 = 5.61D-1`, `S0_1_12 = 1.44D0`, `S0_1_13 = 6.1D0`, `S0_1_14 = 1.68D0`, `S0_1_16 = 1.09D1`, `S0_PEP = 3.5734D-6`, `S0_1_BE7E = 1.7709D-10`, `S0_1_BE7P = 0.0205D0`, `S0_HEP = 8.6D-20`, `S0_1_15_C12ALP = 7.3D4`, `S0_1_15_O16 = 4.0D1`; `RSCLX = 0.719180`, `RSCLZ = 0.016484`, `CMIXLA = 1.715312`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['S0_1_1', 'S0_3_3', 'S0_3_4', 'S0_1_12', 'S0_1_13', 'S0_1_14', 'S0_1_16', 'S0_PEP', 'S0_1_BE7E', 'S0_1_BE7P', 'S0_HEP', 'S0_1_15_C12ALP', 'S0_1_15_O16', 'RSCLX', 'RSCLZ', 'CMIXLA']))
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
OTHERS = {'1.2': 'Test_solarGS98_base'}
tracks = {'2.1 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** `B8_neut`, `Be7_neut`, and `pp_neut` at 4.568 Gyr, this case against 1.2.

```python
tu.last_values(tracks, ['B8_neut', 'Be7_neut', 'pp_neut'])
```

**2.** `Cl_snu` and `Ga_snu` against age, both cases.

```python
tu.plot_vs_age(track, ['Cl_snu', 'Ga_snu'])
```

**3.** `ppI_lsun`, `ppII_lsun`, `ppIII_lsun`, and `CNO_lsun` at the last model, both cases.

```python
tu.last_values(track, ['ppI_lsun', 'ppII_lsun', 'ppIII_lsun', 'CNO_lsun'])
```

**4.** `LogT_cen` and `X_cen` against age, both cases.

```python
tu.plot_vs_age(track, ['LogT_cen', 'X_cen'])
```

## Exercise

Change only `S0_1_14` (the CNO cycle's slowest step, inferred from the physics) by $`\pm 10\%`$ and watch `CNO_lsun` and `N13_neut`.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
