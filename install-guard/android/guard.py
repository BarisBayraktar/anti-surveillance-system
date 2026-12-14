#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Install guard for Android, run from a computer over ADB. No root needed.

    guard.py --scan                 report installed apps from surveillance
                                    vendors and UAD-listed bloat
    guard.py --watch [--interval N] keep running; when a new app from a vendor
                                    or the UAD list appears, warn and offer to
                                    uninstall it (default: keep it)
    guard.py --check PKG...         look packages up without a phone

Android doesn't let a non-root tool stop an install, so --watch reacts right
after it: "Uninstall" runs `pm uninstall --user 0`, which removes a store app
for this user (reinstall it from the store) and hides a preinstalled one
(bring it back with `adb shell cmd package install-existing PKG`).

Data: vendors[].android_ids in catalog/alternatives.json, and
os/android/uad-packages.tsv (Universal Android Debloater, GPL-3.0).
Prereqs: USB or wireless debugging on, `adb devices` shows the phone.
"""
import json
import os
import shutil
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
CATALOG = ROOT / "catalog" / "alternatives.json"
UAD = ROOT / "os" / "android" / "uad-packages.tsv"
STATE = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local" / "state")) / "anti-surveillance" / "android"
LOG = STATE / "guard.log"


def load():
    cat = json.loads(CATALOG.read_text())
    vendors = {p: v for v in cat["vendors"] for p in v.get("android_ids", [])}
    uad = {}
    if UAD.exists():
        for line in UAD.read_text().splitlines():
            if line and not line.startswith("#"):
                pkg, lst, removal, desc = (line.split("\t") + ["", "", ""])[:4]
                uad[pkg] = (lst, removal, desc)
    return cat, vendors, uad


def adb(*args, check=True):
    r = subprocess.run(["adb", *args], capture_output=True, text=True)
    if check and r.returncode != 0:
        raise SystemExit(f"adb {' '.join(args)} failed: {r.stderr.strip() or r.stdout.strip()}")
    return r.stdout.replace("\r", "")


def installed():
    """Installed packages for user 0 (enabled and disabled)."""
    out = adb("shell", "pm", "list", "packages", "--user", "0")
    return {ln[len("package:"):].strip() for ln in out.splitlines() if ln.startswith("package:")}


def describe(pkg, cat, vendors, uad):
    """Warning text for pkg, or None when it isn't listed."""
    v, u = vendors.get(pkg), uad.get(pkg)
    if not v and not u:
        return None
    g = cat["guard"]
    lines = [f"{pkg}" + (f"  ({v['name']})" if v else "")]
    if v:
        lines += [f"  ⚠ {g['flags'][f]}" for f in v.get("flags", [])]
    if u:
        lst, removal, desc = u
        lines.append(f"  UAD: {removal} to remove ({lst}){': ' + desc if desc else ''}")
    if v:
        cats = {c["id"]: c for c in cat["categories"]}
        sug = v.get("suggest", [])
        for cid in v["categories"]:
            alts = sorted(cats[cid]["alternatives"],
                          key=lambda a: sug.index(a["name"]) if a["name"] in sug else len(sug))
            lines.append(f"  {cats[cid]['name']}: " + ", ".join(
                f"{a['name']} ({a['class']})" for a in alts[:3]))
    return "\n".join(lines)


def log(line):
    try:
        STATE.mkdir(parents=True, exist_ok=True)
        with LOG.open("a") as f:
            f.write(f"{datetime.now().isoformat(timespec='seconds')} {line}\n")
    except OSError:
        pass


def ask(text):
    """True = uninstall, False = keep, None = could not ask."""
    try:
        # separate handles: text mode "r+" needs a seekable file, a tty isn't
        with open("/dev/tty", "w") as out, open("/dev/tty") as inp:
            out.write("\n" + text + "\n\nUninstall it? [y/N] ")
            out.flush()
            return inp.readline().strip().lower() in ("y", "yes")
    except OSError:
        pass
    if not (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")):
        return None
    for cmd in ([["zenity", "--question", "--no-markup", "--title", "Android install warning", "--width", "520",
                  "--text", text, "--ok-label", "Uninstall", "--cancel-label", "Keep"]]
                if shutil.which("zenity") else []) + \
               ([["kdialog", "--title", "Android install warning", "--warningyesno", text,
                  "--yes-label", "Uninstall", "--no-label", "Keep"]]
                if shutil.which("kdialog") else []):
        r = subprocess.run(cmd, capture_output=True, text=True)
        err = r.stderr.lower()
        if "display" in err or "authorization" in err or r.returncode not in (0, 1):
            continue  # dialog could not open: try the next one, else "could not ask"
        return r.returncode == 0
    return None


def header(cat):
    g = cat["guard"]
    return g["forceful_message"] if g.get("style") == "forceful" else g["factual_message"]


def scan(cat, vendors, uad):
    pkgs = installed()
    hits = sorted(p for p in pkgs if p in vendors)
    bloat = {}
    for p in sorted(pkgs):
        if p in uad and p not in vendors:
            bloat.setdefault(uad[p][1], []).append(p)
    if hits:
        print(f"Apps from surveillance vendors ({len(hits)}):\n")
        for p in hits:
            print(describe(p, cat, vendors, uad) + "\n")
    # Expert/Unsafe are core parts of the system: counted, not listed.
    for tier in ("Recommended", "Advanced"):
        if tier in bloat:
            print(f"UAD {tier} ({len(bloat[tier])}):")
            for p in bloat[tier]:
                print(f"  {p:55} {uad[p][2][:70]}")
            print()
    core = sum(len(bloat.get(t, [])) for t in ("Expert", "Unsafe"))
    print(f"{len(pkgs)} packages installed, {len(hits)} from listed vendors, "
          f"{sum(map(len, bloat.values()))} on the UAD list ({core} Expert/Unsafe not shown: "
          "leave those alone).")
    print("Disable preinstalled Recommended bloat: os/android/harden.sh --dry-run, then without.")


def watch(cat, vendors, uad, interval):
    adb("wait-for-device")
    seen = installed()
    print(f"Watching {len(seen)} installed packages every {interval}s. Ctrl+C to stop.")
    while True:
        time.sleep(interval)
        try:
            now = installed()
        except SystemExit:
            print("phone disconnected, waiting...")
            adb("wait-for-device", check=False)
            continue
        for pkg in sorted(now - seen):
            text = describe(pkg, cat, vendors, uad)
            if not text:
                log(f"new      {pkg}")
                continue
            answer = ask(header(cat) + "\n\n" + text)
            if answer:
                out = adb("shell", "pm", "uninstall", "--user", "0", pkg, check=False)
                ok = "Success" in out
                print(f"{'uninstalled' if ok else 'could not uninstall'} {pkg}")
                log(f"{'removed ' if ok else 'failed  '} {pkg}")
            else:
                log(f"{'kept    ' if answer is False else 'kept (no way to ask)'} {pkg}")
        seen = now


def main():
    args = sys.argv[1:]
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    cat, vendors, uad = load()
    if args[0] == "--check":
        found = 0
        for pkg in args[1:]:
            text = describe(pkg, cat, vendors, uad)
            print(text if text else f"{pkg}  not listed")
            found += bool(text)
        return 1 if found else 0
    if shutil.which("adb") is None:
        raise SystemExit("adb not found: install Android platform-tools")
    if adb("get-state", check=False).strip() != "device":
        raise SystemExit("no device: check 'adb devices'")
    if args[0] == "--scan":
        scan(cat, vendors, uad)
    elif args[0] == "--watch":
        interval = int(args[args.index("--interval") + 1]) if "--interval" in args else 10
        try:
            watch(cat, vendors, uad, interval)
        except KeyboardInterrupt:
            print()
    else:
        print(__doc__, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
