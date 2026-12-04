"""tutorial_pages.py PYREC OUT [--ref REF]: the site's pages for pyrec's tutorial notebooks.

Reads `tutorials/*.ipynb` of the pyrec repository PYREC, as committed at REF (default `main`; a working tree with
`--ref ''`), and writes OUT/overview.md, the list of the notebooks in their curriculum's order (the number that
starts each notebook's title), and one page for each notebook: its text cells as they are, its code cells as
Python blocks, and a link to the notebook on GitHub. The notebooks are stored unexecuted, so the pages show no
output. The generator shows OUT as a folder of pages (`--pages "tutorials=..." --pages-src "{sub}/notes"`).
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
from pathlib import Path

GITHUB = "https://github.com/kailicao/pyrec/blob/main/tutorials/"


def notebooks(pyrec: Path, ref: str) -> dict[str, dict]:
    """{case: notebook} for tutorials/*.ipynb, at ref (git) or in the working tree (ref '')."""
    if not ref:
        return {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((pyrec / "tutorials").glob("*.ipynb"))}
    listed = subprocess.run(["git", "-C", str(pyrec), "ls-tree", "--name-only", f"{ref}:tutorials"],
                            check=False, capture_output=True, text=True)
    if listed.returncode != 0:  # no tutorials/ at ref (pyrec's main before its object-oriented commit)
        return {}
    names = listed.stdout.split()
    out = {}
    for n in sorted(names):
        if n.endswith(".ipynb"):
            text = subprocess.run(["git", "-C", str(pyrec), "show", f"{ref}:tutorials/{n}"],
                                  check=True, capture_output=True, text=True).stdout
            out[n[:-6]] = json.loads(text)
    return out


def page_name(case: str) -> str:
    """The page's file name: the case's, with '+' (which the generator's links do not take) as 'p'."""
    return case.replace("+", "p")


def title_of(nb: dict, case: str) -> str:
    for cell in nb["cells"]:
        if cell["cell_type"] == "markdown":
            m = re.search(r"^#\s+(.+?)\s*$", "".join(cell["source"]), re.MULTILINE)
            if m:
                return m.group(1)
    return case


def order_key(title: str) -> tuple:
    """The curriculum's number at the start of a title ('1.2 The standard ...'), then the title."""
    m = re.match(r"(\d+(?:\.\d+)*)\s", title)
    return (tuple(int(x) for x in m.group(1).split(".")) if m else (999,), title)


def page_text(nb: dict, case: str) -> str:
    parts = []
    for i, cell in enumerate(nb["cells"]):
        src = "".join(cell["source"]).rstrip()
        if not src:
            continue
        if cell["cell_type"] == "markdown":
            parts.append(src)
            if i == 0:
                parts.append(f"The notebook: [`tutorials/{case}.ipynb`]({GITHUB}{case}.ipynb) in pyrec's repository "
                             "(stored unexecuted; run it as `tutorials/README.md` says).")
        elif cell["cell_type"] == "code":
            parts.append(f"```python\n{src}\n```")
    return "\n\n".join(parts) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("pyrec", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--ref", default="main", help="the commit to read ('' for the working tree)")
    a = ap.parse_args()
    nbs = notebooks(a.pyrec, a.ref)
    if not nbs:
        print(f"no notebooks in {a.pyrec}/tutorials" + (f" at {a.ref}" if a.ref else "") + f"; {a.out} left as it is")
        return
    a.out.mkdir(parents=True, exist_ok=True)
    for old in a.out.glob("*.md"):
        old.unlink()
    rows = []
    for case, nb in nbs.items():
        title = title_of(nb, case)
        (a.out / f"{page_name(case)}.md").write_text(page_text(nb, case), encoding="utf-8")
        rows.append((order_key(title), title, case))
    rows.sort()
    lines = ["# Tutorials", "",
             (f"PyREC's {len(rows)} tutorial notebooks, one for each case of YREC's test suite that has a YAML "
             "configuration. Each runs its case from YAML with pyrec's object-oriented version, compares every output "
             "file with a run of YREC's Fortran, and draws the plots that the case teaches with. The notebooks are in "
             "pyrec's repository (`tutorials/`, on its main branch), stored unexecuted; these pages show their text "
             "and code."), ""]
    lines += [f"- [{title}]({page_name(case)}.md) (`{case}`)" for _, title, case in rows]
    (a.out / "overview.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{len(rows)} tutorial pages and the overview in {a.out}")


if __name__ == "__main__":
    main()
