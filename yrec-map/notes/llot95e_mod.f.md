## Explanation

**Purpose.** `LLOT95E_MOD` holds the OPAL95 opacity table interpolated to the surface composition (one $`X`$ and $`Z`$), and that $`X`$, shared by 3 routines. It replaces `COMMON/LLOT95E/` (MHP via Claude, 10/14/26), with its member `XTAB` renamed `XOP95` (a name collision resolved before the conversion). The table dimensions `NUMT` = 70, `NUMD` = 19 are `PRIVATE`.

**What its variables hold, who sets them, who reads them.**
- `CAPPAE(NUMT,NUMD)`: $`\log\kappa`$ on the ($`\log T`$, $`\log R`$) grid at $`X`$ = `XOP95` and $`Z`$ = `ZTAB` ([`LLOT95_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/llot95_mod.f#L23-L35)), interpolated in $`X`$ (four points) by [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), which [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95) and [`SURFOPAC`](surfopac.f.md#surfopac) call with the envelope's $`X`$. Read by [`OP952D`](https://github.com/yreclab/yrec/blob/9568e13/src/op952d.f#L6-L76) (interpolation in $`T`$ and $`R`$).
- `XOP95`: the $`X`$ of that table, set by `OP95XTAB`; read by [`GETOPAL95`](getopal95.f.md#getopal95), which uses the 2D interpolation when the local $`X`$ and $`Z`$ match the table's to $`10^{-4}`$.

**Design.** A blanket `USE LLOT95E_MOD`.
