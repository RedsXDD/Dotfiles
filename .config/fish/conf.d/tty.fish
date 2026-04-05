# If not running interactively, don't do anything.
not status is-interactive && return

set -l matched
set -l prompt
set --erase STARSHIP_CONFIG
set --erase SKIM_DEFAULT_OPTIONS
if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" != /dev/pts/1 ]
    set matched "matched:0,matched_bg:5"
    set prompt "'> '"
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/tty.toml"
    [ -f "$HOME/.cache/wallust/colors_tty.sh" ] && . "$HOME/.cache/wallust/colors_tty.sh" # Load pywal/wallust tty theme.
else
    set matched "matched:5,matched_bg:0"
    set prompt "'󰍉 '"
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/theme.toml"
end

set -Ux SKIM_DEFAULT_OPTIONS \
    --color=fg:-1,bg:-1,$matched,current:-1,current_bg:0,current_match:0,current_match_bg:5,spinner:3,info:6,prompt:4,cursor:4,selected:1,header:3,border:-1 \
    --no-clear-start \
    --info=inline \
    --preview-window=right:30% \
    --layout=reverse \
    --height=50% \
    --ansi \
    --exit-0 \
    --select-1 \
    --no-mouse \
    --cmd-prompt='\$\ ' \
    --prompt=$prompt
