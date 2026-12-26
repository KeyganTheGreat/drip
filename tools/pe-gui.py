"""Marks a Windows .exe as a GUI program (PE subsystem 2), so starting it opens no console
window. Usage: python pe-gui.py <file.exe>. Blood links every program as a console program."""
import struct
import sys

path = sys.argv[1]
with open(path, "r+b") as f:
    data = bytearray(f.read())
    if data[:2] != b"MZ":
        sys.exit(f"{path}: not a Windows program")
    pe = struct.unpack_from("<I", data, 0x3C)[0]
    if data[pe:pe + 4] != b"PE\0\0":
        sys.exit(f"{path}: no PE header")
    at = pe + 24 + 68  # optional header + offset of Subsystem (same for PE32 and PE32+)
    old = struct.unpack_from("<H", data, at)[0]
    if old not in (2, 3):
        sys.exit(f"{path}: unexpected subsystem {old}")
    struct.pack_into("<H", data, at, 2)
    f.seek(0)
    f.write(data)
print(f"{path}: subsystem {old} -> 2 (GUI)")
