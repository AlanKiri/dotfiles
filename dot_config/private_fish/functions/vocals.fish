function vocals --wraps='demucs --mp3 --two-stems=vocals -o . --filename "{track}_{stem}.{ext}" ' --description 'alias vocals=demucs --mp3 --two-stems=vocals -o . --filename "{track}_{stem}.{ext}" '
    demucs --mp3 --two-stems=vocals -o . --filename "{track}_{stem}.{ext}"  $argv
end
