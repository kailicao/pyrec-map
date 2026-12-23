## Explanation

**Purpose.** Writes a verbose stellar model to the `.store` file (`ISTOR`), "either at specified ages, every NPRTMOD models, or at the end of runs." Its header (G. Somers 11/14) calls it "mostly a clone of wrtlst.f and putmodel2.f, combined." Since JvS 09/25 it has two formats: the older one (a MODEL2-style model followed by optional per-shell physics and rotation columns) and, with `LSTCH`, the "stitched" format, in which [STITCH](stitch.f.md#stitch) writes interior, envelope and atmosphere points together.

**How it fits.**
- **Inputs:** the model as arguments (structure, composition, envelope data, luminosities `TLUMX`, rotation: `OMEGA`, `ETA2`, `R0`, `FP`, `FT`, `HJM`, `HI`), the mixing length `CMIXL`, `XMSOL` (passed on to `WRTMOD`) and the initial-mixture label `COMPMIX` (from [STARIN](starin.f.md#starin), through the main program); the physics flags and the output switches (`LSTORE`, `LSTATM`, `LSTENV`, `LSTMOD`, `LSTPHYS`, `LSTROT`, `LSTCH`, `LMILNE`) from [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279), and `LPHHD` from [`CCOUT_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/ccout_mod.f#L19-L26); the per-shell physics in [`SCRTCH_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/scrtch_mod.f#L19-L39), [`SOUND_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/sound_mod.f#L19-L31) (`GAM1`), [`TEMP2_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/temp2_mod.f#L19-L37) (the rotational mixing velocities) and [`ROTEN_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/roten_mod.f#L19-L30); the constants from [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/constants_mod.f#L37-L75) and the units from [`IOUNITS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/iounits_mod.f#L19-L54).
- **Who calls it:** [WRTOUT](wrtout.f.md#wrtout) and the main program in [main.f](main.f.md).
- **What it calls:** [STITCH](stitch.f.md#stitch) (new format), [PINDEX](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L6-L85) (which shells to print), [WRTMIL](wrtmil.f.md#wrtmil) (if also `LMILNE`) and [WRTMOD](wrtmod.f.md#wrtmod) (envelope and atmosphere, if `LSTATM` or `LSTENV`).
- **Output:** the `.store` file, opened by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) (which also writes the old format's header key). Its `MOD2` blocks can serve as starting models ([STARIN](starin.f.md#starin) reads the `MOD2` format).

**The method.**
1. **Labels** for the physics: atmosphere (`EDD`, `KS`, `HRA`, `KUR`, `ALL`, `K/C` from `KTTAU`), equation of state (`SAHA`, `OPAL06`, `SCV`, with `+DH` and OPAL 2006; `SCV+O6` is never written, bug 1), low-temperature opacity (always `NONE`: the labels `ALEX` and `KURZ` went with the Alexander 1995 (the code's name for the tables of Alexander & Ferguson [1994](https://ui.adsabs.harvard.edu/abs/1994ApJ...437..879A)) and Kurucz 1990 (the code's name; probably the opacities of Kurucz [1991](https://ui.adsabs.harvard.edu/abs/1991ASIC..341..441K), “New Opacity Calculations”) tables) and high-temperature opacity (`OP95`, or `NONE`). The message for the label `' ? '` ([lines 184–188](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L184-L188)) is never written, since no branch sets that label (settled from the code, Nov 9, 2026).

    > **Question** ([lines 172–177](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L172-L177)). **No low-temperature opacity label.** With the Alexander 1995 and Kurucz 1990 tables removed, `ALOK` is always `NONE`: the Ferguson et al. ([2005](https://ui.adsabs.harvard.edu/abs/2005ApJ...623..585F)) tables (`LALEX06`), the only low-temperature tables left, were never labelled. Should `LALEX06` set `ALOK` (for example to `AL06`)?

2. **Stitched format** (`LSTCH`): on the first call (`LPHHD`) a header key, the flags line and the column titles; then `STITCH` (with `CMIXL`).
3. **Old format:** the `MOD2` header line, the flags, the `TLUMX` line (converted to $`\mathrm{erg\,s^{-1}}`$ in a copy, `TLUMXO`, if the largest is $`\le 10^{20}`$, as in [PUTMODEL2](https://github.com/yreclab/yrec/blob/9568e13/src/putmodel2.f#L7-L140)), three `ENV` lines; then, with `LSTMOD`, one line per shell selected by [PINDEX](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L6-L85) (whose burning-shell arguments are never set, bug 3): the basic columns, led by the model number; with `LSTPHYS` opacity, gravity $`g = Gm/r^2`$, $`\nabla_\mathrm{rad}`$, $`\nabla`$, $`\nabla_\mathrm{ad}`$, convective velocity, $`\Gamma_1`$, `SBETA`, `SETA` and the energy generation terms; with `LSTROT` (and `LROT`) the distortion parameter and the ratio of polar to equatorial radius,
   
   $$\displaystyle A = \frac{5}{3}\\,\frac{\Omega^2 r\_0^3}{G m\\,(2+\eta\_2)},\qquad \frac{R\_p}{R\_e} = \frac{1 - A}{1 + A/2},$$
   
   where $`A`$ is the amplitude of the $`P_2`$ distortion of the level surface, $`r(\theta) = r_0\,[1 - A\,P_2(\cos\theta)]`$, in the Clairaut–Radau treatment of [FPFT](fpft.f.md#fpft) and [SHAPE](https://github.com/yreclab/yrec/blob/9568e13/src/shape.f#L2-L170) (Kippenhahn & Thomas [1970](https://ui.adsabs.harvard.edu/abs/1970stro.coll...20K)): $`P_2 = 1`$ at the pole and $`-\tfrac12`$ at the equator, hence $`r_0(1 - A)`$ and $`r_0(1 + A/2)`$; then `FP`, `FT`, $`j`$, $`I`$, the rotational kinetic energy change, and the mixing velocities $`v_\mathrm{ES}`$, $`v_\mathrm{GSF}`$, $`v_\mathrm{SS}`$ and their sum. Missing groups are written as zeros. The fifth energy column, `SEG(5,·)`, is the triple-$`\alpha`$ term: COEFFT stores in it `EG(5)`, ENGEB's `E3AL` ([coefft.f, lines 297–307](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L297-L307); [coefft.f, lines 444–446](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L444-L446); [engeb.f, lines 1141–1143](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1141-L1143)), as the stitched header's "TRIPLE_ALPHA" and the old header's "3ALPHA" say (settled from the code, Nov 9, 2026).

    > **Question** ([lines 324–329](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L324-L329)). **Ionization fractions written as zeros.** The columns HII, HEII, HEIII are written as 0.0 (the line with `SFXION` is commented out), although COEFFT fills `SFXION` for every shell ([coefft.f, line 461](https://github.com/yreclab/yrec/blob/9568e13/src/coefft.f#L461)) and [STITCH](stitch.f.md#stitch) writes it ([stitch.f, lines 117–120](https://github.com/yreclab/yrec/blob/9568e13/src/stitch.f#L117-L120)). Is that intended?

    > **Question** ([lines 133–174](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L133-L174); [lines 213–251](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L213-L251)). **Duplicated code.** The labels, the `MOD2` header, and the `TLUMX` conversion repeat [PUTMODEL2](https://github.com/yreclab/yrec/blob/9568e13/src/putmodel2.f#L7-L140) and [WRTLST](wrtlst.f.md#wrtlst), and the copies have already drifted (`KTTAU` = 5 is labelled in WRTLST, not here). Should one routine be shared?


**For users** (from YREC's [Quick Start](https://yrec.readthedocs.io/en/latest/quickstart.html)). This is the `.store` file (`FSTOR`): snapshots of the model's structure during the run. Which snapshots, and what they contain, the control namelist decides: `LSTORE` (`NPRTMOD`, every how many models; `NPRTPT`, every how many shells), `LSTPCH` (the final model), and `LSTATM`, `LSTENV`, `LSTPHYS`, `LSTROT` (the atmosphere, the envelope, the microphysics, the rotation), with `LSTCH` for the stitched format.

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html) (Output):

| variable | meaning (documentation) |
| --- | --- |
| `LSTORE` | store model structures to the `.store` file at the chosen points (`LSTMOD` should be set the same; it may be redundant) |
| `LSTCH` | write interior, envelope and atmosphere in one consistent format (recommended) |
| `LSTATM`, `LSTENV` | add the atmosphere, the envelope; with both off nothing beyond the fitting point is written |
| `LSTPHYS` | add the microphysics ($`\epsilon`$, $`\kappa`$, …) |
| `LSTROT` | add the rotation data |
| `LSTPCH` | write the final model's details |

## Bugs, by priority

1. **(never occurred)** **The SCV + OPAL 2006 label is lost.** ([lines 157–165](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L157-L165)) In the `LSCV` branch, `IF (LOPALE06) EOS='SCV+O6'` sits inside `IF (LDH)`, where it is overwritten at once; without `LDH`, SCV with OPAL 2006 is labelled `SCV` in the flags line of both formats. Only with `LSCV` and `LOPALE06` on and `LDH` off. The same lines are in [WRTLST](wrtlst.f.md#wrtlst) ([wrtlst.f, suspected bug 1](wrtlst.f.md#b1)).

    **A possible fix:**

    ```diff
    --- a/src/putstore.f
    +++ b/src/putstore.f
    @@ -154,12 +154,15 @@
     C Determine equation of state flag, EOS
           EOS='SAHA  '
           IF (LDH) EOS='SAH+DH'
    +C 11/09/26 KC via Claude
    +C code changed to label SCV with OPAL 2006 and without Debye-Huckel
    +C SCV+O6; the test sat inside IF (LDH), where it was overwritten.
           IF (LSCV) THEN
              EOS='SCV   '
     C 9/24/26 MHP via Claude
     C code changed to remove the OPAL 1995/2001 equations of state
    -         IF (LDH) THEN
              IF (LOPALE06) EOS='SCV+O6'
    +         IF (LDH) THEN
                 EOS='SCV+DH'
                 IF (LOPALE06) EOS='SCDHO6'
              ENDIF
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The `LSCV` branch ran in 30 of 34 runs: 26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones, but the setting that goes wrong, SCV with OPAL 2006 and without `LDH`, held in none: YREC's cases that use SCV with OPAL 2006 also set `LDH`. Any of them with `LDH` off would reach it. The fix was not run. Intent: none found; the misplaced line is already in the first commit of the history (Apr 10, 2025), indented at the level of `IF (LDH)`, as if pasted one line low.

3. **(never occurred)** **Checked by KC** (Nov 10, 2026). **`PINDEX` gets arguments that are never set.** ([lines 55–56](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L55-L56); [line 275](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L275)) `JXBEG`, `JXEND`, and `LSHELL` are neither arguments nor in a module here, so they are undefined locals (zero and `.FALSE.` with a compiler that zero-initializes `SAVE`d locals). The burning-shell option of [PINDEX](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L6-L85), which prints every shell of the hydrogen-burning shell ([pindex.f, lines 46–70](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L46-L70)), therefore never applies, and the old format prints only every `NPRTPT`-th shell there. Only in the old format (`LSTCH` off) with `LSTMOD`, and with `NPRTPT` above 1 (its default is 1, [nmlpar_mod.f, line 169](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L169), kept by every case of YREC's that writes the old format).

    **A possible fix:** pass `LSHELL`, `JXBEG`, and `JXEND` to PUTSTORE as arguments, from WRTOUT (which has them as arguments) and from the main program (which sets them through FINDSH, [main.f, lines 586–587](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L586-L587)), as they were passed to WRTMOD in the commented-out call ([lines 361–363](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L361-L363)). The branch this reaches has two fragile points of its own ([pindex.f, suspected bug 1](pindex.f.md#b1); [pindex.f, suspected bug 2](pindex.f.md#b2)).

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): PINDEX got `JXBEG` = `JXEND` = 0 and `LSHELL` false at every call, in the 14 runs that write the old format. In 10 of them, the callers' `LSHELL` was true at a store, with the shell between points 26 and 2830. But no shell went unlisted: Every case of YREC's that writes the old format keeps `NPRTPT` at 1 (its default, [nmlpar_mod.f, line 169](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L169)), and with 1, PINDEX's general branch lists every shell, 2 to $`M-1`$ and then $`M`$ ([pindex.f, lines 73–84](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L73-L84)); `testsuite/Test_m2p0_feh+0p0_vzams150_IES2_TAMS` lists all 748 shells of its model 921 once, and `testsuite/Test_m0p95feh+0p0_GN93_TAHB` all 3,268 and 3,425 shells of its models 0 and 943 (rechecked on Nov 10). The run with the fix differs, but not because of this bug: Its track is identical, and only the `.store` file changes beyond 2% (the null change moves $`\log L`$ by up to $`1.67\times10^{-7}\,\mathrm{dex}`$ in the first case). With `LSHELL` passed, PINDEX takes its shell branch, which with `NPRTPT` = 1 also lists every shell once (loops 10, 20, and 30, [pindex.f, lines 46–72](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L46-L72)) and then lists `M` a second time ([pindex.f, line 83](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L83)): That is PINDEX's own suspected bug, `M` listed twice ([pindex.f, suspected bug 2](pindex.f.md#b2)), which nothing reaches today and this fix would. So this fix should go with that one. The bug itself shows only with `NPRTPT` above 1, which no case of YREC's sets. Intent: The commented-out call to WRTMOD ([lines 361–363](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L361-L363)) passed these three; nothing says they were dropped on purpose.

