import os
import subprocess
import sys
import tempfile
from pathlib import Path


screenshots = Path(sys.argv[1])
real_xvfb = os.environ["XVFB_BIN"]
with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    pid_file = root / "xvfb.pid"
    xvfb_wrapper = root / "Xvfb"
    xvfb_wrapper.write_text(
        f"#!{sys.executable}\n"
        "import os, sys\n"
        "from pathlib import Path\n"
        "Path(os.environ['XVFB_PID']).write_text(str(os.getpid()))\n"
        "os.execv(os.environ['REAL_XVFB'], [os.environ['REAL_XVFB'], *sys.argv[1:]])\n"
    )
    xvfb_wrapper.chmod(0o755)
    fake_ghostty = root / "ghostty"
    fake_ghostty.write_text(f"#!{sys.executable}\nraise SystemExit(1)\n")
    fake_ghostty.chmod(0o755)
    env = os.environ | {
        "REAL_XVFB": real_xvfb,
        "XVFB_BIN": str(xvfb_wrapper),
        "XVFB_PID": str(pid_file),
        "GHOSTTY_BIN": str(fake_ghostty),
    }

    invalid = subprocess.run(
        [
            sys.executable,
            str(screenshots),
            "--output",
            str(root / "invalid"),
            "not-a-shader",
        ],
        env=env,
        capture_output=True,
        text=True,
    )
    assert invalid.returncode != 0 and "not-a-shader" in invalid.stderr
    assert not pid_file.exists(), "invalid input started Xvfb"

    failed_capture = subprocess.run(
        [
            sys.executable,
            str(screenshots),
            "--output",
            str(root / "failed"),
            "bettercrt",
        ],
        env=env,
        capture_output=True,
        text=True,
    )
    assert failed_capture.returncode != 0
    assert "exited 1" in failed_capture.stderr
    pid = int(pid_file.read_text())
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        pass
    else:
        raise AssertionError(f"Xvfb process {pid} survived a failed capture")

print("screenshot validation and Xvfb cleanup tests passed")
