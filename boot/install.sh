#!/usr/bin/env bash
# ./install.sh --render [module...]   build into ./build, change nothing
# sudo ./install.sh [module...]       install (default: all except greetd)
# --gtk-config DIR                    read GTK settings from DIR instead of ~/.config/gtk-3.0
# GLOBAL_CONF=/path/to/global.conf overrides the config location.
set -euo pipefail
ROOT=$(dirname "$(readlink -f "$0")")
BUILD=$ROOT/build
BACKUP=/var/backups/boot-rice/$(date +%Y%m%d-%H%M%S)
REGEN_INITRD=0 REGEN_GRUB=0
# shellcheck source=lib/common.sh
. "$ROOT/lib/common.sh"

render_only=0 modules=()
while (( $# )); do
    a=$1; shift
    case $a in
        --render) render_only=1 ;;
        --gtk-config)
            (( $# )) || die "--gtk-config needs a directory"
            GTK_CONFIG=$(realpath -m -- "$1"); export GTK_CONFIG; shift ;;
        -*) die "unknown option: $a" ;;
        *) [[ -f $ROOT/modules/$a/module.sh ]] || die "no such module: $a"
           modules+=("$a") ;;
    esac
done
(( ${#modules[@]} )) || modules=(grub plymouth lightdm timeshift caps2esc)
(( render_only )) || (( EUID == 0 )) || die "run with sudo, or use --render"

conf=${GLOBAL_CONF:-$ROOT/global.conf}
[[ -f $conf ]] || { cp "$ROOT/global.default.conf" "$conf"; echo "created $conf from defaults"; }
need python3
python3 -c 'import jinja2' 2>/dev/null || die "install python-jinja"

rm -rf -- "${ROOT:?}/build"
mkdir -p "$BUILD"
python3 "$ROOT/lib/render.py" "$conf" "$BUILD"
# shellcheck source=/dev/null
. "$BUILD/env"

# build everything first, so a build failure leaves the system untouched
for m in "${modules[@]}"; do
    # shellcheck source=/dev/null
    . "$ROOT/modules/$m/module.sh"
    mkdir -p "$BUILD/$m"
    "${m}_build"
done
(( render_only )) && { echo "rendered into $BUILD"; exit 0; }

for m in "${modules[@]}"; do "${m}_install"; done
if (( REGEN_INITRD )); then rebuild_initrd; fi
if (( REGEN_GRUB )); then grub-mkconfig -o /boot/grub/grub.cfg; fi

echo "done."
if [[ -d $BACKUP ]]; then echo "previous files saved in $BACKUP"; fi
