## Explanation

**Purpose.** `LLOT95_MOD` holds the OPAL95 opacity tables interpolated to the current surface $`Z`$, one table for each $`X`$, and that $`Z`$, shared by 4 routines. It replaces `COMMON/LLOT95/` (MHP via Claude, 10/14/26). The table dimensions `NUMX` = 10, `NUMT` = 70, `NUMD` = 19 are `PRIVATE`, since other tables use the same names with other values.

**What its variables hold, who sets them, who reads them.**
- `CAPPA(NUMX,NUMT,NUMD)`: $`\log\kappa`$ on the ($`X`$, $`\log T`$, $`\log R`$) grid at $`Z`$ = `ZTAB`, interpolated in $`Z`$ (four points) by [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) from all the tables (`CAPPA2` in [`LLOT95A_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/llot95a_mod.f#L29-L56)).
- `ZTAB`: the $`Z`$ of those tables, set by `OP95ZTAB`.
- Read by [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), which interpolates them further to one $`X`$, [`OP953D`](https://github.com/yreclab/yrec/blob/9568e13/src/op953d.f#L6-L89) (interpolation in $`X`$, $`T`$, $`R`$), and [`GETOPAL95`](getopal95.f.md#getopal95), which compares the local $`Z`$ with `ZTAB` to choose between a 2D, 3D or 4D interpolation.

**Design.** A blanket `USE LLOT95_MOD`.
