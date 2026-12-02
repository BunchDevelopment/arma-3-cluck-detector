"""Print filenames stored in an Arma PBO header."""

import struct
import sys


def read_cstr(handle):
    buf = bytearray()
    while True:
        byte = handle.read(1)
        if byte in (b"", b"\x00"):
            return buf.decode("latin1")
        buf.append(byte[0])


def list_pbo(path):
    props = {}
    names = []
    with open(path, "rb") as handle:
        read_cstr(handle)
        method = struct.unpack("<5I", handle.read(20))[0]
        if method != 0x56657273:
            raise SystemExit(f"{path} is not a Vers PBO (method {method:#x})")
        while True:
            key = read_cstr(handle)
            if key == "":
                break
            value = read_cstr(handle)
            props[key] = value
        while True:
            name = read_cstr(handle)
            raw = handle.read(20)
            if len(raw) < 20:
                break
            if name == "":
                break
            names.append(name)
    return props, names


if __name__ == "__main__":
    props, names = list_pbo(sys.argv[1])
    print("PROPS", props)
    needle = sys.argv[2].lower() if len(sys.argv) > 2 else ""
    for name in names:
        if needle in name.lower():
            print(name)
