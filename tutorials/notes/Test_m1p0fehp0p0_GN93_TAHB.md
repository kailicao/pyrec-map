# 9.5 A horizontal-branch star

Case `Test_m1p0feh+0p0_GN93_TAHB` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** "A solar-mass core He-burning model evolved from a zero-age horizontal branch seed to central Y = 0.0004. Mixing length of 1.68 is assumed. No semi-convection or overshooting. … Abundances and associated atomic opacity table mixtures are GN93 … in order to be consistent with the seed model. The first run is a rescaling to the desired metallicity, and the second is the evolution run" (`README_TAHB.md`). The README says "no diffusion," while the namelist turns settling on; which is meant is open. Core overshoot is on in the namelist too, since YREC's rebaseline of Dec 11, 2026, which turned it on in every deck with core burning.

**Length.** Not stated.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): helium burning, diffusion and settling, rescaling runs, output without `LSTCH`, and the triangle time step (`LTRIST`).

The notebook: [`tutorials/Test_m1p0feh+0p0_GN93_TAHB.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m1p0feh+0p0_GN93_TAHB.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m1p0feh+0p0_GN93_TAHB'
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

`FFIRST = …/100mSOLpreZAHB.last`; `KINDRN(1) = 2` (rescale), `RSCLX(1) = 0.703`, `RSCLZ(1) = 0.019`, `NMODLS(1) = 10`; `KINDRN(2) = 1`, `END_YCEN(2) = 0.0004`; `CMIXLA = 1.68`; `FLIV95 = …/opal95/GN93hz`; `LOVSTC = .TRUE.` (core overshoot); `LDIFY = LDIFZ = LDIFLI = .TRUE.`; `LNULOS1 = .FALSE.`; `LTRIST = .TRUE.`; `LSTATM = LSTENV = .FALSE.`

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['FFIRST', 'KINDRN', 'RSCLX', 'RSCLZ', 'NMODLS', 'END_YCEN', 'CMIXLA', 'FLIV95', 'LOVSTC', 'LDIFY', 'LDIFZ', 'LDIFLI', 'LNULOS1', 'LTRIST', 'LSTATM', 'LSTENV']))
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

**1.** The HR diagram: the horizontal branch.

```python
tu.plot_hr(track)
```

**2.** `Y_cen`, `C12_cen`, `O16_cen` against age.

```python
tu.plot_vs_age(track, ['Y_cen', 'C12_cen', 'O16_cen'])
```

**3.** `3a_lsun`, `HeC_lsun`, and the hydrogen-shell luminosities (`CNO_lsun`) against age.

```python
tu.plot_vs_age(track, ['3a_lsun', 'HeC_lsun', 'CNO_lsun'])
```

**4.** `Mco_core` against age.

```python
tu.plot_convection(track)
```

## Exercise

Turn on semiconvection (`LSEMIC`), which the README excludes; `KNOWN_ISSUES.md`, issue 44, says it "cannot be combined with any overshoot," so turn the core overshoot (`LOVSTC`) off with it.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
