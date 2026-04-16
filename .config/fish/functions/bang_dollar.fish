function bang_dollar
    echo $history[1] | read -t -a tokens
    echo $tokens[-1]
end
