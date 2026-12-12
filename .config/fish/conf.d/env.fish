# Only run on login.
not status is-login && return
[ -n "$__FISH_HASSET_UVARS" ] && return
set -Ux __FISH_HASSET_UVARS 1

function setuvar
    if test (count $argv) -ne 2
        echo "Usage: setuvar <variable_name> <value>"
        return 1
    end

    set -l var_name $argv[1]
    set -l var_value $argv[2]

    if ! set -qU $var_name
        set -Ux $var_name $var_value
    else
        if test "$$var_name" = "$var_value"
            return 0
        else
            set -eU $var_name
            set -Ux $var_name $var_value
        end
    end
end

# Defaults.
setuvar BROWSER librewolf
setuvar COLORTERM truecolor
setuvar EDITOR nvim
setuvar VISUAL nvim
setuvar MANPAGER 'nvim +Man!'
setuvar PAGER less
setuvar IMAGE mvi
setuvar OPENER xdg-open
setuvar READER zathura
setuvar TERMINAL wezterm
setuvar VIDEO mpv

# XDG directory specifications.
setuvar XDG_CONFIG_HOME "$HOME/.config"
setuvar XDG_CACHE_HOME "$HOME/.cache"
setuvar XDG_DATA_HOME "$HOME/.local/share"
setuvar XDG_STATE_HOME "$HOME/.local/state"
setuvar CARGO_HOME "$XDG_DATA_HOME/cargo"
setuvar GNUPGHOME "$XDG_DATA_HOME/gnupg"
setuvar GOMODCACHE "$XDG_CACHE_HOME/go/mod"
setuvar GOPATH "$XDG_DATA_HOME/go"
setuvar GTK2_RC_FILES "$XDG_CONFIG_HOME/gtk-2.0/gtkrc"
setuvar HISTFILE "$XDG_STATE_HOME/fish/history"
setuvar LYNX_CFG_PATH "$XDG_CONFIG_HOME/lynx.cfg"
setuvar NODE_REPL_HISTORY "$XDG_CACHE_HOME/node_repl_history"
setuvar NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc"
setuvar PYTHON_HISTORY "$XDG_CACHE_HOME/python_history"
setuvar RUSTUP_HOME "$XDG_DATA_HOME/rustup"
setuvar SQLITE_HISTORY "$XDG_DATA_HOME/sqlite_history"
setuvar TERMINFO "$XDG_DATA_HOME/terminfo"
setuvar TERMINFO_DIRS "$XDG_DATA_HOME/terminfo:/usr/share/terminfo"
setuvar TMUX_TMPDIR "$XDG_RUNTIME_DIR"
setuvar WGETRC "$XDG_CONFIG_HOME/wget/wgetrc"
setuvar XINITRC "$XDG_CONFIG_HOME/X11/xinitrc"
setuvar XSERVERRC "$XDG_CONFIG_HOME/X11/xserverrc"
setuvar _JAVA_OPTIONS "-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"
setuvar RIPGREP_CONFIG_PATH "$XDG_CONFIG_HOME/ripgrep/config"

# PATH.
eval "$(find "$HOME/.local/bin" \
        -follow \
        -type d \
        -not -path "$HOME/.local/bin/not_path/*" \
        -not -path "$HOME/.local/bin/not_path" -printf 'fish_add_path --append %p\n')"
fish_add_path --append "$HOME/Applications" "$CARGO_HOME/bin" "$GOPATH/bin"

# Program configs.
setuvar RUSTC_WRAPPER sccache
setuvar ZELLIJ_AUTO_ATTACH true
setuvar ZELLIJ_AUTO_EXIT true
setuvar XMAKE_THEME wallust

# Zoxide.
setuvar _ZO_EXCLUDE_DIRS "$XDG_CACHE_HOME:$XDG_CACHE_HOME/*"
setuvar _ZO_RESOLVE_SYMLINKS 1
setuvar _ZO_ECHO 1

# Ls colors (perhaps not needed).
dircolors | sed '/export/d; s/^/setuvar /; s/;$//; s/LS_COLORS=/LS_COLORS /' | source

# QT.
setuvar QT_SCREEN_SCALE_FACTORS 1
setuvar QT_AUTO_SCREEN_SCALE_FACTOR 1
setuvar QT_ENABLE_HIGHDPI_SCALING 1
setuvar QT_SCALE_FACTOR 1.4
setuvar QT_QPA_PLATFORMTHEME qt6ct # Qt style.
setuvar OOMOX_QTSTYLEPLUGIN_THEME oomox_wallust # Qt oomox config.

# Fcitx.
# setuvar GTK_IM_MODULE 'fcitx'
setuvar QT_IM_MODULE fcitx
setuvar XMODIFIERS '@im=fcitx'
setuvar SDL_IM_MODULE fcitx
setuvar GLFW_IM_MODULE ibus # IME support for kitty

# Awww.
# setuvar AWWW_TRANSITION_POS 'center'
# setuvar AWWW_TRANSITION_WAVE '20,20'
setuvar AWWW_TRANSITION any
setuvar AWWW_TRANSITION_ANGLE 45
setuvar AWWW_TRANSITION_BEZIER '.43,1.19,1,.4'
setuvar AWWW_TRANSITION_DURATION 1
setuvar AWWW_TRANSITION_FPS 60
setuvar AWWW_TRANSITION_STEP 90

# Skim.
setuvar SKIM_DEFAULT_COMMAND 'fd --type f --color always || find . --type f'

# Rip.
setuvar RIP_GRAVEYARD "$XDG_CACHE_HOME/rip"

# Less (tput information can be found at man terminfo).
setuvar LESS '--exit-follow-on-close --mouse --wheel-lines=5 --wordwrap --ignore-case --quit-if-one-screen --LONG-PROMPT --RAW-CONTROL-CHARS'
setuvar LESSHISTFILE "$XDG_CACHE_HOME/lesshst"
setuvar LESSHISTSIZE 10000
setuvar LESS_TERMCAP_mb "$(tput bold; tput setaf 2)" # Start blinking, green
setuvar LESS_TERMCAP_md "$(tput bold; tput setaf 4)" # Start bold, cyan
setuvar LESS_TERMCAP_me "$(tput sgr0)" # End bold, blinking, standout, underline
setuvar LESS_TERMCAP_so "$(tput bold; tput setaf 4; tput rev)" # Start stand out, cyan, reverse.
setuvar LESS_TERMCAP_se "$(tput rmso; tput sgr0)" # End standout, reset
setuvar LESS_TERMCAP_us "$(tput smul; tput bold; tput setaf 1)" # Start underline, bold, red
setuvar LESS_TERMCAP_ue "$(tput sgr0)" # End Underline
setuvar LESS_TERMCAP_mr "$(tput rev)" # Reverse background/foreground colors.
setuvar LESS_TERMCAP_mh "$(tput dim)" # Enter dim mode.
setuvar LESS_TERMCAP_ZN "$(tput ssubm)" # Enter subscript mode.
setuvar LESS_TERMCAP_ZV "$(tput rsubm)" # End subscript mode.
setuvar LESS_TERMCAP_ZO "$(tput ssupm)" # Enter superscript mode.
setuvar LESS_TERMCAP_ZW "$(tput rsupm)" # End superscript mode.
