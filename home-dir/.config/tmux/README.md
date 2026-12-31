# tmux config

Lives in `~/.config/tmux/`. Requires `git` and a network connection on first start.

| File | Holds |
|---|---|
| `tmux.conf` | entry point, sources the rest |
| `config.d/options.conf` | settings and status bar layout |
| `config.d/keybindings.conf` | all key bindings |
| `config.d/global.conf` | colors |
| `config.d/plugins.conf` | plugin list and plugin settings |
| `scripts/bootstrap.sh` | first-start plugin install |
| `scripts/pick.sh` | rofi session picker |
| `scripts/keep-pane-text.sh` | keeps pane text for each save |

Add new plugins in `plugins.conf`, then press `prefix I`. That file must be sourced
directly from `tmux.conf`, and last, because continuum hooks into `status-right`.

## Session picker

`prefix C-f` inside tmux, or bind `bash ~/.config/tmux/scripts/pick.sh` to a window
manager key (needs `rofi`; it opens `$TERMINAL`). It lists a new session, running
sessions and every save, searchable by session, window, directory or date. Typing a
new name creates that session. Restoring into a running server only adds what is missing.

In the picker, `Alt+d` deletes the highlighted save. `Alt+a` deletes it and every older one,
after asking. Resurrect also removes saves older than 30 days, keeping at least 5.

## Keys (prefix is `C-a`)

| Key | Action |
|---|---|
| `prefix C-f` | session picker |
| `prefix r` | reload config |
| `prefix C-d` | save session and detach |
| `prefix C-s` / `prefix C-r` | save / restore (resurrect) |
| `prefix \|` / `prefix -` | split side by side / stacked |
| `Alt` + arrows or `h j k l` | move between panes |
| `Alt` + `H` / `L` | previous / next window |

## Other behavior

- Mouse on, vi keys, windows and panes numbered from 1, status bar on top, bell ignored.
- Sessions autosave every 15 minutes while a client is attached. `tmux` starts empty; nothing restores automatically.
- Saves are in `~/.local/share/tmux/resurrect/` (`~/.tmux/resurrect/` if that exists).
- Nvim restores its editing session only if the directory has a `Session.vim`.
