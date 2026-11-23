---
name: obsidian-slides
description: "Create presentation decks as Obsidian markdown for the Slides Extended plugin, in the user's vault style — terse slides, `---` separators, `::: block` callouts, `%%` speaker notes, strict no-overflow constraints"
argument-hint: "<topic or outline>"
allowed-tools:
  - read
  - edit
  - write
  - grep
  - glob
  - find_file_by_name
  - exec
---

The user wants a slide deck as a single `.md` file in the current working directory, rendered with the **Slides Extended** Obsidian plugin (https://community.obsidian.md/plugins/slides-extended) on top of standard Obsidian.

## Workflow

1. **Check for existing decks** in the vault or neighboring directories (e.g. sibling `Meeting №N` folders) and match their style — the user's decks use `#`/`##` headings, `::: block` callouts, fenced code blocks, `![[image.png]]` embeds, and `%% ... %%` comments for speaker notes.
2. **Gather the material first.** If the deck is about a codebase, actually read the docs/code — slide content must be accurate (real file paths, real function names, real commands). Don't invent specifics.
3. **Write one `.md` file** named after the topic in the current directory.

## Slides Extended syntax to use

- `---` on its own line separates slides (horizontal deck).
- `--` separates vertical sub-slides — use for optional deep-dives if needed.
- `::: block` ... `:::` — callout blocks; the user's signature way to highlight key rules/facts.
- `%% ... %%` — Obsidian comments; used for speaker notes (a final `%%` block at the end of the file, or inline after a slide).
- `![[file.png]]` — embed images from the vault.
- Fenced code blocks with language tags (`ts`, `shell`, `tsx`).

## Hard constraint: screen real estate

Slides **cannot scroll** — content that overflows is invisible. This is the #1 rule.

- Keep each slide to roughly **≤10 lines of rendered content** (a heading + a few bullets/callouts, or one short code block).
- **Split big topics across multiple slides** rather than cramming. E.g. a 7-step pipeline becomes a "lifecycle overview" slide + one slide per step.
- Code snippets: ≤6 lines, only the essential part.
- Prefer several `::: block` callouts over paragraphs.
- File trees / tables: trim to the rows that matter; never dump a full listing.
- When in doubt, split the slide.

## Readability rules (user preference)

- **Filenames and paths are bolded** (`**main.ts**`, `**client/pages/**`) — not inline code.
- **Inline code stays out of prose.** Anything code-like goes inside a fenced code block; keep only short identifiers like `t()` or `currentUser()` inline where unavoidable.
- Refer to directories without the noisy prefix when a bolded short name suffices (**db/** not `src/db/`), unless the full path matters.

## Deck structure the user likes

1. Title slide (`#` title + one-line subtitle).
2. Content ordered as a **narrative path** (e.g. follow one request end-to-end) rather than an API dump — inexperienced audiences learn better this way.
3. One concept per slide; terminology/definitions get their own slide early.
4. "Rules to memorize" / working agreements near the end as `::: block` callouts.
5. Close with a "discussion / questions" slide, then a trailing `%%` speaker-notes block covering what to slow down on and what to emphasize verbally.

## Tone

Terse, speaker-support material — bullets and callouts, not prose paragraphs the presenter reads aloud. Match existing deck language (the user has mixed English/Lithuanian; default to English unless asked otherwise). No emojis.
