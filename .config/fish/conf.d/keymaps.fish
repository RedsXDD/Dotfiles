# If not running interactively, don't do anything.
not status is-interactive && return

# Disable unnecessary keymaps.
for key in left down up right home end pageup pagedown ctrl-m ctrl-j ctrl-k ctrl-right ctrl-left alt-h alt-p alt-v alt-e alt-l
    bind -M default "$key" ''
    bind -M visual "$key" ''
    bind -M insert "$key" ''
end

# Open text editor buffer with Ctrl-v.
bind -M default ctrl-v edit_command_buffer
bind -M visual ctrl-v edit_command_buffer
bind -M insert ctrl-v edit_command_buffer

# Accept autosuggestion if present, otherwise navigate history forward.
function autosuggest_or_forward_history --description "Accept autosuggestion first, then down-or-search on repeated presses"
    if commandline --showing-suggestion
        commandline -f accept-autosuggestion
    else
        commandline -f history-search-forward
    end
end

bind -M insert ctrl-p up-or-search
bind -M insert ctrl-n autosuggest_or_forward_history
