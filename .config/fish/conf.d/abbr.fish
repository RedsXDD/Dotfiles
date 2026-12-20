# If not running interactively, don't do anything.
not status is-interactive && return

alias mpv 'mpv --fs'
alias mvi 'mvi --fs'
abbr bc 'bc -lq'
abbr cal 'cal --color=auto -sy'
abbr chmod 'chmod --preserve-root -c'
abbr chown 'sudo chown --preserve-root -c'
abbr fc-cache 'fc-cache -rv'
abbr fd 'fd --color auto --hidden'
abbr free 'free -hwtl'
abbr grep 'grep --color=auto'
abbr mv 'mv -vi'
abbr cp 'cp -Lrvai'
abbr ln 'ln -svi'
abbr mkdir 'mkdir -pv'
abbr tree 'tree --dirsfirst --gitignore -aFL 2 '
abbr ps 'ps -aux'
abbr p 'paru --color=always'
abbr lynx 'lynx -vikeys'
abbr glow 'glow -ap'
abbr info 'info --vi-keys --init-file ~/.config/infokey'
abbr q exit
abbr cl fetch
abbr sudo 'doas --'
abbr doas 'doas --'
abbr su 'su -lw DISPLAY'
abbr yazi yazicd
abbr y yazicd
abbr yi 'cdi && yazicd'
abbr pacman 'pacman --color=always'
abbr --add objdump --position command --set-cursor='%' 'objdump --show-all-symbols --unicode=highlight --disassembler-color=on --disassembler-options=intel --disassemble --reloc % | less'

for command in locale-gen mount passwd mandb umount updatedb useradd userdel usermod smartctl
    abbr "$command" "sudo $command"
end

if ! which delta >/dev/null 2>&1
    abbr diff 'diff --color=auto -Ebsu'
else
    set -l config_fpath "$HOME/.config/git/delta.gitconfig"
    [ -f "$config_fpath" ] && set -l cmd "delta --config $config_fpath --features wallust" || set -l cmd delta
    abbr diff "$cmd"
end

if ! which rip >/dev/null 2>&1
    alias rm 'rm -rvI'
else
    alias rm 'rip '
end

set -l dustcmd
set -l dyskcmd
if [ -n "$DISPLAY" ]
    abbr lsblk 'lsblk -f'
    abbr eza 'eza --group-directories-first --color=always --icons'
    abbr cat bat
    alias ls 'eza --group-directories-first --color=always --icons -a'
    set dustcmd dust
    set dyskcmd 'dysk --bar-width 20 --cols label+mount+filesystem+disk+type+free+used+size+use'
else
    abbr lsblk 'lsblk -if'
    abbr bat 'bat --decorations=never'
    abbr cat 'bat --decorations=never'
    abbr eza 'eza --group-directories-first --color=always --icons=never'
    abbr tv 'tv --input-prompt ">"'
    alias ls 'eza --group-directories-first --color=always --icons=never -a'
    alias rmpc='rmpc_tty'
    set dustcmd 'dust --screen-reader'
    set dyskcmd 'dysk --ascii --bar-width 20 --cols label+mount+filesystem+disk+type+free+used+size+use'
end

which dysk >/dev/null 2>&1 && abbr dysk "$dyskcmd" && abbr df "$dyskcmd" || abbr df 'df --print-type --human-readable'
which dust >/dev/null 2>&1 && abbr dust "$dustcmd" && abbr du "$dustcmd" || abbr --add du --position command --set-cursor='%' 'sudo du --max-depth=1 --human-readable % | sort --human-numeric-sort --reverse'

set -l choosen_editor "$EDITOR"
[ -z "$EDITOR" ] && for editor in nvim vis vim vi nano
    [ -x "$(command -v "$editor")" ] && set choosen_editor "$editor" && continue
end
abbr v "$choosen_editor"

abbr -a !! --position anywhere --function bang_bang
abbr -a !'$' --position anywhere --function bang_dollar
