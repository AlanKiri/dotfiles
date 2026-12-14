function guitar --description 'Extract guitar track from audio using demucs (6-stem model)'
    demucs --mp3 -n htdemucs_6s --two-stems=guitar -o . --filename "{track}_{stem}.{ext}" $argv
    and begin
        mv ./htdemucs_6s/* . 2>/dev/null
        and rmdir ./htdemucs_6s 2>/dev/null
    end
end
