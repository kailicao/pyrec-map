"""map_lines.py OLD_SRC NEW_SRC: the tests' cited line ranges of the fixed files, mapped from OLD_SRC (7be4133) to
NEW_SRC (the merged sources), each marked same (its lines unchanged, only moved) or CHANGED (lines inside it differ)."""
import difflib, sys
old, new = sys.argv[1:3]
CITES = {
    "condopacpint.f": [("head", 14, 22), ("test", 24, 41)],
    "getopal95.f": [("head", 20, 85), ("T", 113, 131), ("R", 143, 161)],
    "engeb.f": [("head", 13, 462), ("a", 507, 517), ("b", 620, 630), ("c", 668, 710), ("d", 749, 750), ("e", 805, 806)],
    "crrect.f": [("head", 26, 109), ("a", 214, 240), ("b", 282, 291)],
    "tpgrad.f": [("head", 11, 75), ("cubic", 160, 171), ("derivs", 197, 222)],
}
for f, cites in CITES.items():
    a = open(f"{old}/{f}", errors="replace").read().split("\n")
    b = open(f"{new}/{f}", errors="replace").read().split("\n")
    m, changed = {}, set()
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        for k in range(i1, i2):
            if tag == "equal": m[k + 1] = j1 + (k - i1) + 1
            else: changed.add(k + 1)
        if tag == "insert": changed.add(i1 + 0.5)  # lines inserted before old line i1+1
    for name, s, e in cites:
        hit = sorted(x for x in changed if s <= x <= e and not (x == s - 0.5))
        inner = [x for x in hit if x != e + 0.5]
        ns, ne = m.get(s), m.get(e)
        print(f"{f:16s} {name:6s} {s}-{e} -> {ns}-{ne}  {'CHANGED ' + str(inner[:8]) if inner else 'same'}")
