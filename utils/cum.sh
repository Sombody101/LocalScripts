#!/bin/bash

# Cheap Utility Manager
# This file can't use LS/bashext utilities because it needs to be bare-minimum for use in
# the LS install script, other than the LS path variable (which can and should be set prior to use)

utils.update() {
    utils.install
}

utils.install() {
    command -v jq >/dev/null || { echo "Missing jq"; return 1; }

    local -A utils=()
    local extern_file="$LS/.extern-utils.sh"
    local name spec repo kind

    [[ -f "$extern_file" ]] && source "$extern_file"
    [[ ${#utils[@]} -eq 0 ]] && return 0

    for name in "${!utils[@]}"; do
        spec="${utils[$name]}"
        IFS='|' read -r repo kind <<<"$spec"
        __utils.install_entry "$name" "$repo" "$kind" || return 1
    done
}

__utils.get_arch() {
    case "$(uname -m)" in
    x86_64) printf '%s\n' "x64" ;;
    aarch64) printf '%s\n' "a64" ;;
    armv7l) printf '%s\n' "a32" ;;
    *)
        printf 'Unsupported architecture: %s\n' "$(uname -m)" >&2
        return 1
        ;;
    esac
}

__utils.install_entry() {
    local name="$1" repo="$2" kind="$3"
    local arch api_url release_json tag version_dir asset_url archive_path

    arch="$(__utils.get_arch)" || return 1
    api_url="https://api.github.com/repos/${repo}/releases/latest"

    release_json="$(curl -fsSL "$api_url")" || {
        printf 'Failed to query release metadata for %s\n' "$repo" >&2
        return 1
    }

    tag="$(printf '%s\n' "$release_json" | jq -r '.tag_name // empty')"
    [[ -n "$tag" ]] || {
        printf 'Missing release tag for %s\n' "$repo" >&2
        return 1
    }

    version_dir="$HOME/.local/opt/${name}/${tag}"
    if [[ -d "$version_dir" ]]; then
        printf '%s is current (%s)\n' "$name" "$tag"
        return 0
    fi

    asset_url="$(printf '%s\n' "$release_json" | jq -r --arg pattern "lin-${arch}" '
        [.assets[] | select(.name | contains($pattern)) | .browser_download_url][0] // empty
    ')"
    [[ -n "$asset_url" ]] || {
        printf 'No matching asset for %s (%s)\n' "$name" "$arch" >&2
        return 1
    }

    mkdir -p "$version_dir" "$HOME/.local/bin" "$HOME/.local/lib"
    archive_path="${version_dir}/asset.bin"

    wget -q --show-progress "$asset_url" -O "$archive_path" || {
        rm -rf "$version_dir"
        printf 'Download failed for %s\n' "$name" >&2
        return 1
    }

    case "$kind" in
    util) __utils.install_util "$name" "$archive_path" "$version_dir" ;;
    lib) __utils.install_lib "$name" "$archive_path" "$version_dir" ;;
    *)
        printf 'Unknown package type: %s\n' "$kind" >&2
        return 1
        ;;
    esac
}

__utils.install_util() {
    local name="$1"
    local archive_path="$2"
    local version_dir="$3"
    local bin_path="${version_dir}/${name}"

    mv "$archive_path" "$bin_path"
    chmod +x "$bin_path"
    ln -sf "$bin_path" "$HOME/.local/bin/${name}"
}

__utils.install_lib() {
    local name="$1"
    local archive_path="$2"
    local version_dir="$3"
    local so_path="${version_dir}/${name}.so"
    local autoload_file="$HOME/.local/lib/builtins.bash"

    mv "$archive_path" "$so_path"
    chmod 644 "$so_path"

    touch "$autoload_file"
    grep -Fq "enable -f ${so_path} ${name}" "$autoload_file" ||
        printf 'enable -f %s %s\n' "$so_path" "$name" >>"$autoload_file"
}
