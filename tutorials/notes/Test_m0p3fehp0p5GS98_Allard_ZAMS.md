# 4.5 An Allard atmosphere at [Fe/H] = +0.5

Case `Test_m0p3feh+0p5GS98_Allard_ZAMS` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** The 0.3 M☉ star of 4.3 at [Fe/H] = +0.5, from its own deuterium-birthline model (`FFIRST`) and with the OPAL 2006 EOS table of its $`Z`$ (`FOPALE06`); the deck's label: "m0p3feh+0p5 model, GS98 mixture, Allard ATM". The atmosphere is the Allard table at [Fe/H] = 0, as in 4.3: `ALATM_FEH` keeps its default, 0, and `ALFILEIN` reads the rows of that [Fe/H] (`alfilein.f`), though `Nextgen2.all` also holds [Fe/H] = −0.5, −1.0, and lower (none above 0).

**Length.** A rescaling of 2 models, then the evolution to central $`X`$ = 0.65185 ($`X`$ 0.005 below its start): 281 models, to 7.393 Gyr.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): Allard atmospheres.

The notebook: [`tutorials/Test_m0p3feh+0p5GS98_Allard_ZAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m0p3feh+0p5GS98_Allard_ZAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m0p3feh+0p5GS98_Allard_ZAMS'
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

`KTTAU = 4`; `RSCLX(1) = 0.65685`; `RSCLZ(1) = 0.04761`; `CMIXLA(1) = 1.797279`; `CMIXLA(2) = 1.797279`; `END_XCEN(2) = 0.65185`; `FFIRST = …/m0300gs98z046597_Dbl.first`; `FOPALE06 = …/EOSOPAL06Z0.047584367`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['KTTAU', 'RSCLX', 'RSCLZ', 'CMIXLA', 'END_XCEN', 'FFIRST', 'FOPALE06']))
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
OTHERS = {'4.3': 'Test_m0p3feh+0p0GS98_allard_ZAMS', '4.6': 'Test_m0p3feh-0p5GS98_Allard_ZAMS', '4.7': 'Test_m0p3feh-1p0GS98_Allard_ZAMS'}
tracks = {'4.5 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** The HR diagram, the four metallicities.

```python
tu.plot_hr(tracks)
```

**2.** `log_Teff` against age.

```python
tu.plot_vs_age(track, ['log_Teff'])
```

**3.** `LogR_rsun` against age.

```python
tu.plot_vs_age(track, ['LogR_rsun'])
```

## Exercise

The table holds no [Fe/H] = +0.5, so this case cannot take an atmosphere of its own metallicity: run 4.6 with `ALATM_FEH = -0.5` (under `unmapped`, `alatm_feh`) instead, and compare its track with 4.6's at [Fe/H] = 0.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
