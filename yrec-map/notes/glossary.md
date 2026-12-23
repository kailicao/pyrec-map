# Glossary

Every variable declared in one of YREC's 85 modules (898 in all), under its current name in lower case, as pyrec writes it. Some of YREC's names are not intuitive, and their history explains why: many are short, from the days of Fortran 77, and their types are implied by the first letter (`a`–`h` and `o`–`z` real, `i`–`n` integer, `l` logical). They are kept and explained here rather than renamed (Kaili Cao, Oct 31, 2026); every file page lists the variables its source uses, linked to their entries. The physics is written in the YREC paper's symbols (the overview's Notation); "log" is base 10 unless stated. Where neither the code nor YREC's documentation says what a variable holds, or its units, the entry says what is known and asks, in italics (42 entries). The constants and the input/output units come first, then the namelist modules, then the other modules in alphabetical order. An array's dimensions follow its meaning in parentheses, as in `(JSON)`, where `json` is the maximum number of shells.

## CONSTANTS_MOD

The physical and mathematical constants (solar units, $`\ln 10`$, $`\pi`$, $`G`$, $`\sigma`$, the gas constant, and their logarithms), all `REAL*8` and, apart from `CAVOG`, set at run time.

- **`c4pi`**: $`4\pi`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`c4pi3l`**: $`\log_{10}(4\pi/3)`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, 4 PI over 3, Log.
- **`c4pil`**: $`\log_{10} 4\pi`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, 4 PI, Log.
- **`ca3`**: $`a/3 = 4\sigma/3c`$, the radiation constant over three, in $`\mathrm{erg\,cm^{-3}\,K^{-4}}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`ca3l`**: $`\log_{10}(a/3)`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) but never read.
- **`cavog`**: Avogadro's number, defined as $`1/m_u`$ with $`m_u = 1.6605402\times10^{-24}\,\mathrm{g}`$, in $`\mathrm{g}^{-1}`$; a `PARAMETER`; read by [`ENGEB`](engeb.f.md#engeb) and [`DEUTRATE`](deutrate.f.md#deutrate) in the deuterium-burning rate. *Name:* C, AVOGadro.
- **`cc13`**: $`1/3`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) (and earlier, to the same value, in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)). *Name:* C, 1 over 3.
- **`cc23`**: $`2/3`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) (and in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)).
- **`cdelrl`**: $`-\log_{10}(4\pi/3) - \log_{10}\sigma - \log_{10}16`$, the constant of the radiative gradient $`\nabla_\mathrm{rad}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, DEL R ($`\nabla_\mathrm{rad}`$), Log.
- **`cgas`**: the molar gas constant $`\mathcal{R}`$, $`8.314510\times10^{7}\,\mathrm{erg\,mol^{-1}\,K^{-1}}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`cgl`**: $`\log_{10} G`$ (−7.17571, for $`G = 6.67259\times10^{-8}`$ cgs); set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, G, Log.
- **`cln`**: $`\ln 10`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) (and earlier in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)); read by 68 files. *Name:* C, LN.
- **`clndp`**: $`\ln 10`$, the value `CLN` is copied from; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`clni`**: $`1/\ln 10`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, LN Inverse.
- **`clnsun`**: $`\ln 10/L_\odot`$, in $`\mathrm{erg^{-1}\,s}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`clsun`**: the solar luminosity $`L_\odot`$, in $`\mathrm{erg\,s^{-1}}`$ (default 3.8515D33); in the `PHYSICS` namelist, so a run can change it. *Name:* C for constant, L for luminosity, SUN. *In pyrec's YAML:* `run: solar_luminosity` (erg s^-1).
- **`clsunl`**: $`\log_{10} L_\odot`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`cmbol`**: the Sun's bolometric magnitude, 4.79; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, M BOLometric.
- **`cmixl2`**: $`1/3`$, a constant of the mixing-length theory; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`cmixl3`**: $`16\sqrt2\,\sigma`$, a constant of the mixing-length theory, in $`\mathrm{erg\,cm^{-2}\,s^{-1}\,K^{-4}}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`cmkh`**: $`\log_{10}[(2\pi m_e)^{3/2}k^{5/2}/h^3]`$, for the Saha equation (cgs); set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, $`m_e`$, $`k`$, $`h`$.
- **`cmkhn`**: set and read nowhere.
- **`cmsun`**: the solar mass $`M_\odot`$, $`1.9891\times10^{33}\,\mathrm{g}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`cmsunl`**: $`\log_{10} M_\odot`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) but never read.
- **`cpi`**: $`\pi`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`crsun`**: the solar radius $`R_\odot`$, in $`\mathrm{cm}`$ (default 6.9598D10); in the `PHYSICS` namelist, so a run can change it. *Name:* C, R for radius, SUN. *In pyrec's YAML:* `run: solar_radius` (cm).
- **`crsunl`**: $`\log_{10} R_\odot`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`csecyr`**: seconds per year, $`3.1558\times10^{7}\,\mathrm{s\,yr^{-1}}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, SEConds per YeaR.
- **`csig`**: the Stefan–Boltzmann constant $`\sigma`$, $`5.67051\times10^{-5}\,\mathrm{erg\,cm^{-2}\,s^{-1}\,K^{-4}}`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C, SIGma.
- **`csigl`**: $`\log_{10}\sigma`$; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`c_2`**: $`c_2 = 0.0506`$, the constant of the centrifugal term in the Matt et al. wind law; set in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500), read by [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind).

## IOUNITS_MOD

The Fortran logical unit numbers of every input and output file, all `INTEGER*4`, assigned in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) (fixed in the code, not inputs).

- **`ialex06`**: unit 90, the low-temperature opacities of Ferguson et al. ([2005](https://ui.adsabs.harvard.edu/abs/2005ApJ...623..585F)), called ALEX06 in the code, read by [`READALEX06`](https://github.com/yreclab/yrec/blob/9568e13/src/readalex06.f#L18-L141). *Name:* I for unit, ALEXander 2006.
- **`iclcd`**: unit 91, the acoustic-depth output; assigned only with `LACOUT`.
- **`icondopacp`**: unit 75, the Potekhin conductive opacities, read by [`CONDOPACP`](condopacp.f.md#condopacp); declared `IcondOpacP`. *Name:* I, CONDuctive OPACities, Potekhin.
- **`idebug`**: unit 18, reserved for debugging output.
- **`ifermi`**: unit 15, the Fermi–Dirac tables, read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`ifirst`**: unit 12, the starting model.
- **`ijlast`**: the unit to which [`WRTOUT`](wrtout.f.md#wrtout) writes the model with `LJLAST` (acoustic-depth output), but assigned nowhere; the branch never runs, since `LACOUT` cannot be turned on.
- **`ilast`**: unit 11, the last model.
- **`iliv95`**: unit 48, the OPAL95 opacity table, read by [`LL95TBL`](ll95tbl.f.md#ll95tbl).
- **`imilne`**: unit 21, Milne's invariant variables, written by [`WRTMIL`](wrtmil.f.md#wrtmil).
- **`imodpt`**: unit 22, the shell-by-shell output of models.
- **`ioatm`**: unit 38, the Kurucz model atmospheres, read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`ioatma`**: unit 66, the Allard model atmospheres, read by [`ALFILEIN`](alfilein.f.md#alfilein).
- **`iopale`**: unit 49, the OPAL 2006 equation of state, read by [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163).
- **`iopatm`**: unit 26, the atmosphere for a pulsation code (also opened by [`PDIST`](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L14-L125)).
- **`iopenv`**: unit 25, the envelope for a pulsation code.
- **`iopmod`**: unit 24, the interior model for a pulsation code.
- **`iopurez`**: unit 62, the pure-metal ("pure Z," $`Z = 1`$) LAOL89 opacity table, read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74) (PARMIN's comment calls it "pure CN").
- **`iowr`**: unit 6, the status output (the screen); the [main program](main.f.md#file-level) sets it to 9 before calling PARMIN, which overwrites it.
- **`irun`**: unit 13, the `PHYSICS` namelist, read by PARMIN.
- **`iscvh`**: unit 72, the hydrogen table of the SCV equation of state, read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396).
- **`iscvhe`**: unit 73, the helium table of the SCV equation of state, read by SETUPS.
- **`iscvz`**: unit 74, the metals table of the SCV equation of state, read by SETUPS.
- **`ishort`**: unit 20, all diagnostic information, the `.short` file.
- **`isnu`**: unit 33, the solar neutrino fluxes. *Name:* I, SNU (the solar neutrino unit).
- **`isound`**: unit 500, the sound-speed profile, written by [`WRTMOD`](wrtmod.f.md#wrtmod) with `LSOUND`.
- **`istand`**: unit 14, the `CONTROL` namelist, read by PARMIN.
- **`istor`**: unit 23, the saved models, usable as starting models.
- **`itrack`**: unit 19, the evolutionary track.

## NMLBYPASS_MOD

The namelist variables that serve only to set other quantities, or are kept for later development, read by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) and [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) but by no physics routine; all are in the `PHYSICS` namelist unless an entry says `CONTROL`.

- **`flag_dw`**: with `LNEWVARS`, copied by [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) into `HPTTOL(12)` ([`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279)): the largest spacing in $`\log\Omega`$ between shells, rotating models only (REMAP's comment), or, as the documentation puts it, the threshold for preserving $`\Omega`$ discontinuities; in $`\mathrm{dex}`$, default 0.10. *Name:* the difference in $`\Omega`$ (W) at which a shell boundary is flagged. *In pyrec's YAML:* `rezoner: named_domega`.
- **`flag_dx`**: with `LNEWVARS`, copied into `HPTTOL(3)`: the difference in $`X`$ between neighbouring shells above which their boundary is flagged, to avoid numerical diffusion; default 0.05. *Name:* the X difference (DX) that flags a boundary. *In pyrec's YAML:* `rezoner: named_dx` (mass fraction).
- **`flag_dz`**: with `LNEWVARS`, copied into `HPTTOL(4)`: the same for $`Z`$; default 0.05. *In pyrec's YAML:* `rezoner: named_dz` (mass fraction).
- **`fo`**: default 1.0; written to the `.short` file only, in [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)'s summary line, labelled "COUPLING"; read nowhere else. *What it once controlled is not stated: what does "FO" stand for?* *In pyrec's YAML:* `rotation: fo_unused`.
- **`isetiso`**: in `CONTROL`, integer, default 0: whether to impose the isotope ratios and light-element abundances on the starting model; with 1, PARMIN checks the mixture named by `AISO` (`'L21'`, or `'CUS'` for the custom values) and [`STARIN`](starin.f.md#starin) applies it. *The documentation gives 2 for the custom mixture, while the code tests only `ISETISO = 1` and takes the custom one from `AISO = 'CUS'`: does 2 still do anything?* *Name:* SET ISOtopes. *In pyrec's YAML:* `composition: set_isotopes`.
- **`isetmix`**: in `CONTROL`, integer, default 0: whether to impose a CNO mixture on the starting model; with 1, PARMIN takes the preset named by `AMIX` (`GS98`, `AAG21`, `M22P`, `M22M`) or, for `'CUS'`, the fractions `FRAC_C`, `FRAC_N`, `FRAC_O`, and STARIN applies them. *The documentation gives 2 for the custom mixture, while the code tests only `ISETMIX = 1` and takes the custom one from `AMIX = 'CUS'`: does 2 still do anything?* *Name:* SET MIXture. *In pyrec's YAML:* `network: set_cno_mixture`.
- **`lenvg`**: logical, default `.FALSE.`; read nowhere (the documentation: "Not used. Outer-layer structure calculation after convergence"); it came from the former `COMMON/ENVGEN/`. *In pyrec's YAML:* `atmosphere: envelope_g_unused`.
- **`lnewnuc`**: logical, default `.FALSE.`; with it, [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) derives the rate factors `SSTANDARD` ([`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279)) and `QS0E`, `QQS0EE`, `FC12`, `FO16` ([`CROSS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/cross_mod.f#L19-L29)) from the S-factors `S0_*`, `S0P_*`, `S0PP_*`. *Name:* L for logical, NEW NUClear cross-section format (the documentation). *In pyrec's YAML:* `network: new_s_factors`.
- **`lnewvars`**: logical, default `.FALSE.`; with it, [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) copies the `TOL_*`, `FLAG_*` and `TIME_*` variables and `LSTRUCT_TIME` into `HPTTOL`, `ATIME`, `LPTIME`, `DTWIND` and `DTDIF`. *Name:* NEW VARiable names for the tolerances (the documentation). *In pyrec's YAML:* `timestep: named_limits`.
- **`lstruct_time`**: logical, default `.FALSE.`; with `LNEWVARS`, copied into `LPTIME`: limit the time step by the changes of $`T`$, $`P`$, $`r`$, $`L`$ at any shell (`TIME_DT`, `TIME_DP`, `TIME_DR`, `TIME_DL`), used on the pre-main sequence only, and switched off once $`\epsilon_\mathrm{grav}`$ turns negative near the ZAMS (the documentation). *Name:* STRUCTural changes limit the TIME step. *In pyrec's YAML:* `timestep: named_structure_limit`.
- **`lxbe91`**: logical, default `.FALSE.`; with it, [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) sets the factor `SBE91` = `XSBE91`/1.1 for the $`\mathrm{p}({}^9\mathrm{Be},\gamma)`$ cross section. *Name:* L, cross section (X) of Be9, channel 1. *In pyrec's YAML:* `network: use_cross_section_be9_gamma`.
- **`lxbe92`**: logical, default `.FALSE.`; with it, PARMIN sets `SBE92` = `XSBE92`/1.5D4 for $`\mathrm{p}({}^9\mathrm{Be},\mathrm{d})`$ (the documentation labels it a $`\mathrm{p}+{}^6\mathrm{Li}`$ channel, a slip). *In pyrec's YAML:* `network: use_cross_section_be9_d`.
- **`lxbe93`**: logical, default `.FALSE.`; with it, PARMIN sets `SBE93` = `XSBE93`/1.5D4 for $`\mathrm{p}({}^9\mathrm{Be},\alpha)`$ (the documentation labels it a $`\mathrm{p}+{}^6\mathrm{Li}`$ channel, a slip). *In pyrec's YAML:* `network: use_cross_section_be9_alpha`.
- **`lxli6`**: logical, default `.FALSE.`; with it, PARMIN sets `SLI6` = `XSLI6`/5.5D3 for the $`\mathrm{p}+{}^6\mathrm{Li}`$ cross section. *In pyrec's YAML:* `network: use_cross_section_li6`.
- **`lxli7`**: logical, default `.FALSE.`; with it, PARMIN sets `SLI7` = `XSLI7`/52 for the $`\mathrm{p}+{}^7\mathrm{Li}`$ cross section. *In pyrec's YAML:* `network: use_cross_section_li7`.
- **`npenv`**: in `CONTROL`, integer, no default; [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) sets it to 9999 when not positive, as it does `NPOINT` and `NPRTMOD`; read nowhere else. *What it counts is not stated: an interval between envelope printouts, as its name suggests?* *In pyrec's YAML:* `output: envelope_every` (models).
- **`pmma`**: the index $`a`$ of the Matt et al. wind law (`LMWIND`): the mass-loss rate scales as $`\Omega^a`$ (through $`L_X/L_\mathrm{bol}`$); default 2.0, reset by `AWIND` ('K97' and 'V13': 2); [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) derives from it the exponent `EXW`. Used as given only with `AWIND = 'CUS'`. *In pyrec's YAML:* `mass_loss: matt_a`.
- **`pmmb`**: the index $`b`$ of the wind law: the field strength scales as $`(\Omega R^c)^b`$; default 1.0 ('K97' and 'V13': 1); enters `EXW`. *In pyrec's YAML:* `mass_loss: matt_b`.
- **`pmmc`**: the index $`c`$ of the wind law (the power of $`R`$ in the field strength's $`(\Omega R^c)^b`$); default 2.0 ('K97': 2, 'V13': 0); enters `EXR`. *In pyrec's YAML:* `mass_loss: matt_c`.
- **`pmmd`**: the index $`d`$ of the wind law: the field strength scales as $`\tau_\mathrm{cz}^d`$, and $`d`$ also switches the centrifugal and photospheric-pressure terms; default 0.0 ('K97': 0, 'V13': 1); enters `EXPR`, `EXCEN`. *In pyrec's YAML:* `mass_loss: matt_d`.
- **`pmmjd`**: the normalization of $`\dot J`$ in the wind law, default 1.32D30; [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) sets `CONSTFACTOR` = `FK`·`PMMJD`/`PMMSOLW`$`^{a_\Omega}`$. *Units not stated: the solar $`\dot J`$ in $`\mathrm{g\,cm^2\,s^{-2}}`$?* *In pyrec's YAML:* `mass_loss: matt_jdot_scale`.
- **`pmmm`**: the index $`m`$ of the wind law (the power of the field strength, $`B^{4m}`$, and of $`\dot M^{1-2m}`$ in $`\dot J`$); default 0.5 ('K97': `ALFA`/3, 'V13': 0.22); enters `EXW`, `EXR`, `EXM`, `EXL`, `EXPR`, `EXCEN`. *In pyrec's YAML:* `mass_loss: matt_m`.
- **`pmmmd`**: default 1.27D12; read nowhere. *What it holds is not stated: the solar mass-loss rate $`\dot M_\odot`$, in $`\mathrm{g\,s^{-1}}`$?* *In pyrec's YAML:* `mass_loss: matt_mdot_unused`.
- **`r14_15`**: in `CONTROL`, the $`^{14}\mathrm{N}/{}^{15}\mathrm{N}`$ ratio, default 411.9 (Lodders [2021](https://ui.adsabs.harvard.edu/abs/2021SSRv..217...44L)); [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) only checks that a custom value is not negative; a placeholder, $`^{15}\mathrm{N}`$ is not followed (the documentation). *Name:* Ratio of 14 to 15. *In pyrec's YAML:* `composition: n14_n15`.
- **`r16_17`**: in `CONTROL`, the $`^{16}\mathrm{O}/{}^{17}\mathrm{O}`$ ratio, default 471.4; checked like `R14_15`; a placeholder, $`^{17}\mathrm{O}`$ is not followed. *The default is close to the solar $`^{16}\mathrm{O}/{}^{18}\mathrm{O}`$ ratio, while `R16_18`'s 2693.0 is close to $`^{16}\mathrm{O}/{}^{17}\mathrm{O}`$: are the two defaults swapped ([`STARIN`'s suspected bug 3](starin.f.md#b3))?* *In pyrec's YAML:* `composition: o16_o17`.
- **`s0_1_1`**: $`S_0`$ of $`\mathrm{p}+\mathrm{p}`$, in $`\mathrm{keV\,b}`$, default 4.01D-22 (Solar Fusion II); with `LNEWNUC`, [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) sets `SSTANDARD(1)` to its ratio to the reference 4.07D-22. *Name:* S0, then the reacting nuclei by mass number (1 for p, 3 for $`^3\mathrm{He}`$, 12 for $`^{12}\mathrm{C}`$, …). *In pyrec's YAML:* `network: s0_pp` (keV b).
- **`s0_1_12`**: $`S_0`$ of $`\mathrm{p}+{}^{12}\mathrm{C}`$, $`\mathrm{keV\,b}`$, default 1.34; gives `SSTANDARD(4)` (reference 1.45). *In pyrec's YAML:* `network: s0_p_c12` (keV b).
- **`s0_1_13`**: $`S_0`$ of $`\mathrm{p}+{}^{13}\mathrm{C}`$, $`\mathrm{keV\,b}`$, default 7.6; gives `SSTANDARD(5)` (reference 5.5). *In pyrec's YAML:* `network: s0_p_c13` (keV b).
- **`s0_1_14`**: $`S_0`$ of $`\mathrm{p}+{}^{14}\mathrm{N}`$, $`\mathrm{keV\,b}`$, default 1.66; gives `SSTANDARD(6)` (reference 3.32). *In pyrec's YAML:* `network: s0_p_n14` (keV b).
- **`s0_1_15_c12alp`**: $`S_0`$ of $`^{15}\mathrm{N}(\mathrm{p},\alpha){}^{12}\mathrm{C}`$, $`\mathrm{keV\,b}`$, default 7.3D4; with `LNEWNUC`, sets `FC12` (its ratio to 6.75D4), one side of the N15+p branching. *Name:* p+15 giving C12 + ALPha. *In pyrec's YAML:* `network: s0_p_n15_alpha` (keV b).
- **`s0_1_15_o16`**: $`S_0`$ of $`^{15}\mathrm{N}(\mathrm{p},\gamma){}^{16}\mathrm{O}`$, $`\mathrm{keV\,b}`$, default 36; sets `FO16` (its ratio to 64), the other side of the branching. *Name:* p+15 giving O16. *In pyrec's YAML:* `network: s0_p_n15_gamma` (keV b).
- **`s0_1_16`**: $`S_0`$ of $`\mathrm{p}+{}^{16}\mathrm{O}`$, $`\mathrm{keV\,b}`$, default 10.6; gives `SSTANDARD(7)` (reference 9.4). *In pyrec's YAML:* `network: s0_p_o16` (keV b).
- **`s0_1_be7e`**: the proportionality constant of $`^7\mathrm{Be}+\mathrm{e}^-`$ capture (in its linear term, REMAP's comment), default 1.7709D-10; gives `SSTANDARD(15)` (reference 1.752D-10). *Units not stated: which units does it take?* *Name:* Be7 + Electron. *In pyrec's YAML:* `network: s0_be7_e`.
- **`s0_1_be7p`**: $`S_0`$ of $`\mathrm{p}+{}^7\mathrm{Be}`$, $`\mathrm{keV\,b}`$, default 0.0208; gives `SSTANDARD(16)` (reference 0.0243). *Name:* Be7 + P. *In pyrec's YAML:* `network: s0_p_be7` (keV b).
- **`s0_3_3`**: $`S_0`$ of $`^3\mathrm{He}+{}^3\mathrm{He}`$, $`\mathrm{keV\,b}`$, default 5.21D3; gives `SSTANDARD(2)` (reference 5.15D3). *In pyrec's YAML:* `network: s0_he3_he3` (keV b).
- **`s0_3_4`**: $`S_0`$ of $`^3\mathrm{He}+{}^4\mathrm{He}`$, $`\mathrm{keV\,b}`$, default 0.56; gives `SSTANDARD(3)` (reference 0.54). *In pyrec's YAML:* `network: s0_he3_he4` (keV b).
- **`s0_hep`**: $`S_0`$ of the hep reaction ($`^3\mathrm{He}+\mathrm{p}`$), $`\mathrm{keV\,b}`$, default 8.6D-20; gives `SSTANDARD(17)` (reference 8.0D-20). *In pyrec's YAML:* `network: s0_hep` (keV b).
- **`s0_pep`**: the pep rate's proportionality constant relative to $`\mathrm{p}+\mathrm{p}`$ (REMAP's comment), default 3.5734D-6; gives `SSTANDARD(14)` (reference 3.4848D-6). *Units not stated: which units does it take?* *In pyrec's YAML:* `network: s0_pep`.
- **`s0p_1_1`**: $`S'`$ of $`\mathrm{p}+\mathrm{p}`$, the first derivative of $`S`$ in energy, in $`\mathrm{b}`$, default 4.49D-24; with `LNEWNUC`, [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) sets `QS0E(1)` to $`(S'/S_0)`$ over that of Adelberger et al. ([1998](https://ui.adsabs.harvard.edu/abs/1998RvMP...70.1265A)). *Name:* S0 Prime. *In pyrec's YAML:* `network: s0_slope_pp` (b).
- **`s0p_1_12`**: $`S'`$ of $`\mathrm{p}+{}^{12}\mathrm{C}`$, $`\mathrm{b}`$, default 2.6D-3; gives `QS0E(4)`. *In pyrec's YAML:* `network: s0_slope_p_c12` (b).
- **`s0p_1_13`**: $`S'`$ of $`\mathrm{p}+{}^{13}\mathrm{C}`$, $`\mathrm{b}`$, default -7.83D-3; gives `QS0E(5)`. *In pyrec's YAML:* `network: s0_slope_p_c13` (b).
- **`s0p_1_14`**: $`S'`$ of $`\mathrm{p}+{}^{14}\mathrm{N}`$, $`\mathrm{b}`$, default -3.3D-3; gives `QS0E(6)`. *In pyrec's YAML:* `network: s0_slope_p_n14` (b).
- **`s0p_1_16`**: $`S'`$ of $`\mathrm{p}+{}^{16}\mathrm{O}`$, $`\mathrm{b}`$, default -5.4D-2; gives `QS0E(7)`. *In pyrec's YAML:* `network: s0_slope_p_o16` (b).
- **`s0p_1_be7p`**: $`S'`$ of $`\mathrm{p}+{}^7\mathrm{Be}`$, $`\mathrm{b}`$, default -3.12D-5; gives `QS0E(8)`. *In pyrec's YAML:* `network: s0_slope_p_be7` (b).
- **`s0p_3_3`**: $`S'`$ of $`^3\mathrm{He}+{}^3\mathrm{He}`$, $`\mathrm{b}`$, default -4.9; gives `QS0E(2)`. *In pyrec's YAML:* `network: s0_slope_he3_he3` (b).
- **`s0p_3_4`**: $`S'`$ of $`^3\mathrm{He}+{}^4\mathrm{He}`$, $`\mathrm{b}`$, default -3.6D-4; gives `QS0E(3)`. *In pyrec's YAML:* `network: s0_slope_he3_he4` (b).
- **`s0pp_1_12`**: $`S''`$ of $`\mathrm{p}+{}^{12}\mathrm{C}`$, the second derivative of $`S`$ in energy, default 8.3D-5; with `LNEWNUC`, REMAP sets `QQS0EE(4)` to $`(S''/S_0)`$ over that of Adelberger et al. (1998). *Units not stated: $`\mathrm{b\,keV^{-1}}`$?* *Name:* S0 double Prime. *In pyrec's YAML:* `network: s0_curvature_p_c12`.
- **`s0pp_1_13`**: $`S''`$ of $`\mathrm{p}+{}^{13}\mathrm{C}`$, default 7.29D-4; gives `QQS0EE(5)`. *Units not stated: $`\mathrm{b\,keV^{-1}}`$?* *In pyrec's YAML:* `network: s0_curvature_p_c13`.
- **`s0pp_1_16`**: $`S''`$ of $`\mathrm{p}+{}^{16}\mathrm{O}`$, default 0.0; gives `QQS0EE(7)`. *Units not stated: $`\mathrm{b\,keV^{-1}}`$?* *In pyrec's YAML:* `network: s0_curvature_p_o16`.
- **`s0pp_1_be7p`**: $`S''`$ of $`\mathrm{p}+{}^7\mathrm{Be}`$, default -2.288D-7; gives `QQS0EE(8)`. *Units not stated: $`\mathrm{b\,keV^{-1}}`$?* *In pyrec's YAML:* `network: s0_curvature_p_be7`.
- **`time_core_min`**: with `LNEWVARS`, copied into `ATIME(1)`: the smallest central abundance ($`X`$ or $`Y`$) for which the core-burning time-step criteria apply; default 1.0D-3. *In pyrec's YAML:* `timestep: min_central_abundance` (mass fraction).
- **`time_dl`**: with `LNEWVARS`, copied into `ATIME(11)`: the largest change of $`L`$ at any shell in a step (pre-main sequence, `LSTRUCT_TIME`); [`PTIME`](https://github.com/yreclab/yrec/blob/9568e13/src/ptime.f#L6-L138) compares the fractional change of $`L`$ with `TIME_DL`·ln 10, so in $`\mathrm{dex}`$; default 2.0D-2. *In pyrec's YAML:* `timestep: max_dl`.
- **`time_dp`**: copied into `ATIME(9)`: the largest change of $`\log P`$ at any shell in a step (pre-main sequence), $`\mathrm{dex}`$; default 4.0D-2. *In pyrec's YAML:* `timestep: max_dlog_p` (dex).
- **`time_dr`**: copied into `ATIME(10)`: the largest change of $`\log r`$ at any shell in a step (pre-main sequence), $`\mathrm{dex}`$; default 2.0D-2. *In pyrec's YAML:* `timestep: max_dlog_r` (dex).
- **`time_dt`**: copied into `ATIME(8)`: the largest change of $`\log T`$ at any shell in a step (pre-main sequence), $`\mathrm{dex}`$; default 2.0D-2. *In pyrec's YAML:* `timestep: max_dlog_t` (dex).
- **`time_dw_global`**: with `LNEWVARS`, copied into `DTWIND`: the largest fractional change of $`\Omega`$ at any shell per model step ([`WTIME`](wtime.f.md#wtime)); default 8.0D-2. *In pyrec's YAML:* `timestep: max_omega_change` (fraction).
- **`time_dw_mix`**: copied into `DTDIF`: the largest fractional change of $`\Omega`$ per rotational-mixing substep ([`GETW`](getw.f.md#getw)); default 8.0D-2. *In pyrec's YAML:* `timestep: max_omega_change_per_substep` (fraction).
- **`time_dx_core_frac`**: copied into `ATIME(3)`: the largest fraction of the central $`X`$ burned in a step (core hydrogen burning); default 0.5. *In pyrec's YAML:* `timestep: max_central_x_fraction` (fraction).
- **`time_dx_core_tot`**: copied into `ATIME(2)`: the largest absolute change of the central $`X`$ in a step; default 2.0D-2. *In pyrec's YAML:* `timestep: max_central_x_change` (mass fraction).
- **`time_dx_shell`**: copied into `ATIME(7)`: the largest change of $`X`$ itself (not a fraction of it) at the middle of the hydrogen shell in a step; default 0.1. *In pyrec's YAML:* `timestep: max_shell_x_fraction` (fraction).
- **`time_dx_total`**: copied into `ATIME(6)`: the largest mass processed by hydrogen burning in a step after the core is exhausted, in $`M_\odot`$: The hydrogen burned is this times the surface's $`X`$; default 1.5D-3. *In pyrec's YAML:* `timestep: max_hydrogen_burned` (M_sun).
- **`time_dy_core_frac`**: copied into `ATIME(5)`: the largest fraction of the central $`Y`$ burned in a step (core helium burning); default 0.5. *In pyrec's YAML:* `timestep: max_central_y_fraction` (fraction).
- **`time_dy_core_tot`**: copied into `ATIME(4)`: the largest absolute change of the central $`Y`$ in a step; default 2.0D-2. *In pyrec's YAML:* `timestep: max_central_y_change` (mass fraction).
- **`time_dy_shell`**: copied into `ATIME(12)`: the largest fraction of $`Y`$ burned in the helium shell in a step; default 0.1. *In pyrec's YAML:* `timestep: max_shell_y_fraction` (fraction).
- **`time_dy_total`**: copied into `ATIME(14)`: the largest mass of helium burned in a step, in $`M_\odot`$; default 1.5D-3. *In pyrec's YAML:* `timestep: max_helium_burned` (M_sun).
- **`time_max_dt_frac`**: copied into `ATIME(13)`: the largest factor by which the time step may change from one model to the next; default 1.5. *Name:* the MAXimum DT FRACtion (an older comment writes `TIME_MAX_DT_FAC`). *In pyrec's YAML:* `timestep: max_growth`.
- **`tol_czbase_fine_width`**: with `LNEWVARS`, copied into `HPTTOL(7)`: the width, in $`\log P`$, of the finely zoned region at the base of the convective envelope; default 0.0 (none; the documentation suggests 0.4 for red giants). *Name:* TOLerance, Convection Zone BASE. *In pyrec's YAML:* `rezoner: convection_base_fine_width` (dex in P).
- **`tol_dl_max`**: copied into `HPTTOL(9)`: the largest spacing in $`L`$ between shells, as a fraction of the largest $`L`$ in the star; default 0.02. *In pyrec's YAML:* `rezoner: max_dl` (L/L_surface).
- **`tol_dm_max`**: copied into `HPTTOL(2)`: the largest spacing in $`\log m`$ between shells; default 0.08. *In pyrec's YAML:* `rezoner: max_dlog_m` (dex).
- **`tol_dm_min`**: copied into `HPTTOL(1)`: the smallest spacing in $`\log m`$ between shells (REMAP's comment; the documentation: in mass, important for the thin outer fitting points); default 1.0D-8. *In pyrec's YAML:* `rezoner: min_dlog_m` (dex).
- **`tol_dp_core_max`**: copied into `HPTTOL(11)`: the largest spacing in $`\log P`$ between shells in the radiative interior; default 0.05. *In pyrec's YAML:* `rezoner: max_dlog_p_interior` (dex).
- **`tol_dp_czbase_max`**: copied into `HPTTOL(10)`: the largest spacing in $`\log P`$ near the base of the convective envelope; default 0.05. *In pyrec's YAML:* `rezoner: max_dlog_p_convection_base` (dex).
- **`tol_dp_env_max`**: copied into `HPTTOL(8)`: the largest spacing in $`\log P`$ in the convective envelope; default 0.05. *In pyrec's YAML:* `rezoner: max_dlog_p_envelope` (dex).
- **`tol_dx_max`**: copied into `HPTTOL(5)`: the largest spacing in $`X`$ between shells, usually disabled (default 1.0; the documentation calls it legacy). *In pyrec's YAML:* `rezoner: max_dx` (mass fraction).
- **`tol_dz_max`**: copied into `HPTTOL(6)`: the largest spacing in $`Z`$ between shells, usually disabled (default 1.0). *In pyrec's YAML:* `rezoner: max_dz` (mass fraction).
- **`xb10_ini`**: in `CONTROL`, the initial $`^{10}\mathrm{B}`$ mass fraction, default 1.002D-9 (Lodders 2021); [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) only checks a custom value (not negative, and the light elements' sum below 1); a placeholder, B is not followed. *Name:* X (mass fraction) of B10, INItial. *In pyrec's YAML:* `composition: initial_b10` (mass fraction).
- **`xb11_ini`**: in `CONTROL`, the initial $`^{11}\mathrm{B}`$ mass fraction, default 4.405D-9; checked like `XB10_INI`; a placeholder. *In pyrec's YAML:* `composition: initial_b11` (mass fraction).
- **`xsbe91`**: the $`\mathrm{p}({}^9\mathrm{Be},\gamma)`$ cross section, $`\mathrm{keV\,b}`$, default 1.1; used with `LXBE91`. *Name:* X-Section of Be9, channel 1. *In pyrec's YAML:* `network: cross_section_be9_gamma` (keV b).
- **`xsbe92`**: the $`\mathrm{p}({}^9\mathrm{Be},\mathrm{d})`$ cross section, $`\mathrm{keV\,b}`$, default 1.5D4; used with `LXBE92`. *In pyrec's YAML:* `network: cross_section_be9_d` (keV b).
- **`xsbe93`**: the $`\mathrm{p}({}^9\mathrm{Be},\alpha)`$ cross section, $`\mathrm{keV\,b}`$, default 1.5D4; used with `LXBE93`. *In pyrec's YAML:* `network: cross_section_be9_alpha` (keV b).
- **`xsli6`**: the $`\mathrm{p}+{}^6\mathrm{Li}`$ cross section, $`\mathrm{keV\,b}`$, default 5.5D3; used with `LXLI6`. *Name:* X-Section of Li6. *In pyrec's YAML:* `network: cross_section_li6` (keV b).
- **`xsli7`**: the $`\mathrm{p}+{}^7\mathrm{Li}`$ cross section, $`\mathrm{keV\,b}`$, default 52; used with `LXLI7`. *In pyrec's YAML:* `network: cross_section_li7` (keV b).
- **`zxmix`**: in `CONTROL`, $`Z/X`$ of the CNO mixture, default 0.02292 (GS98); [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) sets it from the preset named by `AMIX` (with `ISETMIX = 1`); otherwise only written to the `.short` file in the `DERIVED` namelist. *Name:* Z/X of the MIXture. *In pyrec's YAML:* `composition: mixture_zx`.

## NMLPAR_MOD

The run's settings that the physics routines read: the members of the `CONTROL` and `PHYSICS` namelists, read by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500), and a few quantities PARMIN derives from them (written in its output-only `DERIVED` namelist). An entry is in `PHYSICS` unless it says `CONTROL` or derived; a default is the module's initializer.

- **`abstol`**: the absolute convergence criterion for abundance changes in the burning network, [`KEMCOM`](kemcom.f.md#kemcom); default 1.0D-5. *Name:* ABSolute TOLerance. *In pyrec's YAML:* `network: absolute_tolerance` (mass fraction).
- **`acfpft`**: the fractional accuracy of the rotational distortion (the departure from spherical symmetry, "cubed" per the documentation), for [`SHAPE`](https://github.com/yreclab/yrec/blob/9568e13/src/shape.f#L2-L170); default 1.0D-36; [`CHECKJ`](checkj.f.md#checkj) raises it temporarily to at least `DJOK`$`\times10^{-2}`$. *Name:* ACcuracy of the distortion factors FP, FT ($`f_P`$, $`f_T`$). *In pyrec's YAML:* `rotation: distortion_accuracy`.
- **`alatm_alpha`**: the $`\alpha`$-enhancement asked of the Allard atmosphere tables (`KTTAU = 4`), read by [`ALFILEIN`](alfilein.f.md#alfilein); no initializer, but PARMIN sets it to 0 before reading the namelist. *Name:* ALlard ATMosphere. *Units not stated: $`[\alpha/\mathrm{Fe}]`$ in $`\mathrm{dex}`$?* *In pyrec's YAML:* `atmosphere: allard_alpha` (dex).
- **`alatm_feh`**: the [Fe/H] asked of the Allard atmosphere tables, read by [`ALFILEIN`](alfilein.f.md#alfilein); no initializer, but PARMIN sets it to 0 before reading the namelist. *Name:* ALlard ATMosphere, Fe/H. *In pyrec's YAML:* `atmosphere: allard_feh` (dex).
- **`alphac`**: $`\alpha_c`$, the step overshoot of convective cores, in units of $`H_p`$ (with `LOVSTC`); default 0.0D0; read by [`OVERSH`](oversh.f.md#oversh). *In pyrec's YAML:* `convection: core_overshoot_alpha`.
- **`alphae`**: $`\alpha_e`$, the overshoot below convective envelopes, in units of $`H_p`$ (with `LOVSTE`); default 0.0D0; read by [`OVERSH`](oversh.f.md#oversh), [`HPOINT`](hpoint.f.md#hpoint), [`GETW`](getw.f.md#getw) and the [main program](main.f.md#file-level). *In pyrec's YAML:* `convection: envelope_overshoot_alpha` (H_p).
- **`alpham`**: $`\alpha_m`$, the overshoot above and below intermediate convection zones, in units of $`H_p`$ (with `LOVSTM`); default 0.0; read by [`OVERSH`](oversh.f.md#oversh). *In pyrec's YAML:* `convection: intermediate_overshoot_alpha` (H_p).
- **`atime`**: `(14)`, the time-step limits: (1) the central $`X`$ (or $`Y`$) below which shell rather than core criteria apply; (2), (3) the largest absolute and fractional $`\Delta X`$ per step in core hydrogen burning; (4), (5) the same for $`Y`$ in core helium burning; (6), (7) the hydrogen burned per step after the main sequence, in total (times the surface's $`X`$) and as the change of $`X`$ at the shell's middle; (8)–(11) the largest local changes of $`T`$, $`P`$, $`R`$, $`L`$ per step (pre-main sequence); (12), (14) for helium shells, the largest fraction of $`Y`$ burned at any hot shell, and the total; (13) the largest factor by which the step may grow. Default (1.0D-3, 2.0D-2, 5.0D-1, 2.0D-2, 3.0D-1, 1.5D-3, 1.0D-1, 2.0D-2, 4.0D-2, 2.0D-2, 2.0D-2, 0.25D0, 1.5D0, 0.25D0); [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) overwrites it from the `TIME_…` inputs with `LNEWVARS`; read by [`HTIMER`](htimer.f.md#htimer)'s criteria and [`FINDSH`](findsh.f.md#findsh). *In pyrec's YAML:* `timestep: limits`.
- **`atmbeg`**: the initial step in $`\log\tau`$ of the atmosphere integration in [`ENVINT`](envint.f.md#envint); default 1.0D-1; set to `ATMSTP` (and restored) by [`CALCAD`](calcad.f.md#calcad), [`STITCH`](stitch.f.md#stitch) and [`WRTMOD`](wrtmod.f.md#wrtmod). *In pyrec's YAML:* `atmosphere: step_start` (dex in tau).
- **`atmd0`**: the starting density at $`\tau = 0`$ of the atmosphere integration in [`ENVINT`](envint.f.md#envint), in $`\mathrm{g\,cm^{-3}}`$ and not a logarithm (ENVINT takes $`\log P = \log[(\mathcal{R}\rho + aT^3/3)T]`$ from it, and divides it by 10 to retry when the start passes the end); default 1.0D-10. The documentation calls it the log of the density. *In pyrec's YAML:* `atmosphere: density_at_tau_0` (g cm^-3).
- **`atmerr`**: the tolerance of the atmosphere integration in [`ENVINT`](envint.f.md#envint); default 3.0D-4. *Name:* ATMosphere ERRor. *In pyrec's YAML:* `atmosphere: tolerance`.
- **`atmmax`**: the largest step in $`\log\tau`$ of the atmosphere integration; default 5.0D-1; set to `ATMSTP` (and restored) by [`CALCAD`](calcad.f.md#calcad), [`STITCH`](stitch.f.md#stitch) and [`WRTMOD`](wrtmod.f.md#wrtmod). *In pyrec's YAML:* `atmosphere: step_max` (dex in tau).
- **`atmmin`**: the smallest step in $`\log\tau`$ of the atmosphere integration; default 1.0D-1; set to `ATMSTP` (and restored) by the same three routines. *In pyrec's YAML:* `atmosphere: step_min` (dex in tau).
- **`atmstp`**: the fixed step in $`\log\tau`$ that [`CALCAD`](calcad.f.md#calcad), [`STITCH`](stitch.f.md#stitch) and [`WRTMOD`](wrtmod.f.md#wrtmod) give the atmosphere integration (as `ATMBEG`, `ATMMIN`, `ATMMAX`) when they integrate for output; default 0.5. *Name:* ATMosphere STeP. *In pyrec's YAML:* `atmosphere: step_fixed` (dex in tau).
- **`betac`**: with `LOVMAX`, the largest core overshoot as a fraction of the core's physical size; default 0.15D0; read by [`OVERSH`](oversh.f.md#oversh). *In pyrec's YAML:* `convection: core_overshoot_max` (fraction of the core's radius).
- **`calsolage`**: in `CONTROL`, the solar age for the solar calibration, in $`\mathrm{yr}`$; default 4.57D9; read by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) (the documentation calls it a tolerance). *Name:* CALibration, SOLar AGE. *In pyrec's YAML:* `calibration: solar_age` (yr).
- **`calsolzx`**: in `CONTROL`, the target surface $`(Z/X)_\odot`$ of the solar calibration (with `LCALSOLZX`); default 0.02292D0 (GS98); read by [`CHKCAL`](chkcal.f.md#chkcal). *In pyrec's YAML:* `calibration: solar_zx`.
- **`cmin`**: the smallest abundance the burning network follows, [`KEMCOM`](kemcom.f.md#kemcom); default 1.0D-20. *In pyrec's YAML:* `network: min_abundance` (mass fraction).
- **`cmixla`**: in `CONTROL`, `(50)`, the mixing length $`\alpha`$ for each run (kind card): the main program sets `CMIXL = CMIXLA(NK)`; no initializer, and PARMIN stops the run if an entry it uses is not positive; [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103), [`CHKCAL`](chkcal.f.md#chkcal) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) fill it during calibrations. *Name:* `CMIXL` for each run. *In pyrec's YAML:* `convection: mixing_length` (pressure scale heights).
- **`codm`**: a constant diffusion coefficient for angular-momentum transport, added to the velocity times radius in [`CODIFF`](codiff.f.md#codiff), so in $`\mathrm{cm^2\,s^{-1}}`$ (with `LCODM`); default 2.5D4; also read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532). The documentation: 9e4 matches the solar core's rotation. *In pyrec's YAML:* `rotation: constant_coefficient_value` (cm^2 s^-1).
- **`compacc`**: `(15)`, the composition of accreted material, as mass fractions of the 15 species of `HCOMP` ($`X`$, $`Y`$, $`Z`$, $`^3\mathrm{He}`$, the CNO isotopes, D, $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$, $`^9\mathrm{Be}`$); default (0.71668d0, 0.265721d0, 0.01757d0, …); read by [`MDOT`](mdot.f.md#mdot), [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507), [`DBURN`](dburn.f.md#dburn), `DBURNM` and [`LIBURN`](liburn.f.md#liburn). *Name:* COMPosition of ACCreted matter. *In pyrec's YAML:* `mass_loss: accreted_composition` (mass fraction).
- **`constfactor`**: derived (with `LROT`), the constant $`K`$ of the wind law, set in PARMIN: `FK`$`\cdot 2.036\times10^{33}\cdot(1.452\times10^9)^{\mathtt{ALFA}}`$ for the old law, `FK`$`\cdot`$`PMMJD`$`/`$`PMMSOLW`$`^{\mathtt{EXW}}`$ for Matt et al.'s (`LMWIND`); read by [`WIND`](wind.f.md#wind), [`COWIND`](cowind.f.md#cowind), [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind).
- **`creim`**: $`\eta`$ of the Reimers mass loss (with `LREIMER`), $`\dot M = \eta\,(L/L_\odot)(R/R_\odot)/(M/M_\odot)`$ in [`MASSLOSS`](massloss.f.md#massloss), in $`M_\odot\,\mathrm{yr}^{-1}`$; negative for a loss; default -4.0D-13. *Name:* C, REIMers. *In pyrec's YAML:* `mass_loss: reimers_coefficient` (M_sun yr^-1).
- **`cstdiffmix`**: with `LTHOUL` and `LDIFZ`, a factor on the metals' settling coefficient $`D_1`$ in the older routines, in [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330), added in 10/09 to "mimic mixing to reduce settling"; default 1.0. *In pyrec's YAML:* `diffusion: thoul_metals_factor`.
- **`cstmixing`**: with `LTHOUL`, a factor on hydrogen's and the metals' coefficients `COD1`, `COD2` in the older routines, in [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330), for the same purpose; default 1.0. *In pyrec's YAML:* `diffusion: thoul_helium_factor`.
- **`djok`**: the tolerance of the rotational mixing (angular momentum) in [`CHECKJ`](checkj.f.md#checkj) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft); default 1.0D-4. *In pyrec's YAML:* `rotation: tolerance`.
- **`dmdt0`**: the constant mass-loss rate $`\dot M`$, in $`M_\odot\,\mathrm{yr}^{-1}`$, negative for loss and positive for accretion (with `LMDOT`); default -1.0D-14; read by [`MASSLOSS`](massloss.f.md#massloss), [`COEFFT`](coefft.f.md#coefft), [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507), [`DBURN`](dburn.f.md#dburn) and [`LIBURN`](liburn.f.md#liburn). *Name:* DM/DT. *In pyrec's YAML:* `mass_loss: rate` (M_sun yr^-1).
- **`dpenv`**: experimental: full mixing from the centre to this fractional mass depth (the documentation); default 1.0D0; read by [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507). *In pyrec's YAML:* `run: full_mixing_depth` (mass fraction).
- **`dt_gs`**: settling is done in substeps of at most `DT_GS` times the settling time (the documentation: when the global step is below `DT_GS` $`\tau`$ at the base of the convection zone); default 0.1D0; read by [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251). *Name:* $`\Delta t`$, Gravitational Settling. *In pyrec's YAML:* `diffusion: substep` (settling times).
- **`dtdif`**: the largest $`\Delta\Omega/\Omega`$ per mixing substep: [`GETW`](getw.f.md#getw) divides the step into substeps of at most `DTDIF`; default 1.0D-2; [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) overwrites it from `TIME_DW_MIX` with `LNEWVARS`. *In pyrec's YAML:* `rotation: max_omega_change_per_substep` (fraction).
- **`dtwind`**: the largest $`\Delta\Omega/\Omega`$ per model ([`WTIME`](wtime.f.md#wtime)'s comment, which gives 0.08 as the default); default 1.0D1; [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) overwrites it from `TIME_DW_GLOBAL` (0.08) with `LNEWVARS`; also read by [`GETW`](getw.f.md#getw). *In pyrec's YAML:* `rotation: max_omega_change_per_model` (fraction).
- **`end_dcen`**: in `CONTROL`, `(50)`, the central deuterium mass fraction at which a run stops (the documentation: 2.75D-5 and 2.75D-7 for the start and end of the deuterium birthline); default 0.0, no stop; the [main program](main.f.md#file-level) negates an entry the starting model already passes, which disables it. *In pyrec's YAML:* `run: end_central_deuterium` (mass fraction).
- **`end_xcen`**: in `CONTROL`, `(50)`, the central $`X`$ at which a run stops (the documentation: 0.714620 at the ZAMS, 0.0001 at the TAMS); default 0.0, no stop; read by the [main program](main.f.md#file-level). *When the starting model's $`X`$ is already below it, main.f (line 438) sets `END_DCEN(NK)` to `-END_XCEN(NK)` rather than negating `END_XCEN(NK)`: a slip?* *In pyrec's YAML:* `run: end_central_x` (mass fraction).
- **`end_ycen`**: in `CONTROL`, `(50)`, the central $`Y`$ at which a run stops (the documentation: 0.9700 at the ZAHB, 0.0001 at the TAHB); default 0.0, no stop; the [main program](main.f.md#file-level) negates an entry the starting model already passes. *In pyrec's YAML:* `run: end_central_y` (mass fraction).
- **`endage`**: in `CONTROL`, `(50)`, the age at which a run stops, in $`\mathrm{yr}`$; default 0.0; [`HTIMER`](htimer.f.md#htimer) shortens the last step to reach it; set during calibrations by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103), [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) and [`CHKSCAL`](chkscal.f.md#chkscal). *In pyrec's YAML:* `run: end_age` (yr).
- **`envbeg`**: the initial step in $`\log P`$ of the envelope integration in [`ENVINT`](envint.f.md#envint); default 1.0D-1; changed by [`CALCAD`](calcad.f.md#calcad), [`STITCH`](stitch.f.md#stitch), [`WRTMOD`](wrtmod.f.md#wrtmod), [`GETNEWENV`](getnewenv.f.md#getnewenv) and [`STARIN`](starin.f.md#starin). *In pyrec's YAML:* `atmosphere: envelope_step_start` (dex in P).
- **`enverr`**: the tolerance of the envelope integration in [`ENVINT`](envint.f.md#envint); default 3.0D-4. *In pyrec's YAML:* `atmosphere: envelope_tolerance`.
- **`envmax`**: the largest step in $`\log P`$ of the envelope integration; default 5.0D-1; changed by the routines listed under `ENVBEG`. *In pyrec's YAML:* `atmosphere: envelope_step_max` (dex in P).
- **`envmin`**: the smallest step in $`\log P`$ of the envelope integration; default 1.0D-1; changed by the routines listed under `ENVBEG`. *In pyrec's YAML:* `atmosphere: envelope_step_min` (dex in P).
- **`envstp`**: the fixed step in $`\log P`$ that [`CALCAD`](calcad.f.md#calcad), [`STITCH`](stitch.f.md#stitch) and [`WRTMOD`](wrtmod.f.md#wrtmod) give the envelope integration when they integrate for output; default 0.5. *Name:* ENVelope STeP. *In pyrec's YAML:* `atmosphere: envelope_step_fixed` (dex in P).
- **`etadh0`**: the lower limit of the Debye–Hückel parameter (with `LDH`), in [`EQRELV`](eqrelv.f.md#eqrelv); default -1.0D0. *Name:* $`\eta`$, Debye–Hückel. *In pyrec's YAML:* `eos: debye_huckel_min`.
- **`etadh1`**: the upper limit of the Debye–Hückel parameter; default 1.0D0; read by [`EQRELV`](eqrelv.f.md#eqrelv). *In pyrec's YAML:* `eos: debye_huckel_max`.
- **`excen`**: derived (Matt et al.'s law), the exponent $`n`$ of the centrifugal factor $`F_\mathrm{cen}`$, `PMMM`$`\cdot`$`PMMD`; read by [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind). *Name:* EXponent, CENtrifugal.
- **`exl`**: derived (Matt et al.'s law), the exponent of $`L`$ in the torque, $`1 - 2`$`PMMM`; read by [`AMCALC`](amcalc.f.md#amcalc). *Name:* EXponent of L.
- **`exm`**: derived, the exponent of $`M`$ in the torque: $`-`$`ALFA`$`/3`$ for the old law, $`-`$`PMMM` for Matt et al.'s; read by [`AMCALC`](amcalc.f.md#amcalc), [`WIND`](wind.f.md#wind) and [`COWIND`](cowind.f.md#cowind). *Name:* EXponent of M.
- **`exmd`**: derived (old law only), the exponent of $`\dot M`$ in the torque, $`1 - 2`$`ALFA`$`/3`$; read by [`WIND`](wind.f.md#wind) and [`COWIND`](cowind.f.md#cowind). *Name:* EXponent of MDot (PARMIN's comment).
- **`expr`**: derived (Matt et al.'s law), the exponent of the photospheric pressure, $`2`$`PMMM`$`\cdot`$`PMMD`; read by [`AMCALC`](amcalc.f.md#amcalc). *Name:* EXponent of P.
- **`exr`**: derived, the exponent of $`R`$ in the torque: $`2 -`$ `ALFA` for the old law, $`2 + 5`$`PMMM`$`- 4`$`PMMM`$`\cdot`$`PMMC` for Matt et al.'s; read by [`AMCALC`](amcalc.f.md#amcalc), [`WIND`](wind.f.md#wind) and [`COWIND`](cowind.f.md#cowind). *Name:* EXponent of R.
- **`extau`**: derived (Matt et al.'s law), the exponent of $`\tau_\mathrm{cz}`$ in [`AMCALC`](amcalc.f.md#amcalc), set to 0 since the $`\tau_\mathrm{cz}`$ term moved to MWIND and MCOWIND (G. Somers 8/17). *Name:* EXponent of TAU.
- **`exw`**: derived, the exponent of $`\Omega`$ in the torque: $`1 + 4`$`ALFA`$`/3`$ for the old law, $`1 + a - 2am + 4mb`$ (from `PMMA`, `PMMM`, `PMMB`) for Matt et al.'s; read by [`WIND`](wind.f.md#wind), [`COWIND`](cowind.f.md#cowind), [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218), [`MCOWIND`](mcowind.f.md#mcowind) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft). *Name:* EXponent of W ($`\Omega`$).
- **`fc`**: $`f_c`$, the efficiency of rotational mixing of composition relative to angular-momentum transport; default 1.0D0; read by [`CODIFF`](codiff.f.md#codiff), [`DADCOEFT`](dadcoeft.f.md#dadcoeft), [`VCIRC`](vcirc.f.md#vcirc) and [`GETFC`](getfc.f.md#getfc). *In pyrec's YAML:* `rotation: composition_mixing_efficiency`.
- **`fcore`**: with `LCORE`, the factor in mass by which the central fitting point is moved inward (the documentation); default 1.0; [`STARIN`](starin.f.md#starin) rounds it to a whole number of mesh steps, `FCORE` = `MCORE`$`\cdot`$`HPTTOL(2)`. *In pyrec's YAML:* `run: central_fitting_point_factor`.
- **`fcorr0`**: the factor on the Henyey corrections at the first iteration; default 0.8D0; the main program starts `FCORR` at $`|`$`FCORR0`$`| -`$ `FCORRI`, and [`CRRECT`](crrect.f.md#crrect) raises it by `FCORRI` at each iteration, up to 1, when `FCORR0` > 0. *Name:* FCORR, the correction factor, initial. *In pyrec's YAML:* `solver: correction_start`.
- **`fcorri`**: the increment of that factor at each iteration; default 0.1D0; read by [`CRRECT`](crrect.f.md#crrect) and the main program. *Name:* FCORR, increment. *In pyrec's YAML:* `solver: correction_increment`.
- **`fczdmdt`**: with mass loss, the step limit $`\Delta t \le`$ `FCZDMDT`$`\cdot M_\mathrm{cz}/|\dot M|`$ in [`MDOT`](mdot.f.md#mdot); default 0.1D0. *Name:* F, Convection Zone, DM/DT. *In pyrec's YAML:* `mass_loss: step_limit_convection_zone`.
- **`fes`**: the factor on the meridional (Eddington–Sweet) circulation velocity $`v_\mathrm{ES}`$ in [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *Name:* F, Eddington–Sweet. *In pyrec's YAML:* `rotation: eddington_sweet_factor`.
- **`fesc`**: the weight of $`v_\mathrm{ES}`$ in the mixing of composition only, $`f_{c,\mathrm{ES}}`$, in [`CODIFF`](codiff.f.md#codiff), [`DADCOEFT`](dadcoeft.f.md#dadcoeft) and [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *In pyrec's YAML:* `rotation: eddington_sweet_composition_weight`.
- **`fgry`**: the factor on both coefficients (settling and diffusion) of hydrogen's equation, the one that is solved; helium follows as $`1 - X - Z - {}^3\mathrm{He}`$ (the documentation: 0.75 without rotational mixing); default 1.0D0; read by [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) and `MICRODIFF_COD`. *Name:* F, GRavitational settling, Y. *In pyrec's YAML:* `diffusion: helium_factor`.
- **`fgrz`**: the factor on the metals' settling coefficients and, in the MICRODIFF routines with `LDIFLI`, on each light element's; default 1.0D0; read by the same routines. *In pyrec's YAML:* `diffusion: metals_factor`.
- **`fgsf`**: the factor on the velocity of the Goldreich–Schubert–Fricke instability, $`v_\mathrm{GSF}`$, in [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *In pyrec's YAML:* `rotation: gsf_factor`.
- **`fgsfc`**: the weight of $`v_\mathrm{GSF}`$ in the mixing of composition only, in [`CODIFF`](codiff.f.md#codiff), [`DADCOEFT`](dadcoeft.f.md#dadcoeft) and [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *In pyrec's YAML:* `rotation: gsf_composition_weight`.
- **`fmu`**: $`f_\mu`$, the scale of the "fictitious $`\mu`$ currents" of Kippenhahn & Möllenhoff (with `IMU = 3`) in [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *Name:* F, $`\mu`$. *In pyrec's YAML:* `rotation: mu_current_scale`.
- **`frac_c`**: in `CONTROL` (and derived), the fraction of the metals' mass in carbon, for the custom CNO mixture (`ISETMIX = 1`, `AMIX = 'CUS'`); default 0.172148D0 (GS98); PARMIN replaces it from a preset `AMIX`, and [`STARIN`](starin.f.md#starin) applies it with `LMIXTURE`. *In pyrec's YAML:* `network: cno_carbon` (fraction of Z).
- **`frac_n`**: the same for nitrogen; default 0.050426D0. *In pyrec's YAML:* `network: cno_nitrogen` (fraction of Z).
- **`frac_o`**: the same for oxygen; default 0.468195D0. *In pyrec's YAML:* `network: cno_oxygen` (fraction of Z).
- **`fss`**: the factor on the shear velocity $`v_\mathrm{SS}`$ in [`VCIRC`](vcirc.f.md#vcirc); default 1.0D0. *In pyrec's YAML:* `rotation: shear_factor`.
- **`fssc`**: the weight of $`v_\mathrm{SS}`$ in the mixing of composition only, in [`CODIFF`](codiff.f.md#codiff) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft); default 1.0D0. *In pyrec's YAML:* `rotation: shear_composition_weight`.
- **`ftotdmdt`**: with mass loss, the step limit $`\Delta t \le`$ `FTOTDMDT`$`\cdot M/|\dot M|`$ in [`MDOT`](mdot.f.md#mdot); default 1.0D-2. *Name:* F, TOTal mass, DM/DT. *In pyrec's YAML:* `mass_loss: step_limit_total`.
- **`fw`**: $`f_w`$, a global factor on the diffusion coefficients of angular-momentum transport; default 1.0D0; read by [`CODIFF`](codiff.f.md#codiff), [`DADCOEFT`](dadcoeft.f.md#dadcoeft) and [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285). *In pyrec's YAML:* `rotation: transport_factor`.
- **`grtol`**: the tolerance on the abundance changes of the settling solver; default 1.0D-8; read by [`GRSETT`](grsett.f.md#grsett) and [`MICRODIFF_RUN`](microdiff_run.f.md#microdiff_run). *Name:* GRavitational settling TOLerance. *In pyrec's YAML:* `diffusion: tolerance`.
- **`hpttol`**: `(12)`, the mesh tolerances: (1) the smallest mass spacing; (2) the largest spacing in $`\log m`$; (3), (4) the smallest jumps in $`X`$, $`Z`$ kept as discontinuities; (5), (6) the legacy spacing in $`X`$, $`Z`$; (7) the width of the finely zoned region at the base of the convection zone; (8) the largest $`\Delta\log P`$ in the outer convection zone; (9) the largest spacing in $`L/L_\mathrm{surf}`$; (10), (11) the largest $`\Delta\log P`$ at the base of the surface convection zone and below it; (12) the smallest jump in $`\Omega`$ kept as a discontinuity. Default (1.0D-8, 8.0D-2, 5.0D-2, 5.0D-2, 1.0D0, 1.0D0, 0.0D0, 5.0D-2, 2.0D-2, 5.0D-2, 5.0D-2, 1.0D-1); [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) overwrites it from the `TOL_…` and `FLAG_…` inputs with `LNEWVARS`; read by [`HPOINT`](hpoint.f.md#hpoint), [`GETGRID`](getgrid.f.md#getgrid), `MIXGRID`, [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285), [`GETNEWENV`](getnewenv.f.md#getnewenv) and [`STARIN`](starin.f.md#starin). *Name:* the tolerances of `HPOINT`, the rezoning. *In pyrec's YAML:* `rezoner: tolerances`.
- **`htoler`**: `(5,2)`, the Henyey tolerances, read by [`CRRECT`](crrect.f.md#crrect): `HTOLER(1..4,1)` the convergence limits on the largest correction to $`\log P`$, $`\log T`$, $`\log R`$ and $`L/L_\mathrm{tot}`$; `HTOLER(1..4,2)` the corrections above which the run is abandoned as diverging; `HTOLER(5,1)`, `(5,2)` the agreement of analytic and numerical derivatives for P and R, and for T and L, beyond which an iteration is skipped (the documentation). Default (6.0D-5, 4.5D-5, 3.0D-5, 9.0D-5, 3.0D-5; 9.0D-1, 5.0D-1, 5.0D-1, 2.0D0, 2.5D-6). *Name:* Henyey TOLERance. *In pyrec's YAML:* `solver: tolerances`.
- **`ies`**: the circulation formula in [`VCIRC`](vcirc.f.md#vcirc): 2 for Kippenhahn & Möllenhoff ([1974](https://ui.adsabs.harvard.edu/abs/1974Ap%26SS..31..117K)), any other value for Zahn ([1991](https://ui.adsabs.harvard.edu/abs/1991A%26A...252..179Z)); default 1. *Name:* I for a choice, Eddington–Sweet. *In pyrec's YAML:* `rotation: circulation_formula`.
- **`igsf`**: the stability condition for the GSF (and ABCD) instabilities in [`VCIRC`](vcirc.f.md#vcirc): 1 none (recommended), 2 the angular-velocity gradient against viscosity and thermal diffusion, 0 that plus a mean-molecular-weight condition; default 1. *In pyrec's YAML:* `rotation: gsf_stability`.
- **`ilambda`**: the formula for the Coulomb logarithm $`\ln\Lambda`$ in the collision integrals of settling (the documentation: 4, recommended, the constant 2.2); default 1; PARMIN sets 4 with `LDIFLI`; read by [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) alone, so it does nothing with `LNEWDIF`, whose routines take a logarithm for each pair of species; also in `DERIVED`. *In pyrec's YAML:* `diffusion: coulomb_logarithm`.
- **`impjmod`**: the rotation profile imposed on the radiative interior below the surface convection zone ("impose J model," PARMIN's comment): 0 none, 1 solid-body rotation, 2 a solid-body core decoupled from the convection zone, 3 a solid-body core coupled at its base; default 0; PARMIN sets 1 with `LSOLID` (and `LROT`); read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`WCZIMP`](wczimp.f.md#wczimp), [`GETW`](getw.f.md#getw) and [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523). *In pyrec's YAML:* `rotation: imposed_profile`.
- **`imu`**: the treatment of $`\mu`$ gradients in [`VCIRC`](vcirc.f.md#vcirc): 3 for the $`\mu`$ currents of Kippenhahn & Möllenhoff (1974), any other value for the factor of Zahn & Maeder ([1998](https://ui.adsabs.harvard.edu/abs/1998A%26A...334.1000M)); default 1. *In pyrec's YAML:* `rotation: mu_gradients`.
- **`inewcp`**: derived (with `LNEWCP`), the row of `HCOMP` of the species named by `ANEWCP` (its position in PARMIN's list plus 3); read by [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432).
- **`ipver`**: in `CONTROL`, the format of the pulsation output; default 1; read by [`WRTMOD`](wrtmod.f.md#wrtmod) and [`ENVINT`](envint.f.md#envint). *Name:* Pulsation VERsion. *In pyrec's YAML:* `output: pulsation_format`.
- **`itdif1`**: the number of passes between the structure and the rotational mixing (1 = none; 2 recommended for rotational mixing); default 1; the [main program](main.f.md#file-level) sets it to 1 when `LROT` is false. *In pyrec's YAML:* `rotation: iterations`.
- **`itdif2`**: the number of iterations between nuclear burning and rotational mixing (1 = none); default 1; read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`CHECKC`](checkc.f.md#checkc), [`CHECKJ`](checkj.f.md#checkj) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft). *In pyrec's YAML:* `rotation: burning_mixing_iterations`.
- **`itfp1`**: the number of iterations between the equipotential shape and the effective radius (the structural effects of rotation), in [`SHAPE`](https://github.com/yreclab/yrec/blob/9568e13/src/shape.f#L2-L170); default 5. *In pyrec's YAML:* `rotation: shape_iterations`.
- **`itfp2`**: the number of iterations for the effective radius at a given shape parameter, in [`SHAPE`](https://github.com/yreclab/yrec/blob/9568e13/src/shape.f#L2-L170); default 20. *In pyrec's YAML:* `rotation: radius_iterations`.
- **`itrver`**: in `CONTROL`, the format of the `.track` file (the documentation strongly recommends 0, one line per model); default 1; read by [`WRTHEAD`](wrthead.f.md#wrthead) and [`WRTOUT`](wrtout.f.md#wrtout). *Name:* TRack VERsion. *In pyrec's YAML:* `output: track_format`.
- **`kemmax`**: the largest number of iterations of the abundance integration in [`KEMCOM`](kemcom.f.md#kemcom); default 50. *In pyrec's YAML:* `network: max_substeps`.
- **`kttau`**: the atmosphere: 0 Eddington gray, 1 Krishna Swamy, 2 the `HRA` $`T`$–$`\tau`$ relation, 3 Kurucz, 4 Allard, 5 Castelli–Kurucz 2004 (the code's name for the grids of Castelli & Kurucz [2003](https://ui.adsabs.harvard.edu/abs/2003IAUS..210P.A20C)); default 0; [`SURFBC`](surfbc.f.md#surfbc) switches it to 0 beyond the tables' limits and back to `KTTAU0`, and the [main program](main.f.md#file-level) restores it at each calibration cycle. *Name:* $`T(\tau)`$, the relation. *In pyrec's YAML:* `atmosphere: t_tau_relation`.
- **`kttau0`**: derived, `KTTAU` as read, set by PARMIN; [`SURFBC`](surfbc.f.md#surfbc) returns to it.
- **`l_zerodt_prems`**: in `CONTROL`, with it a rescale card (`KINDRN` = 2) is a true zero-time-step rescale for a pre-main-sequence model too, which otherwise (with $`\log T_c`$ < 6.6) is aged as a failsafe; default `.FALSE.`; read by the [main program](main.f.md#file-level). *Name:* ZERO DT (time step), PRE-Main Sequence. *In pyrec's YAML:* `run: zero_step_rescale_pre_ms`.
- **`ladov`**: experimental adiabatic overshoot; default `.FALSE.`; read by [`TPGRAD`](tpgrad.f.md#tpgrad). *Name:* ADiabatic OVershoot. *In pyrec's YAML:* `convection: adiabatic_overshoot`.
- **`lalex06`**: in `CONTROL`, use the molecular opacities of Ferguson et al. (2005) (recommended); default `.FALSE.`, but [`GETOPAC`](getopac.f.md#getopac) stops the run without them; read by GETOPAC and [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95). *In pyrec's YAML:* `opacity: alexander2006`.
- **`laltptau100`**: with the Allard tables, take $`\log P`$ and $`\log T`$ at $`\tau = 100`$ instead of at $`T = T_\mathrm{eff}`$; no initializer, but PARMIN sets it false before reading the namelist; read by [`ALSURFP`](alsurfp.f.md#alsurfp). *Name:* ALlard, T and P at Tau 100. *In pyrec's YAML:* `atmosphere: allard_at_tau_100`.
- **`lbscale`**: with Matt et al.'s law and `LROSSBY`, scale the field as well: $`\Omega`$ and $`\Omega_\mathrm{sat}`$ multiplied by $`\tau/\tau_\odot`$; default `.FALSE.`; PARMIN sets it false for `AWIND = 'K97'` and true for `'V13'`; read by [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind). *Name:* B (the field) SCALEd. *In pyrec's YAML:* `mass_loss: rossby_field_scaling`.
- **`lcalcenv`**: whether [`ENVINT`](envint.f.md#envint) goes on past the atmosphere and keeps the envelope's structure; default `.TRUE.`, but [`GETTAU`](gettau.f.md#gettau) sets it at each call (true when $`\log P_\mathrm{base} - \log P_\mathrm{surf} \lt{} 1`$ or without `LNEWTCZ`). *Name:* CALCulate the ENVelope. *In pyrec's YAML:* `atmosphere: keep_envelope`.
- **`lcals`**: in `CONTROL`, calibrate the Sun: adjust $`Y`$ and $`\alpha`$ to match $`R_\odot`$ and $`L_\odot`$ at the solar age; default `.FALSE.`; read by the [main program](main.f.md#file-level). *Name:* CALibrate the Sun. *In pyrec's YAML:* `calibration: solar`.
- **`lcalsolzx`**: in `CONTROL`, also match the surface $`Z/X`$ to `CALSOLZX` in the solar calibration (otherwise $`Z`$ is held fixed); default `.FALSE.`; read by [`CHKCAL`](chkcal.f.md#chkcal). *In pyrec's YAML:* `calibration: solar_match_zx`.
- **`lcalst`**: in `CONTROL`, calibrate a star of given $`L`$ and $`T_\mathrm{eff}`$ or $`R`$ ([`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143), [`CHKSCAL`](chkscal.f.md#chkscal)); default `.FALSE.`; read by the [main program](main.f.md#file-level); not in the documentation. *Name:* CALibrate a STar. *In pyrec's YAML:* `calibration: star`.
- **`lcodm`**: add the constant coefficient `CODM` to the angular-momentum diffusion; default `.FALSE.`; read by [`CODIFF`](codiff.f.md#codiff) and [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532). *In pyrec's YAML:* `rotation: constant_coefficient`.
- **`lcondopacp`**: use the conductive opacities of Potekhin (the updated tables, opened by PARMIN); default `.FALSE.`; read by [`GETOPAC`](getopac.f.md#getopac). *Name:* CONDuctive OPACities, Potekhin (PARMIN's comment). *In pyrec's YAML:* `opacity: conductive_potekhin`.
- **`lcore`**: move the central fitting point inward by `FCORE` in mass, with a Taylor expansion, on runs that start from the stored model; default `.FALSE.`; read by [`STARIN`](starin.f.md#starin). *In pyrec's YAML:* `run: move_central_fitting_point`.
- **`lcorr`**: in `CONTROL`, write the details of convergence to the `.short` file; default `.TRUE.`; read by [`CRRECT`](crrect.f.md#crrect). *Name:* CORRections. *In pyrec's YAML:* `output: convergence_details`.
- **`ldebug`**: in `CONTROL`, debug output: PARMIN opens the debug file, and [`HPOINT`](hpoint.f.md#hpoint) writes a table of the old and new points every `NPOINT` models; default `.FALSE.`. *In pyrec's YAML:* `output: debug`.
- **`ldh`**: the Debye–Hückel correction in the Yale equation of state; default `.FALSE.`; read by [`EQRELV`](eqrelv.f.md#eqrelv)'s callers and passed on through many routines ([`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), [`COEFFT`](coefft.f.md#coefft), [`CRRECT`](crrect.f.md#crrect), …). *Name:* Debye–Hückel. *In pyrec's YAML:* `eos: debye_huckel`.
- **`ldifad`**: experimental: treat meridional circulation as diffusion plus advection; default `.FALSE.`; read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467), [`VCIRC`](vcirc.f.md#vcirc), [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285), [`DCOEFT`](dcoeft.f.md#dcoeft) and [`CHECKJ`](checkj.f.md#checkj). *Name:* DIFfusion and ADvection. *In pyrec's YAML:* `rotation: diffusion_advection`.
- **`ldifli`**: settling of the light species; default `.FALSE.`; PARMIN then turns on `LNEWDIF`, `LDIFY`, `LDIFZ`, `LTHOUL`, turns off `LTHOULFIT` and sets `ILAMBDA` = 4; read by the `MICRODIFF` routines. *In pyrec's YAML:* `diffusion: light_species`.
- **`ldify`**: gravitational settling of helium; default `.FALSE.`; PARMIN turns it on with `LDIFZ` or `LDIFLI`, and [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) turn it off once the central $`X`$ < `XMIN`; also in `DERIVED`. *In pyrec's YAML:* `diffusion: helium`.
- **`ldifz`**: gravitational settling of the metals; default `.FALSE.`; PARMIN then turns on `LDIFY` and `LTHOUL`; it also makes [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95) load a second opacity table; also in `DERIVED`. *In pyrec's YAML:* `diffusion: metals`.
- **`ldisk`**: disk locking; default `.FALSE.`; read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`GETW`](getw.f.md#getw), [`SOLID`](solid.f.md#solid) and [`MDOT`](mdot.f.md#mdot). *In pyrec's YAML:* `rotation: disk_locking`.
- **`lexcom`**: follow the extended composition, 15 species (with D, $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$, $`^9\mathrm{Be}`$) instead of 11; default `.FALSE.`; read by 17 routines. *Name:* EXtended COMposition. *In pyrec's YAML:* `network: extended_cno`.
- **`lfirst`**: in `CONTROL`, `(50)`, per run: true to start from the stored starting model (`FFIRST`), false to continue from the previous run's last model; default `.TRUE.`; PARMIN forces `LFIRST(1)` true, and [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) fill it; read by [`STARIN`](starin.f.md#starin) and [`WRTHEAD`](wrthead.f.md#wrthead). *In pyrec's YAML:* `run: from_starting_model`.
- **`linstb`**: rotationally induced mixing and hydrodynamic angular-momentum transport; default `.FALSE.`. *Name:* INSTaBilities. *In pyrec's YAML:* `rotation: mixing`.
- **`lisotope`**: derived, true when PARMIN accepts an isotope and light-element mixture (`ISETISO` = 1 with `AISO = 'L21'` or a valid `'CUS'`); [`STARIN`](starin.f.md#starin) then applies `R12_13`, `R16_18` and the `X…_INI`.
- **`ljdot0`**: angular-momentum loss by the wind; default `.TRUE.`. *Name:* $`\dot J`$. *In pyrec's YAML:* `mass_loss: wind_braking`.
- **`lkuthe`**: settings for the helium flash: [`CRRECT`](crrect.f.md#crrect) sets its correction factor from the largest correction (0.8 or 1), the main program stores the starting model, and [`WRTOUT`](wrtout.f.md#wrtout) changes its output; default `.FALSE.`. *In pyrec's YAML:* `run: helium_flash_settings`.
- **`lmdot`**: the experimental mass-loss and accretion module; default `.FALSE.`; [`MDOT`](mdot.f.md#mdot) turns it off when accretion with `LDISK` reaches the disk's lifetime; also read by [`MASSLOSS`](massloss.f.md#massloss), [`COEFFT`](coefft.f.md#coefft), [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and the burning routines. *Name:* $`\dot M`$. *In pyrec's YAML:* `mass_loss: enabled`.
- **`lmilne`**: in `CONTROL`, write the Milne (homology) invariants with [`WRTMIL`](wrtmil.f.md#wrtmil) (PARMIN opens the file); default `.FALSE.`; alone it writes nothing: [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) calls WRTMIL only with `LSTATM` or `LSTENV`, [`WRTOUT`](wrtout.f.md#wrtout) only in its pulsation branch. *In pyrec's YAML:* `output: milne`.
- **`lmixture`**: derived, true when PARMIN accepts a CNO mixture (`ISETMIX` = 1); [`STARIN`](starin.f.md#starin) then applies `FRAC_C`, `FRAC_N`, `FRAC_O`.
- **`lmwind`**: use the wind law of Matt et al. ([2012](https://ui.adsabs.harvard.edu/abs/2012ApJ...754L..26M)), as adapted by van Saders & Pinsonneault ([2013](https://ui.adsabs.harvard.edu/abs/2013ApJ...776...67V)), in [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind), instead of the old law; default `.FALSE.`. *Name:* Matt WIND. *In pyrec's YAML:* `mass_loss: matt_wind`.
- **`lnew0`**: compute a new surface boundary condition at each model (needed with rotation); default `.FALSE.`; PARMIN sets it with `LROT`; read by the [main program](main.f.md#file-level); also in `DERIVED`. *In pyrec's YAML:* `atmosphere: boundary_every_model`.
- **`lnewcp`**: set one species (named by `ANEWCP`) to `XNEWCP` everywhere, in [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) (main sequence only); default `.FALSE.`; PARMIN turns it off if `ANEWCP` is not recognized. *In pyrec's YAML:* `run: set_species`.
- **`lnewdif`**: the updated settling routines (a legacy option); default `.FALSE.`; PARMIN sets it with `LDIFLI`; read by [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251); also in `DERIVED`. *Name:* NEW DIFfusion. *In pyrec's YAML:* `diffusion: new_routines`.
- **`lnews`**: extrapolate the changes of the previous step for the first guess of the next; default `.FALSE.`; read by the [main program](main.f.md#file-level). *In pyrec's YAML:* `solver: extrapolate_first_guess`.
- **`lnewtcz`**: compute $`\tau_\mathrm{cz}`$ by the new method in [`GETTAU`](gettau.f.md#gettau) rather than in [`ENVINT`](envint.f.md#envint); default `.TRUE.`. *Name:* NEW $`\tau_\mathrm{cz}`$. *In pyrec's YAML:* `mass_loss: new_overturn_time`.
- **`lnoj`**: no angular-momentum transport by the rotational mixing: [`CODIFF`](codiff.f.md#codiff) zeroes its coefficient, [`VCIRC`](vcirc.f.md#vcirc) zeroes the velocities where $`L(r)/L`$ < 0.99, and [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532) counts the step as converged; default `.FALSE.`. *Name:* NO J. *In pyrec's YAML:* `rotation: no_transport`.
- **`lnulos1`**: the neutrino losses of Itoh et al. ([1996](https://ui.adsabs.harvard.edu/abs/1996ApJS..102..411I)), in [`ENGEB`](engeb.f.md#engeb) (a legacy option); default `.FALSE.`. *Name:* NeUtrino LOSses. *In pyrec's YAML:* `network: old_neutrino_losses`.
- **`lnumderiv`**: numerical rather than analytic derivatives of the equation of state (very slow); default `.FALSE.`; read by [`EQSTAT`](eqstat.f.md#eqstat). *In pyrec's YAML:* `eos: numerical_derivatives`.
- **`lopal95`**: in `CONTROL`, the atomic opacities in the OP/OPAL format (recommended); no initializer; read by [`GETOPAC`](getopac.f.md#getopac), [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95) and `SURFOPAC`. *In pyrec's YAML:* `opacity: op_opal_format`.
- **`lopale06`**: the OPAL 2006 equation of state (PARMIN opens the table); default `.FALSE.`; read by [`EQSTAT2`](eqstat2.f.md#eqstat2), [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) and [`CALCAD`](calcad.f.md#calcad). *In pyrec's YAML:* `eos: opal2006`.
- **`lovmax`**: with `LOVSTC`, limit core overshoot by `BETAC`, against pathologies for small cores; default `.TRUE.`; read by [`OVERSH`](oversh.f.md#oversh). *In pyrec's YAML:* `convection: core_overshoot_limited`.
- **`lovstc`**: core overshoot (mixing only, unless `LADOV`); default `.FALSE.`; PARMIN stops the run if it is set with `LSEMIC`. *Name:* OVerShooT, Core. *In pyrec's YAML:* `convection: core_overshoot`.
- **`lovste`**: envelope overshoot; default `.FALSE.`. *Name:* OVerShooT, Envelope. *In pyrec's YAML:* `convection: envelope_overshoot`.
- **`lovstm`**: overshoot of intermediate convection zones (not recommended); default `.FALSE.`. *Name:* OVerShooT, Middle. *In pyrec's YAML:* `convection: intermediate_overshoot`.
- **`lpout`**: in `CONTROL`, call [`PDIST`](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L14-L125) after each model, which opens the pulsation files whenever the track has moved by more than `POMAX`; default `.FALSE.`. *In pyrec's YAML:* `output: pulsation_by_distance`.
- **`lptime`**: limit the step by structural changes (`PTIME`, with `ATIME(8)`–`(11)`); default `.TRUE.`; [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) sets it from `LSTRUCT_TIME` with `LNEWVARS`; [`HTIMER`](htimer.f.md#htimer) turns it off for the rest of the job once $`\log T_c`$ > 7.1 and $`L_\mathrm{grav}`$ < 0; the main program restores it at each calibration cycle. *In pyrec's YAML:* `timestep: structure_limit`.
- **`lpulse`**: in `CONTROL`, pulsation output (PARMIN opens the files); default `.FALSE.`; the [main program](main.f.md#file-level) turns it on for chosen models and restores it, and [`PDIST`](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L14-L125) turns it off. *In pyrec's YAML:* `output: pulsation`.
- **`lpurez`**: in `CONTROL`, load the pure-$`Y`$/$`Z`$ opacity table (`FPUREZ`), which [`GETOPAC`](getopac.f.md#getopac) needs for $`Z`$ > 0.1 at $`\log T`$ > 7 (helium-burning cores); default `.FALSE.`; also read by [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95). *Name:* PURE Z. *In pyrec's YAML:* `opacity: pure_z`.
- **`lreimer`**: Reimers mass loss with `CREIM`, in [`MASSLOSS`](massloss.f.md#massloss); default `.FALSE.`. *In pyrec's YAML:* `mass_loss: reimers`.
- **`lrel`**: derived (with `LNEWCP`): `XNEWCP` is on the astronomers' logarithmic scale, unless `ATMP = 'ABS'`; read by [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432). *Name:* RELative.
- **`lrossby`**: scale the wind's saturation with the Rossby number, $`\Omega_\mathrm{sat} = \Omega_\mathrm{max}\tau_\odot/\tau`$; default `.TRUE.`; read by [`AMCALC`](amcalc.f.md#amcalc), [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218), [`MCOWIND`](mcowind.f.md#mcowind) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft). *In pyrec's YAML:* `mass_loss: rossby_saturation`.
- **`lrot`**: rotation; default `.FALSE.`; read by about 20 routines. *Name:* ROTation. *In pyrec's YAML:* `rotation: enabled`.
- **`lrwsh`**: in `CONTROL`, rewind the `.short` file before each model, so that it keeps only the last model's details; default `.FALSE.`; read by the [main program](main.f.md#file-level). *Name:* ReWind SHort. *In pyrec's YAML:* `output: short_last_model_only`.
- **`lscv`**: use the SCV equation of state where it is valid and OPAL is not; default `.FALSE.`; read by [`EQSTAT2`](eqstat2.f.md#eqstat2), [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) and [`STARIN`](starin.f.md#starin). *In pyrec's YAML:* `eos: scv`.
- **`lsdepth`**: decrease the starspots' contrast with depth, assuming a constant field; default `.FALSE.`; read by [`TPGRAD`](tpgrad.f.md#tpgrad). *Name:* Spot DEPTH. *In pyrec's YAML:* `atmosphere: spot_contrast_with_depth`.
- **`lsemic`**: semiconvection; default `.FALSE.`; PARMIN stops the run if it is set with any overshoot; read by [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507). *Name:* SEMIConvection. *In pyrec's YAML:* `convection: semiconvection`.
- **`lsenv0a`**: in `CONTROL`, `(50)`, per run: move the outer fitting point to `SENV0A`; default `.FALSE.`; the [main program](main.f.md#file-level) copies it to `LSENV0` ([`CENV_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/cenv_mod.f#L19-L27)); filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). *In pyrec's YAML:* `run: move_outer_fitting_point`.
- **`lsnu`**: compute the solar neutrino fluxes (PARMIN opens `FSNU`); default `.FALSE.`; read by [`ENGEB`](engeb.f.md#engeb), [`COEFFT`](coefft.f.md#coefft), [`WRTOUT`](wrtout.f.md#wrtout) and the main program. *In pyrec's YAML:* `network: solar_neutrinos`.
- **`lsolid`**: solid-body rotation everywhere; default `.FALSE.`; PARMIN sets `IMPJMOD` = 1 with it; read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`WCZIMP`](wczimp.f.md#wczimp), [`GETW`](getw.f.md#getw) and [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523). *In pyrec's YAML:* `rotation: solid_body`.
- **`lsolwind`**: mass loss scaled to the solar wind (the documentation: not implemented); default `.FALSE.`; in [`MDOT`](mdot.f.md#mdot) its branch is inert, since its three constants are zero. *In pyrec's YAML:* `mass_loss: solar_wind`.
- **`lstatm`**: in `CONTROL`, add the atmosphere to the stored models; no initializer; [`ENVINT`](envint.f.md#envint) sets it false with `LSTCH`; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), [`STITCH`](stitch.f.md#stitch) and [`WRTMOD`](wrtmod.f.md#wrtmod). *Name:* STore ATMosphere. *In pyrec's YAML:* `output: store_atmosphere`.
- **`lstch`**: in `CONTROL`, write the interior, envelope and atmosphere in one stitched format (recommended); default `.FALSE.`; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) and [`ENVINT`](envint.f.md#envint). *In pyrec's YAML:* `output: store_stitched`.
- **`lstenv`**: in `CONTROL`, add the envelope to the stored models; no initializer; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), [`STITCH`](stitch.f.md#stitch), [`WRTMOD`](wrtmod.f.md#wrtmod) and [`ENVINT`](envint.f.md#envint). *Name:* STore ENVelope. *In pyrec's YAML:* `output: store_envelope`.
- **`lstmod`**: in `CONTROL`, the documentation: "Set the same as LSTORE. May be redundant"; no initializer; [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) only writes it in the `.store` file's header. *In pyrec's YAML:* `output: store_models`.
- **`lstore`**: in `CONTROL`, store model structures in the `.store` file; default `.FALSE.`; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), [`WRTOUT`](wrtout.f.md#wrtout), [`WRTMOD`](wrtmod.f.md#wrtmod) and the main program. *In pyrec's YAML:* `output: store`.
- **`lstpch`**: in `CONTROL`, with `LSTORE`, store the final model of a run; default `.FALSE.`; read by the [main program](main.f.md#file-level). *In pyrec's YAML:* `output: store_final`.
- **`lstphys`**: in `CONTROL`, add the microphysics ($`\epsilon`$, $`\kappa`$, …) to the stored models; no initializer; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377). *Name:* STore PHYSics. *In pyrec's YAML:* `output: store_physics`.
- **`lstrot`**: in `CONTROL`, add the rotation data to the stored models; no initializer; read by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377). *Name:* STore ROTation. *In pyrec's YAML:* `output: store_rotation`.
- **`lteff`**: in `CONTROL`, with `LCALST`, give the star's $`T_\mathrm{eff}`$ (`STEFF`) rather than its radius (`SR`); [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) computes the other; default `.FALSE.`. *In pyrec's YAML:* `calibration: star_by_teff`.
- **`lthoul`**: the settling coefficients of Thoul et al.; default `.FALSE.`; PARMIN sets it with `LDIFZ` or `LDIFLI`; read by [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) alone, so it does nothing with `LNEWDIF`, whose routines always take the full solution; also in `DERIVED`. *In pyrec's YAML:* `diffusion: thoul`.
- **`lthoulfit`**: with `LTHOUL`, the published fit instead of the full solution (not recommended); read by the older routines alone; default `.FALSE.`; PARMIN turns it off with `LDIFLI`; also in `DERIVED`. *In pyrec's YAML:* `diffusion: thoul_fit`.
- **`ltrack`**: in `CONTROL`, write the global properties to the `.track` file; default `.TRUE.`; read by [`WRTHEAD`](wrthead.f.md#wrthead) and [`WRTOUT`](wrtout.f.md#wrtout). *In pyrec's YAML:* `output: track`.
- **`ltrist`**: limit the step by the envelope triangle ([`ENTIME`](entime.f.md#entime), when `LPTIME` is off; the documentation: during the Hertzsprung gap); default `.FALSE.`; read by [`HTIMER`](htimer.f.md#htimer). *Name:* TRIangle. *In pyrec's YAML:* `timestep: triangle_limit`.
- **`lttau`**: derived, true while [`SURFBC`](surfbc.f.md#surfbc) has switched to the gray atmosphere; PARMIN sets it false.
- **`lvfc`**: a variable $`f_c`$ (Zahn 1991), from [`GETFC`](getfc.f.md#getfc); default `.FALSE.`; read by [`CODIFF`](codiff.f.md#codiff) and [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532). *Name:* Variable FC. *In pyrec's YAML:* `rotation: variable_fc`.
- **`lwnew`**: start the model in solid-body rotation at `WNEW`, in [`STARIN`](starin.f.md#starin); default `.FALSE.`. *In pyrec's YAML:* `rotation: solid_body_start`.
- **`lzramp`**: in `CONTROL`, a ramp in $`Z`$ in [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) (from `RSCLZC` at the centre to the surface $`Z`$); it also makes [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95) load a second opacity table; default `.FALSE.`. *Name:* Z RAMP. *In pyrec's YAML:* `run: z_ramp`.
- **`mcore`**: with `LCORE`, the number of mesh points [`STARIN`](starin.f.md#starin) adds below the central fitting point, $`\lfloor\log_{10}\mathtt{FCORE}/\mathtt{HPTTOL(2)}\rfloor + 1`$, set there; default 0 (the documentation lists it as unused). *In pyrec's YAML:* `run: central_fitting_point_shells`.
- **`niter1`**: the iterations before the surface boundary condition is checked (level 1 of the main program); default 2. *In pyrec's YAML:* `solver: iterations_level1`.
- **`niter2`**: the iterations after that check, with the start-of-step burning rates (level 2); default 20. *In pyrec's YAML:* `solver: iterations_level2`.
- **`niter3`**: the iterations between the structure and the nuclear burning rates (level 3; 0 when convergence is difficult); default 2. *In pyrec's YAML:* `solver: iterations_level3`.
- **`niter4`**: the iterations between the structure, rotation and rotational mixing (level 4; 0 without rotation); default 0; read by the [main program](main.f.md#file-level). *In pyrec's YAML:* `solver: iterations_level4`.
- **`niter_gs`**: the largest number of iterations of the settling solver; default 10; read by [`GRSETT`](grsett.f.md#grsett) and [`MICRODIFF_RUN`](microdiff_run.f.md#microdiff_run). *In pyrec's YAML:* `diffusion: max_iterations`.
- **`nmodls`**: in `CONTROL`, `(50)`, the number of models after which a run stops; default 0; filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). *Name:* Number of MODeLS. *In pyrec's YAML:* `run: models_per_kind_card`.
- **`npoint`**: in `CONTROL`, every how many models [`HPOINT`](hpoint.f.md#hpoint) writes its debug table (with `LDEBUG`); default 1; PARMIN sets 9999 when it is not positive. *In pyrec's YAML:* `output: debug_every` (models).
- **`nprtmod`**: in `CONTROL`, write a detailed structure every `NPRTMOD` models ([`WRTOUT`](wrtout.f.md#wrtout)); default 1; PARMIN sets 9999 when it is not positive. *Name:* PRinT every N MODels. *In pyrec's YAML:* `output: structure_every` (models).
- **`nprtpt`**: in `CONTROL`, write every `NPRTPT`-th shell; default 1; PARMIN sets 9999 when it is not positive; read by [`PINDEX`](https://github.com/yreclab/yrec/blob/9568e13/src/pindex.f#L6-L85), [`WRTMIL`](wrtmil.f.md#wrtmil) and [`CHECKJ`](checkj.f.md#checkj). *Name:* PRinT every N PoinTs. *In pyrec's YAML:* `output: structure_every_shell` (shells).
- **`numrun`**: in `CONTROL`, the number of runs (kind cards); default 1; [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) sets 48, [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) 50. *Name:* NUMber of RUNs. *In pyrec's YAML:* `run: n_kind_cards`.
- **`optol`**: the composition tolerance of the opacities: [`GETOPAC`](getopac.f.md#getopac) leaves the 2-D table at the surface composition when $`X`$ or $`Z`$ differs from it by more than this; default 1.0D-8. *Name:* OPacity TOLerance. *In pyrec's YAML:* `opacity: composition_tolerance`.
- **`pdisk`**: the angular velocity at which disk locking holds the star, in $`\mathrm{rad\,s^{-1}}`$; default 7.2722D-6 (a 10-day period); read by [`SOLID`](solid.f.md#solid). The documentation calls it a period. *In pyrec's YAML:* `rotation: disk_omega` (rad s^-1).
- **`pmmsolp`**: $`\log P`$ at $`T_\mathrm{eff}`$ in the solar model, for the field's calibration (cgs); default 4.9304D0; read by [`AMCALC`](amcalc.f.md#amcalc). *Name:* SOLar P. *In pyrec's YAML:* `mass_loss: matt_solar_log_p` (log10 dyn cm^-2).
- **`pmmsoltau`**: the Sun's convective overturn time $`\tau_\odot`$, in $`\mathrm{s}`$; default 9.4805D5; read by [`AMCALC`](amcalc.f.md#amcalc), [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218), [`MCOWIND`](mcowind.f.md#mcowind) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft). *In pyrec's YAML:* `mass_loss: matt_solar_overturn_time` (s).
- **`pmmsolw`**: the Sun's angular velocity $`\Omega_\odot`$, in $`\mathrm{rad\,s^{-1}}`$; default 2.836D-6; read by [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) and [`MCOWIND`](mcowind.f.md#mcowind), and by PARMIN for `CONSTFACTOR` and `WMAX`. *In pyrec's YAML:* `mass_loss: matt_solar_omega` (rad s^-1).
- **`poa`**: in `CONTROL`, the weight $`a`$ of $`\Delta\log L`$ in [`PDIST`](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L14-L125)'s distance along the track; default 1.0D0. *In pyrec's YAML:* `output: pulsation_weight_log_l`.
- **`pob`**: in `CONTROL`, the weight $`b`$ of $`\Delta\log T_\mathrm{eff}`$; default 10.0D0. *In pyrec's YAML:* `output: pulsation_weight_log_teff`.
- **`poc`**: in `CONTROL`, the weight $`c`$ of the change of age, in $`\mathrm{Gyr}`$; default 0.0D0. *In pyrec's YAML:* `output: pulsation_weight_age` (Gyr^-1).
- **`pomax`**: in `CONTROL`, the squared distance $`\ell^2`$ along the track at which [`PDIST`](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L14-L125) writes pulsation files; default 0.1D0. *In pyrec's YAML:* `output: pulsation_distance`.
- **`r12_13`**: in `CONTROL`, the $`^{12}\mathrm{C}/{}^{13}\mathrm{C}`$ ratio applied by [`STARIN`](starin.f.md#starin) with `LISOTOPE`; default 88.27D0. *In pyrec's YAML:* `composition: c12_c13`.
- **`r16_18`**: in `CONTROL`, the $`^{16}\mathrm{O}/{}^{18}\mathrm{O}`$ ratio applied by [`STARIN`](starin.f.md#starin) with `LISOTOPE` (it splits `HCOMP(9)` and `HCOMP(11)`); default 2693.0D0. *The default is near the documentation's $`^{16}\mathrm{O}/{}^{17}\mathrm{O}`$ (2644), while its $`^{16}\mathrm{O}/{}^{18}\mathrm{O}`$ is 468.2 and `R16_17` defaults to 471.4: are the two defaults swapped?* *In pyrec's YAML:* `composition: o16_o18`.
- **`rcrit`**: the critical Reynolds number $`R_\mathrm{crit}`$ of the secular shear instability in [`VCIRC`](vcirc.f.md#vcirc); default 1.0D3. *In pyrec's YAML:* `rotation: critical_reynolds`.
- **`reltol`**: the relative convergence criterion for abundance changes in [`KEMCOM`](kemcom.f.md#kemcom); default 1.0D-4. *Name:* RELative TOLerance. *In pyrec's YAML:* `network: relative_tolerance`.
- **`rsclzc`**: in `CONTROL`, `(50)`, with `LZRAMP`, the central $`Z_c`$ of the ramp; default -1.0D0 (off); read by [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432); filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). *Name:* ReSCaLe Z, Centre. *In pyrec's YAML:* `run: z_ramp_center` (mass fraction).
- **`rsclzm1`**: in `CONTROL`, `(50)`, the mass fraction $`m/M`$ below which $`Z = Z_c`$; default -1.0D0. *In pyrec's YAML:* `run: z_ramp_inner_mass` (m/M).
- **`rsclzm2`**: in `CONTROL`, `(50)`, the mass fraction above which $`Z`$ is the surface value (linear between); default -1.0D0. *In pyrec's YAML:* `run: z_ramp_outer_mass` (m/M).
- **`sbe91`**: the factor on the reference cross section of $`^9\mathrm{Be}(\mathrm{p},\gamma){}^{10}\mathrm{B}`$ ($`1.1\,\mathrm{keV\,b}`$), in [`LIRATE88`](lirate88.f.md#lirate88); default 1.0D0; PARMIN sets `XSBE91`/1.1 with `LXBE91`; also in `DERIVED`. *In pyrec's YAML:* `network: factor_be9_gamma`.
- **`sbe92`**: the same for $`^9\mathrm{Be}(\mathrm{p},\mathrm{d})2\,{}^4\mathrm{He}`$ (reference $`15{,}000\,\mathrm{keV\,b}`$); default 1.0D0; from `XSBE92` with `LXBE92`. *In pyrec's YAML:* `network: factor_be9_d`.
- **`sbe93`**: the same for $`^9\mathrm{Be}(\mathrm{p},\alpha){}^6\mathrm{Li}`$ (reference $`15{,}000\,\mathrm{keV\,b}`$); default 1.0D0; from `XSBE93` with `LXBE93`. *In pyrec's YAML:* `network: factor_be9_alpha`.
- **`senv0a`**: in `CONTROL`, `(50)`, with `LSENV0A`, the outer fitting point as $`\log_{10}(m_\mathrm{fit}/M)`$; default 1.26D-4; the main program copies it to `SENV0`, which [`STARIN`](starin.f.md#starin) makes negative and at most $`-10^{-12}`$. *In pyrec's YAML:* `run: outer_fitting_point` (log10(m/M)).
- **`setdt`**: in `CONTROL`, `(50)`, a fixed time step for the run, in $`\mathrm{yr}`$, used by [`HTIMER`](htimer.f.md#htimer); default 0.0; filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). *Name:* SET DT. *In pyrec's YAML:* `run: fixed_timestep` (yr).
- **`sli6`**: the factor on the reference cross section of $`^6\mathrm{Li} + \mathrm{p}`$ ($`5.5\,\mathrm{MeV\,b}`$), in [`LIRATE88`](lirate88.f.md#lirate88); default 1.0D0; PARMIN sets `XSLI6`/5.5D3 with `LXLI6`; also in `DERIVED`. *In pyrec's YAML:* `network: factor_li6`.
- **`sli7`**: the same for $`^7\mathrm{Li} + \mathrm{p}`$ ($`52\,\mathrm{keV\,b}`$); default 1.0D0; from `XSLI7` with `LXLI7`. *In pyrec's YAML:* `network: factor_li7`.
- **`spotf`**: the starspot filling factor (0.25, active main-sequence stars); default 0.00; read by [`SURFBC`](surfbc.f.md#surfbc), [`GETTAU`](gettau.f.md#gettau), [`TPGRAD`](tpgrad.f.md#tpgrad), [`STARIN`](starin.f.md#starin) and others. *Name:* SPOT Filling. *In pyrec's YAML:* `atmosphere: spot_filling_factor`.
- **`spotx`**: the starspot temperature contrast (0.85 typical of sunspots); default 1.00; read by the same routines. *In pyrec's YAML:* `atmosphere: spot_contrast`.
- **`sr`**: in `CONTROL`, with `LCALST`, the star's radius $`R_*/R_\odot`$; no initializer; [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) computes it from `XLS` and `STEFF` with `LTEFF`; read by [`CHKSCAL`](chkscal.f.md#chkscal). *Name:* Star's R. *In pyrec's YAML:* `calibration: star_radius` (R_sun).
- **`sstandard`**: `(17)`, factors on the reference zero-energy S-factors of [`ENGEB`](engeb.f.md#engeb) and [`RATES`](https://github.com/yreclab/yrec/blob/9568e13/src/rates.f#L6-L677): (1) $`\mathrm{p}+\mathrm{p}`$, (2) $`^3\mathrm{He}+{}^3\mathrm{He}`$, (3) $`^3\mathrm{He}+{}^4\mathrm{He}`$, (4)–(7) $`\mathrm{p} + {}^{12}\mathrm{C}`$, $`^{13}\mathrm{C}`$, $`^{14}\mathrm{N}`$, $`^{16}\mathrm{O}`$, (8)–(13) unused (the helium-burning reactions are not scaled), (14) pep, (15) $`^7\mathrm{Be} + \mathrm{e}`$, (16) $`^7\mathrm{Be} + \mathrm{p}`$, (17) hep; default (0.9828D0, 1.0485D0, 0.9815D0, 0.9241D0, 1.3818D0, 1.0542D0, 1.0D0 $`\times 8`$, 1.0108D0, 0.7819D0, 0.2875D0); [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) replaces it with `LNEWNUC` (1–7 and 14–17 from the `S0_…` inputs, the rest 1). *In pyrec's YAML:* `network: s_factor_scales`.
- **`steff`**: in `CONTROL`, with `LCALST` and `LTEFF`, the star's $`T_\mathrm{eff}`$, in $`\mathrm{K}`$; no initializer; [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) computes it from `XLS` and `SR` otherwise. *Name:* Star's TEFF. *In pyrec's YAML:* `calibration: star_teff` (K).
- **`tcut`**: `(5)`, thresholds in $`\log T`$: (1) below which all burning rates are zero; (2), (3) the equilibrium pp chains and CN cycle in [`EQBURN`](eqburn.f.md#eqburn) (the documentation calls them unused); (4) the $`\alpha`$ captures in [`ENGEB`](engeb.f.md#engeb) and [`RATES`](https://github.com/yreclab/yrec/blob/9568e13/src/rates.f#L6-L677); (5) the neutrino losses in ENGEB; default (6.5D0, 6.5D0, 6.82D0, 7.7D0, 7.5D0). *In pyrec's YAML:* `network: log_t_thresholds` (log10 K).
- **`tdisk`**: the disk's lifetime, in $`\mathrm{Gyr}`$ (the documentation: 1e-4 to 1e-2 recommended); default 0.0D0; read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`GETW`](getw.f.md#getw), [`SOLID`](solid.f.md#solid) and [`MDOT`](mdot.f.md#mdot). *In pyrec's YAML:* `rotation: disk_lifetime` (Gyr).
- **`tenv0`**: the lowest $`\log T`$ of the envelope integration: [`HPOINT`](hpoint.f.md#hpoint) drops outer points cooler than it, and [`ENVINT`](envint.f.md#envint) stores the envelope at $`(\mathtt{TENV0}+\mathtt{TENV1})/2`$; default 3.0D0. *In pyrec's YAML:* `atmosphere: envelope_min_log_t` (log10 K).
- **`tenv1`**: the highest $`\log T`$ of the envelope integration: HPOINT adds a point from the stored envelope when the outer point is hotter; default 9.0D0. *In pyrec's YAML:* `atmosphere: envelope_max_log_t` (log10 K).
- **`tgcut`**: the $`\log T`$ above which convection is taken as adiabatic, in [`TPGRAD`](tpgrad.f.md#tpgrad); default 6.9D0. *In pyrec's YAML:* `convection: adiabatic_log_t` (log10 K).
- **`tmolmax`**: the $`\log T`$ above which only the atomic opacities are used, in [`GETOPAC`](getopac.f.md#getopac) (a ramp from `TMOLMIN`); default 4.1D0. *Name:* T, MOLecular, MAXimum. *In pyrec's YAML:* `opacity: atomic_only_log_t` (log10 K).
- **`tmolmin`**: the $`\log T`$ below which only the molecular opacities are used; default 4.0D0. *In pyrec's YAML:* `opacity: molecular_only_log_t` (log10 K).
- **`toll`**: the tolerance on $`\log L/L_\odot`$ of the solar calibration, in [`CHKCAL`](chkcal.f.md#chkcal); in `CONTROL`; default 1.0D-5. *Name:* TOLerance on L. *In pyrec's YAML:* `calibration: solar_tolerance_log_l` (dex).
- **`tollaol`**: the margin of extrapolation (as $`\ln`$ `TOLLAOL`) in the pure-metal (LAOL format) opacity table, [`GTPURZ`](gtpurz.f.md#gtpurz); default 10.0. *Name:* TOLerance, LAOL tables. *In pyrec's YAML:* `opacity: pure_z_extrapolation`.
- **`tolr`**: in `CONTROL`, the tolerance on $`\log R/R_\odot`$ of the solar calibration; default 1.0D-4. *Name:* TOLerance on R. *In pyrec's YAML:* `calibration: solar_tolerance_log_r` (dex).
- **`tolz`**: in `CONTROL`, the tolerance on $`\log(Z/X)`$ of the solar calibration (with `LCALSOLZX`); default 1.0D-3. *Name:* TOLerance on Z. *In pyrec's YAML:* `calibration: solar_tolerance_log_zx` (dex).
- **`tridl`**: the size of the envelope triangle in $`\log L`$, between its lower pair and its upper point; default 8.0D-2; read by [`SURFBC`](surfbc.f.md#surfbc) and [`ENTIME`](entime.f.md#entime). *Name:* TRIangle, D L. *In pyrec's YAML:* `atmosphere: triangle_log_l` (dex).
- **`tridt`**: the spacing of the triangle's lower pair in $`\log T_\mathrm{eff}`$; default 1.0D-2; read by the same routines. *Name:* TRIangle, D T. *In pyrec's YAML:* `atmosphere: triangle_log_teff` (dex).
- **`tscut`**: the $`\log T`$ above which the default equation of state takes the gas as fully ionized ([`EQSTAT2`](eqstat2.f.md#eqstat2) calls [`EQRELV`](eqrelv.f.md#eqrelv) alone); default 6.0D0. *In pyrec's YAML:* `eos: fully_ionized_log_t` (log10 K).
- **`vnew`**: `(12)`, the relative mass fractions of 12 elements of the envelope's mixture (G&N93), from which [`STARIN`](starin.f.md#starin) computes the number fractions at the first run; default (0.001999D0, 0.003238D0, …). *In pyrec's YAML:* `composition: envelope_metal_fractions` (relative mass fraction).
- **`walpcz`**: the exponent of $`\Omega \propto r^{\mathtt{WALPCZ}}`$ in the convection zone (0 solid body, $`-2`$ uniform specific angular momentum); default 0.0D0; PARMIN clamps it to $`[-2, 0]`$ with `LROT`; read by [`WCZIMP`](wczimp.f.md#wczimp), [`MOMI`](https://github.com/yreclab/yrec/blob/9568e13/src/momi.f#L3-L92), [`MDOT`](mdot.f.md#mdot) and [`GETNEWENV`](getnewenv.f.md#getnewenv). *Name:* W ($`\Omega`$), CZ. *In pyrec's YAML:* `rotation: convection_zone_exponent`.
- **`weakscreening`**: the largest weak-screening parameter $`U_\mathrm{weak}`$ for which [`ENGEB`](engeb.f.md#engeb) and [`RATES`](https://github.com/yreclab/yrec/blob/9568e13/src/rates.f#L6-L677) use weak screening (above 1: always); default 0.03D0. *In pyrec's YAML:* `network: weak_screening_max`.
- **`wmax`**: the saturation angular velocity of the wind, $`\Omega_\mathrm{sat}`$, in $`\mathrm{rad\,s^{-1}}`$; default 3.0D-4; PARMIN replaces it by `WMAX_SUN`$`\cdot`$`PMMSOLW` when `WMAX_SUN` < 1000; read by [`WIND`](wind.f.md#wind), [`COWIND`](cowind.f.md#cowind), [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218), [`MCOWIND`](mcowind.f.md#mcowind) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft); also in `DERIVED`. *In pyrec's YAML:* `rotation: saturation_omega`.
- **`wnew`**: with `LWNEW`, the angular velocity of the solid-body start, in $`\mathrm{rad\,s^{-1}}`$ ([`STARIN`](starin.f.md#starin) sets $`\Omega`$ to it); default 0.0D0; [`WIND`](wind.f.md#wind) and [`MWIND`](https://github.com/yreclab/yrec/blob/9568e13/src/mwind.f#L3-L218) overwrite it with the latest surface $`\Omega`$ (MWIND's page asks about this). *In pyrec's YAML:* `rotation: solid_body_start_omega` (rad s^-1).
- **`xbe9_ini`**: in `CONTROL`, the initial $`^9\mathrm{Be}`$ mass fraction applied by [`STARIN`](starin.f.md#starin) with `LISOTOPE`; default 1.595D-10. *In pyrec's YAML:* `composition: initial_be9` (mass fraction).
- **`xenv0a`**: in `CONTROL`, `(50)`, the envelope $`X`$ of each run, a label: the main program copies it to `XENV0` for the output headers, while the composition comes from the model or its rescaling; no initializer; filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103), [`CHKCAL`](chkcal.f.md#chkcal), [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) and [`CHKSCAL`](chkscal.f.md#chkscal). *Name:* `XENV0` for each run. *In pyrec's YAML:* `run: envelope_x` (mass fraction).
- **`xh2_ini`**: in `CONTROL`, the initial deuterium mass fraction applied with `LISOTOPE`; default 2.781D-5. *In pyrec's YAML:* `composition: initial_h2` (mass fraction).
- **`xhe3_ini`**: in `CONTROL`, the initial $`^3\mathrm{He}`$ mass fraction; default 3.461D-5. *In pyrec's YAML:* `composition: initial_he3` (mass fraction).
- **`xli6_ini`**: in `CONTROL`, the initial $`^6\mathrm{Li}`$ mass fraction; default 7.187D-10. *In pyrec's YAML:* `composition: initial_li6` (mass fraction).
- **`xli7_ini`**: in `CONTROL`, the initial $`^7\mathrm{Li}`$ mass fraction; default 1.025D-8. *In pyrec's YAML:* `composition: initial_li7` (mass fraction).
- **`xls`**: in `CONTROL`, with `LCALST`, the star's luminosity $`L_*/L_\odot`$; no initializer; read by [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143) and [`CHKSCAL`](chkscal.f.md#chkscal). *In pyrec's YAML:* `calibration: star_luminosity` (L_sun).
- **`xlstol`**: in `CONTROL`, the tolerance on $`L/L_\odot`$ (linear) of that calibration; no initializer; read by [`CHKSCAL`](chkscal.f.md#chkscal). *In pyrec's YAML:* `calibration: star_tolerance_luminosity` (L_sun).
- **`xmin`**: settling stops once the central $`X`$ < `XMIN` ([`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) and [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) turn `LDIFY` off), and [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) starts above a convective core where $`X`$ > `XMIN`; default 1.0D-3. *In pyrec's YAML:* `diffusion: min_central_x` (mass fraction).
- **`xnewcp`**: with `LNEWCP`, the value given to one species: a mass fraction, or with `LREL` $`\log\epsilon`$ on the astronomers' scale, $`X = 10^{\mathtt{XNEWCP}-12}X_\mathrm{surf}`$; default 1.3D1; [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) overwrites it with the converted mass fraction. *In pyrec's YAML:* `run: set_species_value` (mass fraction or log eps).
- **`ymin`**: settling of helium needs some shell with $`Y`$ > `YMIN` (the documentation: off once surface $`Y`$ < `YMIN`); default 1.0D-3; read by [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507), [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251), [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330) and `MICRODIFF_SETUP`. *In pyrec's YAML:* `diffusion: min_y` (mass fraction).
- **`zenv0a`**: in `CONTROL`, `(50)`, the envelope $`Z`$ of each run, a label like `XENV0A`; no initializer; filled by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103), [`CHKCAL`](chkcal.f.md#chkcal) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). *Name:* `ZENV0` for each run. *In pyrec's YAML:* `run: envelope_z` (mass fraction).
- **`zopal951`**: in `CONTROL`, the $`Z`$ of a surface-mixture opacity table generated at the start (faster for models without diffusion); no initializer; read by `LL95TBL`. *In pyrec's YAML:* `opacity: surface_table_z` (mass fraction).

## ACDPTH_MOD

The acoustic-depth output: the results of [`CALCAD`](calcad.f.md#calcad) and the switches that decide at which ages it runs (it never runs, since `lacout` cannot be turned on).

- **`acatmd`**: an array `(JSON)`, set and read nowhere. *What it was meant to hold is not stated: the atmosphere's density for the acoustic depth?*
- **`acatmp`**: an array `(JSON)`, set and read nowhere. *What it was meant to hold is not stated: the atmosphere's pressure?*
- **`acatmr`**: an array `(JSON)`, set and read nowhere. *What it was meant to hold is not stated: the atmosphere's radius?*
- **`acatmt`**: an array `(JSON)`, set and read nowhere. *What it was meant to hold is not stated: the atmosphere's temperature?*
- **`ageout`**: `(5)`, the ages at which to write the acoustic-depth output, in $`\mathrm{Gyr}`$ (initial values 0.5, 1, 5, 10, 20); read by the [main program](main.f.md#file-level).
- **`deladj`**: $`\nabla_\mathrm{ad}`$ at each point, `(JSON)`, from the OPAL 2006 or SCV equation of state; set and read by [`CALCAD`](calcad.f.md#calcad). *Name:* DEL (gradient), AD (adiabatic).
- **`lacout`**: the master switch of the acoustic-depth output, `.FALSE.`; in no namelist and set nowhere, so it stays off. *Name:* L (logical), AC (acoustic), OUT (output).
- **`ladon`**: true while `lacout` is on; set by the [main program](main.f.md#file-level), read by [`GETOPAL95`](getopal95.f.md#getopal95) (four-point interpolation) and [`WRTOUT`](wrtout.f.md#wrtout).
- **`laoly`**: a logical, set and read nowhere. *What it was meant to switch is not stated.*
- **`lclcd`**: write the `CALCAD` files at this step (initially `.FALSE.`); set by the [main program](main.f.md#file-level) at the ages `ageout`, read by `CALCAD` and [`ENVINT`](envint.f.md#envint). *Name:* L (logical), CLCD for CALCAD.
- **`ljlast`**: true on the step just before an age in `ageout` (initially `.FALSE.`); set by the [main program](main.f.md#file-level), read by [`WRTOUT`](wrtout.f.md#wrtout).
- **`ljwrt`**: keeps the output on for the step after an age in `ageout` (initially `.FALSE.`); set and read by the [main program](main.f.md#file-level).
- **`tatmos`**: the acoustic depth of the atmosphere; always 0, since its computation in [`CALCAD`](calcad.f.md#calcad) is commented out; written by [`WRTOUT`](wrtout.f.md#wrtout).
- **`tauczn`**: the acoustic depth of the base of the convection zone over the sound travel time from surface to centre, `tcz`/`tnorm` (dimensionless); set by [`CALCAD`](calcad.f.md#calcad), reset to 0 by [`WRTOUT`](wrtout.f.md#wrtout) without a convective envelope. *Name:* TAU (acoustic depth), CZ, N (normalized).
- **`tauhe`**: set to 0 by [`CALCAD`](calcad.f.md#calcad) and written by [`WRTOUT`](wrtout.f.md#wrtout); never computed. *What it holds is not stated: the acoustic depth of the helium ionization zone?*
- **`tcz`**: the acoustic depth of the base of the convection zone, in $`\mathrm{s}`$; set by [`CALCAD`](calcad.f.md#calcad).
- **`tnorm`**: the sound travel time from the surface to the centre, in $`\mathrm{s}`$; set by [`CALCAD`](calcad.f.md#calcad). *Name:* T (time), NORM (the normalization of `tauczn`).
- **`whe`**: set to 0 by [`CALCAD`](calcad.f.md#calcad) and written by [`WRTOUT`](wrtout.f.md#wrtout); never computed. *What it holds is not stated: the width of the helium ionization zone?*

## AEOS06_MOD

The OPAL 2006 equation-of-state tables and their grids.

- **`dfs`**: the inverse spacings of the $`T_6`$ grid, `(NT)`, `dfs(i)` $`= 1/(\mathtt{t6a}(i) - \mathtt{t6a}(i-1))`$; set by [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163), read by [`ESAC06`](esac06.f.md#esac06) and [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06).
- **`dfsr`**: the inverse spacings of the density grid `rho`, `(NR)`; set by `READCOEOS06`, read by `ESAC06` and `T6RINTEOS06`.
- **`dfsx`**: the inverse spacings of the $`X`$ grid `xa`, `(MX)`; set by `READCOEOS06`, read by `ESAC06`.
- **`esk`**: one table quantity interpolated in $`X`$ on the $`(T_6, \rho)`$ grid, `(NT,NR)`; set by [`ESAC06`](esac06.f.md#esac06), read by it and [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06).
- **`esk2`**: the second, overlapping quadratic interpolation in $`X`$ that `ESAC06` blends into `esk`, `(NT,NR)`; set by `ESAC06`, read by it and `T6RINTEOS06`.
- **`mf`**: the index of the first of the $`X`$ tables used in the interpolation; set in [`ESAC06`](esac06.f.md#esac06).
- **`midx`**: the index over the five $`X`$ tables, used as a loop counter in [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163) and [`ESAC06`](esac06.f.md#esac06) (renamed from `M`). *Name:* M, INDEX.
- **`mv`**: the number of quantities in each table, 10 (a private `PARAMETER`).
- **`mx`**: the number of $`X`$ values, 5 (a private `PARAMETER`).
- **`nr`**: the number of densities in the grid, 169 (a private `PARAMETER`).
- **`nt`**: the number of temperatures in the grid, 197 (a private `PARAMETER`).
- **`rho`**: the density grid, in $`\mathrm{g\,cm^{-3}}`$, not a logarithm (from $`10^{-14}`$ to $`10^7`$), `(NR)`; set by [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163), read by `ESAC06`, [`RHOOFP06`](https://github.com/yreclab/yrec/blob/9568e13/src/rhoofp06.f#L8-L147), [`EQBOUND06`](eqbound06.f.md#eqbound06) and `T6RINTEOS06`.
- **`t6a`**: the temperature grid $`T_6 = T/10^6\,\mathrm{K}`$, not a logarithm (from 100 down to 0.002), `(NT)`; set by `READCOEOS06`. *Name:* T6, A (auxiliary array, ESAC06's comments).
- **`t6list`**: $`T_6`$ at each density and temperature of the table, `(NR,NT)`; set by `READCOEOS06`, read by `ESAC06` and `RHOOFP06`.
- **`xa`**: the five $`X`$ values of the tables, 0, 0.2, 0.4, 0.6, 0.8 (a `DATA` statement), `(MX)`; read by [`ESAC06`](esac06.f.md#esac06) and [`RHOOFP06`](https://github.com/yreclab/yrec/blob/9568e13/src/rhoofp06.f#L8-L147).
- **`xz`**: the tables: for each $`X`$ in `xa`, ten quantities (pressure in megabar, energy, entropy, their derivatives, ...; ESAC06's comments) on the $`(T_6, \rho)`$ grid, `(MX,MV,NT,NR)`; read in by [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163), read by `ESAC06` and `RHOOFP06`.

## ALATM01_MOD

The Allard model-atmosphere table, read by [`ALFILEIN`](alfilein.f.md#alfilein) and interpolated by the other Allard routines.

- **`alphas`**: the $`\alpha`$-element enhancements found in the table file, `(NGA)`; set and used only within [`ALFILEIN`](alfilein.f.md#alfilein) to choose the table.
- **`fehs`**: the metallicities [Fe/H] found in the table file, `(NGA)`; set and used only within `ALFILEIN`.
- **`gls`**: the table's $`\log g`$ grid, `(NGA)`; set by [`ALFILEIN`](alfilein.f.md#alfilein), read by [`ALTABINIT`](altabinit.f.md#altabinit), [`ALPRINT`](alprint.f.md#alprint) and [`ALSURFP`](alsurfp.f.md#alsurfp). *Name:* G, L (log), S (plural).
- **`loldnextgen`**: the table file is in the old NextGen format; set by `ALFILEIN` and read nowhere else.
- **`nalpha`**: the number of values in `alphas`; set by `ALFILEIN`.
- **`nfeh`**: the number of values in `fehs`; set by `ALFILEIN`.
- **`nga`**: the size of the $`\log g`$ dimension, 25 (a private `PARAMETER`).
- **`ngl`**: the number of $`\log g`$ values in `gls`; set by `ALFILEIN`.
- **`nta`**: the size of the $`\log T_\mathrm{eff}`$ dimension, 250 (a private `PARAMETER`).
- **`nteff`**: the number of $`\log T_\mathrm{eff}`$ values in `teffls`; set by `ALFILEIN`.
- **`p100ls`**: $`\log P`$ at $`\tau = 100`$, `(NTA,NGA)` (for the option `LALTPTau100`); set by `ALFILEIN`.
- **`pls`**: $`\log P`$ where $`T = T_\mathrm{eff}`$, `(NTA,NGA)`; set by `ALFILEIN`, interpolated by [`ALSURFP`](alsurfp.f.md#alsurfp).
- **`t100ls`**: $`\log T`$ at $`\tau = 100`$, `(NTA,NGA)` (for `LALTPTau100`); set by `ALFILEIN`.
- **`teffls`**: the table's $`\log T_\mathrm{eff}`$ grid, `(NTA)`; set by `ALFILEIN`.

## ALATM02_MOD

The valid range of the Allard table, set by [`ALTABINIT`](altabinit.f.md#altabinit).

- **`glmax`**: for each $`\log T_\mathrm{eff}`$ row, the largest valid $`\log g`$, `(NTA)`; set by [`ALTABINIT`](altabinit.f.md#altabinit), read by [`ALSURFP`](alsurfp.f.md#alsurfp) and [`ALPRINT`](alprint.f.md#alprint).
- **`glmin`**: for each row, the smallest valid $`\log g`$, `(NTA)`; set by `ALTABINIT`.
- **`glxmax`**: the largest $`\log g`$ over all rows; set by `ALTABINIT`.
- **`glxmin`**: the smallest $`\log g`$ over all rows; set by `ALTABINIT`.
- **`iglmax`**: for each row, the last valid column of the $`\log g`$ grid, `(NTA)`; set by `ALTABINIT`.
- **`iglmin`**: for each row, the first valid column, `(NTA)`; set by `ALTABINIT`.
- **`nta`**: the size of the $`\log T_\mathrm{eff}`$ dimension, 250 (a private `PARAMETER`).
- **`tefflmax`**: the largest valid $`\log T_\mathrm{eff}`$; set by [`ALTABINIT`](altabinit.f.md#altabinit) (recomputed by [`ALPRINT`](alprint.f.md#alprint)).
- **`tefflmin`**: the smallest valid $`\log T_\mathrm{eff}`$; set by `ALTABINIT` (recomputed by `ALPRINT`).

## ALATM05_MOD

The Allard table's own first and last $`\log T_\mathrm{eff}`$.

- **`al_tefflmax`**: the Allard table's largest $`\log T_\mathrm{eff}`$; set by [`ALTABINIT`](altabinit.f.md#altabinit), read by [`SURFBC`](surfbc.f.md#surfbc) to switch away from the Allard atmospheres. *Name:* AL (Allard), TEFF, L (log), MAX.
- **`al_tefflmin`**: the Allard table's smallest $`\log T_\mathrm{eff}`$; set by `ALTABINIT`, read nowhere.

## ALOT06ALL_MOD

All the tables of the low-temperature opacities of Ferguson et al. (2005), called ALEX06 in the code.

- **`captalex06`**: $`\log\kappa`$ for 143 compositions on the grid of 85 temperatures and 19 values of $`R`$, `(NUMXZ,NUMT,NUMD)`; read in by [`READALEX06`](https://github.com/yreclab/yrec/blob/9568e13/src/readalex06.f#L18-L141), interpolated by [`ALEX06TAB`](alex06tab.f.md#alex06tab). *Name:* CAP ($`\kappa`$), ALEX06.
- **`numd`**: the number of $`R`$ values, 19 (a private `PARAMETER`).
- **`numt`**: the number of temperatures, 85 (a private `PARAMETER`).
- **`numxz`**: the number of compositions, 143 (a private `PARAMETER`).

## ALOT06_MOD

The ALEX06 low-temperature opacity table for the current composition, with the composition and the starting indices of the search.

- **`capalex06`**: $`\log\kappa`$ on the $`(T, R)`$ grid for the composition `xe`, `ze`, `(NUMT,NUMD)`; set by [`ALEX06TAB`](alex06tab.f.md#alex06tab) (first by [`READALEX06`](https://github.com/yreclab/yrec/blob/9568e13/src/readalex06.f#L18-L141)), read by [`GETALEX06`](getalex06.f.md#getalex06). *Name:* CAP ($`\kappa`$), ALEX06.
- **`id`**: the starting index in $`R`$ of the search in [`GETALEX06`](getalex06.f.md#getalex06), which updates it (initially 10).
- **`it`**: the starting index in $`T`$ of the search in `GETALEX06`, which updates it (initially 43).
- **`ix`**: the first of the $`X`$ tables used (initially 4); set by [`ALEX06TAB`](alex06tab.f.md#alex06tab).
- **`numd`**: the number of $`R`$ values, 19 (a private `PARAMETER`).
- **`numt`**: the number of temperatures, 85 (a private `PARAMETER`).
- **`xe`**: the $`X`$ of the current table (initially 0); reset by [`GETALEX06`](getalex06.f.md#getalex06) when the point's $`X`$ differs by more than $`10^{-8}`$.
- **`ze`**: the $`Z`$ of the current table (initially 0); reset by `GETALEX06` likewise.

## ATMOS2C_MOD

The surface-pressure table used when `KTTAU` is 5, read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) and interpolated by [`KCSURFP`](kcsurfp.f.md#kcsurfp).

- **`atmglc`**: the table's $`\log g`$ grid, `(NGC)`; set by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) from the file `FATM`. *Name:* ATM, G, L (log), C (the `KTTAU` = 5 table).
- **`atmplc`**: $`\log P`$ at the surface on the $`(\log T_\mathrm{eff}, \log g)`$ grid, `(NTC,NGC)`; set by `SETUPS`, read by [`KCSURFP`](kcsurfp.f.md#kcsurfp).
- **`atmtlc`**: the table's $`\log T_\mathrm{eff}`$ grid, `(NTC)`; set by `SETUPS`.
- **`ngc`**: the number of $`\log g`$ values, 11 (a private `PARAMETER`).
- **`ntc`**: the number of $`\log T_\mathrm{eff}`$ values, 76 (a private `PARAMETER`).

## ATMOS2_MOD

The (Kurucz) surface-pressure table read when `KTTAU` is 3 or 4, interpolated by [`SURFP`](surfp.f.md#surfp).

- **`atmgl`**: the table's $`\log g`$ grid, `(NG)`; set by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) from the file `FATM`. *Name:* ATM, G, L (log).
- **`atmpl`**: $`\log P`$ at the surface on the $`(\log T_\mathrm{eff}, \log g)`$ grid, `(NT,NG)`; set by `SETUPS`, read by [`SURFP`](surfp.f.md#surfp).
- **`atmtl`**: the table's $`\log T_\mathrm{eff}`$ grid, `(NT)`; set by `SETUPS`.
- **`atmz`**: the table's metallicity $`Z`$ (also stored for the `KTTAU` = 5 table); set by `SETUPS`, read by no routine.
- **`ng`**: the number of $`\log g`$ values, 11 (a private `PARAMETER`).
- **`nt`**: the number of $`\log T_\mathrm{eff}`$ values, 57 (a private `PARAMETER`).

## ATMOS_MOD

One number: the $`T(\tau)`$ relation at $`\tau = 2/3`$.

- **`hras`**: $`\mathrm{HRA}(2/3)`$, the value of the $`T(\tau)`$ relation [`HRA`](hra.f.md#hra) at $`\tau = 2/3`$, in $`\log T`$; set once by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396), read by [`ENVINT`](envint.f.md#envint) and [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125), so that $`T = T_\mathrm{eff}`$ at $`\tau = 2/3`$.

## ATMPRT_MOD

The state at the last point of the atmosphere integration (or the fitting point of a tabulated atmosphere), for the envelope integration and the output.

- **`ad`**: $`\log\rho`$ at the point; set by [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125) only when the model is stored or written for pulsation (`LSAVE`, `LPUMOD`). *Name:* A (atmosphere), D (density).
- **`afxion`**: the ionization fractions `FXION` from the equation of state, `(3)`: in [`EQSAHA`](eqsaha.f.md#eqsaha), `SAHAX(7)` and the singly and doubly ionized helium fractions `SAHEX1`, `SAHEX2`; set by `QATM` with `LSAVE` or `LPUMOD`. *Which species `FXION(1)` (`SAHAX(7)`) is, is not stated: hydrogen?*
- **`ao`**: the opacity $`\kappa`$, in $`\mathrm{cm^2\,g^{-1}}`$, not a logarithm (`O` from [`GETOPAC`](getopac.f.md#getopac)); set by `QATM` with `LSAVE` or `LPUMOD`.
- **`ap`**: $`\log P`$ at the point; set by [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125), [`SURFP`](surfp.f.md#surfp) and [`KCSURFP`](kcsurfp.f.md#kcsurfp); read by [`ENVINT`](envint.f.md#envint) and [`MASSLOSS`](massloss.f.md#massloss).
- **`at`**: $`\log T`$ at the point; set by `QATM`, the table routines and [`ALSURFP`](alsurfp.f.md#alsurfp); read by `ENVINT` and `MASSLOSS`.
- **`taul`**: $`\log\tau`$, the optical depth at the point (named `TAU` until the module); set by [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125).

## ATMSTRUCT_MOD

The structure of the atmosphere, point by point, set by [`ENVINT`](envint.f.md#envint) and read only by [`STITCH`](stitch.f.md#stitch) for the stitched output of the whole star.

- **`abetas`**: $`\beta = P_\mathrm{gas}/P`$ at each atmosphere point, `(JSON)`; set by [`ENVINT`](envint.f.md#envint).
- **`adels`**: the three temperature gradients at each point, `(3,JSON)`: $`\nabla_\mathrm{rad}`$, $`\nabla`$, $`\nabla_\mathrm{ad}`$; set by `ENVINT`. *Name:* A (atmosphere), DEL (gradient), S (plural).
- **`afxions`**: the three ionization fractions (as `afxion` in [`ATMPRT_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/atmprt_mod.f#L19-L31)) at each point, `(3,JSON)`; set by `ENVINT`.
- **`agam1`**: $`\Gamma_1`$ at each point, `(JSON)`; set by `ENVINT`.
- **`aqdt`**: $`Q_{\rho T}`$ at each point, `(JSON)`; set by `ENVINT`.
- **`atmocp`**: $`c_P`$ at each point, `(JSON)`; set by `ENVINT`.
- **`atmod`**: $`\log\rho`$ at each point, `(JSON)`; set by `ENVINT`.
- **`atmoo`**: the opacity $`\kappa`$ at each point, not a logarithm, `(JSON)`; set by `ENVINT`.
- **`atmop`**: $`\log P`$ at each point, `(JSON)`; set by `ENVINT`.
- **`atmor`**: the radial step from the previous atmosphere point, $`\Delta r = \Delta\tau/\overline{\rho\kappa}`$, in $`\mathrm{cm}`$, not a logarithm, `(JSON)` (the page calls it $`\log r`$; [`ENVINT`](envint.f.md#envint) stores `DELTR`, which [`STITCH`](stitch.f.md#stitch) adds to the envelope's top radius).
- **`atmot`**: $`\log T`$ at each point, `(JSON)`; set by `ENVINT`.
- **`numatm`**: the number of atmosphere points stored; set by `ENVINT`.

## CCOUT_MOD

One switch for the stitched stored-model output.

- **`lphhd`**: write the header of the stitched stored-model output; set to `LSTCH` by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500), turned off by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) after its first call.

## CCR_MOD

The table of the electron (Fermi–Dirac) equation of state used for partial degeneracy, read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) and used by [`EQRELV`](eqrelv.f.md#eqrelv).

- **`dtable`**: the Fermi table, five quantities at each of 43 density abscissae and 20 temperatures ($`\log T`$ from 5.0 in steps of 0.2), `(5,43,20)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) from unit `IFERMI`, interpolated by [`EQRELV`](eqrelv.f.md#eqrelv) (the first quantity enters the electron pressure). *Which five quantities, and in what units, is not stated.*
- **`dval`**: the 43 density abscissae, in the variable $`\log(\rho\,\mu_e^{-1}) - 1.5\log T`$ that `EQRELV` forms, `(43)`; read by `SETUPS`. *Name:* D (density), VAL (values).
- **`etat8`**: the electron degeneracy parameter $`\eta`$ at each abscissa of `dval`, `(43)`; read by `SETUPS`, interpolated by `EQRELV`.
- **`iden`**: maps a density bin of width 0.05 in `dval` to its table row, `(261)`; built by `SETUPS`, read by `EQRELV`. *Name:* I (index), DEN (density).

## CENT_MOD

The central conditions and the base of the surface convection zone of the last model written, set by [`WRTOUT`](wrtout.f.md#wrtout) for the neutrino-flux output of the [main program](main.f.md#file-level).

- **`czsurf_m`**: the mass of the surface convection zone, in $`M_\odot`$ (the star's mass when fully convective, 0 without one); set by [`WRTOUT`](wrtout.f.md#wrtout). *Name:* CZ (convection zone), SURF (surface), M (mass).
- **`czsurf_r`**: the radius of the base of the surface convection zone, in $`R_\odot`$ (0 when fully convective or without one); set by `WRTOUT`.
- **`dcenter`**: the central $`\log\rho`$; set by `WRTOUT`. *Name:* D (density), CENTER.
- **`pcenter`**: the central $`\log P`$; set by `WRTOUT`.
- **`tcenter`**: the central $`\log T`$; set by `WRTOUT`.

## CENV_MOD

The option to move the envelope's fitting point.

- **`lsenv0`**: move the envelope's fitting point to `senv0`; copied from the run's `LSENV0A` by the [main program](main.f.md#file-level), read by [`STARIN`](starin.f.md#starin).
- **`senv0`**: the requested fitting point, $`\log(m_\mathrm{fit}/M)`$; copied from `SENV0A` by the main program; `STARIN` makes it negative and at most $`-10^{-12}`$.

## COMP2_MOD

The envelope's helium, completing [`COMP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/comp_mod.f#L19-L34).

- **`y3env`**: the envelope's $`^3\mathrm{He}`$ mass fraction $`Y_3`$; set by [`STARIN`](starin.f.md#starin), read by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191) and [`CHECKC`](checkc.f.md#checkc).
- **`yenv`**: the envelope's $`^4\mathrm{He}`$ mass fraction, $`1 - X - Z - Y_3`$; set by `STARIN`, read by `PHYSIC` and `CHECKC`.

## COMP_MOD

The composition of the envelope and the star's total and envelope masses.

- **`amuenv`**: the envelope's inverse mean molecular weight per ion, $`\mu_\mathrm{ion}^{-1} = \sum_i X_i/A_i`$ over twelve species; set in [`STARIN`](starin.f.md#starin), corrected for the local $`X`$, $`Z`$ by its readers ([`MU`](https://github.com/yreclab/yrec/blob/9568e13/src/mu.f#L6-L50), [`EQSTAT2`](eqstat2.f.md#eqstat2), [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), [`CHECKC`](checkc.f.md#checkc)). *Name:* AMU (as in the equation of state), ENV.
- **`fxenv`**: the envelope's number fractions of the twelve species, $`(X_i/A_i)/\mathtt{amuenv}`$, `(12)`; set in `STARIN`, passed on by `EQSTAT2` to the Saha solver.
- **`senv`**: $`\log(m/M)`$ at the fitting point between the interior model and the envelope; set in `STARIN`, [`HPOINT`](hpoint.f.md#hpoint), [`MDOT`](mdot.f.md#mdot), [`GETNEWENV`](getnewenv.f.md#getnewenv) and [`CRRECT`](crrect.f.md#crrect), read by [`ENVINT`](envint.f.md#envint).
- **`stotal`**: $`\log M`$, in $`\mathrm{g}`$ (from `HSTOT`); set in `STARIN`, [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) and `MDOT`.
- **`xenv`**: the envelope's $`X`$; set by [`STARIN`](starin.f.md#starin) from `xnew`.
- **`xnew`**: the surface $`X`$ for which the surface opacity table was last made; set in `STARIN`, [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) and [`HPOINT`](hpoint.f.md#hpoint), read by [`CRRECT`](crrect.f.md#crrect) and [`WRTOUT`](wrtout.f.md#wrtout).
- **`zenv`**: the envelope's $`Z`$; set by `STARIN` from `znew`, may be reset by `RSCALE` and [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500).
- **`zenvm`**: the envelope's $`Z`$ other than the CNO-cycle elements (STARIN's comment); set in `STARIN`, read by [`MIXCZ`](https://github.com/yreclab/yrec/blob/9568e13/src/mixcz.f#L3-L248).
- **`znew`**: the surface $`Z`$ for which the surface opacity table was last made; set in `STARIN`, `RSCALE` and `HPOINT`.

## CONFAC_MOD

The factors that convert radius, mass, temperature and time between the code's units and those of Bahcall and Loeb ([1989](https://ui.adsabs.harvard.edu/abs/1990ApJ...360..267B), the code's year; published 1990, ApJ 360, 267) in the diffusion routines, set by [`MICRODIFF_SETUP`](https://github.com/yreclab/yrec/blob/9568e13/src/microdiff_setup.f#L4-L169) and [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330).

- **`con_mass`**: the mass conversion factor, $`10^{-2}\,\mathtt{con\_rad}^3`$, the inverse of the mass unit $`100\,\mathrm{g\,cm^{-3}} \times R_\odot^3`$; set by [`MICRODIFF_SETUP`](https://github.com/yreclab/yrec/blob/9568e13/src/microdiff_setup.f#L4-L169) and [`SETUP_GRSETT`](https://github.com/yreclab/yrec/blob/9568e13/src/setup_grsett.f#L2-L330). *Name:* CON (conversion), MASS.
- **`con_rad`**: the radius conversion factor, $`1/R_\odot`$ (Bahcall's value), in $`\mathrm{cm}^{-1}`$; set by the same two routines.
- **`con_temp`**: the temperature conversion factor, $`10^{-7}\,\mathrm{K}^{-1}`$ (the unit $`10^7\,\mathrm{K}`$); set by the same two routines.
- **`con_time`**: the time unit, $`2.7\times10^{13}\,\mathrm{yr}`$ in $`\mathrm{s}`$, which "includes factor of 2.2 from ln Lambda" (the Coulomb logarithm); set by the same two routines.

## CROSS_MOD

The factors by which the nuclear reaction rates are adjusted for user-changed cross sections, set by [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) and read by [`ENGEB`](engeb.f.md#engeb) and [`RATES`](https://github.com/yreclab/yrec/blob/9568e13/src/rates.f#L6-L677).

- **`fc12`**: the factor on the $`^{15}\mathrm{N}(\mathrm{p},\alpha){}^{12}\mathrm{C}`$ branch: 1, or with `LNEWNUC` the ratio of the user's $`S_0`$ to the reference; set in [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297).
- **`fo16`**: the factor on the $`^{15}\mathrm{N}(\mathrm{p},\gamma){}^{16}\mathrm{O}`$ branch, likewise; set in `REMAP`.
- **`qqs0ee`**: factors on the second-derivative terms ($`Q_4`$, $`Q_5`$) of the eight pp and CNO rates, proportional to $`S''/S`$ relative to the reference, `(8)`; 1 unless `LNEWNUC`; set in `REMAP`.
- **`qs0e`**: factors on the first-derivative terms ($`Q_2`$, $`Q_3`$) of the eight rates, proportional to $`S'/S`$, `(8)`; 1 unless `LNEWNUC`; set in `REMAP`. *Name:* Q, S0 (the S-factor at zero energy).

## CTOL_MOD

The fraction of the Henyey correction applied in the current iteration.

- **`fcorr`**: the fraction of the Henyey correction applied; set by the [main program](main.f.md#file-level) to $`|\mathtt{FCORR0}| - \mathtt{FCORRI}`$ at each model's start, raised by `FCORRI` per iteration up to 1 by [`CRRECT`](crrect.f.md#crrect), which scales the corrections by it. *Name:* F (fraction), CORR (correction).

## DEBHU_MOD

The inputs of the Debye–Hückel correction to the equation of state, read only by [`EQRELV`](eqrelv.f.md#eqrelv).

- **`cdh`**: the constant $`-\sqrt{\pi/(k\,m_H^3)}\,e^3/3`$ of the Debye–Hückel pressure, in cgs; set in [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* C (constant), DH (Debye–Hückel).
- **`dhnue`**: the charges of C, N, O, Ne, Na, Mg, Al, Si, P, S, Cl, Ar, Ca, Ti, Cr, Mn, Fe, Ni, `(18)`; set in `SETUPS`.
- **`xxdh`**: the local $`X`$, copied from the shell's composition before the equation of state is called by nine routines (such as [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191) and [`COEFFT`](coefft.f.md#coefft)).
- **`yydh`**: the local $`Y`$ ($`^3\mathrm{He} + {}^4\mathrm{He}`$), copied likewise.
- **`zdh`**: the local abundances of the 18 heavy elements (C = $`^{12}\mathrm{C} + {}^{13}\mathrm{C}`$, N = $`^{14}\mathrm{N} + {}^{15}\mathrm{N}`$, O = $`^{16}\mathrm{O} + {}^{18}\mathrm{O}`$ from `HCOMP`), `(18)`, copied likewise.
- **`zzdh`**: the local $`Z`$, copied likewise.

## DEUTER_MOD

The deuterium burning rates, the mass accreted in the step and the base of the surface convection zone.

- **`drate`**: the deuterium burning rate at each shell, `(JSON)`; set by [`DEUTRATE`](deutrate.f.md#deutrate) (zeroed in [`MIX`](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507)), read by [`DBURN`](dburn.f.md#dburn), where the deuterium abundance falls as $`\exp(-2\,\mathtt{drate}\,\Delta t)`$, and [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523). *Units not stated: $`\mathrm{s}^{-1}`$, with $`\Delta t`$ in $`\mathrm{s}`$?*
- **`drate0`**: the rate at the start of the step, `(JSON)`; copied from `drate` by `DEUTRATE` on the first iteration, remapped by [`HPOINT`](hpoint.f.md#hpoint).
- **`fmassacc`**: the mass accreted in the step (`DELM`), in $`\mathrm{g}`$; set by [`MDOT`](mdot.f.md#mdot), read by `DBURN`, [`DBURNM`](dburnm.f.md#dburnm) and [`LIBURN`](liburn.f.md#liburn). *Name:* F, MASS, ACC (accreted).
- **`jcz`**: the shell at the base of the surface convection zone (`JENV`); set by the [main program](main.f.md#file-level) and [`MASSLOSS`](massloss.f.md#massloss), read by `DEUTRATE` and [`ENGEB`](engeb.f.md#engeb). *Name:* J (shell index), CZ.

## DIFAD2_MOD

The advective and diffusive parts of the meridional circulation velocity at each shell, for the diffusion-plus-advection treatment of angular momentum (`LDIFAD`).

- **`vesa`**: the advective (signed) part, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc), read by [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285) (into `ecod3`) and [`CHECKJ`](checkj.f.md#checkj). *Units not stated: $`\mathrm{cm\,s^{-1}}`$, or a coefficient in $`\mathrm{cm^2\,s^{-1}}`$?* *Name:* VES (the circulation velocity, `VES` in `VCIRC`), A (advective).
- **`vesa0`**: `vesa` from the previous call, `(JSON)`; saved and read by `VCIRC` alone, which averages the two.
- **`vesd`**: the diffusive part, `(JSON)`; set by `VCIRC`, read by `ROTGRID` (into `ecod4`) and `CHECKJ`. *Units not stated: $`\mathrm{cm^2\,s^{-1}}`$?* *Name:* VES, D (diffusive).
- **`vesd0`**: `vesd` from the previous call, `(JSON)`; saved and read by `VCIRC` alone.

## DIFAD3_MOD

The Zahn-type factors of the diffusion-plus-advection treatment of angular momentum (`LDIFAD`), shared by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467), [`VCIRC`](vcirc.f.md#vcirc) and [`DADCOEFT`](dadcoeft.f.md#dadcoeft); all are arrays `(JSON)`.

- **`dgsf`**: $`r\,|v_\mathrm{GSF}|`$, the radius times the Goldreich–Schubert–Fricke velocity, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc), read nowhere. *Name:* D (diffusion), GSF.
- **`dss`**: $`r\,|v_\mathrm{SS}|`$, the radius times the secular-shear velocity, `(JSON)`; set by `VCIRC`, read nowhere. *Name:* D, SS (secular shear).
- **`ecod5`**: a coefficient read by [`DADCOEFT`](dadcoeft.f.md#dadcoeft) in its band matrix, `(JSON)`; set by no routine, so it keeps its initial value. *What it holds is not stated.*
- **`ecod6`**: likewise, `(JSON)`; read by `DADCOEFT`, set by no routine. *What it holds is not stated.*
- **`egsf`**: the Goldreich–Schubert–Fricke term added to `ecod4` in `DADCOEFT` (rescaled in place there), `(JSON)`; set by no routine. *Units not stated.*
- **`ess`**: the secular-shear term added to `ecod4` in `DADCOEFT` (rescaled in place there), `(JSON)`; set by no routine. *Units not stated.*
- **`ev0`**: a factor of the circulation velocity read by `DADCOEFT`, `(JSON)`; set by no routine (the counterpart of `fv0`). *What it holds is not stated.*
- **`ev1a`**: likewise, the counterpart of `fv1a`, `(JSON)`; read by `DADCOEFT`, set by no routine. *What it holds is not stated.*
- **`ev1b`**: likewise, the counterpart of `fv1b`, `(JSON)`; read by `DADCOEFT`, set by no routine. *What it holds is not stated.*
- **`ev2a`**: likewise, the counterpart of `fv2a`, `(JSON)`; read by `DADCOEFT`, set by no routine. *What it holds is not stated.*
- **`ev2b`**: likewise, the counterpart of `fv2b`, `(JSON)`; read by `DADCOEFT`, set by no routine. *What it holds is not stated.*
- **`facd2`**: a factor set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467), from which `VCIRC` forms `vesd2`, `(JSON)`. *What it holds is not stated.*
- **`facd3`**: likewise, the factor of `vesd3`, `(JSON)`; set by `SETUPV`. *What it holds is not stated.*
- **`fgeom`**: a geometric factor by which `DADCOEFT` multiplies `ecod3` and `ecod4`, `(JSON)`; set by no routine. *What it holds is not stated.*
- **`fv0`**: a factor of the circulation velocity, `(JSON)`; set by `SETUPV`, rescaled by `VCIRC`. *What it holds is not stated.*
- **`fv1a`**: `FES1`/`fv0`, `(JSON)`; set by `SETUPV`, read nowhere. *What it holds is not stated.*
- **`fv1b`**: `FES2`/`fv0`, `(JSON)`; set by `SETUPV`, read nowhere. *What it holds is not stated.*
- **`fv2a`**: a factor set by `SETUPV`, `(JSON)`, read nowhere. *What it holds is not stated.*
- **`fv2b`**: a factor set by `SETUPV` (with the `FACT7` term added), `(JSON)`, read nowhere. *What it holds is not stated.*
- **`vesd2`**: `0.2*facd2*WM`, rescaled by the $`\mu`$-gradient factor, `(JSON)`; set by `VCIRC`, read nowhere. *What it holds is not stated.*
- **`vesd3`**: `0.2*facd3*WM`, rescaled likewise, `(JSON)`; set by `VCIRC`, read nowhere. *What it holds is not stated.*

## DIFAD_MOD

The advective and diffusive coefficients of angular-momentum transport on the even grid, used with `LDIFAD`.

- **`ecod3`**: the advective coefficient, `(JSON)`; interpolated from `vesa` by [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285), recomputed by [`DADCOEFT`](dadcoeft.f.md#dadcoeft), read by [`DCOEFT`](dcoeft.f.md#dcoeft) and [`CHECKJ`](checkj.f.md#checkj). *Units not stated.*
- **`ecod4`**: the diffusive coefficient, with the composition diffusion coefficient added, `(JSON)`; set by `ROTGRID`, recomputed by `DADCOEFT`. *Units not stated: $`\mathrm{cm^2\,s^{-1}}`$?*

## DIMENSIONS_MOD

The one structural array dimension shared by the whole code.

- **`json`**: the maximum number of shells in a model, 5000 (a `PARAMETER`, used by 144 files).

## DISK_MOD

The star's age, which the rotation routines compare with the disk-locking time.

- **`sage`**: the total age `DAGE`, in $`\mathrm{Gyr}`$; stored by the [main program](main.f.md#file-level) after each model, read by [`GETW`](getw.f.md#getw), [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532), [`SOLID`](solid.f.md#solid) and [`MDOT`](mdot.f.md#mdot).

## DPMIX_MOD

The extent of the overshoot region below a convection zone and the index of the shell being computed, read only by [`TPGRAD`](tpgrad.f.md#tpgrad).

- **`iov1`**: the first shell of the overshoot region (−1 when there is none); set by [`OVERSH`](oversh.f.md#oversh). *Name:* I (index), OV (overshoot), 1 (first).
- **`iov2`**: the last shell of the overshoot region; set by `OVERSH`.
- **`iovim`**: the shell for which the gradient is wanted; set just before the call by [`COEFFT`](coefft.f.md#coefft), [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) and [`STARIN`](starin.f.md#starin); with `LADOV`, `TPGRAD` takes $`\nabla = \nabla_\mathrm{ad}`$ when `iov1` $`\le`$ `iovim` $`\le`$ `iov2`.

## DWMAX_MOD

The critical rotation gradient for the shear instability at each shell, and its value at the start of the step.

- **`qwrmax`**: the critical $`d\Omega/d\ln r`$ for the shear instability (Endal and Sofia [1978](https://ui.adsabs.harvard.edu/abs/1978ApJ...220..279E)), $`2\sqrt{(\rho/P)(\nabla_\mathrm{ad}-\nabla)\,g^2}`$, in $`\mathrm{s}^{-1}`$, at the interface between shells `IM-1` and `IM`; 0 where both shells are convective or the root is not real; `(JSON)`. Set by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191), read only by [`HPOINT`](hpoint.f.md#hpoint) to copy it.
- **`qwrmx0`**: the start-of-step copy of `qwrmax`, `(JSON)`; made by [`HPOINT`](hpoint.f.md#hpoint), read nowhere. *Name:* `QWRMAX` shortened to six characters, 0 for the start of the step.

## EEEOS06_MOD

Workspace of the OPAL 2006 equation-of-state interpolation: the table values of the quantity being interpolated, and the $`X`$ values of the tables.

- **`epl`**: for each $`X`$ index, the table values of the quantity being interpolated (`XZ(MIDX,IV,IT,IR)` of `AEOS06_MOD`), `(MX,NT,NR)`; copied for each variable `IV` and read in the interpolation by [`ESAC06`](esac06.f.md#esac06).
- **`mx`**: the number of $`X`$ values of the tables, 5; a `PRIVATE` parameter, as in `AEOS06_MOD`.
- **`nr`**: the number of densities of the tables, 169; a `PRIVATE` parameter.
- **`nt`**: the number of temperatures of the tables, 197; a `PRIVATE` parameter.
- **`xx`**: the $`X`$ values of the five tables, `(MX)`, a copy of `XA` made by [`SETEOS06`](esac06.f.md#seteos06); read by [`ESAC06`](esac06.f.md#esac06) and [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163).

## EGRIDDER_MOD

The coefficients of the higher-derivative terms of the diffusion-plus-advection treatment of angular momentum (`LDIFAD`).

- **`eqqcod`**: `qqcod` times $`\Omega`$ (`WM`) at each shell, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc), read by [`DADCOEFT`](dadcoeft.f.md#dadcoeft) as the coefficients of its $`d^2\Omega/dr^2`$ rows.
- **`eqqqcod`**: the coefficients of the $`d^3\Omega/dr^3`$ rows of [`DADCOEFT`](dadcoeft.f.md#dadcoeft), `(JSON)`; read there but set by no routine. *Should `VCIRC` fill it from `qqqcod`, as it fills `eqqcod` from `qqcod`?*
- **`qqcod`**: $`\tfrac23\,r^4/(G\,m)`$ at each interface (`CC23*RM**4/CG/HS3`, cgs), `(JSON)`; set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467), turned into `eqqcod` by [`VCIRC`](vcirc.f.md#vcirc).
- **`qqqcod`**: $`P r^2/(\rho\,G\,m\,\nabla)`$ at each shell, the temperature scale height $`H_p/\nabla`$ ($`\mathrm{cm}`$; the code's `HTM`, `HTP`), `(JSON)`; set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467), read nowhere.

## EGRID_MOD

The evenly spaced grid on which angular momentum transport and rotational mixing are solved, all set by [`GETGRID`](getgrid.f.md#getgrid).

- **`chi`**: the grid variable $`\chi = \log m/\Delta_m + L/\Delta_L - \log P/\Delta_P`$ at each shell of the region (dimensionless; the $`\Delta`$s are the mesh tolerances `HPTTOL`), `(JSON)`.
- **`dchi`**: the spacing of the even points in $`\chi`$, $`(\chi_\mathrm{last}-\chi_1)/(\mathtt{NTOT}-1)`$. *Name:* $`\Delta\chi`$.
- **`echi`**: $`\chi`$ at the even points, from `CHI(1)` in steps of `dchi`, `(JSON)`. *Name:* E for the even grid.
- **`es1`**: the mass $`m`$ ($`\mathrm{g}`$) at the even points, interpolated in $`\log m`$ by [`OSPLIN`](https://github.com/yreclab/yrec/blob/9568e13/src/osplin.f#L12-L50), `(JSON)`. *Name:* E for the even grid, `HS1` the mass in $`\mathrm{g}`$.
- **`ntot`**: the number of even points (`INTEGER*4`): the number of shells in the region, but at least 3.

## ENTROP_MOD

The rates of change of the structure variables over the last step, for a better first guess of the next model (`LNEWS`).

- **`hll0`**: the relative change of $`L`$ over the last step, $`2(L-L_\mathrm{old})/(L+L_\mathrm{old})`$, per second, `(JSON)`; set by the [main program](main.f.md#file-level), interpolated by [`HPOINT`](hpoint.f.md#hpoint) when the grid changes.
- **`hpp0`**: the change of $`\log P`$ over the last step divided by the step `DELTS` ($`\mathrm{s}^{-1}`$), `(JSON)`; set by the [main program](main.f.md#file-level), interpolated by [`HPOINT`](hpoint.f.md#hpoint).
- **`hrr0`**: the change of $`\log r`$ per second over the last step, `(JSON)`; set by the [main program](main.f.md#file-level), interpolated by [`HPOINT`](hpoint.f.md#hpoint).
- **`htt0`**: the change of $`\log T`$ over the last step divided by `DELTS` ($`\mathrm{s}^{-1}`$), `(JSON)`; set by the [main program](main.f.md#file-level), interpolated by [`HPOINT`](hpoint.f.md#hpoint). The comments call these four "entropy terms," but they are time derivatives of the structure.

## ENVPRT_MOD

The state at the current point of the envelope integration, set by [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) at each call and stored by [`ENVINT`](envint.f.md#envint).

- **`ebeta`**: $`\beta`$, the ratio of gas to total pressure. *Name:* E for envelope, BETA.
- **`ed`**: $`\log\rho`$. *Name:* E for envelope, D for density.
- **`edel`**: the temperature gradients `(3)`: $`\nabla_\mathrm{rad}`$, $`\nabla_\mathrm{ad}`$, $`\nabla`$ (`DELR`, `DELA`, `DEL`).
- **`efxion`**: the ionization fractions `(3)` from the equation of state ($`\mathrm{H}^+`$, $`\mathrm{He}^+`$, $`\mathrm{He}^{++}`$, as [`EQSAHA`](eqsaha.f.md#eqsaha) orders them).
- **`eo`**: the opacity $`\kappa`$ ($`\mathrm{cm^2\,g^{-1}}`$, not a logarithm); set only when `QENV` saves the point (`LSAVE` or `LPUMOD`).
- **`ep`**: $`\log P`$.
- **`er`**: $`\log r`$.
- **`es`**: $`\log(m/M)`$, the mass coordinate relative to the star's mass (`SL - STOTAL`).
- **`et`**: $`\log T`$.
- **`evel`**: the convective velocity ($`\mathrm{cm\,s^{-1}}`$; 0 where radiative).

## ENVSTRUCT_MOD

The run of the envelope's structure, point by point, stored by [`ENVINT`](envint.f.md#envint) (point 1 at the bottom after it reverses the order) and shifted by [`GETNEWENV`](getnewenv.f.md#getnewenv) and [`STARIN`](starin.f.md#starin) when the fitting point moves.

- **`ebetas`**: $`\beta`$ at each stored point, `(JSON)`. *Name:* `EBETA` stored.
- **`edels`**: the gradients $`\nabla_\mathrm{rad}`$, $`\nabla_\mathrm{ad}`$, $`\nabla`$ at each point, `(3,JSON)`.
- **`efxions`**: the ionization fractions ($`\mathrm{H}^+`$, $`\mathrm{He}^+`$, $`\mathrm{He}^{++}`$) at each point, `(3,JSON)`.
- **`egam1`**: the adiabatic exponent $`\Gamma_1`$ at each point, `(JSON)`.
- **`envd`**: $`\log\rho`$ at each point, `(JSON)`.
- **`envl`**: the luminosity $`L/L_\odot`$ at each point (not a logarithm; the same value throughout the envelope), `(JSON)`.
- **`envo`**: the opacity $`\kappa`$ ($`\mathrm{cm^2\,g^{-1}}`$, not a logarithm) at each point, `(JSON)`.
- **`envp`**: $`\log P`$ at each point, `(JSON)`.
- **`envr`**: $`\log r`$ at each point, `(JSON)`.
- **`envs`**: $`\log(m/M)`$ at each point, `(JSON)`.
- **`envt`**: $`\log T`$ at each point, `(JSON)`.
- **`envx`**: $`X`$ at each point, `(JSON)`.
- **`envz`**: $`Z`$ at each point, `(JSON)`.
- **`eqcp`**: $`c_P`$ ($`\mathrm{erg\,g^{-1}\,K^{-1}}`$) at each point, `(JSON)`. *Name:* E for envelope, `QCP`.
- **`eqdt`**: $`Q_{\rho T} = (\partial\ln\rho/\partial\ln T)_P`$ at each point, `(JSON)`. *Name:* E for envelope, `QDT`.
- **`evels`**: the convective velocity ($`\mathrm{cm\,s^{-1}}`$) at each point, `(JSON)`.
- **`lcenv`**: whether each point is convective (`EVEL` > 0), `LOGICAL*4`, `(JSON)`. *Name:* L for logical, C for convective, ENV.
- **`numenv`**: the number of stored points (`INTEGER*4`).

## EOS06MISC_MOD

Results and workspace of the OPAL 2006 equation-of-state interpolation: the interpolated quantities, the grid indices of the current point, the tables' compositions, the order of the quantities and the extent of each table row.

- **`eos`**: the ten interpolated quantities `(MV)`: $`P`$, $`E`$, $`S`$, $`\partial E/\partial\rho|_T`$, $`c_V`$, $`\partial\ln P/\partial\ln\rho`$, $`\partial\ln P/\partial\ln T`$, $`\Gamma_1`$, $`\Gamma_2/(\Gamma_2-1)`$, $`\Gamma_3-1`$; set by [`ESAC06`](esac06.f.md#esac06) and corrected for radiation by [`RADSUB06`](https://github.com/yreclab/yrec/blob/9568e13/src/radsub06.f#L7-L117).
- **`esact`**: one quantity interpolated in $`T_6`$ and $`\rho`$ by [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06), before `ESAC06` scales it into `eos`.
- **`h`**: workspace `(4)` of [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06): the quadratics in $`\rho`$ at fixed $`T`$.
- **`index`**: the order in which the quantities are stored, `(10)`, initially 1 to 10 (`INTEGER*4`).
- **`ip`**: the number of temperature points used in the interpolation (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06).
- **`iq`**: the number of density points used in the interpolation (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06).
- **`iri`**: the inverse of `index`, `(10)` (`INTEGER*4`); set by [`SETEOS06`](esac06.f.md#seteos06).
- **`k1`**: the first of the four temperature indices around the point (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06), read by [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06) and [`EQBOUND06`](eqbound06.f.md#eqbound06).
- **`k2`**: the second of the four temperature indices around the point (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06), read by [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06) and [`EQBOUND06`](eqbound06.f.md#eqbound06).
- **`k3`**: the third of the four temperature indices around the point (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06), read by [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06) and [`EQBOUND06`](eqbound06.f.md#eqbound06).
- **`k4`**: the fourth of the four temperature indices around the point (`INTEGER*4`); set by [`ESAC06`](esac06.f.md#esac06), read by [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06) and [`EQBOUND06`](eqbound06.f.md#eqbound06).
- **`l1`**: the first of the four density indices around the point (`INTEGER*4` despite the initial letter); set by [`ESAC06`](esac06.f.md#esac06), read by `T6RINTEOS06` and `EQBOUND06`.
- **`l2`**: the second of the four density indices around the point (`INTEGER*4` despite the initial letter); set by [`ESAC06`](esac06.f.md#esac06), read by `T6RINTEOS06` and `EQBOUND06`.
- **`l3`**: the third of the four density indices around the point (`INTEGER*4` despite the initial letter); set by [`ESAC06`](esac06.f.md#esac06), read by `T6RINTEOS06` and `EQBOUND06`.
- **`l4`**: the fourth of the four density indices around the point (`INTEGER*4` despite the initial letter); set by [`ESAC06`](esac06.f.md#esac06), read by `T6RINTEOS06` and `EQBOUND06`.
- **`mv`**: the number of interpolated quantities, 10; a `PRIVATE` parameter.
- **`mx`**: the number of $`X`$ values of the tables, 5; a `PRIVATE` parameter.
- **`nr`**: the number of densities of the tables, 169; a `PRIVATE` parameter.
- **`nra`**: for each temperature, the number of densities in the tables (the tables are not rectangular), `(NT)`, initialized in the module (`INTEGER*4`).
- **`nt`**: the number of temperatures of the tables, 197; a `PRIVATE` parameter.
- **`nta`**: for each density, the number of temperatures in the tables, `(NR)`, initialized in the module (`INTEGER*4`).
- **`q`**: workspace `(4)` of [`T6RINTEOS06`](t6rinteos06.f.md#t6rinteos06): the quadratics in $`T`$.
- **`xxh`**: set and read nowhere.
- **`zz`**: the $`Z`$ of each table, `(MX)`, read from the table headers by [`READCOEOS06`](https://github.com/yreclab/yrec/blob/9568e13/src/readcoeos06.f#L7-L163).

## ERRMOM_MOD

The relative tolerance of the iteration for the moment of inertia and the surface rotation rate.

- **`toleri`**: the relative tolerance to which [`SOLID`](solid.f.md#solid) matches the convection zone's angular momentum (at most 20 tries); [`CHECKJ`](checkj.f.md#checkj) relaxes it to at least `DJOK`/100 around its call to `GETROT` and then restores it. Its first value is $`10^{-12}`$. *Name:* TOLER for tolerance.

## FAC_MOD

The range of valid gravities at each temperature of the two surface-pressure tables, and the interpolation indices of the last lookup.

- **`imin`**: for each temperature of the surface-pressure table, the lowest gravity index with a valid pressure, `(NT)` (`INTEGER*4`); set by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396), read by [`SURFP`](surfp.f.md#surfp).
- **`imin2`**: the same for the 76-temperature (Kurucz/Castelli) table, `(NTC)`; set by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396), read by [`KCSURFP`](kcsurfp.f.md#kcsurfp).
- **`iminmax`**: for each temperature, the highest gravity index with a valid pressure, `(NT)`; set by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396), read by [`SURFP`](surfp.f.md#surfp).
- **`iminmax2`**: the same for the 76-temperature table, `(NTC)`; set by `SETUPS`, read by [`KCSURFP`](kcsurfp.f.md#kcsurfp).
- **`jp`**: the temperature index of the last interpolation (`INTEGER*4`); set by [`SURFP`](surfp.f.md#surfp) and [`KCSURFP`](kcsurfp.f.md#kcsurfp), read nowhere.
- **`kp`**: the four gravity indices of the last interpolation, `(4)`; set by `SURFP` and `KCSURFP`, read nowhere.
- **`nt`**: the number of temperatures of the surface-pressure table, 57; a `PRIVATE` parameter.
- **`ntc`**: the number of temperatures of the Kurucz/Castelli surface-pressure table, 76; a `PRIVATE` parameter.

## FLUXES_MOD

The solar neutrino fluxes, per gram at the current shell and summed over the star, and the capture rates for the chlorine and gallium experiments.

- **`clsnu`**: the capture rate for the $`^{37}\mathrm{Cl}`$ experiment, in $`\mathrm{SNU}`$, $`\sum_i f_i\Phi_i`$ over the first eight fluxes; set by [`WRTOUT`](wrtout.f.md#wrtout). *Name:* Cl, SNU.
- **`flux`**: the neutrino fluxes at the Earth of the ten reactions (pp, pep, hep, $`^7\mathrm{Be}`$, $`^8\mathrm{B}`$, $`^{13}\mathrm{N}`$, $`^{15}\mathrm{O}`$, $`^{17}\mathrm{F}`$, and the fictional He3+He3 and He3+He4 fluxes) produced per gram at one shell, `(10)`; set by [`ENGEB`](engeb.f.md#engeb). *Units: ENGEB's comment writes "CM^-2 SEC^-2 PER GM"; is it $`\mathrm{cm^{-2}\,s^{-1}}`$ per gram?*
- **`fluxtot`**: the fluxes summed over the shells, weighted by the shell masses, `(10)`; built by [`COEFFT`](coefft.f.md#coefft) (with `LSNU`) and the [main program](main.f.md#file-level), written and zeroed by [`WRTOUT`](wrtout.f.md#wrtout).
- **`gasnu`**: the capture rate for the $`^{71}\mathrm{Ga}`$ experiments, in $`\mathrm{SNU}`$; set by [`WRTOUT`](wrtout.f.md#wrtout). *Name:* Ga, SNU.

## GALOT06_MOD

The grids of the low-temperature opacities of Ferguson et al. (2005) (ALEX06 in the code), fixed initial values moved from `READALEX06`.

- **`numd`**: the number of $`\log R`$ values ($`R = \rho/T_6^3`$), 19; a `PRIVATE` parameter.
- **`numt`**: the number of $`\log T`$ values, 85; a `PRIVATE` parameter.
- **`numx`**: the number of $`X`$ values, 9; a `PRIVATE` parameter.
- **`numz`**: the number of $`Z`$ values, 16; a `PRIVATE` parameter.
- **`r0gr06`**: the $`\log R`$ grid, −8 to 1 in steps of 0.5, `(NUMD)`. *Name:* R grid, 06 for the 2006 tables.
- **`tgr06`**: the $`\log T`$ grid, 2.70 to 4.50, `(NUMT)`; read by [`GETALEX06`](getalex06.f.md#getalex06) and checked against the tables by [`READALEX06`](https://github.com/yreclab/yrec/blob/9568e13/src/readalex06.f#L18-L141). *Name:* T grid, 06.
- **`xxg06`**: the nine $`X`$ values, 0 to 1, `(NUMX)`; read by [`ALEX06TAB`](alex06tab.f.md#alex06tab).
- **`zzg06`**: the sixteen $`Z`$ values, 0 to 0.10, `(NUMZ)`; read by [`ALEX06TAB`](alex06tab.f.md#alex06tab).

## GRAVEZ_MOD

The metals ($`Z`$) on the equally spaced radial grid of the older settling routine [`GRSETT`](grsett.f.md#grsett), with their diffusion coefficients, used with `LDIFZ`; the grid's radii are in Bahcall–Loeb units.

- **`ecod1z`**: the settling coefficient of the metals at the grid points, `(JSON)`; set by [`MODEL_TO_EQUAL`](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L3-L275), read by [`LAX_WENDROF1`](lax_wendrof1.f.md#lax_wendrof1). *Units not stated: Bahcall–Loeb units, as the grid?* *Name:* E for the equally spaced grid, `COD1Z`.
- **`ecod1z_h`**: the settling coefficient at the midpoints, `(JSON)`; set by `MODEL_TO_EQUAL`, updated by [`GRSETT`](grsett.f.md#grsett) with the half-step abundances, read by [`LAX_WENDROF2`](lax_wendrof2.f.md#lax_wendrof2). *Name:* _H for the midpoints.
- **`ecod2z_h`**: the diffusion coefficient of the metals at the midpoints, `(JSON)`; set by `MODEL_TO_EQUAL`, read nowhere (the metals get only the settling term).
- **`eqcod1z_h`**: the abundance-dependent part of the settling coefficient at the midpoints, `(JSON)`; set by `MODEL_TO_EQUAL`, read by `GRSETT`.
- **`eqcod2z_h`**: the abundance-dependent part of the diffusion coefficient at the midpoints, `(JSON)`; set by `MODEL_TO_EQUAL`, read nowhere.
- **`ez`**: $`Z`$ at the grid points, `(JSON)`: set by [`MODEL_TO_EQUAL`](https://github.com/yreclab/yrec/blob/9568e13/src/model_to_equal.f#L3-L275), advanced by `LAX_WENDROF2`, turned into the change over the step by `GRSETT`.
- **`ez_h`**: $`Z`$ at the midpoints, `(JSON)`; set by `MODEL_TO_EQUAL` and [`LAX_WENDROF1`](lax_wendrof1.f.md#lax_wendrof1) (the half step), read by `GRSETT`.

## INTPAR_MOD

The settings of the Bulirsch–Stoer integration of the atmosphere and envelope, all in the `PHYSICS` namelist read by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500).

- **`imax`**: the largest number of step subdivisions [`BSSTEP`](bsstep.f.md#bsstep) tries (`INTEGER*4`, default 11). *In pyrec's YAML:* `atmosphere: integration_max_subdivisions`.
- **`nuse`**: the number of points in `BSSTEP`'s extrapolation to zero step, passed to [`RATEXT`](https://github.com/yreclab/yrec/blob/9568e13/src/ratext.f#L4-L56) (`INTEGER*4`, default 7). *In pyrec's YAML:* `atmosphere: integration_extrapolation_points`.
- **`stolr0`**: the relative tolerance of the integration (default 1.0D-3); [`ENVINT`](envint.f.md#envint) uses it as is for the atmosphere and scales it by $`|`$`SENV`$`|`$ for the envelope. *In pyrec's YAML:* `atmosphere: integration_tolerance`.

## INTVAR_MOD

The structure variables at the interfaces between shells, for the rotation routines, all set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) by four-point Lagrangian interpolation in radius.

- **`alm`**: the luminosity $`L`$ ($`\mathrm{erg\,s^{-1}}`$, not a logarithm) at each interface, `(JSON)`; read also by [`VCIRC`](vcirc.f.md#vcirc).
- **`delami`**: $`\nabla_\mathrm{ad}`$ at each interface (from `DELAM`), `(JSON)`.
- **`delmi`**: $`\nabla_\mathrm{rad}`$ at each interface (from `DELRM`), `(JSON)`.
- **`dm`**: the density $`\rho`$ ($`\mathrm{g\,cm^{-3}}`$, not a logarithm) at each interface, `(JSON)`; read also by [`GETFC`](getfc.f.md#getfc).
- **`epsilm`**: the energy generation rate $`\epsilon`$ (from `ESUMM`, $`\mathrm{erg\,g^{-1}\,s^{-1}}`$) at each interface, `(JSON)`.
- **`hgm`**: the gravity $`g`$ ($`\mathrm{cm\,s^{-2}}`$) at each interface, `(JSON)`; read also by `VCIRC`. *Name:* `HG` at the midpoint.
- **`hs3`**: the mass $`m`$ ($`\mathrm{g}`$) at each interface, `(JSON)`.
- **`pm`**: the pressure $`P`$ (not a logarithm) at each interface, `(JSON)`.
- **`qdtmi`**: $`Q_{\rho T} = (\partial\ln\rho/\partial\ln T)_P`$ at each interface (from `QDTM`), `(JSON)`.
- **`rm`**: the radius $`r`$ ($`\mathrm{cm}`$) of the interface between shells `I-1` and `I`, the mean of their radii, `(JSON)`; read also by `VCIRC`, `GETFC` and [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532). *Name:* R at the midpoint.
- **`tm`**: the temperature $`T`$ ($`\mathrm{K}`$, not a logarithm) at each interface, `(JSON)`.

## LABEL_MOD

The envelope's $`X`$ and $`Z`$ of the current run, used to label the output.

- **`xenv0`**: the envelope's $`X`$ for run `NK`, from the namelist array `XENV0A`, set by the [main program](main.f.md#file-level) and by [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432) when the run rescales the composition; written in the output headers (initial value 0.7D0, overwritten before use).
- **`zenv0`**: the envelope's $`Z`$ for run `NK`, from `ZENV0A`, set as `xenv0`; written in the output headers (initial value 0.02D0, overwritten before use).

## LIOV_MOD

The overshoot distance below the surface convection zone at the start and end of the step, for light-element burning with overshoot.

- **`pscal0`**: `pscal1` at the start of the step; set by the [main program](main.f.md#file-level) at the start of a run and copied from `pscal1` by [`GETW`](getw.f.md#getw) and [`BURSMIX`](bursmix.f.md#bursmix). *Name:* P SCALe (height), 0 for the start of the step.
- **`pscal1`**: the overshoot distance at the end of the step, $`\alpha_e`$ times $`H_p`$ at the base of the convection zone ($`\mathrm{cm}`$), with `LOVSTE` and a convective surface, 0 otherwise; set by [`GETW`](getw.f.md#getw) and the main program, read by [`LIBURN`](liburn.f.md#liburn) and [`LIBURN2`](liburn2.f.md#liburn2). *Name:* P SCALe, 1 for the end of the step.

## LLOT95A_MOD

All the OPAL95 opacity tables as read, with their grids in $`\log T`$, $`\log R`$, $`X`$ and $`Z`$.

- **`cappa2`**: $`\log\kappa`$ of every table, `(NUMXZ,NUMT,NUMD)`; read by [`LL95TBL`](ll95tbl.f.md#ll95tbl) (missing entries 9.999), interpolated by [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126), [`OP954D`](https://github.com/yreclab/yrec/blob/9568e13/src/op954d.f#L6-L114) and [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* kappa.
- **`numd`**: the number of $`\log R`$ values ($`R = \rho/T_6^3`$), 19; a `PRIVATE` parameter.
- **`numt`**: the number of $`\log T`$ values, 70; a `PRIVATE` parameter.
- **`numx`**: the number of $`X`$ values, 10; a `PRIVATE` parameter.
- **`numxm`**: the number of $`X`$ tables for each $`Z`$, `(NUMZ)` (10, but 9, 9, 8 for $`Z`$ = 0.06, 0.08, 0.1), initialized in the module; read nowhere.
- **`numxz`**: the number of tables, 126; a `PRIVATE` parameter.
- **`numz`**: the number of $`Z`$ values, 13; a `PRIVATE` parameter.
- **`nz`**: the offset of each $`Z`$'s tables in `cappa2`'s first index, `(NUMZ)` (0, 10, … , 118), initialized in the module.
- **`r0gr`**: the $`\log R`$ grid, `(NUMD)`; read from the tables by [`LL95TBL`](ll95tbl.f.md#ll95tbl). *Name:* R grid.
- **`tgr`**: the $`\log T`$ grid, `(NUMT)`; read from the tables by `LL95TBL`. *Name:* T grid.
- **`xxg`**: the $`X`$ values of the tables, 0 to 1, `(NUMX)`, initialized in the module.
- **`zzg`**: the $`Z`$ values of the tables, 0 to 0.10, `(NUMZ)`, initialized in the module.

## LLOT95E_MOD

The OPAL95 opacity table interpolated to the surface composition (one $`X`$ and $`Z`$), and that $`X`$.

- **`cappae`**: $`\log\kappa`$ on the ($`\log T`$, $`\log R`$) grid at $`X`$ = `xop95` and $`Z`$ = `ZTAB`, `(NUMT,NUMD)`; set by [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), read by [`OP952D`](https://github.com/yreclab/yrec/blob/9568e13/src/op952d.f#L6-L76).
- **`numd`**: the number of $`\log R`$ values, 19; a `PRIVATE` parameter.
- **`numt`**: the number of $`\log T`$ values, 70; a `PRIVATE` parameter.
- **`xop95`**: the $`X`$ of `cappae`; set by [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), read by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* X of the OPAL95 table (formerly `XTAB`).

## LLOT95_MOD

The OPAL95 opacity tables interpolated to the current surface $`Z`$, one for each $`X`$, and that $`Z`$.

- **`cappa`**: $`\log\kappa`$ on the ($`X`$, $`\log T`$, $`\log R`$) grid at $`Z`$ = `ztab`, `(NUMX,NUMT,NUMD)`; set by [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126), read by [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), [`OP953D`](https://github.com/yreclab/yrec/blob/9568e13/src/op953d.f#L6-L89) and [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* kappa.
- **`numd`**: the number of $`\log R`$ values, 19; a `PRIVATE` parameter.
- **`numt`**: the number of $`\log T`$ values, 70; a `PRIVATE` parameter.
- **`numx`**: the number of $`X`$ values, 10; a `PRIVATE` parameter.
- **`ztab`**: the $`Z`$ of `cappa`; set by [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126), read by [`GETOPAL95`](getopal95.f.md#getopal95).

## MASSCHG2_MOD

The quantities of the (experimental) thermal response of the convective envelope to accretion.

- **`dlogp`**: the change of $`\log P`$ that [`MDOT`](mdot.f.md#mdot) derives from `scen` and applies to the envelope; read also by [`COEFFT`](coefft.f.md#coefft). Zero in practice, since `scen` = 0.
- **`dlogt`**: the change of $`\log T`$, set and read as `dlogp`; zero in practice.
- **`sacc`**: $`(\mathcal R/\mu)(\tfrac32\ln T - \ln\rho)`$ ($`\mathrm{erg\,g^{-1}\,K^{-1}}`$, an entropy per gram) at the base of the envelope; set by [`MASSLOSS`](massloss.f.md#massloss), read nowhere.
- **`scen`**: the same quantity mass-averaged over the convective envelope; computed by [`MASSLOSS`](massloss.f.md#massloss) and then set to 0, read by [`MDOT`](mdot.f.md#mdot).
- **`smass0`**: the total mass $`M/M_\odot`$ after the step's mass change; set by [`MDOT`](mdot.f.md#mdot), read nowhere.

## MDPHY_MOD

Physical quantities at each shell at an intermediate time of the step (weight `FX` between the old and new model), set by [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) for the rotational-mixing and angular-momentum loop.

- **`amum`**: the mean molecular weight $`\mu`$, `(JSON)`; set by `MIDMOD`, [`CHECKC`](checkc.f.md#checkc) and [`GETW`](getw.f.md#getw), read by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) and [`VCIRC`](vcirc.f.md#vcirc).
- **`cpm`**: $`c_P`$ ($`\mathrm{erg\,g^{-1}\,K^{-1}}`$), `(JSON)`.
- **`delam`**: $`\nabla_\mathrm{ad}`$, `(JSON)`; read also by [`LIBURN`](liburn.f.md#liburn) and [`LIBURN2`](liburn2.f.md#liburn2).
- **`delm`**: $`\nabla`$, `(JSON)`; read also by [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251).
- **`delrm`**: $`\nabla_\mathrm{rad}`$, `(JSON)`; read also by `LIBURN` and `LIBURN2`.
- **`epsm`**: the energy generation rate `esumm` plus `SEG(6,J)` and `SEG(7,J)` ($`\mathrm{erg\,g^{-1}\,s^{-1}}`$), `(JSON)`; read by [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285) and [`MIXGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/mixgrid.f#L2-L167).
- **`esumm`**: the energy generation rate $`\epsilon`$ (`SESUM`, $`\mathrm{erg\,g^{-1}\,s^{-1}}`$), `(JSON)`.
- **`om`**: the opacity $`\kappa`$ ($`\mathrm{cm^2\,g^{-1}}`$, not a logarithm), `(JSON)`.
- **`qdtm`**: $`Q_{\rho T} = (\partial\ln\rho/\partial\ln T)_P`$, `(JSON)`.
- **`thdifm`**: the thermal diffusivity ($`\mathrm{cm^2\,s^{-1}}`$), `(JSON)`; read by `VCIRC`.
- **`velm`**: the convective velocity (interpolated, the larger of the two where the shell becomes convective, 0 where it becomes radiative), `(JSON)`; read nowhere.
- **`viscm`**: the viscosity ($`\mathrm{cm^2\,s^{-1}}`$), `(JSON)`; read by `VCIRC`.

## NEWOPAC_MOD

Two switches of the opacity setup.

- **`l2z`**: whether two opacity tables in $`Z`$ are needed, `LZRAMP .OR. LDIFZ` (`LOGICAL*4`); set by [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95), read by [`GETOPAC`](getopac.f.md#getopac). *Name:* L for logical, 2 Z (two tables in $`Z`$).
- **`llaol`**: the switch of the obsolete LAOL opacities (`LOGICAL*4`, initially `.FALSE.`, in no namelist), set nowhere; read by [`STARIN`](starin.f.md#starin).

## NEWRAT_MOD

The proton-capture rates of $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$ and $`^9\mathrm{Be}`$ at each shell for the current model, all set by [`LIRATE88`](lirate88.f.md#lirate88) (with `J` = 1) and read by [`LIBURN`](liburn.f.md#liburn) and [`LIBURN2`](liburn2.f.md#liburn2).

- **`rbe9`**: the rate per $`^9\mathrm{Be}`$ nucleus, $`\rho X\,N_A\langle\sigma v\rangle`$ summed over $`^9\mathrm{Be}(\mathrm{p},\gamma)`$, $`(\mathrm{p},\mathrm{d})`$ and $`(\mathrm{p},\alpha)`$ and scaled by `SBE91`–`SBE93`; zero above the burning region, `(JSON)`. *Units not stated: $`\mathrm{s}^{-1}`$, if the Caughlan–Fowler fits are in $`\mathrm{cm^3\,mol^{-1}\,s^{-1}}`$?*
- **`rli6`**: the rate per $`^6\mathrm{Li}`$ nucleus of $`^6\mathrm{Li}(\mathrm{p},{}^3\mathrm{He})\alpha`$, $`\rho X\,N_A\langle\sigma v\rangle`$ scaled by `SLI6`, `(JSON)`. *Units not stated, as for `rbe9`.*
- **`rli7`**: the rate per $`^7\mathrm{Li}`$ nucleus of $`^7\mathrm{Li}(\mathrm{p},\alpha)\alpha`$, scaled by `SLI7`, `(JSON)`. *Units not stated, as for `rbe9`.*

## OLDMOD_MOD

The model at the start of the step (the "old" model): structure, composition, effective temperature, and surface luminosity.

- **`hcompp`**: the old composition, mass fractions as in `HCOMP` (1 $`X`$, 2 $`Y`$, 3 $`Z`$, 4–15 the tracked isotopes), `(15,JSON)`; saved by the [main program](main.f.md#file-level), [`HPOINT`](hpoint.f.md#hpoint), [`GETW`](getw.f.md#getw) and [`BURSMIX`](bursmix.f.md#bursmix).
- **`hdo`**: the old $`\log\rho`$, `(JSON)`; `HPOINT` also uses it as scratch. *Name:* `HD` old.
- **`hlo`**: the old $`L/L_\odot`$ (not a logarithm), `(JSON)`. *Name:* `HL` old.
- **`hpo`**: the old $`\log P`$, `(JSON)`; saved by the main program, `HPOINT` and [`STARIN`](starin.f.md#starin). *Name:* `HP` old.
- **`hro`**: the old $`\log r`$, `(JSON)`. *Name:* `HR` old.
- **`hss`**: the old mass coordinates, against which [`HPOINT`](hpoint.f.md#hpoint) interpolates (and the new grid while it builds it), `(JSON)`. *Units not stated: $`\log m`$, as `HS`?*
- **`hto`**: the old $`\log T`$, `(JSON)`. *Name:* `HT` old.
- **`lco`**: the old convective flags (`LOGICAL*4`), `(JSON)`; saved by [`HPOINT`](hpoint.f.md#hpoint), read by [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523). *Name:* `LC` old.
- **`hlsuro`**: the old surface luminosity, $`L/L_\odot`$ (`HL(M)`); saved by the main program, `HPOINT` and `STARIN`, read by [`ENTIME`](entime.f.md#entime). *Name:* `HL` at the SURface, old.
- **`lczo`**: old convective flags (`LOGICAL*4`), `(JSON)`; saved by `HPOINT` (and `STARIN` for the starting model), read by [`CRRECT`](crrect.f.md#crrect), which passes them to `GETROT`. *What does it flag, as against `lco`?*
- **`tefflo`**: the old $`\log T_\mathrm{eff}`$; saved by the main program, `HPOINT` and `STARIN`, read by [`ENTIME`](entime.f.md#entime). *Name:* `TEFFL` old.

## OLDPHY_MOD

Physical quantities of the model at the start of the step, saved by [`HPOINT`](hpoint.f.md#hpoint) after the remap, which [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) interpolates against the new model for the rotational-mixing substeps.

- **`amuo`**: the mean molecular weight $`\mu`$ of a fully ionized gas at the start of the step (dimensionless), `(JSON)`; copied from `HAMU` by [`HPOINT`](hpoint.f.md#hpoint); read by `MIDMOD` and [`GETW`](getw.f.md#getw) (the change of $`\mu`$ over the step). *Name:* `AMU` + O for old.
- **`cpo`**: $`c_P`$ at the start of the step, $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, `(JSON)`; copied from `CP` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `CP` + O for old.
- **`delao`**: $`\nabla_\mathrm{ad}`$ at the start of the step, `(JSON)`; copied from `SDEL(3,·)` by [`HPOINT`](hpoint.f.md#hpoint), which also forms `DDELM` = `DELAO` − `DELO`. *Name:* `DELA` + O for old.
- **`delo`**: $`\nabla`$ (the actual gradient) at the start of the step, `(JSON)`; copied from `SDEL(2,·)` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `DEL` + O for old.
- **`delro`**: $`\nabla_\mathrm{rad}`$ at the start of the step, `(JSON)`; copied from `SDEL(1,·)` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `DELR` + O for old.
- **`epso`**: the total energy generation $`\epsilon`$ at the start of the step, nuclear plus `SEG(6)`, `SEG(7)` (neutrino and gravitational terms), $`\mathrm{erg\,g^{-1}\,s^{-1}}`$, `(JSON)`; interpolated onto the new grid by [`HPOINT`](hpoint.f.md#hpoint) ("MHP 6/00").
- **`esumo`**: the nuclear energy generation `SESUM` at the start of the step, $`\mathrm{erg\,g^{-1}\,s^{-1}}`$, `(JSON)`; interpolated onto the new grid by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `SESUM` + O for old.
- **`oo`**: the opacity $`\kappa`$ at the start of the step (not a logarithm), $`\mathrm{cm^2\,g^{-1}}`$, `(JSON)`; copied from `SO` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `O` (opacity) + O for old.
- **`qdto`**: $`\partial\ln\rho/\partial\ln T`$ at the start of the step, `(JSON)`; copied from `SQDT` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `QDT` + O for old.
- **`thdifo`**: the radiative diffusivity at the start of the step, $`\mathrm{cm^2\,s^{-1}}`$, `(JSON)`; copied from `THDIF` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `THDIF` (thermal diffusivity) + O for old.
- **`velo`**: the convective velocity at the start of the step, $`\mathrm{cm\,s^{-1}}`$, `(JSON)`; copied from `SVEL` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* VEL (velocity) + O for old.
- **`visco`**: the viscosity (radiative plus molecular) at the start of the step, $`\mathrm{cm^2\,s^{-1}}`$, `(JSON)`; copied from `VISC` by [`HPOINT`](hpoint.f.md#hpoint). *Name:* `VISC` + O for old.

## OLDRAT_MOD

The proton-capture rates of $`^6\mathrm{Li}`$, $`^7\mathrm{Li}`$ and $`^9\mathrm{Be}`$ at each shell for the model at the start of the step; the current model's are in [`NEWRAT_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/newrat_mod.f#L19-L32).

- **`rbe90`**: the $`^9\mathrm{Be}`$ proton-capture rate at the start of the step (the Caughlan–Fowler fit times $`\rho X`$, per second, not a logarithm), `(JSON)`; set by [`LIRATE88`](lirate88.f.md#lirate88) (`J` = 2) and copied from `RBE9` by [`GETW`](getw.f.md#getw) and [`BURSMIX`](bursmix.f.md#bursmix). *Name:* Rate, BE9, 0 for the start.
- **`rli60`**: the $`^6\mathrm{Li}`$ proton-capture rate at the start of the step, $`\mathrm{s}^{-1}`$, `(JSON)`; set like `RBE90`. *Name:* Rate, LI6, 0 for the start.
- **`rli70`**: the $`^7\mathrm{Li}`$ proton-capture rate at the start of the step, $`\mathrm{s}^{-1}`$, `(JSON)`; set like `RBE90`. *Name:* Rate, LI7, 0 for the start.

## OLDROT2_MOD

The terms of the time derivative of $`\theta`$ in the Maeder–Zahn (1998) treatment of angular-momentum transport, at the start of the step and during the substeps, at each interface `I` (between shells `I-1` and `I`).

- **`ddelm`**: $`\nabla_\mathrm{ad} - \nabla`$ at the interface, `(JSON)`; set by [`HPOINT`](hpoint.f.md#hpoint) from the old model, then overwritten by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) with the $`\mu`$-gradient term added (not below a floor); read by `SETUPV` and [`VCIRC`](vcirc.f.md#vcirc).
- **`festime`**: $`P/(g\,\Delta\nabla\,\rho)`$ at the interface ($`\Delta\nabla = \nabla_\mathrm{ad}-\nabla`$, floored), `(JSON)`; set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) (0 where unused) and rescaled by [`VCIRC`](vcirc.f.md#vcirc) with the $`\mu`$-gradient factor.
- **`qwrmst`**: $`d\Omega/dr`$ at the start of the current substep, $`\mathrm{s^{-1}\,cm^{-1}}`$, `(JSON)`; set by [`GETW`](getw.f.md#getw); read nowhere.
- **`qwrst`**: $`d\Omega/dr`$ of the model at the start of the step, $`\mathrm{s^{-1}\,cm^{-1}}`$, `(JSON)`; set by [`HPOINT`](hpoint.f.md#hpoint), copied into `QWRMST` by [`GETW`](getw.f.md#getw).
- **`thm`**: $`r_{i-1}^2 r_i^2/(\sqrt{m_{i-1}m_i}\,G)`$ at the interface (the $`r^4/(\sqrt m\,G)`$ of $`\theta`$, not a logarithm), `(JSON)`; set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) ("added for $`d\theta/dt`$ term from Zahn & Maeder 1998").
- **`thn`**: the $`d\theta/dt`$ term, `FESTIME`·(`THM`$`\,\bar\Omega\,d\Omega/dr`$ − `THP`)/$`\Delta t`$, `(JSON)`; set and read by [`VCIRC`](vcirc.f.md#vcirc), which adds it to the circulation velocities.
- **`tho`**: $`\theta`$ = `THM`$`\,\bar\Omega\,d\Omega/dr`$ of the model at the start of the step, `(JSON)`; set by [`HPOINT`](hpoint.f.md#hpoint), copied into `THP` by [`GETW`](getw.f.md#getw) on the first iteration.
- **`thp`**: $`\theta`$ at the start of the current substep, `(JSON)`; set by [`GETW`](getw.f.md#getw); read by [`VCIRC`](vcirc.f.md#vcirc).
- **`wmst`**: $`\Omega`$ at the start of the current substep, $`\mathrm{rad\,s^{-1}}`$, `(JSON)`; set by [`GETW`](getw.f.md#getw); read by [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532) (the starting surface $`\Omega`$ for the wind).

## OLDROT_MOD

The rotation of the model at the start of the step, on the new point distribution, saved by [`HPOINT`](hpoint.f.md#hpoint) ("store the old model structure for use in diffusion").

- **`eta2x`**: the distortion term $`\eta_2`$ (from Radau's equation) at the start of the step, `(JSON)`; saved and interpolated by [`HPOINT`](hpoint.f.md#hpoint), which copies it back into `ETA2`.
- **`hgo`**: the mean gravity $`\langle g\rangle`$ (`HG`) at the start of the step, $`\mathrm{cm\,s^{-2}}`$, `(JSON)`; saved by [`HPOINT`](hpoint.f.md#hpoint); read by [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) (interpolated to mid-step). *Name:* `HG` + O for old.
- **`hio`**: the moment of inertia $`I`$ of each shell (`HI`) at the start of the step, $`\mathrm{g\,cm^2}`$, `(JSON)`; saved by [`HPOINT`](hpoint.f.md#hpoint); read nowhere. *Name:* `HI` + O for old.
- **`hjx`**: the specific angular momentum $`j`$ of each shell (`HJM`, "J/M stored in HJX") at the start of the step, $`\mathrm{cm^2\,s^{-1}}`$, `(JSON)`; saved and interpolated by [`HPOINT`](hpoint.f.md#hpoint), which copies it back into `HJM`.
- **`r0x`**: the equivalent radius $`r_0`$ of each equipotential (`R0`, $`\mathrm{cm}`$, not a logarithm) at the start of the step, `(JSON)`; saved and interpolated by [`HPOINT`](hpoint.f.md#hpoint), which copies it back into `R0`.
- **`wold`**: $`\Omega`$ at the start of the step, $`\mathrm{rad\,s^{-1}}`$, `(JSON)`; set by [`HPOINT`](hpoint.f.md#hpoint) and [`STARIN`](starin.f.md#starin); read by [`WTIME`](wtime.f.md#wtime) (the time step), [`CHECKJ`](checkj.f.md#checkj), [`GETW`](getw.f.md#getw) and `HPOINT`. *Name:* W ($`\Omega`$) OLD.

## OP95INTERP_MOD

The interpolation stencil and weights for the OPAL 1995 opacity tables, computed by [`GETOPAL95`](getopal95.f.md#getopal95) for the current $`\rho`$, $`T`$, $`X`$, $`Z`$ and applied by [`OP952D`](https://github.com/yreclab/yrec/blob/9568e13/src/op952d.f#L6-L76), [`OP953D`](https://github.com/yreclab/yrec/blob/9568e13/src/op953d.f#L6-L89) and [`OP954D`](https://github.com/yreclab/yrec/blob/9568e13/src/op954d.f#L6-L114).

- **`bd`**: the four-point weights in $`R = \rho/T_6^3`$ for each of the four temperatures, `(4,4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95) (through [`INTERP`](interp.f.md#interp)).
- **`bdd`**: `INTERP`'s weights for the derivative in $`R`$, `(4,4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`bt`**: the four-point weights in $`T`$, `(4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95) (through `INTERP`).
- **`btt`**: `INTERP`'s weights for the derivative in $`T`$, `(4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`bx`**: the four-point weights in $`X`$ for each of the four $`Z`$, `(4,4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95) (through [`INTRP2`](intrp2.f.md#intrp2)).
- **`bz`**: the four-point weights in $`Z`$, `(4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95) (through `INTRP2`).
- **`jd`**: the first table index of the stencil in $`R`$ for each of the four temperatures, `(4)`, initially 1; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`jt`**: the first table index of the stencil in $`T`$, initially 1; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`jx`**: the first table index of the stencil in $`X`$ for each of the four $`Z`$, `(4,4)`, initially 1; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`jz`**: the first table index of the stencil in $`Z`$, initially 1; set by [`GETOPAL95`](getopal95.f.md#getopal95).
- **`lexh`**: whether to extrapolate above the table in $`R`$ (the empty high-density corner), for each of the four temperatures, `(4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* L (logical), EXtrapolate High.
- **`lexth`**: whether to extrapolate above the table in $`R`$ at all; set by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* L (logical), EXTrapolate High.
- **`lextl`**: whether to extrapolate below the table in $`R`$; set by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* L (logical), EXTrapolate Low.
- **`rho_t63l`**: $`\log R = \log\rho - 3(\log T - 6)`$, the table's density variable; set by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* RHO over $`T_6^3`$, Log (renamed from `RL` of `COMMON/OP95EXT/`).
- **`rho_t63ll`**: the table's lowest $`\log R`$, used in place of `RHO_T63L` below the table; set by [`GETOPAL95`](getopal95.f.md#getopal95). *Name:* `RHO_T63L`, Lowest (renamed from `RLL`).
- **`rlh`**: the table's upper edge in $`\log R`$ at each of the four temperatures, from which the extrapolation is linear, `(4)`; set by [`GETOPAL95`](getopal95.f.md#getopal95).

## OVRTRN_MOD

The convective overturn time and the photospheric pressure at the start and end of a step, and the fraction of the step reached, for the wind laws and the rotational mixing.

- **`fracstep`**: the fraction $`f`$ of the step at which the wind is evaluated, $`\tau = \tau_0 + f(\tau_1-\tau_0)`$; set to 0.5 by [`STARIN`](starin.f.md#starin) and by [`GETW`](getw.f.md#getw) (which also sets it to the fraction reached in its substeps). *Name:* FRACtion of the STEP.
- **`pphot`**: $`\log P`$ at the photosphere (cgs), at the end of the step; set by [`ENVINT`](envint.f.md#envint) (0 first by [`GETTAU`](gettau.f.md#gettau)); read by [`AMCALC`](amcalc.f.md#amcalc) and [`WRTOUT`](wrtout.f.md#wrtout). *Name:* P (pressure), PHOTosphere.
- **`pphot0`**: `PPHOT` at the start of the step ($`\log P`$); copied by [`STARIN`](starin.f.md#starin) and [`WRTOUT`](wrtout.f.md#wrtout).
- **`taucz`**: the convective overturn time $`\tau_\mathrm{cz}`$ of the surface convection zone, in $`\mathrm{s}`$ (not a logarithm), at the end of the step; computed by [`TAUCAL`](taucal.f.md#taucal), [`TAUINT`](tauint.f.md#tauint) or [`TAUINTNEW`](tauintnew.f.md#tauintnew), 0 without a convective envelope. *Name:* $`\tau`$, Convection Zone.
- **`taucz0`**: `TAUCZ` at the start of the step, $`\mathrm{s}`$; copied by [`STARIN`](starin.f.md#starin) and [`WRTOUT`](wrtout.f.md#wrtout).

## PREVCZ_MOD

The state of the surface convection zone and of light-element burning, carried from one step to the next for [`LIBURN`](liburn.f.md#liburn) and [`LIBURN2`](liburn2.f.md#liburn2).

- **`bbe9old`**: the natural logarithm of the mass-averaged $`^9\mathrm{Be}`$ burning rate in the convection zone ($`\mathrm{s}^{-1}`$) at the end of the previous step; stored by [`LIBURN`](liburn.f.md#liburn), and reused as the next step's starting rate while `LBLIOLD` is set. *Name:* B (burning rate), BE9, OLD.
- **`bli6old`**: as `BBE9OLD`, for $`^6\mathrm{Li}`$.
- **`bli7old`**: as `BBE9OLD`, for $`^7\mathrm{Li}`$.
- **`lbliold`**: true when `BLI6OLD`, `BLI7OLD` and `BBE9OLD` hold `LIBURN`'s end-of-step rates (`LOGICAL*4`, initially `.FALSE.`); set by [`LIBURN`](liburn.f.md#liburn), cleared by `LIBURN` when it skips the zone, by [`LIBURN2`](liburn2.f.md#liburn2) and by the [main program](main.f.md#file-level) at each kind card. *Name:* L (logical), BLI OLD.
- **`jenvos`**: the shell of the envelope's base at the end of the step, used as the next step's starting `JENV0`; stored by [`LIBURN`](liburn.f.md#liburn), [`LIBURN2`](liburn2.f.md#liburn2). *Name:* `JENV` + OS (old step).
- **`rbase0`**: the radius of the base of the convection zone (with overshoot) at the start of the step, $`\mathrm{cm}`$ (not a logarithm); computed by [`LIBURN`](liburn.f.md#liburn), [`LIBURN2`](liburn2.f.md#liburn2) when 0, which store the step's ending base in it; reset to 0 by the [main program](main.f.md#file-level) when `LEXCOM` is set.

## PUALPHA_MOD

Three mixing-length quantities at the current point, for the pulsation output ("DBG 7/95").

- **`alfmlt`**: a mixing-length quantity for the envelope's pulsation output; set to 0 on every entry to [`TPGRAD`](tpgrad.f.md#tpgrad) and computed nowhere; written by [`ENVINT`](envint.f.md#envint) (`IPVER` = 3). *What was it meant to hold: the $`\alpha`$ of the mixing-length theory at the point?*
- **`cmxmlt`**: as `ALFMLT`, always 0. *What was it meant to hold?*
- **`phmlt`**: as `ALFMLT`, always 0. *What was it meant to hold?*

## PULSE1_MOD

The thermodynamic and opacity derivatives at every shell of the interior, stored for the pulsation output, and the switch that makes the envelope routines keep theirs.

- **`lpumod`**: whether the envelope routines save their point's values in [`PULSE2_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/pulse2_mod.f#L19-L45); set by [`ENVINT`](envint.f.md#envint) to `LPULPT .AND. LPRT`; read by [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) and [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125).
- **`pemu`**: `EMU` $`= \mu_e^{-1}`$ at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set; written by [`WRTMOD`](wrtmod.f.md#wrtmod).
- **`pqcp`**: $`c_P`$ (`QCP`) at each shell, $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.
- **`pqdp`**: $`\partial\ln\rho/\partial\ln P`$ (`QDP`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) always (for `GAM1` and the stored model, "JVS 01/11").
- **`pqdt`**: $`\partial\ln\rho/\partial\ln T`$ (`QDT`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) always; also written to the stored model by [`STITCH`](stitch.f.md#stitch).
- **`pqed`**: the energy generation's $`\partial\ln\epsilon/\partial\ln\rho`$ (`QED`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.
- **`pqet`**: the energy generation's $`\partial\ln\epsilon/\partial\ln T`$ (`QET`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.
- **`pqod`**: the opacity's $`\partial\ln\kappa/\partial\ln\rho`$ (`QOD`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.
- **`pqot`**: the opacity's $`\partial\ln\kappa/\partial\ln T`$ (`QOT`) at each shell, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.
- **`prmu`**: `RMU` $`=\mathcal{R}/\mu`$ at each shell, $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LPULSE` is set.

## PULSE2_MOD

The physics at the current point of the envelope or atmosphere integration, saved by [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) and [`QATM`](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125) for [`ENVINT`](envint.f.md#envint) to write in the envelope's pulsation output. All are scalars, set when `LSAVE` or `LPUMOD` is on.

- **`qd`**: $`\rho`$ at the point, $`\mathrm{g\,cm^{-3}}`$ (not a logarithm).
- **`qdel`**: $`\nabla`$ at the point.
- **`qdela`**: $`\nabla_\mathrm{ad}`$ at the point.
- **`qdl`**: $`\log\rho`$ at the point.
- **`qemu`**: `EMU` $`=\mu_e^{-1}`$ at the point.
- **`qfs`**: the mass fraction $`m/M`$ at the point (`QENV`: $`10^{\,\log m - \log M}`$); set to 1 by `ENVINT` at the first point.
- **`qo`**: the opacity $`\kappa`$ at the point, $`\mathrm{cm^2\,g^{-1}}`$ (not a logarithm).
- **`qol`**: $`\log\kappa`$ at the point; read nowhere.
- **`qp`**: $`P`$ at the point, $`\mathrm{dyn\,cm^{-2}}`$ (not a logarithm); also overwritten by [`COEFFT`](coefft.f.md#coefft), whose Henyey coefficient of the same name is this variable.
- **`qpl`**: $`\log P`$ at the point.
- **`qqcp`**: $`c_P`$ at the point, $`\mathrm{erg\,g^{-1}\,K^{-1}}`$; `QENV` sets it always.
- **`qqdp`**: $`\partial\ln\rho/\partial\ln P`$ at the point; `QENV` sets it always.
- **`qqdt`**: $`\partial\ln\rho/\partial\ln T`$ at the point; `QENV` sets it always.
- **`qqed`**: the energy generation's $`\partial\ln\epsilon/\partial\ln\rho`$; always set to 0 (by `QENV`, `QATM`, `ENVINT`).
- **`qqet`**: the energy generation's $`\partial\ln\epsilon/\partial\ln T`$; set to 0 (by `QENV`, `QATM`, `ENVINT`).
- **`qqod`**: the opacity's $`\partial\ln\kappa/\partial\ln\rho`$ at the point.
- **`qqot`**: the opacity's $`\partial\ln\kappa/\partial\ln T`$ at the point.
- **`qrmu`**: `RMU` $`=\mathcal{R}/\mu`$ at the point.
- **`qt`**: $`T`$ at the point, $`\mathrm{K}`$ (not a logarithm); also overwritten by [`COEFFT`](coefft.f.md#coefft) (a Henyey coefficient of the same name).
- **`qtl`**: $`\log T`$ at the point; also overwritten by [`COEFFT`](coefft.f.md#coefft) (a Henyey coefficient of the same name).

## QENVMIX_MOD

Relays the mixing-length parameter from [`ENVINT`](envint.f.md#envint) to [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136), whose argument list cannot change.

- **`cmixlq`**: the mixing-length parameter $`\alpha`$; set to `ENVINT`'s argument `CMIXL` on every entry; read by [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136), which passes it to [`TPGRAD`](tpgrad.f.md#tpgrad). *Name:* `CMIXL` + Q for `QENV`.

## QUADD_MOD

Terms of the potential of a rotating star at each shell, and the quadrupole correction factor of the meridional circulation.

- **`phidis`**: the distortion term of the potential, $`\tfrac{4\pi}{3}\,\mathtt{AINT}/r_\phi^3`$, `(JSON)`; computed by [`FPFT`](fpft.f.md#fpft); read by no routine. *Name:* $`\Phi`$, DIStortion.
- **`phirot`**: the rotational term of the potential, $`\Omega^2 r_\phi^2`$, $`\mathrm{erg\,g^{-1}}`$, `(JSON)`; computed by [`FPFT`](fpft.f.md#fpft); read by no routine. *Name:* $`\Phi`$, ROTation.
- **`phisp`**: the spherical potential $`Gm/r_\phi`$, $`\mathrm{erg\,g^{-1}}`$, `(JSON)`; computed by [`FPFT`](fpft.f.md#fpft); read by no routine. *Name:* $`\Phi`$, SPherical.
- **`rat`**: the ratio of the corrected to the classical Eddington–Sweet circulation velocity (the quadrupole term, "as per Zahn ([1992](https://ui.adsabs.harvard.edu/abs/1992A%26A...265..115Z))"), `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc) from `QUAD` and `GG`; read by `VCIRC` and written by [`CHECKJ`](checkj.f.md#checkj). *Name:* RATio.

## QUADRU_MOD

The quadrupole moment of a rotating star's potential at each shell and the gravity it goes with.

- **`gg`**: the local gravity `HG` that [`GETQUA`](getqua.f.md#getqua) used, $`\mathrm{cm\,s^{-2}}`$, `(JSON)`; set by `GETQUA`; read by [`VCIRC`](vcirc.f.md#vcirc).
- **`quad`**: the quadrupole moment, the solution `U` of [`GETQUA`](getqua.f.md#getqua)'s tridiagonal system (0 at the centre, varying as $`r^{-4}`$ beyond the surface), `(JSON)`; read by [`VCIRC`](vcirc.f.md#vcirc) and, at the surface, printed by [`GETW`](getw.f.md#getw). *Units not stated: in cgs as a potential term ($`\mathrm{erg\,g^{-1}}`$)?*

## ROTDER_MOD

Three quantities at each shell, passed from the structure equations ([`COEFFT`](coefft.f.md#coefft)) to the setup of rotational mixing ([`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467)).

- **`fracnuc`**: the nuclear share of the energy generation, $`(\epsilon_\mathrm{tot}-\epsilon_\nu)/\epsilon_\mathrm{tot}`$ (0 when $`\epsilon_\mathrm{tot}\le0`$), `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LROT` is set. *Name:* FRACtion NUClear.
- **`sqet`**: the energy generation's $`\partial\ln\epsilon/\partial\ln T`$ (`QET`), `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LROT` is set. *Name:* S (stored) + `QET`.
- **`sqot`**: the opacity's $`\partial\ln\kappa/\partial\ln T`$ (`QOT`), `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) when `LROT` is set. *Name:* S (stored) + `QOT`.

## ROTEN_MOD

The change of rotational kinetic energy at each shell over the step, a term of the energy equation.

- **`derot`**: $`\Delta t\,(E_\mathrm{rot}-E_\mathrm{rot,old})/\Delta m`$ at each shell ("7/92"), from `HKEROT`, `HKEROTO` and `HS2`, `(JSON)`; set by [`COEFFT`](coefft.f.md#coefft) when `LROT` is set and subtracted from the luminosity equation; written by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) and [`STITCH`](stitch.f.md#stitch). *Name:* Delta E ROTational.

## RUNLOOP_MOD

The state of the run loop that is not in the namelist: for each of up to 50 runs (kind cards), its kind, its rescaling targets and its stop switches, indexed by the run `NK`.

- **`iresca`**: the run's kind, 1 evolve, 2 rescale, 3 rescale and evolve, `(50)`; copied by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) from the namelist's `KINDRN`, reset to 1 by [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103) and [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143).
- **`lendag`**: whether the run evolves until a stop condition (the age `ENDAGE`, or a central D, X or Y), `(50)`; set by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) and by the calibrations. *Name:* L (logical), END AGe.
- **`lsetdt`**: whether the run takes a fixed time step (`SETDT` > 0), `(50)`; set by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500), `SETCAL`, `SETSCAL`. *Name:* L (logical), SET DT.
- **`rescal`**: the rescaling targets, in order the mass ($`M_\odot`$), $`X`$, $`Z`$ and the core mass ($`M_\odot`$), `(4,50)`; copied by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) from `RSCLM`, `RSCLX`, `RSCLZ`, `RSCLCM` (a target is applied when positive), changed by the calibrations; applied by [`RSCALE`](https://github.com/yreclab/yrec/blob/9568e13/src/rscale.f#L5-L432).

## SCRTCH_MOD

The local physics of the interior at each shell, as computed in the last pass of the structure equations, stored by [`COEFFT`](coefft.f.md#coefft) (and in part again by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191)) for mixing, burning, regridding and output.

- **`locons`**: whether conduction dominates the opacity (`LOCOND`), `(JSON)`; set by [`COEFFT`](coefft.f.md#coefft); read by no routine.
- **`sbeta`**: $`\beta = P_\mathrm{gas}/P`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) for the stored model.
- **`scp`**: $`c_P`$, $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) for the stored model.
- **`sdel`**: $`\nabla_\mathrm{rad}`$, $`\nabla`$, $`\nabla_\mathrm{ad}`$, `(3,JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) and [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191); [`ROTMIX`](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) replaces `SDEL(2,·)` for a while.
- **`seg`**: the five nuclear terms `EG(1)`…`EG(5)` as fractions of `SESUM`, then the neutrino term $`\epsilon_\nu`$ and the gravitational term $`\epsilon_\mathrm{grav}`$ ($`\mathrm{erg\,g^{-1}\,s^{-1}}`$), `(7,JSON)`; stored by [`COEFFT`](coefft.f.md#coefft).
- **`sesum`**: the nuclear energy generation $`\epsilon_\mathrm{nuc}`$, the sum of `EG(1)`…`EG(5)` (0 below `TCUT(1)`), $`\mathrm{erg\,g^{-1}\,s^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft).
- **`seta`**: the degeneracy parameter $`\eta`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) for the stored model.
- **`sfxion`**: the ionization fractions of $`\mathrm{H}^+`$, $`\mathrm{He}^+`$ and $`\mathrm{He}^{++}`$ (`FXION`), `(3,JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) for the stored model.
- **`so`**: the opacity $`\kappa`$ (not a logarithm), $`\mathrm{cm^2\,g^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) and [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191).
- **`svel`**: the convective velocity, $`\mathrm{cm\,s^{-1}}`$, `(JSON)`; stored by [`COEFFT`](coefft.f.md#coefft) and [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191).

## SCVEOS_MOD

The tables of the SCV equation of state ("MHP 5/97"): pure hydrogen, pure helium and the metals as read, the table built from them for the envelope's mixture, and the search indices of the last interpolation.

- **`idp`**: the first index in pressure of the four-point stencil, kept between calls as the start of the next search; set and read by [`EQSCVE`](eqscve.f.md#eqscve), [`EQSCVG`](eqscvg.f.md#eqscvg) and [`SETSCV`](https://github.com/yreclab/yrec/blob/9568e13/src/setscv.f#L4-L255).
- **`idtscv`**: the first index in temperature of the four-point stencil, kept between calls; set and read by `EQSCVE`, `EQSCVG`, `SETSCV`. *Name:* `IDT` (index in T) + SCV, renamed from `IDT` (10/9/26).
- **`nps`**: the number of pressures per temperature, 76; a `PRIVATE` parameter (the importing files declare their own). *Name:* Number of Pressures, SCV.
- **`nptsx`**: the number of pressure points at each temperature, `(NTS)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) from the hydrogen table. *Name:* Number of PoinTS, X (hydrogen).
- **`nts`**: the number of temperatures, 63; a `PRIVATE` parameter. *Name:* Number of Temperatures, SCV.
- **`smix`**: the entropy of mixing of hydrogen and helium, `(NTS,NPS)`; computed by [`SETSCV`](https://github.com/yreclab/yrec/blob/9568e13/src/setscv.f#L4-L255); read by `SETSCV` and [`EQSCVG`](eqscvg.f.md#eqscvg). *Units not stated: $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, or per unit of $`k/m_\mathrm{H}`$?*
- **`tablenv`**: the table for the envelope's mixture ($`\log P`$, $`\log\rho`$, the derivatives, $`c_P`$, $`\mathrm{d}U/\mathrm{d}T`$, …), `(NTS,NPS,12)`; built by [`SETSCV`](https://github.com/yreclab/yrec/blob/9568e13/src/setscv.f#L4-L255); read by `SETSCV`, [`EQSCVE`](eqscve.f.md#eqscve), [`EQSCVG`](eqscvg.f.md#eqscvg). *Name:* TABLE, ENVelope.
- **`tablex`**: the hydrogen table, 11 columns as read (the first $`\log P`$) and column 12 $`\mathrm{d}U/\mathrm{d}T`$ added by [`SETSCV`](https://github.com/yreclab/yrec/blob/9568e13/src/setscv.f#L4-L255), `(NTS,NPS,12)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* TABLE, X (hydrogen).
- **`tabley`**: the helium table, laid out as `TABLEX`, `(NTS,NPS,12)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* TABLE, Y (helium).
- **`tablez`**: the metals' table, `(NTS,NPS,13)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396). *Name:* TABLE, Z (metals). *What do its 13 columns hold?*
- **`tlogx`**: the tables' $`\log T`$ values, `(NTS)`; read by [`SETUPS`](https://github.com/yreclab/yrec/blob/9568e13/src/setups.f#L16-L396) from the hydrogen table. *Name:* T, LOG, X (hydrogen table).

## SOUND_MOD

The adiabatic exponent $`\Gamma_1`$ at each shell and the switch for the sound-speed output ("MHP 7/96 … for solar model").

- **`gam1`**: $`\Gamma_1 = \chi_\rho\,c_P/c_V`$, with $`\chi_\rho = 1/(\partial\ln\rho/\partial\ln P)`$, `(JSON)`; computed by [`COEFFT`](coefft.f.md#coefft) at every shell; read by [`WRTMOD`](wrtmod.f.md#wrtmod), written by [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) and [`STITCH`](stitch.f.md#stitch). *Name:* $`\Gamma_1`$.
- **`lsound`**: whether to write the sound-speed output; set by the [main program](main.f.md#file-level), true at a run's last model; read by [`WRTMOD`](wrtmod.f.md#wrtmod).

## SPLIN_MOD

Work arrays of the interpolations by [`OSPLIN`](https://github.com/yreclab/yrec/blob/9568e13/src/osplin.f#L12-L50) between the model's grid and the even grid in $`\chi`$ of rotational mixing; scratch space, passing no value between routines.

- **`xtab`**: the abscissas of the table to interpolate, `(JSON)`; filled by each user ([`EQ2MOD`](eq2mod.f.md#eq2mod), [`MIXCOM`](https://github.com/yreclab/yrec/blob/9568e13/src/mixcom.f#L2-L203), [`MIXGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/mixgrid.f#L2-L167), [`ROTGRID`](https://github.com/yreclab/yrec/blob/9568e13/src/rotgrid.f#L2-L285)). *Name:* X, TABle.
- **`xval`**: the abscissas at which to evaluate, `(JSON)`; filled by each user. *Name:* X, VALues.
- **`ytab`**: the ordinates of the table, `(JSON)`; filled by each user. *Name:* Y, TABle.
- **`yval`**: the interpolated values returned by `OSPLIN`, `(JSON)`; read by each user. *Name:* Y, VALues.

## TAUKH_MOD

Factors at each interface of the rotating model, set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) once per step for [`VCIRC`](vcirc.f.md#vcirc)'s circulation velocities (the name, from "Kelvin–Helmholtz," is older than its content). Below, at the interface: $`m`$ the mass, $`\rho`$, $`g`$, $`L/m`$, $`\eta = \tfrac23 r^3/(Gm)`$ (`SETUPV`'s local `ETA`), $`\Delta\nabla = \nabla_\mathrm{ad}-\nabla`$ (floored) and $`F = P/(g\,\Delta\nabla\,c_P\,\rho\,T)`$.

- **`fact6`**: the term of the Eddington–Sweet velocity in the derivative of $`\Omega^2 r^2`$, $`-(\nabla_\mathrm{ad}/g)(L/m)/(4\pi G\rho r)`$, `(JSON)`; read by `VCIRC`.
- **`fes1`**: the Zahn-type term $`2\eta F\,(L/m - \epsilon)`$, `(JSON)`; read by `SETUPV` and `VCIRC`. *Name:* F (factor), ES (Eddington–Sweet), 1.
- **`fes2`**: the Zahn-type term $`-\eta F\,(L/m)/(\pi G\rho)`$, `(JSON)`; read by `SETUPV` and `VCIRC`. *Name:* F, ES, 2.
- **`fes3`**: the Zahn-type term $`\tfrac13 F\,(L/m)\,r/(\pi G\rho)`$, `(JSON)`; read by `VCIRC`. *Name:* F, ES, 3.
- **`fgsfj`**: the factor $`|2\eta F\,(L/m)\,H_T|\,r`$ of an earlier form of the Goldreich–Schubert–Fricke velocity, `(JSON)`; used only in `VCIRC`'s commented-out lines. *Name:* F, GSF, J.
- **`fgsfk`**: the factor $`8H_P\,\eta/\Delta\nabla`$ of the Goldreich–Schubert–Fricke velocity, `(JSON)`; read by `VCIRC`. *Name:* F, GSF, K.

## TEMP2_MOD

The velocities of rotational mixing at each interface, computed by [`VCIRC`](vcirc.f.md#vcirc) and turned into diffusion coefficients by [`CODIFF`](codiff.f.md#codiff).

- **`hle`**: a length scale ("characteristic velocity length scales," CODIFF's comment), `(JSON)`; set to 0 at every interface by [`CODIFF`](codiff.f.md#codiff) (its assignments are commented out); written by [`CHECKJ`](checkj.f.md#checkj) as "LENGTH."
- **`ves`**: the Eddington–Sweet circulation velocity, $`\mathrm{cm\,s^{-1}}`$, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc); read by `CODIFF`, `CHECKJ`, [`PUTSTORE`](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377), [`STITCH`](stitch.f.md#stitch). *Name:* V, Eddington–Sweet.
- **`ves0`**: the previous iteration's `VES`, `(JSON)`; saved by `VCIRC` from the second iteration on, which averages old and new.
- **`vgsf`**: the Goldreich–Schubert–Fricke velocity, $`\mathrm{cm\,s^{-1}}`$, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc). *Name:* V, GSF.
- **`vgsf0`**: the previous iteration's `VGSF`, `(JSON)`; saved by `VCIRC`.
- **`vmu`**: the $`\mu`$-current velocity, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc); read by `CODIFF`, `CHECKJ`. *Name:* V, $`\mu`$.
- **`vss`**: the secular-shear velocity, $`\mathrm{cm\,s^{-1}}`$, `(JSON)`; set by [`VCIRC`](vcirc.f.md#vcirc). *Name:* V, Secular Shear.
- **`vss0`**: the previous iteration's `VSS`, `(JSON)`; saved by `VCIRC`.

## TEMP_MOD

Physics at each shell for rotational mixing: specific heat, mean molecular weight, a density derivative, the radiative diffusivity and the viscosity; [`HPOINT`](hpoint.f.md#hpoint) saves them as the start-of-step values and [`MIDMOD`](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) interpolates.

- **`cp`**: $`c_P`$ (`QCP`), $`\mathrm{erg\,g^{-1}\,K^{-1}}`$, `(JSON)`; set by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191); read by [`VISCOS`](viscos.f.md#viscos).
- **`hamu`**: the mean molecular weight $`\mu`$ of a fully ionized gas, $`\mu_\mathrm{ion}\mu_e/(\mu_\mathrm{ion}+\mu_e)`$, `(JSON)`; set by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191); read by [`GETW`](getw.f.md#getw).
- **`sqdt`**: $`\partial\ln\rho/\partial\ln T`$ (`QDT`), `(JSON)`; set by [`PHYSIC`](https://github.com/yreclab/yrec/blob/9568e13/src/physic.f#L3-L191). *Name:* S (stored) + `QDT`.
- **`thdif`**: the radiative diffusivity $`16\sigma T^3/(3\kappa\rho^2 c_P)`$, $`\mathrm{cm^2\,s^{-1}}`$, `(JSON)`; set by [`VISCOS`](viscos.f.md#viscos). *Name:* THermal DIFfusivity.
- **`visc`**: the kinematic viscosity, radiative plus molecular, $`\mathrm{cm^2\,s^{-1}}`$, `(JSON)`; set by [`VISCOS`](viscos.f.md#viscos). *Name:* VISCosity.

## TRIDI_MOD

A tridiagonal system $`a_i u_{i-1} + b_i u_i + c_i u_{i+1} = d_i`$ and its solution, shared between the routines that set up the implicit steps of rotational mixing and those that solve them.

- **`a`**: the sub-diagonal $`a_i`$, `(JSON)`; set by [`DCOEFT`](dcoeft.f.md#dcoeft), [`CCOEFT`](ccoeft.f.md#ccoeft) and [`GETQUA`](getqua.f.md#getqua).
- **`b`**: the diagonal $`b_i`$, `(JSON)`; set like `A`.
- **`c`**: the super-diagonal $`c_i`$, `(JSON)`; set like `A`.
- **`d`**: the right-hand side $`d_i`$, `(JSON)`; set like `A`.
- **`gama`**: the Thomas algorithm's work array, `(JSON)`; set and read by the solvers ([`TRIDIA`](tridia.f.md#tridia), [`CTRIDI`](ctridi.f.md#ctridi), `GETQUA`); `DCOEFT` also uses it as work space. *Name:* $`\gamma`$.
- **`u`**: the solution $`u_i`$, `(JSON)`; set by [`TRIDIA`](tridia.f.md#tridia), [`CTRIDI`](ctridi.f.md#ctridi) and [`GETQUA`](getqua.f.md#getqua); read by `TRIDIA`, [`MIXCOM`](https://github.com/yreclab/yrec/blob/9568e13/src/mixcom.f#L2-L203) and `GETQUA`.

## VFACT_MOD

Factors at each interface from which the circulation velocities and the stability criteria of rotational mixing are computed, set by [`SETUPV`](https://github.com/yreclab/yrec/blob/9568e13/src/setupv.f#L3-L467) once per step and used by [`VCIRC`](vcirc.f.md#vcirc) (symbols as in `TAUKH_MOD` above).

- **`fact1`**: $`1/[(\partial\ln\rho/\partial\ln T)\,\max(\nabla_\mathrm{ad}-\nabla, 10^{-3})]`$, of the Eddington–Sweet velocity `VES` = `FACT1`·`FACT2`·$`\Omega^2`$ ("Endal and Sofia paper II"), `(JSON)`; read by `VCIRC`, also for the $`\mu`$ currents.
- **`fact2`**: $`(\nabla_\mathrm{ad}/g)\,\eta\,(\epsilon - L/m)`$, the other factor of `VES`, `(JSON)`; read by `VCIRC`.
- **`fact3`**: $`|H_T r|`$, for the Goldreich–Schubert–Fricke velocity, `(JSON)`; read only in `VCIRC`'s commented-out lines.
- **`fact4`**: $`\frac{r^2}{Gm\rho}(P - aT^4/3)/\sqrt g`$, of the "fictitious $`\mu`$ currents" (Kippenhahn, IAU 66), `(JSON)`; read by `VCIRC`.
- **`fact5`**: the Richardson criterion of the secular shear with $`\mu`$ gradients, $`\frac{\rho g^2}{P\,\Delta\ln P}\cdot\frac{p_r-1}{1+3p_r}`$ with $`p_r = aT^4/(3P)`$, `(JSON)`; read by `VCIRC`.
- **`fact7`**: the terms of order $`d\Omega/dr`$ (Zahn and Maeder 1998), computed only with `LDIFAD`, `(JSON)`; read by `VCIRC`.
- **`fact8`**: a second term of order $`d\Omega/dr`$, always 0 (its formulas are commented out), `(JSON)`; read by `VCIRC`.

## ZLAOL_MOD

The LAOL89 opacity table for pure metals ("pure Z," "DBG 12/95"), as read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74), used at high $`Z`$ and $`T`$ when `LPUREZ` is set.

- **`numrhoz`**: the number of densities in the table (at most 104); read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74). *Name:* NUMber of RHO, Z table.
- **`numtz`**: the number of temperatures in the table (at most 52); read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74). *Name:* NUMber of T, Z table.
- **`zolaol`**: the opacity $`\kappa`$ at each density and temperature (not a logarithm; 0 where the table has no entry), `(104,52)`; read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74). *Name:* Z, O (opacity), LAOL.
- **`zorho`**: the density grid $`\rho`$ (not a logarithm), `(104)`; read by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74). *Name:* Z, O, RHO.
- **`zot`**: the temperature grid, read as $`T`$ by [`RDZLAOL`](https://github.com/yreclab/yrec/blob/9568e13/src/rdzlaol.f#L6-L74) and replaced by $`\log T`$ in place by [`ZSULAOL`](zsulaol.f.md#zsulaol), `(52)`. *Name:* Z, O, T.

## ZSLAOL_MOD

The density splines of the pure-metal LAOL89 opacity table, one natural cubic spline of $`\log\kappa`$ against $`\log\rho`$ per temperature, set by [`ZSULAOL`](zsulaol.f.md#zsulaol) and read by [`GTPURZ`](gtpurz.f.md#gtpurz).

- **`numrsz`**: the number of nonzero entries at each temperature, or 0 when there are fewer than four (no spline), `(52)`. *Name:* NUMber of Rho, Spline, Z.
- **`zsdorl`**: the spline's second derivatives, from [`CSPLINE`](cspline.f.md#cspline), `(104,52)`.
- **`zslaoll`**: $`\log\kappa`$ at the table's nonzero entries, `(104,52)`. *Name:* Z, Spline, LAOL, Log.
- **`zsrhol`**: $`\log\rho`$ at those entries, `(104,52)`. *Name:* Z, Spline, RHO, Log.

## Namelist members of PARMIN alone

These members of the two namelists are held by no module: [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) declares them, reads them, and passes them on. The files' paths are read with `{YREC_INPUT}`, `{YREC_START}`, and `{YREC_OUTPUT}` replaced.

- **`descrip`**: two lines describing the run; default blank. *In pyrec's YAML:* `run: description`.
- **`kindrn`**: the kind of each card (run): 1 evolve, 2 rescale, 3 rescale and evolve, `(50)`, one value a kind card; default 1; copied into `IRESCA`. *In pyrec's YAML:* `run: kind`.
- **`rsclm`**: if positive, rescale to this mass, in $`M_\odot`$, `(50)`, one value a kind card; default 0; copied into `RESCAL(1)`. *In pyrec's YAML:* `run: rescale_mass` (M_sun).
- **`rsclx`**: if positive, rescale to this hydrogen mass fraction, `(50)`, one value a kind card; default 0; copied into `RESCAL(2)`. *In pyrec's YAML:* `run: rescale_x` (mass fraction).
- **`rsclz`**: if positive, rescale to this metallicity, `(50)`, one value a kind card; default 0; copied into `RESCAL(3)`. *In pyrec's YAML:* `run: rescale_z` (mass fraction).
- **`rsclcm`**: if positive, rescale to this core mass, in $`M_\odot`$ (core helium burning only), `(50)`, one value a kind card; default 0; copied into `RESCAL(4)`. *In pyrec's YAML:* `run: rescale_core_mass` (M_sun).
- **`anewcp`**: the species that `LNEWCP` sets, by name (such as `LI7`); default blank. *In pyrec's YAML:* `run: set_species_name`.
- **`atmp`**: how `XNEWCP` is given, `'ABS'` for a mass fraction, anything else for an abundance relative to hydrogen; default blank. *In pyrec's YAML:* `composition: abundance_scale`.
- **`amix`**: the preset CNO mixture of `ISETMIX` = 1: `GS98`, `AAG21`, `M22P`, `M22M`, or `CUS` for `FRAC_C`, `FRAC_N`, and `FRAC_O`; default `GS98`. *In pyrec's YAML:* `network: cno_mixture`.
- **`aiso`**: the preset isotope mixture of `ISETISO`; default `L21`. *In pyrec's YAML:* `composition: isotope_mixture`.
- **`awind`**: the wind law: `K97`, `V13`, or `CUS`, which takes `PMMA`, `PMMB`, `PMMC`, `PMMD`, and `PMMM` as given; default `K97`. *In pyrec's YAML:* `mass_loss: wind_law`.
- **`alfa`**: the exponent of the legacy wind law (`LMWIND` off); with `AWIND` = `K97`, `PMMM` = `ALFA`/3; default 1.5. *In pyrec's YAML:* `mass_loss: kawaler_exponent`.
- **`fk`**: the scale factor of the wind's torque; default 1.0. *In pyrec's YAML:* `mass_loss: braking_factor`.
- **`wmax_sun`**: the wind's saturation rate in units of the Sun's rotation rate; below 1000, `WMAX` = `WMAX_SUN`·`PMMSOLW` (with `LMWIND`); default 1000, which leaves `WMAX` as given. *In pyrec's YAML:* `mass_loss: saturation_omega_solar` (Omega_sun).
- **`ffirst`**: the path of the starting model. *In pyrec's YAML:* `files: first_model`.
- **`flast`**: the path of the last converged model. *In pyrec's YAML:* `files: last_model`.
- **`fliv95`**: the path of the atomic opacity table. *In pyrec's YAML:* `opacity: interior_table`.
- **`falex06`**: the path of the molecular opacity table. *In pyrec's YAML:* `opacity: molecular_table`.
- **`fpurez`**: the path of the pure-metal (and helium) opacity table. *In pyrec's YAML:* `opacity: pure_z_table`.
- **`fcondopacp`**: the path of Potekhin's conductive opacity table. *In pyrec's YAML:* `opacity: conductive_table`.
- **`fopale06`**: the path of the OPAL 2006 equation of state. *In pyrec's YAML:* `eos: opal2006_table`.
- **`fscvh`**: the path of the SCV equation of state, hydrogen. *In pyrec's YAML:* `eos: scv_hydrogen_table`.
- **`fscvhe`**: the path of the SCV equation of state, helium. *In pyrec's YAML:* `eos: scv_helium_table`.
- **`fscvz`**: the path of the SCV equation of state, metals. *In pyrec's YAML:* `eos: scv_metals_table`.
- **`ffermi`**: the path of the Fermi integrals. *In pyrec's YAML:* `eos: fermi_table`.
- **`fatm`**: the path of Kurucz's model atmospheres. *In pyrec's YAML:* `atmosphere: kurucz_table`.
- **`fallard`**: the path of Allard's model atmospheres. *In pyrec's YAML:* `atmosphere: allard_table`.
- **`ftrack`**: the path of the track, one line a model. *In pyrec's YAML:* `files: track`.
- **`fshort`**: the path of the run's numerics. *In pyrec's YAML:* `files: short`.
- **`fstor`**: the path of the stored models. *In pyrec's YAML:* `files: store`.
- **`fmilne`**: the path of the Milne-invariant output. *In pyrec's YAML:* `files: milne`.
- **`fsound`**: the path of the sound speed; default `Csound.dat`. *In pyrec's YAML:* `files: sound_speed`.
- **`fpmod`**: the path of the pulsation output, interior. *In pyrec's YAML:* `files: pulsation_model`.
- **`fpenv`**: the path of the pulsation output, envelope. *In pyrec's YAML:* `files: pulsation_envelope`.
- **`fpatm`**: the path of the pulsation output, atmosphere. *In pyrec's YAML:* `files: pulsation_atmosphere`.
- **`fstch`**: the path of the stitched model. *In pyrec's YAML:* `files: stitched`.
- **`fmodpt`**: the path of the full output. *In pyrec's YAML:* `files: full`.
- **`fsnu`**: the path of the neutrino output, and a solar calibration's summary. *In pyrec's YAML:* `files: solar_neutrinos`.
- **`fscomp`**: the path of the extended composition; opened, no longer written. *In pyrec's YAML:* `files: extended_composition`.
- **`fdebug`**: the path of the debugging output. *In pyrec's YAML:* `files: debug`.
