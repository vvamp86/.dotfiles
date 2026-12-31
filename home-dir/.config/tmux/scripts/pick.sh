#!/usr/bin/env bash
# rofi picker: start a new session, attach to a running one, or restore a save.
# Type a name that matches nothing to create a session with that name.
# Alt+d deletes the highlighted save; Alt+a deletes it and every older one.
client="$1"     # set when called from the tmux key binding

# resurrect's own default, or @resurrect-dir if you set one
save_dir() {
    local d
    d=$(tmux show -gqv @resurrect-dir 2>/dev/null)
    if [ -z "$d" ]; then
        d="$HOME/.tmux/resurrect"
        [ -d "$d" ] || d="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"
    fi
    d=${d//\$HOME/$HOME}; d=${d//\$HOSTNAME/$(uname -n)}
    printf '%s' "${d/#\~/$HOME}"
}

# one searchable line per save: date, sessions with their windows, directories
describe() {
    local t=${1##*_}
    awk -F'\t' -v home="$HOME" \
        -v when="${t:0:4}-${t:4:2}-${t:6:2} ${t:9:2}:${t:11:2}:${t:13:2}" '
        $1 == "window" {
            if (!($2 in w)) order[++n] = $2
            w[$2] = w[$2] (w[$2] ? ", " : "") substr($4, 2)
        }
        $1 == "pane" {
            d = substr($8, 2); gsub(/\\ /, " ", d)
            if (index(d, home) == 1) d = "~" substr(d, length(home) + 1)
            if (!seen[d]++) dirs = dirs " " d
        }
        END {
            printf "%s |", when
            for (i = 1; i <= n; i++) printf " %s: %s |", order[i], w[order[i]]
            print dirs
        }' "$1"
}

attach() {
    local target="=$1"
    if [ -n "$TMUX" ]; then
        tmux switch-client ${client:+-c "$client"} -t "$target"
    elif [ -t 0 ]; then
        exec tmux attach -t "$target"
    else
        # launched from a window manager key: open a terminal
        for term in "$TERMINAL" kitty alacritty foot wezterm xterm; do
            command -v "$term" >/dev/null || continue
            [ "$term" = wezterm ] && exec wezterm start -- tmux attach -t "$target"
            [ "$term" = foot ] && exec foot tmux attach -t "$target"
            exec "$term" -e tmux attach -t "$target"
        done
        rofi -e "No terminal found: set \$TERMINAL"
    fi
}

new_session() {
    local name="$1"
    if [ -n "$name" ] && tmux has-session -t "=$name" 2>/dev/null; then
        attach "$name"
    else
        name=$(tmux new-session -d -P -F '#{session_name}' -c "$HOME" ${name:+-s "$name"}) &&
            attach "$name"
    fi
}

restore() {
    local save="$1" dir tmp old script target fresh=""
    dir=$(save_dir)

    # no server yet: start one with a placeholder session that resurrect replaces
    if ! tmux has-session 2>/dev/null; then
        tmux new-session -d -s 0 -c "$HOME" || return
        fresh=1
        dir=$(save_dir)
    fi
    script=$(tmux show -gqv @resurrect-restore-script-path)
    [ -n "$script" ] || { rofi -e "tmux-resurrect is not loaded"; return 1; }

    # restore from a private copy, so the real save directory is never rewritten
    tmp=$(mktemp -d)
    cp "$save" "$tmp/last"
    if [ -f "$save.panes.tar.gz" ]; then
        cp "$save.panes.tar.gz" "$tmp/pane_contents.tar.gz"
    elif [ "$save" -ef "$dir/last" ] && [ -f "$dir/pane_contents.tar.gz" ]; then
        cp "$dir/pane_contents.tar.gz" "$tmp/"
    fi

    old=$(tmux show -gqv @resurrect-dir)
    tmux set -g @resurrect-dir "$tmp"
    # never replace or kill panes that were already running
    [ -n "$fresh" ] || tmux set -g @resurrect-never-overwrite on
    tmux run-shell "'$script'" >/dev/null
    tmux set -gu @resurrect-never-overwrite
    if [ -n "$old" ]; then tmux set -g @resurrect-dir "$old"; else tmux set -gu @resurrect-dir; fi

    # go to the session that was active at save time, else the first one
    target=$(awk -F'\t' '$1 == "state" { print $2 }' "$save")
    tmux has-session -t "=$target" 2>/dev/null ||
        target=$(awk -F'\t' '$1 == "pane" { print $2; exit }' "$save")
    sleep 1     # restored panes are still reading their text from $tmp
    rm -rf "$tmp"
    attach "$target"
}

# delete saves and their pane text, keeping "last" pointed at the newest one left
delete_saves() {
    local dir newest f
    dir=$(save_dir)
    for f; do rm -f -- "$f" "$f.panes.tar.gz"; done

    [ -e "$dir/last" ] && return    # the newest save was not among them
    rm -f "$dir/last" "$dir/pane_contents.tar.gz"
    newest=$(ls -1r "$dir"/tmux_resurrect_*.txt 2>/dev/null | head -n 1)
    [ -n "$newest" ] || return 0
    ln -s "$(basename "$newest")" "$dir/last"
    [ -f "$newest.panes.tar.gz" ] && cp "$newest.panes.tar.gz" "$dir/pane_contents.tar.gz"
}

row=0
while true; do
    mapfile -t running < <(tmux list-sessions -F '#{session_name}' 2>/dev/null)
    dir=$(save_dir)
    mapfile -t saves < <(ls -1r "$dir"/tmux_resurrect_*.txt 2>/dev/null)

    choice=$(
        {
            echo "+ New session"
            for s in "${running[@]}"; do echo "attach: $s"; done
            for f in "${saves[@]}"; do describe "$f"; done
        } | rofi -dmenu -i -p tmux -format 'i;s' -selected-row "$row" \
            -kb-custom-1 Alt+d -kb-custom-2 Alt+a \
            -mesg "Alt+d: delete save    Alt+a: delete it and all older"
    )
    status=$?       # 0 = Enter, 10 = Alt+d, 11 = Alt+a, otherwise cancelled
    case $status in 0 | 10 | 11) ;; *) exit 0 ;; esac

    index=${choice%%;*}
    text=${choice#*;}
    n=${#running[@]}
    save=$((index - n - 1))     # position in saves; negative for other rows
    [ "$status" -eq 0 ] && break

    [ "$index" -ge 0 ] && [ "$save" -ge 0 ] || continue
    row=$index
    if [ "$status" -eq 10 ]; then
        delete_saves "${saves[save]}"
    else
        count=$((${#saves[@]} - save))
        answer=$(printf 'No\nYes\n' | rofi -dmenu -i -p "Delete $count save(s)?")
        [ "$answer" = Yes ] && delete_saves "${saves[@]:save}"
    fi
done

if [ "$index" -lt 0 ]; then
    new_session "$text"
elif [ "$index" -eq 0 ]; then
    new_session ""
elif [ "$index" -le "$n" ]; then
    attach "${running[index - 1]}"
else
    restore "${saves[save]}"
fi
