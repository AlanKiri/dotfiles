---
name: cli-math
description: Format mathematics in inline CLI answers with readable Unicode while preserving LaTeX in Markdown files, and use a local browser math board for complex rendered derivations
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

## Browser math board for complex formulas

The terminal remains the primary channel for conversation, short notices, simple formulas, and final answers. However, when mathematics becomes difficult to read in plain text, use the local browser math board for the detailed rendered work.

Use the browser board for:

- multi-step derivations or full solutions
- nested fractions, radicals, or piecewise expressions
- aligned algebra with several equivalent transformations
- tables mixing mathematical notation and explanations
- any output where terminal formatting could mislead the user

Keep the terminal as a secondary concise notice when using the board:

- say that the board has been updated
- state what problem or section it contains
- give the final result or next small prompt in terminal-friendly Unicode
- do not paste the full complex derivation into the terminal

### Starting the board

The board implementation is preserved in this skill as `live_math_board.py`. It serves only localhost on port 8765 and stores content in `/tmp/math-live/content.html`.

Before starting it, check whether it is already running:

```bash
curl -fsS http://127.0.0.1:8765/content >/dev/null 2>&1
```

If it is not running, start it in the background:

```bash
mkdir -p /tmp/math-live
python3 ~/.agents/skills/cli-math/live_math_board.py > /tmp/math-live/server.log 2>&1 &
```

The board URL is:

```text
http://127.0.0.1:8765
```

If a browser preview tool is available, open or reuse a preview for that URL. Otherwise give the user the URL.

### Updating board content

Write HTML fragments containing LaTeX math to:

```text
/tmp/math-live/content.html
```

The board supports:

- inline math: `$...$` or `\(...\)`
- display math: `$$...$$` or `\[...\]`
- ordinary HTML structure such as `<h2>`, `<p>`, `<ol>`, `<table>`, and `<blockquote>`

The page checks for updated content every 10 seconds and attempts to preserve the user's scroll position. Do not reduce the refresh interval unless the user asks.

A terminal update should be short, for example:

> Full solution is on the live board. Final answer: **ln 2 / 2**.

### Board safety and lifecycle

- Bind only to `127.0.0.1`; do not expose the board on a network interface.
- Do not put secrets or private data in board content.
- Stop the background server when the user asks.
- `/tmp/math-live` is temporary. Important formulas or notes that must persist should also be saved into an appropriate Markdown file.

## Markdown files

When creating or editing a `.md` file, continue to use the project's established Markdown math style, including LaTeX delimiters and commands. Do not convert file content to Unicode merely because this skill is active.

Examples for Markdown files:

- Inline: `$f: A \to B$`
- Display: `$$\binom{n}{k}=\frac{n!}{k!(n-k)!}$$`
- Symbols: `$\mathbb{N}$`, `$\forall$`, `$\exists$`, `$x \in A$`

## Boundary rule

- Text shown directly to the user in the CLI: Unicode mathematics, concise and terminal-friendly.
- Complex rendered derivations: browser math board using HTML plus LaTeX.
- Mathematical content written into `.md` files: LaTeX mathematics.
- When quoting, summarizing, or explaining content from a Markdown file in the CLI, convert its LaTeX mathematics to readable Unicode. Do not expose raw LaTeX in terminal output.
- Preserve the original LaTeX only inside `.md` files and browser-board content, not in conversational terminal output.
