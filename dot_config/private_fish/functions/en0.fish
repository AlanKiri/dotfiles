function en0 --description 'Copy en0 IPv4 address to clipboard'
    set -l ip (ipconfig getifaddr en0)
    if test -z "$ip"
        echo "en0: no IPv4 address" >&2
        return 1
    end
    echo -n $ip | pbcopy
    echo $ip
end
