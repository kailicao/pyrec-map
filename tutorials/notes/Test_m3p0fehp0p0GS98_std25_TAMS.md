# 3.5 A 3 M☉ star with a convective core

Case `Test_m3p0feh+0p0GS98_std25_TAMS` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** A 3 M☉ base model, "no diffusion, no rotation" (its `DESCRIP`), from the deuterium birthline to the TAMS. Its first card rescales the mass (`RSCLM(1) = 3.0`), which runs `rscale`'s mass branch (read from YREC's source). Above about 2.4 M☉ the start models are too compact to resolve the deuterium birthline (`KNOWN_ISSUES.md`, issue 39), which a notebook can say.

**Length.** Not stated. Its `.last` model starts 9.2.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): rescaling runs, phase changes without a switch (a convective core from the zero-age main sequence to core hydrogen exhaustion), and neutrino losses near the TAMS (inferred).

The notebook: [`tutorials/Test_m3p0feh+0p0GS98_std25_TAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m3p0feh+0p0GS98_std25_TAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m3p0feh+0p0GS98_std25_TAMS'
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

`FFIRST = …/m3000gs98z016492_Dbl.first`; `RSCLM(1) = 3.0`; `END_XCEN(2) = 0.0001`; core overshoot `ALPHAC = 0.2`, `BETAC = 0.15`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['FFIRST', 'RSCLM', 'END_XCEN', 'ALPHAC', 'BETAC']))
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

**1.** The HR diagram, with the hook at core hydrogen exhaustion (inferred).

```python
tu.plot_hr(track)
```

**2.** `Mco_core` against age: the convective core shrinking.

```python
tu.plot_convection(track)
```

**3.** `X_cen` against age.

```python
tu.plot_central_abundances(track)
```

**4.** `CNO_lsun` against `ppI_lsun` + `ppII_lsun` + `ppIII_lsun`: the CNO cycle dominating.

```python
tu.plot_xy(track, 'ppI_lsun', ['CNO_lsun', 'ppII_lsun', 'ppIII_lsun'])
```

**5.** `Neut_lsun` against age near the end.

```python
tu.plot_vs_age(track, ['Neut_lsun'])
```

## Exercise

Make `ALPHAC` an axis, 0.0, 0.2, 0.3: the core's size and the main-sequence lifetime.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
