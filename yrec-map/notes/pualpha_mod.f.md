## Explanation

**Purpose.** `PUALPHA_MOD` holds three mixing-length quantities at the current point, for the pulsation output. Shared by 2 routines. It replaces `COMMON/PUALPHA/` ("DBG 7/95," MHP via Claude, 10/14/26); `JSON` comes from `DIMENSIONS_MOD`.

**What its variables hold, who sets them, who reads them.**
- `ALFMLT`, `PHMLT`, `CMXMLT`: set to 0 on every entry to [`TPGRAD`](tpgrad.f.md#tpgrad) and computed nowhere; [`ENVINT`](envint.f.md#envint) writes them in the envelope's pulsation output (`IPVER` = 3).

**Design.** A blanket `USE PUALPHA_MOD` in each routine. Since the three scalars are always 0, so are the columns written (see TPGRAD's page).
