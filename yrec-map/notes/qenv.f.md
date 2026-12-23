## Explanation

**Purpose.** The right-hand side of the envelope integration: with $`\log P`$ as the independent variable, it returns the derivatives of $`\log m`$ (relative to the total), $`\log T`$ and $`\log r`$, from hydrostatic equilibrium, mass conservation and the temperature gradient.

**How it fits.**
- **Inputs:** `X0` $`=\log P`$; `Y(1..3)` $`= \log(m/M_\ast)`$, $`\log T`$, $`\log r`$; the luminosity `B`, the distortion factors `FPL`, `FTL`, `TEFFL`, $`X`$, $`Z`$; `STOTAL` ($`\log M_\ast`$) from [`COMP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/comp_mod.f#L19-L34); the mixing length `CMIXLQ` from [`QENVMIX_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/qenvmix_mod.f#L19-L26), set by `ENVINT` before every path that reaches `QENV` (the argument list must stay that of the `EXTERNAL` derivative routine, so `CMIXL` cannot be passed); `LPUMOD` from [`PULSE1_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/pulse1_mod.f#L19-L39).
- **Who calls it:** [ENVINT](envint.f.md#envint), directly and as the `EXTERNAL` derivative routine passed to [BSSTEP](bsstep.f.md#bsstep) and [MMID](https://github.com/yreclab/yrec/blob/9568e13/src/mmid.f#L8-L55).
- **What it calls:** [EQSTAT](eqstat.f.md#eqstat), [GETOPAC](getopac.f.md#getopac), and [TPGRAD](tpgrad.f.md#tpgrad) (with `CMIXLQ`, and with `IOVIM = -1` in [`DPMIX_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/dpmix_mod.f#L19-L28), so no overshoot point is flagged).
- **Outputs:** `DYDX(1..3)`; the counter `KENV`; the point's structure, gradients, $`\beta`$, convective velocity and ionization fractions in [`ENVPRT_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/envprt_mod.f#L19-L35) (always, since 07/02, 08/13 and 08/25), read by ENVINT, [GETNEWENV](getnewenv.f.md#getnewenv) and [STARIN](starin.f.md#starin); and the quantities for pulsation output in [`PULSE2_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/pulse2_mod.f#L19-L45) when saving. `EFXION`, `QQDP`, `QQDT` and `QQCP` are set always ([lines 89–94](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L89-L94)) and again, to the same values, inside `IF(LSAVE .OR. LPUMOD)` ([lines 107–109](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L107-L109), [line 120](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L120), [line 125](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L125), [line 127](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L127)); the second assignments are redundant.

**The method.** With $`f_P`$ = `FPL`,
```math
\frac{d\log m}{d\log P} = -\frac{4\pi r^4 P}{G m^2 f_P},\qquad \frac{d\log T}{d\log P} = \nabla,\qquad \frac{d\log r}{d\log P} = -\frac{r P}{G m \rho}\,f_P,
```
with $`\nabla`$ from `TPGRAD` ([lines 72–74](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L72-L74); on $`f_P`$ in the last, suspected bug 1).

## Bugs, by priority

1. **(changes results, large)** **The distortion factor in $`d\log r/d\log P`$.** ([line 72](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L72); [line 74](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L74)) The interior equations in [COEFFT](coefft.f.md#coefft) have $`d\log P/d\log m \propto f_P`$ and $`d\log r/d\log m`$ without $`f_P`$ ([coefft.f, lines 258–263](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L258-L263)); dividing gives $`d\log r/d\log P \propto 1/f_P`$. `QENV` divides by $`f_P`$ in $`d\log m/d\log P`$ (consistent) but *multiplies* by it in $`d\log r/d\log P`$. What follows: In a rotating model the slope $`d\log r/d\log P`$ is $`f_P^2`$ times the one COEFFT's form gives, so the fitting point's $`\log r`$ (`RS`) and the boundary plane of [SURFBC](surfbc.f.md#surfbc) are off, and the star comes out too small: by 1.5% to 5% in radius in one of YREC's rotating $`2\,M_\odot`$ cases (below). Only with rotation (`LROT`, off by default; [CRRECT](crrect.f.md#crrect) passes $`f_P`$ of the outermost point, otherwise 1).

    **A possible fix:**

    ```diff
    --- a/src/qenv.f
    +++ b/src/qenv.f
    @@ -71,7 +71,10 @@
          *     LDERIV,LCONV,FPL,FTL,TEFFL,CMIXLQ)
           DYDX(1) = -DEXP(CLN*(C4PIL+4.0D0*RL+PL-CGL-SL-SL))/FPL
           DYDX(2) = DEL
    -      DYDX(3) = -DEXP(CLN*(PL+RL-CGL-SL-DL))*FPL
    +C 11/09/26 KC via Claude
    +C code changed to divide d log r/d log P by FPL, as the interior
    +C equations of COEFFT imply (FPL multiplies d log P/d log m only).
    +      DYDX(3) = -DEXP(CLN*(PL+RL-CGL-SL-DL))/FPL
           KENV = KENV + 1
     C 07/02 ALWAYS STORE THE BASIC STRUCTURE VARIABLES.
           EP = PL
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The condition ($`f_P \ne 1`$) held in all five rotating runs of 34 runs (26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones; one of these, with `FCORE` = 1.0, stopped in its first second), from about 2.4 million to 11.9 million envelope steps each, with `FPL` from 0.924 to 3.21. With the page's fix, in the rotating 3 $`M_\odot`$ case (`testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2`) the track moves within the noise ($`\log L`$ by up to $`0.00515\,\mathrm{dex}`$, against 0.00758 for a null change, nearly every opacity (all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$) times $`1 + 10^{-10}`$; 1,844 models instead of 1,853, against 1,839). In the rotating 0.8 $`M_\odot`$ case (`testsuite/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS`), $`\log T_\mathrm{eff}`$ moves by up to 0.000105 and central $`X`$ by 0.000155, against 0.0000272 and 0.0000336 for a null change, four to five times the noise, while $`\log L`$ (0.000224 against 0.00014) and $`\log T_c`$ stay at it: not clearly above the noise. Both runs end normally. The slope is wrong in every rotating model (`FPL` reached 3.21), and the error (a factor $`f_P^2`$ in the slope) grows as $`f_P`$ departs from 1; those two runs measured no clear effect at their rotation rates. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13) on YREC's faster rotators, the $`2\,M_\odot`$ stars that start the main sequence at $`148\,\mathrm{km\,s^{-1}}`$: The effect is clear. With the fix, `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` is larger by 0.0066 dex in $`\log R`$ (1.5%) at its first model and by up to 0.0153 dex (3.6%, at central $`X = 0.14`$), at every age of the main sequence with the same sign (5.2% at its last model), and cooler by 0.0033 to 0.0077 dex in $`\log T_\mathrm{eff}`$ (up to 0.013 dex just after hydrogen exhaustion), while its luminosity stays within $`1.3\times10^{-4}\,\mathrm{dex}`$ through the main sequence and its age at hydrogen exhaustion within $`10^{-4}\,\mathrm{Gyr}`$; its surface turns 1.5% to 3.5% faster. `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS` does the same, by 1.5% to 2.3%. Four null changes (every opacity times $`1 + 10^{-11}`$ to $`1 + 5\times10^{-10}`$) move $`\log T_\mathrm{eff}`$ by at most $`7\times10^{-8}`$ and $`2\times10^{-5}\,\mathrm{dex}`$ in the two. `testsuite/Test_solarGS98_difrotmixper18p4d1p0`, a slow rotator, moves by $`6.6\times10^{-4}\,\mathrm{dex}`$ in $`\log L`$ at its first model and stays within the noise after it. The size follows from the envelope's depth: The fitting point of these cases lies at $`2.3\times10^{-4}`$ of the mass and about 20% of the radius below the surface, where $`f_P`$ is 0.92 to 0.97, so a thinner envelope makes the change smaller: With the fitting point at $`2.3\times10^{-7}`$ (`LSENV0A` on, `SENV0A(1)` = $`-10^{-7}`$), the fix makes the star 0.4% to 0.9% larger on the main sequence. Where the envelope is attached should not change a star's radius: As written, the two envelopes give radii 1.5% to 4.5% apart on the main sequence, down to central $`X = 0.1`$; with the fix, 0.4% to 1.9%. The fixed code still holds $`f_P`$ at the fitting point's value through the envelope, where it falls further outward. The two slopes of this routine show the slip by themselves: $`\mathrm{d}m/\mathrm{d}P`$ over $`\mathrm{d}r/\mathrm{d}P`$ must be $`4\pi r^2\rho`$, and as written it is that divided by $`f_P^2`$.
