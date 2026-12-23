## Explanation

**Purpose.** This file computes the nuclear energy generation rate at one point, its derivatives with respect to density and temperature, the rates of the individual reactions (for the abundance changes), the solar neutrino fluxes and, in hot cores, the neutrino energy losses. Its long header, mostly by John Bahcall (JNB, 1990–1997) and Marc Pinsonneault (MHP), documents the reaction data: rates from *Neutrino Astrophysics* (Bahcall [1989](https://ui.adsabs.harvard.edu/abs/1989neas.book.....B)) and the Solar Fusion Workshop (Adelberger et al. [1998](https://ui.adsabs.harvard.edu/abs/1998RvMP...70.1265A)), energy releases from Bahcall and Ulrich ([1988](https://ui.adsabs.harvard.edu/abs/1988RvMP...60..297B), RMP 60, 297), screening from Salpeter ([1954](https://ui.adsabs.harvard.edu/abs/1954AuJPh...7..373S)) and Graboske et al. ([1973](https://ui.adsabs.harvard.edu/abs/1973ApJ...181..457G)), $`\alpha`$ captures from Caughlan and Fowler ([1988](https://ui.adsabs.harvard.edu/abs/1988ADNDT..40..283C)), neutrino losses from Itoh et al. ([1996](https://ui.adsabs.harvard.edu/abs/1996ApJS..102..411I)) or an older fit.

**How it fits.**
- **Inputs:** the arguments `DL`, `TL` ($`\log\rho`$, $`\log T`$), the mass fractions `X`, `Y`, `XHE3`, `XC12`, `XC13`, `XN14`, `XO16`, `XO18`, `XH2`, and `IU` (the point's index, used to store the rates and for the deuterium cap). From the modules: the derivative factors `QS0E`, `QQS0EE` and the N15+p branch factors `FO16`, `FC12` ([`CROSS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/cross_mod.f#L19-L29), set by [REMAP](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297): all 1, or with `LNEWNUC` from the namelist's cross-sections and their derivatives); from [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279), the cross-section factors `SSTANDARD(17)`, `WEAKSCREENING` (0.03 by default), the cut-off temperatures `TCUT`, `LSNU` (compute neutrino fluxes) and `LNULOS1` (Itoh losses); `JCZ` ([`DEUTER_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/deuter_mod.f#L19-L33)) and `TAUCZ` ([`OVRTRN_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/ovrtrn_mod.f#L19-L30)) for the deuterium cap; `CLN`, `CC13`, `CC23` and `CAVOG` (Avogadro's number, $`1/m_u`$, for the deuterium rate) from [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/constants_mod.f#L37-L75).
- **Who calls it:** [COEFFT](coefft.f.md#coefft) (every point, every iteration), the main program ([main.f](main.f.md#file-level), for the neutrino fluxes and Be-7 of the output) and [YTIME](ytime.f.md#ytime) (the time step). main.f's call sits in a neutrino-table block switched off by a hard-coded `.FALSE.` ([main.f, line 471](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L471)), which passes an `IU` that main.f never sets ([main.f, lines 514–516](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L514-L516)); so the index never goes wrong in a run (settled from the code, Nov 9, 2026).
- **What it calls:** [NEUTRINO](https://github.com/yreclab/yrec/blob/9568e13/src/neutrino.f#L12-L66) (the Itoh et al. losses), when `LNULOS1`.
- **Outputs:**
  - arguments: `EPP1`, `EPP2`, `EPP3` (energy from the pp chain's branches), `ECN` (CNO), `E3AL` (triple alpha), `SUM1` (the total, $`\mathrm{erg\,g^{-1}\,s^{-1}}`$), `PEP`, `PET` (its derivatives), and per point `HR1`…`HR13` (the reaction rates, per $`\mathrm{Gyr}`$ per $`\mathrm{amu}`$) and `HF1` = $`f_3`$, `HF2` = $`f_1`$ (branching fractions); the abundance routines ([KEMCOM](kemcom.f.md#kemcom) and others) use the rates, per the comment; `EALPCA` (energy from $`\alpha`$ captures) and `ENU` (neutrino losses), read by COEFFT and YTIME right after their calls (main.f passes locals it does not use); `BE7MASSFRACTION`, set only with `LSNU` and read only by main.f, which keeps it between calls by its `SAVE`;
  - modules: `FLUX(10)` ([`FLUXES_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/fluxes_mod.f#L19-L29), neutrino fluxes at Earth per gram, read by COEFFT, main.f, [WRTOUT](wrtout.f.md#wrtout)).

**The method.**
1. **Screening.** With the mass fractions over 13 isotopes, $`\mu_I^{-1} = \sum X_i/A_i`$, $`\mu_e^{-1} = \sum Z_iX_i/A_i`$, $`\zeta = \sum Z_i^2X_i/A_i`$, and a degeneracy factor $`f'/f`$ (a fit to Salpeter's figure 1 in $`\log E_F/kT`$):
   
   $$\displaystyle \Lambda\_0 = 5.9426\times10^{-6}\\,T\_9^{-3/2}\sqrt{\rho/\mu\_I}, \qquad U\_\mathrm{weak} = Z\_1Z\_2\\,\Lambda\_0\\,\sqrt{\frac{\zeta + (f'/f)\\,\mu\_e^{-1}}{\mu\_I^{-1}}}.$$
   
   Weak screening (Salpeter 1954) if $`U_\mathrm{weak} \le`$ `WEAKSCREENING`; otherwise Graboske et al.'s intermediate form ($`U \le 2`$), or the strong form ($`U \ge 5`$ or where it is smaller). The rate is multiplied by $`e^{U}`$, with $`\partial U/\partial\ln\rho`$ and $`\partial U/\partial\ln T`$.

    > **Question** ([lines 668–679](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L668-L679)). **The default screening.** The code's default `WEAKSCREENING` = 0.03 uses weak screening only where $`U_\mathrm{weak} \le 0.03`$, so where $`U_\mathrm{weak}`$ exceeds 0.03 (in the solar core, a reader would expect) the pp and CNO rates take Graboske et al.'s intermediate form; the comment calls 0.03 the value for the standard solar model. The YREC paper (§2.3.4) says the default settings recommend weak screening for general use, and every test-suite run sets `WEAKSCREENING` = 30 (weak screening always). Which is meant to be the default, and how much does the choice change the solar calibration?
2. **pp chain and CNO** (reactions 1–7: pp, $`^3\mathrm{He}+{}^3\mathrm{He}`$, $`^3\mathrm{He}+{}^4\mathrm{He}`$, $`\mathrm{p}+{}^{12}\mathrm{C}`$, $`\mathrm{p}+{}^{13}\mathrm{C}`$, $`\mathrm{p}+{}^{14}\mathrm{N}`$, $`\mathrm{p}+{}^{16}\mathrm{O}`$), in the form of *Neutrino Astrophysics* eq. 3.14 and Fowler, Caughlan and Zimmerman:
   
   $$\displaystyle r\_j = \rho\left\[T\_9^{-2/3} + Q\_1T\_9^{-1/3} + s'\_j(Q\_2 + Q\_3T\_9^{1/3}) + s''\_j(Q\_4T\_9^{2/3} + Q\_5T\_9)\right\]\exp\\!\left(Q\_6T\_9^{-1/3} + Q\_7 + (Q\_8T\_9)^2 + U\_j\right)S\_j,$$
   
   where $`T_9 = T/10^9\,\mathrm{K}`$; $`Q_6T_9^{-1/3}`$ is $`-\tau`$, the comments' TAU of *Neutrino Astrophysics* eq. 3.10 ("NOTE Q6 IS NEGATIVE"), $`Q_7`$ "the constant in front of the reaction rate," a logarithm that carries $`-\ln S_0`$ ($`S_0`$ in $`\mathrm{keV\,b}`$), $`-\ln(A_0A_1)`$ and $`-\ln(1+\delta_{01})`$ by the comments' formula, $`Q_1`$–$`Q_5`$ the terms of the expansion of $`S(E)`$ about the Gamow peak (from $`S'`$ and $`S''`$), and $`Q_8`$ a high-temperature cutoff (zero for these reactions); $`S_j`$ = `SSTANDARD(J)` is a dimensionless factor on the reference cross section (1 for the coded value; the comments list the sets that reproduce published solar models, such as BP03 or the Gran Sasso 2009 values); $`s'`$, $`s''`$ = `QS0E`, `QQS0EE` (user factors on the S-factor derivatives, MHP 8/14), and the logarithmic derivatives `DRATRO`, `DRATT` (the temperature derivative of the bracket carries the same factors $`s'_j`$, $`s''_j`$).
3. **Branchings.** $`^7\mathrm{Be}`$: electron capture against proton capture (with its own screening), $`f_1`$, $`f_2`$; $`^{15}\mathrm{N}+\mathrm{p}`$: ($`p,\alpha`$) against ($`p,\gamma`$), $`f_3`$, $`f_4`$.
4. **$`\alpha`$ captures** (above `TCUT(4)`): $`^{13}\mathrm{C}(\alpha,\mathrm{n})`$, $`^{12}\mathrm{C}(\alpha,\gamma)`$, $`^{14}\mathrm{N}(\alpha,\gamma)`$, and triple alpha, $`r_{3\alpha} \propto \rho^2T_9^{-3}e^{-4.4027/T_9}`$.
5. **Deuterium burning** (if $`X_D \gt{} 10^{-11}`$, and like every rate here only above `TCUT(1)`: below it the routine zeroes all rates, the deuterium rate included, before reaching this block; the documentation calls the default `TCUT(1)` = 6.5 "bad for D burning in preMS," and every test-suite run sets `TCUT(1)` = 5.5), as in [DEUTRATE](deutrate.f.md#deutrate) (the rate $`\propto T_9^{-2/3}`$, times $`N_A/A_D`$ = `CAVOG/ANUC(3)`), with $`Q = 5.494\,\mathrm{MeV}`$; its logarithmic temperature derivative `QRTDEUT` is that of the same form. In the convective envelope (`IU` $`\ge`$ `JCZ`), when `TAUCZ` $`\gt{} 1`$, the rate is capped so that $`r X \le (N_A/A_D)/\tau_\mathrm{cz}`$ (`RDEUTMAX`).

    > **Question** ([line 537](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L537); [nmlpar_mod.f, line 182](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L182)). **The default `TCUT(1)`.** All rates, deuterium burning included, are zero for $`\log T \le`$ `TCUT(1)`, 6.5 by default, which the documentation calls "bad for D burning in preMS" and the test suite sets 5.5 everywhere. Should the default be lowered, or the deuterium term be taken out of the gate? The same cut stops pp burning and $`^3\mathrm{He}`$ production below $`\log T = 6.5`$, which a reader would expect to matter for the $`^3\mathrm{He}`$ profile of the Sun's outer core and for stars near the hydrogen-burning limit (the test suite's $`0.1\,M_\odot`$ run), whose central temperature is close to it.
6. **Energy.** $`\epsilon_j = r_j X_aX_b\,Q_j`$, with the $`Q`$ values in $`\mathrm{MeV}`$ net of neutrino losses: for example 6.664 for pp, 12.860 for $`^3\mathrm{He}+{}^3\mathrm{He}`$, and $`1.586 + 17.394f_1 + 11.499f_2`$ for $`^3\mathrm{He}+{}^4\mathrm{He}`$. A comment beside the pp value records a 1997 lowering by $`0.002\,\mathrm{MeV}`$ for a better estimate of the neutrino energy loss; the code does not say which reactions the $`6.664\,\mathrm{MeV}`$ covers ([line 995](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L995)). Then `SUM1` $`= \sum\epsilon_j`$, `PEP` $`= \sum\epsilon_j\,\partial\ln r_j/\partial\ln\rho`$, `PET` likewise in $`T`$: absolute derivatives, $`\partial\epsilon/\partial\ln\rho`$ and $`\partial\epsilon/\partial\ln T`$, which is how COEFFT uses them.

    > **Question** ([lines 989–995](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L989-L995); [line 576](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L576)). **What the pp $`Q`$ value covers.** The value $`6.664\,\mathrm{MeV}`$ matches $`\mathrm{p}+\mathrm{p}\to\mathrm{d}`$ followed at once by $`\mathrm{d}+\mathrm{p}\to{}^3\mathrm{He}`$, net of the pp neutrino's mean energy: $`1.442 - 0.265 + 5.494 \approx 6.67\,\mathrm{MeV}`$ (only the $`5.494\,\mathrm{MeV}`$ of $`\mathrm{d}+\mathrm{p}`$ is in the code, as deuterium's `QDEUT`; [KEMCOM](kemcom.f.md#kemcom)'s $`-3r_1X^2`$ does take three protons per pp reaction). Is that what 6.664 stands for, and where does the $`0.007\,\mathrm{MeV}`$ difference come from (the comment accounts for $`0.002\,\mathrm{MeV}`$)? If so, the deuterium made by the pp reaction is taken to burn at once, and step 5 burns only the deuterium already present, so that nothing is counted twice: is that the intent?

    **The derivatives returned are absolute.** The comment "MHP 5/90 CHANGE DERIVATIVES TO BE D LN EPS/D LN RHO AND D LN EPS/D LN T" ([lines 1072–1073](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1072-L1073)) describes the commented-out lines below it, which divided by `SUM1` ([lines 1074–1077](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1074-L1077)); the code returns `PEP = SUM2`, `PET = SUM3` ([lines 1078–1079](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1078-L1079)), sums of `DG(I)` times the logarithmic derivatives of the rates ([lines 1047–1049](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1047-L1049)), so the absolute derivatives $`\partial\epsilon/\partial\ln\rho`$ and $`\partial\epsilon/\partial\ln T`$, and the comment is stale.

    > **Question** ([line 753](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L753); [lines 1059–1065](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1059-L1065); [lines 1085–1087](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1085-L1087)). **Hard-coded thresholds.** Rates below $`10^{-30}`$ (before the abundances multiply them) and $`10^{-5}`$ (after the energies are summed) are set to zero; `SUM1` $`\le 10^{-12}`$ zeroes `PEP`, `PET` and the `EG` array (so the neutrino fluxes), but keeps `SUM1` itself and the `DG` array (so `EPP1`, `ECN`, …). Are these still appropriate, and should `SUM1` be zeroed too?
7. **Rates for the abundances:** `HR`$`_j`$ = $`r_j C_{21}`$, with $`C_{21}`$ = ($`\mathrm{s}`$ per $`10^9\,\mathrm{yr}`$) $`\times`$ ($`\mathrm{amu}`$ in $`\mathrm{g}`$), per the comment.
8. **Neutrino fluxes** (if `LSNU` and $`X \gt{} 10^{-6}`$): pp, pep, hep, $`^7\mathrm{Be}`$, $`^8\mathrm{B}`$, $`^{13}\mathrm{N}`$, $`^{15}\mathrm{O}`$, $`^{17}\mathrm{F}`$ and two "fictional" diagnostics, per gram at $`1\,\mathrm{AU}`$, in $`10^{10}\,\mathrm{cm^{-2}\,s^{-1}}`$.
9. **Neutrino losses** (above `TCUT(5)`): from [NEUTRINO](https://github.com/yreclab/yrec/blob/9568e13/src/neutrino.f#L12-L66) (Itoh et al. 1996) or the older fits for pair, photo- and plasma neutrinos; the loss is subtracted from `SUM1` and its derivatives from `PEP`, `PET`.

    > **Question** ([line 1244](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1244); [nmlpar_mod.f, line 182](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L182)). **Neutrino losses only above `TCUT(5)`.** Plasma, photo-, and pair-neutrino losses are computed only above $`\log T`$ = 7.5 (default and test suite). Is that low enough for the degenerate helium cores of low-mass red giants, where plasma neutrinos cool the center and move the helium ignition off center?

**Design.** About half the file is comments: the history of every constant, and sets of `SSTANDARD` from published solar models (BP92, BP95, BP03, Gran Sasso 2009, …). Reactions 8–13 are partly "holdovers from the earlier Yale code"; 9 and 13 are zeroed.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html): `TCUT(1)` (default 6.5) is the $`\log T`$ above which $`\epsilon_\mathrm{nuc}`$ is computed (too high for deuterium burning on the pre-main sequence); `LSNU` computes the solar neutrino fluxes; `WEAKSCREENING` (0.03) is the threshold for weak screening of the rates; `LNULOS1`, listed among the legacy options, uses the neutrino losses of Itoh et al. (1996).

## Bugs, by priority

4. **(not reached)** **The low-temperature path returns stale values.** ([lines 537–550](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L537-L550); [lines 1097–1111](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1097-L1111); [lines 1148–1235](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1148-L1235)) Below `TCUT(1)` the routine jumps to label 200 without setting `SUM1` (an argument, so the caller gets back its own value), `F1`, `F3` (locals kept by `SAVE`, so `HF1`, `HF2` get the last burning point's branchings), or `RHO`, `T9` and the screening terms ([lines 555–564](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L555-L564)), which with `LSNU` enter `FLUX(3)`. No caller takes this path today: COEFFT calls only above `TCUT(1)` ([coefft.f, line 292](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L292)), YTIME at the hottest point of a model with $`\log\rho_c \ge 5`$ and at points above `TCUT(4)` ([ytime.f, line 69](https://github.com/yreclab/yrec/blob/9568e13/src/ytime.f#L69); [ytime.f, line 148](https://github.com/yreclab/yrec/blob/9568e13/src/ytime.f#L148)), and main.f's call is switched off ([main.f, line 471](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L471)). A new caller would get the stale values.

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
    @@ -1147,7 +1153,7 @@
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
