function pwdc --wraps='pwd | pbcopy' --description 'alias pwdc=pwd | pbcopy'
  pwd | pbcopy $argv
        
end
