import os
import sys
from pathlib import Path


def usage():
    print(
        """ghostty-shader-preview [--help | --list | shader-or-path ...]

Preview exact bundled shader names, optionally ending in .glsl, or readable
GLSL file paths. Relative paths are resolved from the current directory.
Arguments are applied in order; duplicates are preserved. With no arguments,
opens an unshaded window. The preview uses Ghostty's normal config and does not
edit it. The original, unshaded baseline is the zero-argument mode."""
    )


def fail(message):
    raise SystemExit(f"error: {message}")


def main(args):
    configured_dir = os.environ.get("SHADER_DIR")
    if not configured_dir or not Path(configured_dir).is_dir():
        fail("packaged shader directory is unavailable")
    shader_dir = Path(configured_dir).resolve()

    if args == ["--help"] or args == ["-h"]:
        usage()
        return
    if args == ["--list"]:
        for path in sorted(shader_dir.glob("*.glsl")):
            print(path.stem)
        return

    resolved = []
    for value in args:
        candidate = Path(value)
        if "/" in value or candidate.is_file():
            try:
                path = candidate.resolve(strict=True)
            except (OSError, RuntimeError):
                fail(f"shader path is not a readable file: {value}")
            if not path.is_file() or not os.access(path, os.R_OK):
                fail(f"shader path is not a readable file: {value}")
        else:
            name = value.removesuffix(".glsl")
            path = shader_dir / f"{name}.glsl"
            if not path.is_file() or not os.access(path, os.R_OK):
                fail(f"unknown shader name or unreadable path: {value}")
            path = path.resolve()
        resolved.append(str(path))

    command = [
        "ghostty",
        "--gtk-single-instance=false",
        "--custom-shader=",
        *(f"--custom-shader={path}" for path in resolved),
    ]
    os.execvp("ghostty", command)


if __name__ == "__main__":
    main(sys.argv[1:])
