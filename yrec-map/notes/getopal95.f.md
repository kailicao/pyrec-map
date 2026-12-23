## Explanation

**Purpose.** `GETOPAL95` is the driver for the OPAL 1995 opacity tables ("7/98 MHP"): given $`\rho`$, $`T`$, $`X`$, $`Z`$, it finds the interpolation stencil and weights in $`T`$, $`R = \rho/T_6^3`$, $`X`$ and $`Z`$, handles the table's empty corner at high density, and calls a 2D, 3D or 4D interpolator depending on how far the composition is from the tables already prepared.

**How it fits.**
- **Who calls it:** only [GETOPAC](getopac.f.md#getopac), when `LOPAL95` is set (with $`Z`$ = 0.1 in metal-rich helium-burning cores).
- **Inputs:** `DL`, `TL`, `X`, `Z`.
- **What it calls:** [INTERP](interp.f.md#interp) (four-point Lagrange weights with derivative weights, for $`T`$ and $`R`$; the file's header speaks of "CUBIC SPLINE INTERPLOATION," which is stale: Settled from the code, Nov 9, 2026: [lines 1–2](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L1-L2), [interp.f, lines 16–18](https://github.com/yreclab/yrec/blob/9568e13/src/interp.f#L16-L18)), [INTRP2](intrp2.f.md#intrp2) (weights only, for $`X`$ and $`Z`$), and one of [OP952D](https://github.com/yreclab/yrec/blob/9568e13/src/op952d.f#L6-L76) (2D, in the table for the surface $`X`$ and $`Z`$), [OP953D](https://github.com/yreclab/yrec/blob/9568e13/src/op953d.f#L6-L89) (3D, in the tables for the model's $`Z`$) or [OP954D](https://github.com/yreclab/yrec/blob/9568e13/src/op954d.f#L6-L114) (4D, in the full set).
- **Outputs:** `O`, `OL`, `QOD`, `QOT`, as from `GETOPAC`.
- **Modules:** the tables `LLOT95A_MOD` (the full set `CAPPA2`, indexed by a combined X–Z table number, and the grids `TGR`, `R0GR`, `XXG`, `ZZG`; read by [LL95TBL](ll95tbl.f.md#ll95tbl)), `LLOT95_MOD` (`CAPPA` at the model's $`Z`$, `ZTAB`, made by [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126)), `LLOT95E_MOD` (`CAPPAE` at the surface $`X`$, `XOP95` (formerly `XTAB`), made by [OP95XTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104)); `OP95INTERP_MOD`, which merges the former `/OP95INDX/` (indices), `/OP95FACT/` (weights) and `/OP95EXT/` (extrapolation flags), shared with the `OP95*D` routines, $`\log R`$ now named `RHO_T63L` (formerly `RL`, which clashed with the radius elsewhere) and its edge value `RHO_T63LL` (formerly `RLL`); `ACDPTH_MOD` for the flags `LADON`, `LACOUT` (acoustic-depth output; shared with [CALCAD](calcad.f.md#calcad), [ENVINT](envint.f.md#envint), [WRTOUT](wrtout.f.md#wrtout)); `IOUNITS_MOD` for `ISHORT`, the `.short` file that the stop reports to.

**Why three interpolators.** [SETUPOPAC](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95), through [LL95TBL](ll95tbl.f.md#ll95tbl) (which calls [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) at `ZOPAL951`) and [OP95XTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104) (at `XENV`), interpolates the full table set ahead of time: `CAPPA` at one $`Z`$ for every $`X`$ node, and `CAPPAE` from it at the surface $`X`$. Most calls (the envelope, the atmosphere, and the outer convection zone, which share the surface composition) then need only the 2D interpolation in $`T`$ and $`R`$; the 3D path is needed where hydrogen burning has changed $`X`$, and the 4D path where $`Z`$ differs too, for example after settling or in a helium-burning core.

**The method.**
1. $`\log R = \log\rho - 3(\log T - 6)`$ (`RHO_T63L`). The run stops if $`\log T`$ is outside the table. Below the smallest $`\log R`$, the weights are computed at the table edge and the value is extrapolated linearly later (`LEXTL`).
2. Stencils in $`\log T`$ (`JT`) and $`\log R`$ (`JD`), each starting from the last one found.
3. **Empty corner.** Values of 9.9 or more mark missing entries. If the stencil's high-density, high-temperature corner is missing, each of the four temperatures gets its own density stencil (`LSHIFT`), and where even that is outside the data, its weights are computed at the last valid density and the value is extrapolated linearly (`LEXH`, `RLH`). The test reads the $`X`$ table `JX(1,1)` of the previous call, since the current $`X`$ stencil is found only later; this does not matter, since every table of a file has the same empty region: the last one to five densities of the temperatures from `TGR(58)` up, set to 9.999 by [LL95TBL](ll95tbl.f.md#ll95tbl), and in the OP files of the recent mixtures also every density above $`\log T = 8.0`$. For the same reason the search for valid densities stops at the 14th density or above, so the start of a shifted stencil, `JD(I) = J - 3`, is at least 11 and never zero or negative; in a row with no data it finds nothing, and `JD(I)` keeps its old value (settled from the code, Nov 9, 2026: [lines 188–220](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L188-L220), [ll95tbl.f, lines 140–171](https://github.com/yreclab/yrec/blob/9568e13/src/ll95tbl.f#L140-L171)). At low $`X`$ and the lowest temperatures (`X` $`\lt{} 0.2`$, `JT` $`\le 5`$) the comment postpones a check of the low-density, low-temperature empty region to the 2D, 3D or 4D branch, but no branch makes it, and the flag `LCHK` set there is unused? ([lines 173–183](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L173-L183); bug 1 below).
4. **Which interpolation.** If $`Z`$ is within a relative $`10^{-4}`$ of the model table's $`Z`$: 2D if $`X`$ is within $`10^{-4}`$ of the surface table's $`X`$, else 3D in $`X`$, $`T`$, $`R`$. Otherwise 4D. The 4D path is forced when acoustic-depth output is on (`LADON` and `LACOUT`, "JVS 04/11").
5. **Missing high-$`X`$ tables.** The $`X`$ nodes are 0, 0.1, 0.2, 0.35, 0.5, 0.7, 0.8, 0.9, 0.95, 1. For $`X \ge 0.8`$: if $`0.04 \le Z \lt{} 0.1`$, the $`X = 0.95`$ table is absent and the stencil is 0.7, 0.8, 0.9 and the last node, set to $`1 - Z`$; if $`Z \ge 0.1`$, the last two are absent and the stencil is 0.5, 0.7, 0.8, 0.9. (In 3D the test is on the model table's $`Z`$, in 4D on each $`Z`$ node. [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) stops the run for $`Z \gt{} 0.08`$, so the 3D case $`Z \ge 0.1`$ is never reached; the 4D path can still meet the node $`Z = 0.1`$.)

## Bugs, by priority

1. **(not reached)** **`LSHIFT` and `LEXTH` left over from the last call.** ([lines 178–187](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L178-L187), [line 225](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L225)) When `X` $`\lt{} 0.2`$ and `JT` $`\le 5`$, `GOTO 60` jumps past the lines that reset `LSHIFT` and `LEXTH` to false, so their values from the previous call (the routine has `SAVE`) decide the density stencil; on the very first call `LSHIFT` has no value at all. If the previous call was in the empty corner (`LSHIFT` true), the density weights are computed on the stencils `JD(2..4)` and with the flags `LEXH` of that call, at other temperatures, and the opacity is interpolated or extrapolated from the wrong densities. This needs a hydrogen-poor gas ($`X`$ < 0.2) at the table's first temperatures, which `GETOPAC` reaches only in the ramp between `TMOLMIN` and `TMOLMAX` (by default $`\log T`$ = 4.0 to 4.1), so a hydrogen-poor surface; hydrogen-rich runs do not take it.

    **A possible fix:**

    ```diff
    --- a/src/getopal95.f
    +++ b/src/getopal95.f
    @@ -175,6 +175,11 @@
     C 4X4 MATRIX OF T,RHO AROUND IT OUTSIDE THE TABLE.
     C CHECK LOW RHO, LOW T REGIME; SINCE THE EMPTY REGION DEPENDS ON Z AT
     C LOW X, POSTPONE UNTIL YOU KNOW IF IT IS A 2D, 3D, OR 4D INTERPOLATION.
    +C 11/09/26 KC via Claude
    +C code changed to reset LSHIFT and LEXTH before the low-X, low-T
    +C branch, which skips the corner check.
    +      LSHIFT = .FALSE.
    +      LEXTH = .FALSE.
           IF(X.LT.0.2D0 .AND. JT. LE. 5)THEN
              LCHK = .TRUE.
              GOTO 60
    @@ -183,8 +188,6 @@
           ENDIF
     C CHECK HIGH RHO, HIGH T REGIME(BECAUSE OF THE TABLE GEOMETRY, THE
     C POINT WILL FALL OUTSIDE THE TABLE FIRST AT THE HIGHEST T).
    -      LSHIFT = .FALSE.
    -      LEXTH = .FALSE.
           IF(CAPPA(JX(1,1),JT+3,JD(1)+3) .GE. 9.9D0) THEN
              LSHIFT = .TRUE.
     C NOW THERE ARE TWO POSSIBLE SOLUTIONS: WE CAN USE A DIFFERENT SET
    ```

    (the two resets at lines 175–176 go).

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs: 26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones (one of them an AAG21 case, YREC's $`1\,M_\odot`$ helium-burning case run with `FLIV95` changed to `op05/AAG2021zx0.0187.tab`). YREC's cases and documentation hold no hydrogen-poor surface, so no run reaches it yet. Intent: The comment postpones a check that no branch makes, and `LCHK`, set here, is read nowhere in `src/`, so the skipped reset looks like a side effect of the unfinished check rather than a design.

3. **(never occurred)** **The wrong array in the empty-corner search.** ([lines 204–210](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L204-L210)) The search for valid densities at each temperature tests `CAPPA2(IXX,ITT,J)`, with `IXX` = `JX(1,1)`, an index into the $`X`$ tables of `CAPPA`, while the lines above it test `CAPPA`. `CAPPA2`'s first index is the combined X–Z table number ([LLOT95A_MOD](https://github.com/yreclab/yrec/blob/9568e13/src/llot95a_mod.f#L29-L56); [op95ztab.f, lines 56–64](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L56-L64)), so `IXX` picks the $`Z = 0`$ table with that $`X`$ index. The result is right today, since every table has the same empty corner ([ll95tbl.f, lines 140–171](https://github.com/yreclab/yrec/blob/9568e13/src/ll95tbl.f#L140-L171)); a table set whose empty region depends on the composition would get the stencil of the wrong table.

    **A possible fix:**

    ```diff
    --- a/src/getopal95.f
    +++ b/src/getopal95.f
    @@ -207,7 +207,10 @@
                 ITT = JT+I-1
                 IF(CAPPA(IXX,ITT,IDD+3).GT.9.9D0)THEN
                    DO J = IDD+2,1,-1
    -                  IF(CAPPA2(IXX,ITT,J).LE.9.9D0)THEN
    +C 11/09/26 KC via Claude
    +C code changed to search CAPPA, the model-Z tables that IXX indexes,
    +C instead of the full set CAPPA2.
    +                  IF(CAPPA(IXX,ITT,J).LE.9.9D0)THEN
                          JD(I) = J - 3
                          IDD = J - 3
                          GOTO 50
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The search ran in five of 34 runs, all helium-burning or giant cores ($`\log T`$ = 7.3 to 8.34): 113 million times in a made-up AAG21 case (`examples/run_from_zahb_to_tahb/ZAHB_m1p0feh+0p0_TAHB` with `FLIV95` changed to `op05/AAG2021zx0.0187.tab`), 25 million in `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`, and fewer in three more of YREC's cases; `CAPPA2` never gave a different answer from `CAPPA`, so results are unchanged today, as above. Intent: This is the routine's only read of `CAPPA2`, and the test two lines above reads `CAPPA`; elsewhere `CAPPA2` is always indexed by the combined X–Z table number ([op95ztab.f, lines 62–64](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L62-L64), [op954d.f, lines 55–58](https://github.com/yreclab/yrec/blob/9568e13/src/op954d.f#L55-L58)), never by an $`X`$ index such as `IXX`, so this looks like a slip.

### GETOPAL95

Driver for the OPAL 1995 opacities: stencils and weights in $`T`$, $`R`$, $`X`$, $`Z`$, the empty-corner handling, and the choice of 2D, 3D or 4D interpolation (method above).
