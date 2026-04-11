# If not running interactively, don't do anything.
not status is-interactive && return

set --erase STARSHIP_CONFIG
if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" != /dev/pts/1 ]
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/tty.toml"
    [ -f "$HOME/.cache/wallust/colors_tty.sh" ] && . "$HOME/.cache/wallust/colors_tty.sh" # Load pywal/wallust tty theme.
else
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/theme.toml"
end
