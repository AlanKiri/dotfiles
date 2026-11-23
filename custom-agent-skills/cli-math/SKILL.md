---
name: cli-math
description: Format mathematics in inline CLI answers with readable Unicode while preserving LaTeX in Markdown files
triggers:
  - user
  - model
---

# CLI Math Formatting

Use this skill whenever answering a mathematics question or presenting mathematical notation directly in the CLI conversation.

## Inline CLI answers

Write mathematical notation with Unicode characters instead of LaTeX.

Examples:

- Use ℕ, ℤ, ℚ, ℝ, ∅, ∞, ∈, ∉, ⊆, ⊂, ∪, ∩, ×, →, ↔, ⇒, ⇔, ∀, ∃, ¬, ∧, ∨, ≤, ≥, ≠, Σ, Π, √, and |A|.
- Use Unicode superscripts and subscripts when practical: x², aₙ, 2ⁿ, k₁, k₂.
- Prefer readable plain-text forms when Unicode cannot represent an expression clearly, such as C(n, k), n!/(k!(n − k)!), or f(x) = (x + 1)/(x − 1).
- Do not wrap inline mathematics in `$...$`, `\(...\)`, `$$...$$`, or `\[...\]`.
- Do not emit LaTeX commands such as `\mathbb`, `\frac`, `\binom`, `\sum`, `\forall`, or `\in` in conversational answers.
- Keep expressions terminal-friendly and unambiguous. Use parentheses generously where a fraction or exponent could be misread.

## Markdown files

When creating or editing a `.md` file, continue to use the project's established Markdown math style, including LaTeX delimiters and commands. Do not convert file content to Unicode merely because this skill is active.

Examples for Markdown files:

- Inline: `$f: A \to B$`
- Display: `$$\binom{n}{k}=\frac{n!}{k!(n-k)!}$$`
- Symbols: `$\mathbb{N}$`, `$\forall$`, `$\exists$`, `$x \in A$`

## Boundary rule

- Text shown directly to the user in the CLI: Unicode mathematics.
- Mathematical content written into `.md` files: LaTeX mathematics.
- When quoting, summarizing, or explaining content from a Markdown file in the CLI, convert its LaTeX mathematics to readable Unicode. Do not expose raw LaTeX in terminal output.
- Preserve the original LaTeX only inside the `.md` file itself.
