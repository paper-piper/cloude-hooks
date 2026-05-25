#!/bin/sh

# Passes if filepath is exactly one level deep inside a V_N.N.N directory.
validate_structure() {
    filepath="$1"
    dir="${filepath%%/*}"
    rest="${filepath#*/}"

    # No slash — file sits at the repo root
    if [ "$dir" = "$filepath" ]; then
        return 1
    fi

    # More than one slash — too deeply nested
    case "$rest" in
        */*) return 1 ;;
    esac

    # Parent directory must be V_<digits>.<digits>.<digits>
    echo "$dir" | grep -qE '^V_[0-9]+\.[0-9]+\.[0-9]+$'
}
