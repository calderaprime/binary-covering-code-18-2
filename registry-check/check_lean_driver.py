"""Run the Leaps in Bounds registry's own Lean check on certificate files.

Run from the root of a registry checkout whose formal/ project is already built:

    python3 check_lean_driver.py certificates/covering-code/covering-code-2-18-2-lower-1703.yml

It calls scripts/certificates/lean.py:check_lean with build=False, which replays the compiled
proof modules through the Lean kernel on top of the trusted modules, checks that the theorem's
type is the registry statement, and that it depends only on propext, Classical.choice and
Quot.sound. Exits with status 1 if any certificate fails.
"""
import pathlib
import sys

import yaml

sys.path.insert(0, str(pathlib.Path.cwd()))
from scripts.certificates.lean import check_lean  # noqa: E402

certs = []
for p in sys.argv[1:]:
    with open(p, encoding="utf-8") as f:
        c = yaml.safe_load(f)
    c["id"] = pathlib.Path(p).stem
    certs.append(c)
errs = check_lean(certs, build=False)
print(f"checked {len(certs)} certificate(s): {len(errs)} failure(s)")
for k, v in errs.items():
    print(" FAIL", k, v)
sys.exit(1 if errs or not certs else 0)
