#!/bin/bash

# Cheap Utility Manager
# This file can't use LS/bashext utilities because it needs to be bare-minimum for use in
# the LS install script, other than the LS path variable (which can and should be set prior to use)

utils.update() {
    # It's an illusion
    utils.install
}

utils.install() {
    [[ -v utils[@] ]] && source "$LS/.extern-utils.sh"
    for util in "${!utils[@]?}"; do
        util_dat="${utils[$util]}"
        IFS='|' read -ar util <<<"$util_dat"
        __utils.download "$util" "${util[0]}" "${util[1]}"
    done
    unset utils
}

__utils.download() {
    local name="$1" repo="$2" type="$3" arch
    __utils.get_arch || return
    case "$type" in
    "lib") __utils.download.lib ;;
    "util") __utils.download.util ;;
    esac
}

__utils.get_arch() { # -> `arch`
    case $(uname -m) in
    "x86_64") arch="x64" ;;
    "aarch64") arch="a64" ;;
    "armv7l") arch="a32" ;;
    *) {
        echo "Unknown architecture $(uname -m)"
        return 1
    } ;;
    esac
}

__utils.download.tool() {

    local local_bins="$HOME/.local/bin"
    local local_opts="$HOME/.local/opt"
    mkdir -p "$local_opts"
    mkdir -p "$local_bins"

    echo "Downloading $util"

    release_data=$(curl -s "https://api.github.com/repos/$repo/releases/latest")
    release_version=$(echo "$release_data" | jq -r '.tag_name')
    local version_dir="$local_opts/$util/$release_version"
    local download_bin="$version_dir/${util}-lin-${arch}"

    [[ -d "$version_dir" ]] && {
        echo "$util is already up to date ($release_version)"
        return
    }
}

__utils.download.lib() {
    :
}

__utils.download_util() {
    local repo="$1" util="$2" slink="$3" type="$4" arch release_data release_version url

    url=$(echo "$release_data" | jq -r ".assets[] | select(.name | contains(\"lin-${arch}\")) | .browser_download_url")

    echo "Installing $util $release_version"
    mkdir -p "$version_dir"
    ! wget -q --show-progress "$url" -O "$download_bin" && {
        echo "Failed to download $util"
        return 1
    }

    chmod +x "$download_bin"

    case "$type" in
    util)
        echo "Linking $util to $slink"
        ln -sf "$download_bin" "$local_bins/$slink"
        ;;

    lib)
        sudo true || {
            echo "No sudo, can't install."
            return 4
        }

        ;;

    esac
}
