---
name: casio-fx991
description: Suggest when the user's Casio fx-991CW can speed up or verify the current math work — Table mode for sequence/set values, CALC spot-checks, Σ sums for induction identities, inequality solver for bound proofs. Use whenever the conversation involves mathematical computation, sequence/set analysis, limits, or proof verification.
---

# Casio fx-991CW Assistant

The user owns a **Casio fx-991CW**. When the conversation involves math problems, scan the current task for sub-computations the calculator can accelerate or verify, and surface them with **exact key recipes**. Do this proactively — a short "Calculator:" callout inside the answer, not a separate ritual.

## Golden rule

The calculator **verifies and suggests — it never replaces the written proof.** Kontrolinis solutions are graded on the algebra/argument, so always frame calculator output as "guess/sanity-check", then still demand the symbolic derivation. If a step must be shown by hand, say so explicitly.

Ask once (if not already known) whether calculators are allowed in the exam itself; either way it's a study-time verification tool.

## Capability map — what to suggest when

| Situation in chat | fx-991CW tool | Key recipe |
| --- | --- | --- |
| Need first ~10 terms of a set/sequence to guess sup/inf/monotonicity (e.g. {n/(n²+9)}) | **Table** | HOME → Table → f(x) = x/(x²+9) → Table Range: Start 1, End 15, Step 1 → read the grid |
| Estimate a limit numerically before/after solving (e.g. √(n²−3n+2) − n) | **Table** | Same as above, Start 100 / End 10000 / Step 990 (or evaluate single values with CALC) — confirm the trend toward the symbolic answer |
| Spot-check an identity at one value (e.g. is (n−3)² = n²−6n+9 right? does n/(n²+9) ≤ 1/6 hold at n=7?) | **CALC** | Type expression → CALC → enter x value → = evaluates |
| Verify a sum identity at a concrete n (induction tasks, e.g. Σ(k−1)/k! vs 1 − 1/n!) | **Σ function** | Calculate app → catalog → Σ( → Σ((x−1)/x!, x, 1, 5), then compare against 1 − 1/5! |
| Check a polynomial inequality solution (e.g. n²−4n+4 ≥ 0 — the perfect-square bound proof) | **Inequality** | HOME → Inequality → degree 2 → enter coefficients → answer "all real numbers" confirms the bound |
| Find where a term crosses a threshold (e.g. which n makes n/(n²+9) < 0.01) | **Table** with fine range, or **Solve** n/(n²+9) − 0.01 = 0 for the crossover point | Table: Start 50, End 120, Step 10 → locate the crossing band |
| Factorial-heavy arithmetic (k! values, C(n,k)) | **Calculate** | n! key; confirms hand-worked factorial steps |

## When to speak up — and when not to

**Suggest when:**
- Listing set elements to guess sup/inf/min/max — Table mode replaces 10 minutes of hand arithmetic.
- Before finalizing a limit answer — a table at large n catches wrong signs/constants instantly.
- After completing a proof — verify at one or two concrete n (the "k = 3 settles arguments" habit).
- The user is doing repetitive decimal arithmetic or factorial arithmetic.

**Stay silent when:**
- The computation is trivial or part of the skill being learned (they must practice cross-multiplication, inequality solving by hand — that IS the exam skill).
- Calculator use would short-circuit the reasoning the task is testing.

## Output format

Inline, compact — a fenced callout right where it helps:

```
Calculator (fx-991CW):
  Table → f(x) = x/(x²+16), Start 1, End 12, Step 1
  → peak shows at x = 4 (≈ 0.125) — so guess sup = 1/8 before proving.
```

One recipe per sub-task, plus the one-line "what to look for". Never more than a few lines unless the user asks for a full tutorial.
