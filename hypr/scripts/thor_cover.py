#!/usr/bin/env python3
"""♪ Album covers on the Womier K87's screen, and the Pink Floyd prism when it is quiet

Started from autostart.lua. Follows MultiStreamer and Sidra only, so browser videos
never show up. The keyboard stores every picture in memory that wears out, so this
uploads as little as it can: only after a song has settled, never twice for the same
cover, and the prism only returns after a minute without music.
"""
import base64, fcntl, io, json, os, re, signal, subprocess, sys, time, urllib.parse, urllib.request
from PIL import Image, ImageDraw, ImageFilter, ImageOps

sys.dont_write_bytecode = True
import thor_screen as screen

PLAYERS = "vibez,sidra"  # MultiStreamer still calls itself vibez
SETTLE = 3               # seconds a song must play first, so skipping around costs nothing
FRAMES = 3               # each adds a second to the upload; 1 is a still cover
QUIET = 60               # seconds without music before the prism returns
RETRY = 30               # seconds between tries while the keyboard is away
MAX_COVER = 20 << 20     # bytes
AUDIO = (".flac", ".mp3", ".m4a", ".opus", ".ogg", ".oga", ".wav", ".aiff", ".aif", ".aac")
STATE = os.path.expanduser("~/.local/state/thor_keys/screen.json")


def out(*args, binary=False):
    try:
        r = subprocess.run(args, capture_output=True, timeout=15)
    except (OSError, subprocess.TimeoutExpired):
        return b"" if binary else ""
    return r.stdout if binary else r.stdout.decode(errors="replace")


def playing():
    """(player, title, album) of the song that is playing, and its cover link"""
    fmt = "\x1f".join("{{%s}}" % f for f in ("playerName", "status", "title", "album", "mpris:artUrl"))
    for line in out("playerctl", "-p", PLAYERS, "-a", "metadata", "--format", fmt).splitlines():
        part = line.split("\x1f")
        if len(part) == 5 and part[1] == "Playing" and part[2]:
            return (part[0], part[2], part[3]), part[4]
    return None, ""


def open_song(player, title):
    """The song file the player has open. The next one may be open too, so go by title."""
    pid = re.search(r"\d+$", out("busctl", "--user", "call", "org.freedesktop.DBus", "/org/freedesktop/DBus",
                                 "org.freedesktop.DBus", "GetConnectionUnixProcessID", "s",
                                 f"org.mpris.MediaPlayer2.{player}").strip())
    files = set()
    try:
        for fd in os.scandir(f"/proc/{pid.group()}/fd") if pid else ():
            try:
                path = os.readlink(fd.path)
            except OSError:
                continue
            if path.lower().endswith(AUDIO):
                files.add(path)
    except OSError:
        pass
    for path in files:
        info = out("ffprobe", "-v", "error", "-show_entries", "format_tags:stream_tags", "-of", "json", path)
        try:
            data = json.loads(info)
        except ValueError:
            continue
        for tags in [data.get("format", {})] + data.get("streams", []):
            for key, value in tags.get("tags", {}).items():
                if key.lower() == "title" and value.strip().casefold() == title.strip().casefold():
                    return path
    return files.pop() if len(files) == 1 else None


def cover(track, link):
    data = b""
    try:
        if link.startswith("file://"):
            with open(urllib.parse.unquote(link[7:]), "rb") as f:
                data = f.read(MAX_COVER)
        elif link.startswith("https://"):
            with urllib.request.urlopen(link, timeout=15) as r:
                data = r.read(MAX_COVER)
        elif link.startswith("data:image/") and ";base64," in link:
            data = base64.b64decode(link.split(",", 1)[1])
        elif song := open_song(track[0], track[1]):
            data = out("ffmpeg", "-v", "error", "-i", song, "-an", "-map", "0:v:0", "-frames:v", "1",
                       "-c:v", "png", "-f", "image2pipe", "-", binary=True)
        return Image.open(io.BytesIO(data)).convert("RGB") if data else None
    except (OSError, ValueError):
        return None


def animate(art):
    """The cover with a small equalizer dancing along the bottom, as a seamless loop"""
    import math
    n, size = FRAMES, screen.SIZE
    art = ImageOps.fit(art, (size, size), Image.Resampling.LANCZOS)
    shade = Image.new("L", (1, size))
    for y in range(size):
        shade.putpixel((0, y), max(0, min(150, (y - 84) * 5)))
    base = Image.composite(Image.new("RGB", (size, size)), art, shade.resize((size, size)))
    frames = []
    for f in range(n):
        im, t = base.copy(), f / n * 2 * math.pi
        draw = ImageDraw.Draw(im)
        for i in range(16):
            wave = math.sin(t + i * 1.9) + 0.7 * math.sin(2 * t + i * 2.7) + 0.4 * math.sin(3 * t + i)
            tall = round(9 + 4 * wave)
            draw.rectangle((9 + i * 7, 123 - max(2, tall), 12 + i * 7, 123), fill=(255, 255, 255))
        frames.append([im, 160])
    return frames


def fingerprint(art):
    return ImageOps.fit(art.convert("L"), (16, 16), Image.Resampling.BOX).tobytes().hex()


def same(a, b):  # the same cover from another file or size differs only slightly
    if a == b:
        return True
    if not a or not b or "floyd" in (a, b):
        return False
    a, b = bytes.fromhex(a), bytes.fromhex(b)
    return sum(abs(x - y) for x, y in zip(a, b)) / len(a) < 6


class Screen:
    def __init__(self):
        try:
            self.shown = json.load(open(STATE))["shown"]
        except (OSError, ValueError, KeyError, TypeError):
            self.shown = None

    def remember(self, name):
        self.shown = name
        os.makedirs(os.path.dirname(STATE), exist_ok=True)
        with open(STATE, "w") as f:
            json.dump({"shown": name}, f)

    def show(self, name, frames, stop=None):
        """True once the picture is on the screen"""
        if same(name, self.shown):
            return True
        try:
            screen.find()
            data = screen.encode(frames())
            self.remember(None)  # unknown until the upload has finished
            screen.upload(data, stop=stop)
        except screen.Stopped:
            raise
        except (screen.ScreenError, OSError) as e:
            print(e, file=sys.stderr, flush=True)
            return False
        self.remember(name)
        return True


def main():
    lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "thor_cover.lock"), "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))

    try:
        screen.set_clock()
    except (screen.ScreenError, OSError) as e:
        print(e, file=sys.stderr, flush=True)

    display, last, since, done, retry = Screen(), None, time.monotonic(), False, 0
    while True:
        track, link = playing()
        now = time.monotonic()
        if track != last:
            last, since, done = track, now, False
        if not done and now >= retry and now - since >= (SETTLE if track else QUIET):
            art = cover(track, link) if track else None
            try:
                if art:
                    done = display.show(fingerprint(art), lambda: animate(art))
                else:
                    # Floyd takes over a minute, so a new song may cut in
                    done = display.show("floyd", lambda: screen.load(screen.FLOYD, screen.FLOYD_FRAMES),
                                        lambda: playing()[0] not in (None, track))
            except screen.Stopped:
                continue
            retry = 0 if done else time.monotonic() + RETRY
        time.sleep(1)


if __name__ == "__main__":
    main()
