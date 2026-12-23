## Explanation

**Purpose.** This file integrates the outer layers of the star, which the interior model does not contain: first the atmosphere, from small optical depth to the photosphere, then the envelope, from the photosphere down to the interior's outermost mass point. The result is the pressure, temperature and radius at that fitting point, which [SURFBC](surfbc.f.md#surfbc) turns into the surface boundary condition of the interior; the run of the envelope is stored for output, the acoustic depth and the convective overturn time.

**How it fits.**
- **Inputs:** the arguments `B` ($`L`$), `TEFFL`, `GL` ($`\log g`$), `RL` ($`\log R`$), `HSTOT` ($`\log M`$), `X`, `Z`, `FPL`, `FTL` (rotational corrections), `PLIM` (the expected end pressure), `IE` (which point of the envelope triangle), `LSBC`, `LPRT`, `LPULPT`, and `CMIXL` (the mixing-length constant, passed on to [QENV](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) through `QENVMIX_MOD`, since QENV is called through BSSTEP with a fixed argument list). From `NMLPAR_MOD`: the atmosphere choice `KTTAU` (0 Eddington gray, 1 Krishna Swamy, 2 the `HRA` $`T`$–$`\tau`$ relation, 3 Kurucz, 4 Allard, 5 Castelli–Kurucz 2004 (the code's name for the grids of Castelli & Kurucz [2003](https://ui.adsabs.harvard.edu/abs/2003IAUS..210P.A20C))); the integration controls (`ATMERR`, `ATMD0`, `ATMBEG`, … and `ENVERR`, `ENVBEG`, …); `TENV0`, `TENV1`, from which `TENV` = (`TENV0` + `TENV1`)/2 is computed here; `LCALCENV`, `LNEWTCZ`; the output switches (`LSTATM`, `LSTENV`, `LSTCH`, `IPVER`). Also `STOLR0` (`INTPAR_MOD`), `SENV` ($`\log`$ of the fitting point's mass fraction, `COMP_MOD`), `HRAS` (`ATMOS_MOD`), `LCLCD` (`ACDPTH_MOD`), the constants (`CONSTANTS_MOD`) and the unit numbers (`IOUNITS_MOD`).
- **Who calls it:** [SURFBC](surfbc.f.md#surfbc) (the boundary condition), [CALCAD](calcad.f.md#calcad), [GETNEWENV](getnewenv.f.md#getnewenv), [GETTAU](gettau.f.md#gettau), [STARIN](starin.f.md#starin), [STITCH](stitch.f.md#stitch) and [WRTMOD](wrtmod.f.md#wrtmod).
- **What it calls:** for tabulated atmospheres [SURFP](surfp.f.md#surfp), [KCSURFP](kcsurfp.f.md#kcsurfp) or [ALSURFP](alsurfp.f.md#alsurfp); for gray ones [HRA](hra.f.md#hra), [EQSTAT](eqstat.f.md#eqstat) and [GETOPAC](getopac.f.md#getopac); for both integrations [BSSTEP](bsstep.f.md#bsstep) with the derivative routines [QATM](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125) and [QENV](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136); at the end [TAUCAL](taucal.f.md#taucal).
- **Outputs:**
  - arguments: `PS(IE)`, `TS(IE)`, `RS(IE)` (the fitting point's $`\log P`$, $`\log T`$, $`\log r`$), `ESTORE`, `ISTORE` (the state where $`T`$ first reaches `TENV`), all set only when `LSBC`; counters `KATM`, `KENV`, `KSAHA`;
  - `ENVSTRUCT_MOD`: the envelope profile ($`\log P`$, $`\log T`$, $`\log m`$, $`\log\rho`$, $`\log r`$, $`X`$, $`Z`$, convective flag, gradients, velocities, $`\beta`$, $`\Gamma_1`$, $`c_P`$, ionization, opacity, $`L`$, $`\rho_T`$), reordered from the centre outward; read by CALCAD, GETNEWENV, GETTAU, STARIN, STITCH, TAUINT;
  - `ATMSTRUCT_MOD` (the atmosphere profile, for STITCH); `PPHOT` (`OVRTRN_MOD`, the photospheric pressure, for [AMCALC](amcalc.f.md#amcalc)); `LPUMOD` (`PULSE1_MOD`, whether QATM and QENV compute the pulsation values) and `QQED`, `QQET`, `QFS` (`PULSE2_MOD`);
  - text: the atmosphere and envelope tables to `ISTOR`, summaries to `ISHORT`, pulsation files `IOPATM`, `IOPENV`.

**The atmosphere.**
- **Tables** (`KTTAU` = 3, 4, 5): the routine reads $`\log P`$ (and $`\log T`$) at the photosphere from the table; if the Allard table fails, it switches to the gray atmosphere: it sets `KTTAU = 0` and `LTTAU`, and integrates the gray atmosphere at once ([lines 241–254](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L241-L254)). The switch is not for good: at its next call [SURFBC](surfbc.f.md#surfbc) switches back to the Allard tables, with a new triangle, as soon as $`\log T_\mathrm{eff}`$ is below the table's top ([surfbc.f, lines 109–128](https://github.com/yreclab/yrec/blob/9568e13/src/surfbc.f#L109-L128); settled from the code, Nov 9, 2026).

    > **Question** ([lines 244–254](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L244-L254); [surfbc.f, lines 120–127](https://github.com/yreclab/yrec/blob/9568e13/src/surfbc.f#L120-L127)). **A failure in $`\log g`$.** ALSURFP also fails when $`\log g`$ is outside the table at a $`T_\mathrm{eff}`$ inside it ([alsurfp.f, lines 162–172](https://github.com/yreclab/yrec/blob/9568e13/src/alsurfp.f#L162-L172), [alsurfp.f, lines 225–237](https://github.com/yreclab/yrec/blob/9568e13/src/alsurfp.f#L225-L237)). SURFBC's switch back tests only $`T_\mathrm{eff}`$, so such a star would go back to the Allard tables at each call of SURFBC, fail again in ENVINT, and start a new triangle each time (not traced in a run). Should the switch back also test $`\log g`$, or should a failure in $`\log g`$ stop the run?

- **Gray** (`KTTAU` = 0, 1, 2): start at a small optical depth, with the temperature from the $`T`$–$`\tau`$ relation at $`\tau \to 0`$ (Eddington: $`\log T = \log T_\mathrm{eff} - \tfrac14\log\tfrac43 + \tfrac14\log\tfrac23`$, that is $`T^4 = T_\mathrm{eff}^4/2`$; Krishna Swamy: $`T^4 = \tfrac34 T_\mathrm{eff}^4 \times 0.550`$; `HRA`: its own value at $`\tau = 2/3`$ shifted by `HRAS`) and the pressure $`P = \rho\mathcal{R}T + aT^4/3`$ at a chosen density `ATMD0` (the gas term with $`\mu`$ taken as 1, as the code writes `CGAS*ATMDX*T`; it only sets the starting point: "The integration starts at an arbitrary low density," YREC paper §2.3.6). The starting optical depth is $`\tau_0 = \kappa P/g`$, where $`\kappa`$ is the opacity at that $`P`$ and $`T`$ (`X0 = PL - GL + DLOG10(O)`, [line 291](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L291); whether this is meant as the optical depth of the column above the starting layer is [question 2](#q2)). Then, with $`\log\tau`$ as the variable,
  
  $$\displaystyle \frac{d\log P}{d\log\tau} = \frac{g\\,\tau}{\kappa P},$$
  
  with $`g`$ multiplied by the rotational factor $`f_P`$ (`FPL`) in QATM's slopes and in the starting slope `DYDX(1)` alike, up to $`\tau = 2/3`$ (Eddington and `HRA`; $`\tau = 0.312`$ for Krishna Swamy, the depth where its $`T = T_\mathrm{eff}`$). The tables, too, give $`P`$ at $`\tau = 2/3`$ (YREC paper, §2.3.6), so every option ends where $`T = T_\mathrm{eff}`$ and the envelope below starts at $`r = R`$ from $`L = 4\pi R^2\sigma T_\mathrm{eff}^4`$; switching `KTTAU` changes the photospheric pressure, not the radius. If the starting $`\tau`$ lies beyond the end, the density is divided by 10 and the start retried, with no limit on the retries ([lines 373–378](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L373-L378); suspected bug 5).

    **`ATMD0` is the starting density itself, not its logarithm.** The documentation calls it the "log10 of starting density at τ = 0" (`docs/source/namelist_physics.md`, line 143), but `ENVINT` uses it as the density (`PL = DLOG10((CGAS*ATMDX + CA3*T**3)*T)`, with `ATMDX` = `ATMD0`, [lines 280–281](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L280-L281)) and divides it by 10 to retry ([lines 373–378](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L373-L378)), and the default, `1.0D-10` ([nmlpar_mod.f, line 91](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L91)), is a density in $`\mathrm{g\,cm^{-3}}`$; the documentation could say "starting density."

    > **Question** ([lines 283–291](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L283-L291)). **The starting optical depth.** The integration starts at $`\tau_0 = \kappa P/g`$. If the pressure there is the weight of the column above, $`P = g\Sigma`$, this is $`\kappa\Sigma`$, the optical depth of that column with $`\kappa`$ taken as constant: is that the reasoning, and does the start's error matter once the integration reaches $`\tau = 2/3`$?

**The envelope.** With $`\log P`$ as the variable and $`y = (\log(m/M), \log T, \log r)`$, QENV gives
```math
\frac{d\log m}{d\log P} = -\frac{4\pi r^4 P}{G m^2 f_P}, \qquad \frac{d\log T}{d\log P} = \nabla, \qquad \frac{d\log r}{d\log P} = -\frac{P r f_P}{G m \rho},
```
where $`f_P`$ is the rotational distortion factor (`FPL`); note that it multiplies $`d\log r/d\log P`$ where consistency with the interior equations asks for $`1/f_P`$ ([qenv.f, suspected bug 1](qenv.f.md#b1)). The integration starts at the photosphere, with $`\log(m/M) = 0`$, $`r = R`$ (`RL`), and the photospheric $`T`$ and $`P`$ from the atmosphere or the table, and runs with BSSTEP until $`\log(m/M)`$ reaches `SENV`; the step is shortened or reversed to land on it, and, when `LSBC` is false, the first step past `PLIM` is cut to end on it. The end point is interpolated linearly to `SENV`. On the way down, when `LSBC`, the state where $`\log T`$ first reaches `TENV` (6.0 with the defaults `TENV0` = 3, `TENV1` = 9) is kept in `ESTORE` ($`\log P`$, $`\log T`$, $`\log r`$, $`\log(m/M)`$) and `ISTORE` (the vertex), for HPOINT. `TENV0` and `TENV1` bound the fitting point's temperature: [HPOINT](hpoint.f.md#hpoint) deletes the outer interior points cooler than `TENV0` (moving `SENV` inward), and, using `ESTORE`, adds a new outermost interior point, at `SENV = ESTORE(4)`, when the outermost point has grown hotter than `TENV1`. The defaults are 3 and 9; all 51 test-suite runs use 2 and 9, and their input files' comment calls the bounds a failsafe, while the documentation says "Code stops below this" and "above this" (whether they are only safeguards, and whether the documentation describes an older behavior, is [HPOINT's question 2](hpoint.f.md#q2)). If the envelope mass is negligible (`SENV > -1e-12`), the photosphere is the fitting point. In the convection zone the loop also sums $`\Delta r/v`$ into `TAUCZENV` ([line 633](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L633), [lines 789–797](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L789-L797)), which is never stored or returned: unused?.

**After the integration.** The profile is reversed (when `SENV` $`\le -10^{-12}`$, the complement of the test that skips the integration); for TAUCAL the masses are passed in grams (`ENVS1`) and as differences in units of the total mass (`ENVS2`, used only as weights in an average, so the unit cancels); the base of the convection zone is found by linear interpolation of $`\nabla_\mathrm{rad} - \nabla`$ (its radius, `ENVCZL`, is computed but no longer kept or used: unused?, although the comment after it says "ENVCZL above is still used below," [lines 961–964](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L961-L964)), and TAUCAL computes the overturn time (unless `LNEWTCZ`, true by default; with rotation it reads the gravity `ENVG`, never set: suspected bug 1). With `LCALCENV` false, the routine stops after the atmosphere, having set `PPHOT`.

**Design.** The routine mixes physics with output for several purposes (the `.store` tables, pulsation files, acoustic-depth arrays), and each output path keeps its own copies of $`\Gamma_1`$ and related values. Failure to finish in 2000 steps stops the run, with exit status 1 (`STOP 1`). `LDERIV` is set by the pulsation test and then forced to `.TRUE.` on the next line. The atmosphere's two sets of arrays for STITCH stay in step: `ATMOP`, `ATMOT`, … are stored when `LPRT.AND.LSTATM` ([lines 409–431](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L409-L431)), `ATMOR`, `ADELS` and `NUMATM` when `LCLCD`, `LSTCH` or pulsation output is on ([lines 439–481](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L439-L481)), and [STITCH](stitch.f.md#stitch) calls ENVINT with `LPRT = .TRUE.` ([stitch.f, line 164](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L164)) and writes the atmosphere only when `LSTATM` ([stitch.f, line 215](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L215)), so with `LSTCH` both sets come from the same steps (settled from the code, Nov 9, 2026).

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) (Atmospheric integration, Envelope integrator, Surface boundary conditions):

| variable | default | meaning (documentation) |
| --- | --- | --- |
| `ATMERR`, `ENVERR` | 3.0D-4 | numerical tolerance of the atmosphere, envelope integration |
| `ATMBEG`, `ATMMIN`, `ATMMAX` | 0.1, 0.1, 0.5 | first, smallest, largest step in $`\log\tau`$ |
| `ENVBEG`, `ENVMIN`, `ENVMAX` | 0.1, 0.1, 0.5 | first, smallest, largest step in $`\log P`$ |
| `ATMD0` | 1.0D-10 | starting density at $`\tau = 0`$ (may need adjusting for massive stars) |
| `STOLR0` | 1.0D-3 | fractional agreement required between the envelope's mass and the mass at the fitting point |
| `IMAX`, `NUSE` | 11, 7 | the integrator starts with a large step, divides it and extrapolates to zero step: the largest number of divisions, and the earlier steps used in the extrapolation |
| `KTTAU` | 0 | the atmosphere: 0 Eddington, 1 Krishna Swamy, 3 Kurucz, 4 Allard |
| `TENV0`, `TENV1` | 3.0, 9.0 | smallest and largest $`\log T`$ of the envelope integration |

The code also has `KTTAU = 2` (the Harvard–Smithsonian reference atmosphere, as PARMIN prints it) and `KTTAU = 5` (the Kurucz/Castelli tables, JNT 6/14), which the documentation does not list. [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html) adds that `LSTCH` writes the interior, envelope and atmosphere to the `.store` file in one consistent format (recommended), and that `LPULSE` needs `LSTATM` and `LSTENV`.

## Bugs, by priority

1. **(wrong output)** **`ENVG` never set.** ([line 82](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L82); [lines 980–981](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L980-L981); [taucal.f, lines 130–142](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L130-L142)) The local array `ENVG` is passed to [TAUCAL](taucal.f.md#taucal) as `HG` (gravity) but never filled here. TAUCAL computes `HG` itself at the two points it needs when `LROT` is false; with rotation it uses `HG` as passed, so the overturn time `TAUCZ` of a rotating model would use an unset $`g`$ (zero, or what the array held), and `TAUCZ` feeds the angular-momentum loss. Only with `LROT` (off by default) and `LNEWTCZ` = false (true by default).

    **A possible fix:**

    ```diff
    --- a/src/envint.f
    +++ b/src/envint.f
    @@ -965,6 +965,10 @@
     
                 DO I=1,NUMENV
                       ENVS1(I) = DEXP(CLN*(ENVS(I)+HSTOT))
    +C 11/09/26 KC via Claude
    +C code changed to fill ENVG, which TAUCAL uses as HG when LROT, with
    +C G*m/r**2, as TAUCAL computes it otherwise.
    +                  ENVG(I) = ENVS1(I)*DEXP(CLN*(CGL-2.0D0*ENVR(I)))
     
                       IF (I.EQ.NUMENV) THEN
                             ENVS2(I) = 0.0
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs (26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones; one of these, with `FCORE` = 1.0, stopped in its first second). Five of them rotate, but `LNEWTCZ` is true by default and in every case, so the call to TAUCAL is skipped ([line 948](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L948)). A rotating run with `LNEWTCZ` = false would reach it; none was run. No fix was run. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LNEWTCZ` off in `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS`, a $`2\,M_\odot`$ star rotating at $`150\,\mathrm{km/s}`$ (made-up case [`taucal-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/taucal-1.html)), `ENVG` is 0 at both points TAUCAL reads, at each of its 4,733 calls, where $`g`$ is 2 to 3$`\times10^4\,\mathrm{cm\,s^{-2}}`$; the scale height is then infinite, and the `.track` file's overturn time is NaN in 117 of its 787 rows. With this fix alone it is finite in every row. The other columns compared (age, $`\log L`$, $`J`$, and the surface rotation rate) are identical: This star's wind did not feel the overturn time; a star whose wind does would.

3. **(harmless in the runs)** **The previous point's values on other paths.** ([lines 321–328](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L321-L328); [lines 439–480](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L439-L480)) The block run at each atmosphere step when `LCLCD` or `LSTCH` (not only for pulsation output) uses `TAUP`, `OP`, `DP`, the previous point's $`\tau`$, $`\kappa`$ and $`\rho`$, which are set at the start only when `LPULPT.AND.LPRT`; otherwise, at the first step they keep the values of the last step of an earlier call (all locals are `SAVE`d). What follows: the first `ATMOR` (the step in depth, `DELTR`), which [STITCH](stitch.f.md#stitch) adds to the base radius it writes to the `.store` file, is wrong. Only with `LSTCH` (off by default; `LCLCD` cannot be set).

    **A possible fix:**

    ```diff
    --- a/src/envint.f
    +++ b/src/envint.f
    @@ -318,14 +318,20 @@
        20    FORMAT(1X,4F11.7,1PE14.7,0P3F6.3,2I7,4F12.8,1P2E12.5)
           ENDIF
     C DBG PULSE INITIAL POINT FOR PULSATION
    +C 11/09/26 KC via Claude
    +C code changed to set the previous point's TAUP, OP and DP whenever
    +C the atmosphere loop uses them (LCLCD or LSTCH), not only for
    +C pulsation output.
    +      IF ((LPULPT.AND.LPRT) .OR. LCLCD .OR. LSTCH) THEN
    +        TAUP = DEXP(CLN*X0)
    +        OP = O
    +        DP = DEXP(CLN*DL)
    +      ENDIF
           IF (LPULPT.AND.LPRT) THEN
             QQED = 0.0D0
             QESUM = 0.0D0
             QQET = 0.0D0
             QFS = 1.0D0
    -        TAUP = DEXP(CLN*X0)
    -        OP = O
    -        DP = DEXP(CLN*DL)
             DELTR = 0.0D0
             PELPF = CGAS * T * D * EMU
     C FROM FIRST LINES OF TPGRAD
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The condition held in all 15 runs with `LSTCH` on and an atmosphere integrated here (the runs with a tabulated atmosphere integrate none), at the first step of each atmosphere integration, from 378 to 33,378 times each, with a stale `TAUP` from 0 (the first call) to 2/3 (the end of the previous atmosphere). With the page's fix, in `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` and `testsuite/Test_solarGS98_difrotmixper18p4d1p0`, the track is identical and the `.store` file changes within 2%: STITCH uses `ATMOR` only as a step added to the base radius ([stitch.f, line 227](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L227)), so the wrong value barely moves the radius it writes. The `.store` file of `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` shows it at model 7: $`GM/r^2`$ from columns 3 and 4 is $`595.0\,\mathrm{cm\,s^{-2}}`$ at the atmosphere's base and 597.2 at its outermost line (log r = 11.41196), so that line, whose step is the first, lies deeper than the base line, where the outermost point belongs above it: The stale first step shows there, though by only $`0.0008\,\mathrm{dex}`$ in radius. The value is wrong, but no output changes beyond the tolerance. Intent: "JVS 02/11 - Added LCLCD option to IF statement" ([line 438](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L438)) widened the loop's test but not the initialization.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

5. **(never occurred)** **No limit on the retries of the atmosphere's start.** ([lines 273–281](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L273-L281); [lines 373–378](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L373-L378)) When the starting $`\tau_0`$ lies beyond the end, `ATMDX` is divided by 10 and the start retried, with no limit. As `ATMDX` falls, $`P`$ tends to the radiation pressure $`aT^4/3`$, so $`\tau_0 = \kappa P/g`$ no longer falls; if that alone puts $`\tau_0`$ past $`\tau = 2/3`$, which for the starting $`T^4 = T_\mathrm{eff}^4/2`$ means $`\kappa L/(4\pi c G M) \gtrsim 1`$ with the starting opacity (a model at or beyond the Eddington limit, as a diverging iteration might give), the loop never ends: the run hangs instead of stopping.

    **A possible fix:**

    ```diff
    --- a/src/envint.f
    +++ b/src/envint.f
    @@ -74,6 +74,7 @@
          *       NOK,NSTEP,NV
           LOGICAL*4 LALFAIL,LATMO,LDERIV,LDUM,LLSTORE,LOCOND,LPRT,LPULPT,
          *       LSBC,LSURCZ,LTEST
    +      INTEGER NRETRY
     
     C PARAMETERS NT AND NG FOR TABULATED SURFACE PRESSURES OF KURUCZ.
     C JNT 06/14 ADDED NTC/NGC FOR KTTAU=5
    @@ -271,6 +272,7 @@
     C                 point (XLIM). When this happens, we divide the effective
     C                 starting density (atmd0) by 10 and retry.
           atmdx = atmd0
    +      NRETRY = 0
      1998 continue
     C Return point if X0 > XLIM
           T = DEXP(CLN*TL)
    @@ -372,6 +374,14 @@
           END IF
     
           if  (x0 .gt. xlim) then ! Check that starting point is before endpoint
    +C 11/09/26 KC via Claude
    +C code changed to stop after 30 retries (ATMDX = 1D-30 * ATMD0)
    +C instead of looping without end.
    +         NRETRY = NRETRY + 1
    +         IF(NRETRY.GT.30) THEN
    +            WRITE(ISHORT,*)'ENVINT: ATMOSPHERE START NOT FOUND'
    +            STOP 1
    +         ENDIF
              write(ishort,*)"ENVINT: X0>XLIM, X0,XLIM:",x0,xlim
            write(ishort,*)"ENVINT: get new X0 by dividing ATMD0 by 10"
            atmdx = atmdx / 10D0   ! If not before, divide starting density by 10
    ```

    with `NRETRY = 0` set before label 1998.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The start was retried in two runs, both $`9\,M_\odot`$ helium-burning cases (`testsuite/Test_m9p0feh+0p0GS98_base_TAHB` 68 times, `sample_cases/UpperMS/Sample_m9p0feh+0p0GS98_none_TAHB` 40 times), with $`\tau_0`$ past the end by 0.0038 to 0.246 in $`\log\tau`$; every retry began from `ATMD0`, so one division by 10 always sufficed, and the 30 retries of the condition were never approached. A model near the Eddington limit would reach it; none was run. No fix was run, since the page's fix is a stop. Intent: The comment ([lines 269–272](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L269-L272)) says the retry is meant ("very occasionally the integration fails because the starting point (X0) is past the end point (XLIM)"); it says nothing of a limit.

### ENVINT

Integrates the atmosphere (gray $`T`$–$`\tau`$ or tabulated) and the envelope (in $`\log P`$, with [BSSTEP](bsstep.f.md#bsstep) and [QENV](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136)) down to the fitting mass, returns the fitting point's $`P`$, $`T`$, $`r`$, stores the envelope profile in `/ENVSTRUCT/`, and finds the convection zone's base and overturn time.
