#!/bin/bash
# Bootstrap a fresh Mac: Xcode CLT -> Homebrew -> chezmoi apply ->
# brew bundle -> fisher -> agent skills -> macos.sh. Idempotent: safe to re-run.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }

# --- 1. Xcode Command Line Tools (needed for git) ---------------------------
if xcode-select -p >/dev/null 2>&1; then
  log "Xcode Command Line Tools already installed"
else
  log "Installing Xcode Command Line Tools — accept the dialog, then re-run this script"
  xcode-select --install
  exit 0
fi

# --- 2. Homebrew -------------------------------------------------------------
if command -v brew >/dev/null 2>&1; then
  log "Homebrew already installed"
else
  log "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# --- 3. chezmoi --------------------------------------------------------------
if ! command -v chezmoi >/dev/null 2>&1; then
  log "Installing chezmoi..."
  brew install chezmoi
else
  log "chezmoi already installed"
fi

# Point chezmoi at this repo as its source directory
mkdir -p "$HOME/.config/chezmoi"
printf 'sourceDir = "%s"\n' "$DOTFILES_DIR" > "$HOME/.config/chezmoi/chezmoi.toml"

log "Applying dotfiles with chezmoi..."
chezmoi apply -v

# --- 4. Brew bundle ----------------------------------------------------------
log "Installing packages from Brewfile (this takes a while)..."
brew bundle --file="$DOTFILES_DIR/Brewfile" || warn "brew bundle had errors — re-run 'brew bundle --file=$DOTFILES_DIR/Brewfile' to retry"

# --- 5. fish + fisher plugins -------------------------------------------------
if command -v fish >/dev/null 2>&1; then
  if ! fish -c 'functions -q fisher' 2>/dev/null; then
    log "Installing fisher (fish plugin manager)..."
    fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'
  fi
  log "Installing/updating fish plugins..."
  fish -c 'fisher update' || warn "fisher update failed — run 'fisher update' manually"
else
  warn "fish not found — skipping fisher setup"
fi

# --- 6. agent skills (upstream packs; custom skills come from chezmoi) ---------
# Sources live in config.yaml under `skills:`
if command -v npx >/dev/null 2>&1 && command -v yq >/dev/null 2>&1; then
  log "Installing agent skills to ~/.agents/skills..."
  count=$(yq '.skills | length' "$DOTFILES_DIR/config/skills.yaml")
  i=0
  while [ "$i" -lt "$count" ]; do
    src=$(yq ".skills[$i].source" "$DOTFILES_DIR/config/skills.yaml")
    sel=$(yq ".skills[$i].select // \"\"" "$DOTFILES_DIR/config/skills.yaml")
    if [ -n "$sel" ]; then
      npx -y skills add "$src" --global --skill "$sel" --yes \
        || warn "skills add $src failed — retry: npx skills add $src -g --all"
    else
      npx -y skills add "$src" --global --yes \
        || warn "skills add $src failed — retry: npx skills add $src -g -y"
    fi
    i=$((i + 1))
  done
else
  warn "npx or yq not found — skipping agent skills"
fi

# --- 7. git hooks --------------------------------------------------------------
if [ -d "$DOTFILES_DIR/.githooks" ]; then
  git -C "$DOTFILES_DIR" config core.hooksPath .githooks
  log "Enabled .githooks (gitleaks + shellcheck on commit)"
fi

# --- 7. macOS preferences ------------------------------------------------------
if [ -x "$DOTFILES_DIR/macos.sh" ]; then
  "$DOTFILES_DIR/macos.sh"
fi

# --- Done ----------------------------------------------------------------------
log "Bootstrap complete!"
cat <<'EOF'

Manual steps remaining (see README.md):
  1. Create ~/.config/fish/conf.d/secrets.fish with your DISCORD_TOKEN
  2. gh auth login
  3. Grant macOS privacy permissions when apps ask

EOF
