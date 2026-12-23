"""Writes data/levels.json: python3 tools/levels/make.py [kind ...]"""
import importlib
import json
import os
import sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
path = os.path.join(here, "../../data/levels.json")
d = json.load(open(path)) if os.path.exists(path) else {}
kinds = sys.argv[1:] or sorted(f[:-3] for f in os.listdir(here) if f.endswith(".py") and f != "make.py")
for k in kinds:
    print(k)
    d.update(importlib.import_module(k).make())
    json.dump(dict(sorted(d.items())), open(path, "w"), separators=(",", ":"))
