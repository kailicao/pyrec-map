## Explanation

**Purpose.** `GRSETT` computes the gravitational settling of helium (and, with `LDIFZ`, of the metals) over one time step, "using the formalism of Bahcall and Loeb [1989](https://ui.adsabs.harvard.edu/abs/1990ApJ...360..267B)" (its comment). The code solves for the divergence of a flux, in mass (as [`LAX_WENDROF1`](lax_wendrof1.f.md#lax_wendrof1) differences it),
```math
\frac{\partial X}{\partial t} = 4\pi\,\frac{\partial}{\partial m}\Bigl[D_1 + D_2\,\frac{\partial X}{\partial r}\Bigr],\qquad D_1 = f\,\frac{r^2T^{5/2}}{\ln\Lambda}\,X\,(A_P + A_T\nabla)\,\frac{d\ln P}{dr},\qquad D_2 = f\,\frac{r^2T^{5/2}}{\ln\Lambda}\,A_C,
```
where $`r`$ is in $`R_\odot`$ and $`T`$ in $`10^7\,\mathrm{K}`$ (Bahcall and Loeb's units), $`A_P`$, $`A_T`$, $`A_C`$ are the coefficients of the pressure, temperature and concentration gradients (`AP`, `AT`/$`\nabla`$, `AC`, from Thoul et al. with `LTHOUL`; without it, Bahcall and Loeb's fits in $`X`$), $`f`$ the user's factor (below), and $`D_1`$, $`D_2`$ are `COD1`, `COD2` from `SETUP_GRSETT`. The first term is advective (settling at a velocity proportional to $`d\ln P/dr`$), the second diffusive; the code's comment, a first term "that depends on DLNP/DR*DX/DR" and a second "on D^2X/DR^2," describes them only loosely. The factor $`f`$ is `FGRY` in hydrogen's equation, on both of its coefficients (helium follows as $`1 - X - Z`$), and `FGRZ` for the metals (namelist settings, default 1), and with `LTHOUL` also `CSTMIXING` (and `CSTDIFFMIX` on the metals' settling term), factors added in 10/09 to "mimic mixing to reduce settling" (their $`X`$-derivatives are not scaled: [setup_grsett.f, suspected bug 1](setup_grsett.f.md#b1)). `GRSETT` treats the first term explicitly with a two-step Lax–Wendroff scheme and the second implicitly, iterating on the coefficients.

**How it fits.**
- **Who calls it:** [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251), the mixing drivers of the evolution step.
- **Inputs:** `DT0` (time step, s), `HCOMP` (mass fractions; `HCOMP(1)` = $`X`$, `HCOMP(2)` = $`Y`$, `HCOMP(3)` = $`Z`$), `HQPR0` = $`d\ln P/dr`$, `HR` = $`\log r`$, `HD` = $`\log\rho`$ (passed on to `SETUP_GRSETT`, which needs it for the Coulomb logarithm), `HS10` = $`m`$ (g, not logged), `HT` = $`\log T`$, `LC` (convective or not), `M`, `STOT0`. `GRSETT` copies `DT0`, `STOT0`, `HS10` and `HQPR0` into its own `DT`, `STOT`, `HS1`, and `HQPR`, which `SETUP_GRSETT` converts to Bahcall and Loeb's units in place and `EQUAL_TO_MODEL` converts back, so the caller's values are not changed.
- **Output:** the new `HCOMP(1)` and `HCOMP(2)`, and with `LDIFZ` `HCOMP(3)` ($`Z`$, the CNO rows scaled with it) (via [`EQUAL_TO_MODEL`](equal_to_model.f.md#equal_to_model), which uses $`X+Y+Z=1`$).
- **Calls, in order:** [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) (the coefficients `COD1`, `COD2` and their $`X`$-derivatives, the convection-zone edges, and whether the model is fully convective), [`MODEL_TO_EQUAL`](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L3-L275) (to an equally spaced grid in radius), [`LAX_WENDROF1`](lax_wendrof1.f.md#lax_wendrof1) and [`LAX_WENDROF2`](lax_wendrof2.f.md#lax_wendrof2), then in each iteration [`GET_IMP_DIFFCO`](get_imp_diffco.f.md#get_imp_diffco) and [`TRIDIAG_GS`](tridiag_gs.f.md#tridiag_gs), and at the end `EQUAL_TO_MODEL`.
- **Modules:** `NMLPAR_MOD` for the settings `GRTOL`, `NITER_GS` (formerly `/GRAVST/`, set by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)) and `LDIFZ` (formerly `/GRAVS3/`); `GRAVEZ_MOD` (the metals on the equal grid, with the Lax–Wendroff pair and the regridding routines); `CONSTANTS_MOD`; `IOUNITS_MOD` (the output units). The metals' coefficients `COD1Z`, `COD2Z`, `QCOD1Z`, `QCOD2Z` (formerly `/GRAVSZ/`) are now `GRSETT`'s own arrays, filled by `SETUP_GRSETT` and passed to `MODEL_TO_EQUAL`.

**The method.**
1. Set up the coefficients; return at once for a fully convective model. Settling is computed only between the edge of a convective core (or the centre, or the first shell with $`X \gt{}`$ `XMIN`) and the base of the surface convection zone (or, if helium is too scarce there, the first shell below it with $`Y \gt{}`$ `YMIN`): `IBEGIN` and `IEND`. What lies beyond them is not on the grid; each side acts as one reservoir at the grid's end (the boundary cells of `LAX_WENDROF1` hold all the mass beyond the grid), and every shell below `IBEGIN` (a convective core, or a hydrogen-exhausted region, which may be radiative) and above `IEND` gets the change found at the grid's end point (step 5); for a convective zone this keeps it homogeneous.
2. Move to $`N`$ (`NPT`) equally spaced radii $`r_i`$ (step $`\Delta r`$), with values at the points (`E…`) and at the midpoints (`E…_H`). Keep the starting $`X_i^0`$ (`EX_ORIG`).
3. **Explicit term.** `LAX_WENDROF1` gives the half-step changes $`\Delta X_{i+1/2}`$; the midpoint coefficients are linearized in them,
   
   $$\displaystyle F\_{i+1/2} \leftarrow F\_{i+1/2} + \Delta X\_{i+1/2}\\,\frac{\partial F}{\partial X}\Big\|\_{i+1/2},$$
   
   and `LAX_WENDROF2` applies the full step, giving $`X'_i`$ (`EX_PRIME`).
4. **Implicit term.** With $`\alpha_i = 4\pi\Delta t/(\Delta r\,\Delta m_i)`$ (`ALPHA`; $`\Delta m_i`$ the mass between midpoints, $`m_{1/2}`$ at the centre and $`M - m_{N-1/2}`$ at the surface), iterate up to `NITER_GS` times: take the change at the midpoints $`\tfrac12(X_i + X_{i-1} - X^p_i - X^p_{i-1})`$ since the previous iterate $`X^p`$; let `GET_IMP_DIFFCO` build the tridiagonal coefficients $`a_i, b_i, c_i`$ from `ECOD2_H` corrected by that change; solve
   
   $$\displaystyle a\_i X\_{i-1} + b\_i X\_i + c\_i X\_{i+1} = X'\_i$$
   
   with `TRIDIAG_GS`. With $`D_{i+1/2}`$ = `ECOD2_H(I)` (the coefficient between points $`i`$ and $`i+1`$), the rows are those of an implicit (backward Euler) step:
   
   $$\displaystyle \bigl(1+\alpha\_i(D\_{i-1/2}+D\_{i+1/2})\bigr)X\_i - \alpha\_i D\_{i-1/2}X\_{i-1} - \alpha\_i D\_{i+1/2}X\_{i+1} = X'\_i,$$
   
   with $`D_{1/2} = D_{N+1/2} = 0`$ (no flux through the centre or the surface). Stop when $`\max_i (X_i - X^p_i) \lt{}`$ `GRTOL`, the largest signed change ([suspected bug 2](#b2)); print each iteration's largest change. The change at the midpoints is stored one index off from the coefficients it corrects ([suspected bug 1](#b1)).

    > **Question** ([lines 247–253](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L247-L253)). **Failure is only reported.** When the iteration does not converge in `NITER_GS` steps, `GRSETT` writes a message and carries on with the last iterate. Should it stop the run, or shorten the settling step and retry? How often the message appears in the `.short` files of settling runs would show whether it matters.
5. Return the change $`X_i - X_i^0`$ (and $`Z_i - Z_i^0`$), which `EQUAL_TO_MODEL` interpolates back to the model's points (the change rather than the abundance, "to minimize errors from the interpolation"). `ZZ1` and `ZZ2`, the metals' changes at the two ends ([lines 260–261](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L260-L261)), are computed and never read (unused?).

**Design.** Each iteration writes a line to the short output (`ISHORT`). The metals get the explicit term only; the implicit iteration is for $`X`$ alone.

> **Question** ([lines 80–82](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L80-L82); [lines 178–185](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L178-L185); [model_to_equal.f, lines 180–181](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L180-L181)). **The metals' diffusion term.** The header still says "settling of metals will be added later," though metal settling came in 3/94 (`LDIFZ`), for the explicit term only: `SETUP_GRSETT` computes the metals' $`D_2`$ (`COD2Z`) and `MODEL_TO_EQUAL` interpolates it to the midpoints (`ECOD2Z_H`), but nothing reads it. Should the metals also get the implicit term? Comparing the surface $`Z`$ of a solar model with and without it would show whether it matters.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html): `GRTOL` (default 1.0D-8) is the numerical tolerance on the abundance changes from diffusion, and `NITER_GS` (10) the largest number of iterations of the solver.

## Bugs, by priority

1. **(harmless in the runs)** **The coefficient correction is one midpoint off.** ([lines 213–215](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L213-L215); [get_imp_diffco.f, lines 19–21](https://github.com/yreclab/yrec/blob/9568e13/src/get_imp_diffco.f#L19-L21)) In the iteration, loop 30 sets `EX_H(I)`, for `I` = 2..`NPT`, to the change at the midpoint between points `I-1` and `I`; but [`GET_IMP_DIFFCO`](get_imp_diffco.f.md#get_imp_diffco) adds `EQCOD2X_H(I)*EX_H(I)` to `ECOD2_H(I)`, the coefficient between points `I` and `I+1` (its matrix uses `ECOD2_H(I-1)` on the left of point `I` and `ECOD2_H(I)` on the right, and `MODEL_TO_EQUAL` puts `ECOD2_H(1)` at `ER(1)` + $`\Delta r/2`$: [model_to_equal.f, line 76](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L76)). `ECOD2_H(1)` also gets `EX_H(1)`, which loop 30 never sets: it keeps the half-step change from `LAX_WENDROF1` ([lax_wendrof1.f, lines 45–47](https://github.com/yreclab/yrec/blob/9568e13/src/lax_wendrof1.f#L45-L47)), and is added again at every iteration. What follows: Each diffusion coefficient is corrected with its neighbour's change in $`X`$, and the first one drifts by the same amount per iteration; the size of the effect was not estimated. Only with `LDIFY` (off by default; set by `LDIFZ` and `LDIFLI`) and `LNEWDIF` false (the default, but `LDIFLI` sets it true).

    **A possible fix:**

    ```diff
    --- a/src/grsett.f
    +++ b/src/grsett.f
    @@ -210,8 +210,12 @@
           DO 100 ITER=1,NITER_GS
     C  FIND CHANGE IN X AT THE ZONE MIDPOINTS, GIVEN CHANGE IN X AT
     C  THE ZONE CENTERS.
    +C 11/09/26 KC via Claude
    +C code changed to store the change at the midpoint between points I-1
    +C and I in EX_H(I-1), the index of that midpoint's coefficient
    +C ECOD2_H(I-1) in GET_IMP_DIFFCO.
              DO 30 I = 2,NPT
    -            EX_H(I) = 0.5D0*(EX(I)+EX(I-1)-EX_P(I)-EX_P(I-1))
    +            EX_H(I-1) = 0.5D0*(EX(I)+EX(I-1)-EX_P(I)-EX_P(I-1))
      30      CONTINUE
     C  STORE CURRENT RUN OF HYDROGEN ABUNDANCES IN VECTOR EX_P. THE ITERATION
     C  LOOP IS COMPLETED ONCE EX - EX_P IS EVERYWHERE LESS THAN THE TOLERANCE
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs (26 of YREC's cases, from 0.04 to 9 $`M_\odot`$, with rotation, settling, and helium burning, and 8 made-up ones). These lines belong to the old settling routines (`LNEWDIF` false), which no case uses: Every case with settling sets `LNEWDIF` and `LDIFLI`, and the documentation lists `LNEWDIF` among the legacy options (`docs/source/namelist_physics.md`, line 285). Reaching them takes `LDIFY` or `LDIFZ` with `LNEWDIF` false and `LDIFLI` off, since `LDIFLI` forces `LNEWDIF` on ([parmin.f, lines 1246–1258](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L1246-L1258)); the size of the effect is still to be measured in such a run. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LNEWDIF` and `LDIFLI` off in `testsuite/Test_solarGS98_dif`, helium settling alone (made-up case [`grsett-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/grsett-1.html)), run to $`4.568\,\mathrm{Gyr}`$, the fix moves $`\log L`$ by up to $`6\times10^{-5}\,\mathrm{dex}`$ and the central $`X`$ by up to $`7\times10^{-5}`$, within the $`1.7\times10^{-4}`$ and $`9\times10^{-5}`$ of five null changes (every opacity times 1 plus or minus $`10^{-11}`$ to $`2\times10^{-10}`$). In a $`1.4\,M_\odot`$ star with helium and metals settling (`testsuite/Test_m1p4feh+0p0GS98_dif_TAMS`) its effect is also within theirs.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

2. **(harmless in the runs)** **The convergence test ignores negative changes.** ([lines 233–246](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L233-L246)) `DXMAX` is the largest signed change $`X_i - X^p_i`$, starting from 0, not the largest $`|X_i - X^p_i|`$; so an iteration whose changes are all negative, or whose positive changes are below `GRTOL`, is taken as converged however large its negative changes are, and the message prints the largest positive change. What follows: The iteration can stop before it has converged. Same path as [suspected bug 1](#b1): the old settling routines, with `LDIFY` (set by `LDIFZ` and `LDIFLI`) and `LNEWDIF` false.

    **A possible fix:**

    ```diff
    --- a/src/grsett.f
    +++ b/src/grsett.f
    @@ -232,8 +232,10 @@
     C  ENOUGH TO EXIT.
              DXMAX = 0.0D0
              IMAX = 0
    +C 11/09/26 KC via Claude
    +C code changed to test the size of the change, not its sign.
              DO 50 I = 1,NPT
    -            DX = EX(I)-EX_P(I)
    +            DX = ABS(EX(I)-EX_P(I))
                 IF(DX.GT.DXMAX)THEN
                    DXMAX = DX
                    IMAX = I
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of the 34 runs, for the reason given in [suspected bug 1](#b1): No case uses the old settling routines (`LNEWDIF` false), and `LDIFY` or `LDIFZ` with `LNEWDIF` false and `LDIFLI` off would reach it. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LNEWDIF` and `LDIFLI` off in `testsuite/Test_m1p4feh+0p0GS98_dif_TAMS`, an iteration was accepted with a negative change larger than `GRTOL` ($`-2\times10^{-7}`$), and the fix's effect on the track stays within that of five null changes (every opacity times 1 plus or minus $`10^{-11}`$ to $`2\times10^{-10}`$): This star's end on the main sequence moves between 2.27 and $`2.38\,\mathrm{Gyr}`$ under any small change. In the made-up case [`grsett-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/grsett-1.html), $`1\,M_\odot`$ to $`4.568\,\mathrm{Gyr}`$, it never occurred, and the fix changes nothing.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

### GRSETT

Settling of He (and metals) in one step: regrid to equal radii, explicit Lax–Wendroff for the settling term, implicit iterated tridiagonal solve for the diffusion term, regrid the change back (above).
