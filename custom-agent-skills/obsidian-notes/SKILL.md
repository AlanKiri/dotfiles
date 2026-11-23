---
name: obsidian-notes
description: Write technical study notes (math, CS, programming, engineering, etc.) as Obsidian-ready markdown in the current directory's established style
argument-hint: "<topic>"
allowed-tools:
  - read
  - edit
  - grep
  - glob
---

The user wants a new technical note on the topic they specify. Create a `.md` file in the current working directory and nothing else.

## Workflow

Write the new note file, named after the topic (e.g. `Relations.md`, `Pointers.md`, `OSI Model.md`).

## Style Requirements (Obsidian-compatible)

- **File format:** Plain markdown. No frontmatter, no HTML. Must render correctly in Obsidian.
- **Math (when relevant):** Inline `$...$`, display `$$...$$` on their own lines. All symbols/variables in LaTeX (`$\forall$`, `$\mathbb{Z}$`, `$\implies$`). Use `\dots`, `\implies`, `\iff`, `\vert{}` for cardinality as in existing notes. Skip entirely for non-mathematical topics.
- **Structure:**
  - `#` title, then `##`/`###` sections
  - A complete symbol/notation/terminology table early on ("Rosetta Stone" style: formal term → meaning → intuition)
  - **Tables** are the primary teaching device — prefer tabular comparison over long prose
  - **Real-life analogies** section for every abstract concept (concrete, everyday scenarios — airport security, phone chargers, locks and keys)
  - **Worked examples** — concrete code snippets, step-by-step traces, truth values, witnesses/counterexamples, whatever fits the domain
  - `>` blockquotes for tips, warnings, and "classic traps"
  - End with a `## Quick Reference — What to Memorize` section of bullet-point rules
- **Language:** Match existing notes — English (one note exists in Lithuanian; default to English unless the user asks otherwise).
- **Code blocks:** Use fenced ``` blocks with a language tag (`c`, `python`, `bash`, etc.) for code, pseudocode, or notation translations when helpful.
- **Tone:** Cheat-sheet density. Precise, exam-oriented, intuition-first. Highlight common mistakes ("classic trap", "order matters", "off-by-one").
- **No emojis**, no decorative flourishes.

## Completeness

Cover the topic exhaustively for a first-semester university course: all relevant terminology/syntax, edge cases, common pitfalls, and standard patterns/identities — like `Quantifiers.md` covers ∀, ∃, ∃!, ∄, nesting, and negation.
