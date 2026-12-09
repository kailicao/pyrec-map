# The compiled tree

*Part of [A new design for YREC](overview.md). Each family's default runs compiled (Numba), and a family in plain Python also works, with a warning. Since compiled code cannot call Python without leaving the compiled chain, a family in plain Python makes everything that calls it run in Python too. This page shows what that reaches: a table per family, a high-level tree of a step's stages, and each family's compiled static methods. All of it is generated from the code, not drawn by hand.*

**How to read it.** A *kernel* is a function Numba compiles; a *chain* is a kernel with every kernel it calls, which Numba compiles together; a *top kernel* is one called from plain Python, at the head of a chain. [C] marks what runs compiled, [P] what runs as plain Python, [C/P] a mix; `<family>` is the family a kernel belongs to; *inline* and *no-NRT* are its Numba options (`inline='always'`, no reference counting). Names are Python's: `module.function`, the package's own classes under `pyrec/` (the families in `physics/` and `numerics/`).

## The families' bindings

The compiled chains call the local families through module globals; in the object-oriented version each is bound to the installed family's static method ([Writing a Numba family](numba.md)). With YREC's defaults installed:

@@BINDINGS@@

The atmosphere's integrands are the translated qatm and qenv kernels, bound as the default class's static methods.

## What falls back when a family is plain

A plain family replaces the family's static methods with Python functions. Every kernel that calls one of them, directly or through others, then runs as Python too; the kernels they call in other families stay compiled, but are now entered from Python at each call (crossings). The stage families have no compiled static method: They are plain Python already, calling compiled kernels, so making one plain changes nothing compiled.

@@PLAIN@@

The table is for a plain subclass that still calls the default's compiled kernels (as `point = EOS.point.py_func` does). A family written wholly in Python also runs its own routines in Python: the family's share in the next table, for example 82% of the Fortran's time for the EOS.

The time columns: the Fortran run's own time (gprof, 5.47 s sampled in all) in the routines whose kernels would all run as Python, and, for the routines affected, the Fortran-tracking pyrec's time in its warm-run profile (14.0 s inside Python in all; pyrec's `docs/speed.md`, Nov 17, 2026). The envelope's integration (envint) and the solver's loop (coefft) are most of pyrec's time and fall back for four of the five local families.

## The families in the run

@@RUN@@

The rows `io`, `utilities`, and `driver` are groups of routines outside the families: the input and output, the shared numerical utilities, and the run's driver and setup.

## The high-level tree

The step's stages ([One step](overview.md)) and, under each, the families reached and their top kernels.

@@HIGH@@

PHYSIC appears under `solver` because the stages still reach pyrec's PHYSIC, through the routines the defaults wrap (HPOINT calls it) and through `families.profiles` (the translated code imports the hook as `families`), whose code holds both PHYSIC and `pyrec.physics.profiles` (the generator follows both branches); the object-oriented version drops it, its mean molecular weight and its shear limit going to two small modules ([The families' names](names.md)), once the defaults replace those routines.

## Each family's compiled static methods

The local families' hot paths and the kernels they call; a kernel of another family is shown on one line, its tree under its own family. In the generated chains, `eqstat._eqstat_k` (the envelope's EOS call) calls the installed EOS family's `point`, as the tree under `eos` shows.

@@CLASSES@@

## How the trees are made

A generator, `compiled_tree.py`, reads the code without importing or running it (Python's `ast`) and writes the trees as Markdown and JSON in about 2 s:

- **Kernels** are found by their Numba decorator, by an assignment that compiles a function, or as a compiled static method of a class; a kernel's calls are the names in its body that resolve, through the module's imports, to other kernels.
- **The package's hook** is read from pyrec's `support/hook.py`: the chain modules and their kernels (`CHAINS`), the globals bound to a family's static method (`KERNELS`), and each family's default class. In the chain modules each global is resolved to the default's static method, as the generated chains bind it, and `families.chains().NAME` to the chain's kernel `NAME`.
- **Calls through the installed families** (`families.eqstat`, `families.atmosphere().atmosphere_plain`, …) are resolved to what the default class's attribute reaches, read from its code: a function bound to the attribute, in the class or in `__init__`, or what a plain method's body calls.
- **Families** come from each Fortran routine's file (the overview's table, and the rest of the run's files placed by hand); a compiled static method belongs to its class's family.
- **The run** is YREC's 1 M☉ ZAMS case: the routines it reaches and their time from gprof, and pyrec's profile for the Python's own time.
- **What falls back** is found by marking the family's static methods plain and following every kernel that reaches them.

It is rerun whenever a family, a chain, or the hook changes.

**Its limits.** It follows calls by name: calls through a family's instance (`self.network.burn(...)`, the stage methods), through dictionaries, or through function arguments are not followed, so the stages reach pyrec's routines from the routines each stage's defaults wrap (each default's `WRAPS` table); calls through `families.py`'s accessors are followed. A test that combines the Numba switch with another condition keeps both branches, so the tree shows what can run, not how often. gprof's time cannot be split by caller, so the stages carry no times. The crossings' counts are each routine's calls in the Fortran run from all its callers, an upper bound.
