import argparse
import json
import os
import re
import select
import shutil
import subprocess as sp
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path


RESOLUTION = "1100x660"
THEMES = {"dark": "Adventure", "light": "Tomorrow"}
CURSOR_DELAYS = {
    "cursor_liftoff": "0.12",
    "cursor_zipper": "0.11",
    "cursor_pawprints": "0.13",
    "cursor_score": "0.13",
    "cursor_sakura": "0.17",
    "cursor_santa": "0.29",
}


def environment(tmp, display):
    home = tmp / "home"
    runtime = tmp / "runtime"
    config = tmp / "config"
    cache = tmp / "cache"
    data = tmp / "data"
    for path in (home, runtime, config, cache, data):
        path.mkdir()
    runtime.chmod(0o700)
    return {
        "PATH": os.environ["PATH"],
        "HOME": str(home),
        "XDG_RUNTIME_DIR": str(runtime),
        "XDG_CONFIG_HOME": str(config),
        "XDG_CACHE_HOME": str(cache),
        "XDG_DATA_HOME": str(data),
        "DBUS_SESSION_BUS_ADDRESS": f"unix:path={runtime}/no-session-bus",
        "DISPLAY": f":{display}",
        "GDK_BACKEND": "x11",
        "GTK_A11Y": "none",
        "LIBGL_ALWAYS_SOFTWARE": "1",
        "MESA_LOADER_DRIVER_OVERRIDE": "llvmpipe",
        "LIBGL_DRIVERS_PATH": os.environ["LIBGL_DRIVERS_PATH"],
        "EGL_PLATFORM": "x11",
        "__EGL_VENDOR_LIBRARY_DIRS": os.environ["EGL_VENDOR_DIR"],
        "FONTCONFIG_FILE": os.environ["FONTCONFIG_FILE"],
        "FONTCONFIG_PATH": os.environ["FONTCONFIG_PATH"],
        "LC_ALL": "C.UTF-8",
        "TERM": "xterm-256color",
        "SHOT": "",
        "TRAIL_DELAY": "",
        "MAGICK_BIN": os.environ["MAGICK_BIN"],
    }


def start_xvfb():
    server = sp.Popen(
        [
            os.environ["XVFB_BIN"],
            "-displayfd",
            "1",
            "-screen",
            "0",
            f"{RESOLUTION}x24",
            "-nolisten",
            "tcp",
        ],
        stdout=sp.PIPE,
        stderr=sp.PIPE,
        text=True,
    )
    try:
        readable, _, _ = select.select([server.stdout], [], [], 10)
        display = server.stdout.readline().strip() if readable else ""
        if not display.isdigit() or server.poll() is not None:
            detail = (
                server.stderr.read()
                if server.poll() is not None
                else "startup timed out"
            )
            raise RuntimeError(f"Xvfb failed to start: {detail}")
        return server, display
    except Exception:
        if server.poll() is None:
            server.terminate()
        try:
            server.wait(timeout=5)
        except sp.TimeoutExpired:
            server.kill()
            server.wait()
        raise


def stop_xvfb(server):
    if server.poll() is None:
        try:
            server.terminate()
        except ProcessLookupError:
            pass
    try:
        server.wait(timeout=5)
    except sp.TimeoutExpired:
        server.kill()
        server.wait()


def render(recipe, names, animated, shader_dir, output):
    output.mkdir(parents=True, exist_ok=True)
    shader_paths = [shader_dir / f"{name}.glsl" for name in names]
    delay = next(
        (CURSOR_DELAYS[name] for name in names if name in CURSOR_DELAYS), "0.045"
    )

    with tempfile.TemporaryDirectory(prefix="ghostty-capture-") as directory:
        tmp = Path(directory)
        server, display = start_xvfb()
        try:
            env = environment(tmp, display)
            env["CAPTURE_MODE"] = (
                "video" if animated else "original" if not names else "still"
            )
            env["RESOLUTION"] = RESOLUTION
            for output_theme, theme in THEMES.items():
                shot = tmp / f"{output_theme}.png"
                env["SHOT"] = str(shot)
                env["SIZE_FILE"] = str(tmp / f"{output_theme}.size")
                env["TRAIL_DELAY"] = delay
                command = [
                    os.environ["GHOSTTY_BIN"],
                    "--config-default-files=false",
                    "--gtk-single-instance=false",
                    "--window-decoration=false",
                    # Xvfb caps 65 columns at 1100px: 64 × 17px plus 6px on each side.
                    "--window-width=65",
                    "--window-height=20",
                    "--window-padding-x=0",
                    "--window-padding-balance=true",
                    "--window-padding-y=0",
                    "--scrollbar=never",
                    "--window-show-tab-bar=false",
                    "--cursor-style=block",
                    "--cursor-style-blink=false",
                    "--custom-shader-animation=always",
                    "--font-family=FantasqueSansM Nerd Font Mono",
                    "--font-size=24",
                    "--adjust-cell-height=-1",
                    f"--theme={theme}",
                    *(f"--custom-shader={path}" for path in shader_paths),
                    "-e",
                    sys.executable,
                    os.environ["CAPTURE_SCRIPT"],
                ]
                result = sp.run(
                    command, env=env, capture_output=True, text=True, timeout=45
                )
                log = result.stderr
                if result.returncode:
                    raise RuntimeError(
                        f"{recipe} ({theme}) exited {result.returncode}:\n{log[-4000:]}"
                    )
                dimensions = Path(env["SIZE_FILE"]).read_text()
                if dimensions != "64x20":
                    raise RuntimeError(
                        f"{recipe} ({theme}) got a {dimensions} terminal grid, expected 64x20"
                    )
                if "EGL vendor=Mesa Project" not in log or "loaded OpenGL" not in log:
                    raise RuntimeError(
                        f"{recipe} ({theme}) did not use Mesa OpenGL:\n{log[-4000:]}"
                    )
                if "font regular: FantasqueSansM Nerd Font Mono Regular" not in log:
                    raise RuntimeError(
                        f"{recipe} ({theme}) did not select the bundled font:\n{log[-4000:]}"
                    )
                if log.count("loaded custom shader path=") != len(shader_paths):
                    raise RuntimeError(
                        f"{recipe} ({theme}) loaded an unexpected shader set:\n{log[-4000:]}"
                    )
                if any(
                    f"loaded custom shader path={path}" not in log
                    for path in shader_paths
                ):
                    raise RuntimeError(
                        f"{recipe} ({theme}) did not load the requested shaders:\n{log[-4000:]}"
                    )
                errors = [
                    line
                    for line in log.splitlines()
                    if re.match(r"error\((?:shadertoy|opengl|renderer)[^)]*\):", line)
                    and "warning:" not in line
                ]
                if errors:
                    raise RuntimeError(
                        f"{recipe} ({theme}) reported a renderer or shader error:\n"
                        + "\n".join(errors)
                    )

                identify = sp.check_output(
                    [
                        os.environ["MAGICK_BIN"],
                        "identify",
                        "-format",
                        "%wx%h %k",
                        str(shot),
                    ],
                    text=True,
                )
                dimensions, colors = identify.split()
                if dimensions != RESOLUTION or int(colors) < 4:
                    raise RuntimeError(
                        f"{recipe} ({theme}) invalid or blank capture: {identify}\n{log[-4000:]}"
                    )
                target = output / output_theme / f"{recipe}.png"
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(shot, target)
                if animated:
                    shutil.copyfile(
                        shot.with_suffix(".mp4"), target.with_suffix(".mp4")
                    )
                elif not names:
                    shutil.copyfile(
                        tmp / "start.png", target.with_name("original-start.png")
                    )
        finally:
            stop_xvfb(server)
    print(recipe, flush=True)


def main():
    parser = argparse.ArgumentParser(
        description="Capture dark and light PNGs and MP4 loops for animated Ghostty shaders."
    )
    parser.add_argument(
        "recipes", nargs="*", help="shader IDs or ordered + joined stack IDs"
    )
    parser.add_argument(
        "-j",
        dest="jobs",
        type=int,
        default=3,
        help="parallel private Xvfb displays (default: 3)",
    )
    parser.add_argument(
        "--output", default="./gallery", help="output directory (default: ./gallery)"
    )
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("-j must be at least 1")

    catalog = json.loads(Path(os.environ["CATALOG_FILE"]).read_text())
    shader_metadata = catalog["shaders"]
    stacks = {
        "+".join(stack["shaders"]): stack["shaders"] for stack in catalog["stacks"]
    }
    all_ids = ["original", *shader_metadata, *stacks]
    requested = list(dict.fromkeys(args.recipes or all_ids))
    shaders = {}
    for recipe in requested:
        if recipe == "original":
            shaders[recipe] = []
        elif recipe in shader_metadata:
            shaders[recipe] = [recipe]
        elif recipe in stacks:
            shaders[recipe] = stacks[recipe]
        else:
            parser.error(f"unknown shader or stack ID: {recipe}")

    shader_dir = Path(os.environ["SHADER_DIR"])
    for recipe, names in shaders.items():
        missing = [
            name for name in names if not (shader_dir / f"{name}.glsl").is_file()
        ]
        if missing:
            parser.error(
                f"{recipe} is missing packaged shader files: {', '.join(missing)}"
            )

    output = Path(args.output).expanduser().resolve()
    errors = []
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = []
        for recipe, names in shaders.items():
            animated = any(shader_metadata[name]["animated"] for name in names)
            jobs.append(
                pool.submit(render, recipe, names, animated, shader_dir, output)
            )
        for job in as_completed(jobs):
            try:
                job.result()
            except Exception as error:
                errors.append(str(error))
    if errors:
        raise SystemExit("\n".join(errors))


if __name__ == "__main__":
    main()
