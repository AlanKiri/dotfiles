function vocals --description 'Extract vocals from audio using demucs'
    demucs --mp3 --two-stems=vocals -o . --filename "{track}_{stem}.{ext}" $argv
    and begin
        mv ./htdemucs/* . 2>/dev/null
        and rmdir ./htdemucs 2>/dev/null
    end
end
