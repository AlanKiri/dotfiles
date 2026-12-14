# Agent rules

- Never add AI attribution to commits — no "Generated with ..." footers,
  no `Co-Authored-By` trailers for agents/bots. Commits are authored as
  the user only.
- Never commit secrets, tokens, or private keys. `.chezmoiignore` and
  `.gitleaks.toml` define what stays out; the pre-commit hook enforces it.
- Run `chezmoi diff` before `chezmoi apply`; audit any file for
  credentials before `chezmoi add`.

- Custom skills live in `custom-agent-skills/` and reach agents via symlinks
  in `~/.agents/skills/`. Drafts may go in `.agents/skills` directly but
  stay untracked until adopted (see `custom-agent-skills/AGENTS.md`).

## Commits

- Put all changes into one commit. Don't split work into multiple commits.
- Write a short subject line, then a body listing every change, one line each,
  in plain language a human would write. No AI-sounding filler, no restating
  the diff mechanically.
- Example:

  ```
  fix: agents rules, hooks, and chezmoi tweaks

  - added commit and push rules to AGENTS.md
  - tightened pre-commit secret scan to cover .env files
  - fixed broken symlink in .agents/skills
  ```

- Never `git push` on your own. After committing, show the commit(s) and wait
  for explicit confirmation before pushing or pulling.
- Before committing, scan the diff for secrets, tokens, keys, and personal
  info that shouldn't land in a public repo.
