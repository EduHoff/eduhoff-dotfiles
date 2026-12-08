#!/usr/bin/env python3

import os
import shutil
import subprocess
import sys
import time
import urllib.parse

SENTINEL = "__open_selected_sentinel__"
TERMINAL = "kitty"


def is_wayland() -> bool:
    return os.environ.get("XDG_SESSION_TYPE", "").lower() == "wayland" or bool(
        os.environ.get("WAYLAND_DISPLAY")
    )


def reset_clipboard(wayland: bool) -> None:
    if wayland and shutil.which("wl-copy"):
        subprocess.run(
            ["wl-copy", "--type", "application/x-open-selected-sentinel"],
            input=SENTINEL,
            text=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )
    elif not wayland and shutil.which("xclip"):
        subprocess.run(
            ["xclip", "-i", "-selection", "clipboard"],
            input=SENTINEL,
            text=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )


def trigger_copy(wayland: bool) -> None:
    time.sleep(0.10)
    if shutil.which("ydotool"):
        subprocess.run(
            ["ydotool", "key", "29:1", "46:1", "46:0", "29:0"],
            check=False,
        )
    elif not wayland and shutil.which("xdotool"):
        subprocess.run(["xdotool", "key", "--clearmodifiers", "ctrl+c"], check=False)


def read_clipboard_once(wayland: bool) -> str:
    if wayland:
        candidates = [
            ["wl-paste", "--no-newline", "--type", "text/uri-list"],
            ["wl-paste", "--no-newline", "--type", "text/plain"],
        ]
    else:
        candidates = [
            ["xclip", "-o", "-selection", "clipboard", "-t", "text/uri-list"],
            ["xclip", "-o", "-selection", "clipboard"],
        ]

    for cmd in candidates:
        if not shutil.which(cmd[0]):
            continue
        try:
            proc = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=0.3,
                check=False,
            )
            out = proc.stdout.strip()
            if proc.returncode == 0 and out and out != SENTINEL:
                return proc.stdout
        except (OSError, subprocess.SubprocessError):
            continue

    return ""


def wait_for_clipboard(
    wayland: bool, timeout: float = 0.20, interval: float = 0.015
) -> str:
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        content = read_clipboard_once(wayland)
        if content:
            return content
        time.sleep(interval)
    return ""


def normalize_path(raw: str) -> str:
    for line in raw.splitlines():
        item = line.strip()
        if not item:
            continue

        if item.startswith("file://"):
            parsed = urllib.parse.urlparse(item)
            path = urllib.parse.unquote(parsed.path)
            if parsed.netloc and parsed.netloc != "localhost":
                path = f"//{parsed.netloc}{path}"
        else:
            path = urllib.parse.unquote(item)

        if len(path) > 4096 or "\x00" in path:
            continue

        expanded = os.path.expanduser(path)
        if os.path.exists(expanded):
            return os.path.abspath(expanded)

    return ""


def launch_target(target: str, file_path: str) -> None:
    if target == "nvim":
        cmd = (
            [TERMINAL, "-e", "nvim", file_path]
            if file_path
            else [TERMINAL, "-e", "nvim"]
        )
    elif target == "emacs":
        cmd = ["emacs", file_path] if file_path else ["emacs"]
    else:
        sys.exit(2)

    os.execvp(cmd[0], cmd)


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(1)

    target = sys.argv[1].strip().lower()
    wayland = is_wayland()
    reset_clipboard(wayland)
    trigger_copy(wayland)
    raw_clip = wait_for_clipboard(wayland)
    selected_file = normalize_path(raw_clip)
    launch_target(target, selected_file)


if __name__ == "__main__":
    main()
