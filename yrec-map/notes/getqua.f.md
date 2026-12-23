## Explanation

**Purpose.** `GETQUA` solves for the quadrupole moment (the $`P_2`$ part of the gravitational potential perturbation) of a rotating star, "using the Sweet ([1950](https://ui.adsabs.harvard.edu/abs/1950MNRAS.110..548S)) formulation as given in Zahn ([1992](https://ui.adsabs.harvard.edu/abs/1992A%26A...265..115Z))" (its comment). The result is needed for the meridional circulation velocity.

**How it fits.**
- **Who calls it:** only [SECULR](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532).
- **Inputs:** `HD` ($`\log\rho`$), `HG` (gravity $`g`$), `HRU` (radius, unlogged), `OMEGA`, `M`.
- **Outputs:** in [`QUADRU_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/quadru_mod.f#L19-L31): `QUAD` (the quadrupole term per shell) and `GG` (a copy of $`g`$), read by [GETW](getw.f.md#getw) and [VCIRC](vcirc.f.md#vcirc).
- **Modules:** `QUADRU_MOD` (output); [`TRIDI_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/tridi_mod.f#L19-L35) as workspace for the tridiagonal solver (shared with `CCOEFT`, `CTRIDI`, `DCOEFT`, [MIXCOM](https://github.com/yreclab/yrec/blob/9568e13/src/mixcom.f#L2-L203), `TRIDIA`); constants from [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/constants_mod.f#L37-L75); `ISHORT` from [`IOUNITS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/iounits_mod.f#L19-L54), for the error message.

**The method.** The comment states the equation
```math
\frac{1}{r}\frac{d^2}{dr^2}(r\phi) - \frac{6\phi}{r^2} - 4\pi G\rho\frac{d\rho}{dP}\,\phi = -\frac{4\pi G}{3}\frac{r^2}{g}\frac{d}{dr}\left(\rho\Omega^2\right),
```
and the code discretizes, per point,
```math
\phi'' + \frac{2}{r}\phi' - \frac{6}{r^2}\phi - \frac{4\pi G}{g}\frac{d\rho}{dr}\,\phi = -\frac{4\pi G\,r^2}{3g}\,\frac{d(\rho\Omega^2)}{dr},
```
with $`\phi`$ = `QUAD` (with $`dP/dr = -\rho g`$, the sign of the $`d\rho/dr`$ term differs from that of the comment's first form, which is a slip, below). The code uses the model's $`d\rho/dr`$ directly, which needs only hydrostatic equilibrium to stand for $`\rho\,d\rho/dP`$, not the ideal gas law the comment cites ([lines 40–41](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L40-L41)) (settled from the code, Nov 9, 2026). Derivatives are centered on the smaller of the two neighboring intervals (weights `FPL`, `FMI`). Boundary conditions: $`\phi \to 0`$ at the center; at the surface, $`\phi \propto r^{-3}`$ outside the star ("D PHI/DR + 3 PHI/R = 0," [lines 91–101](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L91-L101)), applied through a point outside, $`\phi_{M+1} = (r_M/r_{M+1})^3\phi_M`$ (`FX`), with $`\tfrac{2}{r}\phi' = -6\phi/r^2`$ added to $`-6\phi/r^2`$, hence the $`-12/r^2`$ of `B(M)`. Outside the star ($`\rho = 0`$) the comment's own equation has the solutions $`r^2`$ and $`r^{-3}`$, so the decaying $`r^{-3}`$ of the surface condition is the right one, and the header's "VARIES AS 1/R**4" ([lines 45–47](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L45-L47)) is a slip; the two terms that the comment says "CANCEL" ([line 92](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L92)) add up, as they should (settled from the code, Nov 9, 2026). The tridiagonal system is solved by the Thomas algorithm ("from Numerical Recipes"); the run stops on a zero pivot (exit status 1), with a message naming the zone, to the terminal and the `.short` file.

**The comment's first form has the wrong sign.** Linearizing Poisson's equation with $`P' = -\rho\phi`$ gives $`\nabla^2\phi + 4\pi G\rho\,(d\rho/dP)\,\phi`$, and with hydrostatic equilibrium, $`dP/dr = -\rho g`$, the last term is $`-(4\pi G/g)(d\rho/dr)\,\phi`$: the code's `-C4PIG*DRHO/HG` ([lines 62–63](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L62-L63); [lines 83–84](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L83-L84)), and the sign of the comment's second form ("+4\*PI\*G\*RHO\*QUAD," [lines 38–39](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L38-L39), which lacks $`d\rho/dP`$). So the code is right, and the comment's first form, $`-4\pi G\rho\,(d\rho/dP)\,\phi`$ ([line 36](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L36)), has the sign slip (settled from the code, Nov 10, 2026).

At the first point, $`d\rho/dr`$ is divided by $`\Delta r = \min(r_1, r_2 - r_1)`$, not by $`r_2 - r_1`$ ([suspected bug 2](#b2)).

> **Question** ([line 61](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L61); [line 65](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L65)). **The central right-hand side.** The first row's right-hand side `D(1)` uses $`\Omega_1^2\,d\rho/dr`$ instead of $`d(\rho\Omega^2)/dr`$. Is this an intended approximation near the center?

## Bugs, by priority

2. **(never occurred)** **The central $`d\rho/dr`$ is divided by the wrong interval.** ([lines 54–56](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L54-L56); [line 61](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L61); [lines 72–77](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L72-L77)) At the first point, `DR = MIN(HRU(1),HRU(2)-HRU(1))` ([line 54](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L54)) and `DRHO = (EXP(CLN*HD(2))-EXP(CLN*HD(1)))/DR` ([line 61](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L61)): a difference over the interval $`r_2 - r_1`$ divided by $`\Delta r`$, while the interior weights its forward difference by `FPL = DR/DRPL` ([line 72](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L72); [lines 76–77](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L76-L77)). When $`r_1 \lt{} r_2 - r_1`$, $`\Delta r = r_1`$, and the central $`d\rho/dr`$ is too large by the factor $`(r_2 - r_1)/r_1`$. What follows: The $`d\rho/dr`$ terms of `B(1)` and of the right-hand side `D(1)` ([lines 62–65](https://github.com/yreclab/yrec/blob/9568e13/src/getqua.f#L62-L65)) would be wrong, and with them `QUAD` near the center. Only with rotation (`LROT`, off by default), and only on a grid whose first point lies closer to the center than to the second.

    **A possible fix:**

    ```diff
    --- a/src/getqua.f
    +++ b/src/getqua.f
    @@ -58,7 +58,10 @@
           DRI = 1.0D0/DR/HRU(1)
     C CENTRAL BOUNDARY CONDITION : QUADRUPOLE GOES TO ZERO.
           A(1) = 0.0D0
    -      DRHO = (EXP(CLN*HD(2))-EXP(CLN*HD(1)))/DR
    +C 11/10/26 KC via Claude
    +C code changed to divide by the interval R2-R1, not by DR, which is R1
    +C when R1 < R2-R1.
    +      DRHO = (EXP(CLN*HD(2))-EXP(CLN*HD(1)))/(HRU(2)-HRU(1))
           B(1) = -FAC*(FPL+FMI)+DRI*(FMI-FPL)-6.0D0/HRU(1)**2
          *        -C4PIG*DRHO/HG(1)
           C(1) = FPL*(FAC+DRI)
    ```

    **Checked by running YREC** (Nov 10, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Of the five cases run, only the rotating one, `testsuite/Test_m0p8feh+0p0GS98_rotp8p0d0p1mag1e4std_TAMS`, called GETQUA (the others were `testsuite/Test_m1p0feh+0p0GS98_base_TAMS`, `testsuite/Test_m0p3feh+0p0GS98_base_ZAMS`, `testsuite/Test_m1p4feh+0p0GS98_dif_TAMS`, and `examples/run_standard_solar_model/Test_solarcal_noGS_norot`). There the central row was set up 2,252 times, for models of 350 to 419 shells, with $`r_1/(r_2 - r_1)`$ from 16.0 to 17.9. The first point always lay farther from the center than from the second, so `DR` was $`r_2 - r_1`$ and the central $`d\rho/dr`$ the right forward difference; the condition $`r_1 \lt{} r_2 - r_1`$ never held. The fix was not run: With `DR` equal to $`r_2 - r_1`$ it computes the same number. What would reach it: a model whose first shell is closer to the center than to the second. Intent: none found.

### GETQUA

Solves the second-order ODE for the quadrupole moment with a tridiagonal solver (equation above); results in `QUADRU_MOD`.
