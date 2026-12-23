## Explanation

**Purpose.** `TAUCAL` computes the convective overturn time scale $`\tau_\mathrm{cz}`$ (`TAUCZ`) near the base of the surface convection zone, for a convection zone that lies within the envelope (JVS 02/12). Its comments say the code was taken from `MIDMOD`, and that the routine is called only from `ENVINT`.

**How it fits.**
- **Inputs:** the envelope's profile, passed by [ENVINT](envint.f.md#envint) as arguments: the shell masses `HS2`, unlogged masses `HS1`, convective flags `LCZ`, $`\log r`$ (`HR`), $`\log P`$ (`HP`), $`\log\rho`$ (`HD`), gravity `HG`, the convective velocity `SVEL`, and two temperature gradients `DEL1`, `DEL2` (`EDEL1` and `EDEL2` in `ENVINT`, copied from `EDELS(1,·)` and `EDELS(2,·)`, which [STITCH](stitch.f.md#stitch)'s column list names the radiative and the actual gradient; their difference changes sign at the zone's edge).
- **Who calls it:** only [ENVINT](envint.f.md#envint).
- **Output:** `TAUCZ` in `OVRTRN_MOD`, shared with [GETTAU](gettau.f.md#gettau), [ENVINT](envint.f.md#envint), [MASSLOSS](massloss.f.md#massloss), [GETW](getw.f.md#getw) and others (the wind and mass-loss routines, by their names).
- **Modules:** `OVRTRN_MOD`, `NMLPAR_MOD` (`LROT`) and `CONSTANTS_MOD`.

**The method.**
1. Going down from the surface, find the first convective shell, then the base of that zone, `IMAX`; note whether a second, deeper convective zone exists (`LTWOCZ`, its top `ICZTOP`); with two zones, `IMAX` ends at the base of the deeper one. For a single zone `ICZTOP` is not set (bug 1). The routine also sets `HSTOP`, `HSBOT` and `LCZSUR`, which nothing reads since the test on `LCZSUR` was commented out (JVS 10/11/13; unused?, [lines 106–128](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L106-L128)); the test `(HSTOP-HSBOT)/CMSUN .GT. 0` would be true for any zone.
2. Locate the base $`r_b`$ where $`\nabla_1 - \nabla_2`$ changes sign, by linear interpolation between shells `IMAX-1` and `IMAX` (factor $`f`$), and the pressure scale height there,
   
   $$\displaystyle H\_p = \frac{P}{\rho\\,g},\qquad g = \frac{G m}{r^2}\ \text{(computed here only without rotation)},$$
   
   interpolated with the same $`f`$.
3. If the zone is thin, that is, with $`r_\mathrm{top}`$ the radius of shell `ICZTOP`,
   
   $$\displaystyle \left\|1 - \frac{r\_b + H\_p - r\_\mathrm{IMAX}}{r\_\mathrm{top} - r\_\mathrm{IMAX}}\right\| \lt{} 0.5,$$
   
   so that the point $`r_b + H_p`$ lies between the zone's middle and half a width above its top, or there are two zones, the mass-weighted mean velocity over shells `IMAX` to `ICZTOP` is used:
   
   $$\displaystyle \bar v = \frac{\sum\_j \Delta m\_j\\,\tfrac12 (v\_j + v\_{j+1})}{\sum\_j \Delta m\_j},\qquad \tau\_\mathrm{cz} = \frac{\|r\_\mathrm{top} - r\_\mathrm{IMAX}\|}{\bar v}.$$

    > **Question** ([lines 148–153](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L148-L153)). **`.AND.` became `.OR.`** The commented-out test required a thin zone *and* two zones; the active one takes either. Which is intended?

    > **Question** ([line 159](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L159); [lines 139–140](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L139-L140)). **Two widths.** In the averaging branch, the width is $`r_\mathrm{top} - r_\mathrm{IMAX}`$, from the shells, rather than from the interpolated base $`r_b`$ (`ENVR`). Is the shell's radius meant, or should the width start at $`r_b`$?

4. Otherwise (the original method), the velocity at one pressure scale height above the base, $`v(r_b + H_p)`$, by linear interpolation in $`\log r`$, gives
   
   $$\displaystyle \tau\_\mathrm{cz} = \frac{H\_p}{v(r\_b + H\_p)} .$$
5. ENVINT calls TAUCAL only with the old method (`LNEWTCZ` false; the default is true) and only when the envelope's deepest point is radiative and a point above it convective (`JENV` > 1, [envint.f, lines 948–982](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L948-L982)). So `LCZ(1)` is false: when a convective point lies below `M`, the loop leaves the zone and sets `IMAX` $`\ge 2`$; when only the surface point `M` is convective (the loop starts at `M-1`), `LCZEX` stays false and `IMAX = M`. `IMAX` is thus always set in the call, `LALLCZ` is never set, and the branch `TAUCZ = 0` is not reached (settled from the code, Nov 9, 2026: [lines 87–101](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L87-L101), [line 122](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L122), [lines 223–224](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L223-L224)).

    > **Question** ([lines 120–124](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L120-L124); [lines 129–144](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L129-L144)). **Only the surface point convective.** When only point `M` is convective, `IMAX = M`, and $`\tau_\mathrm{cz}`$ is computed from shells `M-1` and `M` as if a zone ended there: The search for $`r_b + H_p`$ then finds no shell (the loop from `IMAX+1` to `M` is empty), and `CVEL = SVEL(M)`. Should `TAUCZ` be 0 in that case?

**Design.** The routine prints "TauCal" to the screen at every call. A large commented-out block handled fully convective cases.

> **Question** ([line 226](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L226)). **A debugging print.** `print*, 'TauCal'` writes to the screen at every call. Is it left from debugging, and can it go?

> **Question** ([lines 84–99](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L84-L99)). **`IMAX` when no zone ends.** `IMAX` is set only inside loop 71, when the walk down from the surface leaves a convection zone ([lines 88–89](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L88-L89)); if no shell does (no zone, or one reaching shell 1), it keeps whatever value it had, and [line 99](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L99) tests `IMAX .LT. 1` on it. Should `IMAX` be set before the loop (the commented-out older version set it after a loop of its own, [lines 80–81](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L80-L81))? Noticed while sorting this page's questions (Nov 10, 2026); not checked by running YREC, and TAUCAL runs only with `LNEWTCZ` off (step 5).

## Bugs, by priority

1. **(wrong output)** **`ICZTOP` is not set for a single zone.** ([lines 87–98](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L87-L98); [lines 152–153](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L152-L153); [lines 159–163](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L159-L163)) `ICZTOP`, the top of the deeper zone, is set only when the loop finds two zones ([line 94](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L94)). But the test that chooses the averaging method evaluates `HR(ICZTOP)` for every zone ([lines 152–153](https://github.com/yreclab/yrec/blob/9568e13/src/taucal.f#L152-L153)), and the averaging itself, which the first condition can select for a single zone, sums over shells `IMAX` to `ICZTOP` and takes the width from `HR(ICZTOP)`. For a single zone, `ICZTOP` keeps the value `SAVE`d from an earlier call with two zones, and is undefined if there was none (an index of 0 would read outside `HR`). What follows: The choice of method and, if averaging is chosen, `TAUCZ` depend on an earlier model's zone. Only with the old method (`LNEWTCZ` false; the default is true), when the envelope holds the zone's base.

    **A possible fix:** take the top of a single zone as `ICZTOP`:

    ```diff
    --- a/src/taucal.f
    +++ b/src/taucal.f
    @@ -94,6 +94,10 @@
                       ICZTOP = I
                 ELSE IF( LCZ(I) .AND. .NOT. LCZEX) THEN !First convective point from surface
                       LCZEX = .TRUE.
    +C 11/09/26 KC via Claude
    +C code changed to set ICZTOP for a single zone too: the thin-zone test
    +C and the average below use it.  A second zone overwrites it.
    +                  ICZTOP = I
                 ENDIF
        71    CONTINUE
              IF(IMAX .LT. 1)THEN
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached: TAUCAL runs only with `LNEWTCZ` off ([envint.f, line 948](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L948)), and no case of YREC turns it off. The fix was not run. What would reach it: `LNEWTCZ` = .FALSE., with the base of a single surface convection zone inside the envelope. No comment says a single zone should use an earlier `ICZTOP`.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). In the made-up case [`taucal-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/taucal-1.html) (`testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` with `LNEWTCZ` off), with `envint.f` bug 1 fixed, this fix changes the overturn time in 117 of the `.track` file's 787 rows, those with a single zone, whose `ICZTOP` was left from an earlier model with two: by 27% in the middle one, and 41 times too long at the first ($`9.1\times10^5`$ against $`2.2\times10^4\,\mathrm{s}`$). The other columns compared (age, $`\log L`$, $`J`$, and the surface rotation rate) are identical.

### TAUCAL

The convective overturn time near the base of a surface convection zone within the envelope, $`H_p/v`$ one scale height above the base, or a zone's width over its mean velocity for thin or double zones.
