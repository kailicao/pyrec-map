#!/usr/bin/env bash
# Rebuild the site in place, from the checkouts inside this folder (yrec/ and pyrec/, left out of its git); run it
# after editing notes or reviews. The generator, codemap.py, is not public: set CODEMAP to its path. gfortran and
# ruff are on PATH. Options given to this script go on to the generator.
#
# Nothing is read from a working tree but this repository's own notes: YREC's code and README come from git at the
# mapped commit (--from-commits, --ref), the Python column from pyrec's branch legacy as committed (--twin-ref), and
# the package's pages, its families, the tutorials' pages, and the design pages' generated parts from pyrec's
# branch main as committed (--new-ref, --families-ref). The steps, in order:
#   1. the made-up cases' pages (bugs/namelists/);
#   2. the compiler's warnings and ruff's findings that the pages mark (yrec-map/warnings.json, yrec-map/ruff.json);
#   3. the tutorials' pages (tutorials/notes/) and the design pages state.md, names.md, and tree.md (pyrec-map/notes/);
#   4. the generator, which writes the pages and rewrites the notes so that they read on GitHub;
#   5. the bug list (bugs/bugs.json, against the pages).
# Fix every "link to nothing" the generator reports. The checks after a build are in CLAUDE.md (Rebuilding the site).
set -u -o pipefail
cd "$(dirname "$0")" || exit 1
if [ -z "${CODEMAP:-}" ] || [ ! -f "$CODEMAP" ]; then
  echo "build.sh: set CODEMAP to the path of codemap.py (the generator, not public)" >&2
  exit 1
fi
HERE=$PWD
WORK=$(mktemp -d) || exit 1
trap 'rm -rf "$WORK"' EXIT
step() { echo "== $*"; }
fail() { echo "build.sh: $* failed" >&2; exit 1; }

step "the made-up cases' pages"
python3 scripts/namelist_viewer.py yrec bugs/namelists | tail -n 1 || fail "namelist_viewer.py"

step "the compiler's warnings and ruff's findings"
python3 scripts/fortran_warnings.py yrec/src yrec-map/warnings.json | tail -n 1 || fail "fortran_warnings.py"
mkdir -p "$WORK/legacy" "$WORK/main" "$WORK/design/names"
git -C pyrec archive legacy | tar -x -C "$WORK/legacy" || fail "the export of pyrec's legacy"
python3 scripts/python_lint.py "$WORK/legacy" yrec-map/ruff.json | tail -n 1 || fail "python_lint.py"

step "the tutorials' pages and the design pages"
python3 scripts/tutorial_pages.py pyrec tutorials/notes | tail -n 1 || fail "tutorial_pages.py"
git -C pyrec archive main | tar -x -C "$WORK/main" || fail "the export of pyrec's main"
(cd "$WORK/main" \
  && python3 scripts/compiled_tree.py --pyrec "$WORK/main" --callgraph "$HERE/yrec-map/callgraph.json" \
       --path-csv "$HERE/scripts/solar/path.csv" --package pyrec --out "$WORK/design" \
  && python3 scripts/export_names.py --package "$WORK/main/pyrec" --out "$WORK/design/names") | tail -n 2 \
  || fail "pyrec's compiled_tree.py or export_names.py"
python3 scripts/design-pages/assemble.py "$WORK/design" "$WORK/main" | tail -n 1 || fail "assemble.py"

step "the generator"
python3 "$CODEMAP" --root yrec/src --from-commits \
  --out . --title "PyREC scaffolding (from YREC development, 9568e13)" --url https://github.com/yreclab/yrec \
  --ref 9568e13 --prefix src --lang fortran --readme yrec/README.md \
  --files-dir yrec-map --notes yrec-map/notes \
  --pages "pyrec-map=A new design|[Kaili Cao](https://kailicao.github.io/)'s object-oriented design, implemented as the package \`pyrec\`, pyrec's branch \`main\`" \
  --pages "bugs=Suspected bugs|those that running YREC showed to change a star, stop a run, or write wrong output" \
  --pages "tutorials=Tutorials|the notebooks that run YREC's test cases with pyrec" \
  --pages-src "{sub}/notes" --twin pyrec/pyrec --twin-ref legacy --families pyrec/pyrec --families-ref main \
  --new pyrec/pyrec --new-ref main --new-path pyrec --new-dir pyrec-map --new-label "pyrec" --families-label "pyrec" \
  --new-kind code --new-skip-twins \
  --code-name YREC --suspected --bug-kinds --warnings yrec-map/warnings.json --twin-warnings yrec-map/ruff.json \
  --tidy --logo logo.svg \
  --banner "This site is under development and contains unvetted AI-generated content. It is not part of YREC's official documentation; please refer to the <a href='https://yrec.readthedocs.io/en/latest/'>YREC documentation</a>." \
  "$@" || fail "the generator"

step "the bug list"
python3 scripts/bug_list.py || fail "bug_list.py"
