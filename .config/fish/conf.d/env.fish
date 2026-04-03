# Only run on login.
not status is-login && return

#: XDG directory specifications {{{
set -Ux XDG_CONFIG_HOME "$HOME/.config"
set -Ux XDG_CACHE_HOME "$HOME/.cache"
set -Ux XDG_DATA_HOME "$HOME/.local/share"
set -Ux XDG_STATE_HOME "$HOME/.local/state"

# set -Ux RIPGREP_CONFIG_PATH "$XDG_CONFIG_HOME/ripgrep/config"
set -Ux HISTFILE "$XDG_STATE_HOME/fish/history"
set -Ux RUSTUP_HOME "$XDG_DATA_HOME/rustup"
set -Ux CARGO_HOME "$XDG_DATA_HOME/cargo"
set -Ux GNUPGHOME "$XDG_DATA_HOME/gnupg"
set -Ux GOMODCACHE "$XDG_CACHE_HOME/go/mod"
set -Ux GOPATH "$XDG_DATA_HOME/go"
set -Ux GTK2_RC_FILES "$XDG_CONFIG_HOME/gtk-2.0/gtkrc"
set -Ux LYNX_CFG_PATH "$XDG_CONFIG_HOME/lynx.cfg"
set -Ux NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc"
set -Ux SQLITE_HISTORY "$XDG_DATA_HOME/sqlite_history"
set -Ux TERMINFO "$XDG_DATA_HOME/terminfo"
set -Ux TERMINFO_DIRS "$XDG_DATA_HOME/terminfo:/usr/share/terminfo"
set -Ux TMUX_TMPDIR "$XDG_RUNTIME_DIR"
set -Ux WGETRC "$XDG_CONFIG_HOME/wget/wgetrc"
set -Ux XINITRC "$XDG_CONFIG_HOME/X11/xinitrc"
set -Ux XSERVERRC "$XDG_CONFIG_HOME/X11/xserverrc"
set -Ux _JAVA_OPTIONS "-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"
#: }}}
#: Defaults {{{
set -Ux BROWSER librewolf
set -Ux COLORTERM truecolor
set -Ux EDITOR nvim
set -Ux VISUAL nvim
set -Ux MANPAGER 'nvim +Man!'
set -Ux PAGER less
set -Ux IMAGE mvi
set -Ux OPENER xdg-open
set -Ux READER zathura
set -Ux TERMINAL wezterm
set -Ux VIDEO mpv
#: }}}
#: PATH {{{
find "$HOME/.local/bin" \
    -follow \
    -type d \
    -not -path "$HOME/.local/bin/not_path/*" \
    -not -path "$HOME/.local/bin/not_path" \
    -not -path "$HOME/.local/bin/src/*" \
    -not -path "$HOME/.local/bin/src" | xargs -I {} fish -c 'fish_add_path "$argv"' {}
fish_add_path "$HOME/Applications" "$CARGO_HOME/bin" "$GOPATH/bin"
#: }}}
#: Program configs {{{
set -Ux RUSTC_WRAPPER sccache
set -Ux BAT_THEME wallust
set -Ux ZELLIJ_AUTO_ATTACH true
set -Ux ZELLIJ_AUTO_EXIT true
set -Ux _ZO_EXCLUDE_DIRS "$XDG_CACHE_HOME:$XDG_CACHE_HOME/*" # Zoxide.

# Ls colors (perhaps not needed).
dircolors | sed '/export/d; s/^/set -Ux /; s/;$//; s/LS_COLORS=/LS_COLORS /' | source

set -Ux QT_QPA_PLATFORMTHEME qt6ct # Qt style.
set -Ux OOMOX_QTSTYLEPLUGIN_THEME oomox_wallust # Qt oomox config.

# Fcitx.
# set -Ux GTK_IM_MODULE 'fcitx'
set -Ux QT_IM_MODULE fcitx
set -Ux XMODIFIERS '@im=fcitx'
set -Ux SDL_IM_MODULE fcitx
set -Ux GLFW_IM_MODULE ibus # IME support for kitty

# Swww.
set -Ux SWWW_TRANSITION any
set -Ux SWWW_TRANSITION_STEP 90
set -Ux SWWW_TRANSITION_DURATION 1
set -Ux SWWW_TRANSITION_FPS 60
set -Ux SWWW_TRANSITION_ANGLE 45
# set -Ux SWWW_TRANSITION_POS 'center'
set -Ux SWWW_TRANSITION_BEZIER '.43,1.19,1,.4'
# set -Ux SWWW_TRANSITION_WAVE '20,20'

# Waybg.
set -Ux WAYBG_EXPORT_PATHS "$HOME/.config/rofi/images/:$HOME/.local/sources/Reds/Bento/assets/:$HOME/.local/sources/Reds/dotfiles/sddm/assets/"

# Skim.
[ -n "$DISPLAY" ] && set -l matched "matched:5,matched_bg:0" || set -l matched "matched:0,matched_bg:5"
set -Ux SKIM_DEFAULT_COMMAND 'fd --type f --color always || find . --type f'
set -l TMP_SKIM_DEFAULT_OPTIONS \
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
    --cmd-prompt='\$\ '
#: }}}
#: Less {{{
set -Ux LESS '--exit-follow-on-close --mouse --wheel-lines=5 --wordwrap --ignore-case --quit-if-one-screen --LONG-PROMPT --RAW-CONTROL-CHARS'
set -Ux LESSHISTFILE "$XDG_CACHE_HOME/lesshst"
set -Ux LESSHISTSIZE 10000

# Less color configuration, tput information can be found at man terminfo.
set -Ux LESS_TERMCAP_mb "$(tput bold; tput setaf 2)" # Start blinking, green
set -Ux LESS_TERMCAP_md "$(tput bold; tput setaf 4)" # Start bold, cyan
set -Ux LESS_TERMCAP_me "$(tput sgr0)" # End bold, blinking, standout, underline
set -Ux LESS_TERMCAP_so "$(tput bold; tput setaf 4; tput rev)" # Start stand out, cyan, reverse.
set -Ux LESS_TERMCAP_se "$(tput rmso; tput sgr0)" # End standout, reset
set -Ux LESS_TERMCAP_us "$(tput smul; tput bold; tput setaf 1)" # Start underline, bold, red
set -Ux LESS_TERMCAP_ue "$(tput sgr0)" # End Underline
set -Ux LESS_TERMCAP_mr "$(tput rev)" # Reverse background/foreground colors.
set -Ux LESS_TERMCAP_mh "$(tput dim)" # Enter dim mode.
set -Ux LESS_TERMCAP_ZN "$(tput ssubm)" # Enter subscript mode.
set -Ux LESS_TERMCAP_ZV "$(tput rsubm)" # End subscript mode.
set -Ux LESS_TERMCAP_ZO "$(tput ssupm)" # Enter superscript mode.
set -Ux LESS_TERMCAP_ZW "$(tput rsupm)" # End superscript mode.
#: }}}
#: TTY stuff (must be last!) {{{
set --erase STARSHIP_CONFIG SKIM_DEFAULT_OPTIONS
set -Ux SKIM_DEFAULT_OPTIONS "$TMP_SKIM_DEFAULT_OPTIONS --prompt='󰍉 '"
[ -f "$XDG_CONFIG_HOME/starship/starship.toml" ] && set -Ux STARSHIP_CONFIG "$XDG_CONFIG_HOME/starship/starship.toml"

if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" != /dev/pts/1 ]
    [ -f "$XDG_CACHE_HOME/wallust/colors_tty.sh" ] && . "$XDG_CACHE_HOME/wallust/colors_tty.sh" # Load pywal/wallust tty theme.

    set --erase STARSHIP_CONFIG SKIM_DEFAULT_OPTIONS
    set -Ux SKIM_DEFAULT_OPTIONS "$TMP_SKIM_DEFAULT_OPTIONS --prompt='> '"
    [ -f "$XDG_CONFIG_HOME/starship/starship_tty.toml" ] && set -Ux STARSHIP_CONFIG "$XDG_CONFIG_HOME/starship/starship_tty.toml"
end
#: }}}
