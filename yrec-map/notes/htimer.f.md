## Explanation

**Purpose.** `HTIMER` sets the time step of the next model. Several criteria each propose a step, and it takes the most restrictive one (its comment): structure changes ([`PTIME`](https://github.com/yreclab/yrec/blob/9568e13/src/ptime.f#L6-L138): the change of $`T`$, $`P`$, $`r`$ and $`L`$ at any point since the previous model), angular-velocity changes for rotating models ([`WTIME`](wtime.f.md#wtime): the largest fractional change of $`\Omega`$), hydrogen burning ([`XTIME`](xtime.f.md#xtime): the hydrogen burnt in the core, or in the shell once the core is exhausted), helium burning ([`YTIME`](ytime.f.md#ytime): the helium burnt in the core, or in the shell once the core is exhausted; in a core denser than $`10^5\,\mathrm{g\,cm^{-3}}`$, the triple-$`\alpha`$ rate at the temperature maximum) and, since 04/14, the motion of the model in the envelope-fitting "triangle" ([`ENTIME`](entime.f.md#entime): the change of $`\log T_\mathrm{eff}`$ and $`\log L`$); and the step may not grow by more than a factor `ATIME(13)` from the previous one (default 1.5, "originally = 1.5" by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)'s comment; under its newer name `TIME_MAX_DT_FRAC`, also 1.5, when [REMAP](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) applies the newer names).

**How it fits.**
- **Who calls it:** the main program, [main.f](main.f.md#file-level): at the start of each kind card, and after each converged model to set the next step. main.f always passes $`|\Delta t|`$ after a model (`DELTS = DABS(DELTS)`), and makes the step negative itself before a relaxation step.
- **Inputs:** the previous step `DELTS` (s); the model (`HD`, `HL`, `HS1`, `HS2`, `HT`, `HP`, `HR`, `HCOMP`, `OMEGA`, `M`, `TEFFL`); `JCORE`, `JXMID`, `JXBEG` (core and burning-shell indices); `TLUMX` (the luminosities by source, in solar units: elements 1–4 hydrogen burning, 5 helium burning, 7 the gravitational term); the age `DAGE` ($`\mathrm{Gyr}`$); the run number `NK`.
- **Outputs:** the new `DELTS` (s), `DELTSH` (= `DELTS`, except on the relaxation branch, where it is left as passed unless the final-age cut applies), `DDAGE` (the step in years), and `DWMAX` (from `WTIME`: the largest change in $`\Omega`$, used by the rotational-mixing routines to set their number of substeps).
- **Modules:** [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279) holds the settings: `ATIME` (the step controls, formerly `/CTLIM/`); per run, `SETDT` for a fixed step and `ENDAGE` for a final age, and the stop values for the central abundances `END_DCEN`, `END_XCEN`, `END_YCEN` (since 10/24, which is why `LENDAG` alone no longer means a stop age); `LPTIME` (formerly `/CT3/`; `HTIMER` can switch it off; default true, set by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)'s namelist or by [`REMAP`](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L7-L297) from `LSTRUCT_TIME`; main.f restores it at each solar-calibration cycle); `LTRIST` (the triangle governor, formerly `/GOVS/`) and `LROT` (formerly `/ROT/`). [`RUNLOOP_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/runloop_mod.f#L55-L70) holds the per-run flags `LSETDT` (fixed step) and `LENDAG` (final age); with `SETDT` and `ENDAGE` these were `/SETT/`, set by [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) and shared with main.f, [`CALCAD`](calcad.f.md#calcad), [`CHKSCAL`](chkscal.f.md#chkscal), [`SETCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setcal.f#L2-L103), [`SETSCAL`](https://github.com/yreclab/yrec/blob/9568e13/src/setscal.f#L7-L143). [`CONSTANTS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/constants_mod.f#L37-L75) gives `CSECYR` (seconds per year).

**The method.**
1. A negative `DELTS` means the model is being relaxed, not evolved: skip to the end.

    > **Question** ([lines 85–89](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L85-L89); [lines 211–213](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L211-L213); [main.f, lines 1101–1107](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1101-L1107)). **The relaxation branch.** The comment says a negative `DELTS` marks a model being relaxed, but main.f passes `DABS(DELTS)` after every model, so the branch can only be reached at the first call of a kind card (with the step from `STARIN`); relaxation steps otherwise go through all the criteria. The routine also returns `ABS(DELTS)`, and the `ENDAGE` truncation applies to every branch. Is the negative branch still needed?

2. A fixed step for this run (`LSETDT(NK)`): $`\Delta t`$ = `SETDT(NK)` years, skip to the end.
3. If $`\log T_c \gt{} 7.1`$ and the gravitational luminosity `TLUMX(7)` is negative, switch the structure criterion off (`LPTIME` = false) for the rest of the job. Its comment is cut short ("this is done when"); the purpose is in REMAP's comment, "this is used only in the pre-MS and disabled for MS stars automatically," and in the documentation of `LSTRUCT_TIME`, "disabled once Lgrav<0 (minimum radius, close to ZAMS)" (settled from the code and the documentation, Nov 9, 2026: [lines 96–104](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L96-L104); [remap.f, lines 283–285](https://github.com/yreclab/yrec/blob/9568e13/src/remap.f#L283-L285)).

    > **Question** ([lines 98–104](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L98-L104); [main.f, line 391](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L391); [main.f, line 1215](https://github.com/yreclab/yrec/blob/9568e13/src/main.f#L1215)). **The `LPTIME` switch-off lasts for the job.** Once off, `LPTIME` stays off for all later kind cards of the job; main.f restores it only at each solar-calibration cycle. Should a later kind card that starts again from a pre-main-sequence model turn it back on, and should it stay off through the subgiant branch, where the structure changes fast?

4. Collect the proposals, each $`10^{20}\,\mathrm{s}`$ when not applicable or turned off: $`\Delta t_P`$ from `PTIME` (if `LPTIME`), $`\Delta t_\Omega`$ from `WTIME` (if rotating), $`\Delta t_H`$ from `XTIME` (if the H-burning luminosity exceeds $`10^{-34}`$), $`\Delta t_{He}`$ from `YTIME` (likewise for He), $`\Delta t_E`$ from `ENTIME` (if `LTRIST` and not `LPTIME`). The structure and rotation proposals ($`\Delta t_P`$, $`\Delta t_\Omega`$) below $`1\,\mathrm{s}`$ are replaced by $`10^{20}`$ ("a zero timestep in the model will fritz out the code"); the others are not checked (for `ENTIME`, see bug 1).

    > **Question** ([lines 134–153](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L134-L153); [xtime.f, lines 65–68](https://github.com/yreclab/yrec/blob/9568e13/src/xtime.f#L65-L68); [ytime.f, lines 122–127](https://github.com/yreclab/yrec/blob/9568e13/src/ytime.f#L122-L127); [ytime.f, lines 171–173](https://github.com/yreclab/yrec/blob/9568e13/src/ytime.f#L171-L173)). **Unchecked burning proposals.** The core branches of `XTIME` and `YTIME` divide by `HL(JCORE)` without checking its sign (YTIME's shell branch does check it), and HTIMER does not protect $`\Delta t_H`$ and $`\Delta t_{He}`$ against values below $`1\,\mathrm{s}`$, so a zero or negative luminosity at `JCORE` would give a negative or infinite step, which passes through the minimum (and comes out as its absolute value at the end). Can `HL(JCORE)` be zero or negative while the central $`X`$ is at least `ATIME(1)`, or in a helium-burning core?

    > **Question** ([line 136](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L136); [line 146](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L146); [line 112](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L112)). **Thresholds.** The cut $`10^{-34}\,L_\odot`$ for "no burning" and $`10^{20}\,\mathrm{s}`$ for "no limit" are hard-coded. Are they meant to stay fixed, or should they be settings?

5. The new step:
   
   $$\displaystyle \Delta t = \min\left(f\\,\Delta t\_\mathrm{prev},\ \Delta t\_H,\ \Delta t\_{He},\ \Delta t\_\Omega,\ \Delta t\_P,\ \Delta t\_E\right),\qquad f = \texttt{ATIME(13)},$$
   
   leaving out the first term when $`\Delta t_\mathrm{prev} \le 1\,\mathrm{s}`$.
6. At the end: $`\Delta t \leftarrow |\Delta t|`$, `DDAGE` $`= \Delta t/`$`CSECYR`; if the run stops at an age (`LENDAG(NK)` and `ENDAGE(NK)` > 0), shorten the step so that the age does not pass `ENDAGE` (in years; the age `DAGE` is in $`\mathrm{Gyr}`$).

**Design.** The switch-off of `LPTIME` changes a module flag (a namelist setting) permanently, and is announced with a bare `WRITE(*,…)`. A block of commented-out code ("Grant added") once tightened `ATIME(5)` and `ATIME(6)` with the helium luminosity.

**From YREC's documentation.** [Physics Options](https://yrec.readthedocs.io/en/latest/namelist_physics.html) (Timestep criteria): `LTRIST` "restricts the timestep during the Hertzsprung gap"; in the code it keeps the model from moving more than `TRIDT` in $`\log T_\mathrm{eff}`$ or `TRIDL` in $`\log L`$ in a step (the size of the envelope triangle), at any phase, when the structural criterion (`LPTIME`, `LSTRUCT_TIME`) is off. The step limits `ATIME` are documented under their newer names on [REMAP's page](remap.f.md); `ENDAGE` ([Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html)) ends a run at an age.

## Bugs, by priority

1. **(harmless in the runs)** **A zero previous step passes through the envelope-triangle criterion.** ([lines 158–162](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L158-L162); [lines 171–182](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L171-L182); [entime.f, lines 92–95](https://github.com/yreclab/yrec/blob/9568e13/src/entime.f#L92-L95)) ENTIME returns `DELTS/FAC` with `FAC` $`\ge 1/`$`ATIME(13)`, so a previous step of 0 (or under $`1\,\mathrm{s}`$) gives an `EDELT` of at most `ATIME(13)` times it. Unlike `PDELT` and `DELTSW` ([line 116](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L116); [line 131](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L131)), it is not replaced by $`10^{20}`$, and when the previous step is at most $`1\,\mathrm{s}`$ the minimum ([line 181](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L181)) takes it: The next step is again under $`1.5\,\mathrm{s}`$, or 0 for every later model. This needs `LTRIST` (off by default) with `LPTIME` off.

    **A possible fix:**

    ```diff
    --- a/src/htimer.f
    +++ b/src/htimer.f
    @@ -155,11 +155,15 @@
     C  04/14 JVS ADDED TIMESTEP GOVERNOR BASED ON THE SIZE OF THE ENVELOPE
     C  TRIANGLE. TIMESTEPS ARE RESTRICTED SUCH THAT THE MODEL DOES NOT MOVE
     C  MORE THAN TRIDL OR TRIDT
    +C 11/09/26 KC via Claude
    +C code changed to set the envelope-triangle timestep arbitrarily large
    +C when it is below 1 s, as is done for PDELT and DELTSW.
           IF(LTRIST .AND. .NOT. LPTIME) THEN
            CALL ENTIME(DELTS,HL,TEFFL,M,EDELT)
           ELSE
            EDELT = 1.0D20
           ENDIF
    +      IF(EDELT.LT.1.0D0)EDELT=1.0D20
     
     C     LIMIT INCREASE IN TIME STEP FROM ONE MODEL TO THE NEXT FOR MODELS
     C     WITH A NON-ZERO TIMESTEP.
    ```

    **Checked by running YREC** (Nov 9, 2026, the two $`1\,M_\odot`$ runs repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The envelope-triangle step was computed in 10 of 34 runs (26 of YREC's cases, from $`0.04`$ to $`9\,M_\odot`$, with rotation, settling, and helium burning, and 8 made-up ones), up to 8,572 times per run (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`), always with `LTRIST` on and after `LPTIME` had been switched off. It came out below $`1\,\mathrm{s}`$ in one run only, a made-up one (`testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` with Reimers mass loss, `LMDOT` and `LREIMER` on), 919 times: The previous step was already $`0.0020`$ to $`0.0046\,\mathrm{s}`$, and `EDELT`, $`0.0026`$ to $`0.0060\,\mathrm{s}`$, kept the next one as small, so the star's age stayed at its starting $`9.864\,\mathrm{Gyr}`$. That run stops with a convergence failure, with the fix or without it, after the same 919 models at the same age; the harness finds the track and the stored model identical, and the track does not differ at any common age. The fix does not change how the run ends. Intent: The guard after `PTIME` and `WTIME` says "A ZERO TIMESTEP IN THE MODEL WILL FRITZ OUT THE CODE" ([lines 114–116](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L114-L116)); the `EDELT` line, added later ("04/14 JVS"), has none.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

2. **(harmless in the runs)** **A negative hydrogen-burning step becomes the largest step.** ([lines 136–143](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L136-L143); [line 176](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L176); [line 213](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L213); [xtime.f, lines 65–67](https://github.com/yreclab/yrec/blob/9568e13/src/xtime.f#L65-L67)) For a star whose central $`X`$ is at least `ATIME(1)`, XTIME returns the time to burn `DX` of hydrogen at the luminosity of the core's edge, `DELTSH = (6.00D18/CLSUN)*(HS1(JCORE)/HL(JCORE))*DX`. Where that luminosity is negative, as at the center of a contracting model that loses energy there, so is the step. The structure and rotation steps are replaced by $`10^{20}`$ when they are below $`1\,\mathrm{s}`$ ([line 116](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L116); [line 131](https://github.com/yreclab/yrec/blob/9568e13/src/htimer.f#L131)), but the burning steps are not: The minimum takes the negative one, and `DELTS = ABS(DELTS)` at label 310 turns it into a step larger than any other, which only the end age then caps. This is where the retry of $`7.5\times10^{9}\,\mathrm{yr}`$ comes from that `KNOWN_ISSUES.md`, issue 46, calls "suspicious for a retry and worth checking" in `testsuite/Test_m0p03feh+0p0GS98_allard_15Gyr`: The step retry restores the saved step and halves it, as it should, and the saved step was already $`1.5\times10^{10}\,\mathrm{yr}`$.

    **A possible fix:**

    ```diff
    --- a/src/htimer.f
    +++ b/src/htimer.f
    @@ -151,6 +151,15 @@
           ELSE
            DELTSY = 1.0D20
           ENDIF
    +C 12/17/26 KC via Claude
    +C code changed to take a burning time step that is not positive as no
    +C limit, as the structure and rotation time steps are taken above:
    +C XTIME's core criterion divides by the luminosity at the core's edge,
    +C which is negative in a contracting model whose center loses energy,
    +C and MIN below then took the negative step, which ABS at label 310
    +C turned into a step larger than any other.
    +      IF(DELTSH.LE.0.0D0) DELTSH = 1.0D20
    +      IF(DELTSY.LE.0.0D0) DELTSY = 1.0D20
     
     C  04/14 JVS ADDED TIMESTEP GOVERNOR BASED ON THE SIZE OF THE ENVELOPE
     C  TRIANGLE. TIMESTEPS ARE RESTRICTED SUCH THAT THE MODEL DOES NOT MOVE
    ```

    **Checked by running YREC** (Dec 17, 2026, at 9568e13, gfortran 13.2; `testsuite/Test_m0p03feh+0p0GS98_allard_15Gyr`, a $`0.03\,M_\odot`$ brown dwarf that `KNOWN_ISSUES.md` expects to stop on a convergence failure): Built as the references are (`-O3`), the case stops at model 258 after five retries of 168 to $`10.5\,\mathrm{yr}`$, and no step is negative. Built with fused multiply-add (`-O3 -mfma -ffp-contract=fast`, the reproducer of issue 45's Apple Silicon builds), it retries at models 244, 246, and 254, and then at model 257 with steps of $`7.49\times10^{9}`$ down to $`4.68\times10^{8}\,\mathrm{yr}`$, where it stops: the sequence of issue 46, two models earlier. With HTIMER's criteria printed in that build, the step is set by the structure up to model 255; then PTIME gives $`1.509\times10^{9}\,\mathrm{s}`$, the previous step times `ATIME(13)` $`2.55\times10^{9}\,\mathrm{s}`$, and XTIME $`-1.712\times10^{18}\,\mathrm{s}`$, with `JCORE` = 1 and `HL(1)` $`= -1.05\times10^{-8}\,L_\odot`$; the hydrogen-burning luminosity is $`1.97\times10^{-4}\,L_\odot`$, above the $`10^{-34}`$ that lets XTIME run. It is the only negative step of the run. With the fix, the same build has the same retries at models 244, 246, and 254, no such step, and stops at model 260 after five retries of 10.9 down to $`0.68\,\mathrm{yr}`$. So the run ends on its convergence failure either way, within two models of where the reference build ends. Built as the references are, the fixed code gives every output file of the test suite's 56 cases and of the 9 made-up cases as the unfixed code does (the run folders' paths and the version line masked): In these builds, no case reaches a negative burning step. The helium-burning line is there for the same reason, though no run has shown a negative step from YTIME; the example cases were not run with the fix.

### HTIMER

Minimum over the step criteria (above), with fixed-step, relaxation and final-age special cases.
