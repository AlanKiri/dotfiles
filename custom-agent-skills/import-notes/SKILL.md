---
name: import-notes
description: Turn a pasted AI-chat learning export into Obsidian study notes using the obsidian-notes skill
argument-hint: "(paste the exported discussion)"
allowed-tools:
  - read
  - grep
  - glob
  - exec
---

The user's message contains a **raw markdown export of a learning discussion** they had with another AI agent (e.g. ChatGPT/Claude in the browser). It is NOT a clean note — it's a conversation digest: explanations, brainstorms, Q&A, tangents, possibly meta-commentary, exported at the end of a study session.

Your job: act as the **orchestrator**. Understand the export, decide what the note should contain, then delegate the actual writing to the `/obsidian-notes` skill.

## Workflow

1. **Read the pasted export fully.** The export itself documents what was covered — do NOT ask the user to explain what the discussion was about. Work out the subject matter, the depth reached, and what the user actually learned.
2. **Extract the curriculum — from the export ONLY.** Proposed note topics must come exclusively from what the pasted export covers. Existing notes in the directory are never a topic source; they only inform style and deduplication. Identify:
   - The core topic(s) the discussion solidified (these become note titles).
   - Definitions, theorems, rules, identities, procedures that were explained.
   - Worked examples, counterexamples, proofs, and "aha" explanations worth preserving.
   - Pitfalls, misconceptions, and traps that were discussed.
   - Anything the user struggled with — that content deserves extra emphasis in the note.
   - **Discard:** greetings, meta-conversation, repeated content, irrelevant tangents.
3. **Read the current directory** (and parent lecture folder if needed) for context: existing note names, course conventions, and whether related notes already exist (link/extend rather than duplicate).
4. **Propose a note plan and STOP for approval.** Before writing anything, present a concrete plan:
   - Proposed note title(s) — usually one per major concept, matching sibling-note granularity
   - Under each title: a brief bullet list of what it will cover (definitions, examples, traps) and what will be dropped as noise
   - Whether anything extends an existing note instead of creating a new one

   Then present the plan as a **checkbox selection using the `ask_user_question` tool**: one multi-select question per batch of up to 4 notes (question header like "Notes to create"), each option = a proposed note title with a short description of its scope. The user ticks the notes they want; the "Other" field covers reorganization requests (merge, rename, add). Do NOT write or modify any note file until the user responds. If the user requests changes, revise and re-ask.
5. **Invoke `/obsidian-notes`** once per approved note. In each invocation, pass the topic name AND a complete content brief — the obsidian-notes skill doesn't see this conversation, so include everything it needs: the definitions, formulas, examples, traps, and analogies extracted in step 2. The export is your source of truth for _content_; obsidian-notes is the authority for _format and style_.
6. **Preserve the source.** If the export contains a particularly good explanation or analogy from the original discussion, carry it into the note (rephrased to fit note style) rather than losing it.

## Rules

- Never ask "what was the discussion about?" — the pasted export IS the explanation.
- The note is a distilled reference, not a transcript. Compress aggressively; keep only durable knowledge.
- Language, notation, and depth follow the obsidian-notes skill and the existing notes in this directory.
- If the export is ambiguous about something factual, flag it in your summary rather than inventing content.
- After writing, briefly summarize: which notes were created/updated and what was dropped as noise.
