#!/usr/bin/env sh

# Cd to script directory.
current_pwd="$(dirname -- "${0}")"
cd "${current_pwd}" || exit 1

# Install paru if not already installed.
if ! which paru >/dev/null 2>&1; then
        # Setup tmp paru directory.
        tmp_paru="$(mktemp -d)"
        trap 'rm -rf "${tmp_paru}"' 0 1 15

        # Install paru.
        git clone 'https://aur.archlinux.org/paru.git' "${tmp_paru}/paru"
        cd "${tmp_paru}/paru" || exit 1
        sudo makepkg --noconfirm -si || exit 1

        # Cd back to script directory.
        cd "${current_pwd}" || exit 1
fi

# Install required packages.
pkg_list="${current_pwd}/pkgs"
sed '/^#/d; s/#.*//g; /^$/d' <"${pkg_list}" | xargs -ro paru --needed -S

# Exit if stow isn't installed.
if ! which stow >/dev/null 2>&1; then
        echo 'ERROR: gnu stow binary could not be found.'
        exit 1
fi

# echo 'preload' | sudo tee -a /etc/rc.local >/dev/null
# echo 'powertop --auto-tune' | sudo tee -a /etc/rc.local >/dev/null

# Prevent stow from symlinking whole dirs.
mkdir -pv \
        "${XDG_CACHE_HOME:-${HOME}/.cache}/zellij" \
        "${XDG_CONFIG_HOME:-${HOME}/.config}/mpd" \
        "${XDG_CONFIG_HOME:-${HOME}/.config}/yazi" \
        "${XDG_CONFIG_HOME:-${HOME}/.config}/transmission" \
        "${XDG_DATA_HOME:-${HOME}/.local/share}" \
        "${HOME}/.librewolf"

stow --adopt -d "${current_pwd}" -t "${HOME}" . # Symlink dotfiles with stow.

# vim:fileencoding=utf-8:foldmethod=marker
