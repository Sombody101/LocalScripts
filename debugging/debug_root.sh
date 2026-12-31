#!/bin/bash

using bashext/debugging/track

debug() {
    [[ "$1" ]] && { 
        debug-stop
        return
    }
    
    export DEBUG=1
    set -x
}

debug-stop() {
    unset DEBUG
    set +x
}