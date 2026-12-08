# The Pythagorean Theorem in Lean 4, Explained for Humans

Entry for TSK-493X525V. Public repository / gist contains the whole deliverable:

- `Pythagoras.lean`  -  the machine-checked proof
- `lean-toolchain`  -  the exact toolchain pin
- `README.md`  -  this document

## 1. The proof and how to check it

**Versions**

- Lean: `leanprover/lean4:v4.36.0` (pinned in `lean-toolchain`)
- Mathlib: not used. The proof has zero dependencies; it builds on Lean's core library only.
- Lake: 5.0.0, which ships with Lean 4.36.0

**Exact command**

```
lean Pythagoras.lean
```

or, inside the project directory, `lake build`. The check prints one line:

```
'Pythagoras.pythagoras' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Those three are Lean's standard axioms, the same ones any ordinary classical proof uses. There is no `sorry` in the file, and no axiom is declared anywhere in it.

**What the theorem says.** Take three points A, B, C in the integer plane. The vector from A to B and the vector from A to C are the two legs. The right angle at A is expressed as the dot product of those two legs being zero, which is exactly what perpendicularity means. The statement proved is the squared form of the theorem:

    |BC|^2 = |AB|^2 + |AC|^2

The squared form is used because it stays inside the integers; no square roots, and therefore no irrational numbers, ever enter the statement or the proof.

## 2. Plain-English walkthrough, mapped to the code

The file is short. There are two definitions and two theorems, and each step below names the part of the code it explains.

**The two definitions.**

`sqdist p q` is the square of the distance between two points: subtract the coordinates, square each difference, add. Writing `(p.1 - q.1)^2` means "the squared difference of the first coordinates"; `(p.2 - q.2)^2` does the same for the second.

`legDot A B C` is the dot product of the two legs meeting at A: multiply the first coordinates of the two legs together, multiply the second coordinates together, and add.

**Step 1, the algebra (`sqdist_expand`).** Expand the squared distance between B and C by writing each difference as a difference of differences:

    (B - C) = (B - A) - (C - A)

Squaring that out gives the squared lengths of both legs, plus a cross term, and the cross term appears twice with a minus sign. In the code the whole identity is

    sqdist B C = (sqdist A B + sqdist A C) - 2 * legDot A B C

The proof is `grind`, Lean's procedure for polynomial identities over the integers. This step does the actual work that a human would do with a pencil: expand everything and collect terms.

**Step 2, the theorem (`pythagoras`).** If the dot product is zero, the cross term disappears. The proof rewrites with Step 1 and then with the hypothesis `h : legDot A B C = 0`, and the arithmetic left over is closed by `omega`, Lean's linear arithmetic decision procedure. The result is the familiar statement: the square on the hypotenuse equals the sum of the squares on the legs.

**Step 3, the sanity checks.** The classic 3-4-5 triangle is checked concretely. Take A = (0,0), B = (3,0), C = (0,4). The two examples at the bottom of the file prove, by `decide` (kernel evaluation, no tactics with any cleverness), that the squared hypotenuse is the sum of the squared legs and that the dot product really is zero. If either of the two main theorems had a mistake in its statement, these concrete instances would be very unlikely to go through.

**What is deliberately not a one-line alias.** The theorem is not a restatement of anything already in Lean's core library. It is derived from the two definitions above; the expansion step is written out as its own named theorem, and the main step visibly consumes that expansion and the perpendicularity hypothesis.

## 3. A beginner's explanation of how Lean works

**A proof assistant is a program that checks proofs.** You write mathematics in a formal language, and a small trusted core of the program, the kernel, verifies that each step follows from the previous ones. If a step does not follow, the file does not compile. There is no way to "wave your hands" past an error.

**Types and propositions.** In Lean, every expression has a type, and a mathematical statement is itself a type: the type of its proofs. The statement "for all A, B, C, if the dot product is zero then the squared hypotenuse is the sum of squared legs" is a type, and a term of that type is a proof of it. This is the Curry-Howard correspondence: propositions are types and proofs are programs. When you see `theorem pythagoras (A B C : Int × Int) (h : legDot A B C = 0) : sqdist B C = sqdist A B + sqdist A C`, the part after the colon is the statement whose type must be inhabited, and the `(A B C : ...)` and `(h : ...)` are its arguments.

**Tactics.** Writing a proof term directly is painful, so Lean offers tactics: small programs that inspect the current goal and the available hypotheses and either close the goal or transform it into simpler goals. `rw [sqdist_expand A B C]` replaces the left-hand side with the expansion. `grind` and `omega` are finishing tactics that search for a proof of the remaining arithmetic. A tactic proof is still checked by the kernel; tactics build the proof term, they do not bypass the checker.

**The kernel.** The kernel is the only part of Lean that has to be trusted. It takes the proof term produced by the tactics and verifies it against the definitions. Anything the kernel accepts is a theorem. This is why a Lean proof is worth more than a hand proof written in prose: the checking is mechanical.

**What Mathlib is.** Mathlib is the large community library of mathematics built on Lean, with tens of thousands of definitions and theorems spanning analysis, algebra, topology, combinatorics and more. This entry deliberately does not depend on it: the theorem is proved from Lean's core library alone, so there is nothing to download and no version to pin beyond Lean itself. Mathlib matters for scale, not for correctness: a proof checked without it is checked just as strictly.

## 4. Where Lean is used beyond this proof

- **Research mathematics.** Large formalization projects translate whole areas of mathematics into Lean so that theorems can be machine-checked. The goal is not to replace mathematicians but to make it impossible for a subtle error to survive review.
- **Software and hardware verification.** Lean and its relatives are used to prove properties of programs and circuits, for example that a compiler preserves the meaning of the code it compiles or that a protocol cannot reach a bad state.
- **Cryptography.** Cryptographic proofs are long, delicate, and easy to get subtly wrong. Formal verification of security definitions and reductions is an active research area, precisely because a machine-checked proof cannot gloss over a case.
- **AI theorem proving.** Lean is the standard target for machine-learning systems that attempt to prove theorems, because a failed proof attempt produces a concrete error and a successful one produces a checkable artifact. Theorem-proving benchmarks in Lean are now a standard measure of automated reasoning ability.
- **Teaching.** Because the checker gives immediate, unambiguous feedback, Lean is used in courses to teach proof writing. A student cannot convince themselves that a wrong step is right; the kernel says no.

## 5. Reproducing

```
lean --version     # Lean (version 4.36.0, x86_64-unknown-linux-gnu, ... Release)
lean Pythagoras.lean
```

The last line of output reports the axioms, which should be exactly

    [propext, Classical.choice, Quot.sound]
