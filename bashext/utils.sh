#!/bin/bash

path.pathify() {
    IFS="/"
    echo "$*"
    unset IFS
}

path.prepend() {
    core::hide_trace
    [[ ! "$1" ]] && {
        core::warn "No path given to add to \$PATH"
        return 1
    }

    [[ ":$PATH:" != *":$1:"* && -d "$1" ]] && export PATH="$1:$PATH"
}

path.add() {
    core::hide_trace
    [[ ! "$1" ]] && {
        core::warn "No path given to add to \$PATH"
        return 1
    }

    [[ ":$PATH:" != *":$1:"* && -d "$1" ]] && export PATH="$PATH:$1"
}

path.show() {
    tr ':' '\n' <<<"$PATH"
}

path.towin() {
    if [[ ! "$*" ]]; then
        wslpath -w "$(pwd)"
    else
        wslpath -w "$*"
    fi
}

path.towsl() {
    core::hide_trace
    local path

    if [[ ! "$*" ]]; then
        path="$(wslpath -u "$(pwd)")"
    else
        path="$(wslpath -u "$*")"
    fi

    echo "$path" | tr -d "'"
}

alias wcd='path.cdtowsl'
path.cdtowsl() {
    # shellcheck disable=SC2164 # It already returns. No point adding '|| return'
    cd "$(path.towsl "$*"/ | sed 's/\\//g')"
}

path.trim_spaces() {
    export PATH="$(echo "$PATH" | tr ':' '\n' | grep -v -E ' |/mnt/c' | paste -sd: -)"
}

array.contains() {
    local search_string
    local -n array="$1"

    shift
    search_string="$*"
    [[ " ${array[*]} " =~ [[:space:]]${search_string}[[:space:]] ]]
}

findf() {
    local file="$1" # result # dir="${2:-.}"

    if [[ -z "$file" ]]; then
        core::warn "No file name"
        return 1
    fi

    find . -type f -name "$file" 2>/dev/null
}

# Print variables and their values (debugging)
lvar() {
    local count=0

    for var in "$@"; do
        echo "$count: $var: \`${!var}\`"
        ((count++))
    done
}

time.seconds_until_date() {
    local target_date current_epoch target_epoch seconds

    target_date="$*"
    current_epoch=$(date +%s)
    target_epoch=$(date -d "$target_date" +%s)
    seconds=$((target_epoch - current_epoch))

    printf "%'.f seconds\n" "$seconds"
}

flag HOME && {
    readonly D4D="/mnt/e/Downloads/hehehe/de4dot"
    alias d4d="$D4D/de4dot.exe"
}

dir.sizes() {
    for item in ./* ./.*; do
        du -sh "$item"
    done
}

regmod path \
    array \
    string \
    time \
    git \
    dir
