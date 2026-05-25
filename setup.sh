#!/bin/sh

git config core.hooksPath .githooks
chmod +x .githooks/pre-commit
echo "Git hooks configured: pre-commit hook is now active."
