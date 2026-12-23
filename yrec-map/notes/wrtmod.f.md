## Explanation

**Purpose.** `WRTMOD` writes extra profiles of one model: with `LSOUND`, a sound-speed and structure table (to the units `IMODPT` and `ISOUND`, the file `Csound.dat`); with `LSTATM`, `LSTENV` or `LPULSE`, an envelope integrated again for printing; and with `LPULSE`, a model for pulsation codes on `IOPMOD`, in one of three versions (`IPVER`).

**How it fits.**
- **Inputs:** the model (arguments: `M`, `JENV`, `HCOMP`, `HS1`, $`\log\rho`$, $`L`$, $`\log P`$, $`\log r`$, $`\log T`$, `MODEL`, $`\log L`$, $`\log T_\mathrm{eff}`$, `FP`, `FT`, $`\log m`$ `HS`, the age, the mixing length `CMIXL` and the star's mass `XMSOL`, a snapshot of `SMASS` taken by the main program), and through modules the per-shell physics: $`\Gamma_1`$ and the switch `LSOUND` (`SOUND_MOD`), the pulsation derivatives `PQDP`, `PQDT`, … (`PULSE1_MOD`), energy rates, opacity and gradients (`SCRTCH_MOD`), `STOTAL` (`COMP_MOD`), and the namelist switches and integration steps (`LSTORE`, `LSTATM`, `LSTENV`, `LPULSE`, `IPVER`, `SPOTF`, `SPOTX`, `ATMSTP`, `ENVSTP`, … in `NMLPAR_MOD`; formerly `CCOUT`, `PULSE`, `SPOTS`, `ENVGEN`, `INTATM`, `INTENV`).
- **Who calls it:** [PUTSTORE](https://github.com/yreclab/yrec/blob/9568e13/src/putstore.f#L13-L377) (when the atmosphere or envelope is stored) and [WRTOUT](wrtout.f.md#wrtout) (for pulsation output between stored models).
- **What it calls:** [ENVINT](envint.f.md#envint), which itself prints the envelope and atmosphere (and the pulsation envelope with `LPULPT`).
- **Outputs:** `IMODPT`, `ISOUND` (the file `FSOUND`, `Csound.dat` by default, opened once by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500)), `IOPMOD`, and the envelope printed by `ENVINT`.

**The method.**
1. **Sound speed** (`LSOUND`). For each shell, with $`V = G m \rho/(P r)`$ and $`U = 4\pi\rho r^3/m`$: $`r/R_\odot`$, $`m/M_\odot`$, $`m/r^3`$ (solar units), $`V/\Gamma_1`$, $`\Gamma_1`$,
   
   $$\displaystyle A = -V/\Gamma\_1 + V\left(\frac{\partial\ln\rho}{\partial\ln P} + \nabla\\,\frac{\partial\ln\rho}{\partial\ln T}\right)$$
   
   (the code's `XX4`; probably the buoyancy term, by its form), $`U`$, and $`c_s = \sqrt{\Gamma_1 P/\rho}`$ in $`\mathrm{km/s}`$. Between shells it also writes $`dP/dr`$-like and $`d\rho/dr`$-like terms (`QPR`, `QDR`) and their differences scaled by $`\Gamma_1 P\,\Delta r`$ and $`\rho\,\Delta r`$.

    > **Question** ([line 141](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L141); [line 143](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L143)). **`Csound.dat`'s header.** The header line is written again at every call to the file `PARMIN` opened once, so a run that writes several models repeats it between their tables, with no model number or age. Is the repeated header meant to separate the models, and should it say which model follows?

2. **Envelope.** The integration steps are set to the output steps, `ENVINT` integrates from the surface to the last shell's pressure (for a spotted star at the ambient temperature, as in [starin.f](starin.f.md)), and the steps are restored afterwards.
3. **Pulsation model** (`LPULSE`). A header (`LPULSE` alone), then, only when both `LPULSE` and `LSTORE` are set, for each shell in the list `ID(1..IDM)`: $`\log r`$, $`m/M`$, $`L`$, $`\log T`$, $`\log\rho`$, $`\log P`$, $`\epsilon`$, $`\kappa`$ and the derivatives, in format 1, 2 or 3 (version 3 adds three columns for the MLT quantities, written as zeros).

**For users** (from YREC's [Quick Start](https://yrec.readthedocs.io/en/latest/quickstart.html)). With `LPULSE`, the pulsation output: the interior model on `IOPMOD` (`.pmod`, written here) and the envelope and atmosphere on `IOPENV` and `IOPATM` (`.penv`, `.patm`, written by [`ENVINT`](envint.f.md#envint) when called from here); the Quick Start names the last `.atm`, the test suite's namelists `.patm`. `IMODPT` is the `.full` file (`FMODPT`).

> **Question** ([line 155](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L155); [line 177](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L177)). **The deprecated `.full` file.** YREC's Quick Start lists `.full` (`FMODPT`) as a deprecated output, and the test suite's namelists say "No longer used," but PARMIN still opens it (and writes the run's description to it), and WRTMOD (with `LSOUND`), [`CHECKJ`](checkj.f.md#checkj) and [`SECULR`](https://github.com/yreclab/yrec/blob/9568e13/src/seculr.f#L6-L532) still write to it. Should these writes be removed, or should the documentation say what the file now holds?

## Bugs, by priority

4. **(never occurred)** **`LPRT` may be unset.** ([line 192](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L192); [envint.f, line 206](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L206); [envint.f, line 222](https://github.com/yreclab/yrec/blob/9568e13/src/envint.f#L222)) `LPRT` is a local, set to true only if `LSTORE`, and never set false; otherwise `ENVINT` gets its `SAVE`d or undefined value, which decides whether it prints the envelope and atmosphere. With the usual zero-filled storage it is false, which matches the design (the pulsation model, too, needs `LSTORE`, [line 292](https://github.com/yreclab/yrec/blob/9568e13/src/wrtmod.f#L292)), so this is correct today but rests on the compiler.

    **A possible fix:**

    ```diff
    --- a/src/wrtmod.f
    +++ b/src/wrtmod.f
    @@ -189,7 +189,9 @@
     C  PRINTING OUT THE RESULTS.
     C  SET UP FLAGS AND COUNTERS.
            LSBC0 = .FALSE.
    -       IF(LSTORE)LPRT = .TRUE.
    +C 11/09/26 KC via Claude
    +C code changed to set LPRT on every call, not only when LSTORE.
    +       LPRT = LSTORE
            KATM = 0
            KENV = 0
            KSAHA = 0
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): not reached. The line ran in 10 runs (1,186 to 1,701 times a run in the nine with `LPULSE`), always with `LSTORE` on, so `LPRT` was set every time. Not run: `LPULSE` with `LSTORE` off, which none of YREC's cases uses. Intent: none found.

### WRTMOD

Extra profiles of one model: sound-speed table, a reprinted envelope, and the pulsation model (whose shell list is currently undefined).
