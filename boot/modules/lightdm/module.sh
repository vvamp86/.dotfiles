lightdm_build() { need_gtk_theme; }
lightdm_install() {
    local home
    home=$(getent passwd lightdm | cut -d: -f6)
    [[ -n $home && $home != / ]] || die "no home directory for the lightdm user"
    # the greeter must be able to write in its own .config
    [[ -d $home/.config ]] || install -d -o lightdm -g lightdm "$home/.config"
    put_gtk "$home/.config/gtk-3.0"
    put "$BUILD/lightdm/lightdm.conf" /etc/lightdm/lightdm.conf
    put "$BUILD/lightdm/lightdm-gtk-greeter.conf" /etc/lightdm/lightdm-gtk-greeter.conf
}
