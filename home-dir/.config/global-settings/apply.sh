#!/usr/bin/env bash
# Render a theme, link the generated files into ~/.config and reload running apps.
set -euo pipefail

usage() {
    cat <<USAGE
usage: ./apply.sh [PALETTE] [dark|light] [options]

  PALETTE and mode default to the values in theme.yaml.

  --preview     also write compare.html
  --no-reload   do not reload running apps
  --list        list palettes
  -h, --help    show this help
USAGE
}

root="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
out="$root/generated/current"
render_args=()
preview=0 reload=1

while (($#)); do
    case $1 in
        dark | light) render_args+=(--mode "$1") ;;
        --preview) preview=1 ;;
        --no-reload) reload=0 ;;
        --list) for f in "$root"/palettes/*.yaml; do basename "$f" .yaml; done; exit ;;
        -h | --help) usage; exit ;;
        -*) usage >&2; exit 2 ;;
        *) render_args+=(--palette "$1") ;;
    esac
    shift
done

# generated file (under generated/current) : destination (under ~/.config)
links=(
    alacritty/global.toml:alacritty/global.toml
    btop/global.theme:btop/themes/global.theme
    gtk/global.css:gtk-3.0/global.css
    gtk/global.css:gtk-4.0/global.css
    qt/global.conf:qt5ct/global.conf
    qt/global.conf:qt6ct/global.conf
    vesktop/global.theme.css:vesktop/themes/global.theme.css
    nvim/global.lua:nvim/lua/appearance/global.lua
    mako/global.conf:mako/global.conf
    rofi/global.rasi:rofi/global.rasi
    sway/global.conf:sway/config.d/global.conf
    swaylock/global.conf:swaylock/global.conf
    tmux/global.conf:tmux/config.d/global.conf
    waybar/global.css:waybar/global.css
    zathura/global:zathura/global
)

link() {
    local source=$1 target=$2 current backup
    if [[ -L $target ]]; then
        current=$(readlink "$target")
        [[ $current == "$source" ]] && return
        if [[ $(readlink -f "$target") == /nix/store/* ]]; then
            echo "skip   $target (managed by home-manager; remove it there first)"
            return
        fi
    fi
    mkdir -p "$(dirname "$target")"
    if [[ -e $target || -L $target ]]; then
        backup="$target.bak.$(date +%Y%m%d-%H%M%S)"
        mv -- "$target" "$backup"
        echo "backup $backup"
    fi
    ln -s "$source" "$target"
    echo "link   $target"
}

# render.py runs generate.py itself; nothing is linked if it fails
python3 "$root/render.py" ${render_args[@]+"${render_args[@]}"}

for pair in "${links[@]}"; do
    link "$out/${pair%%:*}" "$config/${pair#*:}"
done

# GTK theme, icons and font; live settings are left alone with --no-reload
gtk_args=()
((reload)) || gtk_args+=(--no-gsettings)
python3 "$root/gtk_settings.py" ${render_args[@]+"${render_args[@]}"} ${gtk_args[@]+"${gtk_args[@]}"}

if ((preview)); then
    python3 "$root/compare.py"
fi

if ((reload)); then
    # each reload is skipped quietly when the app is not running
    swaymsg reload >/dev/null 2>&1 || true
    pkill -SIGUSR2 -x waybar 2>/dev/null || true
    makoctl reload >/dev/null 2>&1 || true
    if tmux info >/dev/null 2>&1; then
        tmux source-file "$config/tmux/global.conf" || echo "tmux did not reload" >&2
    fi
fi

echo "note: flameshot has no includes; copy the keys from $out/flameshot/global.ini"
