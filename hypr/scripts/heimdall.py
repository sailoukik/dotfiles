#!/usr/bin/env python3
"""Heimdall - search open windows, clipboard history and files in one Rofi menu.

Enter      focus the window, copy the clip, or open the file
Alt+Enter  open the folder containing a file

Type "win", "clip" or "file" along with your search to narrow the results.
"""

import fcntl
import json
import os
import subprocess
import sys

HOME = os.path.expanduser("~")
EXCLUDE = ["node_modules", "__pycache__", "*.pyc", "go/pkg"]
ICONS = {
    "image-x-generic": {".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg"},
    "video-x-generic": {".mp4", ".mkv", ".webm", ".avi", ".mov"},
    "audio-x-generic": {".mp3", ".flac", ".wav", ".ogg", ".m4a", ".opus"},
    "application-pdf": {".pdf"},
    "package-x-generic": {".zip", ".tar", ".gz", ".xz", ".zst", ".7z", ".rar", ".cbz", ".cbr"},
}
ICON_BY_EXT = {ext: icon for icon, exts in ICONS.items() for ext in exts}


def output(*cmd):
    try:
        return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL).stdout
    except FileNotFoundError:
        return b""


def windows():
    try:
        clients = json.loads(output("hyprctl", "clients", "-j"))
    except ValueError:
        return
    clients = [c for c in clients if c["mapped"] and not c["hidden"]]
    # Most recent first, with the window you are already on at the end
    clients.sort(key=lambda c: (c["focusHistoryID"] == 0, c["focusHistoryID"]))
    for c in clients:
        label = f"ᚹ win   {c['title'] or c['class']}  ·  {c['class']}  ·  {c['workspace']['name']}"
        yield "window", c["address"], label, c["class"].lower()


def clips():
    for line in output("cliphist", "list").splitlines():
        text = line.partition(b"\t")[2].decode(errors="replace")
        icon = "image-x-generic" if text.startswith("[[ binary data") else "edit-paste"
        yield "clip", line, f"ᚲ clip  {text}", icon


def files():
    cmd = ["fd", "--type", "f", "--type", "d", "--print0", "--base-directory", HOME, "--strip-cwd-prefix"]
    for pattern in EXCLUDE:
        cmd += ["--exclude", pattern]
    for raw in output(*cmd).split(b"\0"):
        if not raw:
            continue
        path = os.fsdecode(raw)
        if path.endswith("/"):
            icon = "folder"
        else:
            icon = ICON_BY_EXT.get(os.path.splitext(path)[1].lower(), "text-x-generic")
        yield "file", os.path.join(HOME, path), f"ᚠ file  {path}", icon


def clean(text):
    """Keep each entry on one row and free of Rofi's control characters."""
    return "".join(ch if ch.isprintable() else " " for ch in text)


def choose(*sources):
    rofi = subprocess.Popen(
        ["rofi", "-dmenu", "-i", "-p", " ᚺ Heimdall ", "-format", "i", "-no-custom", "-show-icons",
         "-kb-custom-1", "Alt+Return",
         "-theme-str", 'window { width: 860px; } listview { lines: 9; } element-icon { size: 22px; } '
                       'entry { placeholder: "Search windows, clipboard and files..."; }',
         *sys.argv[1:]],
        stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    entries = []
    try:
        # Send each source as it is ready so the menu opens before files are listed
        for source in sources:
            for entry in source:
                entries.append(entry)
                rofi.stdin.write(f"{clean(entry[2])}\0icon\x1f{clean(entry[3])}\n".encode(errors="replace"))
            rofi.stdin.flush()
    except BrokenPipeError:
        pass  # chosen or closed before the list finished
    try:
        rofi.stdin.close()
    except BrokenPipeError:
        pass
    picked = rofi.stdout.read().strip()
    code = rofi.wait()
    if code not in (0, 10) or not picked:
        return None, False
    return entries[int(picked)], code == 10


def act(entry, alternate):
    kind, target = entry[0], entry[1]
    if kind == "window":
        output("hyprctl", "dispatch", f"hl.dsp.focus({{ window = 'address:{target}' }})")
    elif kind == "clip":
        data = subprocess.run(["cliphist", "decode"], input=target, stdout=subprocess.PIPE).stdout
        subprocess.run(["wl-copy"], input=data, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    else:
        if alternate:
            target = os.path.dirname(target.rstrip("/"))
        subprocess.Popen(["xdg-open", target], start_new_session=True,
                         stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "thor_heimdall.lock"), "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return  # already open
    entry, alternate = choose(windows(), clips(), files())
    if entry:
        act(entry, alternate)


if __name__ == "__main__":
    main()
