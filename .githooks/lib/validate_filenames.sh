#!/bin/sh

# Passes if the filename (basename) is a positive integer with a .txt extension.
validate_filenames() {
    filepath="$1"
    filename="${filepath##*/}"
    echo "$filename" | grep -qE '^[1-9][0-9]*\.txt$'
}
