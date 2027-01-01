# boot

    install.sh            entry point
    global.default.conf   wallpaper, boot scale, retention
    lib/                  renderer and shell helpers
    modules/<name>/       templates, files and module.sh
    diagnose.sh           collect errors from the previous boot/shutdown

A new module is a folder in modules/ whose module.sh defines
`<name>_build` and `<name>_install`.

## Use

    ./install.sh --render             # preview into build/
    sudo ./install.sh                 # grub plymouth lightdm timeshift caps2esc
    sudo ./install.sh lightdm         # just one
    sudo ./install.sh greetd          # opt-in

Backups go to /var/backups/boot-rice/. Edit `global.conf`, not installed files.
The installer does not enable or switch display managers.

## Look
Everything comes from your GTK config, which `global-settings/apply.sh` writes.
The installer copies `settings.ini` and `*.css` from `~/.config/gtk-3.0` to the
greeter unchanged, and reads the font and colors from them for GRUB and Plymouth.
Re-run it after changing your theme. The GTK theme, icons, cursor and font must
be installed system-wide, because the greeter runs as another user.

## Snapshots
Before the first install, see what is already over the limit:

    ./install.sh --render timeshift
    for n in 8h weekly monthly; do
      sudo ROTATE_CONF=build/timeshift/rotate.conf modules/timeshift/timeshift-rotate $n --dry-run
    done

A real run adds one snapshot first, so one more of the oldest goes. Snapshots
with any other comment are never touched. Weekly runs Monday and Thursday, so
3 copies span about 10 days.

## Packages
grub plymouth lightdm lightdm-gtk-greeter python-jinja imagemagick adw-gtk-theme
ttf-firacode-nerd timeshift interception-tools interception-caps2esc
(greetd: greetd greetd-gtkgreet cage)
