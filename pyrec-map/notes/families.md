# The families

*Part of [A new design for YREC](overview.md). Each family is a base class with a fixed set of inputs and outputs, and a default that reproduces YREC (its commit 9568e13) bit for bit: The default runs YREC's own routines, translated one module per Fortran file, a few of them split where families meet. A family in plain Python also works, with a warning ([The compiled tree](tree.md)); [Writing a Numba family](numba.md) shows how to compile one.*

This page is the home of what each family does. Each section gives the family's interface; what it does inside, with each routine linked to its Fortran file's page, which holds the evidence; its settings, by the names a YAML file uses, with their defaults and YREC's namelist members; how to run it or write one of your own; and the results and suspected bugs that bear on it. YREC's own calibrations are [beside the families](#calibration). Each family's names beside YREC's are in [The families' names](names.md), and the directions in which a family could grow beyond YREC in [Directions from MESA](directions.md).

A setting written `group: name` is the line `name:` under `group:` in a run's YAML file, or `config.settings["group"]["name"]` in Python; "default" is the value when neither the file nor the case's namelists set it.

## Two kinds of family

- **Local families** (`eos`, `opacity`, `atmosphere`, `network`, `convection`) are called point by point inside the compiled chains: the solver's loop over the shells ([COEFFT](../../yrec-map/notes/coefft.f.md)) and the envelope's integration ([ENVINT](../../yrec-map/notes/envint.f.md)). Their hot path is a **static method over one point**, which the chains call compiled: `point`, or, for the atmosphere, its two integrands, `atmosphere_point` and `envelope_point`. Each also evaluates arrays **without a model**, through `__call__` (for example the opacity on a grid of $`\rho`$ and $`T`$; for the atmosphere, through `atmosphere_derivatives` and `envelope_derivatives`, since its `__call__` gives the fitting point of one surface). The default families read YREC's constants and tables, which `pyrec.setup(config)` loads where no run has; without them the call raises an error. Each also has `kernel_args()` (the settings and tables the kernel reads, as one tuple), `kernel_args_out()` where the family keeps saved state (the opacity's and the network's: written back after the calls), `serves(...)` (whether `point` covers a call; not the atmosphere), `plain(...)` (its own code for the calls `point` does not cover; the atmosphere's are `atmosphere_plain` and `envelope_plain`), and `domain()` (the ranges it covers, where it declares them).
- **Stage families** (`diffusion`, `rotation`, `mass_loss`, `solver`, `timestep`, `rezoner`) are called by the step, stage by stage, on the `State`, which they change in place. They have no compiled static method of their own: Their defaults are plain Python calling compiled kernels. The `network`, `convection`, and `atmosphere` families also have stage methods.

**Units.** The local families take logarithms where YREC does, base 10, in cgs: log10 of $`\rho`$ in g cm⁻³, of $`T`$ in K, of $`P`$ in dyn cm⁻², of $`r`$ in cm; $`L`$ in L☉. Converting to linear values and back would change the last bits.

**Room for later physics.** No interface fixes YREC's own choices: A family's inputs carry the full composition and the state it needs, and its outputs include the derivatives the solver uses, so that another family can supply them its own way. Where the defaults still narrow an interface, the family's section says so.

## The physics

### `eos`: the equation of state

Base class `EOSBase`; default `EOS`. Replaces [eqstat.f](../../yrec-map/notes/eqstat.f.md), [eqstat2.f](../../yrec-map/notes/eqstat2.f.md), [oeqos06.f](../../yrec-map/notes/oeqos06.f.md), [eqscve.f](../../yrec-map/notes/eqscve.f.md), and [eqsaha.f](../../yrec-map/notes/eqsaha.f.md).

```python
EOS.point(log_temperature, log_pressure, log_density, x, z, composition, ionization,
          dlnrho_dlnt, dlnrho_dlnp, cp, nabla_ad, want_derivatives, in_atmosphere, saha_iterations,
          debye_x, debye_y, debye_z, scv_stencil_t, scv_stencil_p, opal_k3, opal_l2,
          saha_guess, data)                                   # -> 28 values
EOS()(log_pressure, log_temperature, x, z, saha_guess=None, want_derivatives=True,
      composition=None)                                       # -> EOSResult
```

- **Inputs.** $`\log T`$ and $`\log P`$ (there is no density input; `point` takes $`\log T`$ first, the array call $`\log P`$ first); starting values for $`\log\rho`$ and the first derivatives; X and Z; `composition`, the point's mass fractions in the `State`'s layout, for families that read more than X and Z (the default does not); the tables' search guesses; and `saha_guess`, the Saha equations' starting guess, a `State` field set in place ([State](state.md)).
- **Outputs.** $`\log\rho`$, $`\beta = P_\mathrm{gas}/P`$, $`R/\mu`$, the degeneracy parameter $`\eta`$, $`\partial\ln\rho/\partial\ln T`$, $`\partial\ln\rho/\partial\ln P`$, $`c_P`$ (erg g⁻¹ K⁻¹), $`\nabla_\mathrm{ad}`$, and six second derivatives; then the ionization fractions and message flags (all 28 are in the `EOSBase` docstring).
- **Narrower for now.** The envelope's integration knows X and Z only; the other species it passes are the surface's.

**What it does: which EOS serves which region.** [EQSTAT2](../../yrec-map/notes/eqstat2.f.md) computes YREC's own EOS first, then replaces its result where a table covers the point:

1. **Composition and radiation.** The metals are one mixture per run, the envelope's: Any Z beyond the envelope's counts as ¹²C, or, with settling of metals (`LDIFZ`), all metals scale together. Radiation is added as $`1-\beta = aT^4/(3P)`$.
2. **Hot gas,** $`\log T \ge`$ `TSCUT` (6.0): full ionization with relativistic, degenerate electrons ([EQRELV](../../yrec-map/notes/eqrelv.f.md)); its one Coulomb term is the Debye-Hückel correction, off unless `LDH` is set.
3. **Cooler gas,** below `TSCUT`: the Saha equations for H and He ([EQSAHA](../../yrec-map/notes/eqsaha.f.md)). With `LSCV`, the tables of Saumon, Chabrier, and van Horn ([EQSCVE](../../yrec-map/notes/eqscve.f.md); [EQSCVG](../../yrec-map/notes/eqscvg.f.md) where X or Z differs from the envelope's) then overwrite the density and the first derivatives where they cover the point.
4. **The ramp between 3 and 2,** `TSCUT` − 0.5 < $`\log T`$ < `TSCUT`: With $`w = 2(\mathtt{TSCUT} - \log T)`$, the weight of the cooler result is $`W = w^3(6w^2 - 15w + 10)`$.
5. **OPAL 2006,** with `LOPALE06`, for $`1870 \le T \le 2\times10^8`$ K and $`\log\rho \le 7`$ ([OEQOS06](../../yrec-map/notes/oeqos06.f.md)): Inside its table it replaces density, $`\beta`$, $`\mu`$, and the first derivatives; over the table's outermost cells the two are averaged with the linear weight of [EQBOUND06](../../yrec-map/notes/eqbound06.f.md). The precedence is therefore OPAL, then SCV, then YREC's own.

**The second derivatives** and $`\eta`$ are always YREC's own, whichever table gives the density. The ionization fractions are the SCV tables' where `eos: scv` is on and they cover the point, and YREC's own elsewhere; OPAL gives none.

**A point outside every table** does not stop the run: YREC's own EOS, from steps 2 to 4, stands. A negative $`\beta`$ or a Saha iteration that does not converge only writes a line; a NaN in the interior fails the step, which is retried at half its length.

**Settings.**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `eos: opal2006` | false | `LOPALE06` | OPAL 2006 on top of YREC's EOS |
| `eos: opal2006_table` | none | `FOPALE06` | its file, computed for one Z, which it uses at every point |
| `eos: scv` | false | `LSCV` | the SCV tables below `TSCUT` |
| `eos: fully_ionized_log_t` | 6.0 (log K) | `TSCUT` | full ionization above; the ramp is the 0.5 dex below |
| `eos: debye_huckel` | false | `LDH` | the Debye-Hückel correction |
| `eos: debye_huckel_min`, `eos: debye_huckel_max` | −1, 1 | `ETADH0`, `ETADH1` | the range of $`\eta`$ over which that correction goes, linearly, from its form without electron degeneracy to its smaller form with full degeneracy |
| `eos: numerical_derivatives` | false | `LNUMDERIV` | second derivatives by differences (slower: the plain code runs) |

The other `eos` settings name the SCV and Fermi tables' files. Both EOS switches are off by default, but most of YREC's test cases turn both on.

**Options beyond YREC.** Pass one as `families={"eos": ...}` to `pyrec.run`.

- `BlendedEOS(log_t, log_p, table, log_density=(lo, hi))` (`pyrec/physics/eos_blend.py`) blends a table of one's own, for one composition, into YREC's EOS, with a weight rising from 0 to 1 between two values of $`\log\rho`$.
- `HeliumCoreEOS()` (`pyrec/physics/eos_core.py`) is for a core that burns helium: YREC's own EOS at the point's Z, plus OPAL's difference from it at the table's Z. It is the default to the bit until the metals pass the table's Z by 0.001.
- `MesaEOS()` (`pyrec/mesa/families.py`) is MESA's EOS, and needs a MESA installation. YREC's EOS still runs first, for the ionization fractions that the conductive opacity reads.
- `consistency` (`pyrec/physics/eos_checks.py`) tests any EOS family's thermodynamic consistency on a grid, without a run.

**A method of one's own.** Subclass `EOS`, call its kernel inside `point`, and change the result, as `BlendedEOS` does:

- `point` is a static method compiled with `accel.njit(inline="always", _nrt=False)`. The solver's loop calls it at every shell in every iteration, and the integrations of the atmosphere and the envelope at every step.
- It returns the 28 values in the order of `EOS_POINT_FIELDS`, with derivatives that belong to its density, and sets `ionization`.
- `kernel_args()` hands it its data; `update_hints` and `plain` (the same computation, uncompiled, with EQSTAT's arguments) must follow.

**Results and suspected bugs.**

- In a helium-burning core, OPAL's result keeps the Z of its table, so that the core's density does not follow helium's turning into carbon and oxygen, and core helium burning takes up to 1.9 times as long; pyrec keeps this ([eqstat2.f, bug 2](../../yrec-map/notes/eqstat2.f.md#b2)). `HeliumCoreEOS` corrects it.
- In the ramp of step 4, two of the second derivatives are blended wrongly, which slows the solver's convergence and leaves the converged models as they are; pyrec keeps this ([eqstat2.f](../../yrec-map/notes/eqstat2.f.md), step 5).

Directions (not implemented): [a blended EOS over any composition](directions.md#eos).

### `opacity`: opacities

Base class `OpacityBase`; default `Opacity`. Replaces [getopac.f](../../yrec-map/notes/getopac.f.md), [getopal95.f](../../yrec-map/notes/getopal95.f.md), [getalex06.f](../../yrec-map/notes/getalex06.f.md), [gtpurz.f](../../yrec-map/notes/gtpurz.f.md), and [condopacpint.f](../../yrec-map/notes/condopacpint.f.md). The first family built: [The pilot: opacity](pilot-opacity.md).

```python
Opacity.point(log_density, log_temperature, x, z, composition, ionization, data)
    # -> (kappa, log_kappa, dlnkappa_dlnrho, dlnkappa_dlnt, status)
Opacity()(log_density, log_temperature, x, z, ionization=None, composition=None)  # -> OpacityResult
```

- **Inputs.** $`\log\rho`$, $`\log T`$, X, Z, the point's whole `composition` (the default does not read it), and the ionization fractions of H and He (fully ionized by default without a model), which the conductive opacity reads.
- **Outputs.** The Rosseland mean $`\kappa`$ (cm² g⁻¹), $`\log\kappa`$, $`\partial\ln\kappa/\partial\ln\rho`$, $`\partial\ln\kappa/\partial\ln T`$, and a status, nonzero where the kernel leaves a point to `plain`.

**What it does: which table serves which temperature.** [GETOPAC](../../yrec-map/notes/getopac.f.md) combines four sources:

1. **Molecular tables,** $`\log T \le`$ `TMOLMAX` (4.1): those of Ferguson et al. 2005, which YREC calls ALEX06 ([GETALEX06](../../yrec-map/notes/getalex06.f.md)).
2. **Interior tables,** $`\log T \ge`$ `TMOLMIN` (4.0): OPAL's or OP's, whichever file the run names, up to Z = 0.12 ([GETOPAL95](../../yrec-map/notes/getopal95.f.md)).
3. **The ramp** between them is linear in $`\kappa`$: $`\kappa = w\,\kappa_\mathrm{int} + (1-w)\,\kappa_\mathrm{mol}`$, with $`w`$ rising from 0 at `TMOLMIN` to 1 at `TMOLMAX`.
4. **Helium-burning cores,** Z > 0.1 and $`\log T \gt{} 7`$: $`\log\kappa`$ is linear in Z between the interior table at Z = 0.1 and the table for Z = 1 ([GTPURZ](../../yrec-map/notes/gtpurz.f.md)), which `LPUREZ` loads. Without it, the run stops there.
5. **Conduction:** $`1/\kappa = 1/\kappa_\mathrm{rad} + 1/\kappa_\mathrm{cond}`$, from Potekhin's table with `LCONDOPACP`, the metals taken as O ([CONDOPACPINT](../../yrec-map/notes/condopacpint.f.md)). Where that is off or does not cover the point, a fit to Hubbard and Lampe serves $`\log T \ge 4.2`$ and $`\log\rho \ge 2\log T - 13`$; elsewhere there is no conduction.

**The surface-mixture table.** At the start, YREC interpolates the interior tables once to the Z of `ZOPAL951` and once more to the envelope's X ([LL95TBL](../../yrec-map/notes/ll95tbl.f.md), [OP95XTAB](../../yrec-map/notes/op95xtab.f.md)). A point with that Z and X is then interpolated in $`T`$ and $`\rho`$ only, one with that Z alone also in X, and any other in Z too, which is slower: Set it to the star's Z. It is remade when rezoning finds a new surface X ([SURFOPAC](../../yrec-map/notes/surfopac.f.md)), and is a `State` field ([State](state.md)).

**Outside the tables.** A temperature outside the interior table stops the run, and so does Z > 0.12 between the ramp to the molecular tables (`TMOLMIN`) and $`\log T = 7`$. A density outside the interior or the molecular tables does not: YREC extrapolates and says nothing. The check below does.

**Settings.**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `opacity: op_opal_format` | none; must be true | `LOPAL95` | the interior tables |
| `opacity: interior_table` | none | `FLIV95` | their file; it fixes the metals' mixture |
| `opacity: surface_table_z` | none | `ZOPAL951` | the Z of the surface-mixture table |
| `opacity: alexander2006` | false; must be true | `LALEX06` | the molecular tables |
| `opacity: molecular_table` | none | `FALEX06` | their file |
| `opacity: molecular_only_log_t`, `opacity: atomic_only_log_t` | 4.0, 4.1 (log K) | `TMOLMIN`, `TMOLMAX` | the ramp's ends |
| `opacity: pure_z` | false | `LPUREZ` | the table for Z = 1; needed for helium burning |
| `opacity: pure_z_table` | none | `FPUREZ` | its file |
| `opacity: pure_z_extrapolation` | 10 | `TOLLAOL` | its margin in density, a natural logarithm: 2.3 dex |
| `opacity: conductive_potekhin` | false | `LCONDOPACP` | Potekhin's conduction |
| `opacity: conductive_table` | none | `FCONDOPACP` | its file |

**Options beyond YREC.** One family fills the slot, passed as `families={"opacity": ...}`:

- `AesopusOpacity(table)` (`pyrec/physics/aesopus.py`) replaces the molecular tables by an ÆSOPUS file in MESA's format, which follows the point's own C, N, and O.
- `ConductiveOpacity(file)` (`pyrec/physics/conduction.py`) replaces Potekhin's conductive table, and needs `conductive_potekhin: true`. It reads the four files of Cassisi et al. 2021 as they are: `condtab21_I.dat` (without the correction of Blouin et al. 2020 for H and He), `condtab21nd.dat` (with it), and `condtab21wd.dat` and `condtab21sd.dat` (with it damped weakly and strongly). YREC's input does not hold them.
- `MesaOpacity(**settings)` (`pyrec/mesa/families.py`) is MESA's radiative and conductive opacity, and needs a MESA installation.
- `JaxOpacity(grid)` (`pyrec/physics/jax_opacity.py`) interpolates an opacity tabulated on a grid (`tabulate` makes one from YREC's) in JAX, with JAX's derivatives, for gradients with respect to the point or the table. It runs as plain Python, so a star's run with it is many times slower.
- `ScaledOpacity(1.1)` (`pyrec/user_families.py`) is YREC's times a constant.

**Checking the tables' ranges.** With `stops=[pyrec.domain.OutsideDomain()]`, a run ends at the first model that has a shell outside the ranges a family declares; `OutsideDomain(warn=True)` warns once and goes on. It checks the interior only, not the atmosphere or the envelope.

**A method of one's own.** `KramersOpacity` (`pyrec/user_families.py`) is the pattern to copy, though no star converges with its opacity:

- `point`, static and compiled with `accel.njit(inline="always", _nrt=False)`, receives $`\log\rho`$ and $`\log T`$ and returns five values: $`\kappa`$, $`\log_{10}\kappa`$, the two logarithmic derivatives, and 0 (or a nonzero status, to pass the point to `plain`).
- `kernel_args()` returns the settings and tables that `point` finds in `data`; `plain` returns the first four values.
- The solver calls `point` at every shell, and the envelope's integrations at every step. A NaN in the interior makes the model retry the step at half its length.

**Results and suspected bugs.**

- A `surface_table_z` above 0.08 stops the run at its start, although the tables reach 0.1; pyrec keeps this ([op95ztab.f, bug 1](../../yrec-map/notes/op95ztab.f.md#b1)).

Directions: [other opacity tables](directions.md#opacity).

### `atmosphere`: atmospheres, the envelope, and the boundary conditions

Base class `AtmosphereBase`; default `Atmosphere`. Replaces [surfbc.f](../../yrec-map/notes/surfbc.f.md), [envint.f](../../yrec-map/notes/envint.f.md), [qatm.f](../../yrec-map/notes/qatm.f.md), [qenv.f](../../yrec-map/notes/qenv.f.md), [surfp.f](../../yrec-map/notes/surfp.f.md), and [alsurfp.f](../../yrec-map/notes/alsurfp.f.md).

```python
Atmosphere.atmosphere_point(log_tau, integrated, slopes, distortion_fp, log_g, in_atmosphere,
                            want_derivatives, save_for_output, log_teff, x, z, cf, ci, ctx)
Atmosphere.envelope_point(log_pressure, integrated, slopes, luminosity, distortion_fp, distortion_ft,
                          in_atmosphere, want_derivatives, save_for_output, log_teff,
                          x, z, cf, ci, ctx)                  # -> stage: 0 when done, else where the kernel
                                                              #    stopped for the plain code (1-4)
Atmosphere()(log_luminosity, log_teff, log_total_mass, x, z, mixing_length, distortion_fp,
             distortion_ft, expected_fit_log_pressure, fit_point)
                                                              # -> (log P, log T, log r) at the fitting point
Atmosphere().boundary(state, x, z, distortion_fp, distortion_ft, expected_fit_log_pressure,
                      counters)                               # -> (counters, flipped); SURFBC on the State,
                                                              #    which no run calls yet
```

- **The kernels** `atmosphere_point` and `envelope_point` are the integrands: $`d\log P/d\log\tau`$ in the atmosphere, and the slopes of $`\log(m/M)`$, $`\log T`$, and $`\log r`$ in $`\log P`$ in the envelope, in YREC's calling convention. The equation of state, opacity, and convection inside them are the installed families'.
- **Without a model:** `Atmosphere()(…)` integrates one envelope, and `atmosphere_derivatives` and `envelope_derivatives` evaluate the integrands at one point.
- **`envelope_profile`** integrates the envelope and atmosphere again at fixed steps for the stored profile, which the output module writes.
- **Narrower for now:** the composition is $`X`$ and $`Z`$ only.

**What it does**

- **The atmosphere** ([ENVINT](../../yrec-map/notes/envint.f.md), with [QATM](../../yrec-map/notes/qatm.f.md)'s slopes). A gray atmosphere is integrated from a small optical depth to the photosphere, $`d\log P/d\log\tau=g\tau f_P/(\kappa P)`$, with the temperature from a $`T`$–$`\tau`$ relation. Or the photosphere's pressure is read from a table of model atmospheres: Kurucz ([SURFP](../../yrec-map/notes/surfp.f.md)), Allard ([ALSURFP](../../yrec-map/notes/alsurfp.f.md)), or Kurucz/Castelli ([KCSURFP](../../yrec-map/notes/kcsurfp.f.md)).
- **The envelope** (ENVINT, with [QENV](../../yrec-map/notes/qenv.f.md)'s slopes, integrated by [BSSTEP](../../yrec-map/notes/bsstep.f.md) and [MMID](../../yrec-map/notes/mmid.f.md)). From the photosphere inward, at constant $`L`$, to the fitting point: the interior model's outermost shell.
- **The boundary condition** ([SURFBC](../../yrec-map/notes/surfbc.f.md)). Three envelopes give the solver its two surface equations, as follows.
- **The stored profile** ([STITCH](../../yrec-map/notes/stitch.f.md)): the envelope and atmosphere joined to the interior in the `.store` file.

**Why three envelopes in a triangle.** The solver needs two relations among $`\log P`$, $`\log T`$, $`\log r`$, and $`\log L`$ at the fitting point, with their derivatives. One envelope, integrated at a chosen $`(\log L, \log T_\mathrm{eff})`$, gives one point $`(\log P, \log T, \log r)`$ there. Three envelopes, at the corners of a small triangle in $`(\log T_\mathrm{eff}, \log L)`$, are the fewest that fix a plane, and they fix it exactly:

```math
\log r = c_1\log P + c_2\log T + c_3,\quad \log L = c_4\log P + c_5\log T + c_6,\quad \log T_\mathrm{eff} = c_7\log P + c_8\log T + c_9.
```

The first two are the solver's surface equations, and the third gives $`T_\mathrm{eff}`$ after each iteration. While the star stays inside the triangle, the nine coefficients serve again and nothing is integrated.

**Kept, moved, or remade.** SURFBC tests the star's $`(\log T_\mathrm{eff}, \log L)`$ against each side of the triangle.

- *Kept:* The star is inside. No envelope is integrated.
- *Moved:* The star is beyond a side. The corner opposite that side is reflected through the side's midpoint, $`(T,L)_i \to (T,L)_j+(T,L)_k-(T,L)_i`$, and the test is repeated until the star is inside. Only the corners that moved are integrated again. A walk of 1000 reflections stops the run.
- *Integrated again at the same corners:* The rezoner added or removed outer shells, so that the fitting point moved (`reset`, YREC's `LRESET`).
- *Remade* around the star, with corners at $`(\mp\tfrac12\Delta T, -\tfrac12\Delta L)`$ and $`(0, +\tfrac12\Delta L)`$ from it (`new_envelope`, YREC's `LNEW`): at each kind card's start, after mass loss or gain, when the fitting point is moved outward after it ([GETNEWENV](../../yrec-map/notes/getnewenv.f.md)), at every model with `boundary_every_model`, and when a table's limit is crossed. The Kurucz table gives way to the gray atmosphere at $`\log T_\mathrm{eff}\ge 3.95`$, the Allard table at its own upper limit; both return below it.

**Settings**

| Setting | Default | YREC's member | What it does |
| --- | --- | --- | --- |
| `atmosphere: t_tau_relation` | 0 | `KTTAU` | 0 Eddington, 1 Krishna Swamy, 2 Harvard–Smithsonian reference atmosphere; tables: 3 Kurucz, 4 Allard, 5 Kurucz/Castelli |
| `atmosphere: kurucz_table` | none | `FATM` | the Kurucz table's file |
| `atmosphere: allard_table` | none | `FALLARD` | the Allard table's file |
| `atmosphere: allard_at_tau_100` | false | `LALTPTAU100` | joins the Allard atmosphere at $`\tau=100`$, not at $`T=T_\mathrm{eff}`$ |
| `atmosphere: triangle_log_teff` | 0.01 dex | `TRIDT` | the triangle's width $`\Delta T`$ in $`\log T_\mathrm{eff}`$ |
| `atmosphere: triangle_log_l` | 0.08 dex | `TRIDL` | its height $`\Delta L`$ in $`\log L`$ |
| `atmosphere: boundary_every_model` | false; true with rotation | `LNEW0` | remakes the triangle at every model |
| `atmosphere: tolerance` | 3e-4 | `ATMERR` | the atmosphere integration's tolerance |
| `atmosphere: envelope_tolerance` | 3e-4 | `ENVERR` | the envelope integration's tolerance |
| `atmosphere: density_at_tau_0` | 1e-10 g cm⁻³ | `ATMD0` | the density at which the gray atmosphere starts |
| `atmosphere: spot_filling_factor` | 0 | `SPOTF` | the fraction of the surface in starspots |
| `atmosphere: spot_contrast` | 1 | `SPOTX` | the spots' temperature over the ambient one |
| `run: move_outer_fitting_point` | false, per kind card | `LSENV0A` | moves the fitting point to `outer_fitting_point` |
| `run: outer_fitting_point` | 1.26e-4, per kind card | `SENV0A` | the fitting point, $`\log_{10}(m/M)`$; give a negative number, such as -1e-7 |

The group `atmosphere` also holds the integrations' steps, the Allard table's composition, and the envelope's temperature limits.

**To change the boundary.** Nothing in the package calls `Atmosphere.boundary`. The solver's `level` calls the translated [CRRECT](../../yrec-map/notes/crrect.f.md), which calls the translated SURFBC and ENVINT directly, so a subclass that overrides `boundary`, `__call__`, or `integrate` changes nothing in a run. What a run takes from the installed family is the two kernels, their plain versions, and `envelope_profile`. There are therefore four ways, from the simplest:

- **A setting:** `t_tau_relation`, or a table.
- **A gray $`T`$–$`\tau`$ relation of one's own,** $`T^4=\tfrac34T_\mathrm{eff}^4\,(\tau+q(\tau))`$: `from pyrec.physics.atmosphere import GrayAtmosphere`, then `pyrec.run(config, out, families={'atmosphere': GrayAtmosphere(q)})`, with `t_tau_relation` 0, 1, or 2.
- **Integrands of one's own,** `atmosphere_point` and `envelope_point`, in a subclass of `Atmosphere`.
- **Another condition altogether:** a subclass of `Solver` whose `level` calls it where the default calls `crrect_boundary`.

**What such a condition must preserve.** It receives the State, the surface $`X`$ and $`Z`$, the rotational factors $`f_P`$ and $`f_T`$ (1 without rotation), and $`\log P`$ of the outermost shell. Logarithms are base 10, in dyn cm⁻², K, and cm, with $`L`$ in $`L_\odot`$. It must:

- fill the State's `envelope_fit_coefficients`, $`c_1`$ to $`c_9`$ above;
- obey `new_envelope` and `reset`, then set them to false. Others set them: the kind card's start, the mass loss (GETNEWENV included), and `Solver.prepare` the first; the rezoner the second;
- keep the triangle's corners and their $`\log P`$, $`\log T`$, and $`\log r`$ up to date, with `stored_envelope_point` and `stored_envelope_corner`, since the rezoner builds a new outer shell from them and the last model holds the corners;
- report whether anything was integrated. The solver skips level 2 when level 1 has converged and nothing was.

**Results and suspected bugs**

- [envint.f, bug 1](../../yrec-map/notes/envint.f.md#b1): With rotation and `LNEWTCZ` off, the envelope's gravity is never set and the overturn time can be NaN; pyrec keeps it.

Directions (not implemented): [other boundary conditions and starspots](directions.md#atmosphere).

### `network`: nuclear reactions, energy generation, and neutrinos

Base class `NetworkBase`; default `Network`. Replaces [engeb.f](../../yrec-map/notes/engeb.f.md), [rates.f](../../yrec-map/notes/rates.f.md), [kemcom.f](../../yrec-map/notes/kemcom.f.md), [liburn.f](../../yrec-map/notes/liburn.f.md), and [sneut.f](../../yrec-map/notes/sneut.f.md).

```python
Network.point(log_density, log_temperature, composition, shell, rates, data)
    # -> (epsilon_pp1, epsilon_pp2, epsilon_pp3, epsilon_cno, epsilon_triple_alpha, depsilon_dlnrho,
    #     depsilon_dlnt, epsilon, be7_mass_fraction, epsilon_alpha_capture, epsilon_neutrino, status)
Network.serves(log_temperature, data)                         # compiled too: the chains' fast-path test
Network()(log_density, log_temperature, composition)          # -> NetworkResult
```

- **Inputs.** $`\log\rho`$, $`\log T`$, the whole composition array (species by row; the family reads its own rows, `species`, at column `shell`), and the family's per-point rate arrays (`rate_names`), which it sets at `shell`.
- **Outputs.** The energy generation $`\epsilon`$ net of neutrinos (erg g⁻¹ s⁻¹), its derivatives $`\partial\epsilon/\partial\ln\rho`$ and $`\partial\epsilon/\partial\ln T`$, its parts by branch, the thermal neutrino losses (negative), the ⁷Be mass fraction (set only with `solar_neutrinos`), and the rates.
- **The default.** engeb's kernel, unchanged; its `SAVE`d scalars are the `State`'s `network_saved`.
- **Narrower for now.** The solver's loop reads the network's 11 results by position and holds exactly 15 rate arrays, and the composition array has 15 species.

**What it does**

- **The reactions, by number.** [ENGEB](../../yrec-map/notes/engeb.f.md) (the energy) and [RATES](../../yrec-map/notes/rates.f.md) (the burning) share one list: 1 $`\mathrm{p}+\mathrm{p}`$, 2 $`{}^3\mathrm{He}+{}^3\mathrm{He}`$, 3 $`{}^3\mathrm{He}+{}^4\mathrm{He}`$, 4 $`\mathrm{p}+{}^{12}\mathrm{C}`$, 5 $`\mathrm{p}+{}^{13}\mathrm{C}`$, 6 $`\mathrm{p}+{}^{14}\mathrm{N}`$, 7 $`\mathrm{p}+{}^{16}\mathrm{O}`$, 8 $`{}^{13}\mathrm{C}+\alpha`$, 10 $`{}^{12}\mathrm{C}+\alpha`$, 11 $`{}^{14}\mathrm{N}+\alpha`$, and 12 triple alpha. Reactions 9 ($`{}^{16}\mathrm{O}+\alpha`$) and 13 ($`{}^{12}\mathrm{C}+{}^{12}\mathrm{C}`$) are zero, so the network ends with helium burning.
- **The branches.** $`{}^7\mathrm{Be}`$ is split between electron capture (pp II) and proton capture (pp III) by their rates; $`{}^{15}\mathrm{N}+\mathrm{p}`$ is split between $`{}^{12}\mathrm{C}+\alpha`$ and $`{}^{16}\mathrm{O}+\gamma`$ by their S-factors. Neither $`{}^7\mathrm{Be}`$ nor $`{}^{15}\mathrm{N}`$ is followed in time.
- **Screening.** Weak (Salpeter) up to `weak_screening_max`, then intermediate (Graboske et al.), and strong at high density. A large value, such as 30, means weak screening always. Deuterium is not screened.
- **Neutrinos.** The energies per reaction already leave out the reactions' own neutrinos. Above the fifth temperature threshold, the thermal losses are subtracted: older fits for pair, photo-, and plasma neutrinos, or, with `old_neutrino_losses` true, those of Itoh et al. (1996), by [NEUTRINO](../../yrec-map/notes/neutrino.f.md), [NULOSSES](../../yrec-map/notes/nulosses.f.md), and [SNEUT](../../yrec-map/notes/sneut.f.md).
- **Burning over a step** (`burn`, in [MIX](../../yrec-map/notes/mix.f.md)). [KEMCOM](../../yrec-map/notes/kemcom.f.md) solves implicitly for $`\mathrm{H}`$, $`{}^3\mathrm{He}`$, $`{}^4\mathrm{He}`$, $`{}^{12}\mathrm{C}`$, $`{}^{13}\mathrm{C}`$, $`{}^{14}\mathrm{N}`$, and $`{}^{16}\mathrm{O}`$, shell by shell where radiative and once per mixed zone, with the zone's mean rates; $`{}^{18}\mathrm{O}`$ follows explicitly. It acts whenever MIX does: at the start of the step (level 1) and in the solver's levels 3 and 4.
- **The explicit network,** [EQBURN](../../yrec-map/notes/eqburn.f.md), acts at level 1 only. There it replaces KEMCOM's $`X`$, and in helium burning its $`Z`$, $`{}^{12}\mathrm{C}`$, and $`{}^{16}\mathrm{O}`$, by a rate that takes the CN cycle in equilibrium and $`{}^3\mathrm{He}`$ no higher than its equilibrium abundance. Levels 3 and 4 start again from the step's first composition and use KEMCOM alone.
- **Deuterium** (`burn_deuterium`, only with `extended_cno`). [DEUTRATE](../../yrec-map/notes/deutrate.f.md) gives the rate, and [DBURN](../../yrec-map/notes/dburn.f.md) burns it in small substeps, after mixing and settling.
- **$`{}^6\mathrm{Li}`$, $`{}^7\mathrm{Li}`$, and $`{}^9\mathrm{Be}`$** (`light_elements_start`, `light_elements`; only with `extended_cno`). [LIRATE88](../../yrec-map/notes/lirate88.f.md) computes the rates at the step's start and end, and [LIBURN](../../yrec-map/notes/liburn.f.md) burns once a step, after the structure. With rotation and its mixing both on, [GETW](../../yrec-map/notes/getw.f.md) burns them instead (`light_elements_due` is then false).
- **Bookkeeping.** `save_start` keeps the start-of-step composition (in [main.f](../../yrec-map/notes/main.f.md)); `renormalize` clips each abundance to [0, 1], Z to at most $`1 - X - {}^3\mathrm{He}`$, and sets Y to the rest.

**Settings**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `network: log_t_thresholds` | 6.5, 6.5, 6.82, 7.7, 7.5 ($`\log T`$, K) | `TCUT` | At or below: (1) no reaction, deuterium included, but those of ⁶Li, ⁷Li, and ⁹Be, whose own limit is fixed at $`\log T = 6.0`$; (2) no hydrogen burning in EQBURN; (3) no CN cycle in EQBURN; (4) no alpha captures or triple alpha; (5) no thermal neutrino losses |
| `network: extended_cno` | false | `LEXCOM` | Follows $`\mathrm{D}`$, $`{}^6\mathrm{Li}`$, $`{}^7\mathrm{Li}`$, and $`{}^9\mathrm{Be}`$, 15 species instead of 11 (nothing of the CNO cycle changes). Set it for a star that starts with deuterium: Without it, the deuterium burns and is never used up ([`starin.f` bug 7](../../yrec-map/notes/starin.f.md#b7)); a run warns |
| `network: s_factor_scales` | 0.9828, 1.0485, 0.9815, 0.9241, 1.3818, 1.0542, 1.0 (reactions 1–7) | `SSTANDARD` | Factors on the reference S-factors; entries 14–17 are pep, $`{}^7\mathrm{Be}+e`$, $`{}^7\mathrm{Be}+\mathrm{p}`$, and hep (1.0, 1.0108, 0.7819, 0.2875); entries 8–13 are not used |
| `network: new_s_factors` | false | `LNEWNUC` | Takes the S-factors from the `s0_…` settings, and replaces `s_factor_scales` by their ratios to the reference |
| `network: s0_pp` | $`4.01\times10^{-22}`$ keV b | `S0_1_1` | With `new_s_factors`, $`S(0)`$ of $`\mathrm{p}+\mathrm{p}`$; the others alike |
| `network: weak_screening_max` | 0.03 | `WEAKSCREENING` | The largest $`U_\mathrm{weak}`$ screened as weak |
| `network: old_neutrino_losses` | false | `LNULOS1` | true: Itoh et al. (1996); false: the older fits |
| `network: solar_neutrinos` | false | `LSNU` | Computes the solar neutrino fluxes |
| `network: relative_tolerance` | $`10^{-4}`$ | `RELTOL` | KEMCOM's convergence, relative |
| `network: absolute_tolerance` | $`10^{-5}`$ (mass fraction) | `ABSTOL` | KEMCOM's convergence, absolute |
| `network: max_substeps` | 50 | `KEMMAX` | KEMCOM's iterations before the run stops (iterations, not substeps) |
| `network: min_abundance` | $`10^{-20}`$ (mass fraction) | `CMIN` | Below it, KEMCOM sets an abundance to 0 |
| `network: factor_li7` | 1.0 | `SLI7` | A factor on the $`{}^7\mathrm{Li}`$ rate; `factor_li6` and `factor_be9_…` alike |

The group `network` also holds the S-factors' derivatives (`s0_slope_…`, `s0_curvature_…`), the light elements' cross sections, and the starting model's C, N, and O.

**To run it with other rates or losses,** give the family to the run; one family fills the slot, so the two below do not combine.

```python
from pyrec.physics.neutrinos import ScaledNeutrinos
from pyrec.physics.rates import TabulatedRates
model = pyrec.run(c, "out", families={"network": ScaledNeutrinos(2.0)}, **folders)
model = pyrec.run(c, "out", families={"network": TabulatedRates({"n14+p": log10_factor}, log_t)}, **folders)
```

`ScaledNeutrinos` multiplies the thermal losses, but not those that the `.snu` file reports. `TabulatedRates` multiplies reactions 1–7 by factors tabulated in $`\log T`$, in the energy and in the burning, but not the alpha captures, triple alpha, or rotation's own burning.

Two more are `ExtraEnergy(coefficient, density_exponent, temperature_exponent)` (`pyrec/physics/extra_energy.py`), which adds a source or a sink $`A\rho^a T^b`$ to the energy where $`T`$ is above the first entry of `network: log_t_thresholds`, and `MesaScreening()` (`pyrec/mesa/families.py`), which puts MESA's screening in place of YREC's on reactions 1–7 and needs a MESA installation.

**Results and suspected bugs**

- **Kept in both:** EQBURN divides by rates that can be zero, as with CNO S-factors cut a thousandfold, which gives a NaN in X and ends the run early ([eqburn.f, bug 1](../../yrec-map/notes/eqburn.f.md#b1)).
- **Kept in both:** When KEMCOM fails to converge, its message says 50 attempts whatever `max_substeps` is ([kemcom.f, bug 1](../../yrec-map/notes/kemcom.f.md#b1)).

Directions (not implemented): [larger networks](directions.md#network).

### `convection`: convection, overshoot, and the mixing of composition

Base class `ConvectionBase`; default `Convection`. Replaces [tpgrad.f](../../yrec-map/notes/tpgrad.f.md), [convec.f](../../yrec-map/notes/convec.f.md), [oversh.f](../../yrec-map/notes/oversh.f.md), [sconvec.f](../../yrec-map/notes/sconvec.f.md), [mix.f](../../yrec-map/notes/mix.f.md), and [mixcz.f](../../yrec-map/notes/mixcz.f.md).

```python
Convection.point(log_temperature, temperature, log_pressure, pressure, density, log_radius, log_mass,
                 luminosity, kappa, <the EOS's and the opacity's derivatives>, nabla_ad, ...,
                 want_derivatives, distortion_fp, distortion_ft, mixing_length, overshoot_point, data)
    # -> (nabla, nabla_rad, dnabla_dlnt, dnabla_dlnp, dnabla_dlnr, convective_velocity, convective, status)
Convection()(want_derivatives, distortion_fp, distortion_ft, mixing_length, overshoot_point, log_teff,
             **inputs)                                        # -> ConvectionResult
```

- **Inputs.** The local state (24 values in YREC's order), the rotational distortion terms $`f_P`$, $`f_T`$, the mixing length $`\alpha`$, and the shell for the adiabatic-overshoot test.
- **Outputs.** $`\nabla`$, $`\nabla_\mathrm{rad}`$, the derivatives of $`\ln\nabla`$ with respect to $`\ln T`$, $`\ln P`$, and $`\ln r`$ at a convective point (for the solver's Jacobian; elsewhere they are returned as passed in), the convective velocity (cm s⁻¹), and whether the point is convective.
- **The default.** pyrec's tpgrad kernel, unchanged.
- **Who calls it.** The compiled loops call `point`. The stage methods `mixing_flags`, `zones`, `semiconvection`, `mix_zones_mean`, and `deep_mixing` are MIX's convection blocks, which `pyrec/mixing.py`'s `advance_composition` calls in MIX's order, at level 1 (the start of the step) and at the solver's levels 3 and 4.
- **Narrower for now.** `point` takes no composition gradient and no previous velocity or time step.

**What it does**

- **The gradient.** [TPGRAD](../../yrec-map/notes/tpgrad.f.md) applies the Schwarzschild criterion: A point is convective where $`\nabla_\mathrm{rad} - \nabla_\mathrm{ad} \gt{} 10^{-6}`$. There $`\nabla`$ comes from mixing-length theory's cubic; above `adiabatic_log_t` it is $`\nabla_\mathrm{ad}`$, with no mixing-length theory.
- **The zones.** [CONVEC](../../yrec-map/notes/convec.f.md) gathers the convective shells into zones (a single convective shell is not one), lets [OVERSH](../../yrec-map/notes/oversh.f.md) move their edges, and merges zones that then overlap.
- **Where the pressure scale height is taken.** [HSUBP](../../yrec-map/notes/hsubp.f.md) gives $`H_p = P r^2 / (\rho\,G m)`$ at one shell: the zone's edge shell on the side that overshoots, before any overshoot. For the core, that is its last convective shell.
- **Core overshoot, and what limits it.** The mixed core reaches the last shell within $`d`$ in radius of its edge, with

    $$\displaystyle d = \min(\alpha\_c H\_p,\ \beta\_c\\, r\_\mathrm{edge}).$$

    The second term is there because $`H_p`$ grows without bound toward the center, so that $`\alpha_c H_p`$ could exceed a small core. It acts by default whenever core overshoot is on; `core_overshoot_limited: false` removes it. With $`\alpha_c = 0.2`$ and $`\beta_c = 0.15`$, it limits the distance where $`H_p \gt{} 0.75\,r_\mathrm{edge}`$.
- **Envelope and intermediate zones.** The envelope overshoots downward by $`\alpha_e H_p`$, and an intermediate zone both ways by $`\alpha_m H_p`$, each edge with its own $`H_p`$; no cap applies. A fully convective star has no overshoot.
- **Overshoot mixes; it does not heat.** Only the composition is mixed: $`\nabla`$ stays $`\nabla_\mathrm{rad}`$ in the overshoot region. With `adiabatic_overshoot` it becomes $`\nabla_\mathrm{ad}`$, but only below a zone that overshoots downward, never above the core.
- **Semiconvection.** After burning, at levels 3 and 4 only, [SCONVEC](../../yrec-map/notes/sconvec.f.md) extends the innermost zone (the core, where there is one) shell by shell while the next shell would be convective with the zone's composition (tried at the first shell, and estimated from it at the later ones), and no farther than the instability travels in the time step. With any of YREC's overshoot also on, the run stops.
- **Mixing the composition.** Zones are mixed instantly, to their mass-weighted mean: during burning, and again at level 1 or with semiconvection ([MIX](../../yrec-map/notes/mix.f.md)). Once the structure has converged, [MIXCZ](../../yrec-map/notes/mixcz.f.md) (`mix_zones`) mixes the convection zones of the final structure, without overshoot.

**Settings**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `convection: mixing_length` | none; must be set, above 0 ($`H_p`$) | `CMIXLA` | $`\alpha`$, one value per kind card |
| `convection: core_overshoot` | false | `LOVSTC` | Turns core overshoot on |
| `convection: core_overshoot_alpha` | 0 ($`H_p`$) | `ALPHAC` | $`\alpha_c`$ |
| `convection: core_overshoot_limited` | **true** | `LOVMAX` | Caps the distance at $`\beta_c r_\mathrm{edge}`$ |
| `convection: core_overshoot_max` | 0.15 (of the core's radius) | `BETAC` | $`\beta_c`$ |
| `convection: envelope_overshoot` | false | `LOVSTE` | Turns envelope overshoot on |
| `convection: envelope_overshoot_alpha` | 0 ($`H_p`$) | `ALPHAE` | $`\alpha_e`$ |
| `convection: intermediate_overshoot` | false | `LOVSTM` | Turns intermediate zones' overshoot on |
| `convection: intermediate_overshoot_alpha` | 0 ($`H_p`$) | `ALPHAM` | $`\alpha_m`$ |
| `convection: adiabatic_overshoot` | false | `LADOV` | $`\nabla = \nabla_\mathrm{ad}`$ in overshoot below a zone |
| `convection: semiconvection` | false | `LSEMIC` | Turns semiconvection on |
| `convection: adiabatic_log_t` | 6.9 ($`\log T`$, K) | `TGCUT` | Above it, convection is adiabatic |
| `run: full_mixing_depth` | 1.0 (mass fraction) | `DPENV` | Below 1, everything from the center out to it is mixed (levels 3 and 4) |

The spots' settings are in the group `atmosphere` (`spot_filling_factor`, `spot_contrast`, `spot_contrast_with_depth`).

**To run it.** Overshoot needs its switch and its length, since both are off by default:

```yaml
convection:
  core_overshoot: true
  core_overshoot_alpha: 0.2
```

The mixed zones, with and without overshoot, are written to the `.short` file.

**Options beyond YREC's** ([docs/options.md](https://github.com/kailicao/pyrec/blob/main/docs/options.md) shows how to turn each on). `ExponentialOvershoot` adds diffusive overshoot that decays exponentially beyond the core's or the envelope's edge; YREC's own overshoot is to be turned off beside it. `Thermohaline` adds mixing where the mean molecular weight increases outward, alone or with an overshoot, and needs `solver: iterations_level3` above 0.

**A mixing process of one's own** overrides `mixing_coefficients(state, timestep, out)`. It adds its coefficients (cm² s⁻¹) to `out`, where `out[j]` lies between shells `j` and `j + 1`; `timestep` is in s. `advance_composition` calls it after the zones are mixed and before settling, and itself diffuses the composition, so the method must not change the `State`. For mixing that carries fuel into shells where it burns within the step, `mixing_coefficients_before_burning` takes the same arguments and is called before the burning.

**Results and suspected bugs**

- **Not settled by a run:** When two semiconvective zones merge, SCONVEC keeps the upper zone's top, so that a region just found above it is not mixed; no run reached it ([sconvec.f, bug 1](../../yrec-map/notes/sconvec.f.md#b1)).

Directions (not implemented): [more convection and mixing](directions.md#convection).

### `diffusion`: microscopic diffusion and settling

Base class `DiffusionBase`; default `Diffusion`. Replaces [microdiff.f](../../yrec-map/notes/microdiff.f.md) and [grsett.f](../../yrec-map/notes/grsett.f.md).

```python
Diffusion()(state, start, timestep, mixing=None, flags=None, envelope_base_shell=None)
                                                   # the composition settled over the step, in place
Diffusion().coefficients(state)                    # None: YREC's default does not expose its coefficients
```

- **A stage family,** off by default. `pyrec/mixing.py`'s `advance_composition` calls it inside [MIX](../../yrec-map/notes/mix.f.md), after burning and mixing, so it runs at level 1 and again at the solver's levels 3 and 4, each time from the start of the step.
- **Narrower for now.** The default takes no extra coefficients: `mixing` must be `None`, and `advance_composition` passes none.

**What it does**

- **The equation.** Both sets of routines solve, in Bahcall and Loeb's units, for hydrogen and not for helium:

    ```math
    \frac{\partial X}{\partial t} = 4\pi\,\frac{\partial}{\partial m}\left[D_1 + D_2\,\frac{\partial X}{\partial r}\right],\qquad
    D_1 = f\,\frac{r^2 T^{5/2}}{\ln\Lambda}\,X\,(A_P + A_T\nabla)\,\frac{d\ln P}{dr},\qquad
    D_2 = f\,\frac{r^2 T^{5/2}}{\ln\Lambda}\,A_C.
    ```

    $`D_1`$ is settling by the pressure and temperature gradients, and $`D_2`$ diffusion down the concentration gradient. The metals obey the same equation as one species, fully ionized iron, with a further term in $`D_1`$ from hydrogen's gradient in the new routines.
- **What the two factors multiply.** `helium_factor` is $`f`$ in hydrogen's equation, so it scales both of hydrogen's coefficients. `metals_factor` is $`f`$ for the metals. With the new routines, it is also $`f`$ for each light element.
- **How that reaches the surface.** The change found at the base of the surface convection zone is applied to every shell above it. Each shell then takes $`Y = 1 - X - Z - {}^3\mathrm{He}`$. So `helium_factor` changes the surface $`X`$, and $`Y`$ by closure; `metals_factor` changes the surface $`Z`$, with the CNO isotopes in proportion, and also $`Y`$ slightly, since less settling of $`Z`$ leaves less room for $`Y`$.
- **The new routines** (`new_routines: true`). [MICRODIFF](../../yrec-map/notes/microdiff.f.md) calls [MICRODIFF_SETUP](../../yrec-map/notes/microdiff_setup.f.md), [MICRODIFF_MTE](../../yrec-map/notes/microdiff_mte.f.md) (to an even grid), [MICRODIFF_RUN](../../yrec-map/notes/microdiff_run.f.md) once per species, and [MICRODIFF_ETM](../../yrec-map/notes/microdiff_etm.f.md) (back to the shells). The coefficients, from [MICRODIFF_COD](../../yrec-map/notes/microdiff_cod.f.md), are always Thoul et al.'s full solution ([THDIFF](../../yrec-map/notes/thdiff.f.md)), with a Coulomb logarithm for each pair of species.
- **The old routines** (`new_routines: false`). [GRSETT](../../yrec-map/notes/grsett.f.md) takes its coefficients from [SETUP_GRSETT](../../yrec-map/notes/setup_grsett.f.md): Bahcall and Loeb's fits, or Thoul et al.'s with `thoul`. For the metals, only $`D_1`$ enters.
- **Substeps.** The step is cut into equal parts no longer than `substep` times helium's settling time at the outer boundary: the base of the surface convection zone, or the first shell below it with $`Y`$ above `min_y`.
- **Where it stops.** Without a convective outermost shell, nothing settles in that call, and the `.short` file says so. Once the central $`X`$ falls below `min_central_x`, settling is off for the rest of the run. Overshoot regions are not counted as mixed.
- **With rotational mixing,** [ROTMIX](../../yrec-map/notes/rotmix.f.md) calls the same routines.

**Settings**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `diffusion: helium` | false | `LDIFY` | Turns settling on |
| `diffusion: metals` | false | `LDIFZ` | Settles the metals too; sets `helium` and `thoul` true |
| `diffusion: light_species` | false | `LDIFLI` | New routines only. Settles $`{}^6\mathrm{Li}`$, $`{}^7\mathrm{Li}`$, and $`{}^9\mathrm{Be}`$; sets `helium`, `metals`, `new_routines`, and `thoul` true, `thoul_fit` false, and `coulomb_logarithm` 4 |
| `diffusion: new_routines` | false | `LNEWDIF` | true: MICRODIFF; false: GRSETT |
| `diffusion: helium_factor` | 1.0 | `FGRY` | $`f`$ for hydrogen |
| `diffusion: metals_factor` | 1.0 | `FGRZ` | $`f`$ for the metals; in the new set, for the light elements too |
| `diffusion: substep` | 0.1 (settling times) | `DT_GS` | The longest substep |
| `diffusion: min_central_x` | $`10^{-3}`$ (mass fraction) | `XMIN` | Settling ends below it |
| `diffusion: min_y` | $`10^{-3}`$ (mass fraction) | `YMIN` | The outer boundary needs more $`Y`$ |
| `diffusion: tolerance` | $`10^{-8}`$ | `GRTOL` | The iteration's convergence |
| `diffusion: max_iterations` | 10 | `NITER_GS` | The iteration's limit |
| `diffusion: thoul` | false | `LTHOUL` | Old routines only. Thoul et al.'s coefficients |
| `diffusion: thoul_fit` | false | `LTHOULFIT` | Old routines only. With `thoul`, their published fits |
| `diffusion: coulomb_logarithm` | 1 | `ILAMBDA` | Old routines only. $`\ln\Lambda`$: 2 Noerdlinger, 3 Loeb, 4 by pairs of species (with `thoul`, without `thoul_fit`), otherwise 2.2 |
| `diffusion: thoul_helium_factor` | 1.0 | `CSTMIXING` | Old routines only. With `thoul`, a further factor on hydrogen's and the metals' coefficients |

The last four rows change nothing with the new routines, nor does `thoul_metals_factor` (`CSTDIFFMIX`), the old set's further factor on the metals' $`D_1`$.

**To run it:**

```yaml
network:
  extended_cno: true        # the light elements are followed only with it
diffusion:
  helium: true
  metals: true
  light_species: true       # sets the new routines
```

`helium: true` alone runs the old routines with Bahcall and Loeb's fits. The surface abundances in the `.track` file show the effect: $`Y`$ and $`Z`$ fall on the main sequence, and $`X`$ rises.

**A settling of one's own** provides `__call__` with the signature above. It receives the `State` (YREC's logarithms, cgs), `start` (`None`, since the start-of-step composition is `state.old_composition`), `timestep` in s, the flags used for mixing, and the shell at the base of the surface zone. It changes `state.composition` in place, keeps each surface zone uniform, and returns at once where `state.settling_on` is false. The network's `renormalize` follows it, clips the abundances, and sets $`Y`$ to the rest.

**Results and suspected bugs.** None of the suspected bugs in either set of routines changed a result in the runs. One to know with the old set: Hydrogen's derivatives leave out `thoul_helium_factor`, and the metals' leave out `thoul_metals_factor` ([setup_grsett.f, bug 1](../../yrec-map/notes/setup_grsett.f.md#b1)); pyrec keeps YREC's routines as they are.

Directions (not implemented): [radiative levitation](directions.md#diffusion).

### `rotation`: rotation

Base class `RotationBase`; default `Rotation`. Replaces [getrot.f](../../yrec-map/notes/getrot.f.md), [getw.f](../../yrec-map/notes/getw.f.md), [seculr.f](../../yrec-map/notes/seculr.f.md), [rotmix.f](../../yrec-map/notes/rotmix.f.md), [vcirc.f](../../yrec-map/notes/vcirc.f.md).

```python
Rotation()(state, start, timestep)        # Omega and j over the step, the mixing, the distortion terms
Rotation().torque(state)                  # the surface's angular-momentum loss, g cm² s⁻²
Rotation().mixing_coefficients(state)     # rotational mixing, cm² s⁻¹ by interface
```

A stage family. The solver calls it after each converged structure, `rotation: iterations` times a step, each time from the start-of-step angular momentum. YREC does transport, loss, and mixing in one routine, so in the default `torque` and `mixing_coefficients` raise `NotImplementedError`. The magnetized wind's torque belongs here, since rotation's routines call it and the mass-loss stage does not; its settings keep their YAML group, `mass_loss`.

**What it does.**

- **Omega from angular momentum.** [GETROT](../../yrec-map/notes/getrot.f.md) finds $`\Omega`$ from the specific angular momentum $`j`$; each convection zone, with its overshoot ([OVROT](../../yrec-map/notes/ovrot.f.md)), follows an imposed law, a solid body by default ([WCZIMP](../../yrec-map/notes/wczimp.f.md), [SOLID](../../yrec-map/notes/solid.f.md)).
- **Loss, transport, and mixing** are driven by [GETW](../../yrec-map/notes/getw.f.md), in the order below.
- **Distortion.** [FPFT](../../yrec-map/notes/fpft.f.md) computes the factors $`f_P`$ and $`f_T`$ that the structure equations take, from the new $`\Omega`$.

**Inside GETW, without internal transport** (`rotation: mixing` off, the default):

1. GETROT gives $`\Omega`$; radiative shells keep their $`j`$.
2. [MWIND](../../yrec-map/notes/mwind.f.md) takes the loss of the whole step from the surface convection zone, or from the whole star with `rotation: solid_body`. There is no loss without a surface convection zone, with `mass_loss: wind_braking` off, or while a disk holds the star.
3. WCZIMP finds the new $`\Omega`$ of those shells. Rotation mixes no composition here.

**Inside GETW, with internal transport** (`rotation: mixing` on). The step is cut into substeps by the change of $`\Omega`$ allowed in each. In each:

1. **Structure.** [MIDMOD](../../yrec-map/notes/midmod.f.md) interpolates the structure in time, burns and settles the composition ([ROTMIX](../../yrec-map/notes/rotmix.f.md)), and finds $`\Omega`$.
2. **A fully convective star** loses angular momentum through MWIND and WCZIMP, and has no transport.
3. **Otherwise** the convection zones are mixed and [SECULR](../../yrec-map/notes/seculr.f.md) runs, up to `rotation: burning_mixing_iterations` times:
   - *Velocities.* [VCIRC](../../yrec-map/notes/vcirc.f.md) gives the velocities of meridional circulation, the GSF instability, and shear at each interface.
   - *Loss by MWIND.* If all of them vanish at the base of the surface zone (an isolated zone), MWIND takes the loss from that zone alone; otherwise, if the star is held as a solid body, from all shells. If nothing is unstable anywhere, SECULR ends here.
   - *Coefficients.* [CODIFF](../../yrec-map/notes/codiff.f.md) gives the coefficients for $`j`$ and for the composition, with the table's $`f_W`$, $`f_c`$, and $`D_0`$:

     $`D_j = f_W\,[D_0 + r\,(v_\mathrm{ES} + v_\mathrm{GSF} + v_\mathrm{shear})]`$ and $`D_X = f_W f_c\,r\,(v_\mathrm{ES} + v_\mathrm{GSF} + v_\mathrm{shear})`$

     $`D_0`$ moves angular momentum only.
   - *Transport, with the loss by MCOWIND* (skipped with `solid_body`, where only the mixing below runs). Each unstable region, or the whole interior where $`D_0`$ is on, is solved as a diffusion equation for $`j`$ ([DCOEFT](../../yrec-map/notes/dcoeft.f.md), [TRIDIA](../../yrec-map/notes/tridia.f.md)). Where the region reaches the surface zone, [MCOWIND](../../yrec-map/notes/mcowind.f.md) gives the loss as the equation's outer boundary term.
   - *Mixing.* [NDIFCOM](../../yrec-map/notes/ndifcom.f.md) mixes H, He, and metals over the same region with $`D_X`$, then the other species after the last iteration.
4. **Light elements,** where they are followed, burn at the end of the substep.

**The wind law.** With `mass_loss: matt_wind` on, the torque is $`dJ/dt = -K\,S\,\Omega\,\min(\Omega',\Omega_\mathrm{sat})^{a-1}F_\mathrm{cen}`$: $`S`$ holds the dependence on $`M`$, $`R`$, $`L`$, and photospheric pressure ([AMCALC](../../yrec-map/notes/amcalc.f.md)), $`\Omega'`$ and $`\Omega_\mathrm{sat}`$ may be scaled by the convective overturn time (below), and $`F_\mathrm{cen}`$ is the centrifugal correction. With it off, MWIND and MCOWIND pass to the older Kawaler law, [WIND](../../yrec-map/notes/wind.f.md) and [COWIND](../../yrec-map/notes/cowind.f.md).

**Settings.**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `rotation: enabled` | off | `LROT` | rotation; a start model with zero $`\Omega`$ stops the run |
| `rotation: solid_body_start` | off | `LWNEW` | starts the model as a solid body |
| `rotation: solid_body_start_omega` | 0 | `WNEW` | its $`\Omega`$, rad s⁻¹ |
| `rotation: mixing` | off | `LINSTB` | internal transport and mixing |
| `rotation: composition_mixing_efficiency` | 1 | `FC` | $`f_c`$ |
| `rotation: transport_factor` | 1 | `FW` | $`f_W`$ |
| `rotation: constant_coefficient` | off | `LCODM` | adds $`D_0`$ |
| `rotation: constant_coefficient_value` | $`2.5\times10^4`$ | `CODM` | $`D_0`$, cm² s⁻¹ |
| `rotation: solid_body` | off | `LSOLID` | the whole star as a solid body |
| `rotation: convection_zone_exponent` | 0 | `WALPCZ` | $`\Omega \propto r^p`$ in the surface zone; 0 is a solid body, −2 constant $`j`$ |
| `rotation: disk_locking` | off | `LDISK` | surface zone held at `disk_omega` (where it turns as a solid body: `convection_zone_exponent` 0 or `solid_body`), no wind, until `disk_lifetime` (Gyr) |
| `mass_loss: wind_braking` | on | `LJDOT0` | the magnetized wind's torque |
| `mass_loss: matt_wind` | off | `LMWIND` | the law above instead of Kawaler's |
| `mass_loss: wind_law` | `K97` | `AWIND` | with `matt_wind`: `K97`, `V13`, or `CUS` (own exponents, `matt_*`) |
| `mass_loss: braking_factor` | 1 | `FK` | scales the torque |

The saturation threshold is `rotation: saturation_omega` ($`3\times10^{-4}`$ rad s⁻¹), or, with `matt_wind`, `mass_loss: saturation_omega_solar` when that is below 1000. In `matt_wind`'s law, two settings scale by the overturn time $`\tau_\mathrm{cz}`$. With `mass_loss: rossby_saturation` on (the default), the threshold is multiplied by $`\tau_\odot/\tau_\mathrm{cz}`$ and $`\Omega'`$ is $`\Omega`$; with `rossby_field_scaling` on as well (as `V13` sets it), $`\Omega'`$ is $`\Omega\,\tau_\mathrm{cz}/\tau_\odot`$ and the threshold is not scaled. With `rossby_saturation` off, neither is. The instabilities' other settings are in the group `rotation`, the wind's in `mass_loss`. The substep's limit is `rotation: max_omega_change_per_substep`, or `timestep: max_omega_change_per_substep` with `timestep: named_limits` on.

**To run it.**

```yaml
rotation:
  enabled: true
  solid_body_start: true
  solid_body_start_omega: 9.09e-6    # rad/s, a period of 8 days
  mixing: true
```

The wind acts as soon as rotation is on, whether or not `mass_loss: enabled` is. The `.track` file gives the total angular momentum, the surface and central $`\Omega`$, the period in days, and the surface velocity in km s⁻¹.

**To write one,** subclass `RotationBase` and write `__call__(state, start, timestep)`, with the step in s. It changes `omega`, `specific_angular_momentum`, `composition`, and the distortion terms in place, on every pass of the structure-rotation iteration.

**Results and suspected bugs.**

- With $`D_0`$ on, the wind's loss is taken twice, by MWIND and by MCOWIND, in an iteration where the interface below the surface zone is stable and another is not ([seculr.f, bug 1](../../yrec-map/notes/seculr.f.md#b1)). With the Eddington circulation on, as in the test suite's cases, the interface was never stable; with shear alone it happened in 7% to 9% of the iterations and changed the star's angular momentum by about 0.1% early on. pyrec does the same. With $`D_0`$ on and no instability anywhere, $`D_0`$'s transport is skipped ([seculr.f](../../yrec-map/notes/seculr.f.md)).
- The wind overwrites `WNEW`, so a later card of the same job that reads its starting model from a file, with `solid_body_start` on, starts a solid body at the wrong $`\Omega`$; pyrec keeps this ([wind.f, bug 1](../../yrec-map/notes/wind.f.md#b1)).

Directions (not implemented): [rotation's structure and transport](directions.md#rotation).

### `mass_loss`: mass loss and accretion

Base class `MassLossBase`; default `MassLoss`. Replaces [massloss.f](../../yrec-map/notes/massloss.f.md), [mdot.f](../../yrec-map/notes/mdot.f.md).

```python
MassLoss()(state, timestep)   # -> the time step after mass loss, s; the State changed in place
MassLoss().rate(state)        # the signed mass change rate, g s⁻¹ (negative: loss; positive: accretion)
```

A stage family, called once on a step that ages the star, before the composition and the structure. YREC chooses the rate and applies it in one routine, so in the default `rate` raises `NotImplementedError`. The magnetized wind's torque ([WIND](../../yrec-map/notes/wind.f.md), [MWIND](../../yrec-map/notes/mwind.f.md), [COWIND](../../yrec-map/notes/cowind.f.md), [MCOWIND](../../yrec-map/notes/mcowind.f.md)) is under [`rotation`](#rotation), whose routines call it, though its settings are in this YAML group.

**What it does.**

- **Chooses the rate.** [MASSLOSS](../../yrec-map/notes/massloss.f.md) sets one signed rate, as below.
- **Limits the step.** [MDOT](../../yrec-map/notes/mdot.f.md) shortens the step so that the mass changed is at most `step_limit_total` of the star, `step_limit_convection_zone` of the surface convection zone, and half the mass outside the fitting point.
- **Changes the mass.** For a loss, MDOT compresses the shells of the surface convection zone in mass toward its base. For accretion, it adds the mass to the last shell and mixes the accreted composition through the zone.
- **Takes angular momentum with a loss.** In a rotating star the lost matter carries the surface's own specific angular momentum, $`\tfrac{2}{3}R^2\Omega`$, a loss apart from the magnetized wind's torque.
- **Remakes the envelope after accretion.** Once the structure has converged, [GETNEWENV](../../yrec-map/notes/getnewenv.f.md) moves the fitting point outward.

**How the recipes combine.** They do not add; the last one that applies replaces the others:

1. The constant rate, `mass_loss: rate`, is always set first.
2. With `mass_loss: reimers` on, Reimers' rate replaces it: $`\dot M = C\,(L/L_\odot)(R/R_\odot)/(M/M_\odot)`$, in $`M_\odot`$ yr⁻¹, where $`C`$ is `reimers_coefficient`, $`-4\times10^{-13}\,\eta`$ for Reimers' $`\eta`$.
3. The scaled solar wind, `mass_loss: solar_wind`, would replace both in a rotating star, but it is inert: It acts only if its reference rotation rate is positive, and that is a constant zero that no setting changes.

**Reimers acts at every stage of evolution.** No test of the evolutionary stage limits it: Once on, it acts on every step that ages the star, on the main sequence as on the giant branch. To confine it to the giant branch, turn it on only in the run that starts there, or write a family.

**Without a surface convection zone** YREC stops the run, since it has no shells to take the mass from (main-sequence stars above about $`1.2\,M_\odot`$). pyrec's option `MassLossFromConvectionZone` goes on without mass loss in such steps, and wherever the zone holds less than `least` (0.001) of the star's mass; the history's column `mass_not_lost` gives the mass left out, in $`M_\odot`$. Accretion still stops there.

**Accretion** is a positive constant rate. The accreted matter's entropy does not enter the structure. With YREC's rezoner the time step then falls at every model until the run dies, while the [structure limit](#timestep) on the step is on; pyrec's option `AccretingRezoner` (`pyrec.numerics.rezoner`) prevents it. Accretion with rotation in a fully convective star needs `rotation: convection_zone_exponent` at 0. Use the constant rate, not a positive Reimers coefficient: The composition's accretion terms are switched by the constant rate's sign.

**Settings.**

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `mass_loss: enabled` | off | `LMDOT` | mass loss and accretion |
| `mass_loss: rate` | $`-10^{-14}`$ | `DMDT0` | the constant rate, $`M_\odot`$ yr⁻¹; positive is accretion |
| `mass_loss: reimers` | off | `LREIMER` | Reimers' rate in place of the constant one |
| `mass_loss: reimers_coefficient` | $`-4\times10^{-13}`$ | `CREIM` | $`C`$ above, $`M_\odot`$ yr⁻¹; the default is $`\eta = 1`$ |
| `mass_loss: solar_wind` | off | `LSOLWIND` | inert |
| `mass_loss: step_limit_total` | 0.01 | `FTOTDMDT` | largest share of the star's mass in a step |
| `mass_loss: step_limit_convection_zone` | 0.1 | `FCZDMDT` | largest share of the surface zone's mass in a step |
| `mass_loss: accreted_composition` | near solar | `COMPACC` | 15 mass fractions |

The group's other settings are the magnetized wind's.

**To run it.**

```python
from pyrec.physics.mass_loss import MassLossFromConvectionZone

c.settings["mass_loss"] = {"enabled": True, "reimers": True, "reimers_coefficient": -8.0e-14}   # eta = 0.2
model = pyrec.run(c, "out", families={"mass_loss": MassLossFromConvectionZone()}, **folders)

# or accretion, with from pyrec.numerics.rezoner import AccretingRezoner
c.settings["mass_loss"] = {"enabled": True, "rate": 1.0e-9}
model = pyrec.run(c, "out", families={"rezoner": AccretingRezoner()}, **folders)
```

The same names serve in a YAML file, under `mass_loss:`. The history's `mass` shows the change.

**To write one,** subclass `MassLossBase` and write `__call__(state, timestep)`, with the step in s; it returns the step, shortened if need be. It changes `mass`, `log_total_mass`, the outer shells, and `envelope_fit_mass` in place, and the composition for accretion. To change only the recipe, a subclass of `MassLoss` can set the constant rate before it calls the default, or skip the call where no mass is to be lost.

**Results and suspected bugs.**

- Without a surface convection zone the run stops, in YREC and in pyrec, with a message that says why.
- Accretion with `rotation: disk_locking` on, begun after the disk's lifetime, gets a negative step; YREC and pyrec's default keep this ([mdot.f, bug 1](../../yrec-map/notes/mdot.f.md#b1)).
- The shells that accretion adds have no start-of-step values, which makes the step fall while the structure limit is on; `AccretingRezoner` cures it ([getnewenv.f, bug 3](../../yrec-map/notes/getnewenv.f.md#b3)).

Directions (not implemented): [mass-loss recipes and accretion](directions.md#mass-loss).

## The numerical methods

### `solver`: the structure equations and the Henyey solver

Base class `SolverBase`; default `Solver`. Replaces [crrect.f](../../yrec-map/notes/crrect.f.md), [coefft.f](../../yrec-map/notes/coefft.f.md), [hsolve.f](../../yrec-map/notes/hsolve.f.md), and [reduce.f](../../yrec-map/notes/reduce.f.md).

```python
Solver()(state, start, physics, timestep)   # -> SolveResult(converged, iterations, residuals, reason)
Solver().residuals(state)                   # the equations' residuals per shell
```

- **A stage family.** It solves for $`P`$, $`T`$, $`r`$, and $`L`$ in place; `timestep` is in s, negative for a step that does not age the star.
- **The other families.** The loop over the shells calls the local families' kernels, whose outputs hold the derivatives; nothing is differentiated numerically. The solver also calls the composition's burning, mixing, and settling at levels 3 and 4, the convection's `mix_zones` after level 4, and the rotation family. The network's `light_elements_start` is called before the solver, by the Model.
- **Narrower for now:** `residuals` is declared, and the default does not provide it.

**What it does**

- **One iteration** ([CRRECT](../../yrec-map/notes/crrect.f.md)). [COEFFT](../../yrec-map/notes/coefft.f.md) evaluates the four structure equations at each shell and calls [REDUCE](../../yrec-map/notes/reduce.f.md), which eliminates from the center outward; [HSOLVE](../../yrec-map/notes/hsolve.f.md) applies the surface equations and substitutes back. The corrections are damped by a factor that starts at `correction_start` and rises to 1.
- **The first guess** ([main.f](../../yrec-map/notes/main.f.md)). It is the last structure, or, with `extrapolate_first_guess`, that structure moved on at the last step's rates.
- **Four levels,** each with its own count of iterations; a level with a count of 0 is skipped:
  1. the composition burned with the old structure, and the old envelopes;
  2. the outer boundary checked, then iterations. The level returns at once if level 1 converged and no envelope was integrated;
  3. the composition set back to the start of the step and burned, mixed, and settled again with the new structure, then iterations;
  4. the same again, repeated `rotation: iterations` times with rotation.
- **The boundary's place.** The triangle of envelopes is checked at level 2. Level 1 looks at it only when a new one was asked for, and levels 3 and 4 never do ([`atmosphere`](#atmosphere) has the triangle).
- **Convergence.** Every correction is below the first column of `tolerances`; or, from a level's second iteration, the residuals are below its last row. The model must have converged after level 4.
- **A failed solve.** The solve fails when a correction exceeds the second column of `tolerances`, when the equation of state returns NaN, or when level 4 ends unconverged. The step is then retried: [STEPSAVE](../../yrec-map/notes/stepsave.f.md) puts the model back as it was at the start of the step, and retry $`n`$ runs from the mass loss on with $`\Delta t/2^n`$. After five retries, the last at $`\Delta t/32`$, the run stops through [STARIN](../../yrec-map/notes/starin.f.md) ("MODEL FAILED TO CONVERGE" in the `.short` file). A step that does not age the star, such as a rescaling, is not retried.

**Settings**

| Setting | Default | YREC's member | What it does |
| --- | --- | --- | --- |
| `solver: iterations_level1` | 2 | `NITER1` | the most iterations at level 1 |
| `solver: iterations_level2` | 20 | `NITER2` | at level 2 |
| `solver: iterations_level3` | 2 | `NITER3` | at level 3 |
| `solver: iterations_level4` | 0 | `NITER4` | at level 4 |
| `solver: tolerances`, rows 1–4 | 6e-5, 4.5e-5, 3e-5, 9e-5; 0.9, 0.5, 0.5, 2 | `HTOLER(1:4,:)` | for $`\log P`$, $`\log T`$, $`\log r`$, and $`L`$: the correction that counts as converged; the one that fails the solve |
| `solver: tolerances`, row 5 | 3e-5; 2.5e-6 | `HTOLER(5,:)` | the residuals that count as converged: $`P`$ and $`r`$; $`T`$ and $`L`$ |
| `solver: correction_start` | 0.8 | `FCORR0` | the fraction of the first correction applied |
| `solver: correction_increment` | 0.1 | `FCORRI` | its rise per iteration |
| `solver: extrapolate_first_guess` | false | `LNEWS` | the first guess from the last step's rates |
| `rotation: iterations` | 1 | `ITDIF1` | passes of level 4 between structure and rotation |
| `run: retry_failed_step` | true | none (pyrec's own) | false stops the run at the first failed step |
| `output: convergence_details` | true | `LCORR` | writes each iteration's corrections to `.short` |

Each retry writes a line "FAILED TO CONVERGE; RETRY n WITH TIME STEP" in the `.short` file, the first place to look when a run ends early.

**Results and suspected bugs**

- A retry does not save every run: The test suite's 0.03 $`M_\odot`$ case with Allard atmospheres (`Test_m0p03feh+0p0GS98_allard_15Gyr`) still stops after its five retries.

Directions (not implemented): [derivatives and diagnostics](directions.md#solver).

### `timestep`: the time step

Base class `TimestepBase`; default `Timestep`. Replaces [htimer.f](../../yrec-map/notes/htimer.f.md), [ytime.f](../../yrec-map/notes/ytime.f.md), and [xtime.f](../../yrec-map/notes/xtime.f.md).

```python
Timestep()(state, start)        # -> the next step, s
Timestep().ages(state)          # whether this step ages the star
Timestep().advance_age(state)   # the age advanced by the step
Timestep().counts_model(state)  # whether the step adds one to the model number
```

- **A stage family,** called last in each step, for the length of the next one. Its limits are its own configuration, not arguments.
- **The other methods.** `ages` is false for a step at zero time (a rescaled model relaxed), which skips the mass-loss and composition stages; `counts_model` is false on a pure rescaling kind card (one of the runs YREC chains in one job); `advance_age` adds the step, in years of 3.1558 × 10⁷ s, to the age in Gyr. The stopping conditions (the end age, the central abundances, the star calibration) sit beside the class.

**What it does: the limits, in the order they apply.** [HTIMER](../../yrec-map/notes/htimer.f.md) asks each limit for a step and takes the smallest:

1. **A fixed step** (`SETDT` > 0) skips every limit below but the last.
2. **Structure** ([PTIME](../../yrec-map/notes/ptime.f.md)): the largest changes of $`\log T`$, $`\log P`$, $`\log r`$, and $`L`$ at any shell over the last step. It dominates before the main sequence, and turns itself off once $`\log T_c \gt{} 7.1`$ and the gravitational luminosity is negative, for the rest of the job (a solar calibration turns it on again at each cycle).
3. **Rotation** ([WTIME](../../yrec-map/notes/wtime.f.md)), in a rotating star: the largest fractional change of $`\Omega`$.
4. **Hydrogen burning** ([XTIME](../../yrec-map/notes/xtime.f.md)). While the central X is at least 0.001, the convective core (or the central shell) may burn a set amount of X or a set fraction of it, whichever is less. After that, the hydrogen shell sets it: by the mass burned in the whole star, and by the change of X at the shell's middle.
5. **Helium burning** ([YTIME](../../yrec-map/notes/ytime.f.md)), by the same pattern in Y, except that once the central Y is below `min_central_abundance`, the core's fraction (`max_central_y_fraction`) still limits the step, beside the shell's limits, until Y falls to $`10^{-5}`$. In a core denser than 10⁵ g cm⁻³ (the approach to the helium flash) the step is instead $`10^{15}\,\mathrm{erg\,g^{-1}}/\epsilon_{3\alpha}`$ at the hottest shell, with no setting.
6. **The envelope triangle** ([ENTIME](../../yrec-map/notes/entime.f.md)), only with `LTRIST` and once limit 2 is off: The surface may not move by more than the triangle's size in $`\log T_\mathrm{eff}`$ or $`\log L`$.
7. **Growth:** at most `ATIME(13)` times the last step. Limits 2, 3, and 6 also cannot cut the step by more than this factor at once; limits 4 and 5 can.
8. **The end age** shortens the step, so that the run ends on it.

**A failed solve** is not this family's: The model repeats the step at half its length, up to five times (`run: retry_failed_step`, on by default).

**Settings.** YREC has two sets of names for the same limits. `timestep: named_limits: true` (`LNEWVARS`, false by default) replaces the old array `timestep: limits` (`ATIME`, 14 numbers) by the named settings, *and the mesh's old array with them* ([`rezoner`](#rezoner)); without it, the named settings do nothing. YREC's test cases all turn it on. The defaults below are the named ones; the array's, where it differs, is in parentheses.

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `timestep: named_structure_limit` | false (`structure_limit`: true) | `LSTRUCT_TIME` (`LPTIME`) | limit 2; set it to true with `named_limits` for a run before the main sequence |
| `timestep: max_dlog_t`, `max_dlog_p`, `max_dlog_r`, `max_dl` | 0.02, 0.04, 0.02, 0.02 (dex) | `TIME_DT`, `TIME_DP`, `TIME_DR`, `TIME_DL` (`ATIME(8)`–`(11)`) | limit 2's changes |
| `timestep: max_omega_change` | 0.08 (10) | `TIME_DW_GLOBAL` (`DTWIND`) | limit 3, a fraction |
| `timestep: min_central_abundance` | 0.001 | `TIME_CORE_MIN` (`ATIME(1)`) | central X or Y below which the shell sets the limit (for Y, beside the core's fraction) |
| `timestep: max_central_x_change`, `max_central_x_fraction` | 0.02, 0.5 | `TIME_DX_CORE_TOT`, `TIME_DX_CORE_FRAC` (`ATIME(2)`, `(3)`) | limit 4, in the core |
| `timestep: max_hydrogen_burned` | 0.0015 (M☉) | `TIME_DX_TOTAL` (`ATIME(6)`) | limit 4, in the shell: times the surface's X, the hydrogen burned |
| `timestep: max_shell_x_fraction` | 0.1 | `TIME_DX_SHELL` (`ATIME(7)`) | limit 4: the change of X itself, not a fraction, at the shell's middle |
| `timestep: max_central_y_change`, `max_central_y_fraction` | 0.02, 0.5 (0.3) | `TIME_DY_CORE_TOT`, `TIME_DY_CORE_FRAC` (`ATIME(4)`, `(5)`) | limit 5, in the core |
| `timestep: max_helium_burned` | 0.0015 (0.25) (M☉) | `TIME_DY_TOTAL` (`ATIME(14)`) | limit 5, after the core |
| `timestep: max_shell_y_fraction` | 0.1 (0.25) | `TIME_DY_SHELL` (`ATIME(12)`) | limit 5: the fraction of Y burned at any hot shell |
| `timestep: max_growth` | 1.5 | `TIME_MAX_DT_FRAC` (`ATIME(13)`) | limit 7, a factor |
| `timestep: triangle_limit` | false | `LTRIST` | limit 6; its sizes are `atmosphere: triangle_log_teff` (0.01) and `triangle_log_l` (0.08) |
| `run: fixed_timestep`, `run: end_age` | 0, 0 (yr) | `SETDT`, `ENDAGE` | limits 1 and 8, per kind card; 0 is off |

`timestep: max_omega_change_per_substep` (`TIME_DW_MIX`) belongs to [`rotation`](#rotation)'s substeps.

**A method of one's own.** Subclass `Timestep` and change what its `__call__(state, start)` returns, or subclass `TimestepBase` for a rule of one's own. The model calls it after the structure and the zones' edges, with the star now and at the start of the step (the default reads YREC's start-of-step copies in the `State` instead), and stores the seconds it returns as the next step. It must be positive, and must itself stop at an end age. `ages`, `advance_age`, and `counts_model` have defaults that suit a star that ages at every step.

**Results and suspected bugs.**

- A star that gains mass has its step cut at every model while the structure limit (2) is on, because of the shells the accretion adds; the remedy is in the [`rezoner`](#rezoner)'s section ([getnewenv.f, bug 3](../../yrec-map/notes/getnewenv.f.md#b3)).
Directions: [step retries](directions.md#timestep).

### `rezoner`: placing the shells

Base class `RezonerBase`; default `Rezoner`. Replaces [hpoint.f](../../yrec-map/notes/hpoint.f.md), [findsh.f](../../yrec-map/notes/findsh.f.md), and [getnewenv.f](../../yrec-map/notes/getnewenv.f.md).

```python
Rezoner()(state)                        # the shells placed, in place
Rezoner().locate_zones(state)           # the edges of the convective core, the surface convection zone,
                                        #   and the hydrogen shell
Rezoner().restore_fitting_point(state)  # the earlier fitting point restored after accretion
```

- **A stage family,** called three times a step: `__call__` after the composition and before the structure, the other two after the structure. Its controls are its own configuration.

**What places the shells.** [HPOINT](../../yrec-map/notes/hpoint.f.md) makes the mesh anew at every step:

1. **Fixed points,** at most 100, across which nothing is moved: the edge of the convective core, the base of the surface convection zone, the base of the hydrogen shell, every jump in X, Z, or (with rotation) $`\log\Omega`$ above its threshold, the base of the envelope's overshoot, and the base of the finely zoned region.
2. **Between them,** shells are spaced evenly in $`\chi`$, one per unit, where

    $$\displaystyle \Delta\chi = \frac{\Delta\log m}{\delta\_m} + \frac{\Delta L}{\delta\_L L\_\mathrm{max}} - \frac{\Delta\log P}{\delta\_P},$$

    the $`L`$ term only where $`L`$ rises outward. $`\delta_P`$ has three values: in the surface convection zone, within a set distance of its base, and below.
3. **Extra shells** where X rises outward, or Z falls outward, by more than a limit between neighbors (off by default); shells closer than the smallest spacing are then dropped.

A model that would need more than `run: max_shells` (5000, YREC's `JSON`) stops the run.

**What happens to the abundances.** Each species is interpolated onto the new shells in $`\log m`$ by a spline that avoids overshoots ([OSPLIN](../../yrec-map/notes/osplin.f.md)), as are $`\log P`$, $`\log T`$, $`\log r`$, $`L`$, and $`\log\rho`$; no species' total mass is restored afterward. With rotation, the specific angular momentum is interpolated, and $`\Omega`$ follows from it. If the surface's X changed, the surface opacity table is made again.

**YREC's start-of-step copies.** The abundances and the deuterium burning rate at the start of the step move to the new shells too. The copies of $`P`$, $`T`$, $`r`$, $`L`$, and $`\rho`$ (`old_log_pressure` and the rest in the `State`) are set to the model as rezoned, before the structure is solved: They are what the time step's structure limit compares with. With `run: helium_flash_settings` (`LKUTHE`), the mesh is left alone and only these copies are made.

**`locate_zones`** ([FINDSH](../../yrec-map/notes/findsh.f.md)) finds the convective core's outer edge, the surface convection zone's base, and, once the central X is at most `ATIME(1)`, the hydrogen shell: its base (the first shell above that X), its middle (half the surface's X), and its end. The time step and the next rezoning read them.

**`restore_fitting_point`** acts only after accretion has moved the fitting point inward in mass: [GETNEWENV](../../yrec-map/notes/getnewenv.f.md) integrates the envelope from the surface and adds shells out to the earlier fitting mass, then [FPFT](../../yrec-map/notes/fpft.f.md) renews the rotational distortion.

**Settings.** The named settings act only with `timestep: named_limits: true` ([`timestep`](#timestep)); otherwise the array `rezoner: tolerances` (`HPTTOL`, 12 numbers) does. The defaults of the two are the same.

| Setting | Default | YREC's member | What it does |
|---|---|---|---|
| `rezoner: max_dlog_m` | 0.08 (dex) | `TOL_DM_MAX` (`HPTTOL(2)`) | $`\delta_m`$ |
| `rezoner: max_dl` | 0.02 | `TOL_DL_MAX` (`HPTTOL(9)`) | $`\delta_L`$, of the largest $`L`$ in the star |
| `rezoner: max_dlog_p_interior` | 0.05 (dex) | `TOL_DP_CORE_MAX` (`HPTTOL(11)`) | $`\delta_P`$ below the finely zoned region |
| `rezoner: max_dlog_p_envelope` | 0.05 (dex) | `TOL_DP_ENV_MAX` (`HPTTOL(8)`) | $`\delta_P`$ in the surface convection zone |
| `rezoner: max_dlog_p_convection_base` | 0.05 (dex) | `TOL_DP_CZBASE_MAX` (`HPTTOL(10)`) | $`\delta_P`$ in the finely zoned region |
| `rezoner: convection_base_fine_width` | 0 (dex in P) | `TOL_CZBASE_FINE_WIDTH` (`HPTTOL(7)`) | that region's reach on each side of the base; 0 is none |
| `rezoner: named_dx`, `named_dz` | 0.05, 0.05 | `FLAG_DX`, `FLAG_DZ` (`HPTTOL(3)`, `(4)`) | jumps kept as fixed points |
| `rezoner: named_domega` | 0.1 (dex) | `FLAG_DW` (`HPTTOL(12)`) | the same in $`\log\Omega`$ |
| `rezoner: max_dx`, `max_dz` | 1, 1 (off) | `TOL_DX_MAX`, `TOL_DZ_MAX` (`HPTTOL(5)`, `(6)`) | the extra shells of step 3 |
| `rezoner: min_dlog_m` | 10⁻⁸ (dex) | `TOL_DM_MIN` (`HPTTOL(1)`) | the smallest spacing |
| `atmosphere: envelope_min_log_t`, `envelope_max_log_t` | 3.0, 9.0 (log K) | `TENV0`, `TENV1` | outermost shells cooler than the first are dropped; hotter than the second, one is added |

**For a star that gains mass,** use `AccretingRezoner` (`pyrec/numerics/rezoner.py`), which gives each added shell its own values as its old ones, so that it sets no limit on the time step; nothing else changes:

```python
from pyrec.numerics.rezoner import AccretingRezoner

c.settings["mass_loss"] = {"enabled": True, "rate": 1.0e-9}      # solar masses a year
model = pyrec.run(c, "out", families={"rezoner": AccretingRezoner()})
```

With YREC's own rezoner, while the structure limit (limit 2 of [`timestep`](#timestep)) is on, the step falls by the factor `max_growth` at every model, and the run dies within about 80 (with a factor of 1.3).

**A method of one's own.** `AccretingRezoner` is the pattern: a subclass of `Rezoner` that calls the default's method and then changes the `State`. A subclass of `RezonerBase` must provide `__call__` (every array of the `State`, `n_shells`, and the start-of-step copies on the new shells) and `locate_zones`; `restore_fitting_point` is needed only for a run with accretion.

**Results and suspected bugs.**

- The shells added after accretion have no start-of-step values, which cuts the step until the run stops; pyrec's default keeps this, and `AccretingRezoner` avoids it ([getnewenv.f, bug 3](../../yrec-map/notes/getnewenv.f.md#b3)).
- Helium burning is sensitive to the mesh: A change of where HPOINT marks the base of the envelope's overshoot, which acts through the mesh alone, changes helium-burning stars with envelope overshoot strongly.

Directions (not implemented): [the mesh](directions.md#rezoner).

## Beside the families

### `calibration`: the solar and star calibrations

Not a family, and not swapped through `families=`. Class `Calibration` (`pyrec/calibration.py`), YREC's own calibrations around the kind cards. Wraps [setcal.f](../../yrec-map/notes/setcal.f.md), [chkcal.f](../../yrec-map/notes/chkcal.f.md), and [setscal.f](../../yrec-map/notes/setscal.f.md) unchanged; [chkscal.f](../../yrec-map/notes/chkscal.f.md) runs as the stop `StarCalibration` in `pyrec/numerics/timestep.py`. pyrec's own alternative is `Grid.calibrate` (`pyrec/grid.py`).

```python
pyrec.run(config, out)                      # YREC's calibration, when calibration: solar or star is true
Grid.calibrate(config, None, adjust, measure, target, tolerance,
               make_model=case_runs(folder))  # pyrec's own: any settings, any target
```

**What it does**

- **Solar.** Adjusts the initial $`X`$ and the mixing length $`\alpha`$ until a model of the Sun's age has the Sun's $`L`$ and $`R`$; with `solar_match_zx`, also $`Z`$ until its surface has the wanted $`Z/X`$. The kind cards run in threes ([SETCAL](../../yrec-map/notes/setcal.f.md) copies them for every cycle):
  1. card 1 rescales the starting model to the cycle's mass, $`X`$, and $`Z`$;
  2. card 2 evolves it to $`10^8`$ yr;
  3. card 3 evolves it to `solar_age`.
- **The step** ([CHKCAL](../../yrec-map/notes/chkcal.f.md), after each third card). If $`|\log L|`$ and $`|\log R|`$ (and $`\Delta\log Z/X`$) are within the tolerances, the job ends. If not, a Newton step with fixed derivatives gives the next $`X`$ and $`\alpha`$: $`\partial\log L/\partial X=-3.78`$, $`\partial\log R/\partial X=-0.89`$, $`\partial\log L/\partial\alpha=0.0139`$, and $`\partial\log R/\partial\alpha=-0.050`$. $`Z`$ is scaled by the ratio of the wanted $`Z/X`$ to the model's.
- **At most 14 cycles.** The counter in [main.f](../../yrec-map/notes/main.f.md) starts at 1, rises after each cycle that misses, and ends the job at 15, which is after the 14th miss. The job then ends without an error and without a summary.
- **Star.** Adjusts $`X`$ alone, at fixed $`\alpha`$ and $`Z`$, until the track has the wanted $`L`$ where its radius first crosses the wanted $`R`$. The cards run in pairs ([SETSCAL](../../yrec-map/notes/setscal.f.md) lays out 25): one rescales, one evolves, and [CHKSCAL](../../yrec-map/notes/chkscal.f.md) looks for the crossing at each model. The first miss lowers $`X`$ by 0.01; later ones take a secant step in $`\log L`$. After a match, one more pair runs with the same $`X`$ and stops at the crossing's age.

**Settings**

| Setting | Default | YREC's member | What it does |
| --- | --- | --- | --- |
| `calibration: solar` | false | `LCALS` | the solar calibration |
| `calibration: solar_age` | 4.57e9 yr | `CALSOLAGE` | card 3's end age |
| `calibration: solar_tolerance_log_l` | 1e-5 dex | `TOLL` | the tolerance on $`\log L`$ |
| `calibration: solar_tolerance_log_r` | 1e-4 dex | `TOLR` | on $`\log R`$ |
| `calibration: solar_match_zx` | false | `LCALSOLZX` | adjusts $`Z`$ too |
| `calibration: solar_zx` | 0.02292 | `CALSOLZX` | the surface $`Z/X`$ wanted |
| `calibration: solar_tolerance_log_zx` | 1e-3 dex | `TOLZ` | the tolerance on $`\log Z/X`$ |
| `run: solar_luminosity`, `run: solar_radius` | 3.8515e33 erg s⁻¹, 6.9598e10 cm | `CLSUN`, `CRSUN` | the Sun's $`L`$ and $`R`$, the target |
| `network: solar_neutrinos` | false | `LSNU` | the neutrino fluxes; the summary needs it |
| `calibration: star` | false | `LCALST` | the star calibration |
| `calibration: star_by_teff` | false | `LTEFF` | gives the star's $`T_\mathrm{eff}`$ in place of its radius |
| `calibration: star_luminosity` | none | `XLS` | the wanted $`L`$, in $`L_\odot`$ |
| `calibration: star_teff`, `star_radius` | none | `STEFF`, `SR` | the wanted $`T_\mathrm{eff}`$ (K) or $`R`$ ($`R_\odot`$) |
| `calibration: star_tolerance_luminosity` | none | `XLSTOL` | the tolerance on $`L`$, in $`L_\odot`$, not in dex |

**To run it: the Sun.** Add these lines to the settings of a solar case, which give the physics, the tables, and a starting model of 1 $`M_\odot`$:

```yaml
run:
  n_kind_cards: 3
  kind: [3, 1, 1]                        # rescale, evolve, evolve
  models_per_kind_card: [2, 1000, 1000]  # enough models to reach each age
  from_starting_model: [true, false, false]
  end_age: [0.0, 1.0e+8, 4.57e+9]        # cards 2 and 3 must be positive
  rescale_mass: [1.0]
  rescale_x: [0.7196]                    # the first guess of X
  rescale_z: [0.016493]                  # and of Z
  envelope_x: [0.7196, 0.7196, 0.7196]
  envelope_z: [0.016493, 0.016493, 0.016493]
convection:
  mixing_length: [1.7077, 1.7077, 1.7077]  # and of the mixing length
calibration:
  solar: true
  solar_age: 4.57e+9
  solar_match_zx: true
network:
  solar_neutrinos: true                  # without it, no summary is written
files:
  solar_neutrinos: '{YREC_OUTPUT}/solar.snu'
```

**The end ages.** Those of cards 2 and 3 must be positive, or the card ignores its age and runs all its models. Their values are not used: YREC puts in $`10^8`$ yr and `solar_age`. YREC's own case is `examples/run_standard_solar_model/Test_solarcal_noGS_norot`.

**Where the result is.** The `.snu` file, six lines, written only when the calibration succeeds:

1. the number of the cycle that matched, the first guesses of $`X`$ and $`\alpha`$, and the four derivatives ($`\partial\log L/\partial X`$, $`\partial\log R/\partial X`$, $`\partial\log L/\partial\alpha`$, and $`\partial\log R/\partial\alpha`$);
2. the capture rates of $`^{37}\mathrm{Cl}`$ and $`^{71}\mathrm{Ga}`$ in SNU, and ten neutrino fluxes at the Earth in $`10^{10}\ \mathrm{cm^{-2}\,s^{-1}}`$: pp, pep, hep, $`^7\mathrm{Be}`$, $`^8\mathrm{B}`$, $`^{13}\mathrm{N}`$, $`^{15}\mathrm{O}`$, $`^{17}\mathrm{F}`$, and two that are not real fluxes (the $`^3\mathrm{He}+{}^3\mathrm{He}`$ and $`^3\mathrm{He}+{}^4\mathrm{He}`$ rates);
3. the center: $`T`$ in $`10^6`$ K, $`\rho`$ in g cm⁻³, $`P`$ in $`10^{17}`$ dyn cm⁻², $`X`$, and $`Z`$;
4. **the calibrated values:** $`\alpha`$, initial $`Y`$, and initial $`Z`$, then the final $`\log L`$ and $`\log R`$ (solar units);
5. the surface convection zone: the radius of its base ($`R_\odot`$) and its mass ($`M_\odot`$), then the surface $`Y`$, $`Z`$, and $`Z/X`$;
6. the luminosities from pp I, pp II, pp III, CNO, and gravity, in $`L_\odot`$.

**To run it: a star.** Two cards, `kind: [2, 1]`, or `[3, 1]` from a pre-main-sequence start; the second with an end age past the crossing; and

```yaml
calibration:
  star: true
  star_by_teff: true
  star_teff: 5772.0
  star_luminosity: 1.0
  star_tolerance_luminosity: 0.001
```

The result is the last pair's ordinary output, with a line per try on the screen; no `.snu` summary is written. The start must be smaller than the wanted radius (bug below).

**`Grid.calibrate`, pyrec's own.** It adjusts any settings until the values a function of one's own measures on each run match a target: for instance $`\alpha`$, $`X`$, and $`Z`$ to $`\log L`$, $`\log R`$, and $`Z/X`$ (`sun_and_z_over_x_measure`). It finds the derivatives itself, from one extra run per setting, and updates them as it goes. `max_tries`, 15 by default, counts whole runs, those included. The result is `grid.calibrated`, or `None`. The docstring of `case_runs` (`pyrec/grid.py`) has a full example.

**Results and suspected bugs**

- [chkscal.f, bug 1](../../yrec-map/notes/chkscal.f.md#b1): A star calibration whose track starts above the wanted radius, as from the pre-main sequence, finds a false crossing at its second model and stops; YREC and pyrec keep it.