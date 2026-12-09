"""Assemble the design pages' generated parts (phase 3): the State's field table into state.md, the families' name
tables into names.md, and the generated trees into tree.md, from the outputs of pyrec's own scripts.

  PYREC="${TMPDIR:-/tmp}/pyrec-main" GEN="${TMPDIR:-/tmp}/design-gen"       # from the site's folder
  rm -rf "$PYREC" "$GEN" && mkdir -p "$PYREC" "$GEN/names" && git -C pyrec archive main | tar -x -C "$PYREC"
  (cd "$PYREC" && python3 scripts/compiled_tree.py --pyrec "$PYREC" --callgraph "$OLDPWD/yrec-map/callgraph.json" \
      --path-csv "$OLDPWD/build/solar/path.csv" --package pyrec --out "$GEN" \
      && python3 scripts/export_names.py --package "$PYREC/pyrec" --out "$GEN/names")
  python3 scripts/design-pages/assemble.py "$GEN" "$PYREC"                  # writes pyrec-map/notes/

GEN is the folder that holds the outputs of pyrec's scripts (`scripts/compiled_tree.py --package pyrec` and
`scripts/export_names.py`): tree.md and names/names-families.md, names/names-state.md. PYREC is an export of pyrec's
branch `main` as committed (`git -C pyrec archive main | tar -x -C PYREC`), never its working tree, as the build reads
it. The page sources (state-src.md, names-head.md, tree-src.md) are beside this file. The tree generator is imported
from PYREC's scripts/ (it imports nothing of the package) to render the default classes' trees; it reads
yrec-map/callgraph.json and build/solar/path.csv (a copy of scripts/solar/path.csv).
"""

import importlib.util
import re
import sys
from pathlib import Path

SRC = Path(__file__).resolve().parent                 # the page sources
PROJECT = SRC.parent.parent                           # the site's folder, which holds pyrec/ and build/
NOTES = PROJECT / "pyrec-map/notes"
HERE = Path(sys.argv[1]).resolve() if len(sys.argv) > 2 else None   # the generated inputs
PYREC = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else None  # pyrec's main, exported


def section(text: str, start: str, end: str) -> str:
    """The lines from the heading `start` up to (not including) the heading `end`."""
    i = text.index(start)
    j = text.index(end, i)
    return text[i:j].rstrip() + "\n"


def class_trees() -> str:
    """Each local family's compiled static methods and what they call, as text trees (the atmosphere: its
    integrands, which are pyrec's qatm and qenv kernels)."""
    sys.path.insert(0, str(PYREC / "scripts"))   # the tree generator's module_paths
    spec = importlib.util.spec_from_file_location("compiled_tree", PYREC / "scripts/compiled_tree.py")
    ct = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ct)
    ct.LAYOUT = ct.ModuleDir(PYREC)                # as its --pyrec sets it
    import json
    code = ct.Code(ct.ModuleDir(PYREC), json.loads((PROJECT / "yrec-map/callgraph.json").read_text()),
                   ct.read_path(PROJECT / "build/solar/path.csv"), ct.PackageDir(PYREC / "pyrec"))
    out = []
    picks = {"eos": ["pyrec/physics/eos.py:EOS"], "opacity": ["pyrec/physics/opacity.py:Opacity"],
             "atmosphere": ["qatm.f:qatm", "qenv.f:qenv"], "network": ["pyrec/physics/network.py:Network"],
             "convection": ["pyrec/physics/convection.py:Convection"]}
    keep = {"qatm.f:qatm": {"qatm._qatm_k"}, "qenv.f:qenv": {"qenv._qenv_k"}}
    for fam, routines in picks.items():
        tree = ct.family_tree(code, fam)
        lines = []
        for r in tree["routines"]:
            if r["routine"] not in routines:
                continue
            kernels = [k for k in r["kernels"] if r["routine"] not in keep or k["kernel"] in keep[r["routine"]]]
            if r.get("package"):
                lines.append(f"[C] {r['routine']}")
            elif fam == "atmosphere" and not lines:
                lines.append("[C] pyrec/physics/atmosphere.py:Atmosphere (its integrands: the qatm and qenv kernels)")
            for i, k in enumerate(kernels):
                ct._render_kernel(code, k, "", i == len(kernels) - 1, lines)
        out += [f"### `{fam}`", "", "```text", *lines, "```", ""]
    return "\n".join(out)


def main() -> None:
    if HERE is None:
        sys.exit(__doc__)
    # Step 1: state.md.
    src = (SRC / "state-src.md").read_text()
    (NOTES / "state.md").write_text(src.replace("@@STATE_TABLE@@", (HERE / "names/names-state.md").read_text().rstrip()))

    # Step 2: names.md.
    head = (SRC / "names-head.md").read_text()
    (NOTES / "names.md").write_text(head.rstrip() + "\n\n" + (HERE / "names/names-families.md").read_text().rstrip() + "\n")

    # Step 3: tree.md.
    gen = (HERE / "tree.md").read_text().replace("1 Msun", "1 M☉")
    parts = {
        "@@BINDINGS@@": re.sub(r" <(\w+)>$", r" (\1)", section(gen, "## The families' bindings",
                                                               "## Each family in plain Python"), flags=re.M),
        "@@PLAIN@@": section(gen, "## Each family in plain Python", "## The families in the run"),
        "@@RUN@@": section(gen, "## The families in the run", "## The high-level tree"),
        "@@HIGH@@": section(gen, "## The high-level tree", "## The families in detail"),
        "@@CLASSES@@": class_trees(),
    }
    page = (SRC / "tree-src.md").read_text()
    parts["@@BINDINGS@@"] = re.sub(r"^## .*\n\nThe chains' globals .*\n\n", "", parts["@@BINDINGS@@"])  # said on the page
    parts["@@CLASSES@@"] = parts["@@CLASSES@@"].replace(
        "eqstat._eqstat_k (no-NRT) <eos> (a chain of 41; see `eos`)",
        "eqstat._eqstat_k (no-NRT) <eos> (a chain of 41: it calls the installed EOS.point; see `eos`)")
    for key, text in parts.items():
        text = re.sub(r"^## .*\n\n", "", text, count=1)   # the page has its own heading
        page = page.replace(key, text.rstrip())
    (NOTES / "tree.md").write_text(page.rstrip() + "\n")
    print("wrote state.md, names.md, tree.md")


if __name__ == "__main__":
    main()
