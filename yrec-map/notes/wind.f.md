## Explanation

**Purpose.** `WIND` removes angular momentum from the surface convection zone by a magnetized wind, "a Weber–Davis magnetic wind model" (its comment), over one time step. It is the older loss law; [MWIND](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) calls it when `LMWIND` is off, and otherwise uses its own law.

**How it fits.**
- **Inputs:** $`\log L`$ (`BL`), the time step `DELTS` (s), the convection zone's mass range (`HSBOT`, `HSTOP`) and shells (`JSTART`, `JEND`), the switch `LJDOT`, the surface rate `OMEGAS`, the mass `SMASS` (in solar masses, probably), $`\log T_\mathrm{eff}`$, the zone's moment of inertia `HICZ`. Through modules: the law's constant and exponents (`NMLPAR_MOD`, formerly `COMMON/CWIND/`: `CONSTFACTOR`, `EXMD`, `EXW`, `EXR`, `EXM`, the saturation `WMAX`, set by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)); the overturn time `TAUCZ` (`OVRTRN_MOD`, from [GETTAU](gettau.f.md#gettau)); `LINSTB` (`NMLPAR_MOD`, formerly `COMMON/ROT/`).
- **Who calls it:** only [MWIND](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218).
- **Output:** `HJM`, each shell's specific angular momentum in the zone, reduced.
- **Modules:** `NMLPAR_MOD`, `OVRTRN_MOD`, `CONSTANTS_MOD`, `DIMENSIONS_MOD`, `IOUNITS_MOD` (for `ISHORT`).

**The method.**
1. **Saturation.** $`\Omega_\mathrm{sat}`$ = `WMAX`; but with angular momentum transport (`LINSTB`) and `WMAX` > 1, `WMAX` is read as $`\Omega_\mathrm{sat}\tau_\mathrm{cz}`$ for the Sun, and $\Omega_\mathrm{sat} = $ `WMAX`$`/\tau_\mathrm{cz}`$ (MHP 3/09); the run stops if $`\tau_\mathrm{cz} \le 1`$, with exit code 1 and the message also in the `.short` file.

    > **Question** ([lines 64–80](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L64-L80)). **The saturation's units.** `WMAX > 1` switches the meaning of `WMAX` ($`\mathrm{rad/s}`$, or $`\mathrm{rad/s} \times \mathrm{s}`$). A rate above $`1\,\mathrm{rad/s}`$ is unphysical, so the test works as a switch, but the Physics namelist page describes `WMAX` only in $`\mathrm{rad/s}`$. Would a separate switch, or a sentence in the documentation, be clearer?

2. **The loss law.** With $`R = \sqrt{L/(4\pi\sigma T_\mathrm{eff}^4)}`$ and the fixed mass-loss rate $`\dot M = 2\times10^{-14}\,M_\odot`$/yr,
   
   $$\displaystyle I\\,\frac{d\Omega}{dt} = -K\left(\frac{\dot M}{10^{-14}}\right)^{a}\left(\frac{R}{R\_\odot}\right)^{c} M^{d}\\;\Omega\\,\min(\Omega, \Omega\_\mathrm{sat})^{\\,b-1},$$
   
   with $`K`$ = `CONSTFACTOR`, $`a`$ = `EXMD`, $`b`$ = `EXW`, $`c`$ = `EXR`, $`d`$ = `EXM`.

    > **Question** ([line 87](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L87); [lines 97–99](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L97-L99)). **A fixed mass-loss rate.** `DMDOT = 2.0D-14` is hard-coded, so the factor $`(\dot M/10^{-14})^{a}`$ is the constant $`2^{a}`$, whatever the model's own rate (`DMDT0`). Is this meant, as a part of the calibration through `CONSTFACTOR`?

3. **Integration.** If one explicit step would remove more than $`\Omega`$, the step is split into `NSTEP` substeps. In each, $`\Omega_\mathrm{new}`$ is found by iteration: the loss is evaluated at the mean of the start and the previous estimate, until the relative change is below $`10^{-6}`$ (at most 21 evaluations). The new rate is stored in `WNEW`, which is also a namelist variable (bug 1).

    > **Question** ([lines 117–134](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L117-L134)). **No convergence check.** After 21 evaluations without convergence, the last estimate is used without a message. Should the routine warn, or cut the substep?

4. **Removal.** $`\Delta j = (\Omega_\mathrm{s} - \Omega_\mathrm{new})\,I_\mathrm{cz}/\Delta M_\mathrm{cz}`$, with $`\Delta M_\mathrm{cz}`$ = `HSTOP - HSBOT`, is subtracted from every shell of the zone.

## Bugs, by priority

1. **(changes results, large)** **`WNEW` overwrites the namelist's solid-body rate.** ([line 122](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L122); [line 133](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L133); [line 142](https://github.com/yreclab/yrec/blob/9568e13/src/wind.f#L142)) The iterated new rate is assigned to `WNEW`, which `USE NMLPAR_MOD` makes the namelist variable `WNEW` ([nmlpar_mod.f, line 129](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L129)): the rate at which [STARIN](starin.f.md#starin) starts a model in solid-body rotation when `LWNEW` is set ([starin.f, lines 372–378](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L372-L378)). Each call of WIND therefore replaces the input with the last wind rate. The main program calls STARIN again for each run of its `DO 200 NK = 1, NUMRUN` loop ([main.f, line 405](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L405)), and STARIN applies `WNEW` to a model it reads from file (`LFIRST`, [starin.f, lines 255–263](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L255-L263)), so a later run of the same job that reads its model from file with `LWNEW` would start from the previous run's last surface rate, not from the input. Only with `LROT`, `LWNEW` (off by default), the old wind law (`LMWIND` off, the default), and more than one run (`NUMRUN` > 1); [mwind.f, suspected bug 1](mwind.f.md#b1) is the same for the new law.

    **A possible fix:** a local name for the iterate, here and in MWIND:

    ```diff
    --- a/src/wind.f
    +++ b/src/wind.f
    @@ -24,8 +24,11 @@
     C also reports to the .short file (issue 38).
           USE IOUNITS_MOD
           IMPLICIT NONE
    +C 11/09/26 KC via Claude
    +C code changed to iterate on the local WNEWL instead of WNEW, which
    +C is the namelist's solid-body rate in NMLPAR_MOD.
           REAL*8 BL,CGRAV,DELTS,DM,DMDOT,DT,DW,DWTEST,FJDOM,HICZ,HJM,HSBOT,
    -     *       HSTOP,OMEGAS,RL,RTOT,SMASS,TEFFL,W,WNEW0,WS,WSAT
    +     *       HSTOP,OMEGAS,RL,RTOT,SMASS,TEFFL,W,WNEW0,WNEWL,WS,WSAT
           INTEGER II,JEND,JSTART,K,N,NSTEP
           LOGICAL*4 LJDOT
     
    @@ -119,18 +122,18 @@
                 WNEW0 = WS
         5       CONTINUE
                 K = K + 1
    -            WNEW = WS - (DT/HICZ)*CONSTFACTOR*(DMDOT/1.0D-14)**EXMD
    +            WNEWL = WS - (DT/HICZ)*CONSTFACTOR*(DMDOT/1.0D-14)**EXMD
          *             *W*(RTOT/CRSUN)**EXR*SMASS**EXM
          *             *MIN(W,WSAT)**(EXW-1.0D0)
    -            DW = 2.0D0*ABS((WNEW0-WNEW)/(WNEW0+WNEW))
    +            DW = 2.0D0*ABS((WNEW0-WNEWL)/(WNEW0+WNEWL))
     C         WRITE(*,4)WS,W,WNEW,DW,HICZ
     C    4    FORMAT(1X,1P5E14.6)
                 IF(DW.GT.1.0D-6)THEN
    -               W = 0.5D0*(WS+WNEW)
    -               WNEW0 = WNEW
    +               W = 0.5D0*(WS+WNEWL)
    +               WNEW0 = WNEWL
                    IF(K.LE.20)GOTO 5
                 ENDIF
    -            WS = WNEW
    +            WS = WNEWL
       100    CONTINUE
     C        CON = DELTS*CONSTFACTOR*(DMDOT/1.0D-14)**EXMD*OMEGAS**(EXW-1.0D0)
     C    *           *(RTOT/CRSUN)**EXR*SMASS**EXM
    @@ -139,7 +142,7 @@
              DM = HSTOP - HSBOT
     C FIND CHANGE IN ANGULAR MOMENTUM PER UNIT MASS AND SUBTRACT THIS
     C NUMBER FROM THE J/M OF EACH SHELL IN THE SURFACE CONVECTION ZONE.
    -         FJDOM = (OMEGAS-WNEW)*HICZ/DM
    +         FJDOM = (OMEGAS-WNEWL)*HICZ/DM
     C         WRITE(*,11)FJDOM,HJM(JSTART),HJM(JEND)
     C   11    FORMAT(5X,1P3E14.6)
     C        FJDOM=FJDOT/DM
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached: Every rotating case of YREC uses the new law (`LMWIND` on), so WIND never ran in the 33 runs; and, as for MWIND, YREC's multi-run cases with `LWNEW` start their later runs from the model in memory, so no run would use the overwritten value. The fix was not run. What would reach it: `LROT` with `LMWIND` off, and a later run that reads its model from file (`LFIRST(k)` true, k > 1) with `LWNEW`. No comment says the shared name is meant.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LMWIND` off in `testsuite/Test_solarGS98_difrotmixper18p4d1p0` and its two kind cards run twice in one job, the second pair reading the starting model again (made-up case [`wind-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/wind-1.html)), the third card starts with `WNEW` = $`5.63\times10^{-6}\,\mathrm{s^{-1}}`$, the wind's last rate, instead of the namelist's $`3.95\times10^{-6}`$. With the fix it starts at the namelist's rate; unfixed, the second star's $`J`$ is up to 53% larger. The first two cards are identical but for the last row or two.

    **Run again with one switch** (Dec 16, 2026). YREC's rotating solar case `testsuite/Test_solarGS98_difrotmixper18p4d1p0` ($`1\,M_\odot`$ from the deuterium birthline to $`4.568\,\mathrm{Gyr}`$, with `LWNEW` and `WNEW` = $`3.95\times10^{-6}\,\mathrm{rad\,s^{-1}}`$) was run with `LMWIND` off, the code's default ([nmlpar_mod.f, line 253](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L253)), which `docs/source/namelist_physics.md` (line 234) gives as the choice against the Matt et al. 2012 model, and which the case's own `ALFA`, the "Legacy exponent for angular momentum loss in Kawaler (1988) wind model," serves. Lines added in WIND and in STARIN counted how often WIND set `WNEW` and how often STARIN gave a model read from file a `WNEW` other than the namelist's. The run wrote 1,211 models; WIND set `WNEW` 81 times, to values from $`3.92\times10^{-6}`$ to $`5.63\times10^{-6}\,\mathrm{rad\,s^{-1}}`$, so the namelist's value was overwritten, but STARIN applied `WNEW` once, in the first run, before any call of WIND, and the second run started from the model in memory: The overwritten value was never used. The fix was not run. A case that uses it needs a later run that reads its model from file, a second setting.

### WIND

The older wind braking law: $`I\,d\Omega/dt \propto \Omega\,\min(\Omega,\Omega_\mathrm{sat})^{b-1}`$ with fixed exponents, integrated over the step and taken from the surface convection zone's specific angular momentum.
