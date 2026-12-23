## Explanation

**Purpose.** `STARIN` provides the starting model of each run of a job: it reads the initial stellar model from a file, or keeps the one in memory, then prepares it for evolution. Along the way it can change the model's composition, extend the model toward the centre, rescale it, move the envelope's fitting point, and it computes the shell masses, the rotation quantities, the surface composition and the first convection-zone quantities.

**How it fits.**
- **Inputs:** the model file on the unit `IFIRST` ([`IOUNITS_MOD`](iounits_mod.f.md)), opened by the set-up routines; its first four characters say its format, `NMOD` (YREC7) or `MOD2` (MODEL2). The run's mixing length `CMIXL` is an argument, and `COMPMIX` (the initial model's composition code, set by the readers) is passed through to them. The run's settings come through modules filled by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) and [SETUPS](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396): [`NMLPAR_MOD`](nmlpar_mod.f.md) (the namelist: `LFIRST`, `LCORE`, `MCORE`, `FCORE`, the mixture controls, `LROT`, `LWNEW`, `WNEW`, `HPTTOL`, the spot parameters, `VNEW`, `LSCV`, `LDH` and others), [`RUNLOOP_MOD`](runloop_mod.f.md) (`IRESCA`, per run `NK`), [`CENV_MOD`](cenv_mod.f.md) (`LSENV0`, `SENV0`), [`NEWOPAC_MOD`](newopac_mod.f.md) (`LLAOL`).
- **Who calls it:** the main program, [main.f](main.f.md#file-level), at the start of each run (two calls).
- **What it calls:** the readers [GETYREC7](getyrec7.f.md#getyrec7) and [GETMODEL2](getmodel2.f.md#getmodel2); [RSCALE](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) (rescaling); for a new envelope base, the physics [EQSTAT](eqstat.f.md#eqstat), [GETOPAC](getopac.f.md#getopac), [TPGRAD](tpgrad.f.md#tpgrad) and the envelope integration [ENVINT](envint.f.md#envint); for rotation, [FPFT](fpft.f.md#fpft) and [MOMI](https://github.com/yreclab/yrec/blob/9568e13/src/momi.f#L3-L92); then [SURFOPAC](surfopac.f.md#surfopac), [SETSCV](https://github.com/yreclab/yrec/blob/9568e13/src/setscv.f#L4-L255), [PHYSIC](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), [OVROT](https://github.com/yreclab/yrec/blob/9568e13/src/ovrot.f#L2-L37) and [GETTAU](gettau.f.md#gettau).
- **Outputs:** the model in the arguments (`HS`, `HR`, `HL`, `HP`, `HT`, `HD`, `HCOMP`, `LC`, `OMEGA`, `M` and the rest), and many modules: the surface composition in [`COMP_MOD`](comp_mod.f.md) and [`COMP2_MOD`](comp2_mod.f.md) (`XENV`, `ZENV`, `ZENVM`, `AMUENV`, `FXENV`, `YENV`, `Y3ENV`), read by the equation of state and opacity routines; the previous model in [`OLDMOD_MOD`](oldmod_mod.f.md) (`HPO`, `HTO`, `HRO`, `HLO`, `TEFFLO`, the surface luminosity `HLSURO`), read by [HTIMER](htimer.f.md#htimer) and others to limit the time step, and the starting model's rotation convective flags `LCZO`, read by [CRRECT](crrect.f.md#crrect); [`OLDROT_MOD`](oldrot_mod.f.md) (`WOLD`); and [`OVRTRN_MOD`](ovrtrn_mod.f.md) (`TAUCZ0`, `PPHOT0`, `FRACSTEP`).
- **Modules:** 16 of them; besides those above, [`CONSTANTS_MOD`](constants_mod.f.md), [`DEBHU_MOD`](debhu_mod.f.md) (the Debye–Hückel composition), [`DPMIX_MOD`](dpmix_mod.f.md) (`IOVIM`), [`NMLBYPASS_MOD`](nmlbypass_mod.f.md), `JSON` from [`DIMENSIONS_MOD`](dimensions_mod.f.md), and the envelope's [`ENVSTRUCT_MOD`](envstruct_mod.f.md) (filled by `ENVINT`, shared with [STITCH](stitch.f.md#stitch), [GETTAU](gettau.f.md#gettau), [TAUINT](tauint.f.md#tauint) and others).

**The method, in order.**
1. **Stop on failure.** If `LARGE` is set (the previous model failed to converge), the run stops (exit status 1).
2. **Read or keep.** If `LFIRST(NK)` is false, the model in memory is kept, and the reading, the mixture change, and the core extension are skipped (the model is rescaled at step 5). Otherwise the format keyword decides the reader; another keyword stops the run (exit status 3). After reading: $`\Delta t`$ in seconds, `DELTS = CSECYR*DDAGE` (the step `DDAGE` is in years); for an evolved model (`MODEL > 0`), a warning if the model's mixing length differs from the run's by $`2\times10^{-3}`$ or more, or its "extended composition" switch differs (the run is no longer stopped, since 1/92). The envelope is always recomputed (`LNEW = .TRUE.`). If `LWNEW`, the model is set to solid-body rotation at `WNEW`; without rotation, the distortion factors `FP`, `FT` are 1.

    > **Question** ([lines 316–337](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L316-L337)). **The mixing-length check.** A mismatch of mixing length or composition switch now only warns. Should the run still stop, as the commented-out `STOP` did?

3. **Change the mixture** (MHP 10/24), only for a model read from file, and only if it is chemically homogeneous (every species within $`10^{-6}`$ of its central value). With `LMIXTURE`, the C, N and O isotopes are scaled so that each element's share of $`Z`$ (`HCOMP(3,·)`) becomes `FRAC_C`, `FRAC_N`, `FRAC_O`:
   
   $$\displaystyle X\_i \to X\_i\\,\frac{f\_\mathrm{C}}{(X\_{^{12}\mathrm{C}} + X\_{^{13}\mathrm{C}})/Z}\quad (i = {}^{12}\mathrm{C}, {}^{13}\mathrm{C}),$$
   
   and likewise for N (indices 7–8) and O (9–11). With `LISOTOPE`, the ratios $`^{12}\mathrm{C}`$/$`^{13}\mathrm{C}`$ = `R12_13` and $`^{16}\mathrm{O}`$/$`^{18}\mathrm{O}`$ = `R16_18` are imposed at fixed sums, and $`^3\mathrm{He}`$, $`^2\mathrm{H}`$, $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$ and $`^9\mathrm{Be}`$ are set to their `…_INI` values (the default `R16_18`: bug 3). `R14_15`, `R16_17`, `XB10_INI` and `XB11_INI` (in `NMLBYPASS_MOD`) are not applied: "AT PRESENT B10,B11,N15,O17 ARE NOT USED AND THUS NOT ALTERED" ([line 446](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L446); unused?), and the documentation calls them placeholders. (The order of `HCOMP`'s 15 species, from the printed labels: X, Y, Z, $`^3\mathrm{He}`$, $`^{12}\mathrm{C}`$, $`^{13}\mathrm{C}`$, $`^{14}\mathrm{N}`$, $`^{15}\mathrm{N}`$, $`^{16}\mathrm{O}`$, $`^{17}\mathrm{O}`$, $`^{18}\mathrm{O}`$, $`^2\mathrm{H}`$, $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$, $`^9\mathrm{Be}`$.)
4. **Extend the core** (`LCORE`, for a model read from file; MHP 9/98, 9/14). If the extended model would exceed `JSON` points, the run stops (exit status 3). `MCORE` points are added inside the innermost shell (the old points are shifted outward, but not their densities: bug 1), spaced by `HPTTOL(2)` in $`\log m`$, with `MCORE = INT(DLOG10(FCORE)/HPTTOL(2))+1`; `FCORE` (a namelist variable) is then overwritten with `MCORE*HPTTOL(2)`, a log offset rather than the factor it was ([bug 6](#b6)). Inward, at constant density $`\rho_c`$ (`HD(1)`), constant energy generation and constant $`\nabla`$:
   
   $$\displaystyle \log r = \tfrac13\left(\log m - \log\tfrac{4\pi}{3} - \log\rho\_c\right),\qquad L = L\_1\\,\frac{m}{m\_1},$$
   
   $$\displaystyle \frac{d\ln P}{d\ln m} = -\frac{G m^2}{4\pi r^4 P},\qquad \Delta\log T = \nabla\\,\Delta\log P,$$
   
   with the pressure step taken at the midpoint (two evaluations), $`\nabla`$ from the first two old points, now shifted outward, and the density from $`\log\rho = \log P - \log T - \mathrm{const}`$ (`FACD`, fixed at the first old point; MHP 4/12 replaced a "broken" EOS call).
5. **Rescale** with `RSCALE` if `IRESCA(NK)` ≠ 1.
6. **Move the envelope's fitting point** (`LSENV0`), to `SENV0`, the log of the fitting point's mass fraction, $`\log_{10}(m_\mathrm{fit}/M_\star)`$ (as `SENV = HS(M) - HSTOT`): a small negative number, at most $`-10^{-12}`$ ("$`\tau = 2/3`$"; a positive value is made negative, [lines 598–602](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L598-L602)), which puts the fitting point a fraction $`\approx 2\times10^{-12}`$ of the mass below the surface. Nothing is done when the current `SENV` matches `SENV0` to within `SENVTOL` $`= 100\,\epsilon\,|\texttt{HSTOT}|`$ (100 units in the last place of `HSTOT`, about $`7\times10^{-13}`$, below the $`10^{-12}`$ minimum), since `SENV`, a difference of two log masses near 33, carries roundoff of order $`10^{-14}`$. For a deeper point, shells beyond it are dropped and the new last shell is interpolated linearly in $`\log m`$; if it lies between a convective and a radiative shell, the physics routines (`EQSTAT`, `GETOPAC`, `TPGRAD`) decide whether it is convective. For a shallower point (bug 2 for the interpolated last shell), an envelope is integrated with `ENVINT` from the surface (at the model's $`L`$ and $`T_\mathrm{eff}`$, or the spotted star's ambient temperature, below), shifted to match the last interior point, and its points down to the new fitting mass become interior shells (constant $`L`$), each with its envelope point's convective flag. With rotation the new shells rotate at the old surface rate, with $`j = \tfrac23\,\Omega r^2`$.

    > **Question** ([lines 598–602](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L598-L602)). **The smallest envelope.** The User Guide says that `SENV0A` values above $`-10^{-11}`$ are set to $`-10^{-11}`$, which puts the fitting point at the atmosphere's boundary, and that the value must be negative; the code clamps at $`-10^{-12}`$ ("DBG 2/92," the comment saying $`10^{-12}`$ corresponds to $`\tau = 2/3`$), and turns a positive value into its negative, which is how the default `SENV0A` = $`1.26\times10^{-4}`$ in `NMLPAR_MOD` works. Which minimum is right, and should the documentation mention the sign change?

7. **Shell masses.** With $`m_i = 10^{\texttt{HS}(i)}`$ (`HS1`), each shell's mass `HS2` is
   
   $$\displaystyle \Delta m\_i = \tfrac12\\,(m\_{i+1} - m\_{i-1}),\quad \Delta m\_1 = \tfrac12\\,(m\_2 + m\_1),\quad \Delta m\_M = M\_\star - \tfrac12\\,(m\_{M-1} + m\_M).$$
8. **Rotation.** `FPFT` and `MOMI` give the distortion and moments of inertia $`I_i`$; then $`J_i = \Omega_i I_i`$, $`j_i = J_i/\Delta m_i`$ (`HJM`), $`K_i = \tfrac12 \Omega_i J_i`$ (`HKEROT`), and the totals `SJTOT`, `SKEROT`, printed beside the previous ones.
9. **Surface composition** (first run only, `NK = 1`): from the relative mass fractions `V` of 12 elements (`VNEW` from the parameters unless the old `LLAOL` opacities are used), with H and He set from $`X`$ and $`Y`$, the number fractions $`f_k = (V_k/A_k)/\sum_l (V_l/A_l)`$ (`FXENV`, atomic weights `ATOMWT`), and $`Z`$ without C, N and O (`ZENVM`). With the mass fractions $`X_k`$ of all 12 elements, H and He included,
   
   $$\displaystyle \texttt{AMUENV} = \sum\_{k=1}^{12} \frac{X\_k}{A\_k},$$
   
   the inverse mean atomic weight per ion (as [CHECKC](checkc.f.md#checkc)'s comment says; STARIN's own comment, [line 931](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L931), calls it the "MEAN ATOMIC WEIGHT OF SURFACE Z," which the code does not compute, [lines 943–948](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L943-L948)). Then the surface opacity tables (`SURFOPAC`) and, with `LSCV`, the SCV equation of state (`SETSCV`).

    > **Question** ([line 915](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L915)). **The surface composition only for the first run.** This step, up to `SURFOPAC`, is skipped when `NK > 1` (`GOTO 630`), so a later run that reads a new model from file (or changes the mixture) keeps the first run's `XENV`, `ZENV`, `FXENV`. Intended?

10. **Save the old model** in `OLDMOD_MOD`/`OLDROT_MOD` (`TEFFLO = TEFFL` and `HLSURO = HL(M)` are set inside the loop over the shells, [lines 967–980](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L967-L980), to the same effect as once before it), then compute the physics of all shells (`PHYSIC`), the convection and overshoot zones (`OVROT`, whose rotation convective flags `LCZ` are kept as `LCZO` for CRRECT, as [HPOINT](hpoint.f.md#hpoint) keeps them after each rezone) and the convective turnover time and photospheric pressure (`GETTAU`), kept as `TAUCZ0`, `PPHOT0`; `FRACSTEP = 0.5`.

**Spots** (G. Somers 10/14). For a spotted star (`SPOTF` the covering fraction, `SPOTX` the spot-to-ambient temperature ratio), the envelope is integrated at the ambient temperature
```math
\log T_\mathrm{amb} = \log T_\mathrm{eff} - \tfrac14 \log_{10}\!\left(f\,x^4 + 1 - f\right).
```

**Design.** Many paths print to the screen (`WRITE(*,…)`) as well as to `ISHORT`. Errors end the run with `STOP 1` (a failed model), `STOP 3` (bad input), or the bare `STOP 9999` or `STOP 9998` (too many points, coincident masses). A large commented-out block (G. Somers 8/17) computed the gradients of every shell; `PHYSIC` does that now. `FCORE` and `MCORE`, which the core extension overwrites, are namelist variables in `NMLPAR_MOD`.

**The starting models** (from YREC's [User Guide](https://yrec.readthedocs.io/en/latest/userguide.html)). The model read from `FFIRST` comes from a library of converged models, since YREC, a relaxation code, cannot start from nothing: `seed` models, the legacy pre-main-sequence models high on the Hayashi track (those ending in `.pms` far above the birthline, good for perturbing to new conditions; those in `.ahbl` at the deuterium-burning birthline, good for rotating models); `start` models, made from the seeds with the GS98 mixture, the OPAL 2006 equation of state, a gray atmosphere and OP with Alexander 2006 (the code's name for the tables of Ferguson et al. [2005](https://ui.adsabs.harvard.edu/abs/2005ApJ...623..585F)) opacities, densely for solar metallicity ($`0.03`$ to $`25\,M_\odot`$) and sparsely for $`Z`$ = 0.001 to 0.06, the place to start for a large change of mass or composition; and `dbl` models, run to the deuterium-burning birthline (central D down by 1%), the recommended start for most work; a few terminal-age main-sequence models serve the test suite. The User Guide notes that the seeds' CNO abundances follow GS98 and must be adjusted by hand for another mixture; step 3 (the mixture controls) is the code's way to do it. With `LSENV0A`, the fitting point is moved to `SENV0A`, $`\log_{10}`$ of the mass fraction below it: $`-10^{-4}`$ is standard, $`-10^{-7}`$ a thin envelope (see the question at step 6).

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html) (Mixtures) explains the composition controls that `STARIN` applies, only to a starting model read from `FFIRST` (`LFIRST`): `ISETMIX` = 0 leaves the CNO mixture alone, 1 uses the preset `AMIX` (`GS98`, `AAG21`, `M22P`, `M22M`; it is recommended to match the mixture of the opacity tables), 2 a custom one from `FRAC_C`, `FRAC_N`, `FRAC_O` (the fractions of the metals by mass in C, N, O; GS98: 0.172148, 0.050426, 0.468195). `ISETISO` does the same for the isotope ratios `R12_13` (C12/C13), `R16_18` (O16/O18) and the initial mass fractions `XH2_INI`, `XHE3_INI`, `XLI6_INI`, `XLI7_INI`, `XBE9_INI` of D, He3, Li6, Li7 and Be9, with `AISO = 'L21'` (Lodders [2021](https://ui.adsabs.harvard.edu/abs/2021SSRv..217...44L), the only preset); `R14_15`, `R16_17`, `XB10_INI`, `XB11_INI` are placeholders (N15, O17, B10, B11 are not followed). [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) adds: `LCORE` moves the central fitting point inward by a Taylor expansion, by the factor `FCORE` in mass; `MCORE` is obsolete as an input (STARIN computes it from `FCORE`); `LWNEW` turns a non-rotating model into one rotating uniformly at `WNEW` ($`\mathrm{rad/s}`$; with disk locking it should equal the disk's rate, `PDISK`).

## Bugs, by priority

1. **(changes results, small)** **The densities are not shifted in the core extension.** ([lines 506–517](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L506-L517), [line 529](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L529)) The loop that shifts the old points outward by `MCORE` moves `HS`, `HR`, `HL`, `HP`, `HT`, `LC`, `HCOMP` and `OMEGA`, but not `HD`. After it, `HD(MP1)`…`HD(M)` hold the densities of the old points of the same index, not of the points now stored there, and `HD(M+1)`…`HD(MN)` are never set. `FACD = HP(MP1)-HD(MP1)-HT(MP1)` then mixes the pressure and temperature of the old first point with the density of old point `MP1`, and every new core density ([line 572](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L572)) inherits the error; `HD(M)`, now unset, is read again when the fitting point is moved ([line 636](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L636), [line 752](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L752), [line 796](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L796)), and `PHYSIC` passes each `HD` on to `EQSTAT` ([physic.f, line 94](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L94)). Taken whenever `LCORE` is true for a model read from file (default false; set in 110 of the repository's namelists, such as `testsuite/Test_solarGS98_base.nml2`).

    **A possible fix:**

    ```diff
    --- a/src/starin.f
    +++ b/src/starin.f
    @@ -503,12 +503,15 @@
               ENDIF
               DS = HPTTOL(2)
     c shift data for remaining points by the required number
    +C 11/09/26 KC via Claude
    +C code changed to shift the densities with the other quantities.
               DO I=M,1, -1
                  HS(I+MCORE) = HS(I)
                  HR(I+MCORE) = HR(I)
                  HL(I+MCORE) = HL(I)
                  HP(I+MCORE) = HP(I)
                  HT(I+MCORE) = HT(I)
    +             HD(I+MCORE) = HD(I)
                  LC(I+MCORE) = LC(I)
                  DO J=1, 15
                     HCOMP(J,I+MCORE) = HCOMP(J,I)
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The core was extended in 12 runs, 10 of YREC's cases (such as `testsuite/Test_solarGS98_SF3` and `examples/run_from_seed_to_start/m10000gs98z001000_prems`) and two made-up variants, by 26 to 101 points on models of 802 to 969 shells; in all 12, `HD(MP1)` differed from the density it should hold, `HD(1)` (the two from −3.191 to −1.566 and −3.190 to −1.565). With `HD` shifted, `testsuite/Test_solarAAG21_dif` and `testsuite/Test_solarGS98_allard` change about as much as with a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$): $`\log L`$ by up to $`8.2\times10^{-5}`$ and $`1.1\times10^{-4}\,\mathrm{dex}`$, against $`7.6\times10^{-5}`$ and $`1.4\times10^{-4}`$; $`\log T_c`$ by up to $`3.5\times10^{-5}`$ and $`4.0\times10^{-5}`$, against $`1.2\times10^{-5}`$ and $`3.7\times10^{-5}`$; central $`X`$ by up to $`8.7\times10^{-5}`$ and $`6.2\times10^{-5}`$, against $`4.0\times10^{-5}`$ and $`9.0\times10^{-5}`$; the same numbers of models and end ages. Within the noise: The converging model does not keep the wrong starting densities in these runs, so what remains is fragile code. No comment explains why `HD` is left out of the shift.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). In `testsuite/Test_solarGS98_difrotmixper18p4d1p0`, the fix changes the first model: As written, that model has $`\log L = 1.58`$ and the next one 1.21; with the fix, the run starts at 1.21 and goes on smoothly. After about 1 Myr the two agree within the noise in $`\log L`$ and $`\log T_\mathrm{eff}`$, but the surface $`^7\mathrm{Li}`$ stays 0.29% lower to the end, against at most 0.04% there in four null changes. `testsuite/Test_solarM22M_difkur` moves by at most 0.15% in the surface $`^2\mathrm{H}`$ and by less in $`^3\mathrm{He}`$ and $`^6\mathrm{Li}`$. The track is identical in 8 of the ten.

2. **(harmless in the runs)** **A reversed sign in the envelope interpolation.** ([lines 801–802](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L801-L802)) When a shallower fitting point falls between the last interior point and the first envelope point (`JM` = 1), the new shell gets `HCOMP(1,J) = HCOMP(1,M)+FX*(HCOMP(1,M)-ENVX(JM))`, and likewise for `HCOMP(3,J)`, while every other quantity on the neighboring lines, and the same interpolation between two envelope points ([lines 824–825](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L824-L825)), uses `(new - old)`. $`X`$ and $`Z`$ of the new shell are then extrapolated away from the envelope's value instead of toward it. The error is zero when the envelope's $`X`$, $`Z`$ equal the last shell's, as they do when the envelope is integrated with the model's surface composition; it is not traced for a model whose last shell differs (after settling, for example). Taken with `LSENV0` and a shallower `SENV0` (default off).

    **A possible fix:**

    ```diff
    --- a/src/starin.f
    +++ b/src/starin.f
    @@ -798,8 +798,11 @@
                          HR(J) = HR(M)+FX*(ENVR(JM)-HR(M))
                          HS(J) = X1
                          HT(J) = HT(M)+FX*(ENVT(JM)-HT(M))
    -                     HCOMP(1,J) = HCOMP(1,M)+FX*(HCOMP(1,M)-ENVX(JM))
    -                     HCOMP(3,J) = HCOMP(3,M)+FX*(HCOMP(3,M)-ENVZ(JM))
    +C 11/09/26 KC via Claude
    +C code changed to interpolate X and Z toward the envelope point, as
    +C the other quantities are.
    +                     HCOMP(1,J) = HCOMP(1,M)+FX*(ENVX(JM)-HCOMP(1,M))
    +                     HCOMP(3,J) = HCOMP(3,M)+FX*(ENVZ(JM)-HCOMP(3,M))
                          DO K = 4,JEND
                             HCOMP(K,J) = HCOMP(K,M)
                          END DO
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached: The runs that ask for a small envelope mass, such as `examples/run_from_dbl_to_zams/Test_m0040_feh0_noGS_ZAMS` (`SENV0A` = −1.0D-7) and `Test_m0300_feh0_noGS_ZAMS` (−1.0D-5), never placed the new point between the last interior point and the first envelope point, so the fix was not run. What would reach it: a shallower fitting point that falls in that first interval (`JM` = 1), with a last shell whose $`X`$ or $`Z`$ differs from the envelope's. No comment explains the sign; the interpolation between envelope points ([lines 824–825](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L824-L825)) has the other one.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `SENV0A(1)` = $`-2.0615\times10^{-7}`$ in `testsuite/Test_m1p0feh+0p0GS98_base_TAMS` (made-up case [`starin-2`](https://kailicao.github.io/pyrec-map/bugs/namelists/starin-2.html); the starting model's fitting point is at $`-2.062\times10^{-7}`$), the interpolation is reached, with `HCOMP(1,M)` and `ENVX(JM)` equal, and with the fix the `.track`, `.store`, and `.last` files are identical. The same holds at three neighboring values.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

3. **(changes results, small)** **The defaults of `R16_18` and `R16_17` look swapped.** ([lines 455–456](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L455-L456); [nmlpar_mod.f, line 232](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L232), [nmlbypass_mod.f, line 105](https://github.com/yreclab/yrec/blob/9568e13/src/nmlbypass_mod.f#L105)) STARIN splits oxygen with `R16_18` as $`^{16}\mathrm{O}`$/$`^{18}\mathrm{O}`$. Its default is 2693.0, close to the solar $`^{16}\mathrm{O}`$/$`^{17}\mathrm{O}`$ ratio (the documentation, `namelist_control.md` lines 201–202, gives 2644 for Lodders [2025](https://ui.adsabs.harvard.edu/abs/2025SSRv..221...23L)), while `R16_17`, which nothing reads, defaults to 471.4, close to $`^{16}\mathrm{O}`$/$`^{18}\mathrm{O}`$ (the documentation: 468.2). With `ISETISO` = 1 and the preset `AISO = 'L21'` (the default, [parmin.f, line 509](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L509)), which applies the defaults, the starting model gets about 5.7 times too little $`^{18}\mathrm{O}`$ (`SUM_O`/2694 instead of `SUM_O`/472.4). Off by default (`ISETISO` = 0), but taken by the 95 namelists in the repository that set `ISETISO = 1` (none sets `R16_18`), such as `testsuite/Test_solarAAG21_dif.nml1`.

    **A possible fix,** if the defaults are meant as Lodders (2021)'s values:

    ```diff
    --- a/src/nmlpar_mod.f
    +++ b/src/nmlpar_mod.f
    @@ -229,7 +229,9 @@
           REAL*8    :: FRAC_N = 0.050426D0
           REAL*8    :: FRAC_O = 0.468195D0
           REAL*8    :: R12_13 = 88.27D0
    -      REAL*8    :: R16_18 = 2693.0D0
    +C 11/09/26 KC via Claude
    +C code changed to give R16_18 the O16/O18 default (it held O16/O17's).
    +      REAL*8    :: R16_18 = 471.4D0
           REAL*8    :: XH2_INI = 2.781D-5
           REAL*8    :: XHE3_INI = 3.461D-5
           REAL*8    :: XLI6_INI = 7.187D-10
    --- a/src/nmlbypass_mod.f
    +++ b/src/nmlbypass_mod.f
    @@ -102,7 +102,7 @@
           INTEGER*4 :: ISETMIX = 0
           INTEGER*4 :: ISETISO = 0
           REAL*8    :: R14_15 = 411.9D0
    -      REAL*8    :: R16_17 = 471.4D0
    +      REAL*8    :: R16_17 = 2693.0D0
           REAL*8    :: ZXMIX = 0.02292D0
           REAL*8    :: XB10_INI = 1.002D-9
           REAL*8    :: XB11_INI = 4.405D-9
    ```

    in `NMLPAR_MOD`, and `R16_17 = 2693.0D0` in `NMLBYPASS_MOD`.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The split ran in `testsuite/Test_solarAAG21_dif` and `testsuite/Test_solarM22M_difkur`, both with `R16_18` = 2693 (the default) and `SUM_O` = 0.0088, so both start with the too-small $`^{18}\mathrm{O}`$ above. With 471.4 in its place (measurement only: a local copy in STARIN, not the module defaults the fix changes), both tracks change no more than with a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$): $`\log L`$ by up to $`2.2\times10^{-5}`$ and $`1.1\times10^{-5}\,\mathrm{dex}`$, against $`7.6\times10^{-5}`$ and $`1.7\times10^{-4}`$; central $`X`$ by up to $`9.1\times10^{-6}`$ and $`1.8\times10^{-5}`$, against $`4.0\times10^{-5}`$ and $`8.7\times10^{-6}`$. Within the noise. These figures leave out $`^{18}\mathrm{O}`$, so the harm the item names, the starting $`^{18}\mathrm{O}`$ itself, is not measured here. Intent: `namelist_control.md` (lines 201–202) gives 468.2 for $`^{16}\mathrm{O}`$/$`^{18}\mathrm{O}`$, which agrees with a swap.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). In `testsuite/Test_solarM22M_difkur`, which splits its mixture by isotopes (`ISETISO`), the $`^{18}\mathrm{O}`$ the run writes, at the center and the surface, is 5.7 times larger with the fix, from the first model to the last, and $`^{16}\mathrm{O}`$ 0.17% smaller; every other column is unchanged beyond the noise. The track is identical in 9 of the ten.

6. **(stops the run)** **`FCORE` is overwritten, so each new start from the file extends the core differently.** ([lines 487–488](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L487-L488)) `FCORE` is the factor by which the innermost mass is reduced. `STARIN` turns it into a number of shells, `MCORE`, and then stores `MCORE*HPTTOL(2)`, the logarithm, in `FCORE` itself, which is the namelist's variable. The next run of the job that reads the starting model takes the logarithm for the factor: With `FCORE` = 10 and `HPTTOL(2)` = 0.02, `MCORE` is 51, then `INT(log10(1.02)/0.02)+1` = 1, then `INT(log10(0.02)/0.02)+1` = −83, and a negative `MCORE` cuts the model's shells instead of adding any. Both calibrations read the starting model again for each correction, so with `LCORE` on a calibration that needs a second correction stops.

    **A possible fix:** leave `FCORE` as it was read; nothing else uses it.

    ```diff
    --- a/src/starin.f
    +++ b/src/starin.f
    @@ -485,7 +485,10 @@
     C     MCORE is number of shells to extrapolate to new core.
     C     FCORE is factor to reduce inner mass shell.
               MCORE = INT(DLOG10(FCORE)/HPTTOL(2))+1
    -          FCORE = DBLE(MCORE)*HPTTOL(2)
    +C 12/22/26 KC via Claude
    +C code changed to leave FCORE as it was read: a later run of the job that
    +C starts from the file took its logarithm for the factor.
    +C          FCORE = DBLE(MCORE)*HPTTOL(2)
               MN = M + MCORE
               IF(MN .GT. JSON) THEN
                  WRITE(ISHORT,476)"STARIN: Unable to extend core inward ",
    ```

    **How the code itself shows it.** The comment above calls it a factor ("`FCORE is factor to reduce inner mass shell.`," [line 486](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L486)), and another says that the extension belongs to any run that reads the starting model, for the sake of "`AUTO-CALIBRATED SOLAR MODELS`" ([lines 478–480](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L478-L480)).

    **Checked by running YREC** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster): YREC's one calibration has `LCORE` off. In a made-up case ([`starin-6`](https://kailicao.github.io/pyrec-map/bugs/namelists/starin-6.html)), that calibration, `examples/run_standard_solar_model/Test_solarcal_noGS_norot`, with `LCORE` on, `MCORE` is 51, 1, and −83, and the job stops at the third start with a temperature outside the opacity tables ("LOG T OF 8.812836OUT OF OPAL 95 TABLE RANGE"). With the fix it is 51 each time, and the calibration ends after its third start, with $`\log L`$ = 0.00000 at 4.568 Gyr. The calibration to a star's $`L`$ and $`T_\mathrm{eff}`$ ([`chkscal.f` bug 1](chkscal.f.md#b1)'s case, that bug fixed) stopped the same way (26, 1, −33), and now finishes too.

7. **(changes results, large)** **With `LEXCOM` off, deuterium burns forever.** ([lines 457–460](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L457-L460); [engeb.f, lines 956–957](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L956-L957); [mix.f, line 482](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L482)) The comment on `LEXCOM` in YREC's namelists says of D, Li6, Li7, and Be9: "Always set T. If F these are set to zero." Nothing sets them to zero: The starting model's values, or those that `ISETISO` asks for, stay in `HCOMP`. `ENGEB` burns whatever deuterium it finds, but only `MIX` uses it up, and only with `LEXCOM` on. So a star that starts with deuterium keeps burning it at constant abundance and never contracts to the main sequence. `LEXCOM` is off by default ([nmlpar_mod.f, line 73](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L73)), and the User Guide recommends the `dbl` starting models, at the beginning of deuterium burning. With `LDIFLI` on as well, the light elements settle but are not mixed, and their surface abundances turn negative.

    **A possible fix:** do what the comment says, for a model just read and for one kept in memory alike.

    ```diff
    --- a/src/starin.f
    +++ b/src/starin.f
    @@ -467,6 +467,17 @@
           ENDIF
      602  CONTINUE
      3000 CONTINUE
    +C 12/22/26 KC via Claude
    +C code changed to set D, Li6, Li7, and Be9 to zero when LEXCOM is off,
    +C as the namelists' comment says: ENGEB burned the starting model's
    +C deuterium, and nothing used it up.
    +      IF(.NOT.LEXCOM) THEN
    +         DO J = 1,M
    +            DO I = 12,15
    +               HCOMP(I,J) = 0.0D0
    +            END DO
    +         END DO
    +      ENDIF

     C     The following code enables us to extend the model from the current
     C     inner most shell to a point ncloser to center, if flag LCORE is set.
    ```

    **Checked by running YREC** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster): All of YREC's cases set `LEXCOM`. In a made-up case ([`starin-7`](https://kailicao.github.io/pyrec-map/bugs/namelists/starin-7.html)), `testsuite/Test_solarAAG21_dif` with `LEXCOM` off, the star stays at $`\log L`$ = 1.1095 from 0.2 Myr on, and is still there at 4.568 Gyr after 6,760 models; with the fix it reaches $`\log L`$ = 0.00002 at that age (with `LEXCOM` on, 0.00001). With the fix, the null change moves it by $`10^{-5}`$. `testsuite/Test_solarGS98_dif` does the same: 1.1164 at 1.96 Gyr when its 3,000 models are used up, and −0.00001 at 4.568 Gyr with the fix. In a run that starts from an evolved solar model without deuterium, with `LDIFLI` on, the star is the same with `LEXCOM` on and off, but the surface's Li7 in the track, $`1.6\times10^{-9}`$ with it on, falls to as low as $`-7\times10^{-11}`$ with it off.

### STARIN

Reads or keeps the starting model and prepares it: mixture changes, core extension, rescaling, a new envelope fitting point, shell masses, rotation, surface composition, and the first convection-zone quantities (steps above).
