## Explanation

**Purpose.** `LL95TBL` reads the full set of OPAL 1995 opacity tables from a file into memory: $`\log\kappa`$ as a function of $`Z`$, $`X`$, $`\log T`$ and $`\log R`$ with $`R = \rho/T_6^3`$. Then it builds the table at the run's metallicity with [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126).

**How it fits.**
- **Who calls it:** only [`SETUPOPAC`](https://github.com/yreclab/yrec/blob/9568e13/src/setupopac.f#L14-L95), at set-up, when the run uses the OPAL95 tables.
- **Input:** the file name `FLIV95` (argument) and its unit `ILIV95` (`IOUNITS_MOD`, formerly COMMON `LOPAL95`).
- **Output:** `LLOT95A_MOD` (the grids `TGR`, `R0GR` read here, and `XXG`, `ZZG`, `NUMXM`, `NZ`, initialized in the module, which formerly were `DATA` here; the tables `CAPPA2(126,70,19)`), read by [`GETOPAL95`](getopal95.f.md#getopal95), [`OP95XTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95xtab.f#L6-L104), [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) and [`OP954D`](https://github.com/yreclab/yrec/blob/9568e13/src/op954d.f#L6-L114); and `OP95INTERP_MOD` (formerly COMMON `OP95INDX`), whose starting interpolation indices `JZ`, `JX`, `JT`, `JD` (all 1) are now initialized in the module.
- **Calls:** [`OP95ZTAB`](https://github.com/yreclab/yrec/blob/9568e13/src/op95ztab.f#L6-L126) with $`Z`$ = `ZOPAL951` (from `NMLPAR_MOD`, formerly COMMON `NEWOPAC`). Its error messages go to `ISHORT` (`IOUNITS_MOD`).

**The method.**
1. Skip the file's header until the first line starting with "TABLE"; read its $`X`$ and $`Z`$.
2. For each table: check that its $`X`$ and $`Z`$ are the expected ones (from the grids `XXG`, 10 values from 0 to 1, and `ZZG`, 13 values from 0 to 0.1; the last $`X`$ is $`1 - Z`$), else stop (exit status 3, the code for input errors); read the 19 values of $`\log R`$; read 70 rows in $`\log T`$. The last 13 rows have fewer densities (the corner of the table without data), and the missing entries are set to 9.999.

    > **Question** ([lines 136–171](https://github.com/yreclab/yrec/blob/9568e13/src/ll95tbl.f#L136-L171)). **Hard-coded table shape.** The number of complete rows (57), the row ranges with 18, 17, 16, 15, 14 densities, and the filler 9.999 are written into the code.

3. The file is ordered by $`X`$ and, within each $`X`$, by $`Z`$; fewer $`Z`$ values exist for the high $`X`$ (10 for $`X = 0.95`$, 12 for $`X = 1-Z`$). Table $`(Z_i, X_j)`$ is stored at index $`N = \texttt{NZ}(i) + j`$ ([line 117](https://github.com/yreclab/yrec/blob/9568e13/src/ll95tbl.f#L117); every $`Z`$ has ten places, so that no table overwrites another). It stops after 126 tables. An end of file before then, in the header, in a table's $`\log R`$ line or in its rows, stops the run (exit status 3) with a message to the terminal and to `ISHORT` naming the file and the table being read (`NN` of `NUMXZ`; `NN` = 0 while the header is skipped). An end of file at the line that gives the next table's $`X`$ and $`Z`$ (format 900, which has no `END=`) is left to the compiler's run-time error.
4. Build the fixed-$`Z`$ table: `OP95ZTAB(ZOPAL951)`.

**From YREC's documentation.** [Control Options](https://yrec.readthedocs.io/en/latest/namelist_control.html): `FLIV95` is the path of the atomic opacity table; `ZOPAL951` makes it build a table for the surface mixture at this $`Z`$, which speeds up models without diffusion.

### LL95TBL

Reads the OPAL95 opacity file into `LLOT95A_MOD` and builds the fixed-$`Z`$ table (above).
