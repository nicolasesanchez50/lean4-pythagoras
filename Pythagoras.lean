/-
  Pythagoras.lean -- the Pythagorean theorem in Lean 4, core library only.

  Lean version:  leanprover/lean4:v4.36.0   (see lean-toolchain)
  Mathlib:       NOT used (zero dependencies).
  Check with:    lean Pythagoras.lean        (or `lake build` in the project)

  The theorem is stated for a right triangle in the integer plane: three
  points A, B, C with the right angle at A.  Vectors are the legs
  (B - A) and (C - A); the hypotenuse is (C - B).  "Right angle at A" is
  written as a vanishing dot product of the two legs, which is exactly
  the algebraic content of perpendicularity.

  No `sorry`, no new axioms.  Only Lean's standard axioms are used
  (propext, Classical.choice, Quot.sound -- reported by #print axioms).
-/

namespace Pythagoras

/-- The squared distance between two points of the integer plane. -/
def sqdist (p q : Int × Int) : Int :=
  (p.1 - q.1) ^ 2 + (p.2 - q.2) ^ 2

/-- The dot product of the two leg vectors of the triangle A-B-C at A. -/
def legDot (A B C : Int × Int) : Int :=
  (B.1 - A.1) * (C.1 - A.1) + (B.2 - A.2) * (C.2 - A.2)

/-! Step 1: expanding the squared distance of a difference.
    (x - y)^2 + (z - w)^2 = (x^2 + z^2) + (y^2 + w^2) - 2(xy + zw).
    This is the algebraic heart: the cross terms get doubled. -/
theorem sqdist_expand (A B C : Int × Int) :
    sqdist B C
      = (sqdist A B + sqdist A C) - 2 * legDot A B C := by
  unfold sqdist legDot
  grind

/-! Step 2: the Pythagorean theorem.
    If the two legs are perpendicular (their dot product is zero), the
    cross terms above vanish and we get the familiar identity
    |BC|^2 = |AB|^2 + |AC|^2. -/
theorem pythagoras (A B C : Int × Int) (h : legDot A B C = 0) :
    sqdist B C = sqdist A B + sqdist A C := by
  rw [sqdist_expand A B C, h]
  omega

/-! Step 3: a concrete sanity check on the 3-4-5 triangle.
    A = (0,0), B = (3,0), C = (0,4): legs of length 3 and 4,
    hypotenuse length 5. -/
example : sqdist (3, 0) (0, 4) = sqdist (0, 0) (3, 0) + sqdist (0, 0) (0, 4) := by
  decide

/-- And the right angle really is a right angle: the dot product is zero. -/
example : legDot (0, 0) (3, 0) (0, 4) = 0 := by
  decide

/-! Step 4: the coordinate form with explicit square roots is not
    needed for the statement; the squared form above is the theorem in
    the form that avoids irrational numbers. -/

end Pythagoras

#print axioms Pythagoras.pythagoras
