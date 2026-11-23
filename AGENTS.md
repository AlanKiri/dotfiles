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
