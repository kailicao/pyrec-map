## Explanation

**Purpose.** The thermal neutrino energy-loss rate of stellar matter, from the analytic fits of Itoh et al. ([1996](https://ui.adsabs.harvard.edu/abs/1996ApJS..102..411I), ApJS 102, 411), with its derivatives with respect to temperature, density, mean atomic weight and mean charge. Five processes are summed: pair annihilation, plasmon decay, the photoneutrino process, bremsstrahlung and recombination. The routine is written in a different style from the rest of YREC (lower case, `implicit none`, `c..` comments); it is probably an import of a widely used public routine, our inference.

**How it fits.**
- **Who calls it:** [`NULOSSES`](https://github.com/yreclab/yrec/blob/9568e13/src/nulosses.f#L19-L58), which first computes $`\bar A`$ and $`\bar Z`$ from the mass fractions (`AZBAR`); `NULOSSES` is called by [`NEUTRINO`](https://github.com/yreclab/yrec/blob/9568e13/src/neutrino.f#L12-L66), which [ENGEB](engeb.f.md#engeb) calls only when `LNULOS1` is set ([engeb.f, lines 1256–1260](https://github.com/yreclab/yrec/blob/9568e13/src/engeb.f#L1256-L1260)). `LNULOS1` is off by default ([nmlpar_mod.f, line 246](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L246); a legacy option in the documentation, "Use Itoh et al. (1996) neutrino loss rates"), but 710 of the 965 namelists in the repository that set it turn it on, with the comment "recommended to be set to TRUE" (settled from the code, Nov 9, 2026).
- **What it calls:** [`IFERMI12`](ifermi12.f.md#ifermi12) (the inverse Fermi–Dirac integral of order 1/2, to get the electron chemical potential) and [`ZFERMIM12`](zfermim12.f.md#zfermim12) (the integral of order −1/2, for its derivative), in the recombination part.
- **Inputs:** `temp` ($`T`$, $`\mathrm{K}`$), `den` ($`\rho`$, $`\mathrm{g\,cm^{-3}}`$), `abar` ($`\bar A`$), `zbar` ($`\bar Z`$).
- **Outputs:** `snu`, the total loss in $`\mathrm{erg\,g^{-1}\,s^{-1}}`$, and its derivatives `dsnudt`, `dsnudd`, `dsnuda`, `dsnudz`. No COMMON blocks.

**The method.** Below $`T = 10^7\,\mathrm{K}`$ everything is zero. Otherwise, with $`Y_e = \bar Z/\bar A`$, $`T_9 = T/10^9\,\mathrm{K}`$, $`\lambda = T_9/5.9302`$ (that is, $`kT/m_ec^2`$, `xl`) and $`\xi = (\rho Y_e/10^9)^{1/3}/\lambda`$ (`zeta`), each process follows the equations of Itoh et al. that the comments cite:
- **Pair** (eqs. 2.5–2.8): $`Q_\mathrm{pair} = \tfrac12\bigl[C_+ + C_-\,q_\mathrm{pair}\bigr]\,g(\lambda)\,e^{-2/\lambda}\,f_\mathrm{pair}`$, where, with $`n`$ = `xnufam` neutrino flavors,
  
  $$\displaystyle C\_\pm = C\_V^2 \pm C\_A^2 + (n-1)\bigl(C\_V'^2 \pm C\_A'^2\bigr),\qquad C\_V = \tfrac12 + 2\sin^2\theta\_W,\ C\_A = \tfrac12,\ C\_V' = 1 - C\_V,\ C\_A' = 1 - C\_A,$$
  
  ($`C_+`$ is `tfac1`, $`C_-`$ is `tfac2`, `tfac3` $`= C_-/C_+`$, `tfac4` $`= C_+/2`$, `tfac5` $`= C_-/2`$), $`g(\lambda)`$ a polynomial in $`\lambda^2`$ and $`f_\mathrm{pair}`$ a rational function of $`\xi`$ and $`\lambda`$.

    > **Question** ([line 109](https://github.com/yreclab/yrec/blob/9568e13/src/sneut.f#L109); [line 117](https://github.com/yreclab/yrec/blob/9568e13/src/sneut.f#L117)). **Number of flavors.** The comment gives "xnufam … = 3.02 plus/minus 0.005 (1998)," the code uses 3.0. Which value is meant, and should the comment say so?

- **Plasma** (eqs. 4.1–4.11): transverse and longitudinal plasmon terms with a correction factor $`f_{xy}`$.
- **Photoneutrino** (eqs. 3.2–3.8): a Fourier-type fit in $`\tau = \log_{10}(T/10^7)`$, with coefficient sets for $`10^7`$–$`10^8`$, $`10^8`$–$`10^9`$ and above $`10^9\,\mathrm{K}`$; negative results are set to zero.
- **Bremsstrahlung** (eqs. 5.1–5.26): the weakly degenerate form when $`T \gt{} 0.01\,T_F`$, with $`T_F = 5.9302\times10^9\bigl(\sqrt{1 + 1.018(\rho Y_e/10^6)^{2/3}} - 1\bigr)\,\mathrm{K}`$; otherwise the liquid-metal form "with C12 parameters (not too different for other elements)."
- **Recombination** (eqs. 6.5–6.14): with the chemical potential $`\nu`$ from $`\mathcal F_{1/2}^{-1}`$, only for $`-20 \le \nu \le 10`$.

    > **Question** ([lines 1215–1235](https://github.com/yreclab/yrec/blob/9568e13/src/sneut.f#L1215-L1235); [line 1240](https://github.com/yreclab/yrec/blob/9568e13/src/sneut.f#L1240)). **Recombination limited to $`-20 \le \nu \le 10`$.** Outside this range the recombination loss is zero. Is that a property of Itoh's fit, or a cut that could matter in degenerate cores?

The sum is converted from $`\mathrm{erg\,cm^{-3}\,s^{-1}}`$ to $`\mathrm{erg\,g^{-1}\,s^{-1}}`$ by dividing by $`\rho`$ ("comment these out to duplicate the Itoh et al. plots"), and every derivative is carried along by the chain rule.
