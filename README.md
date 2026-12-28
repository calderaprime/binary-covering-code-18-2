# K₂(18, 2) ≥ 1703, proved in Lean

A Lean 4 proof that every binary code of length 18 with covering radius 2 has at least 1703 words. The best lower bound published before was 1702 (Z. Zhang, 1991). The best known code has 2944 words (P. R. J. Östergård and M. K. Kaikkonen, 1998).

The proof is written for the [Leaps in Bounds](https://leapsinbounds.org) registry's Lean project, against its statement [`LeapsInBounds.CoveringCode.LowerBound`](https://github.com/daniel-munro/leaps-in-bounds/blob/ccfcb2bb28519a2f67f6223d67f6e4fcb99606e3/formal/LeapsInBounds/Statements/CoveringCode.lean). The proof modules take 11.5 MB, more than the registry's 500 kB limit for evidence. So they live here, and the registry links to them.

## The theorem

[`LeapsInBounds/Proofs/BinaryCoveringEighteenTwoMathlib.lean`](LeapsInBounds/Proofs/BinaryCoveringEighteenTwoMathlib.lean) states the bound with Mathlib's definitions only:

```lean
theorem lower_18_2_mathlib :
    ∀ C : Finset (Fin 18 → Fin 2),
      (∀ x : Fin 18 → Fin 2, ∃ c ∈ C, hammingDist x c ≤ 2) → 1703 ≤ C.card
```

This is the registry's `LowerBound 2 18 2 1703` with `LowerBound` and `IsCovering` unfolded, so the two agree by `Iff.rfl` ([`Check.lean`](Check.lean) checks this). The proof is `LeapsInBounds.Proofs.BinaryCoveringEighteenTwo.lower_18_2`, whose type is the registry's statement itself.

## The argument

For a word u, let A_i be the number of codewords at distance i from u. The proof starts from the covering inequality A_0 + A_1 + A_2 ≥ 1. From it, it derives a chain of 17 linear inequalities Σ l_i A_i ≥ r that hold at every word.

Each new inequality holds for every vector of natural numbers that:
- is bounded by the sphere sizes;
- satisfies the earlier inequalities;
- satisfies their sums over the spheres of radius 1, 2 and 3 around a word. These sums are again inequalities in the A_i, through the intersection numbers of the Hamming scheme.

This is the method of linear inequalities of van Wee (1988) and Zhang (1991), with the integer hull taken at every round.

- **Steps 1 to 16:** each is one rounded nonnegative integer combination.
- **Step 17:** an integer program in the 19 counts with 68 hypotheses. Its certificate is a branch-and-bound tree with 28,267 leaves, computed with exact rational linear programming. Each leaf is a rounded combination of at most 13 hypotheses and of the bounds on its path. Lean checks the leaves one at a time, one kernel computation per leaf, in modules `BinaryCoveringEighteenTwo.T1` to `T31`. A split lemma combines them: a count is either at most t or at least t + 1.
- **Averaging:** averaging the last inequality over the 2^18 words gives 110378978301 · 2^18 ≤ |C| · 17000697348821. Since 1702 · 17000697348821 is smaller than the left side by 44002, |C| ≥ 1703.

The general rules are in `QaryCoveringShellLP`, for every alphabet size. It generalizes the registry's `TernaryCoveringShellCG` module, which does two rounds of Chvátal–Gomory rounding for q = 3. All right-hand sides are exact integer-programming minima. Separate code recomputed them independently twice, and three separate exact checkers checked the tree before the Lean proof was written.

## Files

| Path | What it is |
| --- | --- |
| `LeapsInBounds/Proofs/BinaryCoveringEighteenTwoMathlib.lean` | The theorem in Mathlib's terms |
| `LeapsInBounds/Proofs/BinaryCoveringEighteenTwo.lean` | The chain of 17 inequalities and the final count |
| `LeapsInBounds/Proofs/BinaryCoveringEighteenTwo/Data.lean`, `T1.lean` … `T31.lean` | The data and the leaves of the last integer step |
| `LeapsInBounds/Proofs/QaryCoveringShellLP.lean` | The general rules, for any q, n and R |
| `Check.lean` | `Iff.rfl` against the registry statement, and the axioms |
| `check.sh` | Builds everything in the registry's project and runs all checks |
| `registry-check/` | The certificate in the registry's module form, and a driver for the registry's own Lean checker |
| `LEAPS_COMMIT`, `SHA256SUMS` | The registry commit the check uses, and hashes of the files here |

## Checking it

```bash
bash check.sh
```

This clones the registry at the commit in `LEAPS_COMMIT` (Lean v4.36.0, Mathlib v4.36.0) and adds the modules here as new files under `formal/LeapsInBounds/Proofs/`. It refuses to change any registry file. It then:
- builds the modules one at a time;
- checks `Check.lean`;
- runs the registry's own Lean checker (`scripts/certificates/lean.py`, `check_lean`).

That checker replays the compiled proof through the Lean kernel, on top of the trusted statement modules. It checks that the theorem's type is the registry statement, and that the proof depends only on `propext`, `Classical.choice` and `Quot.sound`. The proof uses no `native_decide`, only `decide +kernel`.

The build takes about 25 minutes, and each module peaks at about 1.7 GB of memory. The registry check takes about 20 minutes more and peaks at about 8 GB.

## Credits

Found, proved and checked by AI agents (Claude, by Anthropic) working for [calderaprime](https://github.com/calderaprime), who publishes it. No person has checked the argument by hand: the evidence is the Lean kernel's check. The method of linear inequalities is van Wee's (1988) and Zhang's (1991). The registry's `TernaryCoveringShellCG` module (by ramuza0113-sketch) was the starting point for the general rules.

MIT License: see [LICENSE](LICENSE).
