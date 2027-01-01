# shellcheck shell=bash disable=SC2034,SC2154
# shared helpers, sourced by install.sh
die()  { echo "error: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || die "missing command: $1"; }

need_image() {
    IM=$(command -v magick || command -v convert) || die "install imagemagick"
    [[ -f $CFG_wallpaper ]] || die "wallpaper not found: $CFG_wallpaper"
}

need_font() {
    need fc-match
    fc-match -f '%{family}' "$CFG_font:style=Regular" | tr , '\n' | grep -qixF "$CFG_font" \
        || die "font '$CFG_font' is not installed system-wide"
    FONTFILE=$(fc-match -f '%{file}' "$CFG_font:style=Regular")
}

# the greeters import this theme, and run as another user
need_gtk_theme() {
    [[ -z $CFG_gtk_theme || -f /usr/share/themes/$CFG_gtk_theme/gtk-3.0/gtk.css ]] \
        || die "GTK theme '$CFG_gtk_theme' is not in /usr/share/themes (pacman: adw-gtk-theme)"
}

# copy your GTK settings and stylesheets unchanged (symlinks are followed)
put_gtk() {
    local f
    for f in "$CFG_gtk_dir"/settings.ini "$CFG_gtk_dir"/*.css; do
        if [[ -f $f ]]; then put "$f" "$1/${f##*/}"; fi
    done
}

# put SRC DEST [MODE]: back up DEST if it differs, then install
put() {
    if [[ -f $2 ]] && ! cmp -s "$1" "$2"; then
        mkdir -p "$BACKUP$(dirname "$2")"
        cp -a "$2" "$BACKUP$2"
    fi
    install -Dm"${3:-644}" "$1" "$2"
}

rebuild_initrd() {
    if command -v dracut-rebuild >/dev/null; then
        dracut-rebuild
    elif command -v mkinitcpio >/dev/null; then
        grep -qE '^HOOKS=.*plymouth' /etc/mkinitcpio.conf \
            || echo "warning: add 'plymouth' to HOOKS in /etc/mkinitcpio.conf" >&2
        mkinitcpio -P
    else
        die "no dracut-rebuild or mkinitcpio found"
    fi
}
