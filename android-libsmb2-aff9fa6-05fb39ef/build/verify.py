#!/usr/bin/env python3
# SPDX-License-Identifier: LGPL-2.1-or-later
"""Read-only verification of the four Nsuve Android libsmb2 libraries."""
import argparse
import hashlib
import pathlib
import struct
import sys

def verify(kind, directory):
    records = pathlib.Path(__file__).resolve().parents[1] / "records"
    manifest = "libraries.sha256" if kind == "shipped" else "without-build-id.sha256"
    errors = 0
    for row in (records / manifest).read_text().splitlines():
        expected, relative = row.split()
        data = (directory / relative).read_bytes()
        # Keep every byte, including the ELF note headers. Only its 20-byte descriptor varies.
        if kind == "rebuilt":
            note = struct.pack("<III", 4, 20, 3) + b"GNU\0"
            pos = data.index(note) + len(note)
            if data.count(note) != 1 or pos != (736 if data[4] == 2 else 508):
                raise ValueError(f"unexpected ELF build ID layout in {relative}")
            data = data[:pos] + bytes(20) + data[pos + 20:]
        ok = hashlib.sha256(data).hexdigest() == expected
        print(relative, "OK" if ok else "FAILED")
        errors += not ok
    return errors

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("shipped", "rebuilt"))
    parser.add_argument("directory", type=pathlib.Path)
    options = parser.parse_args()
    sys.exit(verify(options.kind, options.directory))
