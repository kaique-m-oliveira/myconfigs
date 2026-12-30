# zathura-shelf — project notes for future agents

## Start here

- Read `README.md` for the supported CLI and user workflow; read the entire
  `zathura-shelf` script before changing behavior. This directory is not a Git
  repository at present.
- `zathura-shelf` is the **only implementation**. `~/.local/bin/zathura-shelf`
  is a symlink to it; do not put a second script there. The only project-related
  config outside this directory is `~/.config/zathura/zathurarc` (Zathura-local
  Alt bindings). Inspect it before making minimal edits. No Sway config rule is
  installed; normal Zathura windows must remain free to open elsewhere.
- Stack: Bash, `swaymsg`, `jq`, Zathura, Wofi, coreutils. Sway supplies the
  actual tab UI. No daemon, state file, database, Python, or custom bar.

## Model and invariants

- Workspace **9** contains named tabbed Sway containers. Marks identify them:
  `zathura-shelf:NAME`, with legacy `zathura-shelf` meaning `default`.
  Names are alphanumeric/`_`/`-`, starting with an alphanumeric character.
  Existing open PDFs and marks are the only state; closing the last PDF removes
  that shelf. Keep old default-shelf CLI and mark behavior working.
- Read `swaymsg -t get_tree -r` with `jq`. Preserve `.nodes` order for dynamic
  numbering; exclude floating windows and PDFs outside the marked container.
  Nested marked shelves must not leak into each other's lists. Use `con_id`
  for operations, not titles: different paths can share a basename.
- `list`, `focus`, `next`, `prev`, and `search` use the shelf containing the
  focused PDF, or Sway's selected shelf on workspace 9; they accept explicit
  shelf names when invoked elsewhere. Zathura bindings are contextual, not
  global Sway Alt keybindings. Wofi cancellation must be harmless.
- New windows are matched by Sway window events and the launched Zathura PID,
  then moved into their shelf. Subscribe to `window` plus `tick` **before**
  launching: the initial tick confirms registration. Never move every Zathura
  instance globally. Keep filenames quoted and allow multiple files per call.

## Sway pitfalls discovered on this machine

- `workspace_auto_back_and_forth yes` is set. Both the workspace switch and
  move commands need `--no-auto-back-and-forth`, or opening from workspace 9
  can move the PDF back to the previous workspace.
- Workspace 9 may contain an unrelated Ghostty window in an outer tabbed
  container. Do not make the whole workspace tabbed or alter that window.
  When creating a new shelf, avoid spawning inside another marked shelf.
- **Focus the shelf container before focusing its PDF**. Focusing only the
  PDF can set its `.focused` flag while an enclosing Sway tabbed container
  still displays the terminal. Check both leaf `.focused` and ancestor `.focus`
  arrays when troubleshooting invisible tabs.
- A long-lived tmux can hold a stale `SWAYSOCK`; `ensure_sway_socket` selects
  the sole live socket. Do not hardcode socket paths from earlier sessions.
- Observed native Zathura: `app_id=org.pwmt.zathura`, `shell=xdg_shell`,
  `.name` is a document path, `.window_properties=null`.

## Verification / safety

- Run `bash -n ./zathura-shelf`. For live checks, inspect the Sway tree with
  `swaymsg -t get_tree -r | jq ...`; verify marks, shelf sibling structure,
  focused leaf, and enclosing focus stacks. Use temporary PDFs and close **only
  the windows created for your test**. Never kill or move the user's books.
- Cover opening one or multiple files (spaces/Unicode), adding to an existing
  shelf from workspace 9 **and** another workspace, separate shelf numbering,
  `switch`, navigation wrapping, Wofi cancellation, and an empty shelf. Mock
  `swaymsg`/`wofi` in `/tmp/opencode` for destructive or hard-to-reproduce cases.
- Do not assume a current live Sway session or test PDF exists. Prefer small,
  transparent changes and update `README.md` when CLI behavior changes.

## Deferred ideas (not current requirements)

The user may later build a Sway sessionizer that selects a browser, tmux
session, and named PDF shelf per project. Shelves are not hidden or restored
today; scratchpad parking, persistence, and session integration need separate
design decisions. See `SWAY_SESSIONIZER_HANDOFF.md` for the user's intent,
open questions, and a suggested sequence. Do not implement them preemptively.
