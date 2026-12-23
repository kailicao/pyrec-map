# 1.1 A Sun-like star from its birthline to the ZAMS

YREC's sample case `SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS` (in `sample_cases/lowerMS/`, not one of the test suite's 51), run by PyREC from its YAML configuration.

**What it teaches.** A 1 M☉ star of solar composition (GS98) contracts on the pre-main sequence from the deuterium birthline (start model `m1000gs98z018804_Dbl.first`) until hydrogen burning sets in at the core; the run stops when the central hydrogen falls to the ZAMS value, 0.7146 (`namelist_control.md`: "ZAMS: 0.714620"). It introduces YREC's kind cards: one card that rescales the start model's composition and mixing length and evolves it (pre-main sequence, "where there is no zero timestep solution"), then one that evolves it.

**Length.** 268 models (models 22 to 289), stopping at 0.178 Gyr; the Fortran takes 10 s, pyrec 1.06 times that warm on the NPY path (`docs/status.md`, The solar model to the Sun's age; `docs/speed.md`, The warm run).

**The ZAMS case's path.** This case's run defines it: the 168 of YREC's 282 source files it reaches. Each other notebook names what its case runs beyond this path.

The notebook: [`tutorials/SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'SamplelowerMS_m1p0feh+0p0GS98_base_ZAMS'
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

`NUMRUN = 2`: two kind cards. `KINDRN(1) = 3`: rescale and evolve, for `NMODLS(1) = 2` models, to `RSCLX(1) = 0.71961003`, `RSCLZ(1) = 0.01649314`, `CMIXLA(1) = 1.70767823` (the namelist's comment: "solar calibration (base)," Oct 28, 2026). `LSENV0A(1) = .TRUE.`, `SENV0A(1) = -1.0D-4`: the outer fitting point at $`10^{-4}`$ of the mass ("1e-4 standard"). `KINDRN(2) = 1`: evolve. `END_XCEN(2) = 0.714600`: stop at the ZAMS. The base physics (above); `LPULSE = .FALSE.`, `LCORE = .FALSE.`, `NITER3 = NITER4 = 0`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['NUMRUN', 'KINDRN', 'NMODLS', 'RSCLX', 'RSCLZ', 'CMIXLA', 'LSENV0A', 'SENV0A', 'END_XCEN', 'LPULSE', 'LCORE', 'NITER3', 'NITER4']))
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

The run's history (`MODEL.history`) holds one row per step: the age, mass, luminosity, effective temperature, radius, and the central and surface values. YREC's `.track` file holds more: the convection zones, the burning, neutrinos, abundances, and rotation. `history_track` gives each column as an array, under the `.track`'s names: from the history where it has the column, from the `.track` otherwise.

```python
track = tu.history_track(MODEL, TRACK)
print('from the history:', ', '.join(track.meta['from_history']))
STORE = tu.find_output(CASE, '.store', [RUN_DIR])
track
```

## Plots

**1.** The HR diagram: `log_Teff` against `LogL_lsun`, colored by `Age_gyr`.

```python
tu.plot_hr(track)
```

**2.** `LogL_lsun` and `LogR_rsun` against $`\log`$ `Age_gyr`: the contraction.

```python
tu.plot_vs_age(track, ['LogL_lsun', 'LogR_rsun'], logx=True)
```

**3.** The energy budget: `Egrav_lsun` beside `ppI_lsun`, `ppII_lsun`, `CNO_lsun` against age, where nuclear burning takes over.

```python
tu.plot_vs_age(track, ['Egrav_lsun', 'ppI_lsun', 'ppII_lsun', 'CNO_lsun'])
```

**4.** Deuterium and lithium: `H2_sur` and `Li7_sur` against age.

```python
tu.plot_vs_age(track, ['H2_sur', 'Li7_sur'])
```

**5.** The convection zone: `Mco_env` (and `Mco_core`) against age, from fully convective to a radiative core (inferred from the physics; the run shows whether it does).

```python
tu.plot_convection(track)
```

## Exercise

Make `CMIXLA` (both cards) a grid axis, 1.5, 1.7, 1.9, and compare the tracks' `log_Teff` at the ZAMS and the age at which `X_cen` reaches 0.7146.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
