# PyREC scaffolding, from YREC's development branch

**This site is under development and contains unvetted AI-generated content. It is not part of YREC's official documentation; please refer to the [YREC documentation](https://yrec.readthedocs.io/en/latest/).**

A map of [YREC](https://github.com/yreclab/yrec), the Yale Rotating Evolution Code, read at its development branch's commit 9568e13 (fetched Dec 16, 2026), built as scaffolding for developing PyREC, a Python version of the code: Kaili Cao's working material, which the rewrite leans on, drafted with AI (Claude).

- **`yrec-map/`, the code as it is.** One page per source file in `src/`: what each routine does, its calls and modules, questions for the code's experts, and each routine's Python translation beside its Fortran (from the [pyrec](https://github.com/kailicao/pyrec) repository's branch `legacy`, its line-by-line translation, one Python file per Fortran file).
- **The glossary.** Every module variable under its current name, in lower case as pyrec writes it, with what it holds, its units, and how its name reads; each file page lists the variables it uses. Some of YREC's names are not intuitive (short names from the days of Fortran 77, types implied by the first letter), so they are annotated rather than renamed.
- **`pyrec-map/`, the new design.** Its pages: the structure the code is meant to have, at a high level, stable against fixes to the Fortran. A draft, implemented by the package `pyrec` (below).
- **The package's code** (in `pyrec-map/`, beside the design pages). A page per file of the package `pyrec`, on pyrec's branch `main`, for its own modules (the translated modules it holds in `_translated/` are shown on the file pages): each default's methods linked with the routines they wrap, and back, and its calls into the translation.
- **Tutorials** (`tutorials/`). A page for each of pyrec's 64 tutorial notebooks on its branch `main`, which run YREC's test cases and seven of its examples, with an overview in their order.
- **Reviews.** The reviews of the pages (`yrec-map/reviews/`), kept for later review rounds and no longer shown on the site.

Open `index.html` in a browser, or the site online, at [kailicao.github.io/pyrec-map](https://kailicao.github.io/pyrec-map/), which shows the last pushed version. Each folder holds its sources (`notes/`, `reviews/`) beside the pages generated from them; YREC was run only to check the suspected bugs (each says what was run). `CLAUDE.md` holds the notes for an AI assistant working on the site: its layout and how it is rebuilt.

## Where it stands

The site follows the four stages in which Kaili Cao overhauls a code: a documentation site for the old code, the documentation of the new code, the new code with benchmarks (same inputs, same outputs), and the paper.

The first is complete for the pages of the release `rp_1`: Every page has an explanation; the pages of `rp_1` were reviewed once, and the 86 added on the development branch (its 85 modules and `version.f`) are not yet reviewed. Every suspected bug was then checked by running YREC (Nov 9-10, 2026): 26 of YREC's own cases and 8 made from them with a few settings changed (a ninth on Nov 10), run with a line counting each suspected path and, where the faulty condition occurred, again with the possible fix, compared against a null change; each bug says what was run and what its fix changed, and is marked by what the runs showed; those that change results or output are listed for YREC's developers on the bug page (`bugs/`). The questions for the experts were then sorted by kind (Nov 10, 2026): 12 turned out to be bugs and became suspected bugs, 45 were answered from the code and became text, and the rest stay questions, on design choices, where the code and its comments or documentation disagree, on leftover code, and on duplication (the sorted lists were not kept); the pages hold 301 questions today. A page for the developers gathering the disagreements and the leftovers, like the bug page, is not decided.

The second is drafted as a high-level design on one page (Nov 9, 2026): a `Model` holding the star's state and its history, with its physics and numerical methods as families of callables, each a Python base class, in Python with Numba; the earlier, detailed design (modern-Fortran types and Python stubs) is in this repository's history.

The third has begun: pyrec's two branches, the Fortran-tracking `legacy` and the object-oriented `main`, translate YREC's development branch at 9568e13 (7be4133 with three pull requests merged), and each is byte-identical to that Fortran on the 56 cases of YREC's test suite, its 260 example cases, and nine made-up cases (Dec 22, 2026).

The overview on `index.html` says more, for readers: how to read the site, a reading path, and where the overhaul stands.

## Decisions

Kaili Cao's choices, which may change in light of feedback.

- **Who decides.** pyrec's design decisions so far have been made by Kaili Cao and are to be discussed with YREC's development team.
- **Where the site's history lives.** This repository (first commit Oct 25, 2026), public since Oct 27, under Kaili Cao's account so that it does not look signed off by YREC's developers, with a notice on every page; the Python translation is a repository of its own, [kailicao/pyrec](https://github.com/kailicao/pyrec). Served by GitHub Pages, at kailicao.github.io/pyrec-map.
- **What it tracks.** The sources (each part's `notes/` and `reviews/`) and the built pages, so that a clone opens in a browser without the generator, which is not public. The notes also read on GitHub: The build writes their links as relative links, their links to lines as URLs to YREC's code at the pinned commit, and their math as `` $`…`$ `` (Nov 17, 2026). Might change: if the generator is published, the pages could be left to a build step.
- **Variable names.** YREC's names are kept, in lower case, and explained in the glossary rather than renamed (Oct 31, 2026); the glossary is also the inventory for designing new data structures.
- **What a page may state.** What the code, its comments, YREC's documentation (yrec.readthedocs.io, and the development branch's notes in the repository: `KNOWN_ISSUES.md`, `docs/archive/F90_CONVERSION_PLAN.md`, `REBASELINE_PROTOCOL.md`) or the YREC paper say, and what follows from the code; anything else is a question for the experts (Oct 31, 2026).
- **Licensing.** Not decided yet. The code has no license file, and the pages show its source; its license is to follow YREC's, which has none yet.
- **The route to a Python version.** Fortran 77 in the old structure, then Python in the old structure (plain Python first; Numba kernels behind plain-Python wrappers later, for the numerics-heavy routines), then Python in the new structure (Numba by default for speed), then modern Fortran for the parts that need more speed. Reached by Dec 8, 2026: Python in the old structure (pyrec's branch `legacy`, with Numba kernels) and the package of the new structure (its branch `main`), whose families' defaults still wrap the translated routines; each writes the output files of YREC's 56 test-suite cases byte for byte as YREC at 9568e13 does. Might change: pyrec's speed in practice, YREC's developers' plans (their development branch already uses modules), and the experts' feedback.
