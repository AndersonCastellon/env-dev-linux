#!/usr/bin/env python3
"""Exercise the repo's tmux config with real, isolated PTY attachments."""

import os
from pathlib import Path
import pty
import subprocess
import tempfile
import time
import unittest
from contextlib import contextmanager


CONFIG = Path(__file__).resolve().parents[1] / "tmux" / ".tmux.conf"


class TmuxDisplayTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory(prefix="tmux display-", dir="/tmp")
        self.addCleanup(scratch.cleanup)
        self.home = Path(scratch.name)
        self.env = {
            "HOME": scratch.name,
            "XDG_CONFIG_HOME": scratch.name,
            "XDG_RUNTIME_DIR": scratch.name,
            "TMPDIR": scratch.name,
            "PATH": "/usr/bin:/bin",
            "SHELL": "/bin/sh",
            "TERM": "xterm-256color",
            "LC_ALL": "C",
        }
        self.command = ["tmux", "-S", str(self.home / "server.sock"), "-f", str(CONFIG)]
        self.addCleanup(self.stop_server)
        self.tmux("new-session", "-d", "-s", "agents", "/bin/sleep", "60", env={
            **self.env, "DISPLAY": ":93",
        })

    def stop_server(self):
        if (self.home / "server.sock").exists():
            self.tmux("kill-server")

    def tmux(self, *args, env=None):
        result = subprocess.run(
            [*self.command, *args], env=self.env if env is None else env, cwd=self.home,
            stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=5,
        )
        self.assertEqual((result.returncode, result.stderr), (0, ""), args)
        return result.stdout

    def wait_for(self, condition, message):
        deadline = time.monotonic() + 5
        while time.monotonic() < deadline:
            if condition():
                return
            time.sleep(0.01)
        self.fail(message)

    @contextmanager
    def remote_attach(self, **updates):
        master, slave = pty.openpty()
        try:
            client = subprocess.Popen(
                [*self.command, "attach-session", "-t", "agents"],
                env={**self.env, **updates}, cwd=self.home,
                stdin=slave, stdout=slave, stderr=slave,
            )
            try:
                self.wait_for(
                    lambda: self.tmux("list-clients", "-t", "agents", "-F", "#{client_pid}")
                    == f"{client.pid}\n",
                    "headless client did not attach to agents",
                )
                yield
            finally:
                if client.poll() is None:
                    client.terminate()
                try:
                    client.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    client.kill()
                    client.wait(timeout=5)
        finally:
            os.close(slave)
            os.close(master)

    def assert_spawn_display(self, expected, spawn_command):
        result = self.home / "spawn-display"
        self.tmux(
            spawn_command, "-d", "-t", "agents", "/bin/sh", "-c",
            'printf "%s\\n" "${DISPLAY-<unset>}" > "$1"', "sh", str(result),
        )

        def spawn_has_reported():
            return result.exists() and result.read_text().endswith("\n")

        self.wait_for(spawn_has_reported, "new pane did not report its DISPLAY")
        self.assertEqual(result.read_text(), f"{expected}\n")

    def test_headless_attach_preserves_global_display_and_other_updates(self):
        self.tmux("set-environment", "-u", "-t", "agents", "DISPLAY")
        before = str(self.home / "desktop-agent.sock")
        after = str(self.home / "remote-agent.sock")
        self.tmux("set-environment", "-t", "agents", "SSH_AUTH_SOCK", before)
        with self.remote_attach(SSH_AUTH_SOCK=after):
            self.assertEqual(self.tmux("show-environment", "-g", "DISPLAY"), "DISPLAY=:93\n")
            self.assertEqual(
                self.tmux("show-environment", "-t", "agents", "SSH_AUTH_SOCK"),
                f"SSH_AUTH_SOCK={after}\n",
            )
            self.assert_spawn_display(":93", "new-window")

    def test_headless_attach_preserves_existing_session_display(self):
        self.tmux("set-environment", "-t", "agents", "DISPLAY", ":94")
        with self.remote_attach():
            self.assert_spawn_display(":94", "split-window")
            self.assertEqual(
                self.tmux("show-environment", "-t", "agents", "DISPLAY"), "DISPLAY=:94\n",
            )

    def test_cold_start_removes_default_global_slot_zero(self):
        self.assertEqual(self.tmux("show-options", "-gqv", "update-environment[0]"), "\n")

    def assert_reload_slots(self, global_before, local, global_after):
        slot = "update-environment[0]"
        self.tmux("set-option", "-g", slot, global_before)
        self.tmux("set-option", "-t", "agents", slot, local)
        self.tmux("source-file", str(CONFIG))
        self.assertEqual(
            self.tmux("show-options", "-v", "-t", "agents", slot), f"{local}\n",
        )
        self.assertEqual(self.tmux("show-options", "-gqv", slot), global_after)

    def test_reload_removes_global_display_despite_local_customization(self):
        self.assert_reload_slots("DISPLAY", "LOCAL_ONLY", "\n")

    def test_reload_preserves_global_customization_despite_local_display(self):
        self.assert_reload_slots("GLOBAL_ONLY", "DISPLAY", "GLOBAL_ONLY\n")

    def test_reload_preserves_custom_slot_zero(self):
        self.tmux("set-option", "-g", "update-environment[0]", "TMUX_TEST_ATTACH")
        self.tmux("source-file", str(CONFIG))
        self.assertEqual(
            self.tmux("show-options", "-gv", "update-environment[0]"), "TMUX_TEST_ATTACH\n",
        )
        with self.remote_attach(TMUX_TEST_ATTACH="remote"):
            self.assertEqual(
                self.tmux("show-environment", "-t", "agents", "TMUX_TEST_ATTACH"),
                "TMUX_TEST_ATTACH=remote\n",
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
