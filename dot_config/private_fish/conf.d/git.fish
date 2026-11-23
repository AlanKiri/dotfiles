# ──────────────────────────────────────────────────────────────────────────────
# Git aliases for Fish shell
# Source: https://jdsalaro.com/note/git-wrist-friendly-shortcuts-aliases/
# Place in: ~/.config/fish/conf.d/git_aliases.fish
# ──────────────────────────────────────────────────────────────────────────────

# ── Basic ─────────────────────────────────────────────────────────────────────

alias g='git'

alias gg='git clone'
alias ggg='git clone --recursive'      # clone repository and submodules

alias gs='git status -s'               # short status
alias gss='git status'
alias gsr='git show'                   # show revision

alias gd='git diff'
alias gds='git diff --staged'          # diff against staged changes in the index
alias gdw='git diff --word-diff'

alias ga='git add'

alias gb='git branch'
alias gba='git branch -a'             # show all branches
alias gbd='git branch -d'             # delete a branch
alias gcb='git checkout -b'           # create a new branch

alias gco='git checkout'
alias gcm='git checkout main'         # checkout the main branch
alias gch='git checkout HEAD --'      # checkout files from HEAD in current branch

alias gc='git commit -m'              # commit with message following
alias gce='git commit --allow-empty-message -m ""'  # commit with empty message

alias gm='git merge'

alias gfa='git fetch --all --prune'   # fetch all remote branches, prune stale

alias gl='git pull'

alias gp='git push'

alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbs='git rebase --skip'
alias grbi='git rebase -i'            # interactive rebase

# ── git commit ────────────────────────────────────────────────────────────────

alias gca='git commit -a -m'          # commit all changed files without git add
alias gcv='git commit -v'             # include diff in commit message template
alias gcs='git commit -S'             # GPG sign commit

# ── git add ───────────────────────────────────────────────────────────────────

alias gat='git add -u'                # add already-tracked files
alias gaa='git add --all'             # add all files, modified and untracked
alias gapa='git add --patch'          # interactively select changes to add

# ── git add++ ─────────────────────────────────────────────────────────────────
# Add tracked files, generate a commit message, commit, and push.
# Converted from bash alias to a Fish function (bash backticks / line
# continuations / $() substitution are not valid Fish syntax).

function gf
    set status_output (git -c color.status=false status)
    set message (echo $status_output \
        | sed -n -r \
            -e '1,/Changes to be committed:/ d' \
            -e '1,1 d' \
            -e '/^Untracked files:/,$ d' \
            -e 's/^\s*//' \
            -e '/^.*git restore/ d' \
            -e '/./p')
    echo $message
    git commit -m "$message"
    sleep 0.1
    git push
end

# ── Cleaning ──────────────────────────────────────────────────────────────────

alias grh='git reset HEAD'            # soft reset — move HEAD only
alias grhh='git reset HEAD --hard'    # reset HEAD, index AND working tree
alias gclean='git clean -f -d -i'     # interactively remove untracked files/dirs
alias gpristine='git reset --hard && git clean -d -f -x'  # full wipe to HEAD

# ── git remote ────────────────────────────────────────────────────────────────

alias grs='git remote -v'
alias grmv='git remote rename'
alias grrm='git remote remove'
alias grset='git remote set-url'

# ── Git GUIs ──────────────────────────────────────────────────────────────────

alias gkb='gitk --all &'
alias gk='gitx --all'
alias gmt='git mergetool --no-prompt'

# ── git stash ─────────────────────────────────────────────────────────────────

alias gsta='git stash save'
alias gstaa='git stash apply'
alias gstl='git stash list'
alias gsts='git stash show --text'
alias gstd='git stash drop'
alias gstp='git stash pop'

# ── git log ───────────────────────────────────────────────────────────────────

alias glogt='git log --graph --max-count=10'
alias gloga='git log --graph --decorate --all'
alias glo='git log --oneline --decorate --color'
alias glog='git log --oneline --decorate --color --graph'
alias gls='git shortlog -sn'
alias glst='git shortlog -sn'

# ── git cherry-pick ───────────────────────────────────────────────────────────

alias gcp='git cherry-pick'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'

# ── Navigation ────────────────────────────────────────────────────────────────
# cd to the repository root.
# Converted from bash $() substitution to Fish () substitution.

function gro
    cd (git rev-parse --show-toplevel)
end
