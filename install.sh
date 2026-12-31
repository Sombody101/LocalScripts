#!/bin/bash

[[ ! "$FORCE_DEBUG" ]] && {
    echo "This script is incredibly broken. Set the variable 'FORCE_DEBUG' to run it."
}

bash_rc="$HOME/.bashrc"
LS=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

while getopts "a" opt; do
    case "$opt" in
    a) readonly INSTALL_ALL=true ;;
    *) echo "Unknown arg '$OPTARG'" ;;
    esac
done

exit_script() {
    # In case someone sourced the file instead of running it with bash
    unset bash_rc

    if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
        exit "${1:-1}"
    else
        return "${1:-1}"
    fi
}

check() {
    local tool="$1" installer="$2"

    [[ "$INSTALL_ALL" ]] && {
        "$installer"
        return
    }

    echo "Install $tool? [Y/n]"
    read -p "[y/n]: " yn
    case $yn in
    [Yy]*) $installer ;;
    [Nn]*) echo "Skipping." ;;
    esac
}

install_ls() {
    echo "Adding .loader.bashrc to ~/.bashrc..."

    local loader_path="$LS/.loader.bashrc"

    [[ ! -f "$loader_path" ]] && {
        echo "Failed to start localscripts, installation failed."
        exit_script 1
    }

    local import_title="# Import LocalScripts"
    grep -q "$import_title" "$bash_rc" || {
        local state="already "
        cat <<EOF

$import_title
if [[ \$NOLS ]]; then : Skipping LocalScripts;
elif [[ -d '$LS' && -f '$LS/.loader.bashrc' ]]; then
  source '$LS/.loader.bashrc'
else"
  echo 'Unable to find .loader.bashrc!'
  echo 'Check if it was removed, or reinstall it from GitHub'
fi
EOF
    } >>"$bash_rc"

    echo "LocalScripts ${state}installed."
}

install_flyline() {
    # shellcheck disable=SC1090
    source <(curl -sSfL https://flyline.sh/install)
}

#######################################################

echo "Downloading utilities"

# shellcheck disable=SC1091
source "$LS/utils/cum.sh"
source "$LS/.extern-utils.sh"

install_ls
{
    command -v flyline 2>/dev/null ||
        [[ -f "$HOME/.local/lib/libflyline.so" ]]
} || check flyline install_flyline

utils.install

exit_script 0
