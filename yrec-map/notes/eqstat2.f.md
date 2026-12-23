## Explanation

**Purpose.** `EQSTAT2` is the core of YREC's equation of state: it chooses among, and blends, the Yale Saha solver, the relativistic degenerate gas, the SCV tables and the OPAL 2006 table, depending on temperature, density and the run's settings. Its header calls it "the old EOS routine"; since 2006 the code calls it through [EQSTAT](eqstat.f.md#eqstat).

**How it fits.**
- **Who calls it:** `EQSTAT` (once or five times per call, see there) and [CALCAD](calcad.f.md#calcad) directly.
- **Inputs:** `TL`, `PL`, `X`, `Z`, `LDERIV`, `LATMO`; `DL` as a starting guess.
- **What it calls:** [EQSAHA](eqsaha.f.md#eqsaha) (Saha ionization), [EQSCVE](eqscve.f.md#eqscve) (SCV tables), [EQRELV](eqrelv.f.md#eqrelv) (fully ionized, degenerate gas), and for OPAL [OEQOS06](https://github.com/yreclab/yrec/blob/9568e13/src/oeqos06.f#L30-L132) with [EQBOUND06](eqbound06.f.md#eqbound06).
- **Outputs:** as listed in `EQSTAT`: $`T`$, $`P`$, $`\rho`$, $`\beta`$, the ionization fractions, $`\mu`$ terms, $`\eta`$, $`Q_{\rho T}`$, $`Q_{\rho P}`$, $`c_P`$, $`\nabla_\mathrm{ad}`$ and their derivatives.
- **Modules:** `NMLPAR_MOD` (the namelist settings: the flag `LOPALE06`, `LSCV`, `TSCUT`, the temperature below which Saha is solved, and `LDIFZ`, metal diffusion); `COMP_MOD` (the envelope composition `XENV`, `ZENV`, `AMUENV`, `FXENV`, set in [STARIN](starin.f.md#starin)); `CONSTANTS_MOD` (constants: $`\ln 10`$, $`R`$ as `CGAS`, $`a/3`$ as `CA3`); `IOUNITS_MOD` (`ISHORT`).

**The method.**
1. **Composition.** `AMU` $`=\sum_i X_i/A_i`$ (ions per unit mass, in units of $`1/m_\mathrm{H}`$) and the number fractions `FX` of 12 species (Na, Al, Mg, Fe, Si, C, H, O, N, Ar, Ne, He; atomic weights in `ATOMW2`) are rescaled from the envelope values. Without metal diffusion, any change in $`Z`$ is taken as carbon ("ASSUME EXCESS Z(METALS) IS IN THE FORM OF CARBON(12)"); with it, all metals scale together by $`Z/Z_\mathrm{env}`$.
2. **Radiation.** $`1-\beta = aT^4/(3P)`$; then `BETA14` is redefined as $`4(1-\beta)/\beta`$ (with $`1-\beta`$ capped at 1). This is the radiation term of the gas's response to temperature: for an ideal gas with radiation, $`Q_{\rho T} = -(4-3\beta)/\beta = -1 - 4(1-\beta)/\beta`$, and [EQSAHA](eqsaha.f.md#eqsaha) builds its $`Q_{\rho T}`$ (`QDT = -1 - BETA14 - …`, the last term from ionization), $`c_P`$ and their derivatives on it. After an OPAL result `BETA14` is set to $`1-\beta`$ instead ([line 334](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L334), [line 348](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L348)), which would be wrong in these formulas, but no caller reads the `BETA14` it gets back: `EQSAHA` receives it within this call, before the OPAL step, and the callers of `EQSTAT` and `EQSTAT2` only declare it and pass it on (settled from the code, Nov 9, 2026: [line 165](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L165), [lines 182–184](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L182-L184), [lines 311–358](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L311-L358)).

    > **Question** ([lines 159–164](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L159-L164)). **Negative $`\beta`$.** When radiation pressure exceeds $`P`$, the routine writes a message and continues with $`\beta \lt{} 0`$ (so `BETAI` and `BETA14` are negative too). Should it stop, or tell the caller?

3. **Fully ionized gas** ($`\log T \ge`$ `TSCUT`): [EQRELV](eqrelv.f.md#eqrelv) alone, with $`\mu_e^{-1} = 0.9921X + 0.4995(1-X)`$ and $`R/\mu = R(\mu_\mathrm{ion}^{-1} + \mu_e^{-1})`$.
4. **Partial ionization** ($`\log T \lt{}`$ `TSCUT`): `EQSAHA`, and if `LSCV` is set, `EQSCVE`, which overwrites $`\rho`$ and the first derivatives where its table covers the point. A block after it would compute the SCV second derivatives numerically, but `LSCVD` is set to false just before it, so it never runs: unused? ([lines 189–241](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L189-L241); see bug 1).

    Where SCV supplies $`\rho`$, `RMU`, `EMU` and the second derivatives still come from `EQSAHA` ([lines 181–187](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L181-L187); [eqsaha.f, lines 194–195](https://github.com/yreclab/yrec/blob/9568e13/src/eqsaha.f#L194-L195)), so below the transition band $`\mathcal{R}/\mu`$ is not $`\beta P/(\rho T)`$ there: [EQSCVE's question 1](eqscve.f.md#q1).

5. **Transition band** (`TSCUT` − 0.5 < $`\log T`$ < `TSCUT`): `EQRELV` is also called, and the two are blended with a smooth step. With $`w = 2(\mathrm{TSCUT} - \log T)`$, between 0 and 1,
   
   $$\displaystyle W(w) = w^3(6w^2 - 15w + 10),\qquad q = q\_\mathrm{rel} + W\\,(q\_\mathrm{Saha} - q\_\mathrm{rel})$$
   
   for $`\log\rho`$, the ionization fractions and the derivatives; then $`R/\mu = \beta P/(\rho T)`$ and $`\mu_e^{-1}`$ follows. Two gaps in the blend of the second derivatives are known to the developers (`KNOWN_ISSUES.md`, section 40, "EOS second derivatives"): The differences are not formed for `QDTT` and `QDTP`, so they come out as $`q_\mathrm{rel} + W\,q_\mathrm{Saha}`$ ([lines 255–256](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L255-L256), [lines 277–285](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L277-L285), [lines 298–299](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L298-L299)), and the term from $`dW/d\log T`$ is left out (`WT1`, commented out, [line 276](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L276)). The same section records that the converged models are unaffected; what suffers is the rate and robustness of the Newton iteration.
6. **OPAL.** If `LOPALE06` is set and the point is in the table's rough range ($`1870 \le T \le 2\times10^8\,\mathrm{K}`$, $`\log\rho \le 7`$), OPAL's values replace the above, or are blended with them by the weight $`f`$ from `EQBOUND06`:
   
   $$\displaystyle q = q\_\mathrm{Yale} + f\\,(q\_\mathrm{OPAL} - q\_\mathrm{Yale})$$
   
   for $`\log\rho`$, $`\beta`$, the $`\mu`$ terms, $`Q_{\rho T}`$, $`Q_{\rho P}`$, $`c_P`$ and $`\nabla_\mathrm{ad}`$. OPAL gives no second derivatives, so those stay from the Yale/SCV result. If OPAL fails (alternate return) or the point is out of its table, the routine exits with the Yale/SCV result. At the end the routine restores `Z` from its copy `Z0` ([line 91](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L91), [line 362](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L362)), but nothing changes `Z`: no statement here, and neither `OEQOS06` nor `EQSCVE` (or `EQSCVG`) assigns it (settled from the code, Nov 9, 2026: [oeqos06.f, line 91](https://github.com/yreclab/yrec/blob/9568e13/src/oeqos06.f#L91), [oeqos06.f, line 122](https://github.com/yreclab/yrec/blob/9568e13/src/oeqos06.f#L122)): unused?

    > **Question** ([lines 311–312](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L311-L312)). **Hard-coded OPAL range.** The rough range ($`1870 \le T \le 2\times10^8\,\mathrm{K}`$, $`\log\rho \le 7`$) is hard-coded; the real edges are checked in `EQBOUND06`. Is this range still needed, and is it right for the 2006 table?

    > **Question** ([lines 117–152](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L117-L152); [lines 344–355](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L344-L355)). **The OPAL table's heavy-element mixture.** The Yale EOS takes its 12 species from the envelope's `FXENV`, with any excess $`Z`$ as carbon; the OPAL 2006 table (`FOPALE06`, `EOSOPAL06Z0.016492` in the documentation's example) is computed for one fixed mixture. In the ramp the two are averaged. Which mixture is the OPAL table for, and do the `FX` fractions match it? If not, the ramp blends two compositions; the effect on $`P`$ is small (the documentation notes that $`P`$ hardly depends on the metals), but it would show in $`\nabla_\mathrm{ad}`$ and $`c_P`$ across the ramp.


**From YREC's documentation.** [Microphysics in YREC](https://yrec.readthedocs.io/en/latest/microphysics.html) describes the layers: OPAL (`LOPALE06`, the 2006 tables, Rogers & Nayfonov [2002](https://ui.adsabs.harvard.edu/abs/2002ApJ...576.1064R), valid for $`3.3 \lt{} \log T \lt{} 8.3`$ with a density edge; "strongly recommended," although off by default), then SCV (`LSCV`, from three tables for pure H, He and metals, combined in a thermodynamically consistent way; the metal table was made with YREC's own EOS), then YREC's own EOS, with a ramp near the edge of the OPAL tables. With both on, SCV is used only outside OPAL; a full SCV calculation needs OPAL off and SCV on. OPAL assumes a fixed heavy-element mixture, so settling does not change $`Z`$ in it (a minor effect, since $`P`$ hardly depends on the metals). YREC's own EOS assumes full ionization above $`\log T`$ = `TSCUT` (default 6.0); the documentation warns not to change it, since the Saha equation for H and He fails at high density. YREC's semi-analytic derivatives are used for the structure equations even where a table gives the pressure.

> **Question** ([nmlpar_mod.f, line 122](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L122)). **The documentation's removed options.** The microphysics page (`docs/source/microphysics.md`, lines 29–51) still describes `LOPALE`, `LOPALE01` and `FOPALE` (the 1996 and 2002 OPAL EOS) and the MHD EOS (`FMHD1`–`FMHD7`), none of which the code has; it calls `LOPALE06` "strongly recommended" and says "We should alter the defaults to make LOPALE06 = TRUE," while its default is still false. Should the page be updated, and the default changed?

**What the code uses.** The documentation's last sentence holds for the second derivatives only: where OPAL applies, its own first derivatives ($`Q_{\rho T}`$, $`Q_{\rho P}`$, $`c_P`$, $`\nabla_\mathrm{ad}`$) replace or are blended with the Yale ones (step 6), and SCV's replace them where its tables cover the point (step 4). Beyond OPAL's range ($`T \gt{} 2\times10^8\,\mathrm{K}`$ or $`\log\rho \gt{} 7`$) only `EQRELV` applies: full ionization, relativistic degenerate electrons, and, as its one Coulomb term, the Debye–Hückel correction when `LDH` is set (as in every test-suite run; see [EQRELV](eqrelv.f.md#eqrelv) for its defaults). Of the 51 test-suite runs, 45 set `LOPALE06` and 47 `LSCV`.

> **Question** ([lines 167–177](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L167-L177); [eqrelv.f, lines 179–185](https://github.com/yreclab/yrec/blob/9568e13/src/eqrelv.f#L179-L185)). **The EOS beyond OPAL's range.** Above $`2\times10^8\,\mathrm{K}`$ or $`\log\rho \gt{} 7`$ only `EQRELV` applies, whose only non-ideal term is Debye–Hückel, a weak-coupling correction. Is that adequate for the advanced stages the test suite runs (the runs to the end of core helium burning, `…_TAHB`), where a reader would expect a strong-coupling (ion-sphere or one-component-plasma) term?

## Bugs, by priority

1. **(cannot be reached)** **A dead block with unset variables.** ([lines 189–241](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L189-L241)) `LSCVD` is set to false just before the block that would compute the SCV second derivatives numerically, so it never runs. If it were switched on, it would be wrong: Both temperature calls write `QDT1`, `QCP1`, `DELA1` ([line 208](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L208), [line 213](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L213)), so `QDT2`, `QCP2`, `DELA2` are never set before they are used ([lines 215–217](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L215-L217)), and `DL1`, `D1` are never initialized.

    **A possible fix:** a choice for the developers: delete the block, or, to keep it, write the second temperature call into `QDT2`, `QDP2`, `QCP2`, `DELA2` and start `DL1`, `D1` from `DL`, `D`.

    **Checked by running YREC** (Nov 9, 2026; a line added at each suspected path counted how often it was taken, the outputs otherwise unchanged). The block's counting line never fired in the 34 cases run, and cannot: `LSCVD` is set false at [line 189](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L189), just before the test at [line 190](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L190). No fix was run, since deleting or repairing a block that never runs changes nothing. Intent: The comment at [line 189](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L189), "Do not do SCV derivatives," shows that the block was switched off on purpose; the errors inside it are not explained.

2. **(changes results, large)** **OPAL's equation of state keeps its table's Z in a helium-burning core.** ([lines 311–314](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L311-L314); [esac06.f, line 258](https://github.com/yreclab/yrec/blob/9568e13/src/esac06.f#L258)) The OPAL 2006 table is computed for one $`Z`$, the envelope's, and `ESAC06` takes it from the table, whatever the point's $`Z`$ is. In a helium-burning core, where $`Z`$ rises to 1 as helium turns to carbon and oxygen, OPAL's result, which replaces the Yale EOS's up to $`2\times10^8\,\mathrm{K}`$, stays that of helium: The ions grow fewer, and their pressure does not fall. The Yale EOS beneath takes the excess $`Z`$ as carbon ([line 139](https://github.com/yreclab/yrec/blob/9568e13/src/eqstat2.f#L139)), and the opacities interpolate toward pure metals above $`Z = 0.1`$ ([GTPURZ](gtpurz.f.md)). YREC's documentation calls the table's fixed $`Z`$ a minor effect, of settling, which it is in an envelope.

    **A possible fix:** leave OPAL out above $`Z = 0.1`$, where the opacities change too. It switches from one EOS to the other at the core's edge, where the two agree on helium to 0.0005 dex in density; a table for each $`Z`$, or OPAL's result times the ratio of the Yale EOS's at the two compositions, would be smoother; pyrec has the second as an option, `HeliumCoreEOS`, whose density is within 0.005 dex of MESA's at every Z: The four cases below take 120, 115, 86, and 2.8 Myr with it, and 126, 120, 86, and 2.8 Myr with MESA's equation of state.

    ```diff
    --- a/src/eqstat2.f
    +++ b/src/eqstat2.f
    @@ -308,7 +308,10 @@
     C code changed to remove the OPAL 1995/2001 equations of state
     
     C 2006 OPAL eqos  LLP 10/13/2996
    -      IF(LOPALE06)THEN
    +C 12/22/26 KC via Claude
    +C code changed to keep the Yale EOS where helium has burned to metals:
    +C the OPAL table holds one Z, and ESAC06 uses it whatever Z is here.
    +      IF(LOPALE06 .AND. Z.LE.1.0D-1)THEN
           IF(T.GE.1.870D3 .AND. T.LE.200D6 .AND. DL.LE.7.0D0)THEN
              CALL OEQOS06(TL,T,PL,P,D10o,Doo,X,Z,BETAo,BETAIo,
          1   BETA14o,RMUo,AMUo,EMUo,QDTo,QDPo,QCPo,DELAo,*998)
    ```

    **How the code itself shows it.** At $`\log P = 20.217`$ and $`\log T = 8.073`$, the center of a $`1\,M_\odot`$ star that burns helium, `EQSTAT2` with OPAL gives $`\log\rho = 4.3088`$ at $`X = 0`$ and every $`Z`$ from 0.019 to 1. The Yale EOS gives 4.3083 at $`Z = 0.019`$, 4.3530 at 0.5, and 4.4040 at 1, denser by 25%.

    **Checked by running YREC** (Dec 22, 2026), on the four cases of the test suite that burn helium to its end and were run with the fix. Core helium burning is shorter by 24% to 48%:

    | Case | From the start of helium burning to the case's end [Myr] | With the null change | With the fix |
    |---|---|---|---|
    | `Test_m0p95feh+0p0_GN93_TAHB` | 218.1 | 212.7 | 114.4 |
    | `Test_m1p0feh+0p0_GN93_TAHB` | 212.3 | 212.3 | 114.4 |
    | `Test_m3p0feh+0p0GS98_std25_ZAHB` | 136.7 | 136.7 | 87.6 |
    | `Test_m9p0feh+0p0GS98_base_TAHB` | 3.7 | 3.7 | 2.8 |

    The helium core at the end is lighter with the fix: 0.497 instead of 0.709 $`M_\odot`$ at $`1\,M_\odot`$, 0.609 instead of 0.842 at $`3\,M_\odot`$, and 2.49 instead of 2.66 at $`9\,M_\odot`$. log L there is lower by 0.86, 0.67, and 0.05 dex.

### EQSTAT2

Chooses and blends the equations of state by regime (method above): composition, radiation, Saha or SCV below `TSCUT`, the relativistic gas above it with a smooth-step blend between, and OPAL 2006 on top where its table covers the point.
