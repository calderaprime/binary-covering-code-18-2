import LeapsInBounds.Statements.CoveringCode
import LeapsInBounds.Proofs.BinaryCoveringEighteenTwo
import LeapsInBounds.Proofs.BinaryCoveringEighteenTwoMathlib

/-!
Checks run by `check.sh` after the build; `lake env lean Check.lean` fails if any of them fails.

1. The Mathlib-only statement is the registry's statement, by `Iff.rfl`.
2. The registry theorem and the Mathlib-only theorem depend only on the axioms `propext`,
   `Classical.choice` and `Quot.sound`.
-/

open LeapsInBounds

example :
    CoveringCode.LowerBound 2 18 2 1703 ↔
      ∀ C : Finset (Fin 18 → Fin 2),
        (∀ x : Fin 18 → Fin 2, ∃ c ∈ C, hammingDist x c ≤ 2) → 1703 ≤ C.card :=
  Iff.rfl

example : CoveringCode.LowerBound 2 18 2 1703 :=
  Proofs.BinaryCoveringEighteenTwo.lower_18_2

/--
info: 'LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.lower_18_2' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs (whitespace := lax) in
#print axioms Proofs.BinaryCoveringEighteenTwo.lower_18_2

/--
info: 'LeapsInBounds.Proofs.BinaryCoveringEighteenTwoMathlib.lower_18_2_mathlib' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs (whitespace := lax) in
#print axioms Proofs.BinaryCoveringEighteenTwoMathlib.lower_18_2_mathlib
