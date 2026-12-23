## Explanation

**Purpose.** Builds the OPAL95 opacity table at one fixed hydrogen abundance (the surface $`X`$), from the table at the model's $`Z`$ (MHP 7/98). The result is what [OP952D](https://github.com/yreclab/yrec/blob/9568e13/src/op952d.f#L6-L76) interpolates, for the outer layers, where $`X`$ and $`Z`$ are those of the surface.

**How it fits.**
- **Inputs:** the desired $`X`$ (the envelope's, `XENV`); the table at the model's $`Z`$, `CAPPA` and `ZTAB` in `LLOT95_MOD` (from [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126)); the $`X`$ grid `XXG` in `LLOT95A_MOD`.
- **Who calls it:** [SETUPOPAC](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95) (at start-up) and [SURFOPAC](surfopac.f.md#surfopac) (which rebuilds the surface tables for a new envelope $`X`$, `XENV`).
- **What it calls:** [INTRP2](intrp2.f.md#intrp2), four-point Lagrange weights.
- **Output:** `CAPPAE(70,19)` and `XOP95` (the table's $`X`$, formerly `XTAB`) in `LLOT95E_MOD`, read by `OP952D` and [GETOPAL95](getopal95.f.md#getopal95) (which uses this table when the point's $`X`$ is within $`10^{-4}`$ of `XOP95`).

**The method.** It picks four $`X`$ tables around the desired $`X`$ and interpolates every $`(T, R)`$ entry with Lagrange weights $`b_k`$:
```math
\log\kappa_\mathrm{E}(T, R) = \sum_{k=1}^4 b_k\,\log\kappa(X_k, T, R).
```
For $`X \le 0.8`$, or $`Z \le 0.04`$ (where all ten $`X`$ tables exist), the four nearest tables. For $`0.04 \lt{} Z \lt{} 0.1`$, tables 6, 7, 8 and 10 (table 9, $`X = 0.95`$, is missing). For $`Z \ge 0.1`$, tables 6–9: This branch is unused? since [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) stops the run for any $`Z \gt{} 0.08`$; if it were reached, it would read table 9, which `OP95ZTAB` does not fill at that $`Z`$, where [GETOPAL95](getopal95.f.md#getopal95) uses tables 5–8 (settled from the code, Nov 9, 2026: [lines 66–71](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L66-L71); [op95ztab.f, lines 41–46](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L41-L46), [op95ztab.f, lines 68–70](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L68-L70); [getopal95.f, lines 303–307](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L303-L307)).

> **Question** ([line 75](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L75), [lines 85–95](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L85-L95)). **The sentinel `IDX = 11`.** The value marks the "6, 7, 8, 10" case for the index selection below; a named flag would be clearer.

**The comment names the wrong variable.** "FIND INTERPOLATION FACTORS IN Z." ([line 82](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L82)) precedes the interpolation in $`X`$: `A(1..4)` hold the nodes `XXG` ([lines 76–79](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L76-L79)), and `CALL INTRP2(A,B,X)` ([line 83](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L83)) interpolates in $`X`$, so the comment should say "in X."

## Bugs, by priority

1. **(never occurred)** **Table 9 at $`Z = 0.04`$.** ([lines 53–65](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L53-L65); [op95ztab.f, lines 68–70](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L68-L70)) This routine treats exactly $`Z = 0.04`$ as "low Z" (`ZTAB.LE.0.04D0`, all ten tables), while [OP95ZTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) skips table 9 ($`X = 0.95`$) for `Z.GE.0.04D0`, and [GETOPAL95](getopal95.f.md#getopal95) avoids it for `ZTAB.GE.0.04D0` ([getopal95.f, lines 294–301](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L294-L301)). So with `ZOPAL951` = 0.04 exactly and a surface $`X`$ above 0.8, the interpolation here uses a table 9 that holds zeros (or the values of an earlier `OP95ZTAB` call at a lower $`Z`$). Only for that exact $`Z`$ and a surface $`X`$ above 0.8.

    **A possible fix:**

    ```diff
    --- a/src/op95xtab.f
    +++ b/src/op95xtab.f
    @@ -50,7 +50,10 @@
              DO I = 1,4
                 A(I) = XXG(IDX+I-1)
              END DO
    -      ELSE IF(ZTAB.LE.0.04D0)THEN
    +C 11/09/26 KC via Claude
    +C code changed to treat Z = 0.04 as OP95ZTAB and GETOPAL95 do, without
    +C table 9 (X=0.95).
    +      ELSE IF(ZTAB.LT.0.04D0)THEN
     C HIGH X TABLES PRESENT AT LOW Z.
              DO I = 3,NUMX-1
                 IF(XXG(I).GE.X)THEN
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): 34 runs, 26 of YREC's cases (from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning) and 8 made-up ones (each one of YREC's cases with a few settings changed), of which one stopped in its first second. The high-$`X`$, low-$`Z`$ branch ran in one of the 33 others, 350 times: `testsuite/Test_m1p4feh+0p0GS98_dif_TAMS`, where diffusion drains helium from the surface and $`X`$ rises to 0.80–0.97, at a table $`Z`$ of 0.0188. $`Z`$ = 0.04 exactly was reached in no run, so the condition never held, and the fix was not run. What would reach it: `ZOPAL951` = 0.04 with a surface $`X`$ above 0.8. Intent: none found.

2. **(harmless in the runs)** **The last $`X`$ node taken as 1 instead of $`1 - Z`$.** ([lines 63–65](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L63-L65), [lines 76–79](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L76-L79)) The tenth table is at $`X = 1 - Z`$ ([ll95tbl.f, lines 118–122](https://github.com/yreclab/yrec/blob/9568e13/src/ll95tbl.f#L118-L122)), and [GETOPAL95](getopal95.f.md#getopal95) sets its node so (`A(4) = 1.0D0 - ZTAB`, [getopal95.f, lines 326–328](https://github.com/yreclab/yrec/blob/9568e13/src/getopal95.f#L326-L328)), but here the node is `XXG(10)` = 1.0, so the Lagrange weights are those for a table at $`X = 1`$. This touches only a surface $`X`$ above 0.9 (or above 0.8 when $`0.04 \lt{} Z \lt{} 0.1`$), where table 10 is in the stencil; correct for every surface with $`X \le 0.9`$ (or $`X \le 0.8`$ at those $`Z`$).

    **A possible fix:**

    ```diff
    --- a/src/op95xtab.f
    +++ b/src/op95xtab.f
    @@ -78,6 +78,10 @@
              A(3) = XXG(8)
              A(4) = XXG(10)
           ENDIF
    +C 11/09/26 KC via Claude
    +C code changed to put the last X node at 1-Z, the X of table 10, as
    +C GETOPAL95 does (IDX = 7 and 11 are the cases that use table 10).
    +      IF(IDX.EQ.7 .OR. IDX.EQ.11) A(4) = 1.0D0 - ZTAB
     C
     C  FIND INTERPOLATION FACTORS IN Z.
           CALL INTRP2(A,B,X)
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): In `testsuite/Test_m1p4feh+0p0GS98_dif_TAMS`, table 10 was in the stencil, with its node at 1.0 instead of $`1 - Z`$, 203 times, at surface $`X`$ = 0.90 to 0.97. With the fix, the track and the store file are identical (the short file within 2%), so the misplaced node changes nothing in that run. Intent: none found.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)
