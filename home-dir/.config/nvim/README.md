# Neovim config

For Neovim 0.13. Leader and local leader are both **Space**.

## Install

```sh
sudo pacman -S --needed neovim git base-devel unzip ripgrep fd tree-sitter-cli python-pylatexenc wl-clipboard
nvim --headless "+Lazy! restore" +qa
```

- LaTeX also needs a TeX distribution with `latexmk`, and `zathura`.
- Language servers and debuggers are not downloaded by Neovim. Install the ones you want with pacman or home-manager.
- `:checkhealth config` shows what is missing and which servers and debuggers were found.

## Layout

| Path | What goes there |
| --- | --- |
| `lua/settings.lua` | Per-machine values: PDF viewer, Nerd Font |
| `lua/config/` | Options, general keymaps, autocommands, lazy.nvim, health check |
| `lua/plugins/ui.lua` | File tree, tabs, key popup, colors and guides |
| `lua/plugins/editor.lua` | Textobjects, surround, pairs, cursors, yank history, statusline |
| `lua/plugins/search.lua` | Telescope |
| `lua/plugins/completion.lua` | Completion and snippet engine |
| `lua/plugins/code.lua` | LSP, Treesitter, git, linting, R |
| `lua/plugins/writing.lua` | VimTeX and prose |
| `lua/plugins/debug.lua` | Debugger |
| `lua/util/` | Own helpers: tool list, autosave, snippet builder, LaTeX/Unicode |
| `snippets/tex.lua` | LaTeX snippets |
| `lua/appearance/global.lua` | Generated colorscheme. Do not edit; change it in the settings repo |
| `future-implements/` | Parked AI plugin setups (`ai/`), not loaded |

Plugin keymaps sit with their plugin. To add a plugin, put its spec in the matching file, or add a file in `lua/plugins/`.

## Keys

### General

| Key | Action |
| --- | --- |
| `j` / `k` / `^` | Move by screen line |
| `Esc` | Clear search highlight |
| `o` | Toggle the file tree (**replaces Vim's "open line below"**) |
| `Ctrl-t` | New tab |
| `Tab` / `Shift-Tab` | Next / previous tab, in normal mode (`Tab` also takes over `Ctrl-i`) |
| `Ctrl-h/j/k/l` | Move between windows |
| `Esc Esc` | Leave terminal mode |
| `Space q` | Diagnostics list |

Pause after `Space` and a popup lists what can follow.

### Search (Telescope)

| Key | Searches |
| --- | --- |
| `Space s f` / `s g` / `s w` | Files / text / word under cursor |
| `Space s .` / `Space Space` | Recent files / open buffers |
| `Space /` / `Space s /` | This buffer / open files |
| `Space s h` / `s k` / `s d` | Help / keymaps / diagnostics |
| `Space s n` | Neovim config files |
| `Space s s` / `s r` | Pick a picker / resume the last one |
| `Space s y` | Yank history |

### Editing

| Key | Action |
| --- | --- |
| `sa` / `sd` / `sr` | Add / delete / replace a surrounding, e.g. `saiw)`, `sd'`, `sr)"` |
| `va)` `yinq` `ci'` | Extended textobjects (mini.ai) |
| `Ctrl-n` | Multiple cursors on the word under the cursor |
| `p` then `[y` / `]y` | Cycle the pasted text through older / newer yanks |
| `Tab` / `Shift-Tab` | In insert mode: move through completions or snippet fields |
| `Ctrl-Space` / `Ctrl-e` / `Enter` | Open / close completion / accept the picked item |

Brackets and quotes pair automatically.

### Code

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `K` / `grn` / `gra` / `grr` / `gri` | Hover / rename / code action / references / implementations |
| `]c` / `[c` | Next / previous git change |
| `Space h s` / `h r` | Stage / reset hunk (`S` / `R` for the whole buffer) |
| `Space h p` / `h b` / `h d` / `h D` | Preview / blame / diff / diff against last commit |
| `Space t b` / `t D` | Toggle line blame / show deleted lines |

### Debugging

| Key | Action |
| --- | --- |
| `F5` | Start or continue |
| `F1` / `F2` / `F3` | Step into / over / out |
| `F7` | Toggle the debugger panels |
| `Space b` / `Space B` | Breakpoint / conditional breakpoint |

### LaTeX

| Key | Action |
| --- | --- |
| `Space l l` / `Space l v` | Compile / view PDF |
| `Space l u` / `Space u l` | Convert selection: LaTeX to Unicode / back |
| `cse` `dse` `cs$` `ds$` | Change or delete environments and math (VimTeX) |
| `Space a s` | Toggle autosave |

VimTeX's other default mappings are also on (`:help vimtex-default-mappings`).

Extra surroundings in `.tex` files, used with `sa`, `sd` and `sr`:

| Letter | Surrounding |
| --- | --- |
| `B` | `\textbf{}` |
| `i` | `\textit{}` |
| `t` | `\texttt{}` |
| `u` | `\underline{}` |
| `q` | ``` ``double quotes'' ``` |
| `Q` | `` `single quotes' `` |

## LaTeX snippets

Defined in `snippets/tex.lua`, where the entry format is explained. Most expand as you type, and math ones only inside math.

| Type | Get |
| --- | --- |
| `mk` / `dm` | Inline / display math (in text) |
| `beg` | `\begin{}` / `\end{}` pair |
| `@a` `@b` `@G` | `\alpha` `\beta` `\Gamma` |
| `//` | Fraction |
| `sr` `cb` `rd` | Square, cube, power |
| `x2` | `x_{2}` |
| `xhat` `xbar` `xvec` | `\hat{x}` `\bar{x}` `\vec{x}` |
| `sin` `alpha` | Backslash added for you |
| `pmat` `bmat` `cases` `align` | Environments |
| `iden3` | 3×3 identity matrix |

- **Expand with `Tab`:** `\sum`, `\prod`, `\int` (adds limits), `par` and `paxy` (partial derivatives).
- **Wrap a selection:** select it, press `Tab`, then type `U` (underbrace), `O` (overbrace), `B` (underset), `C` (cancel), `K` (cancelto) or `S` (square root).
- A word typed straight after a backslash is left alone, so writing commands by hand works.

## Automatic behaviour

**Saving**
- `.tex` files autosave every 30 seconds, in normal mode only.
- Every modified file is saved every 30 minutes.
- Trailing whitespace is stripped on save. This includes Markdown's two-space line breaks.
- Tabs become spaces on save, unless the file indents with tabs (Makefiles, Go and the like).
- Undo history persists between sessions.

**Editing**
- 4-space indents by default; vim-sleuth adjusts to each file.
- TeX, Python, C/C++ and Markdown fold by indentation, and open unfolded.
- Markdown, TeX, text and Rmd files soft-wrap (vim-pencil).
- Markup is concealed, including on the cursor line in normal mode.
- Yanks share the system clipboard and flash briefly.
- VimTeX indenting is off, its quickfix window stays closed (`:VimtexErrors`), and noisy warnings are filtered.

**Code**
- Treesitter parsers install on first use. LaTeX highlighting is left to VimTeX.
- Language servers and debuggers switch on when their program is installed. `lua/util/tools.lua` is the one list of them; a new kind of debugger also needs an entry in `lua/plugins/debug.lua`.
- Markdown is linted if `markdownlint` is installed.

**Display**
- Relative line numbers, cursor line, 10 lines of context around the cursor.
- Git signs, indent guides, color codes shown in their color, highlighted TODO comments.
- Searches ignore case unless you type a capital. New splits open right and below.
