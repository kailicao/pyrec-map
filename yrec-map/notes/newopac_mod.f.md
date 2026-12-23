## Explanation

**Purpose.** `NEWOPAC_MOD` holds two switches of the opacity setup, shared by 4 routines. It replaces what is left of `COMMON/NEWOPAC/` (MHP via Claude, 10/14/26), into which `/MISCOPAC/` and `/NWLAOL/` had been merged on 9/24/26: The opacity choices and their $`Z`$ and temperature limits (`ZOPAL951`, `TMOLMIN`, `TMOLMAX`, `LALEX06`, `LOPAL95`) are namelist variables now in [`NMLPAR_MOD`](https://github.com/yreclab/yrec/blob/9568e13/src/nmlpar_mod.f#L32-L279), and the members of obsolete tables (`ZLAOL1`, `ZOPAL1`, `ZALEX1`, `ZKUR1`, `LLAOL89`, `LOPAL92`, `LKUR90`, `LALEX95`, and their pairs) were removed with those options.

**What its variables hold, who sets them, who reads them.** Both are `LOGICAL*4`.
- `L2Z`: whether two opacity tables in $`Z`$ are needed, `LZRAMP .OR. LDIFZ`, set by [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95); read by [`GETOPAC`](getopac.f.md#getopac) in its test of whether the local $`Z`$ is covered by the tables (a $`Z`$ far from `ZENV` is accepted only with `L2Z` or `LOPAL95`).
- `LLAOL`: the switch of the obsolete LAOL opacities, initially `.FALSE.` (moved from PARMIN's `DATA` statement) and set nowhere, so [`STARIN`](starin.f.md#starin) always takes the element fractions from `VNEW` rather than from the LAOL tables (its comment: "TO MAINTAIN BACKWARD COMPATIBILITY," [starin.f, lines 921–927](https://github.com/yreclab/yrec/blob/9568e13/src/starin.f#L921-L927)); unused? (a switch that cannot be turned on, for tables that were removed).

**Design.** A blanket `USE NEWOPAC_MOD`; [`PARMIN`](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500) still uses the module but reads neither member. The module header calls `LLAOL` a namelist variable, but it is in no namelist.
