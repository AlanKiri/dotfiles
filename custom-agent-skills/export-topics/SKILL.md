---
name: export-topics
description: Generate a ready-to-paste prompt that makes a web-UI AI (ChatGPT/Claude) export the study session's main points as a structured digest for downstream note generation
argument-hint: "(optional: topics to emphasize)"
allowed-tools:
  - read
---

The user is studying with an AI in a web UI (ChatGPT, Claude, etc.) and wants to finish the session by exporting everything covered, then paste that export into a note-taking agent that runs the `import-notes` → `obsidian-notes` pipeline.

Your job: **output a single copy-paste-ready prompt** for the user to drop into that web chat. Do not write notes yourself. Do not summarize the conversation — this skill only produces the export prompt.

## Output

Present the prompt below inside a fenced code block so it copies cleanly. If the user supplied topics to emphasize (via the argument), weave them in as a priority list. Otherwise keep it generic.

## The Export Prompt

```markdown
Export our entire study session as a structured digest for another agent that will turn it into Obsidian notes. Output ONLY the digest — no greetings, no commentary about this request.

Requirements:

1. **Coverage** — list every concept, definition, theorem, rule, formula, or procedure we discussed, grouped into logical sections with `##`/`###` headings ordered by topic, not chronologically.
2. **For each topic include:**
   - Precise definitions and notation (LaTeX: `$...$` inline, `$$...$$` display).
   - Any worked examples, proofs, or step-by-step derivations we did — keep all intermediate steps.
   - Analogies and intuitive explanations that helped (e.g. "N is the cutoff/threshold index").
   - Pitfalls, traps, and misconceptions we flagged or corrected.
   - Bilingual terminology if we discussed any (e.g. English ↔ Lithuanian pairs).
3. **Emphasize** anything I struggled with or asked about repeatedly — mark those sections "High priority".
4. **Drop** greetings, meta-discussion, tangents, and duplicated explanations.
5. Aim for completeness over brevity: the reader of this digest never saw our chat, so nothing important may be implicit.

Format: clean Markdown throughout.
```

## Rules

- Output the code block verbatim except for an inserted emphasis list when the user provides one, plus at most one line telling the user to paste it into their web chat.
- If the user asks to tweak the prompt (e.g. different language, shorter), edit it accordingly — the structure above is the default, not dogma.
- Never fabricate session content into the prompt — this skill ships a template, not a summary.
