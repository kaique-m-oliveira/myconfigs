import os
import subprocess

from ranger.api.commands import Command


class fzf_select(Command):
    """Fuzzy find a file or folder below the current one and jump to it."""

    def execute(self):
        proc = self.fm.execute_command(
            "fd --strip-cwd-prefix | fzf", universal_newlines=True, stdout=subprocess.PIPE
        )
        stdout, _ = proc.communicate()
        if proc.returncode != 0:
            return
        path = os.path.abspath(stdout.rstrip("\n"))
        if os.path.isdir(path):
            self.fm.cd(path)
        else:
            self.fm.select_file(path)


# Saving from apps. ranger-save-wrapper.sh sets RANGER_SAVE_OUT (where the
# portal reads the chosen path) and RANGER_SAVE_NAME (the name the app suggests).

def _free_name(folder, name):
    """Return name, or name_1, name_2... if it is already taken in folder."""
    stem, ext = os.path.splitext(name)
    candidate, i = name, 1
    while os.path.lexists(os.path.join(folder, candidate)):
        candidate = "{}_{}{}".format(stem, i, ext)
        i += 1
    return candidate


class save_start(Command):
    """Set up ranger for saving: `s`, or opening a file, asks for the name."""

    def execute(self):
        name = os.environ["RANGER_SAVE_NAME"]
        # Opening a file must never pick it, since the app would overwrite it.
        self.fm.execute_file = lambda *args, **kwargs: self.fm.execute_console("save_prompt")
        self.fm.execute_console("map s save_prompt")
        self.fm.notify("Saving {}:  go to a folder, s = save here, q = cancel".format(name))


class save_prompt(Command):
    """Ask for the file name, filled in with the one the app suggests."""

    def execute(self):
        name = _free_name(self.fm.thisdir.path, os.environ["RANGER_SAVE_NAME"])
        prefix = "save_here "
        cursor = len(prefix) + len(os.path.splitext(name)[0])
        self.fm.open_console(prefix + name, position=cursor)


class save_here(Command):
    """:save_here <name>

    Save into the current folder. Asks before replacing an existing file.
    """

    resolve_macros = False  # keep % in file names

    def execute(self):
        name = self.rest(1).strip()
        if not name:
            self.fm.notify("Type a file name", bad=True)
            return
        path = os.path.normpath(os.path.join(self.fm.thisdir.path, os.path.expanduser(name)))
        folder = os.path.dirname(path)
        if os.path.isdir(path):
            self.fm.notify("That is a folder: " + path, bad=True)
        elif not os.path.isdir(folder):
            self.fm.notify("No such folder: " + folder, bad=True)
        elif not os.access(folder, os.W_OK):
            self.fm.notify("You can't write to " + folder, bad=True)
        elif os.path.lexists(path):
            self.fm.ui.console.ask(
                "{} already exists. Replace it? (y/N)".format(os.path.basename(path)),
                lambda answer: self._save(path) if answer == "y" else None,
                ("n", "y"),
            )
        else:
            self._save(path)

    def _save(self, path):
        # The portal only remembers the folder of files that already exist.
        state = os.path.join(
            os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
            "xdg-desktop-portal-termfilechooser",
        )
        try:
            os.makedirs(state, exist_ok=True)
            with open(os.path.join(state, "last_dir"), "w") as last_dir:
                last_dir.write(os.path.dirname(path) + "\n")
        except OSError:
            pass  # only costs the next save its starting folder
        with open(os.environ["RANGER_SAVE_OUT"], "w") as out:
            out.write(path)
        self.fm.exit()
