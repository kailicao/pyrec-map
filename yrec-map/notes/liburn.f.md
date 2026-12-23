## Explanation

**Purpose.** `LIBURN` burns the light elements $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$ and $`^9\mathrm{Be}`$ (`HCOMP(13)`, `HCOMP(14)`, `HCOMP(15)`) over one time step: in the radiative interior shell by shell, and in the surface convection zone as one mixed reservoir, with the rates changing during the step. Its accuracy is controlled by Richardson-type extrapolation over ever finer substeps. Its comment: "lithium and beryllium burning in a non-rotating model."

**How it fits.**
- **Who calls it:** the main program, [main.f](main.f.md#file-level), at the end of each step when light elements are followed (`LEXCOM`) and the model is not rotating with rotational mixing; and [`GETW`](getw.f.md#getw) for rotating models. The cheaper variant [`LIBURN2`](liburn2.f.md#liburn2) (one step, no extrapolation) is used by `GETW` and [`BURSMIX`](bursmix.f.md#bursmix).
- **Inputs:** `DELTS` (the step; main.f passes it in seconds), `HCOMP`, `HR`, `HS1`, `HS2`, `HT`, `M`; `JNENV0` and `JNENV`, the index of the base of the surface convection zone at the start and at the end of the step. The rates at the start (`OLDRAT_MOD`) and end (`NEWRAT_MOD`) of the step, from [`LIRATE88`](lirate88.f.md#lirate88).

    **The step is in seconds.** The comments call `DELT` "the fractional timestep in years" ([lines 204–208](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L204-L208); [lines 382–385](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L382-L385)), but `DT = FRAC*DELTS`, main.f passes `DELTS` in seconds ([main.f, lines 1118–1119](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1118-L1119)), and the rates from `LIRATE88` are per second (`RLI6 = FLI6*RHOX`, $`\rho X N_A\langle\sigma v\rangle`$: [lirate88.f, lines 131–133](https://github.com/yreclab/yrec/blob/9568e13/src/lirate88.f#L131-L133)), so the comment's "in years" is stale.

- **Output:** the new `HCOMP(13..15)`.
- **Calls:** [`RATEXT`](https://github.com/yreclab/yrec/blob/9568e13/src/ratext.f#L4-L56) (rational extrapolation) and `SAFEDIVEXP` (below).
- **Modules:** `NEWRAT_MOD`, `OLDRAT_MOD` (the rates; with `LIRATE88`, `LIBURN2`, `GETW`, `BURSMIX`); `SCRTCH_MOD` (`SDEL`, the gradients $`\nabla_\mathrm{rad}`$, $`\nabla`$, $`\nabla_\mathrm{ad}`$ from `PHYSIC`); `MDPHY_MOD` (the same for rotating models); `OLDMOD_MOD` (`HRO`, the old radii); `LIOV_MOD` (`PSCAL0`, `PSCAL1`, the overshoot distances at the start and end of the step, set in main.f); `PREVCZ_MOD` (`RBASE0`, the end-of-step rates `BLI6OLD`… with the flag `LBLIOLD` that says they are valid, and `JENVOS`, kept for the next step); `DEUTER_MOD` (`FMASSACC`, for mass accretion); `NMLPAR_MOD` (the namelist switches and values: `LOVSTE`, envelope overshoot; `LROT`, `LINSTB`; for accretion `LMDOT`, `DMDT0`, `COMPACC`); `CONSTANTS_MOD`, `IOUNITS_MOD`, `DIMENSIONS_MOD`.

**The method.**
1. **Base of the convection zone.** Locate the base between the last convective point and the one below by linear interpolation of $`\nabla_\mathrm{ad} - \nabla_\mathrm{rad}`$: an offset $`f_x \in [-\tfrac12, \tfrac12]`$ of a zone. With envelope overshoot, move the base down by the overshoot distance (`PSCAL0`, `PSCAL1`) at the start and end of the step. At the start, the base's radius is the midpoint between `HRO(JNENV0)` and the point below; if the start-of-step model is fully convective (`JNENV0` = 1), the radius below shell 1 is taken as zero. At the end, the offset of the new base is measured in the zone width of the end-of-step model (`HR`).
2. **Radiative interior** (points below both bases, from the centre out, stopping at the first point where the $`^9\mathrm{Be}`$ rate, at the start or at the end, is at most $`10^{-32}`$; points where all three abundances are below $`10^{-24}`$ are skipped). Above $`\log T = 7`$ the elements are destroyed outright. Elsewhere, for $`n`$ = 2, 4, 6, 8, 12, … , 96 substeps of $`h = \Delta t/n`$: the rate at substep $`k`$ is interpolated linearly in its log between start and end,
   
   $$\displaystyle \ln\lambda\_k = \ln\lambda\_0 + \tfrac{k - 1/2}{n}\\,(\ln\lambda\_1 - \ln\lambda\_0),$$
   
   and the abundance decays as $`x \leftarrow x\,e^{-\lambda_k h}`$ (set to 0 when $`\lambda_k h \ge 30`$). The results for successive $`n`$ are extrapolated to $`h \to 0`$ in $`h^2`$ by `RATEXT`; it stops when the relative error estimates are below $`10^{-6}`$. Values below $`10^{-24}`$ are set to 0.

    > **Question** ([line 194](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L194); [liburn2.f, line 158](https://github.com/yreclab/yrec/blob/9568e13/src/liburn2.f#L158)). **The radiative loop's exit.** It leaves the loop at the first point (from the center) where the $`^9\mathrm{Be}`$ rate is at most $`10^{-32}`$, assuming the rates only fall outward; `LIBURN2` skips such points instead. The last loop, over the region left by a retreating zone, leaves in the same way here ([line 523](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L523)) and in `LIBURN2` ([liburn2.f, line 334](https://github.com/yreclab/yrec/blob/9568e13/src/liburn2.f#L334)), so the choice reaches all three loops. The rates go as $`X`$ ([lirate88.f, line 67](https://github.com/yreclab/yrec/blob/9568e13/src/lirate88.f#L67)), so once the center has no hydrogen, the loop ends at its first point, and nothing burns in the radiative interior. YREC's models lose nothing by it, since that interior has no Li or Be left; but mixing that carries Li below the convection zone on the red giant branch, added to a model, finds it unburned there. Which is meant?

    > **Question** ([lines 93–94](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L93-L94); [line 197](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L197); [lines 232–246](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L232-L246); [lines 280–284](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L280-L284)). **Hard-coded values.** The destruction temperature $`\log T = 7`$, the cut $`\lambda h \ge 30`$, the floor $`10^{-24}`$, the substep counts and the tolerances $`10^{-6}`$ are fixed in the code. Are they meant to stay fixed, or should any be a namelist setting (a run with tolerances ten times smaller would show whether the results depend on them)?
3. **Convection zone.** The zone's starting abundance is the mass-weighted mean over the zone at the start (or at the end, if the zone deepened). Its rate is the mass-weighted mean $`\bar\lambda = \sum\lambda_i\Delta m_i/\sum\Delta m_i`$ at the start (or the previous step's end value, `BLI6OLD`…, when the flag `LBLIOLD` is set) and at the end, the bottom point's mass and rate adjusted for the offset $`f_x`$. The same substepping and extrapolation as in step 2 follow. With accretion (`LMDOT`, `DMDT0` > 0), accreted material of composition `COMPACC` is added at each substep, assumed to burn for half a substep on arrival, and mixed in by mass with the factor `FMASSACC`. All points from the shallower of the two bases (`MAXJ`) to the surface get the result, and the end rates are stored for the next step with `LBLIOLD` set. The flag is cleared by [main.f](main.f.md#file-level) at each kind card, by `LIBURN` when the whole zone is below the burning threshold (the zone is skipped), and by [`LIBURN2`](liburn2.f.md#liburn2), which always computes its start rates. The adjusted rates of the bottom point stay in `NEWRAT_MOD` (only its mass is restored).
4. **Region left by a retreating zone** (points `JENV0`..`JENV`$`-1`$, between the old and the new base): each is burned once with a rate weighted geometrically between its own end-of-step rate and the zone's start rate,
   
   $$\displaystyle x \leftarrow x\\,\exp\\!\left(-\Delta t\\,\lambda\_\mathrm{rad}^{\\,f}\\,\bar\lambda\_0^{\\,1-f}\right),\qquad f = \frac{m - m\_\mathrm{beg}}{m\_\mathrm{beg} - m\_\mathrm{end}},$$
   
   with $`m`$ = `HS1` (the mass inside the point, in $`\mathrm{g}`$), and $`m_\mathrm{beg}`$, $`m_\mathrm{end}`$ the masses at the old and the new base (`HSBEG`, `HSEND`; midpoints between the base point and the one below). The comment says that a point a fraction $`f`$ of the way (in mass) from the old base to the new one spent the fraction $`f`$ of the step in the zone, so $`f`$ should lie between 0 and 1; as written, $`f`$ is negative (bug 1 below).

**Design.** With accretion it prints a line to the terminal (`WRITE(*,913)`) at every level of the extrapolation.

## Bugs, by priority

1. **(changes results, small)** **The sign of `FRAD`.** ([lines 509–528](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L509-L528)) For the points left by a retreating zone (`JENV` > `JENV0`), `DMASS = HSBEG - HSEND` is negative, since `HS1` grows outward, while `HS1(I) - HSBEG` is positive, so `FRAD` lies between −1 and 0. The rate $`\lambda_\mathrm{rad}^{f}\bar\lambda_0^{1-f}`$ then extrapolates beyond the zone's rate instead of interpolating between the two rates. Even with the sign corrected, the code gives the radiative rate the weight $`f`$, while the comment (lines 509–512) says that a point the fraction $`f`$ of the way from the old base to the new one spent the fraction $`f`$ of the step in the zone, which calls for the weight $`f`$ on the zone's rate: A point at the old base ($`f`$ = 0) left the zone at once. What follows: The light elements in the region a retreating zone leaves are burned at a rate up to $`\bar\lambda_0^2/\lambda_\mathrm{rad}`$, outside the range of the two rates. Only with `LEXCOM` (off by default), on steps where the zone retreats.

    **A possible fix:**

    ```diff
    --- a/src/liburn.f
    +++ b/src/liburn.f
    @@ -516,16 +516,20 @@
              HSBEG = 0.0D0
           ENDIF
           HSEND = 0.5D0*(HS1(JENV)+HS1(JENV-1))
    -      DMASS = HSBEG - HSEND
    +C 11/09/26 KC via Claude
    +C code changed to make FRAD the fraction of the step spent in the CZ,
    +C between 0 at the old base and 1 at the new one, as the comment above
    +C says, and to give it the weight of the convective rate.
    +      DMASS = HSEND - HSBEG
           DO 140 I = JENV0,JENV-1
     C MHP 9/91 CHANGE TO AVOID DIVISION BY ZERO.
     C SKIP IF SHELL TEMPERATURE DROPS BELOW BURNING THRESHOLD.
              IF(RBE9(I).LE.1.0D-32)GOTO 145
              FRAD = (HS1(I)-HSBEG)/DMASS
    -C USE FRAD*RADIATIVE RATE AND (1-FRAD)*CONVECTIVE RATE.
    -         DLI6 = DELTS*EXP(FRAD*LOG(RLI6(I))+(1.0D0-FRAD)*BLI60)
    -         DLI7 = DELTS*EXP(FRAD*LOG(RLI7(I))+(1.0D0-FRAD)*BLI70)
    -         DBE9 = DELTS*EXP(FRAD*LOG(RBE9(I))+(1.0D0-FRAD)*BBE90)
    +C USE FRAD*CONVECTIVE RATE AND (1-FRAD)*RADIATIVE RATE.
    +         DLI6 = DELTS*EXP((1.0D0-FRAD)*LOG(RLI6(I))+FRAD*BLI60)
    +         DLI7 = DELTS*EXP((1.0D0-FRAD)*LOG(RLI7(I))+FRAD*BLI70)
    +         DBE9 = DELTS*EXP((1.0D0-FRAD)*LOG(RBE9(I))+FRAD*BBE90)
     C***REMEMBER TO ADD FAILSAFES FOR LARGE DEPLETION***
     C KC 2025-05-31 PREVENT FLOATING POINT EXCEPTION
     C          HCOMP(13,I) = HCOMP(13,I)/EXP(DLI6)
    ```

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Of 34 runs (26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones), 23 had steps where the zone retreated, and on every one `FRAD` lay between $`-0.989`$ and $`-0.0007`$, outside 0 to 1, as read: up to 11,399 points in `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`, 1,973 in `testsuite/Test_solarM22M_difkur`, and fewer in the solar, low-mass, rotating, and helium-burning cases. With the fix, `testsuite/Test_solarM22M_difkur` keeps its 1,702 models and $`4.568\,\mathrm{Gyr}`$, and its track's $`\log L`$, $`\log T_\mathrm{eff}`$, $`\log T_c`$, and central $`X`$ and $`Y`$ are unchanged, where a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$) moves $`\log L`$ by up to $`0.000167\,\mathrm{dex}`$; its `.track` file differs within 2%, and its `.short` and `.store` files beyond 2%; `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` is identical in all three files. The track comparison covers only $`\log L`$, $`\log T_\mathrm{eff}`$, $`\log T_c`$, and central $`X`$ and $`Y`$, and the light elements, which this fix changes, were compared on Dec 22, 2026, at 9568e13, in runs with this fix alone. In `testsuite/Test_solarM22M_difkur`, the surface $`^7\mathrm{Li}`$ at the end changes by a relative $`2.5\times10^{-5}`$, against at most $`7.9\times10^{-6}`$ for the null change; in the giant-branch case (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), with the most retreating steps (11,399), by $`7.9\times10^{-5}`$, against $`3.3\times10^{-4}`$; and in `testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2` by less than $`10^{-8}`$. The other columns compared are unchanged in all three. Intent: The comment above (lines 509–512) describes the opposite weighting. `LIBURN2` has the same lines ([liburn2.f, suspected bug 1](liburn2.f.md#b1)).

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). In `testsuite/Test_solarGS98_difrotmixper18p4d1p0`, the fix changes the surface $`^7\mathrm{Li}`$ at 4.568 Gyr by 0.78%, against at most 0.17% at any age in four null changes, and nothing else but the $`^6\mathrm{Li}`$ left and, within the noise, $`^9\mathrm{Be}`$: a real effect, but a small one, on lithium alone. The track is identical in 6 of the ten, and the change stays within three times that of the null changes in `testsuite/Test_solarM22M_difkur`, `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`, and `testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2`.

2. **(changes results, small)** **Points newly in a deepened zone are not burned.** ([lines 191–193](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L191-L193); [lines 373–379](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L373-L379); [lines 496–500](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L496-L500)) When the zone deepens (`JENV` < `JENV0`), its starting abundance is the mean over the end-of-step zone, `JENV` to `M`, which includes the points `JENV` to `JENV0`$`-1`$; but the result is written only from `MAXJ` = `JENV0` outward, and the radiative loop stops below `JENV`. Those points keep their abundances from before the step, so the zone is left with an unburned bottom and a burned top until it is next mixed (at the latest by [MIXCZ](https://github.com/yreclab/yrec/blob/9568e13/src/mixcz.f#L3-L248), which main.f calls once the next step's structure has converged, [main.f, line 1027](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1027)), and the burning of their mass over this step is lost. Only with `LEXCOM` (off by default), on steps where the zone deepens.

    **A possible fix:**

    ```diff
    --- a/src/liburn.f
    +++ b/src/liburn.f
    @@ -493,7 +493,10 @@
           IF(FLI7.LT.1.0D-24)FLI7=0.0D0
           FBE9 = YEXT(3)
           IF(FBE9.LT.1.0D-24)FBE9=0.0D0
    -      DO 130 I = MAXJ,M
    +C 11/09/26 KC via Claude
    +C code changed to give the burned abundances to the whole zone at the
    +C end of the step, including points that joined it as it deepened.
    +      DO 130 I = JENV,M
              HCOMP(13,I) = FLI6
              HCOMP(14,I) = FLI7
              HCOMP(15,I) = FBE9
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The zone deepened in 23 of the 34 runs, up to 485 steps (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), 359 in the $`1\,M_\odot`$ helium-burning case run with the AAG21 table, and 154 in `testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2`, so the points that had just joined the zone were left unburned. With the fix, that rotating $`3\,M_\odot`$ case keeps its 1,853 models and $`0.439709\,\mathrm{Gyr}`$, and its track's $`\log L`$, $`\log T_\mathrm{eff}`$, $`\log T_c`$, and central $`X`$ and $`Y`$ are unchanged, where a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$) moves $`\log L`$ by up to $`0.00758\,\mathrm{dex}`$; its `.track`, `.short`, and `.store` files change within 2%; `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` is identical. The light elements were compared on Dec 22, 2026, at 9568e13, in runs with this fix alone. In the giant-branch case (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), where the zone deepens most, the surface $`^7\mathrm{Li}`$ after the first dredge-up changes by 1.1%, against at most 0.058% in four null changes at the end of the run, and $`^9\mathrm{Be}`$ by a relative $`3.3\times10^{-5}`$, against $`2.1\times10^{-5}`$; in `testsuite/Test_solarM22M_difkur`, $`^7\mathrm{Li}`$ changes by $`4.4\times10^{-6}`$, within the noise, and in the rotating $`3\,M_\odot`$ case by nothing. The star itself is unchanged in all three: a real effect, but a small one, on lithium alone. `LIBURN2` has the same lines ([liburn2.f, suspected bug 2](liburn2.f.md#b2)).

3. **(never occurred)** **$`^9\mathrm{Be}`$ is not guarded against overflow.** ([lines 529–538](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L529-L538)) In the last loop, $`^6\mathrm{Li}`$ and $`^7\mathrm{Li}`$ go through `SAFEDIVEXP`, but $`^9\mathrm{Be}`$ is still divided by `EXP(DBE9)`, and the comment "remember to add failsafes for large depletion" remains. For `DBE9` above 709.78, `EXP` overflows: In the default build the quotient is then 0, the intended result; in the development build, with `-ffpe-trap=overflow` (`GNU_DEV_FFLAGS`, `src/Makefile` line 61), the run stops. Since $`^9\mathrm{Be}`$ burns at higher temperatures than $`^6\mathrm{Li}`$ and $`^7\mathrm{Li}`$, its exponent is probably the smallest of the three, so this needs a point where the lithium exponents are larger still. Only with `LEXCOM` (off by default).

    **A possible fix:**

    ```diff
    --- a/src/liburn.f
    +++ b/src/liburn.f
    @@ -534,7 +534,9 @@
     C          HCOMP(14,I) = HCOMP(14,I)/EXP(DLI7)
              CALL SAFEDIVEXP(HCOMP(14,I),DLI7)
              IF(HCOMP(14,I).LT.1.0D-24)HCOMP(14,I)=0.0D0
    -         HCOMP(15,I) = HCOMP(15,I)/EXP(DBE9)
    +C 11/09/26 KC via Claude
    +C code changed to guard Be9 as Li6 and Li7 are.
    +         CALL SAFEDIVEXP(HCOMP(15,I),DBE9)
              IF(HCOMP(15,I).LT.1.0D-24)HCOMP(15,I)=0.0D0
       140 CONTINUE
       145 CONTINUE
    ```

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The division ran in 23 of the 34 runs, up to 11,399 times (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), with `DBE9` from about $`2\times10^{-24}`$ to 201, far below 709.78, so `EXP` never overflowed. It needs a retreating zone that leaves points hot enough to burn $`^9\mathrm{Be}`$ by more than $`e^{709}`$ in one step, which no case gives.

4. **(harmless in the runs)** **The bottom point's rates are left adjusted.** ([lines 334–343](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L334-L343); [lines 371–372](https://github.com/yreclab/yrec/blob/9568e13/src/liburn.f#L371-L372)) The comment says the rate and mass of the bottom point are adjusted for the offset $`f_x`$; afterwards only `HS2(JENV)` is restored, and `RLI6`, `RLI7`, `RBE9` at `JENV` keep the adjusted values in `NEWRAT_MOD`. In main.f nothing reads them before `LIRATE88` recomputes both sets at the next step; but [`GETW`](getw.f.md#getw) copies them into the start rates `OLDRAT_MOD` for the next substep ([getw.f, lines 421–425](https://github.com/yreclab/yrec/blob/9568e13/src/getw.f#L421-L425)), where a later mean start rate (loop 68, when `LBLIOLD` is false) weights the adjusted rate with the unadjusted mass. Correct for main.f, fragile for `GETW`.

    **A possible fix:**

    ```diff
    --- a/src/liburn.f
    +++ b/src/liburn.f
    @@ -53,6 +53,7 @@
          *       FM,FM0,FRAC,FRAD,FX,HCOMP,HR,HS1,HS2,HS2SAV,HSAV,HSBEG,
          *       HSEND,HT,R,RATBE9,RATLI6,RATLI7,RBASE,ROS,TBE9,TLI6,TLI7,
          *       XEST,YERR,YEST,YEXT,YTOL
    +      REAL*8 RBE9SV,RLI6SV,RLI7SV
           INTEGER I,J,JENV,JENV0,JNENV,JNENV0,K,K2,M,MAXJ,MINJ,NSTEPE
           LOGICAL*4 LDOACC,LDONE
     
    @@ -334,7 +335,12 @@
     C USE THE LOCATION OF THE TRUE EDGE OF THE CONVECTION ZONE (FX, FOUND AT
     C BEGINNING OF SR) TO ADJUST THE BURNING RATE AND MASS OF THE BOTTOM POINT
     C SUCH THAT IT INCLUDES THE ENTIRE C.Z.
    +C 11/09/26 KC via Claude
    +C code changed to restore the bottom point's rates with its mass.
           HS2SAV = HS2(JENV)
    +      RLI6SV = RLI6(JENV)
    +      RLI7SV = RLI7(JENV)
    +      RBE9SV = RBE9(JENV)
           IF(JENV.GT.1.AND.JENV.LT.M)THEN
              HS2(JENV) = HS2(JENV)+FX*(HS1(JENV)-HS1(JENV-1))
              RLI6(JENV) = RLI6(JENV)+0.5D0*FX*(RLI6(JENV-1)-RLI6(JENV))
    @@ -368,8 +374,11 @@
           BLI6 = LOG(BLI6/FM)
           BLI7 = LOG(BLI7/FM)
           BBE9 = LOG(BBE9/FM)
    -C RESTORE ORIGINAL MASS TO BASE OF C.Z.
    +C RESTORE ORIGINAL MASS AND RATES TO BASE OF C.Z.
           HS2(JENV) = HS2SAV
    +      RLI6(JENV) = RLI6SV
    +      RLI7(JENV) = RLI7SV
    +      RBE9(JENV) = RBE9SV
     C FOR THE STARTING ABUNDANCE, USE THE MIXED ABUNDANCE FOR THE
     C DEEPER CZ.
           IF(JENV.LT.JENV0)THEN
    ```

    with `RLI6SV`, `RLI7SV`, `RBE9SV` added to the `REAL*8` declarations.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The adjusted rates were left at the bottom point in 24 of the 34 runs (offsets `FX` from $`-0.4997`$ to 0.5), up to 7,145 times (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), and 2,251 times in the rotating `testsuite/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS`, where GETW copies them into the start rates. With the fix, that rotating case keeps an identical track and `.store` file (763 models, $`22.3501\,\mathrm{Gyr}`$), where a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$) moves $`\log L`$ by up to $`0.00014\,\mathrm{dex}`$; `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` is identical too. Fragile code, with no effect today.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

### LIBURN

Light-element burning with substeps and extrapolation, radiative and convective parts (above).

### SAFEDIVEXP

KC's guard (2025-05-31): replaces $`x`$ by $`x/e^{a}`$ when $`a \lt{} 709.78`$ (the largest argument for which $`e^a`$ fits in double precision), and by 0 otherwise.
