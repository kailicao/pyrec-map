## Explanation

**Purpose.** `WRTHEAD` writes the header lines of the output files at the start of each run of a job: a line describing the run in the main output, and the track file's column header.

**How it fits.**
- **Inputs:** the arguments, the stellar mass `SMASS` (solar masses), the mixing length `CMIXL` and the run index `NK`; and through modules: the run's kind `IRESCA(NK)` (`RUNLOOP_MOD`, formerly `CKIND`), its number of models `NMODLS(NK)` and `LFIRST(NK)` (`NMLPAR_MOD`, namelist settings), the initial $`X`$ and $`Z`$ (`XENV0`, `ZENV0` in `LABEL_MOD`), the namelist switch `LTRACK` and the track format's version `ITRVER` (`NMLPAR_MOD`, `ITRVER` 1 by default; read by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)), and the units `IOWR`, `ITRACK` (`IOUNITS_MOD`).
- **Who calls it:** the main program, [main.f](main.f.md#file-level), once per run.
- **Outputs:** a line on `IOWR` ("RUN= … EVOLVE," "RESCALE" or "RESCALE&EVOLVE"); with `LTRACK`, for a run that reads its starting model (`LFIRST(NK)`), a version line and the column names on `ITRACK`. The data lines under these headers are written by [WRTOUT](wrtout.f.md#wrtout), which must match them.

**Design.** The column names depend on `ITRVER`: 0, one long line of names (G. Somers 11/14); 1, a description in comment lines (except two lines of format 1505, " Neutrinos …" and '    "        " cont: …', which do not start with `#`); 2, the same plus the rotation columns (whose line, format 1510, does not start with `#` either); 3, a short list. For `ITRVER` = 0 the 83 names of format 1504 match, in number and order, the 83 values that [WRTOUT](wrtout.f.md#wrtout) writes with format 1499; nothing in the code checks this, and the comment asks that `ITRVER` change whenever the track file does ([lines 89–90](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L89-L90)) (settled from the code, Nov 9, 2026: [lines 131–148](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L131-L148); [wrtout.f, lines 563–573](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L563-L573)). The headers of versions 1–3 do not match their data (bug 1).

> **Question** ([lines 112–114](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L112-L114); [lines 115–131](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L115-L131)). **The comment and the active code.** For `ITRVER = 0`, the comment says "Uncomment the following block if desired," but the block that follows is commented out and a second version (format 1504) is active. Which is current, and can the comment and the commented-out format go?

> **Question** ([lines 131–148](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L131-L148)). **The column line is not a comment.** In format 1504, the line of column names does not start with `#`, unlike the lines around it, so a reader that skips `#` lines reads it as data. Is it intended, as a header row for readers that take the column names from the file?

**For users** (from YREC's [User Guide](https://yrec.readthedocs.io/en/latest/userguide.html)). The track file is the run's history, one line per model with `ITRVER` = 0, the format recommended. The two lines of `DESCRIP` in the control namelist, the run's description, head the track file too, but [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) writes them, before this header.

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html): `ITRVER` chooses the format of the `.track` file; 0 (one line per model) is strongly recommended, though the default is 1.

## Bugs, by priority

1. **(wrong output)** **The headers of track versions 1, 2, and 3 do not match the data.** ([lines 152–176](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L152-L176); [wrtout.f, lines 575–646](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L575-L646)) For `ITRVER` = 1 (the default) and 2, WRTOUT writes for each model: a first line of 14 values whose last five are the base of the convection zone (`CZsurf_R`, `CZsurf_T`, `CZsurf_D`, `CZsurf_P`, `CZsurf_O`; [wrtout.f, lines 575–577](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L575-L577)), which format 1505 does not name; a central line whose ninth value is the total moment of inertia `HITOT` ([wrtout.f, lines 578–580](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L578-L580)), not named; a neutrino line of the Cl and Ga rates and 10 fluxes ([wrtout.f, lines 592–593](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L592-L593)), where the header names 8 fluxes and no rates; and a second surface line of H2, Li6, Li7, Be9, X, Y, Z, and Z/X ([wrtout.f, lines 596–598](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L596-L598)), where the header names the first four. For version 2 the rotation line has nine values (`SJTOT`, `SKEROT`, `HITOT`, `HICZ`, $`\Omega`$ at the surface and center, `ROTP`, `ROTV`, `TAUCZ`; [wrtout.f, lines 637–639](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L637-L639)), where format 1510 names four. For version 3 the tenth value is `CZsurf_R` ([wrtout.f, lines 644–646](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L644-L646)), where format 1515 says "% Grav Energy" (the line that computed it is commented out, [wrtout.f, lines 642–643](https://github.com/yreclab/yrec/blob/9568e13/src/wrtout.f#L642-L643)). And three header lines do not start with `#` ([lines 158–159](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L158-L159); [line 164](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L164); [line 171](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L171)), so a reader that skips `#` lines takes them for data. What follows: a user who reads a track of version 1, 2, or 3 by its header assigns columns wrongly; the run itself is not affected. On by default (`LTRACK` true and `ITRVER` 1: [nmlpar_mod.f, line 59](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L59); [nmlpar_mod.f, line 142](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L142)), though the documentation recommends version 0.

    **A possible fix** (the comment at [lines 89–90](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L89-L90) may also call for a new `ITRVER`):

    ```diff
    --- a/src/wrthead.f
    +++ b/src/wrthead.f
    @@ -149,31 +149,37 @@
     C G Somers END.
              ELSE IF(ITRVER .EQ. 1) THEN
                 WRITE(ITRACK, 1505)
    +C 11/09/26 KC via Claude
    +C code changed to make the headers of ITRVER = 1, 2 and 3 name the
    +C columns WRTOUT writes, each line starting with '#'.
      1505       FORMAT(
          1'# Model #, shells, AGE, log(L/Lsun), log(R/Rsun), log(g),',
    -     1' log(Teff), Mconv. core, Mconv. env.)' ,/,
    -     2'# Central: log(T), log(RHO), log(P), BETA, ETA, X, Y, Z',/,
    +     1' log(Teff), Mconv. core, Mconv. env.; CZ base: R, T, Rho,',
    +     1' P, kappa',/,
    +     2'# Central: log(T), log(RHO), log(P), BETA, ETA, X, Y, Z,',
    +     2' total I',/,
          3'# Luminosity: ppI, ppII, ppIII, CNO, triple-alpha,',
          3' He-C, gravity, neutrinos (old)',/,
    -     3' Neutrinos (1E10 erg/CM^2 at earth): pp, pep, hep, Be7,',
    -     3' B8, N13, O15, F17',/,
    +     3'# Cl SNU, Ga SNU, Neutrinos (1E10/CM^2/S at earth): pp,',
    +     3' pep, hep, Be7, B8, N13, O15, F17, diag1, diag2',/,
          4'# Central Abundances: He3, C12, C13, N14, N15, O16,',
          4' O17, O18',/,
          5'# Surface Abundances: He3, C12, C13, N14, N15, O16,',
          5' O17,O18',/,
    -     6'    "        " cont: H2, Li6, Li7, Be9',/,
    +     6'#    "        " cont: H2, Li6, Li7, Be9, X, Y, Z, Z/X',/,
          7'# H shell loc: mass frac-base, midpoint, top; radius frac-',
          7'base, midpoint, top')
              ELSE IF(ITRVER .EQ. 2) THEN
                 WRITE(ITRACK, 1505)
                 WRITE(ITRACK, 1510)
      1510       FORMAT(
    -     1' Jtot, K.E. Rotation, OMEGAsurf, OMEGAcenter')
    +     1'# Jtot, K.E. Rotation, total I, CZ I, OMEGAsurf,',
    +     1' OMEGAcenter, Prot (days), Vrot (km/s), TauCZ (s)')
              ELSE IF(ITRVER .EQ. 3) THEN
               WRITE(ITRACK, 1515)
      1515       FORMAT(
          1'#Model #, shells, AGE, log(L/Lsun), log(R/Rsun), log(g),',
    -     1' log(Teff), Mconv. core, Mconv. env., % Grav Energy, X env')
    +     1' log(Teff), Mconv. core, Mconv. env., R CZ base, X env')
              END IF
           END IF
     
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached in any of 34 runs (26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones). The header was written in the 33 runs that got past their start (once each, three times in `examples/run_standard_solar_model/Test_solarcal_noGS_norot`, which has several runs), always with `ITRVER` = 0: Every one of YREC's cases sets it, and the made-up ones keep their case's value. Not run: the default `ITRVER` = 1, which a namelist without the line gets, or 2 or 3. Intent: The comment at [lines 89–90](https://github.com/yreclab/yrec/blob/9568e13/src/wrthead.f#L89-L90) asks for a new version number whenever the track file changes, so the lines seem to have grown without their headers.

    **Run again with one switch** (Dec 16, 2026). YREC's $`0.3\,M_\odot`$ case `testsuite/Test_m0p3feh+0p0GS98_base_ZAMS` was run with `ITRVER` = 1, the code's default ([nmlpar_mod.f, line 142](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L142)), with `docs/source/namelist_control.md` (line 138) naming `ITRVER` the toggle for the track's formats, and with a line added after the header's version line that counted how often the header was written and with which version. The header was written once, for the run that reads the starting model, with version 1, and the run wrote 266 models; two of its lines (the neutrinos and the surface abundances' continuation) do not start with `#`. With the page's fix, only the header's four lines changed: Every number in the `.track` and `.short` files is the same, and the `.store` file is identical, while a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$) moves the `.track` by up to $`1.2\times10^{-7}`$ relative. The same header was written with version 2 in the run for [wrtout.f, suspected bug 1](wrtout.f.md#b1).

### WRTHEAD

Writes the run line and the track file's header (by version `ITRVER`).
