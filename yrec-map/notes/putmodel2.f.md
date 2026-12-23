## Explanation

**Purpose.** Writes a stellar model to a text file in the "MODEL2" format (LLP 4/16/03), which YREC can read back as a starting model.

**How it fits.**
- **Inputs:** the model and its global quantities, as arguments: the header values (model number, number of shells `M`, mass, $`\log T_\mathrm{eff}`$, $`\log L`$, $`\log M`$, age, step, inner and outer $`\log m`$), the physics flags and labels (EOS, atmosphere, opacity, mixture strings), the luminosities by source `TLUMX`, the envelope data (`TRIT`, `TRIL`, `PS`, `TS`, `RS`, `CFENV`), and the shell arrays.
- **Who calls it:** [WRTLST](wrtlst.f.md#wrtlst), for the last model.
- **Who reads its output:** [STARIN](starin.f.md#starin), which recognizes the leading `MOD2 ` and calls [GETMODEL2](getmodel2.f.md#getmodel2).
- **Output:** the file on unit `IWRITE`; warnings to `ISHORT`.

**The format.** A header line (`MOD2 `, the number format chosen by the age's size); a line of physics flags; a `TLUMX` line of seven luminosities in $`\mathrm{erg\,s^{-1}}`$ (pp chains I, II, III, CNO, helium burning, neutrinos, gravitational contraction, by GETYREC7's comment); three `ENV` lines (negative indices if `FTRI < 0`); column titles; then one line per shell: shell, $`\log m`$, $`\log r`$, $`L`$, $`\log P`$, $`\log T`$, $`\log\rho`$, $`\Omega`$ (unlogged, a change from YREC7 files), the convection flag, and the 15 abundances.

> **Question** ([lines 90–98](https://github.com/yreclab/yrec/blob/9568e13/src/putmodel2.f#L90-L98)). **`TLUMX(8)` not written.** The eighth entry is the luminosity of $`\alpha`$ captures ([COEFFT](coefft.f.md#coefft) adds `ECA = EALPCA` to it; [CRRECT](crrect.f.md#crrect) counts it with helium burning, `TLUMX(5) + TLUMX(8)`), but only seven are checked, converted, and written, so a model read back has no $`\alpha`$-capture luminosity. Should the format carry it?


**Design.** If the largest of the luminosities is at most $`10^{20}`$, they are taken to be in solar units and multiplied by $`L_\odot`$ in a copy, `TLUMXO`, which is what is written: the caller's `TLUMX` stays as it is. $`L_\odot`$ (`CLSUN`) comes from `CONSTANTS_MOD`. The warning for the atmosphere label `' ? '` ([lines 58–62](https://github.com/yreclab/yrec/blob/9568e13/src/putmodel2.f#L58-L62)) is never written, since WRTLST, the only caller, never passes that label (settled from the code, Nov 9, 2026: [wrtlst.f, lines 93–106](https://github.com/yreclab/yrec/blob/9568e13/src/wrtlst.f#L93-L106)).
