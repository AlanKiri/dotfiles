if status is-interactive
    # Commands to run in interactive sessions can go here
end

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :

# fish_vi_key_bindings

set fish_cursor_default block
set fish_cursor_insert line
set fish_cursor_replace_one underscore


function fish_user_key_bindings
    # override k in normal mode to open atuin
    bind -M normal k _atuin_search
    # optionally j too if you want both directions to open atuin
    bind -M normal j _atuin_search
end

# bind -M visual y fish_clipboard_copy
# bind -M normal yy fish_clipboard_copy
# bind p fish_clipboard_paste

fzf_configure_bindings --history= | source

atuin init fish | source

set -x GOROOT (go env GOROOT)
set -x GOPATH $HOME/.local/go
fish_add_path $GOPATH/bin

# pnpm
set -gx PNPM_HOME "/Users/alankiri/Library/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

# Added by Devin
fish_add_path /Users/alankiri/.local/bin

abbr -a askc 'ask -c'
