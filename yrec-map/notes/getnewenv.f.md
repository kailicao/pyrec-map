## Explanation

**Purpose.** `GETNEWENV` moves the outer fitting point of the interior model outward, by turning part of the envelope into new interior points, so that the envelope again holds the fraction of the mass it held before the step's mass change ($`\log(m_\mathrm{fit}/M)`$ = `SENVOLD`). Its header (MHP 07/02): "move the outer fitting point when the total mass is being decreased; add new points by dropping a sinkline from the surface down and including new points up to the desired envelope mass." It integrates the envelope once from the surface, then copies the points between the old and the new fitting point into the model.

**When it runs.** The main program calls it when [MASSLOSS](massloss.f.md#massloss) has set `LNEWFIT`, which it does whenever its rate `DMDT` is positive (massloss.f line 131), whichever rate applies: the constant `DMDT0` or the Reimers rate `CREIM`$`\,L/(gR)`$. [MDOT](mdot.f.md#mdot) adds `DELM` = `DMDT`$`\cdot\Delta t`$ to the total mass, so a positive `DMDT` raises $`M`$ while the interior points keep their masses, and the envelope above the last point grows; main.f's comment reads "restore prior fitting point if mass accretion is being included." The defaults of both rates are negative (`DMDT0` = $`-10^{-14}`$, `CREIM` = $`-4\times10^{-13}`$, parmin.f), so with them the routine is not called; the header's "mass is being decreased" disagrees with this trigger.

> **Question** ([lines 2–5](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L2-L5); [massloss.f, line 135](https://github.com/yreclab/yrec/blob/9568e13/src/massloss.f#L135)). **Header and trigger.** The header says the routine is for a decreasing total mass, but it runs only when `DMDT` > 0, which MDOT applies as a mass gain (`SMASS = SMASS + DELM/CMSUN`, [mdot.f, line 269](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L269)); main.f's comment says accretion. With mass loss (`DMDT` < 0) MDOT instead compresses the convective-envelope shells and no points are added. Is the header out of date, or was the routine meant for mass loss too?

**How it fits.**
- **Who calls it:** only the main program ([main.f](main.f.md#file-level)), when `LNEWFIT` is set (above); it then calls [FPFT](fpft.f.md#fpft) with its own `OMEGA`.
- **Inputs:** `SENVOLD` (the desired fitting point, below); the model arrays (`HCOMP`, `HD`, `HL`, `HP`, `HR`, `HS`, `HT`, `LC`, `M`), the surface `BL` ($`\log L/L_\odot`$) and `TEFFL`, the rotation arrays, and `CMIXL`, the mixing-length parameter, passed on to `ENVINT`.
- **What it calls:** [ENVINT](envint.f.md#envint) (the envelope integration) and, for rotating models, [GETROT](getrot.f.md#getrot).
- **Outputs:** the model with `M` increased and the new points filled; `HS1`, `HS2` (unlogged masses and shell masses) for the new points; for rotating models, `HJM`, `HI`, `ETA2`, `QIW`, `R0`, `HKEROT` (not `OMEGA`, which is local: suspected bug 1) and the totals `SJTOT`, `SKEROT`; `LNEW` = true; `SENV` in `COMP_MOD`. It prints the new points to standard output.

    > **Question** ([lines 315–324](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L315-L324)). **Output to standard output.** The routine writes the new points and the old and new `SENV` to `*` rather than to the run's output units (`ISHORT`). Intended?

- **Modules:** `ENVSTRUCT_MOD` (the envelope solution `ENVP`, `ENVT`, `ENVS`, `ENVD`, `ENVR`, `ENVX`, `ENVZ`, `LCENV`, `NUMENV`, written by `ENVINT`); `NMLPAR_MOD` (the envelope step sizes `ENVMAX`, `ENVMIN`, `ENVBEG`, temporarily set to `HPTTOL(8)` and restored; the starspot parameters `SPOTF`, `SPOTX`; `LROT`, `WALPCZ`; `LEXCOM`); `COMP_MOD` (`STOTAL` = $`\log M`$, `SENV`); `DEBHU_MOD` (the Debye–Hückel composition, set here from the surface shell); `CONSTANTS_MOD`; `DIMENSIONS_MOD` (`JSON`).

**The method.**
1. **Surface quantities.** From $`L = 4\pi R^2\sigma T_\mathrm{eff}^4`$ and $`g = GM/R^2`$:
   
   $$\displaystyle \log R = \tfrac12\left(\log\frac{L}{L\_\odot} + \log L\_\odot - 4\log T\_\mathrm{eff} - \log 4\pi - \log\sigma\right), \qquad \log g = \log G + \log M - 2\log R.$$
   
   With spots (fraction $`f`$ = `SPOTF`, temperature ratio $`x`$ = `SPOTX`) and a convective surface, the ambient temperature is $`\log T_\mathrm{amb} = \log T_\mathrm{eff} - \tfrac14\log(f x^4 + 1 - f)`$.
2. **Envelope integration** from the surface down to the current fitting point with `ENVINT`, at the spacing `HPTTOL(8)`, without rotational distortion ($`f_P = f_T = 1`$).
3. **Matching.** The envelope's first point is at the mass of the last interior point; the differences there in $`\log P`$, $`\log\rho`$, $`\log T`$, $`\log r`$ are added to all envelope points, which shift down by one (the convective flag `LCENV` with them), and points closer than $`10^{-10}`$ in $`\log m`$ are dropped.
4. **New points.** Each envelope point below the new fitting point becomes an interior point, with $`L`$ held at its value at the old fitting point and the abundances other than $`X`$ and $`Z`$ copied from it ([lines 184–201](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L184-L201)). The copy matches the envelope: ENVINT integrates it with the surface $`X`$ and $`Z`$ of shell `M` at every point (`ENVX`, `ENVZ`: [lines 112–113](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L112-L113), [envint.f, lines 639–640](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L639-L640), [envint.f, lines 766–767](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L766-L767)), so the whole envelope has the old fitting point's composition (settled from the code, Nov 9, 2026). The last point is interpolated linearly in $`\log m`$ to the new fitting point.

    > **Question** ([lines 186–187](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L186-L187)). **Constant luminosity.** The new points take $`L`$ of the old fitting point. Fine for a thin envelope; is it still right when much mass is shed or gained at once?

5. **Shell masses.** $`m = 10^{\log m}`$, $`\Delta m_j = \tfrac12(m_{j+1} - m_{j-1})`$, and the last shell takes the rest of the star.
6. **Rotation.** The new points get, as a first guess, constant $`j`$ if $`\alpha`$ = `WALPCZ` $`\le -2`$, solid body if $`\alpha \ge 0`$, and otherwise $`\Omega \propto r^{\alpha}`$, the law [`WCZIMP`](wczimp.f.md#wczimp) imposes (PARMIN limits $`\alpha`$ to $`[-2, 0]`$); with $`I = \tfrac23 r^2`$ and $`j = \Omega I`$. `GETROT` then finds the rotation law, and the totals $`J = \sum j\,\Delta m`$ and $`E_\mathrm{rot} = \sum\tfrac12\Omega j\,\Delta m`$ are recomputed.

`SENV` is the fitting point's $`\log(m/M)`$, as can be read from `HS = ENVS + STOTAL`; it is limited to at most $`-10^{-12}`$.

## Bugs, by priority

1. **(harmless in the runs)** **`OMEGA` is a local array.** ([lines 74–75](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L74-L75); [lines 281–299](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L281-L299); [line 300](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L300)) `OMEGA` is not an argument: It is declared in `DIMENSION` and is local. In step 6, the solid-body and general cases read `OMEGA(MM)`, which is never set in this routine before (it keeps whatever an earlier call left, or its initial value at the first call), so the new points' $`j`$ (`HJM(J) = OMEGA(MM)*HI(J)`, or through `W0`) comes from that stale value. Then `GETROT` overwrites the local `OMEGA` and the result is used only for $`E_\mathrm{rot}`$, while the main program goes on to call FPFT with its own `OMEGA`, which has no values for the new points ([main.f, lines 1090–1095](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1090-L1095)). What follows: wrong specific angular momentum for the accreted shells and wrong $`f_P`$, $`f_T`$ there until the next GETROT. Only with rotation (`LROT`) and a positive mass-change rate (both off by default); with them, the default `WALPCZ` = 0 takes the solid-body case.

    **A possible fix:**

    ```diff
    --- a/src/getnewenv.f
    +++ b/src/getnewenv.f
    @@ -6,7 +6,12 @@
           SUBROUTINE GETNEWENV(SENVOLD,HCOMP,HD,HL,HP,HR,HS,HS1,HS2,
     C      *                     HSTOT,HT,LC,ETA2,HG,HI,HJM,QIW,R0,  ! KC 2025-05-31
          *                     HSTOT,HT,LC,ETA2,HI,HJM,QIW,R0,
    -     *                     HKEROT,BL,SJTOT,SKEROT,TEFFL,M,LNEW,CMIXL)
    +     *                     HKEROT,BL,SJTOT,SKEROT,TEFFL,M,LNEW,CMIXL,
    +     *                     OMEGA)
    +C 11/09/26 KC via Claude
    +C code changed to take OMEGA from the main program as an argument; the
    +C local array was read at OMEGA(MM) before it was set, and the values
    +C GETROT gives it did not reach the main program's FPFT.
     C 10/15/26 MHP via Claude
     C code changed to take JSON from DIMENSIONS_MOD instead of declaring
     C PARAMETER(JSON=5000) here.
    --- a/src/main.f
    +++ b/src/main.f
    @@ -1090,7 +1090,8 @@
                 CALL GETNEWENV(SENVOLD,HCOMP,HD,HL,HP,HR,HS,HS1,HS2,
     C     *                     HSTOT,HT,LC,ETA2,HG,HI,HJM,QIW,R0,  ! KC 2025-05-31
          *                     HSTOT,HT,LC,ETA2,HI,HJM,QIW,R0,
    -     *                     HKEROT,BL,SJTOT,SKEROT,TEFFL,M,LNEW,CMIXL)
    +     *                     HKEROT,BL,SJTOT,SKEROT,TEFFL,M,LNEW,CMIXL,
    +     *                     OMEGA)
     C CALCULATE FP AND FT GIVEN OMEGA FOR THE NEW POINT DISTRIBUTION
                 CALL FPFT(HD,HR,HS,M,OMEGA,ETA2,FP,FT,HG,R0)
                 LNEWFIT = .FALSE.
    ```

    with `OMEGA` added at the end of the call in main.f (line 1043).

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): GETNEWENV ran in none of 34 runs (26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones; one of these, with `FCORE` = 1.0, stopped in its first second). Two made-up runs had mass loss on (`LMDOT` and `LREIMER`), but the routine runs only for a mass gain (`DMDT` > 0, [massloss.f, lines 135–136](https://github.com/yreclab/yrec/blob/9568e13/src/massloss.f#L135-L136)), which no case or document sets. A rotating run with `LMDOT` and `DMDT0` > 0 would reach it; none was run. No fix was run. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LMDOT` on and `DMDT0` = $`10^{-10}`$ in `testsuite/Test_solarGS98_difrotmixper18p4d0p1` (made-up case [`getnewenv-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/getnewenv-1.html): solid-body rotation, `WALPCZ` = 0), the stale `OMEGA(MM)` is read at all 602 models: 0 at the first, and the previous model's rate after it. With the fix the `.track`, `.store`, and `.last` files are identical: The main program's next GETROT sets the new shells' rotation again. The runs gain mass, so they hold the fix of `getnewenv.f` [suspected bug 3](#b3), without which no such run goes on.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

2. **(harmless in the runs)** **A sign error in the interpolation of $`X`$ and $`Z`$.** ([lines 217–218](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L217-L218)) When the new fitting point lies between the last interior point and the first envelope point, `HCOMP(1,J) = HCOMP(1,M)+FX*(HCOMP(1,M)-ENVX(JM))`, and the same for $`Z`$. Every other interpolation is $`a + f(b - a)`$; this one is $`a + f(a - b)`$. Harmless today: `ENVX` and `ENVZ` hold the surface `X`, `Z`, which are `HCOMP(1,M)`, `HCOMP(3,M)` (step 4), so the difference is zero. It would matter once the envelope's composition varied.

    **A possible fix:**

    ```diff
    --- a/src/getnewenv.f
    +++ b/src/getnewenv.f
    @@ -214,8 +214,11 @@
                    HR(J) = HR(M)+FX*(ENVR(JM)-HR(M))
                    HS(J) = X1
                    HT(J) = HT(M)+FX*(ENVT(JM)-HT(M))
    -               HCOMP(1,J) = HCOMP(1,M)+FX*(HCOMP(1,M)-ENVX(JM))
    -               HCOMP(3,J) = HCOMP(3,M)+FX*(HCOMP(3,M)-ENVZ(JM))
    +C 11/09/26 KC via Claude
    +C code changed to interpolate X and Z from the last interior point
    +C toward the envelope point, as for the other quantities.
    +               HCOMP(1,J) = HCOMP(1,M)+FX*(ENVX(JM)-HCOMP(1,M))
    +               HCOMP(3,J) = HCOMP(3,M)+FX*(ENVZ(JM)-HCOMP(3,M))
                    DO K = 4,JEND
                       HCOMP(K,J) = HCOMP(K,M)
                    END DO
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached, as for [suspected bug 1](#b1): GETNEWENV runs only for a mass gain (`DMDT` > 0, [massloss.f, lines 135–136](https://github.com/yreclab/yrec/blob/9568e13/src/massloss.f#L135-L136)), and no run gained mass. No fix was run. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). The interpolation was reached once, in the made-up case [`mdot-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/mdot-1.html) ([mdot.f, suspected bug 1](mdot.f.md#b1)), with `HCOMP(1,M)` and `ENVX(JM)` equal, as the code says; the difference it gets wrong is 0.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

3. **(stops the run)** **The new shells have no start-of-step values.** ([lines 184–259](https://github.com/yreclab/yrec/blob/9568e13/src/getnewenv.f#L184-L259); [ptime.f, lines 80–108](https://github.com/yreclab/yrec/blob/9568e13/src/ptime.f#L80-L108); [main.f, lines 1089–1105](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1089-L1105)) The new shells get their structure (`HP`, `HT`, `HR`, `HL`, `HD`), but not the start-of-step one in `OLDMOD_MOD` (`HPO`, `HTO`, `HRO`, `HLO`, `HDO`). The main program calls [HTIMER](htimer.f.md#htimer) next, whose [PTIME](https://github.com/yreclab/yrec/blob/9568e13/src/ptime.f#L6-L138) limits the coming step by each shell's change from its start-of-step value: At the new shells that value is 0 or an earlier grid's, so the change is always beyond the limit, and the step falls by the largest factor allowed, `TIME_MAX_DT_FRAC` (1.3), at every model. A run that gains mass so ends within about 80 models, whatever its rate.

    **A possible fix:**

    ```diff
    --- a/src/getnewenv.f
    +++ b/src/getnewenv.f
    @@ -20,6 +20,9 @@
     C 10/14/26 MHP via Claude
     C code changed to convert COMMON/COMP/ into COMP_MOD.
           USE COMP_MOD
    +C 12/22/26 KC via Claude
    +C code changed to use OLDMOD_MOD (the start-of-step structure).
    +      USE OLDMOD_MOD
     C 10/14/26 MHP via Claude
     C code changed to convert COMMON/NMLPAR/ into NMLPAR_MOD.
           USE NMLPAR_MOD
    @@ -256,6 +259,16 @@
     C ASSIGN THE BOUNDARY AT THE PHOTOSPHERE FOR ENVELOPE MASS BELOW 1.0D-12.
           M = M + NUMENV
      587  CONTINUE
    +C 12/22/26 KC via Claude
    +C code changed to give the new shells their own values as the start-of-step
    +C ones; PTIME, called next, compared them with values never set for them.
    +      DO J = MM+1,M
    +         HPO(J) = HP(J)
    +         HTO(J) = HT(J)
    +         HRO(J) = HR(J)
    +         HLO(J) = HL(J)
    +         HDO(J) = HD(J)
    +      END DO
     C ADD THE UNLOGGED MASSES OF THE NEW SHELLS (HS1) AND COMPUTE THE
     C MASS CONTENTS OF THE NEW SHELLS (HS2).
           DO J = MM,M
    ```

    **Checked by running YREC** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LMDOT` on and `DMDT0` = $`10^{-9}`$ in `testsuite/Test_m0p3feh+0p0GS98_base_ZAMS` (made-up case [`getnewenv-3`](https://kailicao.github.io/pyrec-map/bugs/namelists/getnewenv-3.html)), each step is the one before divided by 1.30, from 1,080 years to less than a day, and at model 79, at $`1.4\times10^4\,\mathrm{yr}`$, BSSTEP's step underflows and the run stops. With the fix the steps grow, and at model 13,512 the star has $`0.4000\,M_\odot`$ at $`100.0\,\mathrm{Myr}`$. Runs of 0.3 and $`1\,M_\odot`$ at $`10^{-10}`$ and $`10^{-9}\,M_\odot\,\mathrm{yr}^{-1}`$, with and without rotation, with a gray or a tabulated atmosphere, ended the same way without the fix. Mass loss does not call GETNEWENV and is not affected.

### GETNEWENV

Moves the fitting point outward after mass loss: integrates the envelope from the surface, matches it to the last interior point, adds the envelope points as new shells, and resets rotation for them (method above).
