## Explanation

**Purpose.** This file computes the conductive opacity for a mixture of hydrogen, helium and metals from Potekhin's conductivity tables ("based on Chris Burke's conductive opacity code," LLP 5/31/04). [GETOPAC](getopac.f.md#getopac) then adds it to the radiative opacity in harmonic sum.

**How it fits.**
- **Inputs:** the arguments `DL` ($`\log\rho`$), `TL` ($`\log T`$), `X`, `Z`, and `FXION`, the ionization fractions (of H; of He singly and doubly).
- **Who calls it:** [GETOPAC](getopac.f.md#getopac), when the Potekhin option (`LcondOpacP`) is on.
- **What it calls:** [CONDOPACP](condopacp.f.md#condopacp), for $`Z_\mathrm{ion}`$ = 1, 2 and 8.
- **Outputs:** `OC` and `OCL` (the conductive opacity and its log), `QODC`, `QOTC` (its derivatives in $`\log\rho`$ and $`\log T`$), and `LCONDO` (true if computed). If `LCONDO` is false, GETOPAC falls back to the Hubbard–Lampe formula or uses no conductive opacity.

**The method.**
1. Number fractions of H, He and metals (taken as oxygen, $`A = 16`$), $`w_k = (X_k/A_k)/\sum_j(X_j/A_j)`$, then weighted by ionization: $`w_\mathrm{H} f_\mathrm{H^+}`$, $`w_\mathrm{He}(f_\mathrm{He^+} + 2f_\mathrm{He^{2+}})/2`$; metals are taken as fully ionized.

    > **Question** ([lines 30–40](https://github.com/yreclab/yrec/blob/9568e13/src/condopacpint.f#L30-L40)). **Weights by number of ions.** The comment says the weights count only charged atoms; for helium the weight $`(f_1 + 2f_2)/2`$ mixes ion number and charge. Is this what Chris Burke's code did?

2. Inside $`3 \le \log T \le 9`$, $`-6 \le \log\rho \le 9.75`$: the conductivity $`K_k`$ of each pure composition from CONDOPACP, combined as
   
   $$\displaystyle \frac{1}{K} = \sum\_k \frac{w\_k}{K\_k},$$
   
   and the conductive opacity
   
   $$\displaystyle \kappa\_\mathrm{cond} = \frac{16\\,\sigma\\,T^3}{3\\,\rho\\,K}, \qquad \log\kappa\_\mathrm{cond} = -3.5194 + 3\log T - \log\rho - \log K,$$
   
   with $`\log(16\sigma/3) = -3.5194`$ in cgs. Its derivatives are $`\partial\log\kappa/\partial\log\rho = -1 - \partial\log K/\partial\log\rho`$ and $`\partial\log\kappa/\partial\log T = 3 - \partial\log K/\partial\log T`$.
   These limits are the table's edges (see the suspected bug 1 of [CONDOPACP](condopacp.f.md#condopacp), [condopacp.f, lines 99–109](https://github.com/yreclab/yrec/blob/9568e13/src/condopacp.f#L99-L109), for the upper ones).

    > **Question** ([line 21](https://github.com/yreclab/yrec/blob/9568e13/src/condopacpint.f#L21); [line 41](https://github.com/yreclab/yrec/blob/9568e13/src/condopacpint.f#L41); [line 58](https://github.com/yreclab/yrec/blob/9568e13/src/condopacpint.f#L58)). **The metals.** All metals are represented by $`Z_\mathrm{ion} = 8`$ with $`A = 16`$ and full ionization; the comment justifies this by their low abundance. Fine for the Sun; for metal-rich or evolved cores (C/O), is it adequate?

3. Below $`\log\rho = -6`$, where $`\log R = \log\rho - 3(\log T - 6) \ge 0`$ (so only for $`\log T \lt{} 4`$): evaluate at $`\log\rho = -6`$ and extrapolate linearly in $`\log\rho`$ with the hydrogen table's slope; $`\partial\log\kappa/\partial\log T`$ is hydrogen's alone, at $`\log\rho = -6`$.
4. Elsewhere, `LCONDO` stays false, and `OC` is left at $`10^{9.9998}`$ with `QODC = QOTC = OC`; GETOPAC then either returns before using them ($`\log T \lt{} 4.2`$, or low density) or replaces them with the Hubbard–Lampe formula.

## Bugs, by priority

4. **(harmless in the runs)** **The step of the extrapolation is reversed.** ([line 112](https://github.com/yreclab/yrec/blob/9568e13/src/condopacpint.f#L112)) `OCL = OCL + QODC*(-6.0D0-DL)` adds the slope times $`(-6 - \log\rho)`$, where a linear extrapolation from $`\log\rho = -6`$ adds the slope times $`(\log\rho + 6)`$; the extrapolated opacity moves the wrong way as the density falls. The path: `LcondOpacP`, $`\log\rho \lt{} -6`$ and $`\log R \ge 0`$, so only for $`\log T \lt{} 4`$ (cool surface layers).

    **A possible fix:**

    ```diff
    --- a/src/condopacpint.f
    +++ b/src/condopacpint.f
    @@ -109,7 +109,9 @@
                OCL = -3.5194D0+3.0D0*TL+6.0D0-CONDL
                QODC = -1.0D0-QODC
                QOTC = 3.0D0-QOTC
    -           OCL = OCL + QODC*(-6.0D0-DL)
    +C 11/09/26 KC via Claude
    +C code changed to extrapolate from log rho = -6 down to DL.
    +           OCL = OCL + QODC*(DL+6.0D0)
                OC = 10.0D0**OCL
                LCONDO=.TRUE.
              END IF
    ```

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): The step ran in 21 of the 33 runs (from 41,369 to 3.6 million times a run), and the extrapolation went the wrong way by more than $`0.01\,\mathrm{dex}`$ in nearly every call (3,629,479 of 3,630,172 in `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS`). With the fix, the brown dwarf `examples/run_from_dbl_to_zams/Test_m0040_feh0_noGS_ZAMS` moves by up to $`9.5\times10^{-5}`$ $`\mathrm{dex}`$ in $`\log L`$ and $`7.6\times10^{-6}`$ $`\mathrm{dex}`$ in $`\log T_c`$, against $`2.5\times10^{-5}`$ and $`1.5\times10^{-6}`$ for the null change: four to five times the noise, so small, and not clearly real (748 models in both). The track of `testsuite/Test_m0p3feh+0p0GS98_scv_ZAMS` is identical with the fix. The extrapolated opacity is wrong in nearly every call, silently, but even the brown dwarf, which takes the path most often (3.2 million times), shows no change clearly above the noise. Intent: none found.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). In `testsuite/Test_m0p1feh+0p0GS98_spot25_ZAMS`, the pressure at the photosphere moves by up to $`1.2\times10^{-6}\,\mathrm{dex}`$, against $`1.2\times10^{-8}`$ in four null changes, and in `testsuite/Test_m0p3feh+0p0GS98_spot25_ZAMS` by $`2\times10^{-7}`$, against $`4\times10^{-8}`$; nothing else moves by a clear margin: real, but far too small to matter. The track is identical in 5 of the ten, and the change stays within three times that of the null changes in `testsuite/Test_solarM22M_difkur`, `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`, and `testsuite/Test_solarGS98_difrotmixper18p4d1p0`.

### CONDOPACPINT

Conductive opacity for an H/He/metal mixture: harmonic sum of Potekhin's conductivities for $`Z_\mathrm{ion}`$ = 1, 2, 8 weighted by ionized number fractions, then $`\kappa_\mathrm{cond} = 16\sigma T^3/(3\rho K)`$; linear extrapolation below $`\log\rho = -6`$.
