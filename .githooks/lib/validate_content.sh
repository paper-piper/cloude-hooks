#!/bin/sh
#
# lib/validate_content.sh
#
# Exports: validate_content <staged_file>
#
# Enforces the content rule: no line in a .txt file may begin with the word
# "delete". The check is intentionally case-sensitive — "Delete" and "DELETE"
# are permitted; only the exact lowercase "delete" is forbidden.
#
# Returns 0 (pass) if no line starts with "delete".
# Returns 1 (fail) if at least one line starts with "delete".
#
# Why "git show :path" instead of reading the file directly?
# The working-tree copy and the staged (index) copy can differ. For example,
# a developer may have staged a clean version but then kept editing the file.
# "git show :path" (colon with no tree-ish) always reads the staged copy —
# the exact bytes that would be recorded if the commit went through.

validate_content() {
    staged_file="$1"

    # Scan the staged content for any line that begins with "delete".
    # grep -q suppresses all output; only the exit status matters here.
    # The ^ anchor matches the start of a line (grep operates line-by-line).
    if git show ":$staged_file" | grep -q '^delete'; then
        return 1
    fi

    return 0
}
