## Explanation

**Purpose.** `STITCH` writes one model's full profile to the `.store` file, in an alternative format (JvS 08/25): the interior shells, then, if asked, the envelope and atmosphere "stitched" onto them, one line per point with 61 columns. Its comment lists the columns: model, shell, $`\log m`$ [$`\mathrm{g}`$], $`\log r`$ [$`\mathrm{cm}`$], $`L/L_\odot`$, $`\log P`$, $`\log T`$, $`\log\rho`$, $`\Omega`$ [$`\mathrm{rad/s}`$], three flags for the point's kind, the 15 mass fractions, the opacity, gravity, the three temperature gradients, the convective velocity, $`\Gamma_1`$, ionisation fractions, $`\beta`$, $`\eta`$, the energy rates of each burning chain, neutrino and gravitational energy, $`c_P`$, $`d\ln\rho/d\ln T`$, and the rotation columns (51–61).

**How it fits.**
- **Inputs:** the model through the arguments (and the mixing length `CMIXL`, passed on to `ENVINT`), and the per-shell physics left in modules by earlier routines: [`SCRTCH_MOD`](scrtch_mod.f.md) (opacity `SO`, gradients `SDEL`, `SVEL`, ionisation `SFXION`, $`\eta`$ `SETA`, energy rates `SEG` and `SESUM`, `SCP`; filled by the physics routines such as [PHYSIC](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191)), [`SOUND_MOD`](sound_mod.f.md) (`GAM1`), [`PULSE1_MOD`](pulse1_mod.f.md) (`PQDT`), [`ROTEN_MOD`](roten_mod.f.md) (`DEROT`) and [`TEMP2_MOD`](temp2_mod.f.md) (the circulation velocities `VES`, `VGSF`, `VSS`, written by [VCIRC](vcirc.f.md#vcirc) among others).
- **Who calls it:** [PUTSTORE](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), when `LSTCH` is set; PUTSTORE is called by [WRTOUT](wrtout.f.md#wrtout) every `NPRTMOD` models and by the main program.
- **What it calls:** [ENVINT](envint.f.md#envint), to integrate the envelope (and atmosphere) again for output.
- **Output:** lines on the unit `ISTOR` ([`IOUNITS_MOD`](iounits_mod.f.md)).
- **Modules:** besides those above, [`ENVSTRUCT_MOD`](envstruct_mod.f.md) and [`ATMSTRUCT_MOD`](atmstruct_mod.f.md) (the envelope's and atmosphere's points, filled by `ENVINT`), [`NMLPAR_MOD`](nmlpar_mod.f.md) (the output steps `ATMSTP`, `ENVSTP`, the integration steps `ATMBEG` … `ENVMAX`, the switches `LSTENV`, `LSTATM`, the spot parameters and `LROT`), [`CONSTANTS_MOD`](constants_mod.f.md), `JSON` from [`DIMENSIONS_MOD`](dimensions_mod.f.md).

**The method.**
1. **Interior** (shells 1 to $`M`$): the gravity $`g = G m / r^2`$, and, with rotation, the shape quantities
   
   $$\displaystyle A = \frac{\Omega^2 r\_0^3}{3\\,G m}\\,\frac{5}{2 + \eta\_2},\qquad \frac{R\_p}{R\_e} = \frac{1 - A}{1 + A/2},$$
   
   with $`r_0`$ (`R0`) and $`\eta_2`$ (`ETA2`) from the rotation routines, and the total circulation velocity `VTOT = VES + VGSF + VSS`. Without rotation the 11 rotation columns are zeros. Column 39 is $`\beta`$.
2. **Envelope** (`LSTENV`): the integration steps are set to the fixed output steps `ATMSTP`, `ENVSTP` ("dropping a sinkline"), and restored afterward, and `ENVINT` integrates from the surface, at $`\log R = \tfrac12(\log L + \log L_\odot - 4\log T_\mathrm{eff} - \log 4\pi - \log\sigma)`$ and $`\log g = \log G + \log M - 2\log R`$, down to the pressure of the last interior shell; for a spotted star at the ambient temperature (the formula in [starin.f](starin.f.md)). The envelope points get shell numbers $`M+1, \dots`$; $`\Omega`$ and the composition are those of the last interior shell; the burning and rotation columns are zero. `LPULPT`, passed to `ENVINT`, is never set (bug 5).

    The spotted-star branch tests `LC(M)` (the last shell convective), as the surface boundary condition does; [STARIN](starin.f.md#starin), `CALCAD`, and `WRTMOD` test `JENV.EQ.M`, the opposite case ([suspected bug 6](#b6)).

3. **Atmosphere** (`LSTATM`): the atmosphere's points, outermost last, with $`r = R_\mathrm{env} +`$ `ATMOR`, the total mass and the surface luminosity; $`R_\mathrm{env}`$ is the envelope's last point, `ENVR(NUMENV)`, or the outer shell's `HR(M)` when no envelope point is stored (`NUMENV` = 0, as for the starting model). The gravity is each point's own; the luminosity column is not computed for these points ([bug 4](#b4)).

    > **Question** ([line 195](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L195), [line 231](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L231)). **Two points with one number.** The envelope's points are numbered `M+1` to `M+NUMENV`, outermost last, and the atmosphere's from `NUMATM-I+M+NUMENV` with `I = NUMATM` first, that is `M+NUMENV` again. If the atmosphere's first point is the envelope's last (both at the base of the atmosphere, `RBASE = ENVR(NUMENV)`), the shared number is right and the point is written twice; if not, should the atmosphere start at `M+NUMENV+1`? Comparing $`P`$ and $`T`$ of the two rows with the shared number in a stitched `.store` file (`LSTCH`, `LSTENV`, and `LSTATM`) would settle it.

    > **Question** ([lines 202–217](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L202-L217)). **Atmosphere without envelope.** With `LSTATM` but not `LSTENV`, `ENVINT` is not called here, so the atmosphere's points, their numbering, and their base radius come from whatever envelope integration ran last (`NUMENV`, `ENVR(NUMENV)`; `HR(M)` only when `NUMENV` is 0). Should the atmosphere require the envelope?

    > **Question** ([line 227](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L227); [envint.f, line 448](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L448), [line 473](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L473)). **Each atmosphere point at the base plus one step.** `ATMOR` is filled only by `ENVINT`, with `ATMOR(NSTEP) = DELTR`, where `DELTR` = (`TAUN` − `TAUP`)/⟨$`\rho\kappa`$⟩ is the thickness of that one step in $`\tau`$ (the integration runs from the starting $`\tau`$ inward to $`\tau = 2/3`$, or 0.312 for `KTTAU` = 1; [envint.f, lines 361–372](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L361-L372)). `STITCH` writes each point at `RAD = DLOG10(DEXP(CLN*RBASE) + ATMOR(I))`, so a point's height above the base is its own step, not the sum of the steps between it and the base: The heights do not grow outward with the points, and the base point itself is placed one step above `RBASE`. Was a running sum of `ATMOR` from the base outward intended? `ATMOR` and `RAD` are read nowhere else, so this touches only the atmosphere's radii in the stitched `.store` file, not the model. Comparing the radius column with the depths summed from `ATMOR` in a stitched `.store` file (`LSTCH` and `LSTATM`), from a run of YREC, would show how large the difference is.


## Bugs, by priority

4. **(never occurred)** **The atmosphere's luminosity is set only in the envelope branch.** ([line 157](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L157); [line 231](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L231)) The atmosphere's luminosity column writes `B`, which is set (`B = DEXP(CLN*BL)`) only when `LSTENV` is on; with `LSTATM` alone it holds the value of an earlier call (it is `SAVE`d) or, at the first call, is undefined. Only with `LSTCH` and `LSTATM`, and `LSTENV` off.

    **A possible fix:** move `B = DEXP(CLN*BL)` before `IF(LSTENV)THEN` ([line 142](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L142)).

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached. The atmosphere's lines were written in 13 runs ($`\log L`$ = −2.96 to 2.67), all with `LSTENV` on, so `B` was always set: Every one of YREC's cases that sets `LSTCH` sets `LSTENV` too, and a made-up run with `LSTCH` off (YREC's `testsuite/Test_m1p0feh+0p0GS98_base_TAMS`, with the default) does not call STITCH. Not run: `LSTCH` and `LSTATM` on with `LSTENV` off, which the documentation offers as separate switches (`docs/source/namelist_control.md`, lines 129–130). Intent: none found.

5. **(never occurred)** **`LPULPT` is never set.** ([lines 178–180](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L178-L180)) `LPULPT` is passed to `ENVINT` but never set in `STITCH` (`CALCAD` sets its own to true). With `LPRT` true here, `ENVINT` turns on its pulsation-output path when `LPULPT` is true ([envint.f, lines 206–209](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L206-L209)). It is correct today only if the compiler zero-initializes the `SAVE`d local to `.FALSE.`. Only with `LSTCH` and `LSTENV`.

    **A possible fix:**

    ```diff
    --- a/src/stitch.f
    +++ b/src/stitch.f
    @@ -162,6 +162,9 @@
           KSAHA = 0
           IXX=0
           LPRT=.TRUE.
    +C 11/09/26 KC via Claude
    +C code changed to set LPULPT, which was passed to ENVINT unset.
    +      LPULPT=.FALSE.
           LSBC0 = .FALSE.
           X = HCOMP(1,M)
           Z = HCOMP(3,M)
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): `ENVINT` was called from here in 17 runs, one to nine times each, and `LPULPT` was false every time, as gfortran's zero-filled storage gives, so the results are right today. Intent: none found.

6. **(harmless in the runs)** **Three routines apply the spots only without a surface convection zone.** ([lines 171–177](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L171-L177); [starin.f, line 734](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L734); [calcad.f, line 228](https://github.com/yreclab/yrec/blob/9568e13/src/calcad.f#L228); [wrtmod.f, line 234](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L234)) For a spotted star the envelope is integrated from the ambient temperature of the unspotted surface. STITCH ([line 173](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L173)), [SURFBC](surfbc.f.md#surfbc) ([surfbc.f, line 218](https://github.com/yreclab/yrec/blob/9568e13/src/surfbc.f#L218)), [GETTAU](gettau.f.md#gettau) ([gettau.f, line 125](https://github.com/yreclab/yrec/blob/9568e13/src/gettau.f#L125)), and [GETNEWENV](getnewenv.f.md#getnewenv) ([getnewenv.f, line 138](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L138)) do so when the outer shell is convective (`LC(M)`), but [STARIN](starin.f.md#starin), [CALCAD](calcad.f.md#calcad), and [WRTMOD](wrtmod.f.md#wrtmod) when `JENV.EQ.M`, which [FINDSH](findsh.f.md#findsh) ([findsh.f, lines 113–120](https://github.com/yreclab/yrec/blob/9568e13/src/findsh.f#L113-L120)) and [CONVEC](convec.f.md#convec) ([convec.f, lines 145–150](https://github.com/yreclab/yrec/blob/9568e13/src/convec.f#L145-L150)) set when there is no surface convection zone (FINDSH also for one of a single shell): the opposite case. What follows: For a spotted star with a convective envelope, STARIN's envelope for a shallower fitting point (with `LSENV0`) and WRTMOD's printed envelope start from $`T_\mathrm{eff}`$ instead of the ambient temperature, while a star with no surface convection zone gets the spot correction there and nowhere else. CALCAD never runs today (`LACOUT` is false and set nowhere). WRTMOD and CALCAD have no `LC` argument, so the fix tests `JENV.LT.M` there, which differs from `LC(M)` only for a one-shell zone. Only with spots (`SPOTF` ≠ 0 and `SPOTX` ≠ 1; the defaults are 0 and 1).

    **A possible fix:**

    ```diff
    --- a/src/starin.f
    +++ b/src/starin.f
    @@ -731,7 +731,10 @@
                 IDUM = 0
     C G Somers 10/14, FOR SPOTTED RUNS, FIND THE
     C PRESSURE AT THE AMBIENT TEMPERATURE ATEFFL
    -          IF(JENV.EQ.M.AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
    +C 11/10/26 KC via Claude
    +C code changed to apply the spots when the surface is convective, as
    +C SURFBC, GETTAU, GETNEWENV and STITCH do, not only when it is not.
    +          IF(LC(M).AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
                    ATEFFL = TEFFL - 0.25*LOG10(SPOTF * SPOTX**4.0 + 1.0 - SPOTF)
               ELSE
                  ATEFFL = TEFFL
    --- a/src/calcad.f
    +++ b/src/calcad.f
    @@ -225,7 +225,10 @@
     c      IF (KTTAU .EQ. 3) LAOLY = .FALSE.      ! for grey atm intergration: stores values in common block
     C      G Somers 10/14, FOR SPOTTED RUNS, FIND THE PRESSURE AT
     C      THE AMBIENT TEMPERATURE ATEFFL
    -      IF(JENV.EQ.M.AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
    +C 11/10/26 KC via Claude
    +C code changed to apply the spots when there is a surface convection
    +C zone (JENV < M), as SURFBC, GETTAU, GETNEWENV and STITCH do.
    +      IF(JENV.LT.M.AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
                 ATEFFL = TEFFL - 0.25*LOG10(SPOTF * SPOTX**4.0 + 1.0 - SPOTF)
           ELSE
                 ATEFFL = TEFFL
    --- a/src/wrtmod.f
    +++ b/src/wrtmod.f
    @@ -231,7 +231,10 @@
              IDUM = 0
     C G Somers 10/14, FOR SPOTTED RUNS, FIND THE
     C PRESSURE AT THE AMBIENT TEMPERATURE ATEFFL
    -        IF(JENV.EQ.M.AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
    +C 11/10/26 KC via Claude
    +C code changed to apply the spots when there is a surface convection
    +C zone (JENV < M), as SURFBC, GETTAU, GETNEWENV and STITCH do.
    +        IF(JENV.LT.M.AND.SPOTF.NE.0.0.AND.SPOTX.NE.1.0)THEN
                 ATEFFL = TEFFL - 0.25*LOG10(SPOTF * SPOTX**4.0 + 1.0 - SPOTF)
            ELSE
               ATEFFL = TEFFL
    ```

    **Checked by running YREC** (Nov 10, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): In `testsuite/Test_m1p0feh+0p0GS98_spot25_ZAMS` ($`1\,M_\odot`$, `SPOTF` = 0.25, `SPOTX` = 0.85, a convective envelope), none of the three tests was reached: STARIN tests the spots only in the branch that moves the fitting point outward ([starin.f, line 696](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L696)), and the starting model needed no move, and PUTSTORE calls WRTMOD only without `LSTCH` ([putstore.f, line 192](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L192); [putstore.f, lines 359–366](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L359-L366)), which this case sets. With the fix the outputs are identical. YREC's other spotted cases (`testsuite/Test_m0p1feh+0p0GS98_spot25_ZAMS` and `testsuite/Test_m0p3feh+0p0GS98_spot25_ZAMS`) set `LSTCH` too and were not run. What would reach it: a spotted run with `LSENV0` and a fitting point shallower than the starting model's (STARIN, the results), or with `LSTATM` or `LSTENV` and `LSTCH` off (WRTMOD, output only).

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `SENV0A(1)` = $`-10^{-7}`$, the thin envelope the decks' own comment names, in `testsuite/Test_m1p0feh+0p0GS98_spot25_ZAMS` (made-up case [`stitch-6`](https://kailicao.github.io/pyrec-map/bugs/namelists/stitch-6.html)), STARIN moves the fitting point outward and starts the envelope from $`T_\mathrm{eff}`$, as described. With the fix $`\log L`$ moves by up to $`3.5\times10^{-5}\,\mathrm{dex}`$ and the age at the ZAMS by 0.13%, within what four null changes do ($`1.7\times10^{-4}`$ and 0.18%). WRTMOD's printed envelope was not checked.

### STITCH

Writes one model's interior, envelope and atmosphere to `ISTOR` in the 61-column `.store` format, integrating the envelope again with `ENVINT` at fixed output steps.
