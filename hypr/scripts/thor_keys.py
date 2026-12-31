#!/usr/bin/env python3
"""ᚦ Thor keys - the Womier K87's lights follow the desktop (USB cable only)

  thor_keys.py watch    run in the background (started from autostart.lua)
  thor_keys.py flash    lightning strike
  thor_keys.py alert    pulse red (Ragnarok) until "calm"
  thor_keys.py calm     end the alert

Each realm uses the first color of its line in modules/realms.lua. Brightness
follows the time of day, dims in Odin's Sleep, and Worthy Mode holds one steady
color. Changes are never saved to the keyboard: unplugging it brings back its own
lighting, and so does stopping this script.
"""
import colorsys, fcntl, glob, json, os, re, select, signal, socket, subprocess, sys, time

HYPR = os.path.expanduser("~/.config/hypr")
RUN = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
SOCK = f"{RUN}/thor_keys.sock"
MODE_FILE = f"{RUN}/thor_power_mode"
ORIGINAL = f"{RUN}/thor_keys_original.json"

# VIA raw HID: https://www.caniusevia.com/docs/specification
GET, SET, RGB_MATRIX = 0x08, 0x07, 3
BRIGHTNESS, EFFECT, SPEED, COLOR = 1, 2, 3, 4
SOLID, BREATHING = 1, 2

RED = "FF1010"
STEADY = "00F0FF"  # Worthy Mode
LEVELS = {"day": 255, "dawn": 190, "dusk": 190, "night": 130}
ODIN_LEVEL = 50


def realm_colors():
    try:
        text = open(f"{HYPR}/modules/realms.lua").read()
    except OSError:
        return {}
    return {i: c for i, c in enumerate(re.findall(r'^\s*\{\s*"([0-9A-Fa-f]{6})"', text, re.M), 1)}


def hue_sat(color):
    r, g, b = (int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, s, _ = colorsys.rgb_to_hsv(r, g, b)
    # LEDs wash out pastels, so push the saturation up
    return round(h * 255), round(s ** 0.6 * 255)


def phase():  # same hours as storm_wallpaper.sh
    hour = time.localtime().tm_hour
    if hour >= 20 or hour < 5:
        return "night"
    return "dusk" if hour >= 17 else "day" if hour >= 8 else "dawn"


class Keyboard:
    """The K87's VIA interface. Every call raises OSError once it is unplugged."""

    def __init__(self):
        self.fd = None

    def connect(self):
        for d in glob.glob("/sys/class/hidraw/*"):
            try:
                if "0000FFFE:00000087" not in open(d + "/device/uevent").read().upper():
                    continue
                if not open(d + "/device/report_descriptor", "rb").read().startswith(b"\x06\x60\xff\x09\x61"):
                    continue
                self.fd = os.open("/dev/" + os.path.basename(d), os.O_RDWR | os.O_NONBLOCK)
                return True
            except OSError:
                continue
        return False

    def close(self):
        if self.fd is not None:
            os.close(self.fd)
            self.fd = None

    def _call(self, *data):
        while select.select([self.fd], [], [], 0)[0]:
            os.read(self.fd, 64)
        os.write(self.fd, bytes([0, *data]).ljust(33, b"\0"))
        end = time.monotonic() + 0.5
        while (left := end - time.monotonic()) > 0 and select.select([self.fd], [], [], left)[0]:
            reply = os.read(self.fd, 64)
            if reply[0] == data[0]:
                return reply
        raise OSError("no reply from keyboard")

    def get(self, item):
        return list(self._call(GET, RGB_MATRIX, item)[3:5])

    def set(self, item, *values):
        self._call(SET, RGB_MATRIX, item, *values)


class Lights:
    def __init__(self):
        self.kb = Keyboard()
        self.workspace = self.find_workspace()
        self.alert = False
        self.shown = None

    @staticmethod
    def find_workspace():
        try:
            out = subprocess.run(["hyprctl", "activeworkspace", "-j"], capture_output=True, timeout=2).stdout
            return json.loads(out)["id"]
        except (OSError, ValueError, KeyError, subprocess.TimeoutExpired):
            return 1

    @staticmethod
    def mode():
        try:
            return open(MODE_FILE).read().strip()
        except OSError:
            return "thor"

    def wanted(self):
        """(effect, hue, saturation, brightness)"""
        if self.alert:
            return (BREATHING, *hue_sat(RED), 255)
        mode = self.mode()
        if mode == "worthy":
            return (SOLID, *hue_sat(STEADY), 200)
        level = ODIN_LEVEL if mode == "odin" else LEVELS[phase()]
        return (SOLID, *hue_sat(realm_colors().get(self.workspace, STEADY)), level)

    def connect(self):
        if self.kb.fd is not None:
            return True
        if not self.kb.connect():
            return False
        self.shown = None
        if not os.path.exists(ORIGINAL):
            state = {str(i): self.kb.get(i) for i in (EFFECT, COLOR, SPEED, BRIGHTNESS)}
            with open(ORIGINAL, "w") as f:
                json.dump(state, f)
        return True

    def refresh(self):
        if not self.connect():
            return
        want = self.wanted()
        if want == self.shown:
            return
        effect, hue, sat, level = want
        before = self.shown
        if before is None or before[0] != effect:
            self.kb.set(BRIGHTNESS, 0)
            self.kb.set(COLOR, hue, sat)
            if effect == BREATHING:
                self.kb.set(SPEED, 160)
            self.kb.set(EFFECT, effect)
        elif before[1:3] != want[1:3]:
            # Dip through dark, so a switch never passes through unrelated hues
            for part in (0.6, 0.25):
                self.kb.set(BRIGHTNESS, round(before[3] * part))
                time.sleep(0.025)
            self.kb.set(COLOR, hue, sat)
            for part in (0.3, 0.65):
                self.kb.set(BRIGHTNESS, round(level * part))
                time.sleep(0.025)
        self.kb.set(BRIGHTNESS, level)
        self.shown = want

    def flash(self):
        if self.alert or self.mode() == "worthy" or not self.connect():
            return
        self.refresh()
        _, hue, sat, level = self.shown
        self.kb.set(COLOR, hue, 0)  # no saturation: white
        for bright, hold in ((255, 0.07), (20, 0.05), (255, 0.10), (90, 0.05)):
            self.kb.set(BRIGHTNESS, bright)
            time.sleep(hold)
        self.kb.set(COLOR, hue, sat)
        self.kb.set(BRIGHTNESS, level)

    def restore(self):
        try:
            if self.kb.fd is not None:
                state = json.load(open(ORIGINAL))
                for item in (COLOR, SPEED, EFFECT, BRIGHTNESS):
                    values = state[str(item)]
                    self.kb.set(item, *(values if item == COLOR else values[:1]))
            os.remove(ORIGINAL)
        except (OSError, ValueError, KeyError):
            pass


def hyprland_events():
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.connect(f"{RUN}/hypr/{os.environ['HYPRLAND_INSTANCE_SIGNATURE']}/.socket2.sock")
    return s


def watch():
    lock = open(f"{RUN}/thor_keys.lock", "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return
    if os.path.exists(SOCK):
        os.remove(SOCK)
    commands = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    commands.bind(SOCK)
    events = hyprland_events()
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))

    lights, pending = Lights(), b""
    try:
        while True:
            try:
                lights.refresh()
            except OSError:  # unplugged or switched to wireless: look again next time
                lights.kb.close()
            # The timeout also picks up replugging, power modes and the time of day
            ready = select.select([commands, events], [], [], 2)[0]
            if events in ready:
                chunk = events.recv(4096)
                if not chunk:
                    return  # Hyprland is gone
                *lines, pending = (pending + chunk).split(b"\n")
                for line in lines:
                    name, _, data = line.partition(b">>")
                    if name == b"workspacev2":
                        lights.workspace = int(data.split(b",")[0])
                    elif name == b"focusedmonv2":
                        lights.workspace = int(data.rsplit(b",", 1)[1])
            if commands in ready:
                command = commands.recv(64).decode(errors="replace")
                if command in ("alert", "calm"):
                    lights.alert = command == "alert"
                elif command == "flash":
                    try:
                        lights.flash()
                    except OSError:
                        lights.kb.close()
    finally:
        lights.restore()
        os.remove(SOCK)


def send(command):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    s.setblocking(False)
    try:
        s.sendto(command.encode(), SOCK)
    except OSError:
        pass  # not running: the desktop effects carry on without the keyboard


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) == 2 else ""
    if action == "watch":
        watch()
    elif action in ("flash", "alert", "calm"):
        send(action)
    else:
        sys.exit(__doc__)
