#!/bin/sh

# Passes if the staged file begins with the exact same lines as the committed version.
# New files and the very first commit always pass.
validate_append_only() {
    filepath="$1"

    # No HEAD yet (first commit) — nothing committed to protect
    if ! git rev-parse HEAD >/dev/null 2>&1; then
        return 0
    fi

    # File is new (not yet tracked in HEAD) — no prior content to protect
    if ! git show "HEAD:$filepath" >/dev/null 2>&1; then
        return 0
    fi

    committed_lines=$(git show "HEAD:$filepath" | wc -l | tr -d ' ')
    staged_prefix=$(git show ":$filepath" | head -n "$committed_lines")
    committed=$(git show "HEAD:$filepath")

    [ "$staged_prefix" = "$committed" ]
}
