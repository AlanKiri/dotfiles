function c --wraps=gcc-16 --wraps='gcc-16 -o main' --description 'alias c=gcc-16 -o main'
    gcc-16 -o main $argv
end
