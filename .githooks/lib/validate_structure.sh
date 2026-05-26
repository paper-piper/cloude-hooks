#!/bin/sh
#
# lib/validate_structure.sh
#
# Exports: validate_structure <staged_file>
#
# Enforces the repository layout rules:
#   1. No .txt files at the repo root — every file must have a parent directory.
#   2. The parent directory must be a version folder named V_<N>.<N>.<N>
#      where each <N> is one or more digits (e.g. V_1.0.0, V_12.3.400).
#   3. Version folders must be direct children of the repo root — they cannot
#      be nested inside other directories (no V_1.0.0/subdir/file.txt).
#
# Returns 0 (pass) if the path is exactly one level deep and the parent
#         directory name matches the version-folder pattern.
# Returns 1 (fail) for any other layout.
#
# Approach: POSIX parameter expansion lets us isolate path segments without
# spawning a subshell or calling external tools like dirname/basename.
#   ${var%%/*}  strips the longest suffix starting with "/" → the first segment
#   ${var#*/}   strips the shortest prefix ending with "/"  → everything after

validate_structure() {
    staged_file="$1"

    # Isolate the leading path segment (what comes before the first "/").
    version_dir="${staged_file%%/*}"

    # Isolate everything that follows the first "/".
    sub_path="${staged_file#*/}"

    # ── Rule 1: file must not be at the repo root ──────────────────────────
    # If stripping "/*" changed nothing, there was no "/" in the path at all,
    # meaning the file is a direct child of the repo root with no parent folder.
    if [ "$version_dir" = "$staged_file" ]; then
        return 1
    fi

    # ── Rule 3: no nesting — exactly one directory level ──────────────────
    # After removing the first segment, if the remainder still contains a "/"
    # the file is more than one level deep (e.g. V_1.0.0/subdir/file.txt).
    case "$sub_path" in
        */*) return 1 ;;
    esac

    # ── Rule 2: parent directory must be a valid version folder ───────────
    # Pattern: V_  — literal prefix
    #          [0-9]+  — one or more digits (major version component)
    #          \.      — literal dot (escaped so it is not "any character")
    #          [0-9]+  — one or more digits (minor version component)
    #          \.      — literal dot
    #          [0-9]+  — one or more digits (patch version component)
    #          $       — nothing else allowed after the patch number
    echo "$version_dir" | grep -qE '^V_[0-9]+\.[0-9]+\.[0-9]+$'
}
