## Explanation

**Purpose.** `EQSCVG` evaluates the Saumon–Chabrier–Van Horn (SCV) equation of state for a general composition, by combining its pure-hydrogen, pure-helium and metal tables. The header calls them "the general abundance tables."

**How it fits.**
- **Who calls it:** only [EQSCVE](eqscve.f.md#eqscve), when $`X`$ or $`Z`$ differs from the envelope values by more than $`10^{-5}`$.
- **Inputs and outputs:** as for `EQSCVE`: `TL`, `T`, `P`, `BETA`, `X`, `Z` in; `DL`, `D`, `QDT`, `QDP`, `QCP`, `DELA`, `FXION`, `LCALC` out.
- **What it calls:** [INTERP](interp.f.md#interp), for four-point Lagrange weights and their derivative weights.
- **Modules:** `SCVEOS_MOD` (the tables `TABLEX`, `TABLEY`, `TABLEZ`, `SMIX`, the grid `TLOGX`, `TABLENV`'s pressure column, and the indices `IDTSCV`, `IDP`), shared with `EQSCVE`, [EQSTAT2](eqstat2.f.md#eqstat2) and the setup routines (see `eqscve.f`); `CONSTANTS_MOD` for `CLN`.

**The method.** All interpolation is four-point Lagrange in $`\log P_\mathrm{gas}`$ and $`\log T`$ (weights `FP`, `FT`; `FTD` are the weights of the $`\log T`$ derivative). The searches start from the indices `IDTSCV`, `IDP` left by the last call (of this routine or `EQSCVE`), which only costs time.

> **Question** ([lines 49–112](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L49-L112); [eqscve.f, lines 83–148](https://github.com/yreclab/yrec/blob/7be4133/src/eqscve.f#L83-L148)). **No smoothing.** Unlike `EQSCVE`, there is no blending when the stencil changes, so the outputs can jump between stencils. Is that acceptable for non-envelope compositions?

**One pressure grid.** The pressure stencil and its abscissae are taken from `TABLENV`'s row `IDTSCV` and used for all four rows of `TABLEX`, `TABLEY`, `TABLEZ` and `SMIX` ([lines 75–76](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L75-L76); [lines 109–112](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L109-L112)). That is right, since the three SCV tables share one pressure grid, each row a prefix of the longest (as [EQSCVE](eqscve.f.md#eqscve)'s page shows from the files).

1. **Density** by additive volumes, with $`\rho_X`$, $`\rho_Y`$, $`\rho_Z`$ from the three tables (column 4 of `TABLEX`, `TABLEY`, `TABLEZ`):
   
   $$\displaystyle \frac{1}{\rho} = \frac{X}{\rho\_X} + \frac{Y}{\rho\_Y} + \frac{Z}{\rho\_Z}.$$
2. **Derivatives** as volume-weighted means, with weights $`w_k = X_k\rho/\rho_k`$:
   
   $$\displaystyle Q\_{\rho P,0} = \sum\_k w\_k Q\_{\rho P,k}, \qquad Q\_{\rho T,0} = \sum\_k w\_k Q\_{\rho T,k}.$$
   
   A comment line before the $`Q_{\rho T}`$ block ends with the stray string `zdiffOPEOSfinalewkop95zscv1.full`, probably a file name pasted by mistake ([line 176](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L176)).
3. **Specific heat** from the entropy: with $`S = XS_X + YS_Y + S_\mathrm{mix}`$ and the tabulated $`\partial\ln S_k/\partial\ln T`$,
   
   $$\displaystyle c\_{P,0} = XS\_X\frac{\partial\ln S\_X}{\partial\ln T} + YS\_Y\frac{\partial\ln S\_Y}{\partial\ln T} + S\_\mathrm{mix}\frac{\partial\ln S\_\mathrm{mix}}{\partial\ln T} + Z\left(\frac{\partial U\_Z}{\partial T} + \frac{P\_\mathrm{gas}Q\_{\rho T,Z}^2}{Q\_{\rho P,Z}\\,\rho\_Z T}\right),$$
   
   then $`\partial U/\partial T = c_{P,0} - P_\mathrm{gas}Q_{\rho T,0}^2/(Q_{\rho P,0}\,\rho T)`$. The total entropy `S0` is computed but never read: unused? ([line 234](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L234)).

    > **Question** ([lines 218–234](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L218-L234); [setscv.f, lines 53–54](https://github.com/yreclab/yrec/blob/7be4133/src/setscv.f#L53-L54); [setscv.f, lines 90–94](https://github.com/yreclab/yrec/blob/7be4133/src/setscv.f#L90-L94)). **The mixing entropy's composition.** `SMIX` is tabulated by `SETSCV` for the envelope's hydrogen fraction (`Y = 1.0D0-XENV`), but this routine serves compositions other than the envelope's. Is the envelope's $`S_\mathrm{mix}`$ meant to stand for the point's, and how large is the difference where $`X`$ differs most from `XENV`?
4. **Radiation** is added as in `EQSCVE`: $`Q_{\rho P} = Q_{\rho P,0}/\beta`$, $`\chi_T = -\beta Q_{\rho T,0}/Q_{\rho P,0} + 4(1-\beta)`$, $`Q_{\rho T} = -\chi_T Q_{\rho P}`$, $`\partial U/\partial T \mathrel{+}= 12P_\mathrm{rad}/(\rho T)`$, and
   
   $$\displaystyle c\_P = \frac{\partial U}{\partial T} + \frac{P\\,Q\_{\rho T}^2}{Q\_{\rho P}\\,\rho T},\qquad \nabla\_\mathrm{ad} = -\frac{P\\,Q\_{\rho T}}{\rho T\\,c\_P}.$$
5. **Ionization fractions** as in `EQSCVE` (with its bug 1, see bug 1 below).

**Changed since `rp_1`.** Declarations only: COMMON blocks to modules (`/SCVEOS/` to `SCVEOS_MOD`, where the index `IDT` is now `IDTSCV`; `/CONST1/`, `/CONST2/` to `CONSTANTS_MOD`), the unused `/COMP/` removed, `IMPLICIT NONE`.

## Bugs, by priority

1. **(changes results, small)** **Checked by KC** (Nov 10, 2026). **$`\mathrm{H_2}`$ counted as one hydrogen nucleus.** ([line 326](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L326)) The denominator `XTF_H2 + XTF_H1 + XTF_HP` counts each $`\mathrm{H_2}`$ molecule once, though it holds two hydrogen nuclei and the comment asks for "the fraction XHP of hydrogen nuclei that are singly ionized" ([line 323](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L323)), so `FXION(1)` is too large wherever $`\mathrm{H_2}`$ is present. `EQSCVE` has the same line ([eqscve.f, suspected bug 1](eqscve.f.md#b1)). Only with `LSCV` (off by default, [nmlpar_mod.f, line 258](https://github.com/yreclab/yrec/blob/7be4133/src/nmlpar_mod.f#L258)), for compositions other than the envelope's.

    **A possible fix:**

    ```diff
    --- a/src/eqscvg.f
    +++ b/src/eqscvg.f
    @@ -323,7 +323,9 @@
     C We are seeking the fraction XHP of hydrogen nuclei that are singly ionized,
     C the fraction XHeP of helium huclei that are singly ionized and XHePP, the
     C helium fraction that is doubly ionized.
    -      XHP = XTF_HP / (XTF_H2 + XTF_H1 + XTF_HP)
    +C 11/09/26 KC via Claude
    +C code changed to count the two hydrogen nuclei of each H2 molecule.
    +      XHP = XTF_HP / (2D0*XTF_H2 + XTF_H1 + XTF_HP)
           XHeP = XTF_HeP / (XTF_He + XTF_HeP + XTF_HePP)
           XHePP = XTF_HePP / (XTF_He + XTF_HeP + XTF_HePP)
     
    ```

    **How the code itself shows it.** The `XTF_` values are fractions of all particles, electrons included ([lines 269–270](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L269-L270); [lines 290–291](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L290-L291)): The balance of particles and charge, `XTF_H_e = .5D0*(1D0 - XTF_H2 - XTF_H1)` and `XTF_HP = XTF_H_e` ([lines 318–319](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L318-L319)), counts each molecule, atom, ion, and electron once. For helium every species holds one nucleus, and [lines 327–328](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L327-L328) divide by `XTF_He + XTF_HeP + XTF_HePP`, the helium nuclei; the hydrogen nuclei are `2D0*XTF_H2 + XTF_H1 + XTF_HP`. The reader of `FXION(1)` needs a fraction of nuclei: CONDOPACPINT calls it "the fraction of H1 atoms that are (singly) charged" ([condopacpint.f, lines 32–33](https://github.com/yreclab/yrec/blob/7be4133/src/condopacpint.f#L32-L33)) and multiplies by it `WtH1Base`, the number fraction of hydrogen nuclei, `(X/AH1)  / (X/AH1 + Y/AHe4 + Z/AOx)` ([condopacpint.f, line 26](https://github.com/yreclab/yrec/blob/7be4133/src/condopacpint.f#L26); [condopacpint.f, line 39](https://github.com/yreclab/yrec/blob/7be4133/src/condopacpint.f#L39)). EQSCVE has the same line ([eqscve.f, line 463](https://github.com/yreclab/yrec/blob/7be4133/src/eqscve.f#L463)).

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged). The path was taken in 28 of the 34 cases run, from 18,973 to 30,697,221 times, at $`\log T`$ from 2.72 to 6, and $`\mathrm{H_2}`$ was present (the condition) in all 28, with a molecular fraction up to 1.00069 (slightly above 1, from the interpolation). With the page's fix, `examples/run_from_dbl_to_zams/Test_m0040_feh0_noGS_ZAMS` ($`0.04\,M_\odot`$) changes well beyond the noise: $`\log L`$ moves by up to $`0.00351\,\mathrm{dex}`$ and $`\log T_\mathrm{eff}`$ by 0.00361, against $`2.49\times10^{-5}`$ and $`1.15\times10^{-5}`$ for a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$), and the run ends at $`7{,}927.9\,\mathrm{Gyr}`$ after 747 models instead of $`8{,}681.15\,\mathrm{Gyr}`$ after 748 ($`8{,}687.18\,\mathrm{Gyr}`$ for the null change). In `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` the compared track columns ($`\log L`$, $`\log T_\mathrm{eff}`$, $`\log T_c`$, and central $`X`$ and $`Y`$) are unchanged, while the `.store` file differs beyond 2%. Intent: none found.

    **Run again for the pull requests**, on another computer (OSC's Cardinal cluster, Dec 7–8, 2026): Alone on YREC 7be4133, the fix ends the brown dwarf one model early, at $`7{,}928\,\mathrm{Gyr}`$ instead of $`8{,}681\,\mathrm{Gyr}`$, as above. With any one of the three fixes of [`condopacpint.f`](condopacpint.f.md) beside it (17 paired runs), that early end is gone, and the fix moves the case by less than the noise.


2. **(never occurred)** **The logarithm of a zero mixing entropy.** ([lines 231–233](https://github.com/yreclab/yrec/blob/7be4133/src/eqscvg.f#L231-L233); [setscv.f, lines 70–71](https://github.com/yreclab/yrec/blob/7be4133/src/setscv.f#L70-L71)) $`\partial\ln S_\mathrm{mix}/\partial\ln T`$ is taken from `LOG10` of the interpolated `SMIX` values at the four temperatures. `SETSCV` sets `SMIX` to 0 where the hydrogen or helium number density is zero, that is, for an envelope with `XENV` = 0 or 1; there `LOG10` returns $`-\infty`$ (or NaN for a negative value from the interpolation), and `QSMT`, then $`c_P`$ and $`\nabla_\mathrm{ad}`$, are not finite. Not reached for ordinary compositions.

    **A possible fix:**

    ```diff
    --- a/src/eqscvg.f
    +++ b/src/eqscvg.f
    @@ -228,9 +228,16 @@
           SY = EXP(CLN*SYL)
           SM= FT(1)*TEMP(1,3) + FT(2)*TEMP(2,3) + FT(3)*TEMP(3,3)
          *         + FT(4)*TEMP(4,3)
    -      QSMT = FTD(1)*LOG10(TEMP(1,3)) + FTD(2)*LOG10(TEMP(2,3))
    -     *     + FTD(3)*LOG10(TEMP(3,3))
    -     *         + FTD(4)*LOG10(TEMP(4,3))
    +C 11/09/26 KC via Claude
    +C code changed to skip the mixing-entropy term where SMIX is not
    +C positive.
    +      IF(MIN(TEMP(1,3),TEMP(2,3),TEMP(3,3),TEMP(4,3)).GT.0.0D0)THEN
    +         QSMT = FTD(1)*LOG10(TEMP(1,3)) + FTD(2)*LOG10(TEMP(2,3))
    +     *        + FTD(3)*LOG10(TEMP(3,3))
    +     *        + FTD(4)*LOG10(TEMP(4,3))
    +      ELSE
    +         QSMT = 0.0D0
    +      ENDIF
           S0 = X*SX + Y*SY + SM
     C D LN S/ D LN T (X AND Y) AND DU/DT (Z)
     C INTERPOLATE IN PRESSURE AT 4 DIFFERENT TEMPERATURE POINTS.
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged). The path was taken as often as that of [suspected bug 1](#b1), in the same 28 of the 34 cases run (from 18,973 to 30,697,221 times), with the mixing-entropy term between $`1.58\times10^{7}`$ and $`2.25\times10^{7}`$; no interpolated `SMIX` was zero or negative, so the condition never held, and the fix was not run. What would reach it: an envelope with `XENV` = 0 or 1, which none of YREC's cases has. Intent: none found.

### EQSCVG

SCV equation of state for any $`X`$, $`Z`$ by additive volumes, with $`c_P`$ from the tabulated entropies (equations above).
