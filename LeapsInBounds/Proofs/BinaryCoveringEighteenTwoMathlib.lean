module

public import Mathlib.InformationTheory.Hamming
public import LeapsInBounds.Proofs.BinaryCoveringEighteenTwo

/-!
# `K_2(18, 2) ≥ 1703`, stated with Mathlib's definitions only

Every binary code of length 18 with covering radius at most 2 has at least 1703 words: if every
word of `Fin 18 → Fin 2` is within Hamming distance 2 of some word of `C`, then `C` has at least
1703 elements.

This is `LeapsInBounds.CoveringCode.LowerBound 2 18 2 1703` of the Leaps in Bounds registry
(`formal/LeapsInBounds/Statements/CoveringCode.lean`) with `LowerBound` and `IsCovering` unfolded,
so the two statements agree by `Iff.rfl` (checked in `Check.lean`). The proof is
`LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.lower_18_2`.
-/

@[expose] public section

namespace LeapsInBounds.Proofs.BinaryCoveringEighteenTwoMathlib

/-- `K_2(18, 2) ≥ 1703`: every binary code of length 18 and covering radius at most 2 has at
least 1703 words. -/
theorem lower_18_2_mathlib :
    ∀ C : Finset (Fin 18 → Fin 2),
      (∀ x : Fin 18 → Fin 2, ∃ c ∈ C, hammingDist x c ≤ 2) → 1703 ≤ C.card :=
  LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.lower_18_2

end LeapsInBounds.Proofs.BinaryCoveringEighteenTwoMathlib
