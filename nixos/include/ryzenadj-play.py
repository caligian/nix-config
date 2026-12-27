#!/usr/bin/env python3
import argparse
import fcntl
import os
import signal
import subprocess
import sys
import time

LOCK = "/run/ryzen-boost.lock"
SCOPE = "systemd-run --user --scope -p AllowedCPUs=0,2,4,6,8"
SCOPE = SCOPE.split()
GAMESCOPE = "gamescope -W 1920 -H 1080 -w 1366 -h 768 -r 60 -f"
GAMESCOPE = GAMESCOPE.split()
RUN_GAME = 'gamemoderun wine "$1"; rc=$?; wineserver -w; exit $rc'


def try_lock(fd: int, mode: int) -> bool:
    try:
        fcntl.flock(fd, mode | fcntl.LOCK_NB)
        return True
    except BlockingIOError:
        return False


def main() -> None:
    parser = argparse.ArgumentParser(description="Start a game with ryzen tweaks")
    parser.add_argument("exe", nargs="?", help="Path to exe file")
    parser.add_argument(
        "--is-running", action="store_true", help="exit 0 if a game is running"
    )
    parser.add_argument(
        "--should-run", action="store_true", help="exit 0 if no game is running"
    )
    parser.add_argument("--no-gamescope", action="store_true", help="run wine directly")
    args = parser.parse_args()

    # Any uncaught error (missing lock file, missing wine) exits 1.
    fd = os.open(LOCK, os.O_RDONLY)

    if args.is_running:
        sys.exit(1 if try_lock(fd, fcntl.LOCK_SH) else 0)
    if args.should_run:
        sys.exit(0 if try_lock(fd, fcntl.LOCK_SH) else 1)
    if not args.exe:
        sys.exit("No exe given")

    for _ in range(10):
        if try_lock(fd, fcntl.LOCK_EX):
            break
        else:
            time.sleep(0.1)
    else:
        sys.exit("Another game is already running")

    os.environ.setdefault("WINEPREFIX", os.path.expanduser("~/.wine"))
    os.environ.setdefault("WINE_CPU_TOPOLOGY", "5:0,2,4,6,8")

    for sig in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP, signal.SIGQUIT):
        signal.signal(sig, lambda *_: subprocess.Popen(["wineserver", "-k"]))

    exe = os.path.abspath(args.exe)
    os.chdir(os.path.dirname(exe))
    cmd = ["sh", "-c", RUN_GAME, "sh", exe]

    if not args.no_gamescope:
        cmd = GAMESCOPE + ["--"] + cmd

    rc = subprocess.call(SCOPE + cmd)
    subprocess.call(["wineserver", "-w"])
    sys.exit(1 if rc else 0)


if __name__ == "__main__":
    main()
