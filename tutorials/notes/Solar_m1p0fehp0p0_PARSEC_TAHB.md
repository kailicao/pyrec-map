# E.6 Core helium burning of a solar-mass star

Case `Solar_m1p0feh+0p0_PARSEC_TAHB` of YREC's examples (`examples/run_from_zahb_to_tahb/`), run by PyREC from its YAML configuration.

**What it teaches.** "A solar-mass core He-burning model evolved from a zero-age horizontal branch seed to central Y = 0.001. Mixing length of 1.71 is assumed. No semi-convection. Overshooting. No diffusion, no rotation, and with a gray atmosphere … The core mass is chosen to be consistent with a the non-rotating solar PARSEC v2.0 model" (`examples/run_from_zahb_to_tahb/README.md`).

**Length.** Rescalings of 10 models (the metallicity, then the core mass), then the evolution to central $`Y`$ = 0.001.

The notebook: [`tutorials/Solar_m1p0feh+0p0_PARSEC_TAHB.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Solar_m1p0feh+0p0_PARSEC_TAHB.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Solar_m1p0feh+0p0_PARSEC_TAHB'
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

`NUMRUN = 2`; `KINDRN(1) = 2`; `KINDRN(2) = 1`; `RSCLM(1) = -1`; `RSCLCM(1) = 0.469245980`; `RSCLX(1) = 0.70850400`; `RSCLZ(1) = 0.01879700`; `NMODLS(1) = 10`; `NMODLS(2) = 1000000`; `END_YCEN(2) = 0.001`; `CMIXLA(1) = 1.70767823`; `CMIXLA(2) = 1.70767823`; `FFIRST = …/100mSOLpreZAHB.last`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['NUMRUN', 'KINDRN', 'RSCLM', 'RSCLCM', 'RSCLX', 'RSCLZ', 'NMODLS', 'END_YCEN', 'CMIXLA', 'FFIRST']))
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
OTHERS = {'9.5': 'Test_m1p0feh+0p0_GN93_TAHB'}
tracks = {'E.6 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** The HR diagram, with 9.5 (the suite's solar-mass horizontal-branch case).

```python
tu.plot_hr(tracks)
```

**2.** Central helium against age.

```python
tu.plot_central_abundances(track)
```

**3.** The triple-alpha and the helium-capture luminosities against age.

```python
tu.plot_vs_age(track, ['3a_lsun', 'HeC_lsun', 'CNO_lsun'])
```

## Exercise

The folder's `Solar_m1p0feh+0p0_GN93_MESA_TAHB` is a solar-mass star set up to match MESA instead: no overshoot, the GN93 mixture, settling, another mixing length and composition, MESA's core mass, and a run to central $`Y`$ = 1e-4 (this case stops at 1e-3). Make its configuration and run it,

```python
from pyrec.config import namelists_to_yaml
d = tu.yrec_root() / 'examples/run_from_zahb_to_tahb'
namelists_to_yaml(d / 'Solar_m1p0feh+0p0_GN93_MESA_TAHB.nml1', d / 'Solar_m1p0feh+0p0_GN93_MESA_TAHB.nml2', 'mesa.yaml')
mesa = tu.run_case('mesa.yaml', 'out-mesa')
```

and compare the two helium-burning lifetimes to the same central $`Y`$. Then turn off this case's core overshoot alone (in a copy of its YAML, `convection: {core_overshoot: false}`; its envelope overshoot stays) to see how much of the difference that makes.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
