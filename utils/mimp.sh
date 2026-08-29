#!/bin/bash

#
# This file can't use other functions or modules defined in other files because this provides the importing functionality to include them.
#

# Set search dir:
setspace() {
    local path="$*"

    [[ ! "$path" || "$path" == "--reset" ]] && {
        export __using_path="${LS?}"
        return
    }

    export __using_path="$path"
}

alias getspace='echo "$__using_path"'
setspace "$__using_path" # Reset namespace

# Import
using() {
    # using: Script managed importer
    core::hide_trace

    [[ "$1" == "-h" ]] && {
        echo ".loader.bashrc: using"
        echo "  <file path> <option> | <-space> <path>"
        echo "  -f: Hide errors"
        echo "  -o: Verbose info"
        return
    }

    local file="$1"

    [[ "$file" == "-space" ]] && {
        shift
        setspace "$*"
        return
    }

    if [[ -f "$file" ]]; then
        # The file path is local
        file="$(realpath "$file")"

    # Check if arg is not an absolute path
    elif [[ ! "$file" =~ ^/|~ ]]; then
        local scripts=("$__using_path/$file"*)
        local s_len="${#scripts[@]}"

        if [[ "$s_len" -gt 1 ]]; then
            # More than one script found with this name (or prefix)

            core::warn "Found multiple scripts starting with '$file':"
            for item in "${scripts[@]}"; do
                echo -e "\t- $item"
            done

            addmimp many "[deeppink4_1]atmp_path:[/]" "$file"
            return 1
        fi

        file="${scripts[0]}"

        [[ "$file" == *\* ]] && {
            file="${file%?}"
            core::warn "Unable to find '$file'"
            addmimp 1 "[deeppink4_1]atmp_path:[/]" "$file"
            return 1
        }

    else
        [[ "$2" != '-f' ]] && {
            core::warn "Unable to find '$file'"
            addmimp 1 "[deeppink4_1]atmp_path:[/]" "$file"
            return 1
        }

        addmimp void "[darkviolet]soft_path:[/]" "$file"
        return 1
    fi

    addmimp found "[dodgerblue]full_path:[/]" "$file" # "$(realpath "$file")"

    core::show_trace
    # shellcheck disable=SC1090
    source "$file"
    local result="$?"
    core::hide_trace
    [[ ! "$result" -eq 0 ]] && {
        addmimp found "[red]full_path: [[Script crashed][/]" "$file" # "$(realpath "$file")"
    }

    if [[ "$2" == '-o' ]]; then
        gecho "[blue]'$file' found [[$1]][/]"
        return 0
    fi
}

MANAGED_LOADED=()

addmimp() {
    [[ "$1" == "-h" ]] && {
        echo "managed_importer.sh: add_managed_import"
        echo "  <arg1> : Status code [0|1|2, found|not found|found many]"
        echo "  <arg2> : Message"
        echo "  [arg2 == \$NULL => arg2<=>arg1]"
        return
    }

    local status=1 message

    if [[ ! "$2" ]]; then
        # only one argument, assume it's good
        message="$1"
    else
        status="$1"
        message="$2"
        file="$3"
    fi

    case $status in
    0 | found) {
        status="[steelblue1][[FOUND]"
    } ;;
    1 | void) {
        status="[red][[VOID ]"
    } ;;
    2 | many) {
        status="[red][[MANY ]"
    } ;;
    *) {
        status="$1[[$2]"
        shift 2
        message="$*"
    } ;;
    esac

    MANAGED_LOADED+=("$(gecho "$status $message [darkorange]$file"'[/]')")
}

# Same as 'loaded', but less involvement
alias mimports='array MANAGED_LOADED'

LOADED=()

regload() {
    core::hide_trace
    __add_reg "[[[magenta]+[/]]:" "$*"
}

regnload() {
    core::hide_trace
    __add_reg "[[[red]-[/]]:" "$*"
}

__add_reg() {
    LOADED+=("$(gecho "$1 [darkorange]$2[/]")")
}

alias loaded='array LOADED'
