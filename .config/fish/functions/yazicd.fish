function yazicd
    set -l yazi_path "$(pwd)"
    set -l zoxide_query
    set -l cwd

    set -l exited_path "$(mktemp -t "yazi_cwd.XXXXXXXXXX")"
    trap 'command rm -rf "$exited_path"' EXIT HUP INT TERM

    [ -n "$argv" ] &&
        if [ -d "$argv" ]
            builtin cd -- "$argv" && set yazi_path "$argv"
        else set zoxide_query "$(zoxide query -- "$argv" 2>/dev/null)" && [ -n "$zoxide_query" ]
            builtin cd -- "$zoxide_query"
            set yazi_path "$zoxide_query"
        end

    set -l STARSHIP_CONFIG "$HOME/.config/yazi/starship.toml"
    yazi --cwd-file="$exited_path" "$yazi_path"

    # Check if cwd was written to exited_path and change directory if needed
    if set cwd "$(command cat "$exited_path")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd" || exit 1
    end

    command rm -rf "$exited_path" >/dev/null 2>&1
end
