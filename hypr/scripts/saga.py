#!/usr/bin/env python3
"""Your day as a Norse saga, as JSON for the saga card.

saga.py [days ago]    everything is read from this computer and stays on it
"""

import datetime as dt
import json
import os
import random
import re
import subprocess
import sys
from collections import Counter

HOME = os.path.expanduser("~")
LOGS = os.path.join(HOME, ".local/state/thor/saga")
SHOTS = os.path.join(HOME, "Pictures/Screenshots")
GAP = 90  # notes come every minute, so a longer gap means asleep or switched off
SKIP = {"node_modules", "go", "snap", "Pictures", "Videos", "Music"}
NAMES = {"code": "VS Code", "desktop": "Bare Desktop", "org.kde.dolphin": "Dolphin", "mpv": "mpv", "unknown": "Unnamed"}


def app_name(cls):
    if cls.lower() in NAMES:
        return NAMES[cls.lower()]
    name = cls.split(".")[-1] if re.fullmatch(r"\w+(\.[\w-]+){2,}", cls) else cls
    name = re.sub(r"[-_](browser|desktop|bin|stable)$", "", name, flags=re.I)
    return name.replace("-", " ").replace("_", " ").title() if name.islower() else name


def screen_time(day):
    apps, first, last = Counter(), None, None
    try:
        with open(os.path.join(LOGS, f"{day}.log"), errors="replace") as log:
            rows = [line.rstrip("\n").split("\t", 1) for line in log]
        rows = [(int(r[0]), r[1]) for r in rows if len(r) == 2 and r[0].isdigit()]
    except FileNotFoundError:
        rows = []
    if rows and day == dt.date.today():
        rows.append((int(dt.datetime.now().timestamp()), "-"))
    for (start, cls), (end, _) in zip(rows, rows[1:]):
        if cls == "-" or not 0 <= end - start <= GAP:
            continue
        apps[app_name(cls)] += end - start
        first, last = first or start, end
    return apps, first, last


def repos():
    for root, dirs, files in os.walk(HOME):
        if ".git" in dirs or ".git" in files:
            yield root
            dirs[:] = []
        elif root[len(HOME):].count("/") >= 3:
            dirs[:] = []
        else:
            dirs[:] = [d for d in dirs if d[0] != "." and d not in SKIP]


def git(repo, *args):
    try:
        cmd = ["git", "-C", repo, *args]
        return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=5, text=True, errors="replace").stdout
    except (subprocess.TimeoutExpired, FileNotFoundError):
        return ""


def commits(day):
    found, added, removed = Counter(), 0, 0
    for repo in repos():
        me = git(repo, "config", "user.email").strip()
        if not me:
            continue
        out = git(repo, "log", "--all", "--no-merges", "--fixed-strings", f"--author=<{me}>", "--shortstat",
                  "--format=tformat:@", f"--since={day} 00:00:00", f"--until={day} 23:59:59")
        count = out.count("@\n")
        if count:
            found[os.path.basename(repo)] += count
            added += sum(map(int, re.findall(r"(\d+) insertion", out)))
            removed += sum(map(int, re.findall(r"(\d+) deletion", out)))
    return found, added, removed


def spoken(seconds):
    hours, minutes = seconds // 3600, seconds % 3600 // 60
    return f"{hours}h {minutes:02}m" if hours else f"{minutes}m"


def many(n, word):
    return f"{n} {word}" if n == 1 else f"{n} {word}s"


def verses(day, total, apps, first, found, shots):
    say = random.Random(day.toordinal()).choice  # the same day always tells the same tale
    if not total and not found:
        return ["The skalds hold no memory of this day."]
    lines = []
    if first:
        hour = dt.datetime.fromtimestamp(first).hour
        lines.append(
            say(["Before the sun dared rise, the son of Odin stood watch.", "While Midgard slept, lightning already stirred."]) if hour < 6
            else say(["At dawn the hammer was lifted.", "The morning ravens found the hall awake."]) if hour < 11
            else say(["The sun stood high when the hammer was lifted.", "The hall awoke late, and mighty."]) if hour < 17
            else say(["As dusk fell, the storm awoke.", "Under the first stars, the hall was lit."]))
    if apps:
        lines.append(say(["Longest was the battle in the realm of {}.", "Most of the fight was fought in {}.", "The skalds sing loudest of {}."]).format(apps[0][0]))
    if found:
        lines.append(say(["{} were forged in the fires of Nidavellir.", "The dwarves counted {} upon the anvil.", "{} were carved into the great stone."]).format(many(sum(found.values()), "commit")).replace("1 commit were", "1 commit was"))
    if shots:
        lines.append(f"{many(shots, 'vision')} {'was' if shots == 1 else 'were'} caught in lightning.")
    if total >= 8 * 3600:
        lines.append(say(["Even gods must rest. Lay down the hammer.", "Odin himself sleeps. So should you."]))
    return lines


def main():
    ago = max(0, int(sys.argv[1])) if len(sys.argv) > 1 else 0
    day = dt.date.today() - dt.timedelta(days=ago)
    apps, first, last = screen_time(day)
    found, added, removed = commits(day)
    shots = sum(f.startswith(f"Screenshot-{day}") for f in os.listdir(SHOTS)) if os.path.isdir(SHOTS) else 0
    total, top = sum(apps.values()), apps.most_common(5)
    clock = lambda t: dt.datetime.fromtimestamp(t).strftime("%H:%M") if t else ""
    print(json.dumps({
        "day": "Today" if ago == 0 else "Yesterday" if ago == 1 else day.strftime("%A"),
        "date": day.strftime("%-d %B %Y"),
        "time": spoken(total),
        "span": f"{clock(first)} – {clock(last)}" if first else "",
        "apps": [{"name": n, "time": spoken(s), "share": s / top[0][1]} for n, s in top],
        "commits": sum(found.values()), "added": added, "removed": removed,
        "repos": ", ".join(name for name, _ in found.most_common(3)),
        "shots": shots,
        "verses": verses(day, total, top, first, found, shots),
    }))


if __name__ == "__main__":
    main()
