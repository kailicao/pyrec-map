"""specs.py TARGETS_JSON: the build arguments that made a recording (its targets, as record_calls.py parses them, and
--models), one per line, from the targets.json it wrote; each target's +* modules are stored expanded, so the copy is
instrumented as the original was."""
import json, sys
d = json.load(open(sys.argv[1]))
for t in d["targets"]:
    s = t["name"] + (":" + t["parent"] if t["parent"] else "") + "".join("+" + m for m in t["extra"])
    s += f"@{t['ncalls']}" + (f",{t['stride']}" if t["stride"] != 1 else "")
    s += ("~" + ",".join(t["lean"])) if t["lean"] else ""
    print(s)
print("--models"); print(",".join(str(m) for m in d["models"]))
