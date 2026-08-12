#!/bin/bash

bash_rc="$HOME/.bashrc"
LS=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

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

    echo "Install $tool? [Y/n]"
    read -pr "[y/n]: " yn
    case $yn in
        [Yy]*) "$installer"  ;;
        [Nn]*) echo "Skipping." ;;
    esac
}

bashrc_install() {
    [[ ! -f "$bash_rc" ]] && {
        echo "There is no .bashrc file!"
        echo "Create one and try again."
        exit_script
    }
}

install_ls() {
    echo "Adding .loader.bashrc to ~/.bashrc..."
    echo "Attempting localscripts import..."

    loader_path="$LS/.loader.bashrc"

    [[ ! -f "$loader_path" ]] && {
        echo "Failed to start localscripts, installation failed."
        exit_script 1
    }

    import_title="# Import LocalScripts"
    grep -q "$import_title" "$bash_rc" && {
        echo -e "\n\n$import_title"
        echo "if [[ \$NOLS ]]; then : Skipping LocalScripts;"
        echo "elif [[ -d '$LS' && -f '$LS/.loader.bashrc' ]]; then"
        echo "  source '$LS/.loader.bashrc'"
        echo "else"
        echo "  echo 'Unable to find .loader.bashrc!'"
        echo "  echo 'Check if it was removed, or reinstall it from GitHub'"
        echo "fi"
    } >>"$bash_rc"

    echo "LocalScripts installed."
}

install_flyline() {
    curl -sSfL https://github.com/HalFrgrd/flyline/releases/latest/download/install.sh | sh
}

echo "Downloading utilities"

# shellcheck disable=SC1091
source "$LS/utils/cum.sh"
source "$LS/.extern-utils.sh"

install_ls
check flyline install_flyline

utils.install

exit_script 0
