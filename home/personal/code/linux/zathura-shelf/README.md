# zathura-shelf

A small Bash utility that keeps independent Zathura windows in named, marked
Sway tabbed containers on workspace 9. Sway draws the tabs; there is no daemon
or saved tab list. Closing a PDF automatically renumbers its shelf's tabs.

## Files and setup

- `zathura-shelf` is the complete implementation.
- `~/.local/bin/zathura-shelf` is a symlink to this file so the command is on
  `PATH`. It is **not** another copy of the implementation.
- The Zathura keybindings live in `~/.config/zathura/zathurarc` (outside this
  project). No Sway configuration changes are required.

Requires Bash, Sway (`swaymsg`), `jq`, Zathura, Wofi and `realpath` (coreutils).
To set up the symlink on another machine:

```bash
chmod +x ./zathura-shelf
ln -s "$(realpath ./zathura-shelf)" ~/.local/bin/zathura-shelf
```

## Usage

```bash
zathura-shelf papers file1.pdf file2.pdf   # create/add to named shelf
zathura-shelf open papers file3.pdf        # explicit equivalent
zathura-shelf shelves                     # names of open shelves
zathura-shelf switch papers               # focus that shelf
zathura-shelf list papers                 # PDFs in this shelf
zathura-shelf list                        # PDFs in the active shelf
zathura-shelf focus 2                     # tab 2 in the active shelf
zathura-shelf next                        # next PDF in the active shelf
zathura-shelf prev
zathura-shelf search                      # fuzzy-select in the active shelf
zathura-shelf ./*.pdf                     # old form: open into "default"
```

Shelf names use letters, numbers, `_` and `-`, starting with a letter or
number. Quote individual filenames with spaces; shell globs such as `./*.pdf`
already preserve each matched filename. Existing file paths as the first
argument (or after `open`) still open in the legacy `default` shelf. Command
words (`list`, `open`, `switch`, etc.) are reserved as shelf names in the short
form; use `open NAME FILE...` to disambiguate them.

Zathura's `Alt+1` through `Alt+9` focus numbered tabs, `Alt+h`/`Alt+Left`
and `Alt+l`/`Alt+Right` navigate, and `Alt+s` opens Wofi search. They act
only on the shelf containing the focused PDF. From a terminal, these commands
use the last selected shelf on workspace 9; add a shelf name to `list`,
`focus N`, `next`, `prev` or `search` to select explicitly.

## How it works

Each shelf gets its own tabbed parent on workspace 9, marked
`zathura-shelf:NAME`. The existing `zathura-shelf` mark belongs to `default`,
so already-open PDFs keep working. Adding PDFs to a shelf moves them into its
marked container. Other windows on workspace 9 are left alone; Zathura
windows opened normally do not become shelf members. No shelves are hidden:
the future Sway sessionizer can decide how to present them. Names only last
while the shelf has open PDFs; closing its last window removes the container.

Tab numbering follows Sway's container order, and focus uses Sway container
IDs. Focus activates the shelf container before its PDF so an enclosing
tabbed container cannot keep showing another window. Opening waits for Sway
window events rather than a fixed delay. It
switches to workspace 9 before launching; both the switch and the move disable
Sway's auto-back-and-forth behavior.

There is no session restoration yet. `list` displays the window-title
basename; Wofi prefixes each name with its tab number to distinguish duplicate
basenames, while focusing uses container IDs. If an old tmux session holds a
stale `SWAYSOCK`, the script uses the sole live Sway socket it can find for the
current user.
