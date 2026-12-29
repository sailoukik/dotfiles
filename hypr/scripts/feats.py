#!/usr/bin/env python3
"""Feats of Thor: achievements earned by using this computer.

feats.py check          look at everything, and celebrate new feats
feats.py note <deed>    count one deed: throw, revive, realms or ragnarok
feats.py list           all feats with progress, as JSON for the card

Reads your own commits, the saga log and the screenshots folder. Everything stays
in ~/.local/state/thor/feats.json on this computer.
"""

import datetime as dt
import fcntl
import json
import os
import subprocess
import sys
import time
from collections import Counter

sys.dont_write_bytecode = True  # no __pycache__ in the dotfiles
from saga import HOME, LOGS, SHOTS, git, repos, screen_time

STATE = os.path.join(HOME, ".local/state/thor/feats.json")
RUN = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
BANNER = os.path.join(HOME, ".config/hypr/quickshell/feat_banner")

# id, rune, name, how to earn it, what is counted, goal
FEATS = [
    ("spark", "ᚲ", "First Spark", "Make your first commit", "commits", 1),
    ("forge100", "ᚢ", "Dwarven Apprentice", "Forge 100 commits", "commits", 100),
    ("forge500", "ᛖ", "Master of Nidavellir", "Forge 500 commits", "commits", 500),
    ("forge1000", "ᛗ", "Maker of Mjölnir", "Forge 1000 commits", "commits", 1000),
    ("anvil10", "ᚱ", "Hot Anvil", "Forge 10 commits in one day", "best_day", 10),
    ("anvil50", "ᛋ", "Storm of Sparks", "Forge 50 commits in one day", "best_day", 50),
    ("streak7", "ᛃ", "The Fire Never Cools", "Commit 7 days in a row", "streak", 7),
    ("streak30", "ᛞ", "Eternal Flame", "Commit 30 days in a row", "streak", 30),
    ("night", "ᚾ", "Night Watch", "Commit between midnight and 5 am", "night", 1),
    ("throw1", "ᚦ", "Worthy", "Throw a window to another realm", "throw", 1),
    ("throw100", "ᛏ", "The Hammer Returns", "Throw 100 windows", "throw", 100),
    ("realms", "ᛟ", "Walker of Realms", "Visit all ten realms in one session", "realms", 1),
    ("revive10", "ᚹ", "Gates of Valhalla", "Bring back 10 closed apps", "revive", 10),
    ("shots10", "ᛊ", "Lightning Catcher", "Take 10 screenshots", "shots", 10),
    ("shots100", "ᛉ", "Storm in a Bottle", "Take 100 screenshots", "shots", 100),
    ("saga7", "ᛚ", "The Skalds Listen", "Fill 7 days of your saga", "days", 7),
    ("saga30", "ᚨ", "A Saga Worth Singing", "Fill 30 days of your saga", "days", 30),
    ("peace7", "ᛒ", "Ragnarok Averted", "7 days without a red alert", "peace", 7),
]
DEEDS = {"throw", "revive", "realms", "ragnarok"}


def commit_progress():
    """Your commits in every repository under home, counting each one once."""
    stamps = {}
    for repo in repos():
        me = git(repo, "config", "user.email").strip()
        if me:
            for line in git(repo, "log", "--all", "--no-merges", "--fixed-strings", f"--author=<{me}>", "--format=%H %at").splitlines():
                commit, stamp = line.split()
                stamps[commit] = int(stamp)
    times = [dt.datetime.fromtimestamp(t) for t in stamps.values()]
    per_day = Counter(t.date() for t in times)
    best = run = 0
    for day in sorted(per_day):
        run = run + 1 if day - dt.timedelta(days=1) in per_day else 1
        best = max(best, run)
    return {"commits": len(times), "best_day": max(per_day.values(), default=0), "streak": best, "night": sum(t.hour < 5 for t in times)}


def other_progress(state):
    try:
        logs = sorted(name[:-4] for name in os.listdir(LOGS) if name.endswith(".log"))
    except FileNotFoundError:
        logs = []
    days = 0
    for name in logs:
        try:
            days += sum(screen_time(dt.date.fromisoformat(name))[0].values()) >= 600
        except ValueError:
            pass
    calm_since = max(state["since"], state.get("ragnarok", 0))
    shots = sum(f.endswith(".png") for f in os.listdir(SHOTS)) if os.path.isdir(SHOTS) else 0
    return {"days": days, "shots": shots, "peace": int((time.time() - calm_since) // 86400), **state["deeds"]}


def quiet():
    """Not while gaming in Worthy Mode or behind the lock screen."""
    try:
        with open(os.path.join(RUN, "thor_power_mode")) as mode:
            if mode.read().strip() == "worthy":
                return True
    except FileNotFoundError:
        pass
    try:
        out = subprocess.run(["hyprctl", "locked", "-j"], capture_output=True, text=True, timeout=2).stdout
        return json.loads(out)["locked"]
    except (OSError, ValueError, KeyError, subprocess.TimeoutExpired):
        return True


def celebrate(state):
    if not state["waiting"] or quiet():
        return
    new = [f for f in FEATS if f[0] in state["waiting"]]
    state["waiting"] = []
    if len(new) == 1:
        _, rune, name, how, *_ = new[0]
        show = {"rune": rune, "title": name, "text": how}
    else:
        show = {"rune": "ᛟ", "title": f"{len(new)} feats earned", "text": ", ".join(f[2] for f in new)}
    subprocess.Popen(["quickshell", "-p", BANNER], env={**os.environ, "THOR_FEAT": json.dumps(show)}, start_new_session=True,
                     stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else "list"
    deed = sys.argv[2] if len(sys.argv) > 2 else ""
    if action not in {"check", "note", "list"} or (action == "note" and deed not in DEEDS):
        sys.exit(__doc__)

    # Slow part first, so a throw never waits for it
    commits = commit_progress() if action != "note" else None

    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE + ".lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            with open(STATE) as file:
                state = json.load(file)
        except FileNotFoundError:
            state = {"since": int(time.time()), "earned": {}, "deeds": {}, "waiting": []}

        if deed == "ragnarok":
            state["ragnarok"] = int(time.time())
        elif deed:
            state["deeds"][deed] = state["deeds"].get(deed, 0) + 1

        progress = {**state.get("commits", {}), **other_progress(state)}
        if commits is not None:
            state["commits"] = commits
            progress.update(commits)
        for feat, _, _, _, counted, goal in FEATS:
            if feat not in state["earned"] and progress.get(counted, 0) >= goal:
                state["earned"][feat] = dt.date.today().isoformat()
                state["waiting"].append(feat)
        if action != "list":
            celebrate(state)

        with open(STATE + ".new", "w") as file:
            json.dump(state, file, indent=1)
        os.replace(STATE + ".new", STATE)

    if action == "list":
        print(json.dumps([{
            "rune": rune, "name": name, "how": how, "goal": goal, "have": min(goal, progress.get(counted, 0)),
            "earned": dt.date.fromisoformat(state["earned"][feat]).strftime("%-d %b %Y") if feat in state["earned"] else "",
        } for feat, rune, name, how, counted, goal in FEATS]))


main()
