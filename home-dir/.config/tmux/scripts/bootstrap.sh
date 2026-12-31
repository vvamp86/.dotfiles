#!/usr/bin/env bash
# Clone TPM and any missing plugins. Needs git and network the first time.
dir="$HOME/.local/share/tmux/plugins"

[ -d "$dir/tpm" ] ||
    git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$dir/tpm" || exit 1

[ -d "$dir/tmux-resurrect" ] && [ -d "$dir/tmux-continuum" ] ||
    "$dir/tpm/bin/install_plugins" >/dev/null
