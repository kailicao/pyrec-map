## Explanation

**Purpose.** `QENVMIX_MOD` relays the mixing-length parameter from [`ENVINT`](envint.f.md#envint) to [`QENV`](https://github.com/yreclab/yrec/blob/9568e13/src/qenv.f#L6-L136). Shared by 2 routines. Since `CMIXL` became an argument (9/24/26), QENV must pass it on to [`TPGRAD`](tpgrad.f.md#tpgrad), but QENV's argument list cannot change, since it is also called as the `DERIV` callback of [`BSSTEP`](bsstep.f.md#bsstep) and [`MMID`](https://github.com/yreclab/yrec/blob/9568e13/src/mmid.f#L8-L55) (QENV's comment). The relay was a `COMMON/QENVMIX/` first, then this module (MHP via Claude, 10/14/26).

**What its variables hold, who sets them, who reads them.**
- `CMIXLQ`: the mixing-length parameter $`\alpha`$, set to `ENVINT`'s argument `CMIXL` on every entry to `ENVINT`; read by `QENV`, which passes it to `TPGRAD`.
