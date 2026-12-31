#!/usr/bin/env bash
# Render a theme, link the generated files into ~/.config and reload running apps.
# See ./apply.sh --help
exec python3 "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/apply.py" "$@"
