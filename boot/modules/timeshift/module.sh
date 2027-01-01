timeshift_build() { :; }
timeshift_install() {
    local src=$ROOT/modules/timeshift n
    need timeshift; need flock
    put "$BUILD/timeshift/rotate.conf" /etc/timeshift-rotate.conf
    put "$src/timeshift-rotate" /usr/local/bin/timeshift-rotate 755
    put "$src/timeshift@.service" /etc/systemd/system/timeshift@.service
    for n in 8h weekly monthly; do
        put "$src/timeshift-$n.timer" "/etc/systemd/system/timeshift-$n.timer"
        rm -f "/etc/systemd/system/timeshift-$n.service"
    done
    systemctl daemon-reload
    systemctl enable --now timeshift-{8h,weekly,monthly}.timer
}
