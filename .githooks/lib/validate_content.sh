#!/bin/sh

# Passes if no line in the staged version of the file starts with "delete".
validate_content() {
    filepath="$1"
    if git show ":$filepath" | grep -q '^delete'; then
        return 1
    fi
    return 0
}
