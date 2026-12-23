## Explanation

**Purpose.** The entry point of the neutrino-loss routines added by Grant Newsham (9/06). It sets up a four-species composition (hydrogen, helium, $`^{12}\mathrm{C}`$, $`^{16}\mathrm{O}`$) and returns the neutrino energy-loss rate `SNU` with its derivatives with respect to temperature and density, `DSNUDT` and `DSNUDD`.

**How it fits.**
- **Inputs:** $`T`$ ($`\mathrm{K}`$) and $`\rho`$ ($`\mathrm{g\,cm^{-3}}`$), unlogged; $`X`$, $`Y`$; `ZC` and `ZO`, which [ENGEB](engeb.f.md#engeb) sets to $`^{12}\mathrm{C}`$ + $`^{13}\mathrm{C}`$ and $`^{16}\mathrm{O}`$ + $`^{18}\mathrm{O}`$.
- **Who calls it:** only [ENGEB](engeb.f.md#engeb), when `LNULOS1` is set and $`\log T`$ is above the cutoff `TCUT(5)`. ENGEB uses $`-`$`SNU` as the loss and turns the derivatives into logarithmic ones.
- **What it calls:** [NULOSSES](https://github.com/yreclab/yrec/blob/9568e13/src/nulosses.f#L19-L58).
- **Outputs:** `SNU`, `DSNUDT`, `DSNUDD`. The units are those of [SNEUT](https://github.com/yreclab/yrec/blob/9568e13/src/sneut.f#L2-L1358) (probably $`\mathrm{erg\,g^{-1}\,s^{-1}}`$, as in the Timmes codes it comes from; not stated here).
- **Modules:** none.

**The method.** Nuclei with $`(A, Z)`$ = (1, 1), (4, 2), (12, 6), (16, 8), mass fractions $`(X, Y, X_\mathrm{C}, X_\mathrm{O})`$; everything else is done in `NULOSSES`.

The rest of $`Z`$ is added too.
