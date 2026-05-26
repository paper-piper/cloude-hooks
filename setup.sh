#!/bin/sh
#
# setup.sh — one-time setup for this repository's commit-hook system.
#
# Git's default hook directory is .git/hooks/, which is intentionally excluded
# from version control. By pointing Git at .githooks/ instead, the hooks live
# alongside the source code, are reviewed in pull requests, and are inherited
# automatically by everyone who clones the repository.
#
# Run this once after cloning:
#   sh setup.sh

# Redirect Git's hook lookup to our version-controlled directory.
git config core.hooksPath .githooks

# Guarantee the hook is executable. Some environments (e.g. Windows/FAT file
# systems, certain zip-based clones) do not preserve the execute bit, so we
# set it explicitly rather than relying on what was committed.
chmod +x .githooks/pre-commit

echo "Setup complete."
echo "Git will now run .githooks/pre-commit before every commit."
