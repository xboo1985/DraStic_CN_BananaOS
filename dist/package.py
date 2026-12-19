#!/usr/bin/env python3
"""Build the portable DraStic CJK install package.

  python3 dist/package.py

Reads build/drastic.cjk, assembles dist/packet/, writes
dist/drastic-cjk-bananaos-v1.0.zip with Unix permission bits preserved.
"""
import hashlib
import os
import shutil
import sys
import time
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIST = ROOT / "dist"
PKT = DIST / "packet"
SRC = ROOT / "build" / "drastic.cjk"
OUT = DIST / "drastic-cjk-bananaos-v1.0.zip"
TOP = "drastic-cjk-bananaos-v1.0"
EXPECTED = "cc3c4a447f7c956940c2ed3c8d784d9c"


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main():
    if not SRC.exists():
        sys.exit("error: build/drastic.cjk missing; run ./build.sh first")
    got = md5(SRC)
    if got != EXPECTED:
        sys.exit("error: build/drastic.cjk md5 %s != %s" % (got, EXPECTED))
    print("source ok: %s (%d bytes)" % (got, SRC.stat().st_size))

    PKT.mkdir(parents=True, exist_ok=True)

    # the patched binary, renamed to the name the device launches
    dst = PKT / "drastic"
    shutil.copy2(SRC, dst)

    # force LF line endings + exec bit on device-side scripts
    for name in ("install.sh", "uninstall.sh"):
        p = PKT / name
        data = p.read_bytes().replace(b"\r\n", b"\n")
        p.write_bytes(data)
        os.chmod(p, 0o755)

    # checksums over every payload file except the manifest itself
    manifest = []
    for p in sorted(PKT.iterdir()):
        if p.is_file() and p.name != "checksums.md5":
            manifest.append("%s  %s\n" % (md5(p), p.name))
    (PKT / "checksums.md5").write_text("".join(manifest), encoding="ascii")

    # zip with Unix mode bits, deterministic ordering
    now = time.localtime()
    date_time = (now.tm_year, now.tm_mon, now.tm_mday,
                 now.tm_hour, now.tm_min, now.tm_sec)
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for p in sorted(PKT.iterdir()):
            if not p.is_file():
                continue
            mode = 0o755 if p.name in ("install.sh", "uninstall.sh") else 0o644
            if p.name == "drastic":
                mode = 0o755
            info = zipfile.ZipInfo("%s/%s" % (TOP, p.name), date_time)
            info.external_attr = (mode & 0xFFFF) << 16
            info.create_system = 3  # Unix
            z.writestr(info, p.read_bytes())

    # verify what we wrote
    with zipfile.ZipFile(OUT) as z:
        names = z.namelist()
        bad = z.testzip()
        if bad:
            sys.exit("error: corrupt zip member %s" % bad)
        packed = z.read("%s/drastic" % TOP)
        if hashlib.md5(packed).hexdigest() != EXPECTED:
            sys.exit("error: packed binary md5 mismatch")

    print("\npackage -> %s (%d bytes)" % (OUT, OUT.stat().st_size))
    for name in names:
        print("  %s" % name)
    print("\nOK: md5, zip integrity and payload file all verified")


if __name__ == "__main__":
    main()
