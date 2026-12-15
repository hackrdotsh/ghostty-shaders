import fcntl
import os
import struct
import subprocess
import sys
import termios
import time
from pathlib import Path


def styled(text, code):
    return f"\033[{code}m{text}\033[0m"


def row(text="", code=None):
    width = columns - 4
    content = text[:width].ljust(width)
    if code:
        content = styled(content, code)
    return f"│ {content} │"


rows, columns, _, _ = struct.unpack(
    "HHHH", fcntl.ioctl(sys.stdout.fileno(), termios.TIOCGWINSZ, bytes(8))
)
Path(os.environ["SIZE_FILE"]).write_text(f"{columns}x{rows}")

rule = "─" * (columns - 2)
lines = [
    f"┌{rule}┐",
    row("$ nix develop", "1;32"),
    row("entering development environment", "38;5;245"),
    row(),
    row("GHOSTTY SHADERS", "1;36"),
    row(),
    row("target    x86_64-linux", "38;5;81"),
    row("font      FantasqueSansM Nerd Font Mono", "38;5;81"),
    row("size      24", "38;5;81"),
    row(),
    row("renderer  OpenGL", "38;5;245"),
    row("status    ready", "1;32"),
]
lines.extend([row()] * (rows - len(lines) - 2))
lines += [
    row("$", "1;32"),
    f"└{rule}┘",
]


def screenshot(path):
    subprocess.run(
        [os.environ["MAGICK_BIN"], "import", "-window", "root", path],
        check=True,
        timeout=15,
    )


def jump():
    print("\033[12;48H", end="", flush=True)
    time.sleep(float(os.environ["TRAIL_DELAY"]))
    screenshot(shot)


shot = Path(os.environ["SHOT"])
mode = os.environ["CAPTURE_MODE"]
print("\r\n".join(lines) + "\033[19;4H", end="", flush=True)
time.sleep(0.8)
if mode == "video":
    duration = 3
    recording = shot.with_suffix(".tmp.mp4")
    with subprocess.Popen(
        [
            "ffmpeg",
            "-nostdin",
            "-loglevel",
            "error",
            "-f",
            "x11grab",
            "-draw_mouse",
            "0",
            "-video_size",
            os.environ["RESOLUTION"],
            "-framerate",
            "30",
            "-i",
            os.environ["DISPLAY"],
            "-t",
            str(duration),
            "-c:v",
            "libx264",
            "-threads",
            "2",
            "-preset",
            "veryfast",
            "-crf",
            "17",
            "-pix_fmt",
            "yuv420p",
            "-movflags",
            "+faststart",
            recording,
        ]
    ) as recorder:
        try:
            time.sleep(duration / 2)
            jump()
            if recorder.wait(timeout=15) == 0:
                recording.rename(shot.with_suffix(".mp4"))
        finally:
            if recorder.poll() is None:
                recorder.kill()
else:
    if mode == "original":
        screenshot(shot.with_name("start.png"))
    jump()
