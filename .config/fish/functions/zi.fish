function __zoxide_zi
    [ -z "$DISPLAY" ] && set -l result $(tv --input-prompt '>' --ansi zoxide) || set -l result $(tv --ansi zoxide)
    [ -n "$result" ] && __zoxide_cd "$result"
end
