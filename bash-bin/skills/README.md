# skills

Manage custom agent skills under `~/dotfiles/custom-agent-skills/`.
Each is exposed to agents through a symlink at `~/.agents/skills/<name>`
(chezmoi-owned via `dot_agents/skills/symlink_<name>.tmpl`).

| Script                    | Use                                                        |
| ------------------------- | ---------------------------------------------------------- |
| `new-skill <name>`        | Scaffold a skill: dir + SKILL.md stub + symlink + tmpl     |
| `adopt-skill <name>`      | Promote a draft dir already in `~/.agents/skills/`         |
| `remove-skill <name>`     | Delete a custom skill (dir + link + tmpl). `--force` skips the uncommitted-work check |

Upstream skills (installed by `npx skills`) are not touched by these —
add/remove them via `config/skills.yaml` and `skills update -g`.
