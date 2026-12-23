# A new design for YREC

*A high-level design (Nov 9, 2026), brought up to date with Kaili Cao's decisions of Nov 18, 2026, and with the package as it stands on pyrec's branch `main` (Dec 8, 2026): the structure the code is meant to have, kept in mind while the current code is mapped and debugged. It names responsibilities, not routines, so that bug fixes and small improvements to the Fortran leave it unchanged. Python with Numba is its scope; modern Fortran is mentioned at the end. The earlier, detailed design (modern-Fortran types, Python stubs, the COMMON-block map, Oct 25–31, 2026) is in this repository's history.*

**The pages of this design,** besides this overview:

- [State](state.md): what a run carries, each value under its descriptive name beside YREC's;
- [The families](families.md): each family's inputs and outputs;
- [Directions from MESA](directions.md): where each family could grow beyond YREC (none built);
- [The compiled tree](tree.md): what runs compiled, and what in plain Python;
- [Writing a Numba family](numba.md): how a family's hot paths are compiled;
- [The pilot: opacity](pilot-opacity.md): the first family, beside the code it wraps;
- [The families' names](names.md): each family's names beside YREC's.

## Goals

YREC's physics is mature and validated; what makes it hard to read, test, and extend is its structure: state shared through modules (COMMON blocks until recently), routines that set and read the same variables from far apart, and new physics added by editing those routines. The new structure should let an astronomer who does not read Fortran:

- **find each piece of physics** in one place, under the name of what it does;
- **replace it** with their own, in a few lines of Python, without touching the rest (not yet in a case run: The package as it is);
- **inspect any value** between two steps, or two lines, as Python allows, and **plot any array** (below, Looking inside);
- **trust the results,** because every piece is checked against the Fortran it replaces, bit for bit for the default physics;
- **run what astronomers run:** grids of models, settings that change along a track, and branches from a model.

One rule makes these possible: **everything that changes during a run lives in the model's data;** the physics and the numerical methods hold none of it. YREC keeps values between calls inside its routines (`SAVE`d locals, cached tables, ESAC06's growing `EOS(5)`); in the new structure every value a run carries has one home ([State](state.md)):

- **the `State`,** the star at one moment: arrays over the shells, scalars, and any value carried from one step to the next that changes later results;
- **a family's cache,** which the family can rebuild and which changes no result;
- **work arrays,** scratch space inside one computation.

**The test:** Copy a model in the middle of a run and run both copies on: They must match byte for byte.

## Two versions

pyrec comes in two versions, each on a branch of its own of the repository [kailicao/pyrec](https://github.com/kailicao/pyrec), and each imported as `pyrec`; these pages call them by the names in bold below (the second also "the object-oriented version"):

1. **The Fortran-tracking pyrec** (branch `legacy`), the translation as it is: one Python module per Fortran file, with Numba kernels.
2. **The package `pyrec`** (branch `main`), the design on these pages, which installs with pip: a `Model`, its families, and YREC's routines inside it, in `_translated/`, one module per Fortran file in folders by topic, which the families' defaults call unchanged.

Both translate YREC's development branch at 9568e13, the commit this site maps, and both write every output file of the 56 cases of YREC's test suite, of its 260 example cases, and of nine made-up cases byte for byte as that Fortran does (Dec 17, 2026, gfortran 13.2 on the Ohio Supercomputer Center's (OSC's) Cardinal cluster).

This site shows both, cross-referenced: Each file's page shows the Fortran-tracking routines beside their Fortran and names the family whose default wraps them, linked to that method on the object-oriented version's own pages, which link back; each family's section of [The families](families.md) names the routines its default wraps.

## The package as it is

What pyrec's branch `main` holds today, for a reader who wants to run it or cite it; the sections after this one give the design it follows.

- **Its parts.** The run: the command ([[pyrec/__main__.py|`__main__.py`]]) and the job ([[pyrec/driver.py|`driver.py`]]), runs from YAML ([[pyrec/runner.py|`runner.py`]], [[pyrec/config.py|`config.py`]]), grids ([[pyrec/grid.py|`grid.py`]]), and calibrations ([[pyrec/calibration.py|`calibration.py`]]). One step and the star: a [[pyrec/model.py#Model|`Model`]] advances its [[pyrec/state.py#State|`State`]] (156 named fields) through the stages of YREC's step, in YREC's order. The families, each a base class with YREC's default: the physics in [[pyrec/physics/__init__.py|`physics/`]] (equation of state, opacity, atmosphere, nuclear network, convection, diffusion, rotation, and mass loss) and the numerics in [[pyrec/numerics/__init__.py|`numerics/`]] (solver, time step, and rezoner). Where the families meet YREC's loops, [[pyrec/support/__init__.py|`support/`]]: the State's fields copied to the translated routines' variables and back, and the compiled chains (YREC's hot loops compiled end to end with Numba), generated so that they call the installed families' compiled methods. And YREC's routines, in `_translated/`, shown on this site beside their Fortran on each file's page.
- **One run.** `python -m pyrec NML1 NML2` runs a case from YREC's two namelist files, as YREC does, and `pyrec.run(config, output, yrec_input=..., yrec_start=...)` runs it from a YAML configuration and returns the `Model`, whose `history` holds the track. YREC's tables and starting models stay in a clone of YREC. After an install, `pyrec --check` runs one short case against a frozen reference. pyrec's README, Install and One run, gives the install, the environment variables a run reads (`YREC_INPUT`, `YREC_START`, `YREC_OUTPUT`), and why `YREC_START` names a copy of YREC's `startmodels/`: A run writes into that folder.
- **What it covers.** Every physics path that YREC's test suite and the nine made-up cases reach, from a $`0.03\,M_\odot`$ brown dwarf to $`9\,M_\odot`$, with rotation, diffusion, helium burning, and mass loss (reached only by the made-up cases: No case of the suite turns on `LMDOT`). Every one of YREC's source files is translated; the paths these cases do not reach are translated but not checked (pyrec's `docs/checks/replays.md`, Open): A run that takes one goes on through its translation, with no warning and no refusal, so its first result there is to be compared with the Fortran's. A case run takes a user's families in place of YREC's (`pyrec.run(…, families={'opacity': …})`; pyrec's `docs/families.md`).
- **How it was checked.** Whole runs: the 56 cases, the 260 example cases, and the nine made-up ones, every output file compared byte for byte with the Fortran built on the same computer, from an empty Numba cache. Routine by routine: each routine on the runs' path replayed on calls recorded from the Fortran's runs, against the Fortran file isolated by f2py, to the last bit (pyrec's `docs/checks/`). The copy test: A model copied in the middle of a run and run on matches the original byte for byte ([State](state.md)), on the ZAMS case, the solar model, and the rotating solar model with diffusion, each copy matches its original and the run's files are the Fortran's (pyrec's `docs/checks/whole-runs.md`; for the two solar models, Dec 16, 2026).
- **What a paper can cite.** The commit of pyrec's `main` that a run used, the YREC commit it translates (`pyrec --version` prints both, YREC's as 7be4133 with the fixes of three pull requests, which is the `src/` of 9568e13; `CITATION.cff` gives pyrec's citation with YREC's paper), and the checks above, with their dates; the speed figures are in pyrec's `docs/speed.md` (with a warm cache, 0.78 to 1.75 times the Fortran's time on the 49 cases that the Fortran finished of the test suite's 51 of that day, median 0.93, Dec 3, 2026; in the 2 cases where the Fortran itself stops, pyrec stops at the same model with the same exit code and files).

## The model

The central object is a `Model`: In a stellar code, a model is one star at one time, and its method `Model.model()` advances it by one step (`model.model()` on a `Model` named `model`). It holds the data (the star now, the star at the start of the step, and its history) and, as attributes, the callables that act on it, grouped in two bundles: the physics, and the numerical methods.

```text
Model                       # one star; Model.model() advances it one step
├── config: Config          # from YAML: the run's settings and stopping conditions
├── state: State            # the current star: arrays over the shells (structure, composition,
│                           #   rotation) and scalars (age, mass, model number); state.copy()
├── start: State            # the state at the start of the step
├── history: History        # a table of per-step summaries, plus full snapshots now and then (NPZ)
├── controls: list          # callables run at the start of each step, which may change any setting
├── hooks: dict             # callables run between a step's stages (Looking inside)
├── stops: list             # the stopping conditions, checked at the end of each step
├── outputs: list           # callables writing the output at the end of each step
├── physics: Physics        # what the star is made of and how it behaves (each a base class; YREC's default)
│   ├── eos: EOSBase                 # EOS
│   ├── opacity: OpacityBase         # Opacity
│   ├── atmosphere: AtmosphereBase   # Atmosphere
│   ├── network: NetworkBase         # Network: reaction rates, energy generation, neutrinos
│   ├── convection: ConvectionBase   # Convection: mixing length, overshoot, semiconvection
│   ├── diffusion: DiffusionBase     # Diffusion: settling
│   ├── rotation: RotationBase       # Rotation: transport of angular momentum, rotational mixing
│   └── mass_loss: MassLossBase      # MassLoss: winds, braking, accretion
└── numerics: Numerics      # how the equations are solved
    ├── solver: SolverBase           # Solver: the Henyey iteration
    ├── timestep: TimestepBase       # Timestep: choosing the next step
    └── rezoner: RezonerBase         # Rezoner: placing the shells
```

- **Data and behavior apart.** `State` is plain data, arrays and scalars, so that copying it, saving it, and comparing it with the Fortran's are each one line. `Physics` and `Numerics` hold no state of the star; they are given it.
- **Physics and numerics apart,** because they change for different reasons: an astronomer swaps an opacity table, a numerical analyst the solver.
- **Each family is a base class** with a fixed set of inputs and outputs, for example the opacity's `point(log_density, log_temperature, x, z, ionization, data) -> (kappa, log_kappa, dlnkappa_dlnrho, dlnkappa_dlnt, status)` ([The families](families.md)); the base class's name ends in `Base` (`OpacityBase`), and YREC's default takes the plain name (`Opacity`). The local families (`eos`, `opacity`, `atmosphere`, `network`, `convection`), which the solver and the envelope call point by point, put their hot paths, the loops a run spends its time in, in compiled (Numba) static methods, so that a whole chain of families runs compiled ([Writing a Numba family](numba.md)); the stage families, called once a step, are plain Python calling compiled kernels ([The families](families.md), Two kinds of family). A family written in plain Python works too: A case run takes it (`pyrec.run(…, families={'opacity': MyOpacity(...)})`; The package as it is), with a warning that the run will be slower (`PlainFamilyWarning`), since every compiled chain that calls it then runs in Python ([The compiled tree](tree.md) shows which).
- **The start of the step** is kept as a state of its own: YREC's operator split redoes the burning and mixing from the start-of-step composition once the structure is solved (levels 3 and 4 of [`CRRECT`](../../yrec-map/notes/crrect.f.md#crrect)), and a step that fails may be retried from it with a shorter step (below, One step).
- **The default of every family reproduces YREC,** bit for bit, each linked below to the routines it replaces.
- **Descriptive names,** each beside YREC's name (written in lower case in pyrec) for the variables the two share; the mapping is a table in the code, so that the glossary can show it ([State](state.md); [The families' names](names.md)). Each of YREC's variables has one descriptive name, the same in every table; a routine's arguments are mapped per routine, so that a YREC name meaning different quantities in different routines has one descriptive name for each.

## One step

`Model.model()` does what one pass of [main.f](../../yrec-map/notes/main.f.md)'s model loop does today, in the same order, each stage through a family:

1. the controls, in order (below);
2. `start = state.copy()`, and whether the step ages the star (`timestep`);
3. mass loss or accretion (`mass_loss`), on a step that ages the star;
4. burning, mixing, and settling of the composition over the step, with the current structure (YREC's MIX as one sequence, `advance_composition`, through `convection`, `network`, and `diffusion` in MIX's order), and the age advanced;
5. the shells placed (`rezoner`);
6. the structure solved for $`P`$, $`T`$, $`r`$, and $`L`$ at fixed composition, the burning and mixing redone with the new structure (`solver`, which calls `eos`, `opacity`, `atmosphere`, and `network`, and with rotation the `rotation` family, which YREC iterates with the structure; at levels 3 and 4 the solver redoes the composition with the same sequence, after the light elements at the start of the step, `network`);
7. the zones located, and the light elements burned (`rezoner`, `convection`, `network`);
8. the next step's length (`timestep`), the output, a summary row added to `history`, and the stopping conditions checked.

**A step that fails** to converge is retried from `start` with a shorter step, as YREC does with the step retry of its third pull request (which changes [main.f](../../yrec-map/notes/main.f.md), [crrect.f](../../yrec-map/notes/crrect.f.md), and [coefft.f](../../yrec-map/notes/coefft.f.md), and adds `stepsave.f`): the time step halved at each retry, up to five times, before the run stops.

## Looking inside

Every array can be looked at and plotted:

- **A family on its own,** without a model: for example, the opacity on a grid of $`\rho`$ and $`T`$, called as the solver calls it, and plotted.
- **A model stopped at any step,** its `State` read and its profiles plotted, then run on.
- **Hooks between a step's stages** (`model.hooks`), callables run after any of the eight stages above, which may read the state, record it, or stop the run.

How memory is managed (views, copies, preallocated arrays) is chosen for speed, as long as all three work.

## The families

Each family against the home page's topics and the routines whose behavior its default reproduces (their pages give the code, the questions, and the suspected bugs); each family's inputs and outputs are on [The families](families.md).

| Family | Topic on the home page | Today's routines |
| --- | --- | --- |
| `eos` | The equation of state | [eqstat.f](../../yrec-map/notes/eqstat.f.md), [eqstat2.f](../../yrec-map/notes/eqstat2.f.md), [oeqos06.f](../../yrec-map/notes/oeqos06.f.md), [eqscve.f](../../yrec-map/notes/eqscve.f.md), [eqsaha.f](../../yrec-map/notes/eqsaha.f.md) |
| `opacity` | Opacities | [getopac.f](../../yrec-map/notes/getopac.f.md), [getopal95.f](../../yrec-map/notes/getopal95.f.md), [getalex06.f](../../yrec-map/notes/getalex06.f.md), [gtpurz.f](../../yrec-map/notes/gtpurz.f.md), [condopacpint.f](../../yrec-map/notes/condopacpint.f.md) |
| `atmosphere` | Atmospheres, the envelope, and the boundary conditions | [surfbc.f](../../yrec-map/notes/surfbc.f.md), [envint.f](../../yrec-map/notes/envint.f.md), [qatm.f](../../yrec-map/notes/qatm.f.md), [qenv.f](../../yrec-map/notes/qenv.f.md), [surfp.f](../../yrec-map/notes/surfp.f.md), [alsurfp.f](../../yrec-map/notes/alsurfp.f.md) |
| `network` | Nuclear reactions, energy generation, and neutrinos | [engeb.f](../../yrec-map/notes/engeb.f.md), [rates.f](../../yrec-map/notes/rates.f.md), [kemcom.f](../../yrec-map/notes/kemcom.f.md), [liburn.f](../../yrec-map/notes/liburn.f.md), [sneut.f](../../yrec-map/notes/sneut.f.md) |
| `convection` | Convection, overshoot, and the mixing of composition | [tpgrad.f](../../yrec-map/notes/tpgrad.f.md), [convec.f](../../yrec-map/notes/convec.f.md), [oversh.f](../../yrec-map/notes/oversh.f.md), [sconvec.f](../../yrec-map/notes/sconvec.f.md), [mix.f](../../yrec-map/notes/mix.f.md), [mixcz.f](../../yrec-map/notes/mixcz.f.md) |
| `diffusion` | Microscopic diffusion and settling | [microdiff.f](../../yrec-map/notes/microdiff.f.md), [grsett.f](../../yrec-map/notes/grsett.f.md) |
| `rotation` | Rotation (both topics) | [getrot.f](../../yrec-map/notes/getrot.f.md), [getw.f](../../yrec-map/notes/getw.f.md), [seculr.f](../../yrec-map/notes/seculr.f.md), [rotmix.f](../../yrec-map/notes/rotmix.f.md), [vcirc.f](../../yrec-map/notes/vcirc.f.md) |
| `mass_loss` | Angular-momentum loss and mass loss | [massloss.f](../../yrec-map/notes/massloss.f.md), [mdot.f](../../yrec-map/notes/mdot.f.md), [wind.f](../../yrec-map/notes/wind.f.md), [mwind.f](../../yrec-map/notes/mwind.f.md) |
| `solver` | The structure equations and the Henyey solver | [crrect.f](../../yrec-map/notes/crrect.f.md), [coefft.f](../../yrec-map/notes/coefft.f.md), [hsolve.f](../../yrec-map/notes/hsolve.f.md), [reduce.f](../../yrec-map/notes/reduce.f.md) |
| `timestep`, `rezoner` | The time step and rezoning | [htimer.f](../../yrec-map/notes/htimer.f.md), [ytime.f](../../yrec-map/notes/ytime.f.md), [xtime.f](../../yrec-map/notes/xtime.f.md), [hpoint.f](../../yrec-map/notes/hpoint.f.md), [findsh.f](../../yrec-map/notes/findsh.f.md), [getnewenv.f](../../yrec-map/notes/getnewenv.f.md) |
| `history`, input and output | Output; Input | [wrtout.f](../../yrec-map/notes/wrtout.f.md), [wrthead.f](../../yrec-map/notes/wrthead.f.md), [putstore.f](../../yrec-map/notes/putstore.f.md), [starin.f](../../yrec-map/notes/starin.f.md), [rscale.f](../../yrec-map/notes/rscale.f.md), [getyrec7.f](../../yrec-map/notes/getyrec7.f.md), [getmodel2.f](../../yrec-map/notes/getmodel2.f.md), [parmin.f](../../yrec-map/notes/parmin.f.md) |

The numerical utilities (splines, interpolation, quadrature, linear solvers) become a small library the families share, one routine where YREC has several.

**What is dropped:** whatever YREC's test suite does not cover; the coverage is measured later.

## Grids and calibrations

**Built on `main`:** `Grid` (`pyrec/grid.py`), which runs its models one after another or in parallel processes (`pyrec.run(config, processes=n)`), with any namelist member as an axis, and the calibration as `Grid.calibrate`, not a class of its own, which also drives case runs.

Above the model sit two small classes:

```text
Grid                 # many stars: one Model per point of the parameter grid
├── models: list[Model]
└── run()            # runs them, in parallel processes if asked, and gathers their histories
Calibration          # adjusts one model's parameters until it matches the Sun or a given star
```

- **A `Grid`** comes from a configuration in which some settings are lists (below). Its results are one table, one row per model and step, keyed by the grid's parameters. YREC's "kind cards," several runs in one job, are a small grid.
- **A `Calibration`** runs a model, compares it with its target, and adjusts the mixing length and helium until they match: the Sun, or a star of given $`L`$ and $`T_\mathrm{eff}`$, as [setcal.f](../../yrec-map/notes/setcal.f.md), [chkcal.f](../../yrec-map/notes/chkcal.f.md), [setscal.f](../../yrec-map/notes/setscal.f.md), and [chkscal.f](../../yrec-map/notes/chkscal.f.md) do today.

## Controls: settings that change along a track

**Built on `main`:** `model.controls`, called at the start of every step. A case run (`pyrec.run`) takes controls, hooks, stops, and families; a family swapped by a control reaches the compiled chains. A control that returns the values it set (a mapping, name to value) has them written into its step's history row.

`model.controls` is a list of plain callables; the model calls each at the start of every step, and each may change any setting or swap any family:

```python
def evolving_alpha(model):
    model.state.mixing_length = 1.8 + 0.1 * model.state.age   # the age in Gyr

model.controls.append(evolving_alpha)
```

A mixing length that evolves, an accretion rate that follows a disk (a mass-loss family whose `rate(state)` follows it; accretion is mass loss with the other sign), a switch turned on at the end of the main sequence: Each is a control. The values the controls set are written to the history, so that a run can be reproduced.

## Branching

**Built on `main`:** `Model.copy` and `Model.from_npz`, checked by the copy test.

`branch = model.copy()` copies the state, the start-of-step state, the configuration, the history, and the controls; the physics and numerics are shared, since they hold no state of the star. The branch is then changed (`branch.physics.rotation = ...`) and advanced on its own. A branch from a saved model is `Model.from_npz(path, config)`. Both rest on the rule above: A model's data is all that defines it, which the copy test checks.

## Configuration and files

**Built on `main`:** the YAML configuration with its grid axes, the converters from the namelists and back to them (`pyrec.config.to_namelists`), models in NPZ, the tables' binary copies (`pyrec/support/npyio.py`), and the schema's full table of members (`pyrec/schema_table.py`).

- **Configuration in YAML,** one file per run: the settings of YREC's two namelists, grouped by family, with a converter from the namelists. **Any setting may be a single value or a list.** If every setting is a single value, the configuration describes one model (`Model`); each setting given as a list is an axis of a grid (`Grid`), its models every combination of the axes' values (or, if asked, the axes taken together, element by element). A setting that is itself a list (YREC's tolerances `HTOLER`, the time-step limits `ATIME`) is an axis only when given as a list of lists. One entry point, `pyrec.run(config)`, returns the model or the grid. The numbers YREC writes into its code today (limits, tolerances, switches; the earlier design's list is in this repository's history) become named settings with YREC's values as defaults.
- **Models in NPZ,** a dump of `State`, with converters both ways for YREC's model files (those [getyrec7.f](../../yrec-map/notes/getyrec7.f.md) and [getmodel2.f](../../yrec-map/notes/getmodel2.f.md) read, and the stored models of [putstore.f](../../yrec-map/notes/putstore.f.md)). The converters are also what lets each new piece be compared with the Fortran on the same model.
- **History** as a table (one row per step) written as YREC's track output is, plus NPZ snapshots at the steps the configuration asks for.
- **Tables** (opacities, equations of state, atmospheres) as binary copies (NPZ, of the arrays each table's reading fills) of YREC's text tables, kept outside the repository, in `~/.cache/pyrec/tables` or the folder `PYREC_TABLES` names; pyrec's `npyio.py` writes and reads them. The time a conversion takes does not count against the run.

## Performance

**As fast as possible**. The driver, `Model` and its loop, is plain Python; every family's hot loops run in **Numba**, in kernels that fill arrays given to them and change nothing else, which is also what lets a family be tested on its own ([Writing a Numba family](numba.md)). Tables and models are read from binary copies (NPZ), not text. With a warm cache, the package `pyrec` took 0.78 to 1.75 times the Fortran's time on the 49 test-suite cases the Fortran finishes (median 0.93; Dec 3, 2026; pyrec's `docs/speed.md`); earlier, the Fortran-tracking pyrec ran the 1 M☉ ZAMS case in 11.8–12.4 s against the Fortran's 11.4–12.4 s (Nov 18, 2026, run back to back on a busy machine). A family in plain Python works, with a speed warning (`pyrec/family.py`), and [The compiled tree](tree.md) shows what it slows down. JAX stays an option for a family other than the defaults: It could differentiate the physics for the Henyey solver's Jacobian, where YREC's hand-written derivatives hold several of today's suspected bugs ([condopacpint.f](../../yrec-map/notes/condopacpint.f.md), [engeb.f](../../yrec-map/notes/engeb.f.md); [`KNOWN_ISSUES.md`](https://github.com/yreclab/yrec/blob/9568e13/KNOWN_ISSUES.md), issue 40).

**Modern Fortran** stays possible: the same families as derived types with type-bound procedures, called from Python, for the families that need the speed once the Python is right.

## The route there

1. **The Python translation** in YREC's current structure (pyrec): one Python file per Fortran file, each routine beside its Fortran on this site, and the Fortran's apparent bugs reproduced and marked.
2. **Differential tests** against the Fortran at a frozen commit (9568e13, the commit this site maps), routine by routine, then on whole models. They reached byte identity: Every recorded call agrees with the Fortran to the last bit, and the 1 M☉ run to the ZAMS and the solar model to 4.568 Gyr write byte-identical output (pyrec's `docs/status.md`). YREC's development branch brings a test suite over its `testsuite/` and `examples/` folders (pyrec runs the 56 cases of `testsuite/` and the 260 of `examples/`) and a rebaseline protocol ([`REBASELINE_PROTOCOL.md`](https://github.com/yreclab/yrec/blob/9568e13/REBASELINE_PROTOCOL.md)) for changes meant to change results.
3. **The new structure, family by family,** starting with the opacity ([The pilot: opacity](pilot-opacity.md)): Each family's default first wraps the translated routines, then replaces them. **Bit for bit:** After every step of the restructuring, the outputs stay byte-identical with the Fortran-tracking pyrec, and so with YREC, for the default families; a change of bits is a deliberate change of its own. Bug fixes the developers confirm come in commits of their own, each with its rebaseline.

**Where it stands.** In the package `pyrec`, every family is a base class with YREC's default, which wraps the translated routines unchanged, and a `Model` drives each step of every case of YREC's test suite through the families, on a `State`, from YREC's namelists or a YAML configuration (The package as it is, above). Not yet done: the defaults replacing the routines they wrap.

## Open questions

Questions about pyrec's own design are Kaili Cao's, since he is pyrec's only developer; each is marked with his answer. Questions about YREC itself stay the team's.

1. *[KC]* **Retrying a failed step.** Should `model()` retry from `start` with a shorter step when a model fails to converge? *Settled:* It may retry; the default reproduces YREC, which retries such a step itself (One step, above).
2. *[KC]* **What to drop:** code that never runs or is never called (marked "unused?" on the pages), unless an expert wants it back. *Settled:* Whatever YREC's test suite does not cover is dropped; the coverage is measured later.
3. *[Team]* **Two settling solvers:** keep [grsett.f](../../yrec-map/notes/grsett.f.md) ("retained for backwards compatability") beside [microdiff.f](../../yrec-map/notes/microdiff.f.md), or keep one?
4. *[KC]* **Names:** keep YREC's names (`HCOMP`, `HTOLER`, `ATIME`) in `State` and the configuration, as this site does with its glossary, or move to the "more intuitively named" ones that [remap.f](../../yrec-map/notes/remap.f.md) already accepts? *Settled:* descriptive names, mapped one to one to YREC's for the variables in both, the mapping a table in the code ([State](state.md)).
5. **Values kept between calls.** *[KC]* **Where they live.** *Settled:* in the `State` if they change later results, in a family's cache if it can rebuild them, in work arrays if they are scratch; a copy of a model run on must match the original byte for byte. *[Team]* Which of YREC's saved values (`SAVE`d locals, `DATA`-initialized state, cached tables) carry information from one step to the next, and so belong to the `State`, and which are caches a family can rebuild?
6. *[KC]* **Speed:** how slow may the Python be while it is developed (a model a minute? a track an hour?), and which families get Numba kernels first? *Settled:* as fast as possible; every family in Numba, and tables and models in NPY and NPZ (Performance, above).
