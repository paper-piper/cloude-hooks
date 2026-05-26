#!/bin/sh
#
# lib/validate_filenames.sh
#
# Exports: validate_filenames <staged_file>
#
# Enforces the file-naming rule: the basename of a .txt file must be a
# positive integer — a whole number strictly greater than zero, with no
# leading zeros, decimal points, or non-numeric characters.
#
#   Valid:    1.txt   2.txt   46.txt   100.txt
#   Invalid:  0.txt   01.txt   1.5.txt   notes.txt   .txt
#
# Returns 0 (pass) if the basename matches the positive-integer pattern.
# Returns 1 (fail) otherwise.

validate_filenames() {
    staged_file="$1"

    # Strip the directory component so we test only the base name.
    # ${var##*/} removes the longest prefix ending with "/" — equivalent to
    # calling basename but without the extra process.
    filename="${staged_file##*/}"

    # Regex breakdown:
    #   ^         start of string (nothing may precede the digits)
    #   [1-9]     the first digit must be 1–9, which simultaneously:
    #               - rules out 0 (the number zero is not a positive integer)
    #               - rules out leading zeros (e.g. 01, 007)
    #   [0-9]*    zero or more additional digits (allows 1, 42, 100, …)
    #   \.txt     the literal string ".txt" (dot escaped so it is not "any char")
    #   $         end of string (nothing may follow the extension)
    echo "$filename" | grep -qE '^[1-9][0-9]*\.txt$'
}
