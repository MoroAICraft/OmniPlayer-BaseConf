"""Verify the BaseConf inputs and installable files against SHA256.json."""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent


def check(folder, expected, label):
    if not folder.is_dir() or folder.is_symlink() or folder.is_junction():
        raise SystemExit(f"Missing or linked directory: {folder}")
    found = set()
    for path in folder.rglob("*"):
        if path.is_symlink() or path.is_junction():
            raise SystemExit(f"Linked entry: {path}")
        if path.is_dir():
            continue
        name = path.relative_to(folder).as_posix()
        if name not in expected:
            raise SystemExit(f"Unexpected {label} file: {name}")
        if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != expected[name]:
            raise SystemExit(f"SHA-256 mismatch: {path}")
        found.add(name)
    missing = set(expected) - found
    if missing:
        raise SystemExit(f"Missing {label} file: {min(missing)}")
    print(f"{label}: {len(found)} OK")


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: python -B verify.py build")
    build = Path(sys.argv[1])
    if not build.is_absolute():
        build = ROOT / build
    manifest = json.loads((ROOT / "SHA256.json").read_text(encoding="utf-8"))
    check(ROOT / "source", manifest["inputs"], "source")
    check(ROOT / "NOTICES", manifest["notices"], "notices")
    check(build / "bin", manifest["outputs"], "bin")
    metadata = build / "BUILD.json"
    if (metadata.is_symlink() or not metadata.is_file() or
            hashlib.sha256(metadata.read_bytes()).hexdigest() != manifest["build_json"]):
        raise SystemExit("Incorrect or missing BUILD.json")
    print("BUILD.json: OK")
    print(f"OmniPlayer BaseConf {manifest['version']} verified")


if __name__ == "__main__":
    main()
