#!/bin/bash

track() {
    local FORCE_DEBUG=true cmd="$1"
    shift
    debug
    set -x

    "$cmd" "$*"

    set +x
    core::hide_trace
    debug false
}