"""Print each test file's recording recipe: the indented shell blocks of its docstring that hold a recording."""
import ast, glob, re, sys
for f in sorted(glob.glob(sys.argv[1] + "/tests/test_*.py")):
    doc = ast.get_docstring(ast.parse(open(f).read()), clean=False) or ""
    blocks, cur = [], []
    for l in doc.split("\n"):
        if l.startswith("    ") and l.strip():
            cur.append(l[4:])
        else:
            if cur: blocks.append(cur)
            cur = []
    if cur: blocks.append(cur)
    keep = [b for b in blocks if any(re.search(r"record_calls\.py|\$RC ", x) for x in b)]
    if keep:
        print(f"### {f.split('/')[-1]}")
        for b in keep:
            print("\n".join(b)); print()
