## Explanation

**Purpose.** Prepares the gravitational settling (microscopic diffusion) of helium, and optionally of metals, for the older settling solver: it finds the range of shells where settling is computed, converts the model to the units of Bahcall and Loeb, and computes the diffusion coefficients and their derivatives with respect to $`X`$.

**How it fits.**
- **Who calls it:** [`GRSETT`](grsett.f.md#grsett), the Bahcall–Loeb settling solver (used when `LNEWDIF` is false; see [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) and [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507)). The newer path is [`MICRODIFF_SETUP`](https://github.com/yreclab/yrec/blob/9568e13/src/microdiff_setup.f#L4-L169).
- **Inputs:** the step `DT` (s), $`d\ln P/dr`$ (`HQPR`), $`\log r`$, $`\log\rho`$, $`\log T`$ (`HR`, `HD`, `HT`), the enclosed masses `HS1` (g), the total mass `STOT`, the convection flags `LC` and `HCOMP`; from modules, `SDEL(2,·)` (`SCRTCH_MOD`, which `ROTMIX` loads with the gradient `DELM`) and the namelist parameters in `NMLPAR_MOD`: `ILAMBDA`, `XMIN`, `YMIN`, `LTHOULFIT`, `FGRY`, `FGRZ`, `LTHOUL`, `LDIFZ`, `CSTMIXING` and `CSTDIFFMIX`.
- **What it calls:** [`THDIFF`](thdiff.f.md#thdiff), the full diffusion coefficients of Thoul et al., when `LTHOUL` is true and `LTHOULFIT` false.
- **Outputs:** `IBEGIN`, `IEND` (the range), `LALLCZ` (true when settling is skipped), `HRU`, `HTU` (radius and temperature in Bahcall–Loeb units), `HQPR`, `HS1`, `DT`, `STOT` converted in place, and the coefficients `COD1`, `COD2`, `QCOD1X`, `QCOD2X`; for metals, `COD1Z`, `COD2Z`, `QCOD1Z`, `QCOD2Z`, arguments whose storage `GRSETT` owns and passes on to [`MODEL_TO_EQUAL`](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L3-L275). The conversion factors go to `CONFAC_MOD` (`CON_RAD`, `CON_MASS`, `CON_TEMP`, `CON_TIME`), shared with [`EQUAL_TO_MODEL`](equal_to_model.f.md#equal_to_model) and the `MICRODIFF` routines.

**The method.**
1. **Range.** `IBEGIN` is the first shell above a convective core with $`X \gt{}`$ `XMIN`; `IEND` is the last shell below a convective envelope. The helium check then moves `IEND` down to the first shell at or below it with $`Y \gt{}`$ `YMIN` (settled from the code, Nov 9, 2026: `IEND = I` after label 47, [lines 149–160](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L149-L160)). A fully convective model, or one with no shell above either limit, is skipped (`LALLCZ`), with a message; the comment before the helium check's exit says "HYDROGEN-FREE MODEL," but the test and the printed message are on helium ([lines 154–156](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L154-L156)). The coefficients below are computed for every shell, 1 to `M`, not only within the range.
2. **Units** (Bahcall and Loeb): $`r`$ in $`R_\odot`$ ($`6.9598\times10^{10}\,\mathrm{cm}`$), $`T`$ in $`10^7\,\mathrm{K}`$, masses multiplied by `CON_MASS` $`=10^{-2}/R_\odot^3`$ ($`R_\odot`$ in $`\mathrm{cm}`$), time in $`2.7\times10^{13}\,\mathrm{yr}`$ ("includes factor of 2.2 from ln lambda").

    > **Question** ([lines 168–169](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L168-L169); [line 206](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L206)). **$`\ln\Lambda`$ counted twice?** `CON_TIME` "includes factor of 2.2 from ln lambda," and `FAC` also divides by $`\ln\Lambda`$, which is 2.2 by default. Does the time unit already absorb the 2.2, so that dividing again gives a factor $`1/2.2`$ too many? Or is the comment about the unit's history only?
3. **Coulomb logarithm** $`\ln\Lambda`$, by `ILAMBDA`: 2.2 (default); Noerdlinger ([1977](https://ui.adsabs.harvard.edu/abs/1977A%26A....57..407N)), $`\ln\Lambda = -19.7 - \tfrac12\ln\frac{4}{3X+1} - \tfrac12\ln\rho + \tfrac32\ln T`$; Loeb ([1989](https://ui.adsabs.harvard.edu/abs/1990ApJ...360..267B), the code's year; published 1990, ApJ 360, 267), $`\ln\Lambda = -19.105747 - \tfrac12\ln\rho + \tfrac32\ln T`$; or (4) a separate value for each pair of species from the Debye length or interionic distance, $`\ln\Lambda_{ij} = 0.81245\,\ln\bigl(1 + 0.18769\,x_{ij}^{1.2}\bigr)`$. Option 4 reaches only `THDIFF` (helium with `LTHOUL` true and `LTHOULFIT` false); `FAC` below, and the metals' factor, then use the default 2.2.

    > **Question** ([lines 193–204](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L193-L204); [lines 228–267](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L228-L267); [parmin.f, lines 1252–1259](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L1252-L1259)). **`ILAMBDA`.** In the code, 2 is Noerdlinger's formula, 3 Loeb's, 4 (in the Thoul solution) a value from the local density and temperature, and any other value the constant 2.2; the default is 1, the constant. The documentation recommends 4 and calls it "a constant, 2.2." Which value is recommended, and should the default follow? (`LDIFLI` sets `ILAMBDA = 4` in [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500); `LTHOUL`, "rarely used" in the documentation, is also forced on by `LDIFZ` and `LDIFLI` there.)
4. **Helium coefficients.** The equation, in the comment's words, is
   
   $$\displaystyle \frac{\partial X}{\partial t} = \frac{1}{\rho r^2}\frac{\partial}{\partial r}\Bigl(D\_1 + D\_2\frac{\partial X}{\partial r}\Bigr),$$
   
   with $`F = f_Y\,r^2 T^{5/2}/\ln\Lambda`$ (`FAC`, $`f_Y`$ = `FGRY`). Without `LTHOUL` (Bahcall and Loeb):
   
   $$\displaystyle D\_1 = F\\,\frac{d\ln P}{dr}\\,X(1-X-Z)\left\[\frac54 + \nabla\\,\frac{6(X+0.32)}{5.4+6.3X-4.5X^2}\right\],\qquad D\_2 = F\\,\frac{X+3}{(X+1)(5X+3)},$$
   
   with $`\nabla`$ = `SDEL(2,I)` and $`Z`$ = `HCOMP(3)` + `HCOMP(4)`. With `LTHOUL` (Thoul et al.): $`D_1 = c\,F\,\frac{d\ln P}{dr}\,X\,(A_P + A_T)`$ and $`D_2 = c\,F\,A_C`$, where $`A_P`$, $`A_T`$ come from `THDIFF` or from the quadratic fits in $`X`$ (`LTHOULFIT`), $`A_C = 1.15 - 1.42X + 0.647X^2`$, and $`c`$ = `CSTMIXING` ("FD 10/09, mimic mixing to reduce settling"). `QCOD1X`, `QCOD2X` are the derivatives with respect to $`X`$; with `ILAMBDA = 2`, `QCOD1X` gets an extra term from the $`X`$-dependence of $`\ln\Lambda`$. The variable `X3` ([line 213](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L213)) is set and never read (unused?).

    > **Question** ([lines 186–187](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L186-L187); [lines 214–220](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L214-L220)). **$`+0.32`$ or $`-0.32`$?** The comment writes the thermal term as `DEL*6*(X-0.32)/(5.4+6.3X-4.5X**2)`; the code uses `(X+0.32D0)`, and its derivative `QCOD1X` (the factor `3.384D0+2.88D0*X+4.5D0*X2`) is that of the $`+0.32`$ form. Which is Bahcall and Loeb's?

    > **Question** ([lines 275–285](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L275-L285)). **Derivatives from the fits, coefficients from `THDIFF`.** With `LTHOUL` and not `LTHOULFIT`, $`A_P`$ and $`A_T`$ come from `THDIFF`, but their $`X`$-derivatives (`QAPX`, `QATX`) and $`A_C`$ always come from the quadratic fits. Is this intended as an approximation, and how far do the fits' derivatives stray from those of `THDIFF`'s coefficients over the range of $`X`$ in a solar model?
5. **Metals** (with `LDIFZ` and `LTHOUL`): the same form with Thoul's coefficients for fully ionized iron, $`f_Z`$ = `FGRZ`, and the factor `CSTDIFFMIX` on $`D_1`$. `LDIFZ` always comes with `LTHOUL`, since [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) sets `LTHOUL` (and `LDIFY`) whenever `LDIFZ` is on, so the metals' coefficients are always set when they are used (settled from the code, Nov 9, 2026: [parmin.f, lines 1246–1249](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L1246-L1249); [lines 295–319](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L295-L319)).

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) (Gravitational settling & microscopic diffusion): `LDIFY`, `LDIFZ`, `LDIFLI` turn on the settling of helium, metals and the light species; `FGRY`, `FGRZ` (default 1) scale the diffusion coefficients of helium and metals (for example 0.75 without rotational mixing); `XMIN` and `YMIN` (1.0D-3) turn diffusion off at low central $`X`$ (and, the documentation says, low surface $`Y`$). `ILAMBDA` chooses the Coulomb logarithm of the collision integrals: the documentation's line reads "4 (recommended) is a constant, 2.2." Among the rarely used options: `LTHOUL`, the formalism of Thoul et al., and `LTHOULFIT`, its published fit instead of the full solution (not recommended).

## Bugs, by priority

1. **(harmless in the runs)** **The derivatives miss the mixing factors.** ([lines 288–291](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L288-L291); [line 311](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L311); [line 316](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L316)) With `LTHOUL`, `COD1` and `COD2` are multiplied by `CSTMIXING`, but their $`X`$-derivatives `QCOD1X`, `QCOD2X` are not; `COD1Z` is multiplied by `CSTDIFFMIX*CSTMIXING`, but its derivative `QCOD1Z` by `CSTMIXING` only. [`GRSETT`](grsett.f.md#grsett) uses the derivatives to correct the coefficients for the change in $`X`$ (and $`Z`$) within the step ([grsett.f, lines 173–185](https://github.com/yreclab/yrec/blob/9568e13/src/grsett.f#L173-L185); [get_imp_diffco.f, lines 19–21](https://github.com/yreclab/yrec/blob/9568e13/src/get_imp_diffco.f#L19-L21)), so with a factor other than 1 the correction is that of the unscaled coefficient. What follows: The second-order correction of the settling coefficients is off by the factor; the size of the effect was not estimated. Only with `LTHOUL` (off by default; forced on by `LDIFZ` and `LDIFLI`) and `CSTMIXING` or `CSTDIFFMIX` set to a value other than 1 (both default 1).

    **A possible fix:**

    ```diff
    --- a/src/setup_grsett.f
    +++ b/src/setup_grsett.f
    @@ -285,10 +285,13 @@
                 QACX = -1.42D0 + 1.294D0*X
     CFD 10/09 Mimic Mixing to reduce settling.
     C            COD1(I) = FAC*HQPR(I)*X*(AP+AT)
    +C 11/09/26 KC via Claude
    +C code changed to scale the X-derivatives by the same mixing factors
    +C as the coefficients.
                 COD1(I) = CSTMIXING*FAC*HQPR(I)*X*(AP+AT)
                 COD2(I) = CSTMIXING*FAC*AC
    -            QCOD1X(I) = FAC*HQPR(I)*(AP+AT+X*(QAPX+QATX))
    -            QCOD2X(I) = FAC*QACX
    +            QCOD1X(I) = CSTMIXING*FAC*HQPR(I)*(AP+AT+X*(QAPX+QATX))
    +            QCOD2X(I) = CSTMIXING*FAC*QACX
              ENDIF
     C        METAL DIFFUSION, USING THE THOUL ET AL. COEFFICIENTS FOR FULLY
     C        IONIZED IRON.
    @@ -313,7 +316,7 @@
     C old ver.     COD2Z(I) = ABS(FAC*AH)
     C old ver.     QCOD1Z(I) = FAC*HQPR(I)*(AP+AT)
                    COD2Z(I) = CSTMIXING*ABS(FAC*AH)
    -               QCOD1Z(I) = CSTMIXING*FAC*HQPR(I)*(AP+AT)
    +               QCOD1Z(I) = CSTDIFFMIX*CSTMIXING*FAC*HQPR(I)*(AP+AT)
                    QCOD2Z(I) = 0.0D0
                 ENDIF
              ENDIF
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs (26 of YREC's cases, from $`0.04`$ to $`9\,M_\odot`$, with rotation, settling, and helium burning, and 8 made-up ones). These lines belong to the old settling routines (`LNEWDIF` false), which no case uses: Every case with settling sets `LNEWDIF` and `LDIFLI`, and the documentation lists `LNEWDIF` among the legacy options (`docs/source/namelist_physics.md`, line 285). Reaching them takes `LDIFY` or `LDIFZ` with `LNEWDIF` false and `LDIFLI` off, since `LDIFLI` forces `LNEWDIF` on ([parmin.f, lines 1246–1258](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L1246-L1258)), with `LTHOUL` and `CSTMIXING` or `CSTDIFFMIX` other than 1; no case sets either, and the documentation does not mention them. Intent: The comments "CFD 10/09 Mimic Mixing to reduce settling" ([line 286](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L286)) and "old ver.     QCOD1Z(I) = FAC*HQPR(I)*(AP+AT)" ([line 314](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L314)) show that the coefficients and `QCOD1Z` were edited to take the factors and `QCOD1X` and `QCOD2X` were not, which looks like an unfinished edit.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LNEWDIF` and `LDIFLI` off and `CSTMIXING` = 0.5 in `testsuite/Test_solarGS98_dif` (made-up case [`setup_grsett-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/setup_grsett-1.html)), run to $`4.568\,\mathrm{Gyr}`$, the fix moves $`\log L`$ by up to $`2.6\times10^{-4}\,\mathrm{dex}`$ and the central $`X`$ by up to $`8\times10^{-5}`$, as much as five null changes (every opacity times 1 plus or minus $`10^{-11}`$ to $`2\times10^{-10}`$) do ($`2.7\times10^{-4}`$ and $`7\times10^{-5}`$).

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)
