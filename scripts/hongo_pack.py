#!/usr/bin/env python3
"""Inject HONGO distribution files (policies + bundled extensions) into a packaged Gecko build.
Usage: hongo_pack.py <archive> <out> <targz|zip>
"""
import json, os, shutil, sys, tarfile, tempfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def find_app_dir(base):
    names = {"firefox", "firefox.exe", "hongo", "hongo.exe"}
    for dp, _dn, fn in os.walk(base):
        if names & set(fn):
            return dp
    raise SystemExit("application directory not found in package")


def pack_extension(ext_dir, out_dir):
    with open(os.path.join(ext_dir, "manifest.json"), encoding="utf-8") as f:
        ext_id = json.load(f)["browser_specific_settings"]["gecko"]["id"]
    target = os.path.join(out_dir, ext_id + ".xpi")
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        for dp, _dn, fn in os.walk(ext_dir):
            for name in fn:
                full = os.path.join(dp, name)
                z.write(full, os.path.relpath(full, ext_dir).replace(os.sep, "/"))
    return target


def main():
    archive, out, fmt = sys.argv[1:4]
    tmp = tempfile.mkdtemp()
    if archive.endswith(".zip"):
        zipfile.ZipFile(archive).extractall(tmp)
    else:
        with tarfile.open(archive) as t:
            t.extractall(tmp)
    app = find_app_dir(tmp)
    dist = os.path.join(app, "distribution")
    ext_out = os.path.join(dist, "extensions")
    os.makedirs(ext_out, exist_ok=True)
    shutil.copy(os.path.join(ROOT, "distribution", "policies.json"), dist)
    ext_root = os.path.join(ROOT, "extensions")
    for name in sorted(os.listdir(ext_root)):
        p = os.path.join(ext_root, name)
        if os.path.isfile(os.path.join(p, "manifest.json")):
            print("bundled", pack_extension(p, ext_out))
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    if fmt == "targz":
        with tarfile.open(out, "w:gz") as t:
            for entry in sorted(os.listdir(tmp)):
                t.add(os.path.join(tmp, entry), arcname=entry)
    else:
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
            for dp, _dn, fn in os.walk(tmp):
                for name in fn:
                    full = os.path.join(dp, name)
                    z.write(full, os.path.relpath(full, tmp).replace(os.sep, "/"))
    print("wrote", out)


if __name__ == "__main__":
    main()
