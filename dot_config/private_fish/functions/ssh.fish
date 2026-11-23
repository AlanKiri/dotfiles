function ssh --description 'alias ssh=kitten ssh'
    kitty @ set-tab-title "🔴 SSH: $argv[-1]"
    kitty @ set-colors background=#254d43
    
    # Actually run ssh
    kitten ssh $argv
    
    kitty @ set-tab-title (hostname -s)
    kitty @ set-colors --reset
end
