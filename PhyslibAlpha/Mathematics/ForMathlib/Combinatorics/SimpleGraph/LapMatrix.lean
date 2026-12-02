/-
Copyright (c) 2026 Daniel Leonforte. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Daniel Leonforte
-/
module

public import Mathlib.Combinatorics.SimpleGraph.LapMatrix
public import Mathlib.Algebra.Order.Star.Real
public import Physlib.Meta.TODO.Basic

/-!

# The graph Laplacian plus a nonnegative diagonal

## i. Overview

For a finite graph `G` and a nonnegative function `κ` on the vertices, the matrix
`G.lapMatrix ℝ + diagonal κ` is positive definite as soon as every vertex reaches a vertex where
`κ` is positive. An example is the Laplacian of a finite box of a lattice with zero boundary
values, where `κ x` counts the neighbours of `x` outside the box.

## ii. Key results

- `SimpleGraph.posDef_lapMatrix_add_diagonal` : the grounded Laplacian is positive definite.
- `SimpleGraph.Connected.posDef_lapMatrix_add_diagonal` : the case of a connected graph.

## iii. Table of contents

- A. The grounded Laplacian

## iv. References

-/

@[expose] public section

TODO "(2026-12-02) Upstream this file to Mathlib (next to `SimpleGraph.lapMatrix`)."

namespace SimpleGraph

open Matrix

/-!

## A. The grounded Laplacian

-/

variable {V : Type*} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj]

/-- **Grounded graph Laplacian.** The Laplacian plus a nonnegative diagonal `κ` is positive
definite if every vertex reaches a vertex where `κ` is positive. -/
lemma posDef_lapMatrix_add_diagonal {κ : V → ℝ} (hκ : ∀ i, 0 ≤ κ i)
    (hreach : ∀ i, ∃ j, G.Reachable i j ∧ 0 < κ j) : (G.lapMatrix ℝ + diagonal κ).PosDef := by
  have hP := posSemidef_lapMatrix ℝ G
  rw [posDef_iff_dotProduct_mulVec]
  refine ⟨(isHermitian_lapMatrix ℝ G).add (by simp [IsHermitian]), fun x hx => ?_⟩
  have h1 : 0 ≤ x ⬝ᵥ G.lapMatrix ℝ *ᵥ x := by simpa using hP.dotProduct_mulVec_nonneg x
  have h2 : x ⬝ᵥ diagonal κ *ᵥ x = ∑ i, κ i * x i ^ 2 := by
    simp only [dotProduct, mulVec_diagonal]
    exact Finset.sum_congr rfl fun i _ => by ring
  have h2nn : 0 ≤ ∑ i, κ i * x i ^ 2 :=
    Finset.sum_nonneg fun i _ => mul_nonneg (hκ i) (sq_nonneg _)
  rw [star_trivial, add_mulVec, dotProduct_add, h2]
  by_contra hle
  have hc := (lapMatrix_mulVec_eq_zero_iff_forall_reachable (G := G)).mp
    (hP.dotProduct_mulVec_zero_iff.mp (by simp only [star_trivial]; linarith))
  refine hx (funext fun i => ?_)
  obtain ⟨j, hij, hj⟩ := hreach i
  have := (Finset.sum_eq_zero_iff_of_nonneg fun i _ => mul_nonneg (hκ i) (sq_nonneg (x i))).mp
    (by linarith) j (Finset.mem_univ _)
  rw [Pi.zero_apply, hc i j hij]
  simpa [hj.ne'] using this

/-- For a connected graph it suffices that `κ` is positive at one vertex. -/
lemma Connected.posDef_lapMatrix_add_diagonal {G : SimpleGraph V} [DecidableRel G.Adj]
    (hG : G.Connected) {κ : V → ℝ} (hκ : ∀ i, 0 ≤ κ i) {i₀ : V} (hi₀ : 0 < κ i₀) :
    (G.lapMatrix ℝ + diagonal κ).PosDef :=
  G.posDef_lapMatrix_add_diagonal hκ fun i => ⟨i₀, hG.preconnected i i₀, hi₀⟩

end SimpleGraph
