# Dotfiles task runner. Run `just` to list all recipes.
# chezmoi source dir IS this repo, so git here versions both the
# chezmoi source state and repo tooling (Brewfile, install.sh, ...).

# List available recipes
default:
    @just --list

# --- chezmoi ------------------------------------------------------------

# Compact list of which managed files differ (added/modified/removed)
status:
    chezmoi status

# Full diff of what `chezmoi apply` would change in ~ (rendered with delta)
diff:
    chezmoi diff

# Capture live config changes into the repo and show git status for review
sync:
    chezmoi re-add
    git -C {{ justfile_directory() }} status --short

# Apply the repo state to the home directory (direction: repo -> ~)
apply:
    chezmoi apply

# Sync everything, stage all changes, and commit with a message
save message: sync
    git -C {{ justfile_directory() }} add -A
    git -C {{ justfile_directory() }} commit -m "{{ message }}"

# --- Homebrew -------------------------------------------------------------

# Show drift both ways between Brewfile and machine (read-only)
brew-sync:
    @echo "--- missing (in Brewfile, not installed) ---"
    -brew bundle check --verbose --file={{ justfile_directory() }}/Brewfile
    @echo ""
    @echo "--- extra (installed, not in Brewfile) ---"
    echo n | brew bundle cleanup --file={{ justfile_directory() }}/Brewfile || true

# Install everything the Brewfile lists (machine <- Brewfile)
brew-install:
    brew bundle --file={{ justfile_directory() }}/Brewfile

# Regenerate Brewfile from what's installed (overwrites it; loses hand-written comments — review the git diff before committing)
brew-capture:
    brew bundle dump --force --file={{ justfile_directory() }}/Brewfile
    git -C {{ justfile_directory() }} diff Brewfile
