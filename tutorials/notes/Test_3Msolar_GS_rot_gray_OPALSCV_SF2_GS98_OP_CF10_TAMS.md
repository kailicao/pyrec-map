# E.7 A rotating 3 M☉ star to the end of the main sequence

Case `Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_TAMS` of YREC's examples (`examples/run_rotation_to_RG/`), run by PyREC from its YAML configuration.

**What it teaches.** The first of the folder's two cases, a 3 M☉ model with settling and rotation from a seed to central $`X`$ = 0.0001, whose last model starts the second, `…_RGp2diffrotI2`, up the red giant branch with radial differential rotation (the folder's readme is empty; the cases' `DESCRIP`). The suite's 9.x cases `…_RGp2diffrotI0`, `I1`, and `I3cz2` are the same giant run with other settings.

**Length.** A rescaling of 2 models, an evolution to 0.1 Gyr, then to central $`X`$ = 0.0001 (at most 1000 models each).

The notebook: [`tutorials/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_TAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_TAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_TAMS'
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

`NUMRUN = 3`; `KINDRN(1) = 3`; `KINDRN(2) = 1`; `KINDRN(3) = 1`; `RSCLM(1) = 3.00`; `RSCLX(1) = 0.71961003`; `RSCLZ(1) = 0.01649314`; `NMODLS(1) = 2`; `NMODLS(2) = 1000`; `NMODLS(3) = 1000`; `ENDAGE(2) = 1.0D8`; `END_XCEN(3) = 0.0001`; `FFIRST = …/p300gs98z0188.nmo`.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['NUMRUN', 'KINDRN', 'RSCLM', 'RSCLX', 'RSCLZ', 'NMODLS', 'ENDAGE', 'END_XCEN', 'FFIRST']))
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
OTHERS = {}
tracks = {'E.7 (this case)': track}
tracks.update({f'{n} {c}'[:40]: tu.read_track(p) for n, c in OTHERS.items()
               if (p := tu.find_output(c))})
print(list(tracks))
track
```

## Plots

**1.** The HR diagram.

```python
tu.plot_hr(track)
```

**2.** The surface and central angular velocities against age.

```python
tu.plot_vs_age(track, ['Omega_sur', 'Omega_cen'])
```

**3.** The convective core.

```python
tu.plot_convection(track)
```

## Exercise

Run the second case, `…_RGp2diffrotI2`, from the end of this one (make its configuration from the folder's namelists with `pyrec.config.namelists_to_yaml`, as in E.6's exercise): its `FFIRST` names YREC's stored copy of that model (`startmodels/tams/…_TAMS.last`); to start from this run's own, set it to the run folder's `.last`. Then plot the giant's core and envelope rotation.

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
