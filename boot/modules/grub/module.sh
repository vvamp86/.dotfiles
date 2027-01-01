grub_build() {
    need grub-mkfont; need_image; need_font
    "$IM" "$CFG_wallpaper" -strip -interlace none PNG24:"$BUILD/grub/wallpaper.png"
    grub-mkfont -n Rice -s "$CFG_font_px" -o "$BUILD/grub/rice.pf2" "$FONTFILE"
}
grub_install() {
    local f
    need grub-mkconfig
    put "$BUILD/grub/grub" /etc/default/grub
    for f in theme.txt wallpaper.png rice.pf2; do
        put "$BUILD/grub/$f" "/boot/grub/themes/rice/$f"
    done
    REGEN_GRUB=1
}
