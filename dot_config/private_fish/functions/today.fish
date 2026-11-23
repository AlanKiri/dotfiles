function today --description 'mkdir today\'s date folder and cd into it'
    set d (date +%F)
    mkdir -p $d
    cd $d
end
