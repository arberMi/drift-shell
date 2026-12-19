#!/usr/bin/env python3
"""Open the launcher immediately, or switch to status on a second Super tap."""
import fcntl
import os
import subprocess
import time
from pathlib import Path

INTERVAL = 0.30
runtime = Path(os.environ["XDG_RUNTIME_DIR"])
lock_path = runtime / "hypr-super-tap.lock"
state_path = runtime / "hypr-super-tap.state"

with lock_path.open("a") as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    now = time.monotonic()
    try:
        previous, consumed = state_path.read_text().split()
        elapsed = now - float(previous)
    except (FileNotFoundError, ValueError):
        elapsed, consumed = float("inf"), "0"

    # A focused layer and the compositor can both report the same release.
    if 0 <= elapsed < 0.07:
        raise SystemExit(0)
    double = consumed == "0" and 0 <= elapsed < INTERVAL
    state_path.write_text(f"{now} {int(double)}")
    target = "islandstatus" if double else "launcher"
    # Keep dispatches ordered if two releases arrive close together.
    subprocess.run([
        "quickshell", "ipc", "-p",
        str(Path.home() / ".config/quickshell/shell.qml"),
        "--any-display", "call", target, "toggle"
    ], check=False)
