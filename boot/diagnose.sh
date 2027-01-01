#!/usr/bin/env bash
# Collect the errors from the previous boot, including its shutdown.
out=${1:-shutdown-errors.txt}
{
    echo "== errors, previous boot";      journalctl -b -1 -p err --no-pager
    echo; echo "== last 150 lines before power off"; journalctl -b -1 -n 150 --no-pager
    echo; echo "== failed units now";    systemctl --failed --no-pager
    echo; echo "== display manager";     readlink -f /etc/systemd/system/display-manager.service
} > "$out" 2>&1
echo "wrote $out (check it for anything private before sharing)"
