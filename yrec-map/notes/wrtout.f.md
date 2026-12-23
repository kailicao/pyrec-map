## Explanation

**Purpose.** `WRTOUT` writes the output of each converged model: a summary block in the short output, one line (or block) per model in the track file, the last model for restarting, and, at the chosen intervals, the detailed profiles (through `PUTSTORE`, which also calls `STITCH`, and `WRTMOD`). On the way it computes the summary quantities: convection-zone masses and the zone's base, the central conditions, the radius and gravity, neutrino capture rates, moments of inertia and rotation period.

**How it fits.**
- **Inputs:** the model and its run data through arguments (from the main program; `CMIXL`, `XMSOL` and `COMPMIX` are only passed on), and through modules: the per-shell physics (`SCRTCH_MOD`), the neutrino fluxes (`FLUXES_MOD`, from [ENGEB](engeb.f.md#engeb)), the output switches and options (`NMLPAR_MOD`: `LTRACK`, `ITRVER`, `LSTORE`, `NPRTMOD`, `LPULSE`, `LMILNE`, `LROT`, `LSNU`, `LKUTHE`; `ACDPTH_MOD`: `LACOUT`, `LADON`, `LJLAST`), the composition (`COMP_MOD`, `LABEL_MOD`), the constants (`CONSTANTS_MOD`), $`\tau_\mathrm{cz}`$ and $`P_\mathrm{phot}`$ (`OVRTRN_MOD`).
- **Who calls it:** the main program, [main.f](main.f.md#file-level), after each model.
- **What it calls:** [EQSTAT](eqstat.f.md#eqstat) (central conditions), [GETTAU](gettau.f.md#gettau) (track version 0), [WRTLST](wrtlst.f.md#wrtlst) (the last model, `ILAST`; also `IJLAST`), [PUTSTORE](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), [WRTMIL](wrtmil.f.md#wrtmil), [WRTMOD](wrtmod.f.md#wrtmod) and [CALCAD](calcad.f.md#calcad) (acoustic depths).
- **Outputs:** `ISHORT` (summary block), `ITRACK` (track; the header comes from [WRTHEAD](wrthead.f.md#wrthead)), and the files written by the routines it calls. In `CENT_MOD`, it stores $`\log T_c`$, $`\log P_c`$, $`\log\rho_c`$ and the convection zone's base (`CZsurf_M`, `CZsurf_R`, formerly `ENVLM`, `ENVR`), read by the main program for its `ISNU` output; in `FLUXES_MOD`, the Cl and Ga rates `CLSNU`, `GASNU`; in `OVRTRN_MOD`, `TAUCZ0` and `PPHOT0`.

**The method.**
1. **Luminosity terms** `TLUMX` (pp I–III, CNO, triple-$`\alpha`$, He–C, gravity, neutrinos) are rescaled so that they sum to the surface luminosity (not during the helium flash). The factor, $`L`$ divided by the unscaled sum, is not written out. (`LTSCAL`, set to false at [line 176](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L176), is never read: unused?)

    > **Question** ([lines 177–185](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L177-L185)). **The unscaled luminosity sum.** The rescaling of `TLUMX` hides the mismatch between the sum of the sources and the surface luminosity. Is that mismatch the numerical error of the energy equation, or does it include terms the sum leaves out? How large is it typically, and could the factor be written to the track or the short output as a check of energy conservation?

2. **Radius and gravity:** $`\log R = \tfrac12(\log L + \log L_\odot - \log 4\pi - \log\sigma - 4\log T_\mathrm{eff})`$, $`\log g = \log G + \log M - 2\log R`$; $M_\mathrm{bol} = $ `CMBOL` $`- 2.5\log(L/L_\odot)`$. So $`R`$ is the radius that $`L`$ and $`T_\mathrm{eff}`$ define through $`L = 4\pi R^2\sigma T_\mathrm{eff}^4`$, not the outermost model point, which lies at the envelope's fitting point (`HR(M)`). $`\log M`$ here is `STOTAL`, the copy of `HSTOT` in `COMP_MOD`.

    > **Question** ([line 223](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L223)). **`CMBOL` = 4.79.** [SETUPS](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) sets $`M_{\mathrm{bol},\odot} = 4.79`$; the IAU 2015 Resolution B2 nominal value is 4.74 (for $`L_\odot = 3.828\times10^{33}\,\mathrm{erg/s}`$), and with the code's own $`L_\odot`$ (`CLSUN` = $`3.8515\times10^{33}\,\mathrm{erg/s}`$) that zero point gives about 4.73. Is 4.79 an intended older convention, and should it follow the solar luminosity in use?

3. **Central conditions**, extrapolated from shell 1 (mass $`m_1`$, radius $`r_1`$ from $`m_1 = \tfrac{4\pi}{3}\rho_1 r_1^3`$):
   
   $$\displaystyle P\_c = P\_1 + \tfrac12\\,\frac{G m\_1 \rho\_1}{r\_1},\qquad \log T\_c = \log T\_1 + \log\\!\left(1 + \nabla\_1\\,\frac{P\_c - P\_1}{P\_1}\right),$$
   
   then the equation of state ([EQSTAT](eqstat.f.md#eqstat), with the Debye–Hückel composition set first when `LDH`) gives $`\beta`$, $`\eta`$ there. Its argument `KSAHA`, a counter that EQSAHA increments ([eqsaha.f, line 95](https://github.com/yreclab/yrec/blob/9568e13/src/eqsaha.f#L95)), is passed unset; WRTOUT never reads it back, so its value does not matter (settled from the code, Nov 9, 2026: [lines 251–253](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L251-L253)).
4. **Base of the surface convection zone:** where $`\nabla_\mathrm{rad} - \nabla_\mathrm{ad}`$ (`SDEL(1)` $`-`$ `SDEL(3)`) changes sign between shells `JENV-1` and `JENV`, by linear interpolation; its mass above (`CZsurf_M`, $`M_\odot`$), radius (`CZsurf_R`, $`R_\odot`$), $`T`$, $`\rho`$, $`P`$, $`\kappa`$ (the locals `CZsurf_T`, `CZsurf_D`, `CZsurf_P`, `CZsurf_O`). The convective core's radius `CORER` (JVS 10/11, [lines 212–221](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L212-L221)) is computed and never used (unused?, with `FX2` and `CORERL`): `FX2` is always 1 (or 0/0), and the radius is interpolated with `FX`, left at that point from the previous model's step 4.
5. **Hydrogen shell** (`LSHELL`): masses at its middle, its total and the helium core's, and the temperature maximum (for the helium flash, the first maximum above $`\log T = 7.98`$).

    > **Question** ([lines 382–384](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L382-L384)). **The helium flash's threshold.** The temperature maximum during the helium flash is the first one above $`\log T = 7.98`$, a hard-coded value. Where does it come from, and should it be a setting?

6. **Neutrino detectors:** capture rates as linear combinations of the eight fluxes (pp, pep, hep, $`^7\mathrm{Be}`$, $`^8\mathrm{B}`$, $`^{13}\mathrm{N}`$, $`^{15}\mathrm{O}`$, $`^{17}\mathrm{F}`$) with cross sections (from Bahcall's book, p. 207, table 8.2, by the comment) for $`^7\mathrm{Li}`$, $`^{37}\mathrm{Cl}`$, $`^{71}\mathrm{Ga}`$, $`^{81}\mathrm{Br}`$, $`^{98}\mathrm{Mo}`$, $`^{115}\mathrm{In}`$; and for the track, Cl and Ga in SNU with a second table (`CLSNUF`, `GASNUF`, "Neutrino Astrophysics p. 207," with $`^{37}\mathrm{Cl}`$ changes after Bahcall & Pinsonneault). The summary labels the fluxes in $`10^{10}\,\mathrm{cm^{-2}\,s^{-1}}`$ and these rates in SNU.

    > **Question** ([lines 408–417](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L408-L417); [lines 165–171](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L165-L171)). **Two tables of cross sections.** The $`^{37}\mathrm{Cl}`$ rate printed in the summary uses $`1.09\times10^4`$ for $`^8\mathrm{B}`$ (`FL37CL`), the track's `CLSNU` $`1.14\times10^4`$; the Ga values differ too (for example $`^7\mathrm{Be}`$: 73.2 against 71.7). Which are current?

7. **Track** (`LTRACK`): the total moment of inertia (with rotation $`\sum I_j`$, otherwise $`\sum \tfrac23 \Delta m_j r_j^2`$), the surface zone's, the rotation period $`P = 2\pi/\Omega_s`$ in days and $`v = \Omega_s R`$ in $`\mathrm{km/s}`$; then, by `ITRVER`, one line per model (0, after calling `GETTAU` for $`\tau_\mathrm{cz}`$ and $`P_\mathrm{phot}`$), or several lines (1, 2), or a short line (3). For version 0 without `LSNU`, the fluxes `FLUXTOT` are set to zero ([lines 464–468](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L464-L468)); without `LSNU` they are never accumulated ([coefft.f, lines 150–155](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L150-L155); [coefft.f, lines 315–320](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L315-L320)), and their other reader, the main program's `ISNU` output, runs only with `LSNU` ([main.f, line 1256](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1256)), so this changes nothing read later (settled from the code, Nov 9, 2026). The headers that [WRTHEAD](wrthead.f.md#wrthead) writes for versions 1–3 do not match these lines ([wrthead.f, suspected bug 1](wrthead.f.md#b1)).

    > **Question** ([line 475](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L475); [lines 601–603](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L601-L603)). **The period's cap.** Version 0 still caps the rotation period at 9999 days, while versions 1 and 2 no longer do (MHP 8/25). Should version 0 follow?

8. **Model files:** the last model to `ILAST` every time; the detailed output through `PUTSTORE` every `NPRTMOD` models if `LSTORE` (with `LSTCH`, PUTSTORE also writes the stitched profile); otherwise, with `LPULSE`, `WRTMIL` and `WRTMOD`; with `LACOUT`, acoustic depths through `CALCAD` and a second track line (format 1800). `LACOUT` is in no namelist and nothing sets it, so this last branch never runs (see [`ACDPTH_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/acdpth_mod.f#L29-L57)).

    > **Question** ([lines 701–730](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L701-L730)). **The acoustic-depth line.** If `LACOUT` is turned on, each model with `ITRVER = 0` writes a format-1499 line and a format-1800 line to `ITRACK`, with different columns (1800 has acoustic quantities in place of rotation ones, and `ICHECK`); the 1800 line writes `CLSNU`, `GASNU`, `SSS1`–`RRR3` and `TAUCZ`, which are set only with `LTRACK` ([lines 436–649](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L436-L649)); and `CZsurf_RL`, passed to `CALCAD`, is set only when the base of the convection zone is inside the model ([lines 262–278](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L262-L278)). Without these, the values come from earlier models. Is the acoustic line meant for a separate file, and should these values be computed for it?


**For users** (from YREC's [Quick Start](https://yrec.readthedocs.io/en/latest/quickstart.html), Understanding the output). The `.track` file is the run's history: one line per model of its global properties (age, luminosity, effective temperature, central temperature and pressure, and so on), not its interior structure, which goes to `.store`; `ITRVER` = 0, one line per model, is the format the test suite uses. The `.short` file holds the numerical details of each model (with `LRWSH`, the main program rewinds it so that only the last model's remain). The `.last` file, rewritten after every model, is the last converged model, readable by YREC as a starting model. The documentation's two deprecated outputs, `.full` and `.excomp`, are not written here: the light-element history that `.excomp` held is now in the track.

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html) (Output): `NPRTMOD` writes the detailed structure every `NPRTMOD` models (negative: none of the intermediate ones, though the final model can still be written with `LSTPCH`); `LTRACK` writes the global properties to the `.track` file ("should almost always be on"); `ITRVER` chooses the track format, and the documentation strongly recommends 0 (one line per model), while the default is 1; `LRWSH` keeps only the last model's details in the `.short` file.

## Bugs, by priority

1. **(wrong output)** **Track version 2 without rotation writes rotation values never set.** ([lines 599–613](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L599-L613); [lines 635–639](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L635-L639)) In the branch for `ITRVER` 1 and 2, `ROTP`, `ROTV`, and `HICZ` are set only with `LROT`, but version 2 writes them always (format 1540). Without rotation they hold what an earlier call left, or, in a run that never set them, undefined values (zero with a compiler that zero-initializes `SAVE`d locals). `HICZ`, the surface zone's moment of inertia, is then not computed at all, while version 0 computes it without rotation ([lines 482–490](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L482-L490)). Only with `ITRVER` = 2 (the default is 1) and `LROT` off.

    **A possible fix:**

    ```diff
    --- a/src/wrtout.f
    +++ b/src/wrtout.f
    @@ -597,6 +597,9 @@
          *        (HCOMP(I,M),I=1,3),HCOMP(3,M)/HCOMP(1,M)
      1520       FORMAT(1X,1P8E16.8,/,1X,1P8E16.8)
     C ROTATION I/O
    +C 11/09/26 KC via Claude
    +C code changed to set ROTP, ROTV and HICZ without rotation too, as
    +C for ITRVER = 0.
                 IF(LROT) THEN
     C MHP 8/25 removed limit on rotation period output
     C     ROTP = MIN(9999.0D0,0.5D0*C4PI/OMEGA(M)/8.64D4)
    @@ -610,6 +613,15 @@
                    ELSE
                       HICZ = 0.0D0
                    ENDIF
    +            ELSE
    +               ROTP = 0.0D0
    +               ROTV = 0.0D0
    +               HICZ = 0.0D0
    +               IF(JENV.LT.M)THEN
    +                  DO K = JENV,M
    +                     HICZ = HICZ + CC23*HS2(K)*EXP(2.0D0*CLN*HR(K))
    +                  END DO
    +               ENDIF
                 ENDIF
     C        Get location of bottom, middle, top of B burning shell.
                 IF(LSHELL) THEN
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs (26 of YREC's cases, from a $`0.04\,M_\odot`$ brown dwarf and the solar models to $`9\,M_\odot`$, rotation, and helium burning, and 8 made-up ones): Every one of YREC's cases sets `ITRVER` = 0, as the documentation strongly recommends (`docs/source/namelist_control.md`, line 138). Not run: `ITRVER` = 2 without `LROT`. Intent: The branch for version 0 computes `HICZ` without rotation, with the comment "ADDED SURFACE CZ MOMENT OF INERTIA CALCULATION TO NON-ROTATING MODELS" ([lines 469–471](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L469-L471)); this branch did not get the change.

    **Run again with one switch** (Dec 16, 2026). YREC's $`0.3\,M_\odot`$ case `testsuite/Test_m0p3feh+0p0GS98_base_ZAMS`, which does not rotate, was run with `ITRVER` = 2, the track format with the rotation line ([wrthead.f, lines 167–171](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L167-L171)), from the toggle that `docs/source/namelist_control.md` (line 138) gives for the track's formats, and with a line added where the rotation line is written that counted how often it was written without `LROT` and kept `ROTP`, `ROTV`, and `HICZ`. The line was written at all 266 models, each time without rotation, with `ROTP`, `ROTV`, and `HICZ` all 0 (gfortran's static storage starts at zero), so the surface zone's moment of inertia read 0 for a star convective throughout, or nearly so (in 247 of the 266 models), whose total moment of inertia ran from $`5.0\times10^{52}`$ to $`8.1\times10^{54}\,\mathrm{g\,cm^2}`$. With the page's fix, that column alone changed, in all 266 lines, to the computed values (equal to the total in 247 of them), and `ROTP` and `ROTV` stayed 0: a relative change of 1, against at most $`1.2\times10^{-7}`$ in the `.track` for a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$); no other number in the `.track` or `.short` files changed, and the `.store` file is identical.

### WRTOUT

All per-model output: summary, track and isochrone lines, the last model, and the detailed profiles at intervals; with the central conditions, the convection zone's base and the neutrino capture rates computed on the way.
