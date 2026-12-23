## Explanation

**Purpose.** `TPGRAD` decides whether a point is convective and gives its temperature gradient $`\nabla = d\ln T/d\ln P`$. It computes the radiative gradient, compares it with the adiabatic one (the Schwarzschild criterion), and in convective regions solves the mixing-length theory's cubic for the actual gradient and the convective velocity; on request it also gives the gradient's derivatives for the Henyey solution. Its comments assume that the equation of state and the opacity have been computed already.

**How it fits.**
- **Inputs:** arguments: $`\log T`$, $`T`$, $`\log P`$, $`P`$, $`\rho`$ (`D`), $`\log r`$, $`\log m`$ (`SL`), $`L/L_\odot`$ (`B`), the opacity $`\kappa`$ (`O`) and its derivatives, the equation-of-state quantities ($`\delta = -`$`QDT`, $`c_P`$ = `QCP`, $`\nabla_\mathrm{ad}`$ = `DELA`, and derivatives), the rotation factors `FPL`, `FTL`, $`\log T_\mathrm{eff}`$, and the mixing length `CMIXL` (set for each run by the main program, `CMIXL = CMIXLA(NK)`, and passed down by the callers). Through modules: the constants `CDELRL`, `CMIXL2`, `CMIXL3`, set by [SETUPS](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396), and `CC13` ([`CONSTANTS_MOD`](constants_mod.f.md)); the temperature above which MLT is skipped, `TGCUT`, the overshoot switch `LADOV` and the spot parameters `SPOTF`, `SPOTX`, `LSDEPTH` ([`NMLPAR_MOD`](nmlpar_mod.f.md)); the overshoot shells `IOV1`, `IOV2`, `IOVIM` ([`DPMIX_MOD`](dpmix_mod.f.md)); `ISHORT` ([`IOUNITS_MOD`](iounits_mod.f.md)).
- **Who calls it:** the routines that evaluate the physics at a point: [PHYSIC](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), [COEFFT](coefft.f.md#coefft), [QENV](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136), [SCONVEC](https://github.com/yreclab/yrec/blob/9568e13/src/sconvec.f#L4-L302) and [STARIN](starin.f.md#starin).
- **Outputs:** `LCONV`, `DELR` ($`\nabla_\mathrm{rad}`$), `DEL` ($`\nabla`$), `VEL` (the convective velocity, $`\mathrm{cm/s}`$), and with `LDERIV` the logarithmic derivatives of $`\nabla`$ (`QACT`, `QACP`, `QACR`). It sets `ALFMLT`, `PHMLT`, `CMXMLT` in [`PUALPHA_MOD`](pualpha_mod.f.md) to zero ([lines 77–79](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L77-L79)) and never computes them, so the pulsation output's mixing-length columns are zeros: [ENVINT](envint.f.md#envint) writes the three variables, and [WRTMOD](wrtmod.f.md#wrtmod) writes literal zeros in their place, "which were always zero" (settled from the code, Nov 9, 2026: [wrtmod.f, lines 310–315](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L310-L315), [coefft.f, lines 511–513](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L511-L513), [envint.f, lines 596–598](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L596-L598)).

**The method.**
1. **Radiative gradient.** With `CDELRL` = $`-\log(4\pi/3) - \log\sigma - \log 16`$ (from `SETUPS`),
   
   $$\displaystyle \nabla\_\mathrm{rad} = \frac{3\\,\kappa\\,L\\,P}{64\pi\\,\sigma\\,G\\,m\\,T^4}\\;\frac{f\_T}{f\_P},$$
   
   with $`L =`$ `B`$`\,L_\odot`$, and $`f_P`$, $`f_T`$ the rotational distortion factors.
2. **Radiative** if $`\nabla_\mathrm{rad} - \nabla_\mathrm{ad} \le 10^{-6}`$: $`\nabla = \nabla_\mathrm{rad}`$, $`v = 0`$; but inside an adiabatic overshoot region (`LADOV`, shell `IOVIM` between `IOV1` and `IOV2`) $`\nabla = \nabla_\mathrm{ad}`$. This is the Schwarzschild criterion, without the composition term $`\nabla_\mu`$; the YREC paper (§2.3.3) says the code "considers the Schwarzschild criterion for instability, not the Ledoux criterion," and semiconvection (`LSEMIC`, [SCONVEC](https://github.com/yreclab/yrec/blob/9568e13/src/sconvec.f#L4-L302)) is the option for $`\mu`$-gradient regions (settled from the YREC paper, Nov 9, 2026: [lines 80–93](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L80-L93)).

    > **Question** ([line 83](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L83)). **The threshold $`10^{-6}`$.** A point is radiative when $`\nabla_\mathrm{rad} - \nabla_\mathrm{ad} \le 10^{-6}`$, not $`\le 0`$. Is the margin meant to keep `LC` from flickering at a zone's edge from one iteration to the next, and does it shift the edges measurably?
3. **Convective:** above `TGCUT` (cores), $`\nabla = \nabla_\mathrm{ad}`$ and $`v = 10^{-11}`$, without MLT. The YREC paper (§2.3.3) gives the reason: "In convective cores the specific heat is quite high and there is an option to skip MLT calculations; in this case the adopted temperature gradient is the adiabatic one." The $`v = 10^{-11}\,\mathrm{cm/s}`$ set there is not a convective velocity, so `VEL` in these regions should not be used for overturn times or mixing.

    > **Question** ([lines 97–107](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L97-L107)). **Skipping MLT in cores.** Above `TGCUT` the gradient is set to $`\nabla_\mathrm{ad}`$ without solving the cubic. Deep in a convective core, $`\nabla - \nabla_\mathrm{ad}`$ would be tiny (of order $`10^{-7}`$ or less), so the skip should change the structure negligibly while saving time: Is that the reasoning, and has the effect been measured?
4. **Spots** (G. Somers 9/14): the radiative flux in convective regions is reduced, $`\nabla_\mathrm{rad} \to \nabla_\mathrm{rad}/(f x^4 + 1 - f)`$, with $`f`$ = `SPOTF`; the contrast $`x`$ is `SPOTX`, or with `LSDEPTH` varies with depth as the comment derives, $`x(T) = 1 - (1 - x_\mathrm{surf})\,T_\mathrm{amb}/T`$. The correction comes after the point is found convective (but see bug 1).

    The returned `DELR` stays uncorrected, while `DEL` and `VEL` use the corrected gradient; the derivatives of `DELDEL` are those of the corrected gradient, through the spot factor `SPFAC` and its derivative `DSPFT`.
5. **Mixing-length theory.** With $`g = Gm/r^2`$, $`H_p = P/(\rho g)`$, the mixing length $`\ell = \alpha H_p`$, with $`\alpha`$ = `CMIXL`, $`\phi = \alpha\,\kappa\rho H_p`$ (the optical thickness of an element), `CMIXL2` = 1/3 and `CMIXL3` = $`16\sqrt2\,\sigma`$:
   
   $$\displaystyle A\_1 = \frac{16\sqrt2\\,\sigma\\,T^3\kappa}{c\_P\\,(1 + \phi^2/3)\\,\sqrt{(\nabla\_\mathrm{rad} - \nabla\_\mathrm{ad})\\,g\\,\delta/H\_p}},\qquad A\_3 = \frac{3\phi^2}{4\\,(1 + \phi^2/3)\\,A\_1},$$
   
   and the cubic
   
   $$\displaystyle A\_3 V^3 + V^2 + A\_1 V - 1 = 0$$
   
   is solved for $`V`$ by a Newton iteration with a second-order correction (at most 25 steps, tolerance $`10^{-10}`$), starting from $`V = 1/A_1`$, or $`V = A_3^{-1/3}`$ when $`A_3 \gt{} 10^3`$. Then
   
   $$\displaystyle \nabla = \nabla\_\mathrm{ad} + (\nabla\_\mathrm{rad} - \nabla\_\mathrm{ad})\\,V(V + A\_1),\qquad v = V\\,\sqrt{\frac{g\\,\delta\\,\alpha^2 H\_p\\,(\nabla\_\mathrm{rad} - \nabla\_\mathrm{ad})}{8}} .$$
   
   This is mixing-length theory (Böhm-Vitense [1958](https://ui.adsabs.harvard.edu/abs/1958ZA.....46..108B), as the YREC paper, §2.3.3, says). From the code's constants, for $`\phi \gg 1`$ the factor $`1/(1 + \phi^2/3)`$ drops out and $`A_1 \to 2U/\sqrt{\nabla_\mathrm{rad} - \nabla_\mathrm{ad}}`$, with $`U = \dfrac{3acT^3}{c_P\rho^2\kappa\ell^2}\sqrt{\dfrac{8H_p}{g\delta}}`$ (with $`\ell = \alpha H_p`$ in $`\mathrm{cm}`$, $`ac = 4\sigma`$); $`V`$ is then the convective velocity in units of $`\sqrt{g\delta\ell^2(\nabla_\mathrm{rad} - \nabla_\mathrm{ad})/(8H_p)}`$. If the cubic does not converge, the point is taken as adiabatic, with a message. If $`A_1`$'s square root would be of a negative number, the run stops (`STOP 912`, "RUN ENDED"). The routine also computes `DELPM` and `RRR`, which nothing reads (unused?).

    > **Question** ([lines 148–156](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L148-L156); [line 170](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L170)). **Which variant of the theory.** The optically thin factor $`1/(1 + \phi^2/3)`$ and `CMIXL3` $`= 16\sqrt2\,\sigma`$ fix the variant of mixing-length theory; the calibrated $`\alpha`$ depends on it. Which published formulation do these constants follow? The factor looks like the correction for optically thin elements of the kind Henyey, Vardya & Bodenheimer ([1965](https://ui.adsabs.harvard.edu/abs/1965ApJ...142..841H)) introduced, and $`U`$ above like the efficiency in Kippenhahn, Weigert & Weiss's textbook: Are they?
6. **Derivatives** (`LDERIV`): of $`A_1`$, $`A_3`$ and $`V`$ with respect to $`\ln T`$, $`\ln P`$, $`\ln r`$, combined into those of $`\nabla`$.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html): above $`\log T`$ = `TGCUT` (default 6.9) convection is taken as adiabatic; `LADOV` (experimental) makes overshoot regions adiabatic. Starspots: `SPOTF` is the filling factor (default 0; 0.25 is the bound for active main-sequence stars), `SPOTX` the spots' temperature contrast (default 1; 0.85 is typical of sunspots; change it only if `SPOTF` > 0), and `LSDEPTH` lowers the contrast with depth, assuming a constant field, with no dramatic effect on the results.

## Bugs, by priority

1. **(never occurred)** **Spots can stop the run on a point that is convective without them.** ([lines 82–83](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L82-L83); [lines 127–135](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L127-L135); [lines 154–165](https://github.com/yreclab/yrec/blob/9568e13/src/tpgrad.f#L154-L165)) The Schwarzschild test uses $`\nabla_\mathrm{rad}`$ without the spot correction. For a point found convective, `DELDEL` is then recomputed with the spotted $`\nabla_\mathrm{rad}/(f x^4 + 1 - f)`$, which is smaller; if this makes `DELDEL` zero or negative (a point near a zone's edge, where $`\nabla_\mathrm{rad} - \nabla_\mathrm{ad}`$ is small), `TEST` is not positive and the run stops (`STOP 912`, "RUN ENDED"). Only with spots (`SPOTF` ≠ 0; the default is 0).

    **A possible fix** (one choice: treat the point as radiative with the spotted gradient):

    ```diff
    --- a/src/tpgrad.f
    +++ b/src/tpgrad.f
    @@ -131,7 +131,16 @@
              ELSE
                 DEEPX = SPOTX
              ENDIF
    +C 11/09/26 KC via Claude
    +C code changed to treat a point as radiative when the spot correction
    +C makes it stable, instead of stopping at the square root below.
              DELDEL = DELR/(SPOTF * DEEPX**4.0 + 1.0 - SPOTF) - DELA
    +         IF(DELDEL.LE.1.0D-6)THEN
    +            LCONV = .FALSE.
    +            DEL = DELR/(SPOTF * DEEPX**4.0 + 1.0 - SPOTF)
    +            VEL = 0.0D0
    +            GOTO 200
    +         ENDIF
           ENDIF
     C 11/10/26 KC via Claude
     C code changed to keep the spot factor S and its derivative d ln S/d ln T
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Of 34 runs (26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones), one is spotted, `testsuite/Test_m0p1feh+0p0GS98_spot25_ZAMS`: The spot correction was applied 1,418,129 times, at $`\log T`$ = 3.46 to 6.66, and `DELDEL` stayed at 0.0788 or more, so it never turned a point stable and the run never stopped there. YREC's other spotted cases (`testsuite/Test_m0p3feh+0p0GS98_spot25_ZAMS` and `testsuite/Test_m1p0feh+0p0GS98_spot25_ZAMS`) were not run; reaching it needs a spotted point near a zone's edge where the correction makes `DELDEL` vanish. (`KNOWN_ISSUES.md` mentions the spot recomputation as a place to check for a `DELDEL` that is `NaN`, not this case.)

### TPGRAD

The Schwarzschild test and the temperature gradient: radiative, adiabatic (cores, overshoot), or from the mixing-length cubic, with the convective velocity and, on request, the gradient's derivatives.
