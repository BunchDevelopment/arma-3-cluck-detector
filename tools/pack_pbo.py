"""Pack an addon folder into an uncompressed Arma PBO with a SHA-1 trailer."""

import hashlib
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "addons" / "cluck_detector"
DEST = ROOT / "@CluckDetector" / "addons" / "cluck_detector.pbo"
PREFIX = "cluck_detector"


def pack(source: Path, dest: Path, prefix: str) -> None:
    files = []
    for path in sorted(source.rglob("*")):
        if not path.is_file():
            continue
        name = str(path.relative_to(source)).replace("/", "\\")
        files.append((name, path.read_bytes()))

    blob = bytearray()
    blob += b"\x00sreV" + struct.pack("<4I", 0, 0, 0, 0)
    for key, value in (("prefix", prefix), ("product", "Arma 3"), ("version", "1")):
        blob += key.encode("ascii") + b"\x00" + value.encode("ascii") + b"\x00"
    blob += b"\x00"

    for name, data in files:
        blob += name.encode("ascii") + b"\x00"
        blob += struct.pack("<5I", 0, len(data), 0, 0, len(data))
    blob += b"\x00" + struct.pack("<5I", 0, 0, 0, 0, 0)

    for _, data in files:
        blob += data

    blob += b"\x00" + hashlib.sha1(blob).digest()
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(blob)
    print(f"packed {len(files)} files -> {dest} ({len(blob)} bytes)")


if __name__ == "__main__":
    pack(SOURCE, DEST, PREFIX)
