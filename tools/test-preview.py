import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


preview, catalog_path = map(Path, sys.argv[1:])
shader_dir = Path(os.environ["SHADER_DIR"])
names = sorted(json.loads(catalog_path.read_text())["shaders"])

with tempfile.TemporaryDirectory() as temporary:
    root = Path(temporary)
    work = root / "work"
    fake_bin = root / "bin"
    work.mkdir()
    fake_bin.mkdir()
    relative_file = work / "work in progress.glsl"
    absolute_file = root / "example.glsl"
    relative_file.write_text("relative")
    absolute_file.write_text("absolute")
    argv_log = root / "argv.json"
    fake_ghostty = fake_bin / "ghostty"
    fake_ghostty.write_text(
        f"#!{sys.executable}\n"
        "import json, os, sys\n"
        "from pathlib import Path\n"
        "Path(os.environ['GHOSTTY_LOG']).write_text(json.dumps(sys.argv[1:]))\n"
    )
    fake_ghostty.chmod(0o755)
    env = os.environ | {
        "GHOSTTY_LOG": str(argv_log),
        "PATH": f"{fake_bin}:{os.environ['PATH']}",
    }

    def run(*args):
        return subprocess.run(
            [sys.executable, str(preview), *args],
            cwd=work,
            env=env,
            capture_output=True,
            text=True,
        )

    help_result = run("--help")
    assert help_result.returncode == 0
    assert all(
        word in help_result.stdout.lower() for word in ("original", "path", "order")
    )
    assert not argv_log.exists()

    list_result = run("--list")
    assert list_result.returncode == 0
    assert list_result.stdout.splitlines() == names
    assert not argv_log.exists()

    launch = run("survey.glsl", "./work in progress.glsl", str(absolute_file), "survey")
    assert launch.returncode == 0, launch.stderr
    expected = [
        "--gtk-single-instance=false",
        "--custom-shader=",
        f"--custom-shader={shader_dir / 'survey.glsl'}",
        f"--custom-shader={relative_file.resolve()}",
        f"--custom-shader={absolute_file.resolve()}",
        f"--custom-shader={shader_dir / 'survey.glsl'}",
    ]
    assert json.loads(argv_log.read_text()) == expected

    argv_log.unlink()
    empty = run()
    assert empty.returncode == 0, empty.stderr
    assert json.loads(argv_log.read_text()) == [
        "--gtk-single-instance=false",
        "--custom-shader=",
    ]

    argv_log.unlink()
    invalid = run("survey", "not-a-shader")
    assert invalid.returncode != 0
    assert "not-a-shader" in invalid.stderr
    assert not argv_log.exists()

    invalid_path = run("./missing shader.glsl")
    assert invalid_path.returncode != 0
    assert "readable file" in invalid_path.stderr
    assert not argv_log.exists()

print("preview CLI tests passed")
