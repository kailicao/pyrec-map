# Made-up cases for checking suspected bugs

The namelist pairs (`.nml1` and `.nml2`) used to check this site's suspected bugs by running YREC where none of YREC's own cases reaches them (Nov 9 to Dec 23, 2026); the bugs, what the runs showed, and every case are on [the bug page](../index.html). Each pair has a page beside it (`<pair>.html`, made by `scripts/namelist_viewer.py`) showing its two files with the settings that differ from its YREC case marked.

**A made-up case is defensible** when it starts from one of YREC's own cases, changes as few settings as possible, takes each changed value from YREC's documentation, another of its cases, or a table's README, and says at the head of its `.nml1` (and `.nml2`) which star it represents, what was changed and why, and which bugs it reaches. Where no defensible case reaches a bug, the bug's write-up says so. A case made for a bug that YREC has since fixed stays, with no bug named: It is among the runs that the counts on the files' pages cover.

**Running one:** as the YREC case it starts from, with `YREC_INPUT`, `YREC_START`, and `YREC_OUTPUT` set to YREC's `input/`, `startmodels/`, and an output folder. YREC's file names hold 256 characters, and a longer output path silently truncates them.

- `castelli-kttau5`: [`setups.f` bug 1](../../yrec-map/setups.f.html#b1), [`kcsurfp.f` bug 1](../../yrec-map/kcsurfp.f.html#b1); the Kurucz solar model with `KTTAU` = 5 and a Castelli-Kurucz table, as that folder's README asks.
- `custom-mix`: the AAG21 solar model with its own commented custom-mixture block switched on.
- `fcore-default`: the Kurucz solar model with `FCORE` at the code's default.
- `getfc-1`: the 2 M☉ rotating main-sequence case with `LVFC` on, a documented option that YREC's own namelists call "Not recommended."
- `getopal95-2`: the 1 M☉ helium-burning case with the AAG21 opacity table.
- `lstch-off`: `LSTCH` at its default (off) with `LSTATM` on.
- `numderiv`: [`eqstat.f` bug 1](../../yrec-map/eqstat.f.html#b1); `LNumDeriv` on, as the documentation offers.
- `reimers-rgb`, `reimers-3msun`: Reimers mass loss switched on, as the cases' own comment offers, for 1 M☉ up the giant branch ([`htimer.f` bug 1](../../yrec-map/htimer.f.html#b1)) and 3 M☉ on the main sequence ([`dburn.f` bug 1](../../yrec-map/dburn.f.html#b1)).
- `pdist-1`: [`pdist.f` bug 1](../../yrec-map/pdist.f.html#b1); a 0.3 M☉ star to the ZAMS, with `LPOUT` on: the switch of the step length in the HR diagram (nmlpar_mod.f; off by default).
- `wrtmil-1`: [`wrtmil.f` bug 1](../../yrec-map/wrtmil.f.html#b1); a solar model, with `LMILNE` on: the switch of the Milne invariants (nmlpar_mod.f; off by default); `FMILNE`: the name of their file (`YREC` does not fill in {YREC_OUTPUT} there).
- `hpoint-4`: [`hpoint.f` bug 4](../../yrec-map/hpoint.f.html#b4); a 1 M☉ star from the ZAMS to the TAMS, with `LDEBUG` on, `NPOINT` = 50: the debug tables, at every 50th model (nmlpar_mod.f; off by default); `FDEBUG`: the name of their file (`YREC` does not fill in {YREC_OUTPUT} there).
- `chkscal-1`: [`chkscal.f` bug 1](../../yrec-map/chkscal.f.html#b1); a solar model from the pre-main sequence, with `LCALST` on, `LTEFF` on: the calibration to a star's L and Teff (nmlpar_mod.f; off by default); XLS = 1, `STEFF` = 5772, `XLSTOL` = 1D-3: the Sun's, and the tolerance; `LPULSE` off: no pulsation output.
- `op95ztab-1`: [`op95ztab.f` bug 1](../../yrec-map/op95ztab.f.html#b1); a solar model, with `ZOPAL951` = 0.09: inside the tables, whose largest Z is 0.1.
- `wind-1`: [`wind.f` bug 1](../../yrec-map/wind.f.html#b1); a rotating solar model, with `LMWIND` off: the older wind law; `NUMRUN` = 4: the case's two kind cards, then the same two again, the model read from file; `ENDAGE(2)` = 1D8 and `NMODLS(4)` = 20 keep it short.
- `taucal-1`: [`envint.f` bug 1](../../yrec-map/envint.f.html#b1), [`taucal.f` bug 1](../../yrec-map/taucal.f.html#b1); a 2 M☉ star rotating at 150 km/s, to the TAMS, with `LNEWTCZ` off: the older overturn time (nmlpar_mod.f; on by default).
- `getnewenv-3`: [`getnewenv.f` bug 3](../../yrec-map/getnewenv.f.html#b3); a 0.3 M☉ star to the ZAMS, with `LMDOT` on, `DMDT0` = 1D-9: a star that gains 1e-9 M☉ a year (nmlpar_mod.f; a loss by default); `ENDAGE`(2) = 1D8, `NMODLS`(2) = 20000: room to run.
- `mdot-1`: [`mdot.f` bug 1](../../yrec-map/mdot.f.html#b1), [`getnewenv.f` bug 2](../../yrec-map/getnewenv.f.html#b2); a solar model from the pre-main sequence, with `LMDOT` on, `DMDT0` = 1D-9: a mass gain; `LDISK` on, `TDISK` = 1D-6: a disk that is gone after the first step; `NMODLS`(2) = 100, `LPULSE` off: a short run, no pulsation output.
- `getnewenv-1`: [`getnewenv.f` bug 1](../../yrec-map/getnewenv.f.html#b1), [`crrect.f` bug 1](../../yrec-map/crrect.f.html#b1); a rotating solar model from the pre-main sequence, with `LMDOT` on, `DMDT0` = 1D-10: a mass gain; `NMODLS`(2) = 600: a short run.
- `dburnm-1`: [`dburnm.f` bug 1](../../yrec-map/dburnm.f.html#b1); a rotating solar model from the pre-main sequence, with `LMDOT` on, `DMDT0` = -1D-11: a mass loss; `NMODLS`(2) = 600: a short run.
- `grsett-1`: [`grsett.f` bug 1](../../yrec-map/grsett.f.html#b1), [`grsett.f` bug 2](../../yrec-map/grsett.f.html#b2); a solar model with settling, with `LNEWDIF` off, `LDIFLI` off: the older settling routines (docs/source/namelist_physics.md, legacy options); `LDIFZ` off, `LTHOUL` off, `ILAMBDA` = 2: helium alone, with the coefficients that go with it.
- `setup_grsett-1`: [`setup_grsett.f` bug 1](../../yrec-map/setup_grsett.f.html#b1); a solar model with settling, with `LNEWDIF` off, `LDIFLI` off: the older settling routines (docs/source/namelist_physics.md, legacy options); `ILAMBDA` = 4: the Coulomb logarithm for each pair of species; `CSTMIXING` = 0.5: the settling at half its strength.
- `altabinit-3`: [`altabinit.f` bug 3](../../yrec-map/altabinit.f.html#b3); a solar model with Allard atmospheres, with `ALATM_FeH` = -0.3: an [Fe/H] that `Nextgen2.all` does not hold (0 by default).
- `kemcom-1`: [`kemcom.f` bug 1](../../yrec-map/kemcom.f.html#b1); a solar model, with `KEMMAX` = 2: the most iterations of the network (50 by default).
- `rscale-1`: [`rscale.f` bug 1](../../yrec-map/rscale.f.html#b1); a 1 M☉ star from the pre-main sequence, with `LNEWCP` on, `ANEWCP` = 'LI7', `ATMP` = 'ABS', `XNEWCP` = 1.5: one species set to a mass fraction above 1 (the case's own commented block, with another species and value); `NMODLS(2)` = 5: a short run.
- `rotmix-2`: [`rotmix.f` bug 2](../../yrec-map/rotmix.f.html#b2); a 2 M☉ star rotating at 150 km/s, with `LDIFY` on: helium settling, in a star without a surface convection zone.
- `stitch-6`: [`stitch.f` bug 6](../../yrec-map/stitch.f.html#b6); a spotted 1 M☉ star to the ZAMS, with `SENV0A(1)` = -1.0D-7: the thin envelope that the deck's own comment names.
- `starin-2`: [`starin.f` bug 2](../../yrec-map/starin.f.html#b2); a 1 M☉ star from the pre-main sequence, with `SENV0A(1)` = -2.0615D-7: just outside the starting model's fitting point; `NMODLS(2)` = 5: a short run.

No made-up case was built for [`getopal95.f` bug 1](../../yrec-map/getopal95.f.html#b1): It needs a cool hydrogen-poor surface, which none of YREC's cases or documents use, and which YREC cannot build faithfully from the models it ships.
- `getw-2`: [`getw.f` bug 2](../../yrec-map/getw.f.html#b2); a rotating solar model from the pre-main sequence, with `LINSTB` off: no rotational instabilities; two more run cards, a rescaling of $`X`$ to 0.70 at 0.5 Gyr (`KINDRN` = 2, four models) and an evolution to 1 Gyr; `LPULSE` off: no pulsation output.
- `starin-6`: [`starin.f` bug 6](../../yrec-map/starin.f.html#b6); YREC's solar calibration, with `LCORE` on: the extension of the core that most of the test suite uses, with its own `FCORE` = 10.
- `starin-7`: [`starin.f` bug 7](../../yrec-map/starin.f.html#b7); a solar model from the pre-main sequence, with settling, with `LEXCOM` off: the code's default (nmlpar_mod.f); `LPULSE` off: no pulsation output.
