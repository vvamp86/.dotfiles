plymouth_text() {
    "$IM" -background none -fill "$CFG_fg" -font "$FONTFILE" -pointsize "$CFG_font_px" \
        label:"$2" "PNG32:$BUILD/plymouth/$1.png"
}
plymouth_build() {
    need_image; need_font
    "$IM" "$CFG_wallpaper" -strip -interlace none PNG24:"$BUILD/plymouth/wallpaper.png"
    plymouth_text boot     "Loading EndeavourOS…"
    plymouth_text shutdown "Shutting down…"
    plymouth_text reboot   "Rebooting…"
    plymouth_text password "Enter disk password"
    plymouth_text bullet   "•"
    "$IM" -size 4x4 "xc:$CFG_accent" PNG32:"$BUILD/plymouth/bar.png"
}
plymouth_install() {
    local f
    need plymouth-set-default-theme
    for f in "$BUILD"/plymouth/*; do
        put "$f" "/usr/share/plymouth/themes/rice/${f##*/}"
    done
    plymouth-set-default-theme rice
    REGEN_INITRD=1
}
