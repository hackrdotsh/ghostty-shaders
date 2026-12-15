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


rows, columns, _, _ = struct.unpack("HHHH", fcntl.ioctl(sys.stdout.fileno(), termios.TIOCGWINSZ, bytes(8)))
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

sys.stdout.write("\r\n".join(lines))
sys.stdout.flush()
time.sleep(0.8)
sys.stdout.write("\033[19;4H")
sys.stdout.flush()
time.sleep(0.04)
sys.stdout.write("\033[12;48H")
sys.stdout.flush()
time.sleep(float(os.environ["TRAIL_DELAY"]))
subprocess.run(
    [os.environ["MAGICK_BIN"], "import", "-window", "root", os.environ["SHOT"]],
    check=True,
    timeout=15,
)
