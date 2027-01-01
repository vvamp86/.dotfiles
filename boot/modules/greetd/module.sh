greetd_build() { need_gtk_theme; }
greetd_install() {
    put_gtk /etc/greetd/xdg/gtk-3.0
    put "$BUILD/greetd/config.toml" /etc/greetd/config.toml
    put "$BUILD/greetd/gtkgreet.css" /etc/greetd/gtkgreet.css
}
