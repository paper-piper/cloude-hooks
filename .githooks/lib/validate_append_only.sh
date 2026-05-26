#!/bin/sh
#
# lib/validate_append_only.sh
#
# Exports: validate_append_only <staged_file>
#
# Enforces the append-only rule: once a file has been committed, every line
# that exists in HEAD must also appear — unchanged, in the same order — at the
# start of the staged version. New lines may be added at the end; nothing else.
#
# Returns 0 (pass) if the staged file's opening lines are identical to HEAD.
# Returns 1 (fail) if any previously committed line was altered or removed.
#
# Two situations always pass without further checks:
#   First commit  — git has no HEAD yet; every file is brand-new.
#   New file      — the file is not yet tracked in HEAD; there is no prior
#                   content to protect.
#
# Algorithm:
#   1. Count how many lines the committed version has  (wc -l).
#   2. Read exactly that many lines from the top of the staged version (head -n).
#   3. If those opening lines equal the full committed content, nothing was
#      changed or removed — the check passes.
#
# "git show HEAD:path" — reads the file from the most recent commit.
# "git show :path"     — reads the staged (index) version of the file.

validate_append_only() {
    staged_file="$1"

    # ── Guard: first commit ────────────────────────────────────────────────
    # git rev-parse HEAD exits non-zero when the repository has no commits yet.
    # Nothing has been committed, so there is nothing to protect.
    if ! git rev-parse HEAD >/dev/null 2>&1; then
        return 0
    fi

    # ── Guard: new file ───────────────────────────────────────────────────
    # git show HEAD:path exits non-zero when the path does not exist in HEAD.
    # A file that has never been committed has no prior content to protect.
    if ! git show "HEAD:$staged_file" >/dev/null 2>&1; then
        return 0
    fi

    # ── Core check ────────────────────────────────────────────────────────

    # How many lines does the committed version contain?
    # wc -l counts newline characters, so "tr -d ' '" strips the whitespace
    # padding that some implementations of wc add around the number.
    committed_line_count=$(git show "HEAD:$staged_file" | wc -l | tr -d ' ')

    # Read that many lines from the top of the staged file.
    # If the staged file is shorter than the committed version, head -n will
    # return fewer lines — the comparison below will then correctly fail.
    staged_opening_lines=$(git show ":$staged_file" | head -n "$committed_line_count")

    # Capture the full committed content for the side-by-side comparison.
    committed_content=$(git show "HEAD:$staged_file")

    # The opening lines of the staged file must be byte-for-byte identical to
    # the committed content. Any edit — even a single changed character — fails.
    [ "$staged_opening_lines" = "$committed_content" ]
}
