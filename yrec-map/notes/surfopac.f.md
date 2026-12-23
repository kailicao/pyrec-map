## Explanation

**Purpose.** `SURFOPAC` sets up the opacity tables for the surface hydrogen abundance $`X`$ (`XENV`): if the OPAL 1995 tables are switched on (`LOPAL95`), it calls the routine that interpolates them in $`X`$. Its comment says the tables must already have been read. The low-temperature tables of Ferguson et al. ([2005](https://ui.adsabs.harvard.edu/abs/2005ApJ...623..585F)) (`LALEX06`), now the only molecular tables, need no set-up here: [GETALEX06](getalex06.f.md#getalex06) rebuilds their table itself, through [ALEX06TAB](alex06tab.f.md#alex06tab), whenever the $`X`$ or $`Z`$ of a point differs from that of the current table by more than $`10^{-8}`$ (settled from the code, Nov 9, 2026: [getalex06.f, lines 26–33](https://github.com/yreclab/yrec/blob/9568e13/src/getalex06.f#L26-L33)).

**How it fits.**
- **Who calls it:** [STARIN](starin.f.md#starin), when the starting model is ready, and [HPOINT](hpoint.f.md#hpoint), when the surface $`X`$ (`HCOMP(1,M)`) has changed by more than $`10^{-8}`$.
- **What it calls:** [OP95XTAB](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104) (OPAL95, if `LOPAL95`).
- **Modules:** [NMLPAR_MOD](nmlpar_mod.f.md), for the namelist switch `LOPAL95`, read by [PARMIN](https://github.com/yreclab/yrec/blob/9568e13/src/parmin.f#L16-L1500).

### SURFOPAC

Interpolates the OPAL 1995 tables to the surface $`X`$, if they are switched on.
