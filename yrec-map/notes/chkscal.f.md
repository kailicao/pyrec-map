## Explanation

**Purpose.** This file calibrates a track of another star (not the Sun) to a given radius and luminosity: it watches the track for the moment it crosses the target radius $`R_*`$, compares the luminosity there with the target $`L_*`$, and adjusts the hydrogen abundance $`X`$ (thus $`Y`$) for the next run until the track passes through $`(R_*, L_*)`$. Then it sets up a final run that stops at the age where the track reaches $`R_*`$.

**How it fits.**
- **Inputs:** the arguments `BL` ($`\log L/L_\odot`$), `TEFFL` ($`\log T_\mathrm{eff}`$), `DAGE` (age, $`\mathrm{Gyr}`$), `NK` (kind card) and `ALRI` (the previous model's radius, kept by the main program and started by [SETSCAL](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143)); in [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279) (set by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)), the targets `SR` ($`R_*/R_\odot`$; computed by [SETSCAL](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) from `STEFF` when the option `LTEFF` gives the star's $`T_\mathrm{eff}`$ instead, so this routine needs only `SR`, settled from the code, Nov 9, 2026: [setscal.f, lines 102–106](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L102-L106)), `XLS` ($`L_*/L_\odot`$) and the tolerance `XLSTOL`; the previous model's `BLI`, `AGEI`, local variables kept by `SAVE`.
- **Who calls it:** the main program ([main.f](main.f.md#file-level)), for even kind cards, when the option `LCALST` is on and the star has not yet been found (`LSTAR` false), from the second model on ([main.f, lines 1178–1184](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1178-L1184); the first model only sets `TEFFI`, which nothing reads: unused?).
- **Outputs:** the arguments `LPASSR` (main.f then ends the run), `LSTAR` and `ALRI`; `BLR`, `AGER`, `BLRP` are saved locals; for the next kind cards, the new $`X`$ (`RESCAL(2,·)` in [`RUNLOOP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/runloop_mod.f#L55-L70), `XENV0A` in `NMLPAR_MOD`), or the stopping age (`LENDAG` in `RUNLOOP_MOD`, `ENDAGE` in `NMLPAR_MOD`). Lines to the screen and to `ITRACK`.

**The method.**
1. The radius from $`L`$ and $`T_\mathrm{eff}`$, in solar units:
   
   $$\displaystyle \frac{R}{R\_\odot} = \frac{\sqrt{L/(4\pi\sigma)}}{T\_\mathrm{eff}^2\\,R\_\odot}.$$
   
   If the track has not crossed $`R_*`$ since the previous model, store $`L`$, the age and $`R`$, and return.

    **The radius is linear, not a logarithm.** The comments call `ALR` and `ALRI` "log(R/Rsun)" ([lines 81–82](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L81-L82)), but the code computes $`R/R_\odot`$ itself ([line 96](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L96)) and compares it with `SR`, which is $`R/R_\odot`$ ([line 79](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L79), [line 98](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L98)), so the comparison is consistent, the interpolation is linear in $`R`$, and the comments are stale.

    > **Question** ([lines 97–117](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L97-L117)). **The first crossing only.** The comment "Check if track has passed through Teff the right number of times" has no code behind it: The first crossing of $`R_*`$ (in either direction) is used. For tracks that cross $`R_*`$ more than once (pre-main sequence, then main sequence), is the first crossing the right one?
2. At the crossing, interpolate linearly in $`R`$ between the two models for $`\log L`$ and the age at $`R_*`$.
3. If $`|L/L_\odot - L_*/L_\odot| \le`$ `XLSTOL`, the star is found: the next two kind cards run with the same $`X`$ and stop at that age (in years, $`10^9 \times`$ $`\mathrm{Gyr}`$). The test is in linear units, so `XLSTOL` is in $`L_\odot`$, while the secant step below works in $`\log L`$ (settled from the code, Nov 9, 2026: [line 128](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L128), [line 168](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L168)).
4. Otherwise, at the first pass (`NK = 2`) lower $`X`$ by 0.01 ("Y=Y+0.01"); afterwards take a secant step in $`X`$ against $`\log L`$:
   
   $$\displaystyle X\_\mathrm{new} = X + \frac{X - X\_\mathrm{prev}}{\log L\_R - \log L\_{R,\mathrm{prev}}}\\,\left(\log L\_\* - \log L\_R\right).$$

## Bugs, by priority

1. **(stops the run)** **A false crossing at the start of a run that begins above $`R_*`$.** ([lines 97–103](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L97-L103); [setscal.f, line 107](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L107); [main.f, lines 1180–1184](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1180-L1184)) `ALRI` starts at 0 ([setscal.f, line 107](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L107)) and is not updated at a crossing ([lines 118–178](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L118-L178) leave it as it was), and main.f's first call of each run is at its second model (the first only sets `TEFFI`). If that model's radius is above $`R_*`$ (a pre-main-sequence start with $`R_*`$ on the main sequence, say), the test `ALR.GT.SR.AND.ALRI.LE.SR` ([line 98](https://github.com/yreclab/yrec/blob/9568e13/src/chkscal.f#L98)) holds at once: `LPASSR` ends the run at its second model, and $`L`$ and the age "at $`R_*`$" are interpolated between this model and `BLI`, `AGEI`, which are unset in the first run (saved locals with no `DATA`). Since `ALRI` stays 0, every later run stops the same way, and the secant step works on these values. When the track starts below $`R_*`$, the first comparison of each later run is made against the previous run's last stored model rather than the run's own, which is harmless as long as every run starts on the same side of $`R_*`$. Only with `LCALST` (off by default, [nmlpar_mod.f, line 160](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L160)) and a track that starts above $`R_*`$; a track that starts below $`R_*`$ and expands through it is not affected.

    **A possible fix** (in main.f, then here):

    ```diff
    --- a/src/main.f
    +++ b/src/main.f
    @@ -1177,8 +1177,12 @@
     C TEST IF MODEL IS NEAR DESIRED Teff AND L. IF NOT RESCALE AND TRY AGAIN.
              IF (LCALST .AND. .NOT. LSTAR) THEN
                 IF(MOD(NK,2).EQ.0)THEN
    +C 11/09/26 KC via Claude
    +C code changed to mark the first model of each run, so that CHKSCAL
    +C starts its search from the run's own models.
                  IF(MODELN.EQ.1) THEN
                     TEFFI = 10.0D0**TEFFL
    +                ALRI = -1.0D0
                  ELSE
                     CALL CHKSCAL(BL, TEFFL, DAGE, NK,ALRI,LSTAR,LPASSR)
                     IF(LPASSR) GOTO 200
    ```

    ```diff
    --- a/src/chkscal.f
    +++ b/src/chkscal.f
    @@ -93,7 +93,15 @@
     C     If not store L and age and return.
           LPASSR=.FALSE.
           TEFF = 10.0D0**TEFFL
    +C 11/09/26 KC via Claude
    +C code changed to store the first model of a run without testing it.
           ALR = SQRT((10.0D0**BL)*CLSUN/(C4PI*CSIG))/(TEFF*TEFF*CRSUN)
    +      IF(ALRI.LT.0.0D0) THEN
    +         BLI = BL
    +         AGEI = DAGE
    +         ALRI = ALR
    +         RETURN
    +      ENDIF
           IF(ALR.GT.ALRI) THEN
              IF(.NOT.(ALR.GT.SR.AND.ALRI.LE.SR)) THEN
                   BLI = BL
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged). No run reached `CHKSCAL` in the 34 cases run: `LCALST` is off by default ([nmlpar_mod.f, line 160](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L160)) and in all of YREC's cases, and no user document offers it (`docs/archive/F90_CONVERSION_PLAN.md`, line 247: "no case sets `LCALST`"). What would reach it: `LCALST` on, with a track whose second model lies above $`R_*`$, such as a pre-main-sequence start with $`R_*`$ on the main sequence. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LCALST` on in `testsuite/Test_solarGS98_base`, for the Sun's $`L`$ and $`T_\mathrm{eff}`$ from the case's pre-main-sequence start (made-up case [`chkscal-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/chkscal-1.html)), the first call of each evolving run reports "Just passed R*" at once, at 0.00002 Gyr and $`\log L`$ = 1.19, and interpolates $`\log L`$ = 0.169 and 0.171 at $`R_*`$ from values never set; the secant step then asks for $`X`$ = 1.81, and the job stops with a temperature outside the opacity tables. With the fix the two runs evolve to $`R_*`$ and give $`\log L`$ = −0.0212 and −0.0034, and the secant step a sensible $`X`$ = 0.7077. The third rescaling then fails to converge in the fixed code too, because `STARIN` cuts the model there ([`starin.f` bug 6](starin.f.md#b6)); with that bug fixed as well, the calibration finishes.

### CHKSCAL

Calibrates $`X`$ (thus $`Y`$) so that a track passes through a target $`(R_*, L_*)`$: detects the crossing of $`R_*`$, interpolates $`L`$ and the age there, and sets $`X`$ by a secant step, or sets the final run's stopping age.
