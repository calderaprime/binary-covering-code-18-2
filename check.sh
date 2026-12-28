#!/usr/bin/env bash
# Builds and checks the proof of K_2(18, 2) >= 1703 inside the Leaps in Bounds registry's Lean
# project, at the registry commit in LEAPS_COMMIT, with the registry's own statement and checker.
#
#   bash check.sh [WORKDIR]
#
# Needs git, elan (for lake), python3 with PyYAML, about 25 minutes of CPU for the build and
# 20 more for the registry check, and about 8 GB of memory (the registry check's peak).
# Optional environment variables:
#   LEAPS_REPO      where to clone the registry from (default: its GitHub repository)
#   LAKE_PACKAGES   an existing formal/.lake/packages directory with the same Mathlib, used
#                   instead of downloading Mathlib's build cache
#   PYTHON          the Python to run the registry's checker with (default: python3)
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
WORK=${1:-$HERE/_work}
LEAPS_REPO=${LEAPS_REPO:-https://github.com/daniel-munro/leaps-in-bounds.git}
LEAPS_COMMIT=$(tr -d '[:space:]' < "$HERE/LEAPS_COMMIT")
PYTHON=${PYTHON:-python3}

echo "== 1. files are the published ones"
(cd "$HERE" && sha256sum --quiet -c SHA256SUMS)

echo "== 2. registry at $LEAPS_COMMIT"
rm -rf "$WORK/leaps"
mkdir -p "$WORK"
git clone -q "$LEAPS_REPO" "$WORK/leaps"
git -C "$WORK/leaps" checkout -q --detach "$LEAPS_COMMIT"
LEAPS=$WORK/leaps

echo "== 3. add the proof modules (only new files under formal/LeapsInBounds/Proofs/)"
(cd "$HERE" && find LeapsInBounds/Proofs -name '*.lean' | sort) | while read -r f; do
  if [ -e "$LEAPS/formal/$f" ]; then
    cmp -s "$HERE/$f" "$LEAPS/formal/$f" || { echo "refusing to replace registry file $f"; exit 1; }
  fi
  mkdir -p "$(dirname "$LEAPS/formal/$f")"
  cp "$HERE/$f" "$LEAPS/formal/$f"
done
cp "$HERE/registry-check/covering-code-2-18-2-lower-1703.yml" "$LEAPS/certificates/covering-code/"
if [ -n "$(git -C "$LEAPS" status --porcelain --untracked-files=no)" ]; then
  echo "a tracked registry file changed"; exit 1
fi

echo "== 4. build (one module at a time, to keep memory low)"
cd "$LEAPS/formal"
if [ -n "${LAKE_PACKAGES:-}" ]; then
  mkdir -p .lake && ln -s "$LAKE_PACKAGES" .lake/packages
else
  lake exe cache get
fi
lake build LeapsInBounds.Statements.CoveringCode LeapsInBounds.Proofs.QaryCoveringShellLP \
  LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.Data
for i in $(seq 1 31); do
  lake build "LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.T$i"
done
lake build LeapsInBounds.Proofs.BinaryCoveringEighteenTwo LeapsInBounds.Proofs.BinaryCoveringEighteenTwoMathlib

echo "== 5. Iff.rfl against the registry statement, and axioms"
lake env lean "$HERE/Check.lean"

echo "== 6. the registry's own Lean checker (kernel replay, statement match, axioms)"
cd "$LEAPS"
"$PYTHON" "$HERE/registry-check/check_lean_driver.py" \
  certificates/covering-code/covering-code-2-18-2-lower-1703.yml

echo "== all checks passed"
