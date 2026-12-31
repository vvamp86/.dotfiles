#!/usr/bin/env bash
# resurrect post-save hook. Resurrect keeps one pane-text archive and overwrites it,
# so keep a copy next to each save for the picker.
dir="$1"
[ -f "$dir/last" ] && [ -f "$dir/pane_contents.tar.gz" ] &&
    cp "$dir/pane_contents.tar.gz" "$(readlink -f "$dir/last").panes.tar.gz"

# drop copies whose save has been deleted
for f in "$dir"/*.panes.tar.gz; do
    [ -e "${f%.panes.tar.gz}" ] || rm -f "$f"
done
