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
