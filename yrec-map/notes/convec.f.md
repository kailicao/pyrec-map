## Explanation

**Purpose.** This file finds the convective and radiative regions of a model: the boundaries of each convection zone, without and with overshoot, the edge of the convective core (`JCORE`) and the base of the convective envelope (`JENV`), and the radiative regions between them. Its header stresses that overshoot here means "overmixing": overshoot shells are mixed with the convection zone but keep the radiative temperature gradient.

**How it fits.**
- **Inputs:** the arguments `LC` (convective or not, per shell, from [COEFFT](coefft.f.md#coefft) via the structure solution; set by the Schwarzschild test $`\nabla_\mathrm{rad} \gt{} \nabla_\mathrm{ad}`$ in [TPGRAD](tpgrad.f.md#tpgrad), so composition gradients play no part in the zone edges unless semiconvection, `LSEMIC` in [SCONVEC](https://github.com/yreclab/yrec/blob/9568e13/src/sconvec.f#L4-L302), is on), `M`, and the model (`HCOMP`, `HD`, `HP`, `HR`, `HS`, `HT`), which only [OVERSH](oversh.f.md#oversh) uses; the overshoot switches `LOVSTC`, `LOVSTE`, `LOVSTM` (core, envelope, intermediate zones) in [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279); the unit `ISHORT` from [`IOUNITS_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/iounits_mod.f#L19-L54).
- **Who calls it:** the main program ([main.f](main.f.md#file-level)), [MIX](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507), [GETW](getw.f.md#getw) and [OVROT](https://github.com/yreclab/yrec/blob/9568e13/src/ovrot.f#L2-L37).
- **What it calls:** [OVERSH](oversh.f.md#oversh), which moves the zone edges outward by the overshoot distance.
- **Outputs:** `MXZON0`, `NZONE0` (the zones without overshoot), `MXZONE`, `NZONE` (with overshoot, after merging zones that overlap), `MRZONE`, `NRZONE` (the radiative regions), `JCORE`, `JENV` (both before overshoot). [MIX](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) uses the zones to treat burning in radiative and convective regions differently; [OVROT](https://github.com/yreclab/yrec/blob/9568e13/src/ovrot.f#L2-L37) (which sets the flags `LCZ` from them), [ROTMIX](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) and [MIDMOD](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) also loop over the radiative regions; `JENV` is used throughout the code. The callers take the zones with overshoot, `MXZONE`, for burning and mixing; `MXZON0` (the formal zones) serves only inside, in OVERSH (its printout, and the `LINSTB` test of whether overshoot moved an edge), and `JCORE`, `JENV` are the formal edges.

**The method.**
1. Scan the shells for runs of convective shells; a run of a single shell is ignored (the test `I1.NE.I-1`). At most 11 zones: as soon as the 11th is stored, the routine prints "TOO MANY MIX ZONES" (whether or not more follow) and stops the scan.

    > **Question** ([lines 96–103](https://github.com/yreclab/yrec/blob/9568e13/src/convec.f#L96-L103)). **One-shell zones.** A single convective shell is treated as radiative (the test `I1.NE.I-1`). Is this a deliberate filter against noise in `LC`?
2. No zone: `JCORE = 1`, `JENV = M`, one radiative region. One zone covering the whole star: fully convective, `JCORE = JENV = 1`, `NRZONE = 0` (`MRZONE` is left as it was; every reader loops from 1 to `NRZONE`, so none reads it), and overshoot and merging are skipped.
3. `JCORE` is the top of a zone starting at shell 1; `JENV` the bottom of a zone ending at shell `M`.

    **The header names the zones in the reverse order.** It says `JCORE` and `JENV` are "THE EDGES OF THE SURFACE AND CENTRAL CONVECTION ZONES RESPECTIVELY" ([lines 67–69](https://github.com/yreclab/yrec/blob/9568e13/src/convec.f#L67-L69)), but the code makes `JCORE` the core's outer edge, from `MXZONE(1,2)`, and `JENV` the envelope's base, from `MXZONE(NZONE,1)` ([lines 129–150](https://github.com/yreclab/yrec/blob/9568e13/src/convec.f#L129-L150)), so the header should say "central and surface."
4. If any overshoot switch is on, call OVERSH, then merge zones whose (overshot) edges now meet, with a message to `ISHORT`.
5. The radiative regions: below the first zone, between zones, above the last (but see bug 1).

## Bugs, by priority

1. **(harmless in the runs)** **The upper edge of the last radiative region is written to the first.** ([lines 203–208](https://github.com/yreclab/yrec/blob/9568e13/src/convec.f#L203-L208)) For a radiative region above the last convection zone, the code sets `MRZONE(1,2) = M` instead of `MRZONE(NRZONE,2) = M`. When that region is the only one (a convective core under a radiative envelope), the two are the same element and nothing goes wrong. When it is the second or a later one (a radiative surface and at least two radiative regions, for example a radiative core, a thin convection zone, and a radiative surface, or a convective core, an intermediate convection zone, and a radiative surface), the top region's upper edge keeps an old value and the first region's upper edge becomes `M`. What follows: [MIX](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L26-L507) then burns the shells of the convection zones above the first region one by one, as radiative (up to the `TCUT(1)` cutoff, [mix.f, lines 249–261](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L249-L261)), before it treats each zone as a unit, which recomputes those shells from the start of the step (see below); [ROTMIX](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L5-L251) and [MIDMOD](https://github.com/yreclab/yrec/blob/9568e13/src/midmod.f#L2-L523) treat those shells as radiative too ([OVROT](https://github.com/yreclab/yrec/blob/9568e13/src/ovrot.f#L2-L37) sets the convective flags after the radiative ones, so its `LCZ` comes out right). On the default path whenever a model has a radiative surface and two or more radiative regions.

    **A possible fix:**

    ```diff
    --- a/src/convec.f
    +++ b/src/convec.f
    @@ -201,10 +201,13 @@
       110    CONTINUE
           ENDIF
     C CHECK FOR A RADIATIVE REGION ABOVE THE LAST CONVECTION ZONE.
    +C 11/09/26 KC via Claude
    +C code changed to set the upper edge of the last radiative region,
    +C MRZONE(NRZONE,2), instead of that of the first.
           IF(MXZONE(NZONE,2).LT.M)THEN
              NRZONE = NRZONE + 1
              MRZONE(NRZONE,1) = MXZONE(NZONE,2) + 1
    -         MRZONE(1,2) = M
    +         MRZONE(NRZONE,2) = M
           ENDIF
      9999 CONTINUE
     
    ```

    **Checked by running YREC** (Nov 9, 2026, the counts of `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite` repeated on Nov 10 with a private start model; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged): Of 34 runs (26 of YREC's cases, from a 0.04 $`M_\odot`$ brown dwarf and the solar models to 9 $`M_\odot`$, rotation, and helium burning, and 8 made-up ones), 7 took this branch, and in 3 the region above the last zone was the second or a later one, so the wrong element was written: 3,344 times in `testsuite/Test_m9p0feh+0p0GS98_base_TAHB`, 2,752 in `testsuite/Test_m1p0feh+0p0GS98_base_HeIgnite`, and 264 in `sample_cases/UpperMS/Sample_m9p0feh+0p0GS98_none_TAHB`, with up to 4 radiative regions. With the fix, the 9 $`M_\odot`$ helium-burning case's track and `.store` file are identical to the unfixed run's (4,582 models, the same end age), where a null change (nearly every opacity, all with $`3 \le \log T \le 9`$ and $`-6 \le \log\rho \le 9.75`$, times $`1 + 10^{-10}`$) moves $`\log L`$ by up to $`0.0988\,\mathrm{dex}`$. The reason is in MIX: The sweep of the first region stops for all regions once $`T`$ falls below `TCUT(1)` ([mix.f, lines 249–260](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L249-L260)), and [KEMCOM](kemcom.f.md#kemcom) starts every shell and zone from the start-of-step abundances `HCOMPP` ([kemcom.f, line 109](https://github.com/yreclab/yrec/blob/9568e13/src/kemcom.f#L109); [kemcom.f, line 117](https://github.com/yreclab/yrec/blob/9568e13/src/kemcom.f#L117)), so each zone's own call ([mix.f, lines 266–273](https://github.com/yreclab/yrec/blob/9568e13/src/mix.f#L266-L273)) overwrites what the sweep wrote into its shells; ROTMIX has the same lines ([rotmix.f, lines 118–142](https://github.com/yreclab/yrec/blob/9568e13/src/rotmix.f#L118-L142)). It is a wrong element, with no effect on the results today.

    **Run again** (Dec 22 and 23, 2026, at 9568e13, on ten of YREC's cases with this fix alone, every column of the track compared). The track is identical in all ten cases. (The ten are listed under [alex06tab.f, suspected bug 1](alex06tab.f.md#b1).)

### CONVEC

Finds the convection zones (without and with overshoot, merging overlaps), the radiative regions between them, and `JCORE`, `JENV`.
