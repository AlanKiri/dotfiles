function yt-dlp-mp3 --wraps='yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-thumbnail --embed-metadata' --description 'alias yt-dlp-mp3=yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-thumbnail --embed-metadata'
    yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-thumbnail --embed-metadata $argv
end
