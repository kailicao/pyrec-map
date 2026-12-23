## Explanation

**Purpose.** `MDOT` applies a mass change (loss or accretion) to the model over a step: it limits the step so that not too much mass changes, removes mass from the surface convection zone or adds it at the surface, rescales the mass coordinates, the total mass and the shell masses, removes angular momentum with lost mass, and for accretion mixes the accreted composition into the convection zone. Sign convention: `DMDT` > 0 is a mass gain.

**How it fits.**
- **Who calls it:** only [`MASSLOSS`](massloss.f.md#massloss), when `LMDOT` is true.
- **Inputs and outputs (arguments):** `DELTS` (s, may be shortened), the model (`HCOMP`, `HD`, `HJM`, `HP`, `HR`, `HS`, `HS1`, `HS2`, `HT`, `OMEGA`, `M`, `JENV`), `HSTOT` and `SMASS` (updated), `DMDT` ($`M_\odot/\mathrm{yr}`$), `RTOT`, `SUMDM` (the convection zone's mass, from `MASSLOSS`); `EACC`, `ETHAV` and `RMU` have no effect (unused?; see step 4); outputs `LNEW` (= true: recompute the surface boundary condition) and `SENVOLD` (the old `HS(M)` $`-`$ `HSTOT`, for [`GETNEWENV`](getnewenv.f.md#getnewenv)).
- **Modules:** [`NMLPAR_MOD`](nmlpar_mod.f.md), the namelist variables (`FCZDMDT`, `FTOTDMDT`, `COMPACC`, `LMDOT`, `TDISK`, `LDISK`, `LROT`, `WALPCZ`, `LSOLWIND`); [`MASSCHG2_MOD`](masschg2_mod.f.md) (`SCEN`, `SMASS0`, `DLOGP`, `DLOGT`; with `MASSLOSS` and [`COEFFT`](coefft.f.md#coefft), which adds `DLOGT`, `DLOGP` to $`\log T`$, $`\log P`$ at and above `JENV` in its entropy terms when `LMDOT` and `DMDT0` > 0); [`DISK_MOD`](disk_mod.f.md) (the age `SAGE`, for the disk lifetime); [`COMP_MOD`](comp_mod.f.md) (`STOTAL`, `SENV`); [`DEUTER_MOD`](deuter_mod.f.md) (`FMASSACC`, read by [`LIBURN`](liburn.f.md#liburn), [`DBURN`](dburn.f.md#dburn) and [`DBURNM`](dburnm.f.md#dburnm)); [`CONSTANTS_MOD`](constants_mod.f.md); `JSON` from [`DIMENSIONS_MOD`](dimensions_mod.f.md). The solar-wind parameters `DMSUN`, `DMWSUN`, `DMWMAX` (formerly COMMON `MASSCHG3`) are now locals set to zero by DATA.

**The method.** Two masses of the convection zone appear: $`M_\mathrm{cz}`$ = `DMCZ` = `HS1(M)` $`-`$ `HS1(JENV)` (or `HS1(M)` if `JENV` = 1), and $`M'_\mathrm{cz}`$ = `DMCZT` = `SUMDM`.
1. Optionally (`LSOLWIND` with rotation, and only if `DMWSUN` > 0) $`\dot M = \dot M_\odot\,\min\big((\Omega/\Omega_\odot)^2, (\Omega_\mathrm{max}/\Omega_\odot)^2\big)`$, with $`\dot M_\odot`$ = `DMSUN`, $`\Omega_\odot`$ = `DMWSUN`, $`\Omega_\mathrm{max}`$ = `DMWMAX`. Since these three are zero, the branch is inert; the guard on `DMWSUN` keeps it from dividing by zero now that `LSOLWIND` reaches this routine from the namelist.
2. Rate in $`\mathrm{g/s}`$: $`|\dot M|\,M_\odot/\mathrm{yr}`$. Step limits: $`\Delta t \le f_\mathrm{tot}M/|\dot M|`$, $`\Delta t \le f_\mathrm{cz}\,M_\mathrm{cz}/|\dot M|`$ ($`f_\mathrm{tot}`$ = `FTOTDMDT`, $`f_\mathrm{cz}`$ = `FCZDMDT`; a zero rate sets neither), and at most half the mass outside the fitting point, $`\tfrac12(10^{\texttt{HSTOT}} - 10^{\texttt{HS(M)}})/|\dot M|`$. The comment speaks of adding mass, but this limit applies to loss as well. With a disk (`LDISK`) and accretion, the step ends at the disk's lifetime `TDISK` ($`\mathrm{Gyr}`$), and `LMDOT` is then turned off (bug 1). A model without a surface convection zone (`JENV` = `M`) stops the run, with a message.
3. $`\Delta M = \dot M\,\Delta t`$ (g).
4. **Accretion** ($`\Delta M \gt{} 0`$):
   - the new mean thermal energy $`\bar e = (e_\mathrm{acc}\Delta M + \bar e_\mathrm{th}M'_\mathrm{cz})/(\Delta M + M'_\mathrm{cz})`$ and `FAC` = $`\log_{10}(\bar e/\bar e_\mathrm{th})`$ are computed but not used (their use is commented out);
   - `RMU` = $`P\beta/(\rho T)`$ (the gas constant over $`\mu`$) is recomputed at `JENV`, and a scale factor $`\Delta\ln E = (\Delta M/M_\mathrm{cz})\,s_\mathrm{cen}/(\mathcal{R}/\mu)`$, with $`s_\mathrm{cen}`$ = `SCEN`, gives $`\Delta\log r = \tfrac23\Delta\ln E/\ln 10`$, $`\Delta\log T = -\Delta\log r`$, $`\Delta\log P = -4\Delta\log r`$ (homologous expansion of the envelope: $`P \propto r^{-4}`$, $`T \propto r^{-1}`$ at fixed $`m`$; the mass term `DLNM` is set to zero);
   - if `JENV` = 1 (fully convective), $`\log r`$, $`\log P`$, $`\log T`$ of every point change by these amounts; otherwise only $`P`$ and $`T`$ at `JENV`, and the radii above it are stretched about $`r_\mathrm{b} = r_\mathrm{JENV}`$: $`r \leftarrow r_\mathrm{b} + 10^{\Delta\log r}(r - r_\mathrm{b})`$.
   
   `MASSLOSS` sets `SCEN` = 0, so these changes are zero in practice: The code is kept for later work, as part of the experimental mass-loss section, "not finished," not "dead" (settled from `KNOWN_ISSUES.md`, issue 12, Nov 9, 2026).

    > **Question** ([lines 180–181](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L180-L181)). **The form of the expansion.** A commented-out line scaled the expansion by `SACC - SCEN`, the entropy of the accreted matter relative to the envelope's; the active one by `SCEN` alone. An expansion scaled by `SCEN` alone depends on the units, since the entropy is defined only up to an additive constant (it contains $`\ln T`$ and $`\ln\rho`$ in cgs). When the code is revived, is `SACC - SCEN` the intended form?

5. **Angular momentum** (rotation, loss): the lost matter carries the surface's specific angular momentum, $`\Delta J = \tfrac23 R^2\,\Omega_s\,\Delta M`$ (solid-body zone, `WALPCZ` $`\ge 0`$), or $`j_s\Delta M`$ (`WALPCZ` $`\le -2`$), or the same with $`\Omega_s = \Omega_M (R/r_M)^{\texttt{WALPCZ}}`$, the law $`\Omega \propto r^{\texttt{WALPCZ}}`$ that [`WCZIMP`](wczimp.f.md#wczimp) imposes; the zone's new angular momentum is $`J_\mathrm{cz}+\Delta J`$, with $`J_\mathrm{cz} = \sum`$ `HJM` $`\cdot`$ `HS2` from `JENV` to `M`. Its specific angular momentum `HJM` is scaled after step 7, once the new shell masses are known, by $`(J_\mathrm{cz}+\Delta J)/\sum`$ `HJM` $`\cdot`$ `HS2`, so that the zone holds exactly $`J_\mathrm{cz}+\Delta J`$.

    > **Question** ([line 213](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L213); [line 287](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L287)). **Angular momentum of accreted matter.** For accretion `HJM` is not changed while `HS2(M)` grows, so the accreted matter implicitly takes the outer point's specific angular momentum. Is that intended?

6. **Mass coordinates** (loss): points in the zone are compressed toward its base, $`m_i \leftarrow m_\mathrm{b} + \frac{M_\mathrm{cz}+\Delta M}{M_\mathrm{cz}}(m_i - m_\mathrm{b})`$; in a fully convective star (`JENV` = 1), toward the center, $`m_i \leftarrow \frac{M_\mathrm{cz}+\Delta M}{M_\mathrm{cz}}\,m_i`$ for every point, consistent with $`M_\mathrm{cz}`$ = `HS1(M)` there. For accretion `HS1` is not changed: the gain goes to the outermost shell.

    > **Question** ([lines 247–265](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L247-L265); [line 287](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L287)). **All accreted mass in the last shell.** For accretion `HS1` is unchanged and the gain goes to `HS2(M)`, which over many steps grows unless rezoning redistributes it. The main program calls [HPOINT](hpoint.f.md#hpoint) after every step (except in helium-flash runs, `LKUTHE`). Does its criterion split a growing outermost shell, so that the surface resolution survives long accretion?

7. New total mass (`SMASS`, `SMASS0`, `HSTOT`, `STOTAL`), shell masses `HS2` from `JENV` to `M` $`-1`$ as half the distance between neighbours (for `JENV` = 1, `HS2(1)` = (`HS1(1)` + `HS1(2)`)/2, the innermost shell running from the center), `HS2(M)` = $`10^{\texttt{HSTOT}} -`$ (`HS1(M)` + `HS1(M−1)`)/2, and `SENV`.
8. **Accretion:** elements 1–11 of the zone are mixed with the accreted composition `COMPACC`, $`\bar x = \big(\sum_j x_j\,\Delta m_j + x_\mathrm{acc}\Delta M\big)/\big(\sum_j \Delta m_j+\Delta M\big)`$, summed over the zone's shells `JENV` to `M` with their masses before the accretion ($`\Delta m_j`$ = `HS2(J)`, less $`\Delta M`$ for `HS2(M)`), so that every species is conserved; `FMASSACC` = $`\Delta M`$.

**Design.** Several unconditional `WRITE(*,…)` lines report the step reduction, the angular momentum and the mass change.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) lists `LMDOT`, "experimental mass-loss module," and `LSOLWIND`, mass loss scaled to the solar wind, "not implemented," among the experimental options.

## Bugs, by priority

1. **(changes results, large)** **Accretion past the disk's lifetime gives a negative step.** ([lines 153–164](https://github.com/yreclab/yrec/blob/9568e13/src/mdot.f#L153-L164); [main.f, line 1031](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1031)) With `LDISK` and accretion, `TEST = SAGE + 1.0d-9*DELTS/CSECYR` is the age at the end of the step, and when it exceeds `TDISK` the step is cut to `DELTS = (TDISK-SAGE)*1.0D9*CSECYR`. If `SAGE` already exceeds `TDISK`, this is negative: `DELM` = `DMDT*CMSUN*DELTS/CSECYR` is then negative, so the accretion is applied as a loss, and the main program goes on with a negative step (what it then does was not traced). The main program sets `SAGE = DAGE` only after the step's call to MASSLOSS ([main.f, line 1031](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1031)), so in the first step `SAGE` is unset (0 with zero-initialized storage), and from the second step on it is the model's age: a run that starts from a model older than `TDISK` reaches this. Only with `LMDOT`, `LDISK` (both off by default), and `DMDT0` > 0.

    **A possible fix** (two parts: MDOT adds nothing, and MASSLOSS then leaves the fitting point as it is):

    ```diff
    --- a/src/mdot.f
    +++ b/src/mdot.f
    @@ -153,7 +153,13 @@
     C mhp 8/10 turn mass loss off when disk exhausted only when dm /dt > 0, e.g. accretion
           IF(LDISK .AND. DMDT.GT.0.0D0)THEN
              TEST = SAGE + 1.0d-9*DELTS/CSECYR
    -         IF(TEST.GT.TDISK)THEN
    +C 11/09/26 KC via Claude
    +C code changed to stop accreting, without a negative step, when the
    +C disk is already gone at the start of the step.
    +         IF(SAGE.GE.TDISK)THEN
    +            DMDT = 0.0D0
    +            LDONE = .TRUE.
    +         ELSE IF(TEST.GT.TDISK)THEN
                 DELTS = (TDISK-SAGE)*1.0D9*CSECYR
                 LDONE = .TRUE.
              ELSE
    --- a/src/massloss.f
    +++ b/src/massloss.f
    @@ -244,6 +244,10 @@
           IF(LDOMDOT)CALL MDOT(DELTS,HCOMP,HD,HJM,HP,HR,HS,HS1,HS2,
          *          HSTOT,HT,JENV,LNEW,M,OMEGA,RMU,RTOT,SMASS,DMDT,
          *          EACC,ETHAV,SUMDM,SENVOLD)
    +C 12/22/26 KC via Claude
    +C code changed to leave the fitting point as it is when MDOT added no mass
    +C (the disk already gone at the start of the step).
    +      IF(DMDT.EQ.0.0D0)LNEWFIT = .FALSE.
      9999 CONTINUE
           RETURN
           END
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached: No run had `LMDOT` with `LDISK` and accretion; the two made-up Reimers runs (`reimers-rgb` and `reimers-3msun`) lose mass, so they skip this test. The fix was not run. What would reach it: `LMDOT`, `LDISK`, and `DMDT0` > 0, from a starting model older than `TDISK`. Intent: The comment above the test, "turn mass loss off when disk exhausted only when dm /dt > 0, e.g. accretion," means to end the accretion, not to reverse it.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LMDOT` and `LDISK` on, `DMDT0` = $`10^{-9}`$, and `TDISK` = $`10^{-6}\,\mathrm{Gyr}`$ in `testsuite/Test_solarGS98_base` (made-up case [`mdot-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/mdot-1.html)), the first evolved step adds $`2.4\times10^{-7}\,M_\odot`$; the second finds the disk gone, takes $`1.4\times10^{-5}\,M_\odot`$ away instead, and sets the age back from $`1.5\times10^{4}\,\mathrm{yr}`$ to about 1,000. Accretion is off from then on. The fix as first written here (mdot.f's part alone) stops the run: MASSLOSS has already set `LNEWFIT`, and with no mass added GETNEWENV adds a shell at the old fitting point, after which BSSTEP's step underflows. With massloss.f's part as well the star keeps its mass and age, and at the same age $`\log L`$ differs from the unfixed run's by up to $`0.09\,\mathrm{dex}`$. The runs gain mass, so they hold the fix of `getnewenv.f` [suspected bug 3](getnewenv.f.md#b3), without which no such run goes on.

### MDOT

Step limit, mass removal or addition, angular-momentum loss, and mixing of accreted matter (above).
