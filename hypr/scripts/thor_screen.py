#!/usr/bin/env python3
"""ᛗ Thor screen - put a picture or GIF on the Womier K87's little screen (USB cable only)

  thor_screen.py show FILE     upload a picture or GIF (cropped to 128x128)
  thor_screen.py check FILE    prepare it without sending anything
  thor_screen.py floyd         the Pink Floyd prism, shown when no music plays
  thor_screen.py clock         set the keyboard's clock page to this computer's time
  thor_screen.py stock         put Womier's own animation back

The keyboard stores the upload, so use this for the odd change of scenery and
not for live updates: its memory wears out with rewriting.

Protocol, as sent by Womier's own Windows tool: commands are 64-byte feature
reports on interface 3 (04 18 begin, 04 72 slot and page count, 04 02 finish) and
the picture goes to interface 2 as 4096-byte pages.
"""
import contextlib, ctypes, fcntl, glob, os, select, struct, sys, time
from PIL import Image, ImageOps, ImageSequence

STOCK = os.path.expanduser("~/.local/share/thor_keys/stock.gif")
FLOYD = os.path.expanduser("~/.local/share/thor_keys/dsotm-original.gif")
SIZE, PAGE, HEADER = 128, 4096, 256
MAX_FRAMES = 101  # as long as the stock animation, so known to fit
FLOYD_FRAMES = 45 # every second one of its 90, to load in half the time
COMMANDS = 3      # interface number
USBDEVFS_CONTROL = 0xC0185500
USBDEVFS_CLAIM, USBDEVFS_RELEASE = 0x8004550F, 0x80045510


class ScreenError(Exception):
    pass


class Stopped(ScreenError):
    pass


def load(path, most=MAX_FRAMES):
    with Image.open(path) as im:
        total = getattr(im, "n_frames", 1)
        step = -(-total // most)  # drop frames evenly if there are too many
        frames = []
        for i, frame in enumerate(ImageSequence.Iterator(im)):
            delay = frame.info.get("duration", 0) or 100
            if i % step == 0:
                rgba = frame.convert("RGBA")
                flat = Image.alpha_composite(Image.new("RGBA", rgba.size, "black"), rgba).convert("RGB")
                frames.append([ImageOps.fit(flat, (SIZE, SIZE), Image.Resampling.LANCZOS), 0])
            frames[-1][1] += delay
    return frames


def encode(frames):
    size = HEADER + len(frames) * SIZE * SIZE * 2
    data = bytearray(b"\xff" * (-(-size // PAGE) * PAGE))
    data[0] = len(frames)
    for i, (image, delay) in enumerate(frames):
        data[1 + i] = max(1, min(255, int(delay) // 2))  # 510 ms at most
        pixels = image.tobytes()
        start = HEADER + i * SIZE * SIZE * 2
        data[start:start + SIZE * SIZE * 2] = b"".join(
            struct.pack("<H", (pixels[p] >> 3) << 11 | (pixels[p + 1] >> 2) << 5 | pixels[p + 2] >> 3)
            for p in range(0, len(pixels), 3))
    return bytes(data)


def find():
    """(usb node, hidraw node) of the screen controller, 0c45:800b"""
    for d in glob.glob("/sys/bus/usb/devices/*/idVendor"):
        dev = os.path.dirname(d)
        if (open(d).read().strip(), open(dev + "/idProduct").read().strip()) != ("0c45", "800b"):
            continue
        raw = glob.glob(f"{dev}/*:1.2/*/hidraw/hidraw*")
        if raw:
            bus, num = (int(open(f"{dev}/{n}").read()) for n in ("busnum", "devnum"))
            return f"/dev/bus/usb/{bus:03}/{num:03}", "/dev/" + os.path.basename(raw[0])
    raise ScreenError("Screen not found. Is the keyboard on its USB cable and in USB mode?")


@contextlib.contextmanager
def connection():
    """(command function, picture channel), for one user at a time"""
    usb_path, raw_path = find()
    lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "thor_screen.lock"), "w")
    fcntl.flock(lock, fcntl.LOCK_EX)
    try:
        usb = os.open(usb_path, os.O_RDWR)
        raw = os.open(raw_path, os.O_RDWR | os.O_NONBLOCK)
    except PermissionError as e:
        raise ScreenError(f"No permission for {e.filename}. The udev rule for 0c45:800b is missing.")

    def control(kind, request, buf):
        fcntl.ioctl(usb, USBDEVFS_CONTROL, struct.pack(
            "@BBHHHIP", kind, request, 0x0300, COMMANDS, 64, 1000, ctypes.addressof(buf)))

    def command(*payload):
        buf = ctypes.create_string_buffer(bytes(payload).ljust(64, b"\0"), 64)
        control(0x21, 0x09, buf)
        time.sleep(0.035)  # the Windows tool's own pause
        control(0xA1, 0x01, buf)
        time.sleep(0.035)
        return buf.raw

    fcntl.ioctl(usb, USBDEVFS_CLAIM, struct.pack("I", COMMANDS))
    try:
        yield command, raw
    finally:
        fcntl.ioctl(usb, USBDEVFS_RELEASE, struct.pack("I", COMMANDS))
        os.close(raw)
        os.close(usb)
        lock.close()


def set_clock():
    with connection() as (command, _):
        command(0x04, 0x18)
        if command(0x04, 0x28, 0, 0, 0, 0, 0, 0, 1)[3] != 1:
            raise ScreenError("The keyboard refused to set its clock")
        t = time.localtime()
        weekday = (t.tm_wday + 1) % 7  # Sunday is 0
        packet = bytes((0x5A, 1, 0x5A, t.tm_year % 100, t.tm_mon, t.tm_mday,
                        t.tm_hour, t.tm_min, min(t.tm_sec, 59), 0, weekday))
        command(*packet.ljust(62, b"\0"), 0xAA, 0x55)
        command(0x04, 0x02)


def upload(data, progress=False, stop=None):
    """stop() is asked about once a second and ends the upload early when true"""
    pages = len(data) // PAGE
    with connection() as (command, raw):
        for attempt in range(5):  # it refuses at first after an upload was cut off
            while select.select([raw], [], [], 0)[0]:
                os.read(raw, 64)
            command(0x04, 0x18)
            reply = command(0x04, 0x72, 1, 0, 0, 0, 0, 0, pages & 0xFF, pages >> 8)
            if reply[3] == 1:
                break
            time.sleep(0.5)
        else:
            raise ScreenError(f"The keyboard refused the upload, nothing was sent (reply {reply[:10].hex(' ')})")
        for n in range(pages):
            if stop and n % 8 == 7 and stop():
                raise Stopped("Upload stopped")
            page = b"\0" + data[n * PAGE:(n + 1) * PAGE]  # report number, then the page
            if os.write(raw, page) != len(page):
                raise ScreenError(f"Upload broke off at page {n + 1}. Run it again.")
            if select.select([raw], [], [], 0.3)[0]:
                os.read(raw, 64)
            if progress:
                print(f"\rSending {(n + 1) * 100 // pages}%", end="", flush=True)
        command(0x04, 0x02)
        if progress:
            print("\rDone.          ")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["clock"]:
        try:
            set_clock()
        except (ScreenError, OSError) as e:
            sys.exit(str(e))
        sys.exit()
    if args in (["stock"], ["floyd"]):
        args = ["show", STOCK if args == ["stock"] else FLOYD]
    if len(args) != 2 or args[0] not in ("show", "check"):
        sys.exit(__doc__)
    frames = load(args[1], FLOYD_FRAMES if args[1] == FLOYD else MAX_FRAMES)
    data = encode(frames)
    print(f"{len(frames)} frames, {sum(d for _, d in frames) / 1000:.1f}s loop, {len(data) // PAGE} pages")
    if args[0] == "show":
        try:
            upload(data, progress=True)
        except (ScreenError, OSError) as e:
            sys.exit(f"\n{e}")
