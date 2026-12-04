"""Every relative link on the design set's pages (and the home page) resolves to a file, and every #anchor to an id
in its target (both quote styles). Usage: python check_links.py SITE_ROOT"""
import re
import sys
from pathlib import Path
from urllib.parse import unquote

root = Path(sys.argv[1])
pages = sorted((root / "pyrec-map").glob("*.html")) + [root / "index.html"]
bad, n, nanchor = [], 0, 0
for page in pages:
    html = page.read_text(encoding="utf-8")
    for m in re.finditer(r"""(?:href|src)=(['"])(.*?)\1""", html):
        url = m.group(2)
        if re.match(r"^(https?:|mailto:|data:|javascript:)", url) or not url:
            continue
        path, _, anchor = url.partition("#")
        target = (page.parent / unquote(path)).resolve() if path else page
        n += 1
        if not target.exists():
            bad.append(f"{page.name}: {url} (no file)")
            continue
        if anchor and target.suffix == ".html" and target.parent.name == "pyrec-map":
            nanchor += 1
            t = target.read_text(encoding="utf-8")
            if not re.search(r"""id=(['"])%s\1""" % re.escape(anchor), t):
                bad.append(f"{page.name}: {url} (no id)")
print(f"{len(pages)} pages, {n} relative links, {nanchor} anchors in the set checked; {len(bad)} bad")
print("\n".join(bad))
