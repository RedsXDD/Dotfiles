# If not running interactively, don't do anything.
not status is-interactive && return

function fish_greeting
    if which fetch >/dev/null 2>&1
        fetch
    end
end

# (Vi mode) Change cursor shape to a block when in normal mode.
fish_vi_key_bindings # Enable vi mode.
set fish_cursor_insert line
set fish_cursor_default block
set fish_cursor_visual block
set fish_cursor_replace_one underscore

# Remove builtin functions.
functions --erase ll la

tv init fish | source
zoxide init --cmd cd fish | source

# Make sure the atuin daemon is properly running (and remove stupid ~/.atuin folder).
pgrep -x atuin >/dev/null 2>&1 || atuin daemon restart >/dev/null 2>&1
command rm -rf ~/.atuin >/dev/null 2>&1
atuin init fish --disable-up-arrow | source
source "$HOME/.config/fish/functions/zi.fish"

if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" != /dev/pts/1 ]
    set --erase STARSHIP_CONFIG
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/tty.toml"
    [ -f "$HOME/.cache/wallust/tty.sh" ] && . "$HOME/.cache/wallust/tty.sh" # Load pywal/wallust tty theme.
else
    set -Ux STARSHIP_CONFIG "$HOME/.config/starship/theme.toml"
end
starship init fish | source

# Fix unset DBUS variables on fish.
if not set -q DBUS_SESSION_BUS_ADDRESS || not set -q DBUS_SESSION_BUS_PID
    export $(dbus-launch)
    set -gx DBUS_SESSION_BUS_ADDRESS "$DBUS_SESSION_BUS_ADDRESS"
    set -gx DBUS_SESSION_BUS_PID "$DBUS_SESSION_BUS_PID"
end
