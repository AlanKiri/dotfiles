# Custom skills live here

Every skill in this directory is exposed to agents through a symlink
at `~/.agents/skills/<name>`. The real files live only here — edit
them in place, git tracks them.

## Adding a new skill

Two paths:

- **Official** — run `~/dotfiles/bash-bin/skills/new-skill <skill-name>`:
  creates `custom-agent-skills/<name>/SKILL.md` (stub), links it into
  `~/.agents/skills/`, and registers `symlink_<name>.tmpl` so chezmoi
  recreates the link on a fresh machine. Edit, then commit.
- **Draft** — create `~/.agents/skills/<name>/` directly and iterate.
  It works immediately but is untracked. When it's a keeper, run
  `~/dotfiles/bash-bin/skills/adopt-skill <skill-name>` — it moves the dir here,
  swaps in the symlink, and registers the chezmoi entry.

## Removing a skill

```bash
~/dotfiles/bash-bin/skills/remove-skill <skill-name>
```

Deletes the skill dir, symlink, and chezmoi entry. Refuses upstream
(real-dir) skills and uncommitted work unless `--force` is passed.

## What NOT to do

- Don't leave a keeper as a draft in `~/.agents/skills/` — drafts are
  untracked until adopted with `bash-bin/skills/adopt-skill`.
- Don't add upstream/packaged skills here — those belong in
  `config/skills.yaml` so `npx skills` installs them at bootstrap.
