## Explanation

**Purpose.** This file computes the nuclear energy generation rate at one point, its derivatives with respect to density and temperature, the rates of the individual reactions (for the abundance changes), the solar neutrino fluxes and, in hot cores, the neutrino energy losses. Its long header, mostly by John Bahcall (JNB, 1990–1997) and Marc Pinsonneault (MHP), documents the reaction data: rates from *Neutrino Astrophysics* (Bahcall [1989](https://ui.adsabs.harvard.edu/abs/1989neas.book.....B)) and the Solar Fusion Workshop (Adelberger et al. [1998](https://ui.adsabs.harvard.edu/abs/1998RvMP...70.1265A)), energy releases from Bahcall and Ulrich ([1988](https://ui.adsabs.harvard.edu/abs/1988RvMP...60..297B), RMP 60, 297), screening from Salpeter ([1954](https://ui.adsabs.harvard.edu/abs/1954AuJPh...7..373S)) and Graboske et al. ([1973](https://ui.adsabs.harvard.edu/abs/1973ApJ...181..457G)), $`\alpha`$ captures from Caughlan and Fowler ([1988](https://ui.adsabs.harvard.edu/abs/1988ADNDT..40..283C)), neutrino losses from Itoh et al. ([1996](https://ui.adsabs.harvard.edu/abs/1996ApJS..102..411I)) or an older fit.

**How it fits.**
- **Inputs:** the arguments `DL`, `TL` ($`\log\rho`$, $`\log T`$), the mass fractions `X`, `Y`, `XHE3`, `XC12`, `XC13`, `XN14`, `XO16`, `XO18`, `XH2`, and `IU` (the point's index, used to store the rates and for the deuterium cap). From the modules: the derivative factors `QS0E`, `QQS0EE` and the N15+p branch factors `FO16`, `FC12` ([`CROSS_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/cross_mod.f#L19-L29), set by [REMAP](https://github.com/yreclab/yrec/blob/7be4133/src/remap.f#L7-L297): all 1, or with `LNEWNUC` from the namelist's cross-sections and their derivatives); from [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/nmlpar_mod.f#L32-L279), the cross-section factors `SSTANDARD(17)`, `WEAKSCREENING` (0.03 by default), the cut-off temperatures `TCUT`, `LSNU` (compute neutrino fluxes) and `LNULOS1` (Itoh losses); `JCZ` ([`DEUTER_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/deuter_mod.f#L19-L33)) and `TAUCZ` ([`OVRTRN_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/ovrtrn_mod.f#L19-L30)) for the deuterium cap; `CLN`, `CC13`, `CC23` and `CAVOG` (Avogadro's number, $`1/m_u`$, for the deuterium rate) from [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/constants_mod.f#L37-L75).
- **Who calls it:** [COEFFT](coefft.f.md#coefft) (every point, every iteration), the main program ([main.f](main.f.md#file-level), for the neutrino fluxes and Be-7 of the output) and [YTIME](ytime.f.md#ytime) (the time step). main.f's call sits in a neutrino-table block switched off by a hard-coded `.FALSE.` ([main.f, line 463](https://github.com/yreclab/yrec/blob/7be4133/src/main.f#L463)), which passes an `IU` that main.f never sets ([main.f, lines 506–508](https://github.com/yreclab/yrec/blob/7be4133/src/main.f#L506-L508)); so the index never goes wrong in a run (settled from the code, Nov 9, 2026).
- **What it calls:** [NEUTRINO](https://github.com/yreclab/yrec/blob/7be4133/src/neutrino.f#L12-L62) (the Itoh et al. losses), when `LNULOS1`.
- **Outputs:**
  - arguments: `EPP1`, `EPP2`, `EPP3` (energy from the pp chain's branches), `ECN` (CNO), `E3AL` (triple alpha), `SUM1` (the total, $`\mathrm{erg\,g^{-1}\,s^{-1}}`$), `PEP`, `PET` (its derivatives), and per point `HR1`…`HR13` (the reaction rates, per $`\mathrm{Gyr}`$ per $`\mathrm{amu}`$) and `HF1` = $`f_3`$, `HF2` = $`f_1`$ (branching fractions); the abundance routines ([KEMCOM](kemcom.f.md#kemcom) and others) use the rates, per the comment; `EALPCA` (energy from $`\alpha`$ captures) and `ENU` (neutrino losses), read by COEFFT and YTIME right after their calls (main.f passes locals it does not use); `BE7MASSFRACTION`, set only with `LSNU` and read only by main.f, which keeps it between calls by its `SAVE`;
  - modules: `FLUX(10)` ([`FLUXES_MOD`](https://github.com/yreclab/yrec/blob/7be4133/src/fluxes_mod.f#L19-L29), neutrino fluxes at Earth per gram, read by COEFFT, main.f, [WRTOUT](wrtout.f.md#wrtout)).

**The method.**
1. **Screening.** With the mass fractions over 13 isotopes, $`\mu_I^{-1} = \sum X_i/A_i`$, $`\mu_e^{-1} = \sum Z_iX_i/A_i`$, $`\zeta = \sum Z_i^2X_i/A_i`$, and a degeneracy factor $`f'/f`$ (a fit to Salpeter's figure 1 in $`\log E_F/kT`$):
   
   $$\displaystyle \Lambda\_0 = 5.9426\times10^{-6}\\,T\_9^{-3/2}\sqrt{\rho/\mu\_I}, \qquad U\_\mathrm{weak} = Z\_1Z\_2\\,\Lambda\_0\\,\sqrt{\frac{\zeta + (f'/f)\\,\mu\_e^{-1}}{\mu\_I^{-1}}}.$$
   
   Weak screening (Salpeter 1954) if $`U_\mathrm{weak} \le`$ `WEAKSCREENING`; otherwise Graboske et al.'s intermediate form ($`U \le 2`$), or the strong form ($`U \ge 5`$ or where it is smaller). The rate is multiplied by $`e^{U}`$, with $`\partial U/\partial\ln\rho`$ and $`\partial U/\partial\ln T`$.

    > **Question** ([lines 668–679](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L668-L679)). **The default screening.** The code's default `WEAKSCREENING` = 0.03 uses weak screening only where $`U_\mathrm{weak} \le 0.03`$, so where $`U_\mathrm{weak}`$ exceeds 0.03 (in the solar core, a reader would expect) the pp and CNO rates take Graboske et al.'s intermediate form; the comment calls 0.03 the value for the standard solar model. The YREC paper (§2.3.4) says the default settings recommend weak screening for general use, and every test-suite run sets `WEAKSCREENING` = 30 (weak screening always). Which is meant to be the default, and how much does the choice change the solar calibration?
2. **pp chain and CNO** (reactions 1–7: pp, $`^3\mathrm{He}+{}^3\mathrm{He}`$, $`^3\mathrm{He}+{}^4\mathrm{He}`$, $`\mathrm{p}+{}^{12}\mathrm{C}`$, $`\mathrm{p}+{}^{13}\mathrm{C}`$, $`\mathrm{p}+{}^{14}\mathrm{N}`$, $`\mathrm{p}+{}^{16}\mathrm{O}`$), in the form of *Neutrino Astrophysics* eq. 3.14 and Fowler, Caughlan and Zimmerman:
   
   $$\displaystyle r\_j = \rho\left\[T\_9^{-2/3} + Q\_1T\_9^{-1/3} + s'\_j(Q\_2 + Q\_3T\_9^{1/3}) + s''\_j(Q\_4T\_9^{2/3} + Q\_5T\_9)\right\]\exp\\!\left(Q\_6T\_9^{-1/3} + Q\_7 + (Q\_8T\_9)^2 + U\_j\right)S\_j,$$
   
   where $`T_9 = T/10^9\,\mathrm{K}`$; $`Q_6T_9^{-1/3}`$ is $`-\tau`$, the comments' TAU of *Neutrino Astrophysics* eq. 3.10 ("NOTE Q6 IS NEGATIVE"), $`Q_7`$ "the constant in front of the reaction rate," a logarithm that carries $`-\ln S_0`$ ($`S_0`$ in $`\mathrm{keV\,b}`$), $`-\ln(A_0A_1)`$ and $`-\ln(1+\delta_{01})`$ by the comments' formula, $`Q_1`$–$`Q_5`$ the terms of the expansion of $`S(E)`$ about the Gamow peak (from $`S'`$ and $`S''`$), and $`Q_8`$ a high-temperature cutoff (zero for these reactions); $`S_j`$ = `SSTANDARD(J)` is a dimensionless factor on the reference cross section (1 for the coded value; the comments list the sets that reproduce published solar models, such as BP03 or the Gran Sasso 2009 values); $`s'`$, $`s''`$ = `QS0E`, `QQS0EE` (user factors on the S-factor derivatives, MHP 8/14), and the logarithmic derivatives `DRATRO`, `DRATT` (the temperature derivative of the bracket carries the same factors $`s'_j`$, $`s''_j`$).
3. **Branchings.** $`^7\mathrm{Be}`$: electron capture against proton capture (with its own screening), $`f_1`$, $`f_2`$; $`^{15}\mathrm{N}+\mathrm{p}`$: ($`p,\alpha`$) against ($`p,\gamma`$), $`f_3`$, $`f_4`$.
4. **$`\alpha`$ captures** (above `TCUT(4)`): $`^{13}\mathrm{C}(\alpha,\mathrm{n})`$, $`^{12}\mathrm{C}(\alpha,\gamma)`$, $`^{14}\mathrm{N}(\alpha,\gamma)`$, and triple alpha, $`r_{3\alpha} \propto \rho^2T_9^{-3}e^{-4.4027/T_9}`$.
5. **Deuterium burning** (if $`X_D \gt{} 10^{-11}`$, and like every rate here only above `TCUT(1)`: below it the routine zeroes all rates, the deuterium rate included, before reaching this block; the documentation calls the default `TCUT(1)` = 6.5 "bad for D burning in preMS," and every test-suite run sets `TCUT(1)` = 5.5), as in [DEUTRATE](deutrate.f.md#deutrate) (the rate $`\propto T_9^{-2/3}`$, times $`N_A/A_D`$ = `CAVOG/ANUC(3)`), with $`Q = 5.494\,\mathrm{MeV}`$; its logarithmic temperature derivative `QRTDEUT` is that of the same form. In the convective envelope (`IU` $`\ge`$ `JCZ`), when `TAUCZ` $`\gt{} 1`$, the rate is capped so that $`r X \le (N_A/A_D)/\tau_\mathrm{cz}`$ (`RDEUTMAX`).

    > **Question** ([line 537](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L537); [nmlpar_mod.f, line 182](https://github.com/yreclab/yrec/blob/7be4133/src/nmlpar_mod.f#L182)). **The default `TCUT(1)`.** All rates, deuterium burning included, are zero for $`\log T \le`$ `TCUT(1)`, 6.5 by default, which the documentation calls "bad for D burning in preMS" and the test suite sets 5.5 everywhere. Should the default be lowered, or the deuterium term be taken out of the gate? The same cut stops pp burning and $`^3\mathrm{He}`$ production below $`\log T = 6.5`$, which a reader would expect to matter for the $`^3\mathrm{He}`$ profile of the Sun's outer core and for stars near the hydrogen-burning limit (the test suite's $`0.1\,M_\odot`$ run), whose central temperature is close to it.
6. **Energy.** $`\epsilon_j = r_j X_aX_b\,Q_j`$, with the $`Q`$ values in $`\mathrm{MeV}`$ net of neutrino losses: for example 6.664 for pp, 12.860 for $`^3\mathrm{He}+{}^3\mathrm{He}`$, and $`1.586 + 17.394f_1 + 11.499f_2`$ for $`^3\mathrm{He}+{}^4\mathrm{He}`$. A comment beside the pp value records a 1997 lowering by $`0.002\,\mathrm{MeV}`$ for a better estimate of the neutrino energy loss; the code does not say which reactions the $`6.664\,\mathrm{MeV}`$ covers ([line 979](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L979)). Then `SUM1` $`= \sum\epsilon_j`$, `PEP` $`= \sum\epsilon_j\,\partial\ln r_j/\partial\ln\rho`$, `PET` likewise in $`T`$: absolute derivatives, $`\partial\epsilon/\partial\ln\rho`$ and $`\partial\epsilon/\partial\ln T`$, which is how COEFFT uses them.

    > **Question** ([lines 973–979](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L973-L979); [line 576](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L576)). **What the pp $`Q`$ value covers.** The value $`6.664\,\mathrm{MeV}`$ matches $`\mathrm{p}+\mathrm{p}\to\mathrm{d}`$ followed at once by $`\mathrm{d}+\mathrm{p}\to{}^3\mathrm{He}`$, net of the pp neutrino's mean energy: $`1.442 - 0.265 + 5.494 \approx 6.67\,\mathrm{MeV}`$ (only the $`5.494\,\mathrm{MeV}`$ of $`\mathrm{d}+\mathrm{p}`$ is in the code, as deuterium's `QDEUT`; [KEMCOM](kemcom.f.md#kemcom)'s $`-3r_1X^2`$ does take three protons per pp reaction). Is that what 6.664 stands for, and where does the $`0.007\,\mathrm{MeV}`$ difference come from (the comment accounts for $`0.002\,\mathrm{MeV}`$)? If so, the deuterium made by the pp reaction is taken to burn at once, and step 5 burns only the deuterium already present, so that nothing is counted twice: is that the intent?

    **The derivatives returned are absolute.** The comment "MHP 5/90 CHANGE DERIVATIVES TO BE D LN EPS/D LN RHO AND D LN EPS/D LN T" ([lines 1056–1057](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1056-L1057)) describes the commented-out lines below it, which divided by `SUM1` ([lines 1058–1061](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1058-L1061)); the code returns `PEP = SUM2`, `PET = SUM3` ([lines 1062–1063](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1062-L1063)), sums of `DG(I)` times the logarithmic derivatives of the rates ([lines 1031–1033](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1031-L1033)), so the absolute derivatives $`\partial\epsilon/\partial\ln\rho`$ and $`\partial\epsilon/\partial\ln T`$, and the comment is stale.

    > **Question** ([line 753](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L753); [lines 1043–1049](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1043-L1049); [lines 1069–1071](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1069-L1071)). **Hard-coded thresholds.** Rates below $`10^{-30}`$ (before the abundances multiply them) and $`10^{-5}`$ (after the energies are summed) are set to zero; `SUM1` $`\le 10^{-12}`$ zeroes `PEP`, `PET` and the `EG` array (so the neutrino fluxes), but keeps `SUM1` itself and the `DG` array (so `EPP1`, `ECN`, …). Are these still appropriate, and should `SUM1` be zeroed too?
7. **Rates for the abundances:** `HR`$`_j`$ = $`r_j C_{21}`$, with $`C_{21}`$ = ($`\mathrm{s}`$ per $`10^9\,\mathrm{yr}`$) $`\times`$ ($`\mathrm{amu}`$ in $`\mathrm{g}`$), per the comment.
8. **Neutrino fluxes** (if `LSNU` and $`X \gt{} 10^{-6}`$): pp, pep, hep, $`^7\mathrm{Be}`$, $`^8\mathrm{B}`$, $`^{13}\mathrm{N}`$, $`^{15}\mathrm{O}`$, $`^{17}\mathrm{F}`$ and two "fictional" diagnostics, per gram at $`1\,\mathrm{AU}`$, in $`10^{10}\,\mathrm{cm^{-2}\,s^{-1}}`$.
9. **Neutrino losses** (above `TCUT(5)`): from [NEUTRINO](https://github.com/yreclab/yrec/blob/7be4133/src/neutrino.f#L12-L62) (Itoh et al. 1996) or the older fits for pair, photo- and plasma neutrinos; the loss is subtracted from `SUM1` and its derivatives from `PEP`, `PET`.

    > **Question** ([line 1228](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1228); [nmlpar_mod.f, line 182](https://github.com/yreclab/yrec/blob/7be4133/src/nmlpar_mod.f#L182)). **Neutrino losses only above `TCUT(5)`.** Plasma, photo-, and pair-neutrino losses are computed only above $`\log T`$ = 7.5 (default and test suite). Is that low enough for the degenerate helium cores of low-mass red giants, where plasma neutrinos cool the center and move the helium ignition off center?

**Design.** About half the file is comments: the history of every constant, and sets of `SSTANDARD` from published solar models (BP92, BP95, BP03, Gran Sasso 2009, …). Reactions 8–13 are partly "holdovers from the earlier Yale code"; 9 and 13 are zeroed.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html): `TCUT(1)` (default 6.5) is the $`\log T`$ above which $`\epsilon_\mathrm{nuc}`$ is computed (too high for deuterium burning on the pre-main sequence); `LSNU` computes the solar neutrino fluxes; `WEAKSCREENING` (0.03) is the threshold for weak screening of the rates; `LNULOS1`, listed among the legacy options, uses the neutrino losses of Itoh et al. (1996).

**Changed since `rp_1`.** `EALPCA`, `ENU` (formerly `/NEWEPS/`) and `BE7MASSFRACTION` (formerly `/BE7/`) are now arguments, the last three; `DSNUDT`, `DSNUDD` (formerly `/NULOSS/`, read nowhere else) are locals; the constants given in single precision (the reaction and screening coefficients, the $`Q`$ values, `C21`, `CONVERT`, the neutrino-loss fits) are now double precision, and the exponents `0.6666667` and `0.666667` are now `CC23`, exactly 2/3, so results change slightly (probably in about the seventh digit); COMMON blocks to modules, `IMPLICIT NONE`.

**Changed since `09c3b9b`.** The deuterium rate now goes as $`T_9^{-2/3}`$ (`T9M23`, not `T9P23`), matching its derivative `QRTDEUT`, and uses `CAVOG` from `CONSTANTS_MOD` in place of $`6.023\times10^{23}`$, in the rate and in the cap `RDEUTMAX`; DEUTRATE now uses the same constants, which settles former question 4. In the pp/CNO loop, `DRATT` now multiplies the $`Q_3`$ term by `QS0E(I)` and the $`Q_4`$, $`Q_5`$ terms by `QQS0EE(I)`, as the rate does, which settles former question 9. Former questions 5–8 are now 4–7.

**Changed since `a8a5950`.** The energy deposited by $`^{14}\mathrm{N}(\alpha,\gamma){}^{18}\mathrm{F}(e^+\nu){}^{18}\mathrm{O}`$ (`DG(11)`, which enters `SUM1`, its derivatives, and `EALPCA`) is now $`5.646\,\mathrm{MeV}`$, not 5.815: the code's comment derives it as $`Q`$ = $`6.071\,\mathrm{MeV}`$ (AME2020 mass excesses) less the mean neutrino energy, $`0.425\,\mathrm{MeV}`$, where 5.815 had subtracted the mean positron energy. `ENGHE3` and `HE3ALL`, which fed only COEFFT's never-read arrays, are no longer set, and `GRAB_MOD` (removed since `a8a5950`) is no longer used.

## Bugs, by priority

1. **(changes results, small)** **Checked by KC** (Nov 10, 2026). **The Itoh branch replaces the temperature derivative by the density derivative.** ([lines 1255–1256](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1255-L1256)) With `LNULOS1`, `PEP = PEP + DSNUDD` is followed by `PET = PEP + DSNUDT`, so `PET` becomes the density derivative of $`\epsilon`$ plus the loss's temperature term; `PET = PET + DSNUDT` is almost certainly meant. What follows: `PET` (COEFFT's `QET`) enters the derivative of the luminosity equation, `QLT` ([coefft.f, line 319](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L319)), so the Henyey matrix is wrong wherever $`\log T \gt{}`$ `TCUT(5)` (7.5), which can slow or stop the convergence (a converged model satisfies the equations themselves, which do not use `PET`); in rotating runs COEFFT also stores it as `SQET` ([coefft.f, line 487](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L487)), which SETUPV reads as a value ([setupv.f, line 439](https://github.com/yreclab/yrec/blob/7be4133/src/setupv.f#L439)). `LNULOS1` is off by default (a legacy option in the documentation), but 41 of the 51 test-suite runs set it ("recommended to be set to TRUE").

    **A possible fix:**

    ```diff
    --- a/src/engeb.f
    +++ b/src/engeb.f
    @@ -1252,8 +1252,11 @@
               SUM1 = SUM1 + ENU
     
     
    +C 11/09/26 KC via Claude
    +C code changed to add the neutrino loss's temperature derivative to
    +C PET, not to PEP.
               PEP = PEP + DSNUDD
    -          PET = PEP + DSNUDT
    +          PET = PET + DSNUDT
     
     
     *****************************************************************
    ```

    **How the code itself shows it.** Every other line that adds to `PEP` or `PET` updates each from itself: [line 1255](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1255) sets `PEP = PEP + DSNUDD`, and the older neutrino branch ends `PET = PET - QETNX` and `PEP = PEP - QEDNX` ([lines 1314–1315](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1314-L1315)); the burning sums set the two separately, `PEP = SUM2` and `PET = SUM3` ([lines 1062–1063](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1062-L1063)), the sums of `DG(I)*DRATRO(I)` and `DG(I)*DRATT(I)` over the reactions ([lines 1029–1033](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1029-L1033)). The caller keeps the two apart: COEFFT forms `QLT = QLT + QET + QED*QDT` and `QLP = QLP + QED*QDP` ([coefft.f, lines 319–320](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L319-L320)), where `QET` is this routine's `PET` and `QED` its `PEP` ([coefft.f, line 287](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L287)), so the density derivative already reaches `QLT` through `QED*QDT`; with [line 1256](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1256) as written, it reaches `QLT` a second time through `QET`. Only [line 1256](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1256) assigns `PET` from `PEP`, `PET = PEP + DSNUDT`, though the term it adds, `DSNUDT` ([line 1248](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1248)), is the loss's temperature derivative.

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Of 34 runs (26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones), the four that set `LNULOS1` and pass $`\log T`$ = 7.5 took the branch, at $`\log T`$ = 7.5 to 8.07: `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` (33,460,185 times), `examples/class_exercises/exercise_4/Grid_m4p0feh+0p0GS98_std25_TAMS` (101,222), and the rotating `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` and `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS` (32,030 and 10,622). The overwritten `PET` differed from `PEP` by more than 1% in nearly every call of the first case (33,648,973 of 33,657,980, counted in its run with the fix of [neutrino.f, suspected bug 1](neutrino.f.md#b1)) and in every call of the others. With the fix, the two rotating cases keep their 761 and 546 models and end ages; $`\log L`$ moves by up to $`4.14\times10^{-6}`$ and $`1.83\times10^{-5}\,\mathrm{dex}`$, against $`1.09\times10^{-7}`$ and $`1.58\times10^{-8}\,\mathrm{dex}`$ for a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$): a real effect, but a small one. The giant-branch case was not run with the fix. Intent: 246 namelists (114 outside `startmodels/`) say of `LNULOS1` "check these and ensure that they work, then default to TRUE"; nothing says this line is meant.

    **Run again for the pull requests**, on another computer (OSC's Cardinal cluster, Dec 7–8, 2026), the same null change (nearly every opacity times $`1 + 10^{-10}`$) moves the last models of `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS`, at hydrogen exhaustion, by $`7.95\times10^{-5}\,\mathrm{dex}`$ in $`\log L`$; the null change's $`1.58\times10^{-8}`$ above is not reproduced. The fix acts only in those models ($`8.0\times10^{-5}\,\mathrm{dex}`$; while the central X is above 0.05 it leaves the track unchanged), so on that case it is within the noise. It moves `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` by $`4.1\times10^{-6}\,\mathrm{dex}`$ in $`\log L`$, against a noise of $`10^{-8}`$ there.


2. **(changes results, small)** **Checked by KC** (Nov 10, 2026). **Relative derivatives added to absolute ones in the Itoh branch.** ([lines 1247–1249](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1247-L1249); [lines 1255–1256](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1255-L1256)) `DSNUDT = -DSNUDT*T/ENU` and `DSNUDD = -DSNUDD*D/ENU` make the loss's derivatives relative, $`\partial\ln\epsilon_\nu/\partial\ln T`$, and they are then added to `PET`, `PEP`, which are absolute, $`\partial\epsilon/\partial\ln T`$ (step 6). The older branch adds absolute terms (`QETNX`, `QEDNX`, [lines 1314–1315](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1314-L1315)). What follows: the same reach as for [suspected bug 1](#b1) (the Henyey matrix above `TCUT(5)`, and `SQET` in rotating runs), with `LNULOS1`. The division by `ENU` also fails where NEUTRINO returns `SNU` = 0.

    **A possible fix** (with the fix of [suspected bug 1](#b1), `PET = PET + DSNUDT`):

    ```diff
    --- a/src/engeb.f
    +++ b/src/engeb.f
    @@ -1244,9 +1244,12 @@
               CALL NEUTRINO(T,D,X,Y,ZC,ZO,SNU,DSNUDT,DSNUDD)
     
     
    +C 11/09/26 KC via Claude
    +C code changed to keep the neutrino loss's derivatives absolute,
    +C d ENU/d ln T and d ENU/d ln rho, as PEP and PET are.
               ENU = -SNU
    -          DSNUDT = -DSNUDT*T/ENU
    -          DSNUDD = -DSNUDD*D/ENU
    +          DSNUDT = -DSNUDT*T
    +          DSNUDD = -DSNUDD*D
     
     
               SUM1 = SUM1 + ENU
    ```

    **How the code itself shows it.** `PEP` and `PET` are absolute derivatives, in the units of $`\epsilon`$: [lines 1062–1063](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1062-L1063) set them to `SUM2` and `SUM3`, which [lines 1029–1033](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1029-L1033) define as sums of `DG(I)` times each rate's logarithmic derivative, not divided by `SUM1`; the older form that divided, `PET=SUM3/SUM1+PDT*PEPD` with `PEPD=SUM2/SUM1`, is commented out ([lines 1059–1061](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1059-L1061)). COEFFT uses them so: It sets `E = SUM1` ([coefft.f, line 293](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L293)), `QL = E` and `QLT = QLT + QET + QED*QDT` ([coefft.f, lines 318–319](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L318-L319)), and scales `QL`, `QLP`, and `QLT` by the same `CCCQL` ([coefft.f, lines 369–372](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L369-L372)). The older neutrino branch subtracts absolute terms too: `QETNX` and `QEDNX` are logarithmic derivatives times the losses `EX1`, `EX2`, and `EX3` ([lines 1301–1311](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1301-L1311)). NEUTRINO returns "the derivatives of the loss with respect to the temperature and density" ([neutrino.f, lines 7–8](https://github.com/yreclab/yrec/blob/7be4133/src/neutrino.f#L7-L8)), so `-DSNUDT*T` is already $`\partial\epsilon_\nu/\partial\ln T`$, as the fix keeps it. The comment "CHANGE DERIVATIVES TO BE D LN EPS/D LN RHO AND D LN EPS/D LN T" ([lines 1056–1057](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1056-L1057)) describes the commented-out form, not the lines below it: Are `PEP` and `PET` meant to be absolute, as COEFFT uses them?

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The branch ran in the same four cases and calls as for [suspected bug 1](#b1) (the four runs that set `LNULOS1` and pass $`\log T`$ = 7.5, from 10,622 to 33,460,185 times a run, at $`\log T`$ = 7.5 to 8.07), with the loss `SNU` between $`5.61\times10^{-5}`$ and $`6.99\,\mathrm{erg\,g^{-1}\,s^{-1}}`$, never zero, so the division by `ENU` never failed; the relative derivatives differed from the absolute ones in every call. With this fix alone (the fix of [suspected bug 1](#b1), `PET = PET + DSNUDT`, not applied; the two were not run together), the two rotating $`2\,M_\odot`$ cases (`testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` and `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS`) keep their models and end ages. In `IES1` the track's changes ($`\log L`$ up to $`3\times10^{-8}\,\mathrm{dex}`$) are within the noise ($`1.09\times10^{-7}`$); in `IES2` $`\log T_c`$ moves by $`3.5\times10^{-7}\,\mathrm{dex}`$, against $`1.72\times10^{-8}`$ for the null change: above the noise, but tiny. While [suspected bug 1](#b1) stands (`PET = PEP + DSNUDT` sets `PET` from the density derivative `PEP`), `PET` takes this term only on top of `PEP`, so its full effect waits for that fix.

    **Run again for the pull requests**, on another computer (OSC's Cardinal cluster, Dec 7–8, 2026), the same null change (nearly every opacity times $`1 + 10^{-10}`$) moves the last models of `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS`, at hydrogen exhaustion, by $`7.95\times10^{-5}\,\mathrm{dex}`$ in $`\log L`$ and by $`5.67\times10^{-5}`$ in central $`\log T`$; the null change's $`1.72\times10^{-8}`$ in $`\log T_c`$ above is not reproduced. The fix acts only in those models ($`7.95\times10^{-5}\,\mathrm{dex}`$ in $`\log L`$, $`5.7\times10^{-5}`$ in $`\log T_c`$), so on that case it is within the noise. It moves `testsuite/Test_m2p0_feh+0p0_vzams150_IES1_TAMS` by $`7\times10^{-8}`$ in $`\log T_\mathrm{eff}`$ and $`1.3\times10^{-7}`$ in $`\log T_c`$, against a noise of $`10^{-8}`$ there.


3. **(changes results, small)** **Checked by KC** (Nov 10, 2026). **The $`\alpha`$ captures' temperature derivatives.** ([lines 896–898](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L896-L898); [lines 909–912](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L909-L912); [lines 925–927](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L925-L927)) For reactions 8, 10 and 11, `DRATT = DSCT + RHO/RATE*(…)` divides the derivative of the bracket by the whole rate, which includes the constant ($`\sim10^{22}`$) and $`e^U`$, not by the bracket alone; `DRATT` is then close to the screening term `DSCT` only. Also, in reaction 10, the derivatives of $`R_1^2`$ and $`R_2^2`$ lack a factor $`T_9^{-2/3}`$ ([lines 910–911](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L910-L911)); in reaction 8, the terms of `A2`…`A5` lack the factor $`T_9^{-3/2}`$ that multiplies them in the rate ([line 892](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L892); [lines 897–898](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L897-L898)). The rates themselves are right. What follows: above `TCUT(4)` (7.7, on by default), `PET` misses most of the temperature dependence of $`^{13}\mathrm{C}(\alpha,\mathrm{n})`$, $`^{12}\mathrm{C}(\alpha,\gamma)`$ and $`^{14}\mathrm{N}(\alpha,\gamma)`$, with the same reach as for [suspected bug 1](#b1) (the Henyey matrix, and `SQET` in rotating runs).

    **A possible fix:**

    ```diff
    --- a/src/engeb.f
    +++ b/src/engeb.f
    @@ -893,9 +893,14 @@
           DRATRO(8)=1.0D0+DSCR(8)
           DR1 = CC13*(-2.0D0*T9M23-0.0129D0*T9M13+0.184D0*T9P13)
           DA1 = A1*(CC13*32.329D0*T9M13 - 2.0D0*(T9/1.284D0)**2)
    -      DRATT(8) = DSCT(8)+RHO/RATE(8)*(DR1*A1 + R1*DA1 +
    +C 11/09/26 KC via Claude
    +C code changed to divide the derivative of each bracket by the
    +C bracket, not by the rate, and to add the factors T9M32 (reaction 8)
    +C and T9M23 (reaction 10) that the rates' terms carry.
    +      DRATT(8) = DSCT(8)+(DR1*A1 + R1*DA1 + T9M32*(
          *           A2*(9.373D0*T9M1-1.5D0)+A3*(11.873D0*T9M1-1.5D0)+
    -     *           A4*(20.409D0*T9M1-1.5D0)+A5*(29.283D0*T9M1-1.5D0))
    +     *           A4*(20.409D0*T9M1-1.5D0)+A5*(29.283D0*T9M1-1.5D0)))
    +     *           /(A1*R1+T9M32*(A2+A3+A4+A5))
     C C12(ALPHA,GAMMA)O16
           R1 = 1.0D0/(1.0D0+0.0489D0*T9M23)
           R2 = 1.0D0/(1.0D0+0.2654D0*T9M23)
    @@ -906,10 +911,11 @@
           A5 = 1.43D-2*T9**5*EXP(-15.541D0*T9M1)
           RATE(10) = 1.25388D22*RHO*EXP(UTOT(10))*(A1*(A2+A3)+A4+A5)
           DRATRO(10) = 1.0D0+DSCR(10)
    -      DRATT(10) = DSCT(10)+RHO/RATE(10)*(A1*((CC13*32.120D0*T9M13-2.0D0)*
    -     *            (A2+A3)+A2*(R1*CC13*0.1956D0-2.0D0*(T9/3.496D0)**2)+A3*
    -     *            (CC13*1.0616D0*R2))+A4*(27.499D0*T9M1-1.5D0)+A5*
    -     *            (5.0D0+15.541D0*T9M1))
    +      DRATT(10) = DSCT(10)+(A1*((CC13*32.120D0*T9M13-2.0D0)*
    +     *            (A2+A3)+A2*(R1*CC13*0.1956D0*T9M23-2.0D0*
    +     *            (T9/3.496D0)**2)+A3*(CC13*1.0616D0*R2*T9M23))+
    +     *            A4*(27.499D0*T9M1-1.5D0)+A5*(5.0D0+15.541D0*T9M1))
    +     *            /(A1*(A2+A3)+A4+A5)
     C N14(ALPHA,GAMMA)F18 + F18=>O18+EPLUS+NU
           R1 = T9M23+0.012D0*T9M13+1.45D0+0.177D0*T9P13+1.97D0*T9P23
          *     +0.406D0*T9
    @@ -922,9 +928,9 @@
           DR1 = CC13*(-2.0D0*T9M23-0.012D0*T9M13+0.177D0*T9P13+
          *      3.94D0*T9P23)+0.406D0*T9
           DA1 = A1*(CC13*36.031D0*T9M13-2.0D0*(T9/0.881D0)**2)
    -      DRATT(11) = DSCT(11)+RHO/RATE(11)*(DR1*A1+R1*DA1+A2*
    +      DRATT(11) = DSCT(11)+(DR1*A1+R1*DA1+A2*
          *            (2.798D0*T9M1-1.5D0)+A3*(5.054D0*T9M1-1.5D0)+
    -     *            A4*(12.310D0*T9M1-CC23))
    +     *            A4*(12.310D0*T9M1-CC23))/(A1*R1+A2+A3+A4)
     C TRIPLE ALPHA
           RATE(12) = 1.565315D21*RHO**2*T9M1*T9M2*2.79D-8*
          *           EXP(-4.4027D0*T9M1+UTOT(12))
    ```

    **How the code itself shows it.** The header defines `DRATT` as the "LOGARITHMIC DERIVATIVE OF RATE WITH RESPECT TO TEMPERATURE" ([lines 737–738](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L737-L738)). The first seven reactions divide the derivative of the bracket `R1` by `R1` itself ([lines 763–765](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L763-L765)), and the triple alpha's is written out, `DRATT(12) = -3.0D0+DSCT(12)+4.4027D0*T9M1` ([line 932](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L932)); neither divides by `RATE`, which carries the constant, `RHO`, and `EXP(UTOT(8))` ([line 892](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L892); [line 907](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L907); [line 920](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L920)). Reaction 11 shows the form the `-1.5D0` terms need: There `T9M32` is inside `A2` and `A3` ([lines 917–918](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L917-L918)), so `A2*(2.798D0*T9M1-1.5D0)` ([lines 925–926](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L925-L926)) is the derivative of `A2`. In reaction 8 `T9M32` stays outside, multiplying `(A2+A3+A4+A5)` ([line 892](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L892)), yet [lines 897–898](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L897-L898) write `A2*(9.373D0*T9M1-1.5D0)`, whose `-1.5D0` is the derivative of that very factor. In reaction 10, `CC13*0.1956D0` and `CC13*1.0616D0` ([lines 910–911](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L910-L911)) are $`\tfrac43 \times 0.0489`$ and $`\tfrac43 \times 0.2654`$, the coefficients of `T9M23` in $`d\ln R_1^2/d\ln T_9`$ and $`d\ln R_2^2/d\ln T_9`$ from [lines 900–901](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L900-L901), so `T9M23` itself is what is missing.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The derivatives were computed in seven runs, at $`\log T`$ = 7.73 to 8.40, up to 38,887,520 times (in YREC's `examples/run_from_zahb_to_tahb/ZAHB_m1p0feh+0p0_TAHB` run with `FLIV95` changed to `op05/AAG2021zx0.0187.tab`), and the $`\alpha`$ captures carried more than 1% of the energy in most of these calls (9,139,604 of 9,260,568 in `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`; all 12,095,802 in `sample_cases/UpperMS/Sample_m9p0feh+0p0GS98_none_TAHB`). With the fix, the rotating `testsuite/Test_3Msolar_GS_rot_gray_OPALSCV_SF2_GS98_OP_CF10_RGp2diffrotI3cz2` moves $`\log L`$ by up to $`0.00896\,\mathrm{dex}`$ and central $`Y`$ by 0.0155, against 0.00758 and 0.0139 for a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$): within the noise. In `testsuite/Test_m0p95feh+0p0_GN93_TAHB` (966 models, the same end age), $`\log L`$ moves by up to $`2.76\times10^{-5}\,\mathrm{dex}`$, $`\log T_c`$ by $`8.32\times10^{-6}`$, and central $`Y`$ by $`5.93\times10^{-6}`$, against $`1.67\times10^{-7}`$, $`3.78\times10^{-8}`$, and $`8.08\times10^{-9}`$ for the null change: a real effect, but a small one, as for [suspected bug 1](#b1). `PET` enters the Newton matrix, which a converged model depends on only within the tolerance, so its effect is small, as is that of [suspected bug 1](#b1), which also changes `PET`.

4. **(not reached)** **The low-temperature path returns stale values.** ([lines 537–550](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L537-L550); [lines 1081–1095](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1081-L1095); [lines 1132–1219](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L1132-L1219)) Below `TCUT(1)` the routine jumps to label 200 without setting `SUM1` (an argument, so the caller gets back its own value), `F1`, `F3` (locals kept by `SAVE`, so `HF1`, `HF2` get the last burning point's branchings), or `RHO`, `T9` and the screening terms ([lines 555–564](https://github.com/yreclab/yrec/blob/7be4133/src/engeb.f#L555-L564)), which with `LSNU` enter `FLUX(3)`. No caller takes this path today: COEFFT calls only above `TCUT(1)` ([coefft.f, line 281](https://github.com/yreclab/yrec/blob/7be4133/src/coefft.f#L281)), YTIME at the hottest point of a model with $`\log\rho_c \ge 5`$ and at points above `TCUT(4)` ([ytime.f, line 69](https://github.com/yreclab/yrec/blob/7be4133/src/ytime.f#L69); [ytime.f, line 148](https://github.com/yreclab/yrec/blob/7be4133/src/ytime.f#L148)), and main.f's call is switched off ([main.f, line 463](https://github.com/yreclab/yrec/blob/7be4133/src/main.f#L463)). A new caller would get the stale values.

    **A possible fix:**

    ```diff
    --- a/src/engeb.f
    +++ b/src/engeb.f
    @@ -534,6 +534,9 @@
     C SET RATES EQUAL TO ZERO FOR THE LOG_10(T) < 6.0.
     C REPLACED FIXED 1 MILLION K THRESHOLD WITH TCUT(1).
     C      IF(TL.LE.6.0) THEN
    +C 11/09/26 KC via Claude
    +C code changed to return zero energy, branchings and neutrino fluxes
    +C below TCUT(1), not values left from an earlier call.
           IF(TL.LE.TCUT(1)) THEN
     C MHP 5/02 DEUTERIUM BURNING
              DGDEUT = 0.0D0
    @@ -541,6 +544,9 @@
              EN = -20.
              PEP = 0.
              PET = 0.
    +         SUM1 = 0.0D0
    +         F1 = 0.0D0
    +         F3 = 0.0D0
              DO 20 I = 1,NRXNS
                 EG(I) = 0.
                 RATE(I) = 0.
    @@ -1131,7 +1137,7 @@
           EALPCA=DG(8)+DG(10)+DG(11)
           IF(LSNU)THEN
     C MHP 9/91 CHANGE TO TURN OFF NEUTRINO CALC FOR HYDROGEN-EXHAUSTED CORE.
    -         IF(X.LE.1.0D-6)THEN
    +         IF(X.LE.1.0D-6 .OR. TL.LE.TCUT(1))THEN
                 DO I=1,10
                    FLUX(I)=0.0D0
                 END DO
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached in any of the 34 runs, as the callers' guards lead one to expect. Only YTIME could reach it, at the hottest point of a model with $`\log\rho_c \ge 5`$ whose temperature is at or below `TCUT(1)`; no case gives such a model, the $`0.04\,M_\odot`$ brown dwarf (`examples/run_from_dbl_to_zams/Test_m0040_feh0_noGS_ZAMS`) included.

### ENGEB

Nuclear energy generation at one point: screening, the pp/CNO rates with S-factor scaling, $`^7\mathrm{Be}`$ and $`^{15}\mathrm{N}`$ branchings, $`\alpha`$ captures, deuterium burning, energies net of neutrinos, derivatives `PEP`/`PET`, per-reaction rates `HR1`–`HR13`, solar neutrino fluxes and neutrino losses.
