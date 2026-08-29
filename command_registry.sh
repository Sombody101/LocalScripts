#!/bin/bash

__REGISTERED_COMMANDS=()
_PAD_SIZE=20

regload "$BACKS/command_parser.sh"

command_not_found_handle() {
    local cmd="$1"

    # Check if the command is a variable
    if [[ "$cmd" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        local out="${!cmd}"
        [[ "$out" ]] && {
            echo "$out"
            return
        }
    fi

    # Otherwise, print the command not found error
    printf '%sbash: %s%s: %sCommand not found%s\n' "$BLUE" "$YELLOW" "$cmd" "$RED" "$NORM"
    __report_command "$cmd"
    return 127
}

__report_command() {
    if [ -x /usr/lib/command-not-found ]; then
        /usr/lib/command-not-found -- "$1"
        return $?
    else
        if [ -x /usr/share/command-not-found/command-not-found ]; then
            /usr/share/command-not-found/command-not-found -- "$1"
            return $?
        else

            return 127
        fi
    fi
}

__log_missing() {
    local cmd="$1"
    [[ ! "$cmd" ]] && {
        core::error "No command argument given"
        return
    }
    printf '%sbash: %s%s: %sCommand not found%s\n' "$BLUE" "$YELLOW" "$cmd" "$RED" "$NORM"
}

alias search='__report_command'

#alias register_module='core::obsolete register_module regmod; regmod'
obsolete register_module regmod

# There's no real reason for this to exist, I'm likely going to phase it out.
alias 'regmod'=':'
false && regmod() {
    core::hide_trace
    local export_mod=false module_name fn_list

    [[ "$1" == "export" ]] && {
        export_mod=true
        shift
    }

    local -A fn_index=()
    local name ns

    while read -r name; do
        ns=""
        case "$name" in
        *.*) ns="${name%%.*}" ;;
        *::*) ns="${name%%::*}" ;;
        esac

        [[ -n "$ns" ]] && fn_index["$ns"]+="$name "
    done < <(compgen -A function)

    for module_name in "$@"; do
        [[ -z "$module_name" ]] && {
            core::error "No module names given"
            return
        }

        fn_list="${fn_index[$module_name]}"

        [[ -z "$fn_list" ]] && {
            core::error "Failed to find any defined commands for module '$module_name'"
            return
        }

        local matched_cmds=($fn_list)

        __REGISTERED_COMMANDS+=("${matched_cmds[@]}")
        $export_mod && export -f "${matched_cmds[@]}"

        core::verbose "[cyan]MODULE REGISTERED: ${module_name}[/]"
    done
}

cmds() {
    local module_name

    module_name="$1"

    [[ ! "$module_name" ]] && {
        array __REGISTERED_COMMANDS
        return
    }

    while IFS= read -r cmd; do
        [[ $cmd =~ ^$module_name. ]] && echo "$cmd"
    done < <(array __REGISTERED_COMMANDS)
}
