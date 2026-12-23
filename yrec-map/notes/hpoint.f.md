## Explanation

**Purpose.** `HPOINT` rezones the model: at the start of each step it chooses a new set of mass points so that the jumps between neighbours in mass, luminosity, pressure, $`X`$ and $`Z`$ stay below user limits, keeps real discontinuities (convection-zone edges, composition jumps) as fixed points, and interpolates every model variable to the new points. It also adds or removes outer points when the outermost point drifts out of the allowed envelope temperature range, and recomputes the shell masses and, for rotating models, the rotation quantities.

**How it fits.**
- **Who calls it:** the main program, [main.f](main.f.md#file-level), once per evolutionary step.
- **Inputs (arguments, changed in place):** the model (`HS` = $`\log m`$, `HP`, `HT`, `HR`, `HL`, `HD`, `HCOMP`, `LC`, `M`), `HSTOT` ($`\log M_*`$), the envelope-fitting values `PS`, `RS`, `ESTORE`, `ISTORE`, the indices `JCORE`, `JENV` (edges of the convective core and envelope), `JXBEG` (H-shell base), `LSHELL`, the model number `MODEL`, the rotation arrays (`OMEGA`, `ETA2`, `R0`, `HI`, `HJM`, `HKEROT`, `FP`, `FT`, `HG`, `QIW`), the totals `SJTOT`, `SKEROT`, `TEFFL`, and `CMIXL` (the run's mixing-length parameter, which main.f sets from `CMIXLA(NK)`; passed on to `PHYSIC`).
- **Outputs:** the rezoned model; `HS1` (mass at each point) and `HS2` (mass of each shell); `LRESET` (true when outer points were added or removed); and in modules, the previous model on the new grid for the next step.
- **Calls:** [`SPLINC`](splinc.f.md#splinc) and [`SPLINTD2`](splintd2.f.md#splintd2) (splines to place the points), [`OSPLIN`](https://github.com/yreclab/yrec/blob/9568e13/src/osplin.f#L12-L50) (an "oscillatory" spline for interpolating the variables); for rotation [`OVROT`](https://github.com/yreclab/yrec/blob/9568e13/src/ovrot.f#L2-L37), [`MOMI`](https://github.com/yreclab/yrec/blob/9568e13/src/momi.f#L3-L92), [`GETROT`](getrot.f.md#getrot), [`FPFT`](fpft.f.md#fpft); [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191) (the physics at the new points); [`SURFOPAC`](surfopac.f.md#surfopac) (a new surface opacity table when surface $`X`$ changed).
- **Modules, the main ones:** [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279) (the namelist parameters: `HPTTOL(1..12)`, the zoning limits, from [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500); `TENV0`, `TENV1`; `LEXCOM`, whether light elements 12–15 are followed; `LROT`; the overshoot settings `LOVSTE`, `ALPHAE`; the debug output `LDEBUG`, `NPOINT`); [`OLDMOD_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/oldmod_mod.f#L19-L43) (after the rezoning, `HSS`, `HPO`, `HTO`, `HRO`, `HLO`, `HDO` and `HCOMPP` hold the start-of-step model on the new grid, and `TEFFLO`, `HLSURO` the start-of-step $`T_\mathrm{eff}`$ and surface luminosity, saved before the rezoning; read by [`KEMCOM`](kemcom.f.md#kemcom), [`LIBURN`](liburn.f.md#liburn), [`LIRATE88`](lirate88.f.md#lirate88), [`CRRECT`](crrect.f.md#crrect) and others); [`ENTROP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/entrop_mod.f#L19-L33) (the previous step's rates of change of $`\log T`$, $`\log P`$, $`\ln L`$, $`\log r`$, which main.f uses for its first guess of the new structure; shared with main.f only); [`DEUTER_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/deuter_mod.f#L19-L33) (`DRATE0`); [`OLDROT_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/oldrot_mod.f#L19-L35), [`OLDROT2_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/oldrot2_mod.f#L19-L38), [`OLDPHY_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/oldphy_mod.f#L19-L41), [`DWMAX_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/dwmax_mod.f#L19-L31) (rotation and the physics at the start of the step, for the angular-momentum transport in [`GETW`](getw.f.md#getw) and [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523)); [`SCRTCH_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/scrtch_mod.f#L19-L39), [`TEMP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/temp_mod.f#L19-L34) (the physics just computed by `PHYSIC`); [`COMP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/comp_mod.f#L19-L34) (`XNEW`, `ZNEW`, `SENV`); [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/constants_mod.f#L37-L75); [`IOUNITS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/iounits_mod.f#L19-L54) (`ISHORT`, `IOWR`, `IDEBUG`); `JSON` from [`DIMENSIONS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/dimensions_mod.f#L38-L44); 14 modules in all.

**The method.**
1. **Outer boundary.** If $`\log T`$ at the outermost point is below `TENV0`, drop the outer points down to the first one hotter than `TENV0` (and put the dropped mass into the envelope, `SENV`). If it is above `TENV1`, add one point from the stored envelope integration: $`\Delta\log P`$ from `ESTORE`, $`\Delta\log T = 0.25\,\Delta\log P`$, $`\Delta\log r`$ from `ESTORE`, the same $`L`$ and composition, and $`\log\rho = \log P - \log T - 8`$.

    > **Question** ([lines 173–184](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L173-L184); [envint.f, lines 812–819](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L812-L819)). **The added outer point.** $`\Delta\log T = 0.25\,\Delta\log P`$ and $`\log\rho = \log P - \log T - 8`$ are rough, hard-coded guesses, while `ESTORE(2)` holds $`\log T`$ at the stored envelope point. Are they only starting values for the next Henyey iteration, and would `ESTORE(2)` give a better one?

    > **Question** ([lines 152–190](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L152-L190); [nmlpar_mod.f, lines 184–185](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L184-L185)). **`TENV0`, `TENV1`: stop or adjust?** The documentation says the code stops when the envelope's temperature is outside $`[`$`TENV0`, `TENV1`$`]`$; `HPOINT` instead drops the outer points cooler than `TENV0` (stopping only if the whole model is cooler) and adds one point from the stored envelope when the outermost point is hotter than `TENV1`. With the default `TENV1` = 9.0, a point is added only if the outermost point is hotter than $`10^9\,\mathrm{K}`$. Is the documentation describing an older behavior?

2. **Fixed points.** Flag the edge of the convective core, the base of the convective envelope, the base of the H shell, every point where $`|\Delta X|`$ > `HPTTOL(3)`, $`|\Delta Z|`$ > `HPTTOL(4)`, or (rotating models) $`|\Delta\log\Omega|`$ > `HPTTOL(12)`, the base of envelope overshoot and the base of a finely zoned region around the envelope's base (`HPTTOL(7)` in $`\log P`$). At most 100 flags; sort them and remove duplicates.

    > **Question** ([lines 194–232](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L194-L232); [lines 247–293](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L247-L293)). **Flags beyond 100.** The convection-zone edges and the H-shell base are flagged first, but when the composition and $`\Omega`$ tests reach 100 flags, the code jumps (`GOTO 130`) past the flags for the base of envelope overshoot and the base of the finely zoned region. Should those two be flagged before the gradient tests? (When the tests stop just short of 100, the two can run past the array: bug 2.)

3. **New mass points.** Build a cumulative "distance" along the star,
   
   $$\displaystyle \chi\_j = \chi\_{j-1} + \frac{\Delta\log m}{\delta\_m} + \frac{\Delta L}{\delta\_L} - \frac{\Delta\log P}{\delta\_P},$$
   
   with $`\delta_m`$ = `HPTTOL(2)`, $`\delta_L`$ = `HPTTOL(9)` times the largest $`L`$, and $`\delta_P`$ = `HPTTOL(10)` in the finely zoned region, `HPTTOL(11)` below it, `HPTTOL(8)` in the convective envelope (the $`L`$ term only where $`L`$ increases outward). Between consecutive flagged points, place points evenly in $`\chi`$, one per unit, and find their masses from a spline of $`\log m`$ against $`\chi`$. The idea: $`\chi`$ adds up the changes of $`\log m`$, $`L`$ and $`\log P`$ along the star, each in units of its tolerance, so that between neighbouring new points their sum is one tolerance; points crowd where any of the three changes fast. The code also sets `PMAX1`–`PMAX5` (by their comment, the largest $`\Delta\log P`$ in each region), `HPMAX(1)`, `IIFLG`, `I0`, and, for rotating models, $`\log\Omega`$ in `OMEGAL`, and declares `ID(7)` with its `DATA`; nothing reads them (unused?), and the placement uses `HPTTOL` directly ([lines 233–243](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L233-L243); [lines 337–345](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L337-L345); [line 365](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L365); [lines 371–373](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L371-L373); [line 132](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L132); [line 141](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L141)).
4. **Refinement in X and Z.** Where $`X`$ increases outward between new points by more than `HPTTOL(5)`, or $`Z`$ decreases outward by more than `HPTTOL(6)`, insert evenly spaced points, stopping the run (`STOP 1`) if they would take the model past `JSON` points. Then drop points closer than `HPTTOL(1)` in $`\log m`$.
5. **Convection flags.** Relocate `JCORE` and `JENV` on the new grid and reset `LC`.
6. **Interpolation.** With `OSPLIN`, interpolate to the new points: the entropy-term variables (`ENTROP`), the composition `HCOMP` and the starting composition `HCOMPP`, the deuterium burning rate `DRATE0`, then $`\log P`$, $`\log r`$, $`L`$, $`\log T`$, $`\log\rho`$, and for rotating models $`\Omega`$, $`j`$, $`f_P`$, $`f_T`$, $`r_0`$, $`\eta_2`$; and the energy generation at the start of the step when needed (see bug 1).

    > **Question** ([lines 660–677](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L660-L677)). **Is rezoning conservative?** Step 6 interpolates $`X`$, $`Z`$ and the isotopes with `OSPLIN` to the new mass points; spline interpolation does not conserve $`\int X\,dm`$, and over thousands of steps the error could accumulate (in the total helium, say, or in lithium). Is the total mass of each species checked after `HPOINT`, and how large is the drift over a main-sequence run?

7. **Masses.** With $`m_i = 10^{\log m_i}`$:
   
   $$\displaystyle \texttt{HS1}\_i = m\_i,\qquad \texttt{HS2}\_i = \tfrac12\\,(m\_{i+1} - m\_{i-1}),\qquad \texttt{HS2}\_1 = \tfrac12(m\_2 + m\_1),\qquad \texttt{HS2}\_M = M\_\* - \tfrac12(m\_{M-1}+m\_M).$$
8. **Rotation.** First guess of the moment of inertia $`I_i = \tfrac23\,\Delta m_i\,r_i^2`$; overshoot zones (`OVROT`); moment of inertia (`MOMI`); $`\Omega`$ from the conserved specific angular momentum (`GETROT`); the distortion terms (`FPFT`); `MOMI` again; then the totals $`J = \sum j_i\Delta m_i`$ and $`K = \sum \tfrac12\Omega_i j_i \Delta m_i`$, printed against the previous ones; and the old rotation state saved in `OLDROT`.

    > **Question** ([lines 794–799](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L794-L799)). **The JNT comment.** JNT (2025-09-03) added the first call to `MOMI`, before `GETROT`, with the comment "WALPCZ does run in this version but I don't think it can hurt." Is the extra `MOMI` call still needed?

9. **Physics at the start of the step** (rotating models, or light elements with envelope overshoot): `PHYSIC` at the new points; the results stored in `OLDPHY`, `DWMAX`, and the shear term
   
   $$\displaystyle \theta\_i = \frac{\bar r^{\\,4}}{G\\,\bar m}\\,\bar\Omega\\,\frac{\Delta\Omega}{\Delta r}$$
   
   (`THO`, with geometric means of $`r`$ and $`m`$ over the two points) and $`d\Omega/dr`$ (`QWRST`) in `OLDROT2`.
10. A new surface opacity table (`SURFOPAC`) if surface $`X`$ changed by more than $`10^{-8}`$.

**Design.** It prints the flag points and the old and new numbers of points to the short output every step, and a full table of old and new points to the debug unit every `NPOINT` models when `LDEBUG` is on. Several module arrays of the old model (`HPO`, `HTO`, `HDO`) serve as scratch space before receiving their final contents.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) (Rarely used options) gives `TENV0` and `TENV1` (defaults 3.0 and 9.0, in $`\log T`$) as the minimum and maximum temperature of the envelope integration, and says "Code stops below this" and "Code stops above this." The mesh tolerances `HPTTOL` that `HPOINT` applies are documented under their newer names on [REMAP's page](remap.f.md).

## Bugs, by priority

1. **(changes results, small)** **The start-of-step energy generation is interpolated against the new mass points.** ([line 614](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L614); [lines 745–752](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L745-L752); [lines 763–770](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L763-L770)) The block "MHP 6/00 interpolated in energy generation at start of timestep" runs after loop 1000 has copied the new points `HSS` into `HS`, so `OSPLIN` fits `SESUM` and `SESUM + SEG(6,·) + SEG(7,·)`, which are on the old points, against `HS(1..MNEW)` (the new points) and, when the old model had more points, the old `HS(MNEW+1..M)` after them, whose masses are then not increasing. `ESUMO` and `EPSO` thus hold roughly the old values copied index by index, shifted wherever points were added or removed. What follows: MIDMOD interpolates `ESUMM` and `EPSM` from them ([midmod.f, line 159](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L159); [midmod.f, lines 166–168](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L166-L168)), which SETUPV ([setupv.f, lines 155–156](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L155-L156)) and the rotational mixing grids ([mixgrid.f, line 156](https://github.com/yreclab/yrec/blob/9568e13/src/mixgrid.f#L156); [rotgrid.f, line 251](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L251)) use, in rotating runs (`LROT`, off by default) and with `LEXCOM` and `LOVSTE`.

    **A possible fix** (the block moved before loop 1000):

    ```diff
    --- a/src/hpoint.f
    +++ b/src/hpoint.f
    @@ -741,6 +741,18 @@
           ENDIF
     
     
    +C 11/09/26 KC via Claude
    +C code changed to interpolate the energy generation at the start of the
    +C timestep before HS takes the new points, so that SESUM is fitted
    +C against its own (old) mass points.
    +C MHP 6/00 INTERPOLATED IN ENERGY GENERATION AT START OF TIMESTEP
    +      IF(LROT .OR. (LEXCOM .AND. LOVSTE))THEN
    +         CALL OSPLIN(HSS,ESUMO,HS,SESUM,NTAB,NTOT)
    +         DO IM = 1,M
    +            YTAB(IM) = SESUM(IM)+SEG(6,IM)+SEG(7,IM)
    +         END DO
    +         CALL OSPLIN(HSS,EPSO,HS,YTAB,NTAB,NTOT)
    +      ENDIF
     C TRANSFER NEW POINTS.
           DO 1000 J = 1,MNEW
            HS(J) = HSS(J)
    @@ -760,14 +772,6 @@
               R0(J) = R0X(J)
      1005    CONTINUE
           ENDIF
    -C MHP 6/00 INTERPOLATED IN ENERGY GENERATION AT START OF TIMESTEP
    -      IF(LROT .OR. (LEXCOM .AND. LOVSTE))THEN
    -         CALL OSPLIN(HSS,ESUMO,HS,SESUM,NTAB,NTOT)
    -         DO IM = 1,M
    -            YTAB(IM) = SESUM(IM)+SEG(6,IM)+SEG(7,IM)
    -         END DO
    -         CALL OSPLIN(HSS,EPSO,HS,YTAB,NTAB,NTOT)
    -      ENDIF
           WRITE(ISHORT,1020) M,MNEW
      1020 FORMAT(' POINTS  OLD',I5,'   NEW',I5)
           M = MNEW
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): taken at every rezoning in 7 of 34 runs (26 of YREC's cases, from 0.04 to 9 $`M_\odot`$, with rotation, settling, and helium burning, and 8 made-up ones): the five rotating ones (`testsuite/Test_solarGS98_difrotmixper18p4d1p0`, `testsuite/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS`, `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` and `_IES2_TAMS`, and `testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2`), `examples/run_from_zahb_to_tahb/ZAHB_m0p8feh+0p0_TAHB` (`LOVSTE`), and a made-up helium-burning case (`examples/run_from_zahb_to_tahb/ZAHB_m1p0feh+0p0_TAHB` with the AAG21 opacity table), 546 to 2,250 times per run. Every time, the old and new points differed (models of 350 to 3,455 points). With the fix, the 3 $`M_\odot`$ giant's track is identical, and the 0.8 $`M_\odot`$ track moves by up to $`6.4\times10^{-5}\,\mathrm{dex}`$ in $`\log L`$, against $`1.4\times10^{-4}`$ for a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$): within the noise, with the same number of models (1,853 and 763). The 2 $`M_\odot`$, solar, and helium-burning cases were run with the fix on Dec 22, 2026, at 9568e13. At hydrogen exhaustion, `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS` moves by up to $`1.1\times10^{-3}\,\mathrm{dex}`$ in $`\log L`$, against at most $`8.1\times10^{-5}`$ in four null changes (opacities times $`1 + 10^{-11}`$, $`10^{-10}`$, $`2\times10^{-10}`$, and $`5\times10^{-10}`$), and `_IES1_TAMS` by $`1.4\times10^{-6}`$, against $`1.3\times10^{-7}`$, with the same shifts when the fix is run with two of those changes: a real effect, but a small one. `testsuite/Test_solarGS98_difrotmixper18p4d1p0` moves by $`9.6\times10^{-5}\,\mathrm{dex}`$, within its noise ($`9.3\times10^{-5}`$ to $`2.9\times10^{-4}`$ in four null changes), and the track of `examples/run_from_zahb_to_tahb/ZAHB_m0p8feh+0p0_TAHB` is identical. Intent: none found.

2. **(never occurred)** **The flag array can overflow.** ([line 77](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L77); [lines 227–231](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L227-L231); [lines 276–279](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L276-L279); [lines 299–302](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L299-L302); [line 306](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L306)) `NFLAG` has 100 elements, and the gradient tests stop at `IFLAG` = 100; but when they end with `IFLAG` = 99, the base of the overshoot region and the base of the finely zoned region are flagged after them, and label 130 writes `NFLAG(101)` = `M`, past the array, which the sort then reads. This needs `LOVSTE` (off by default) and a nonzero `HPTTOL(7)` (zero by default, but every case of YREC sets it through `LNEWVARS`, with `TOL_CZBASE_FINE_WIDTH` from 0.1 to 0.4: [remap.f, line 249](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L249)), a convective envelope, and exactly 98 flags set before them.

    **A possible fix:**

    ```diff
    --- a/src/hpoint.f
    +++ b/src/hpoint.f
    @@ -273,7 +273,10 @@
               ELSE
                  PMAX3 = HPTTOL(10)
               ENDIF
    -            IF(JOS.GT.1)THEN
    +C 11/09/26 KC via Claude
    +C code changed to add the overshoot and fine-zoning flags only while
    +C NFLAG has room for them and for M.
    +            IF(JOS.GT.1 .AND. IFLAG.LT.100)THEN
                    NFLAG(IFLAG) = JOS
                    IFLAG = IFLAG + 1
                 ENDIF
    @@ -296,7 +299,7 @@
               IF(MOD(DELP,HPTTOL(10)).NE.0D0)NP=NP+1
               PMAX2 = DELP/DFLOAT(NP)
               IF(PMAX2.EQ.0.0D0)PMAX2 = HPTTOL(10)
    -            IF(JFINE.GT.1)THEN
    +            IF(JFINE.GT.1 .AND. IFLAG.LT.100)THEN
                    NFLAG(IFLAG) = JFINE
                    IFLAG = IFLAG + 1
                 ENDIF
    ```

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The base of the finely zoned region was flagged in 26 of the 34 runs, up to 7,196 times per run (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), but with at most 21 flags set before it, far from the 98 needed; `NFLAG(101)` was never written. Not reached: It would take a run with `LOVSTE` and about a hundred jumps in $`X`$, $`Z`$, or $`\Omega`$ to flag. Intent: The message "MORE THAN 100 FLAG POINTS-FIRST 100 RETAINED" ([line 229](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L229)) shows that 100 flags were meant to be the limit.

4. **(wrong output)** **The debug table prints new values under "old points."** ([lines 448–453](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L448-L453); [lines 505–511](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L505-L511); [lines 660–667](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L660-L667); [lines 725–732](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L725-L732)) Under the heading "OLD POINTS," the columns X, Z, and O16 print `HKO`, `HFO`, and `HCOMP(9,·)`: `HKO` and `HFO` hold $`X`$ and $`Z`$ interpolated at the new points (before the $`X`$ and $`Z`$ insertions of step 4), and `HCOMP` has already been moved to the new points (loop 850). The comments also say these values go into `HIO` and `HGO`. Only with `LDEBUG` (off by default).

    **A possible fix:**

    ```diff
    --- a/src/hpoint.f
    +++ b/src/hpoint.f
    @@ -657,6 +657,14 @@
       914 CONTINUE
     
     
    +C 11/09/26 KC via Claude
    +C code changed to keep the old X, Z and O16 for the debug table, which
    +C printed values at the new points under OLD POINTS.
    +      DO J = 1,M
    +         HKO(J) = HCOMP(1,J)
    +         HFO(J) = HCOMP(3,J)
    +         YTAB(J) = HCOMP(9,J)
    +      END DO
           DO 850 I = 1,IEND
            DO 833 J = 1,M
               HPO(J) = HCOMP(I,J)
    @@ -723,13 +731,13 @@
       910    FORMAT('1',20X,'OLD POINTS',54X,'NEW POINTS'/2(3X,'N',5X,'S',
          *   8X,'P',7X,'T',7X,'R',8X,'L',7X,'X',4X,'Z',3X,'O16',1X) )
              WRITE(IDEBUG,920) (I,HS(I),HP(I),HT(I),HR(I),HL(I),
    -     *   HKO(I),HFO(I),HCOMP(9,I),I,HSS(I),HPO(I),HTO(I),
    +     *   HKO(I),HFO(I),YTAB(I),I,HSS(I),HPO(I),HTO(I),
          *   HRO(I),HLO(I),HCOMP(1,I),HCOMP(3,I),HCOMP(9,I), I = 1,MINMIN)
       920    FORMAT( 2(1X,I3,F11.7,F8.4,F8.5,F8.4,1PE9.2,0PF6.3,2F5.3) )
              IF(M.GT.MINMIN) THEN
                 MINMIN = MINMIN + 1
                 WRITE(IDEBUG,930) (I,HS(I),HP(I),HT(I),HR(I),HL(I),
    -     *      HKO(I),HFO(I),HCOMP(9,I),I=MINMIN,M)
    +     *      HKO(I),HFO(I),YTAB(I),I=MINMIN,M)
       930       FORMAT( 1X,I3,F11.7,F8.4,F8.5,F8.4,1PE9.2,0PF6.3,2F5.3)
              ELSE IF(MNEW.GT.MINMIN) THEN
                 MINMIN = MINMIN + 1
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of the 34 runs; it needs `LDEBUG` with `NPOINT` below 9999, which no case sets. Intent: `HKO` and `HFO` are reused as scratch arrays ("USING HIO AS DUMMY ARRAY," [line 460](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L460)), so the columns look like a side effect of that reuse.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LDEBUG` on and `NPOINT` = 50 in `testsuite/Test_m1p0feh+0p0GS98_base_TAMS` (made-up case [`hpoint-4`](https://kailicao.github.io/pyrec-map/bugs/namelists/hpoint-4.html)), the fix changes 141 of the debug table's 5,741 lines, where the composition varies between the points ($`X`$ off by 0.001 in the table's three decimals); the `.track` file is identical. In a star of uniform composition (the $`0.3\,M_\odot`$ case to the ZAMS) no line changes.

5. **(never occurred)** **A third equal flag survives.** ([lines 321–332](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L321-L332)) After removing a duplicate, the loop still advances `I`, so the entry moved into place is not compared with the one before it, and of three equal flags in a row two remain. The duplicate makes the placement add a point at almost the same $`\chi`$, hence the same mass ([lines 410–431](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L410-L431)), which the removal of points closer than `HPTTOL(1)` ($`10^{-8}`$ in $`\log m`$ by default) then deletes ([lines 554–568](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L554-L568)); so this is correct today, but a zero `HPTTOL(1)` would leave two points at the same mass.

    **A possible fix:**

    ```diff
    --- a/src/hpoint.f
    +++ b/src/hpoint.f
    @@ -318,6 +318,9 @@
       150 CONTINUE
           IF(.NOT.LDONE) GOTO 140
     C ENSURE THAT POINTS ARENT FLAGGED MORE THAN ONCE.
    +C 11/09/26 KC via Claude
    +C code changed to compare the entry moved into place with the one
    +C before it, so that no flag is kept twice.
           I = 2
       160 CONTINUE
           IF(NFLAG(I).EQ.NFLAG(I-1))THEN
    @@ -327,8 +330,9 @@
       170       CONTINUE
            ENDIF
            IFLAG = IFLAG - 1
    +      ELSE
    +       I = I + 1
           ENDIF
    -      I = I + 1
           IF(I.LE.IFLAG) GOTO 160
       180 CONTINUE
           WRITE(ISHORT,185) (NFLAG(J),J=1,IFLAG)
    ```

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): A duplicate flag was removed in 6 of the 34 runs, up to 193 times per run (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`; also the 1.4, 3, and 9 $`M_\odot`$ cases), and a third equal flag never followed. The fix was not run. Every case sets `HPTTOL(1)` (as `TOL_DM_MIN`, $`5\times10^{-11}`$) above zero, so the removal of close points would still catch a duplicate. Intent: "ENSURE THAT POINTS ARENT FLAGGED MORE THAN ONCE." ([line 320](https://github.com/yreclab/yrec/blob/9568e13/src/hpoint.f#L320)).

### HPOINT

Rezoning: fixed points, even spacing in the cumulative variable $`\chi`$, refinement in $`X`$ and $`Z`$, interpolation of all variables, new shell masses, and the rotation and start-of-step physics on the new grid (above).
