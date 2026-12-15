#!/usr/bin/env -S uv run --script

import shutil
import subprocess
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent
PRESET = "windows"
EXECUTABLE = PROJECT_ROOT / "build_windows" / "main.exe"

REQUIRED_TOOLS = ["cmake", "ninja", "clang", "clang++", "gfortran", "ccache"]

def run(command):
    """Execute a command and stop if it fails."""
    print(f"\n$ {' '.join(map(str, command))}\n")
    subprocess.run([str(arg) for arg in command], cwd=PROJECT_ROOT, check=True)


def check_tools():
    missing = []
    for t in REQUIRED_TOOLS:
        if shutil.which(t) is None:
            missing.append(t)
    if missing:
        raise RuntimeError(f"Required tool(s) not found: {', '.join(missing)}")


def main():
    print("<< CHECKING REQUIRED TOOLS >>")
    check_tools()

    print("\n<< CONFIGURING >>")
    run(["cmake", "--preset", PRESET])

    print("\n<< BUILDING >>")
    run(["cmake", "--build", "--preset", PRESET])

    print("\n<< RUNNING PROGRAM >>")
    if not EXECUTABLE.exists():
        raise FileNotFoundError(EXECUTABLE)
    run([EXECUTABLE])


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n<< INTERRUPTED >>")
        sys.exit(130)
    except subprocess.CalledProcessError as e:
        print(f"\n<< COMMAND FAILED (exit code {e.returncode}) >>")
        sys.exit(e.returncode)
    except (RuntimeError, FileNotFoundError) as e:
        print(f"\n<< ERROR: {e} >>")
        sys.exit(1)