#!/usr/bin/env python3
"""manifest.py — query helper for kita.json. Keeps scaffold.sh free of quoting hell.

Usage:
    manifest.py list            # name, short sha, one-liner for every module
    manifest.py get <module> <field>
    manifest.py has <module>    # exit 0 if known, 1 if not
"""
import json
import os
import sys

MANIFEST = os.path.join(os.path.dirname(os.path.abspath(__file__)), "kita.json")

with open(MANIFEST) as f:
    d = json.load(f)

cmd = sys.argv[1] if len(sys.argv) > 1 else ""

if cmd == "list":
    for name, m in d["modules"].items():
        print(f"{name:18} {m['sha'][:7]}  {m['one_liner']}")
    print()
    print("pinned_at:", d["pinned_at"])
elif cmd == "get":
    mod, field = sys.argv[2], sys.argv[3]
    val = d["modules"][mod][field]
    if isinstance(val, list):
        print(" ".join(val))
    else:
        print(val)
elif cmd == "has":
    sys.exit(0 if sys.argv[2] in d["modules"] else 1)
else:
    print(f"usage: {sys.argv[0]} list | get <module> <field> | has <module>",
          file=sys.stderr)
    sys.exit(2)
