# 8.1 A 2 M☉ star rotating as a solid body

Case `Test_m2p0_feh+0p0_vzams150_IES1_TAMS` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** "Rotation initialized on the ZAMS, solid body, with the release paper default mixing (weak mu gradient suppression)" (`Readme Rotation Cases.txt`). It starts from a 2 M☉ ZAMS model (`Test_m2000_feh0_noGS_ZAMS.last`), with one evolve card to the TAMS, and writes the old output format.

**Length.** At most 2,000 models.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): rotation, the core fitting point and extra iterations (`LCORE`, `NITER3`, `NITER4`), output without `LSTCH`, and phase changes without a switch (a convective core from the zero-age main sequence to core hydrogen exhaustion).

The notebook: [`tutorials/Test_m2p0_feh+0p0_vzams150_IES1_TAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m2p0_feh+0p0_vzams150_IES1_TAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m2p0_feh+0p0_vzams150_IES1_TAMS'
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

`KINDRN(1) = 1`, `NMODLS(1) = 2000`, `END_XCEN(1) = 0.0001`; `LROT = LNEW0 = LWNEW = .TRUE.`, `WNEW = 1.364D-4`; `LSOLID = .TRUE.`; `LINSTB = .TRUE.`; `ITDIF1 = 2`; `NITER3 = NITER4 = 40`; `FC = 0.033`; `LCODM = .FALSE.`; `IES` unset (1, Zahn 1991 circulation; glossary, `ies`); `IGSF = 1`; `FK = 6.30`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['KINDRN', 'NMODLS', 'END_XCEN', 'LROT', 'LNEW0', 'LWNEW', 'WNEW', 'LSOLID', 'LINSTB', 'ITDIF1', 'NITER3', 'NITER4', 'LCODM', 'IES', 'IGSF']))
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

**1.** `Vrot_kms` and `Prot_sur_d` against `Age_gyr`.

```python
tu.plot_vs_age(track, ['Vrot_kms', 'Prot_sur_d'])
```

**2.** `Omega_sur` and `Omega_cen` against age (equal under solid-body rotation, inferred).

```python
tu.plot_vs_age(track, ['Omega_sur', 'Omega_cen'])
```

**3.** `Jtot` against age: angular momentum lost to the wind.

```python
tu.plot_vs_age(track, ['Jtot'])
```

**4.** `N14_sur` and `C12_sur` against age: rotational mixing bringing CNO products up (inferred).

```python
tu.plot_vs_age(track, ['N14_sur', 'C12_sur'])
```

**5.** The HR diagram, with a non-rotating 2 M☉ track if one is made.

```python
tu.plot_hr(track)
```

## Exercise

Make `WNEW` an axis (half, once, and twice the case's value).

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
