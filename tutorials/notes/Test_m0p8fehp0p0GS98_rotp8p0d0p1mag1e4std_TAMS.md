# 8.6 A young Sun-like star, its disk, and its wind

Case `Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS` of YREC's test suite, run by PyREC from its YAML configuration.

**What it teaches.** "Fast launch case (8 day period, 1e5 yr disk locking), core envelope decoupling from Somers & Pinsonneault 2016, standard wind model" (`Readme Rotation Cases.txt`): The star is held at the disk's period while the disk lasts (`LDISK`, `TDISK`, `PDISK`), then spins up as it contracts and is braked by a magnetized wind (`LJDOT0`, `AWIND = 'V13'`, van Saders & Pinsonneault 2013), with settling on.

**Length.** Not stated.

**Beyond the ZAMS case** (what this case runs that 1.1's run does not reach, read from the namelists and YREC's source): rotation, diffusion and settling, the triangle time step (`LTRIST`), and phase changes without a switch (a brief convective core early on the main sequence, then core hydrogen exhaustion).

The notebook: [`tutorials/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS.ipynb`](https://github.com/kailicao/pyrec/blob/main/tutorials/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS.ipynb) in pyrec's repository (stored unexecuted; run it as `tutorials/README.md` says).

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

CASE = 'Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS'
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

`LROT = LNEW0 = LWNEW = LDISK = .TRUE.`; `WNEW = PDISK = 9.0902D-6` rad/s (an 8-day period, `namelist_physics.md`); `TDISK = 3.00D-4` Gyr (3 × 10⁵ yr, where the case's description says 1e5 yr); `CODM = 1.0D4` ("mag1e4," inferred); `FC = 0.391`; `AWIND = "V13"`, `FK = 7.2857`, `LROSSBY = .TRUE.`, `WMAX_SUN = 10.0`; `LDIFY = LDIFZ = LDIFLI = .TRUE.`; `LTRIST = .TRUE.`; `END_XCEN(2) = 0.0001`; 7.1's calibration.

The same settings in the YAML (per-kind-card lists hold one value per kind card):

```python
tu.show_settings(tu.key_settings(config, ['LROT', 'LNEW0', 'LWNEW', 'LDISK', 'WNEW', 'PDISK', 'TDISK', 'CODM', 'AWIND', 'V13', 'LROSSBY', 'WMAX_SUN', 'LDIFY', 'LDIFZ', 'LDIFLI', 'LTRIST', 'END_XCEN']))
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

**1.** `Prot_sur_d` against $`\log`$ `Age_gyr`: the plateau while disk-locked, the spin-up, and the braking.

```python
tu.plot_vs_age(track, ['Prot_sur_d'], logx=True)
```

**2.** `Omega_cen` and `Omega_sur` against age: core–envelope decoupling.

```python
tu.plot_vs_age(track, ['Omega_cen', 'Omega_sur'])
```

**3.** `Li7_sur` against age: lithium depletion by rotational mixing (inferred).

```python
tu.plot_vs_age(track, ['Li7_sur'])
```

**4.** `TauCZ_s` against age (the Rossby scaling's overturn time).

```python
tu.plot_vs_age(track, ['TauCZ_s'])
```

## Exercise

Make `TDISK` an axis, $`10^{-4}`$, $`10^{-3}`$, $`10^{-2}`$ Gyr (the documentation's recommended range).

A setting becomes a grid axis when its values are given as a list one level deeper than the setting: a per-kind-card setting, already a list, as a list of lists (`convection: {mixing_length: [[1.6, 1.6], [1.8, 1.8]]}`), and a member under `unmapped` as `{axis: [...]}`, its name in lower case (`unmapped: {s0_1_1: {axis: [4.01e-22, 4.09e-22]}}`). `pyrec.run` then runs one model per value. The exercises use YREC's names; the schema in `pyrec/config.py` gives each setting's YAML key beside its YREC name (`CMIXLA` is `convection.mixing_length`), and a member the schema does not map goes under `unmapped`.
