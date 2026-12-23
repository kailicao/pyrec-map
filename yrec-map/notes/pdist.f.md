## Explanation

**Purpose.** Decides when to write a model for pulsation calculations: it "calculates the distance the star has travelled in the HR diagram; if far enough, output pulsation model." When the accumulated distance passes a threshold, it opens three new output files named after the run and the model number, and sets `LPULSE` so that the output routines write the model to them.

**How it fits.**
- **Inputs:** the previous point (`POL1` $`=\log L`$, `POT1` $`=\log T_\mathrm{eff}`$, `POA1` = age) and the running total `POLEN`; the current `BL` ($`\log L/L_\odot`$), `TEFFL`, `MODELN`, the run index `NK` and the age `DAGE` (arguments); the weights `POA`, `POB`, `POC` and the threshold `POMAX` in [NMLPAR_MOD](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279) (namelist `CONTROL`, read by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)); the base file names `FPMOD`, `FPENV`, `FPATM` (arguments, since MHP 8/25).
- **Who calls it:** the main program in [main.f](main.f.md), after each model when `LPOUT` is set.
- **Outputs:** `POLEN` and the previous point updated; `LPULSE` in `NMLPAR_MOD`; the units `IOPMOD`, `IOPENV`, `IOPATM` (from [IOUNITS_MOD](https://github.com/yreclab/yrec/blob/9568e13/src/iounits_mod.f#L19-L54)) opened as `<FPMOD>NN_MMMM` and so on, with `NN` = `NK` (the main program's loop over runs, `DO 200 NK = 1, NUMRUN`) and `MMMM` the model number; a line to `IOWR` and `ISHORT`. While `LPULSE` is true, [WRTMOD](wrtmod.f.md#wrtmod) writes the model to `IOPMOD` and passes `LPULPT` on to [ENVINT](envint.f.md#envint), which writes the atmosphere and envelope to `IOPATM` and `IOPENV` from the points [QATM](https://github.com/yreclab/yrec/blob/9568e13/src/qatm.f#L6-L125) and [QENV](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136) store.

    > **Question** ([line 94](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L94); [line 103](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L103); [line 112](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L112)). **`STATUS='NEW'`.** The files are opened as new, so rerunning a model sequence in the same directory stops at the first existing pulsation file. Is the stop meant to protect earlier pulsation files, or should they be opened with `STATUS='UNKNOWN'` (and rewound), as PARMIN opens the other outputs?


**The method.** The squared step in the HR diagram and in age, with weights $`a, b, c`$, is accumulated:
```math
\ell^2 \mathrel{+}= (a\,\Delta\log L)^2 + (b\,\Delta\log T_\mathrm{eff})^2 + (c\,\Delta t)^2 .
```
When $`\ell^2 \ge`$ `POMAX`, the files are opened and $`\ell^2`$ is reset to zero; otherwise the three units are closed and `LPULSE` is set false.

**`POMAX` bounds a squared distance.** `POLEN` adds the squares of the weighted steps, $`(\mathtt{POA}\,\Delta\log L)^2 + (\mathtt{POB}\,\Delta\log T_\mathrm{eff})^2 + (\mathtt{POC}\,\Delta\mathrm{age})^2`$ ([lines 76–79](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L76-L79); printed as "LEN SQ"), and is compared with `POMAX` ([line 83](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L83)), so the default `POMAX` = 0.1 means a distance of about 0.32. YREC's documentation describes none of `POMAX`, `POA`, `POB`, and `POC`; it could say that the threshold is a squared distance.

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html) (Output): `LPULSE` writes pulsation output, to `FPMOD` (the interior), `FPENV` (the envelope) and `FPATM` (the atmosphere), and needs `LSTATM` and `LSTENV` for the outer two; `IPVER` chooses its format.

## Bugs, by priority

1. **(wrong output)** **Two different lines under the same labels.** ([lines 119–122](https://github.com/yreclab/yrec/blob/9568e13/src/pdist.f#L119-L122)) The same format writes the step's differences (`TM1`–`TM3`) to `IOWR` but their weighted squares (`TMP1`–`TMP3`) to `ISHORT`, under the same labels "D L," "D Te," "D AGE," so the two files disagree and the `ISHORT` line is mislabeled. Only with `LPOUT` (off by default).

    **A possible fix:** a choice for the developers: write the same quantities to both units, or give the weighted squares their own labels.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Not reached in any of 34 runs: 26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones. PDIST runs only with `LPOUT` on; its default is false, no case sets it, and no document offers it. `LPOUT` is in the namelist group that PARMIN reads ([parmin.f, line 355](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L355)), so any case with it on reaches this line at every model. The fix (measurement only: the differences written to `ISHORT` as well) was not run. Intent: none found.

    **Run again** (Dec 22, 2026, at 9568e13, on OSC's Cardinal cluster). With `LPOUT` on in `testsuite/Test_m0p3feh+0p0GS98_base_ZAMS` (made-up case [`pdist-1`](https://kailicao.github.io/pyrec-map/bugs/namelists/pdist-1.html)), the line is written at every model, and the two units disagree from the second one on: The screen gives "D L=-1.851E-02  D Te=-5.910E-03," the `.short` file "D L= 3.426E-04  D Te= 3.493E-03" under the same labels. Nothing computed reads either line.
