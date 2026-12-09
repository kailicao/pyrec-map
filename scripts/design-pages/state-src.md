# State: what a run carries

*Part of [A new design for YREC](overview.md). Every value a run carries has one home: the `State`, a family's cache, or work arrays. This page lists the `State`'s fields, each under its descriptive name beside YREC's, and says what the copy test found.*

## The three homes

- **`State`:** the star at one moment: arrays over the shells, scalars, and any value carried from one step to the next that changes later results. `state.copy()` copies it whole, `state.differences(other)` lists the fields that differ byte for byte, and `state.to_npz(path)` and `State.from_npz(path)` save and load it exactly.
- **A family's cache:** tables read once, interpolation coefficients, the tables' search guesses, values kept to save time; the family can rebuild it, and it changes no result.
- **Work arrays:** scratch space inside one computation, preallocated and passed to the kernels ([Writing a Numba family](numba.md)); nothing in them outlives the call.

**The copy test.** Copy a model in the middle of a run and run both copies on: They must match byte for byte. A value that breaks the test lives in the wrong home: It changes results, so it belongs to the `State`.

## The copy test on the 1 M☉ ZAMS case

The run's driver does the test when asked (`PYREC_COPY_AT=k`): After step $`k`$ of the run's 268, it copies the model; the original runs on to the end of its kind card's loop (a kind card is one of the runs YREC chains in one job), and its output files, screen text, and `State` are kept; the output files are put back as they were at the copy, the copy takes the original's place, and the run goes on with it. When the copy reaches the original's last step, the two are compared: every output file and the screen byte for byte, and the `State` field by field.

**What it found.** The test ran after steps 1, 2, 3, 100, 200, and 267, and the copy now matches the original byte for byte at each, with every output file as YREC's. Getting there moved two kinds of value into the `State`:

- **A setting the run writes.** After steps 100 and 200 the copy first failed (it crashed at step 100's copy, and stopped early at step 200's). Putting back the one value `LPTIME` made it identical: [HTIMER](../../yrec-map/notes/htimer.f.md) turns off its structure criterion for good near the ZAMS by setting `LPTIME`, a namelist setting, so the setting is part of the star's history. It is now the field `structure_timestep_on`; the configuration holds its starting value.
- **Tables with a tolerance.** After step 3 the copy differed. The surface opacity tables interpolated to the surface composition are rebuilt only when X or Z moves by more than a tolerance ([getalex06.f](../../yrec-map/notes/getalex06.f.md): 10⁻⁸; [getopal95.f](../../yrec-map/notes/getopal95.f.md): 10⁻⁴), so a table built at an earlier step serves later points, and its bits carry from step to step. The molecular table with its X and Z, and the OPAL table with its X, are now `State` fields (`molecular_opacity_table`, `molecular_table_x`, `molecular_table_z`, `surface_opal_table`, `surface_opal_table_x`); neither half alone made the copy identical.

Two carried values were already in the `State`: eqsaha's starting guess for the Saha equations, `saha_guess` (each EOS call starts its Newton iteration from the last call's result, which changes results), and the network's saved scalars, `network_saved` (engeb's `SAVE`d values, read only below `TCUT(1)`).

**Shared arrays.** While the default families wrap the translated routines, the running model's `State` is a view of the translated modules' arrays: Its arrays are the very arrays the translated routines and kernels read, and its scalars are copied into those modules before each stage and back after it. Some of those arrays are also held inside the kernels' data tuples (eqsaha's guess is one), so a copy or a restore writes values into the arrays in place and never replaces an array: Replacing one would cut it off from the tuples that hold it. After every stage the model checks that each `State` array is still the translated modules'.

**Its reach.** The test covers the 1 M☉ ZAMS case only, in which rotation, diffusion, and mass loss are off. Whether the values below stay where they are on a case with those on is open.

## Names

The object-oriented pyrec uses descriptive names, each beside YREC's name, written in lower case as the Fortran-tracking pyrec writes it. The mapping is a table in the code, so that this page, [the families' names](names.md), and the site's glossary (linked at the top of every page) can show it. There is one table for the `State` (below) and one per family module, and each of YREC's variables has one descriptive name across all of them (`latmo` is `in_atmosphere` here, in the EOS, and in the solver); a routine's arguments are mapped per routine, as [the families' names](names.md) explains.

## The fields

All 153 fields, generated from the `State` class's metadata. Shapes are YREC's, JSON being YREC's largest number of shells (its array dimension; the shells in use are `n_shells`); pyrec's arrays keep one unused element at index 0 and the same index order, so that the default families wrap pyrec unchanged. The role says what a field is: `star` (the star at this moment), `old` (YREC's start-of-step copies), `carried` (a value carried from step to step that changes later results), `work` (the solver's scratch, kept for now), or `run` (the run's bookkeeping, which may move to the model or the configuration). The last column says what is not yet checked about a field. The `work` and `run` fields sit in the `State` while the defaults wrap pyrec's routines; whether they move to the solver's work arrays and to the model or the configuration is open.

@@STATE_TABLE@@

## The caches

What the defaults keep as caches, each rebuilt by its family or shown not to change results:

- **The tables** (opacity, EOS, atmosphere), read once at the setup into pyrec's modules, and passed to the kernels as data (`kernel_args()`).
- **The tables' search guesses:** the EOS's SCV stencil (`IDTSCV`, `IDP`) and OPAL's `K3`, `L2`; the opacity's table indices (`IT`, `ID`), getopal95's, and condopacp's guesses. Resetting the EOS's at every point changed no result, and the copy test left all of them unrestored with the copy identical.
- **Each family's settings,** read from the run's settings (still pyrec's modules, filled from YREC's namelists) into the kernels' data.

## Values YREC keeps between calls

YREC's `SAVE`d locals, `DATA`-initialized state, and cached tables, as placed so far:

| Value | Home | Why |
| --- | --- | --- |
| eqsaha's `E`, `SAHEX1`, `SAHEX2` | `State` (`saha_guess`) | the next call's starting guess; it changes results |
| engeb's `SAVE`d scalars | `State` (`network_saved`) | read below `TCUT(1)`, where they can change the neutrino-flux output |
| `LPTIME` | `State` (`structure_timestep_on`) | a setting HTIMER writes; the copy test |
| alot06's and llot95e's surface tables, with their X and Z | `State` | rebuilt only past a tolerance; the copy test |
| the tables' search guesses (EOS, opacity) | cache | the EOS's reset at every point with no change; the copy test |
| eqstat2's saved Saha derivatives, its number fractions | work arrays | set before they are read, in the same call |
| engeb's `SAVE`d arrays; mix's and coefft's rate arrays; `ctol_mod`'s `FCORR` | work arrays | set before they are read at each call |
| envint's `SAVE`s (`TAUP`, `OP`, `DP`, the step counts) | pyrec's modules, for now | the copy test left them unrestored with the copy identical; they feed later calls and printed counts (suspected bugs 3 and 4 on [envint.f](../../yrec-map/notes/envint.f.md)'s page) |
| `deuter_mod`'s `JCZ`; hpoint's, htimer's, ptime's, and getnewenv's `SAVE`d arrays; the output modules' | pyrec's modules, for now | the copy test left them unrestored with the copy identical |

The values in the last two rows changed no result on the ZAMS case; where each finally lives, and whether the test is rerun on a case with rotation, diffusion, and mass loss before that is settled, is open. Which of YREC's saved values carry information in the runs the test has not covered stays question 5 of [the overview](overview.md).
