# If not running interactively, don't do anything.
not status is-interactive && return

alias mpv 'mpv --fs'
alias mvi 'mvi --fs'
abbr bc 'bc -lq'
abbr cal 'cal --color=auto -sy'
abbr chmod 'chmod --preserve-root -c'
abbr chown 'sudo chown --preserve-root -c'
abbr diff 'diff --color=auto -Ebsu'
abbr fc-cache 'fc-cache -rv'
abbr fd 'fd --color auto --hidden'
abbr free 'free -hwtl'
abbr grep 'grep --color=auto'
abbr mv 'mv -vi'
abbr cp 'cp -Lrvi'
abbr ln 'ln -svi'
abbr rm 'rm -rvI'
abbr mkdir 'mkdir -pv'
abbr tree 'tree --dirsfirst --gitignore -aFL 2 '
abbr df 'df -Th'
abbr du 'du -sh'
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

if [ -n "$DISPLAY" ]
    abbr duf 'duf -theme ansi'
    abbr lsblk 'lsblk -f'
    abbr eza 'eza --group-directories-first --color=always --icons'
    abbr cat bat
    alias ls 'eza --group-directories-first --color=always --icons -a'
else
    abbr duf 'duf -theme ansi -style ascii'
    abbr lsblk 'lsblk -if'
    abbr bat 'bat --decorations=never'
    abbr cat 'bat --decorations=never'
    abbr eza 'eza --group-directories-first --color=always --icons=never'
    abbr tv 'tv --input-prompt ">"'
    alias ls 'eza --group-directories-first --color=always --icons=never -a'
    alias rmpc='rmpc_tty'
end

set -l choosen_editor "$EDITOR"
[ -z "$EDITOR" ] && for editor in nvim vim vi nano
    [ -x "$(command -v "$editor")" ] && set choosen_editor "$editor" && continue
end
abbr v "$choosen_editor"

abbr -a !! --position anywhere --function bang_bang
abbr -a !'$' --position anywhere --function bang_dollar
