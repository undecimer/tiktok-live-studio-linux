#!/usr/bin/env python3
"""Extract the largest embedded PNG icon from a Windows PE executable (.exe).

Zero external dependencies: parses the PE .rsrc RT_ICON entries directly and
writes the largest valid PNG payload (typically 256x256) to the output path.
"""

import struct
import sys
from pathlib import Path

PNG_SIG = b"\x89PNG\r\n\x1a\n"


def extract_largest_png(exe_path: Path) -> bytes | None:
    data = exe_path.read_bytes()
    if len(data) < 64 or data[:2] != b"MZ":
        return None
    pe_off = struct.unpack_from("<I", data, 60)[0]
    if pe_off + 24 > len(data) or data[pe_off : pe_off + 4] != b"PE\x00\x00":
        return None

    num_sections = struct.unpack_from("<H", data, pe_off + 6)[0]
    opt_size = struct.unpack_from("<H", data, pe_off + 20)[0]
    sec_off = pe_off + 24 + opt_size

    rsrc_va = rsrc_raw = rsrc_size = 0
    for i in range(num_sections):
        off = sec_off + i * 40
        if off + 40 > len(data):
            break
        name = data[off : off + 8].rstrip(b"\x00")
        vsize, va, raw_size, raw_ptr = struct.unpack_from("<IIII", data, off + 8)
        if name == b".rsrc":
            rsrc_va, rsrc_raw, rsrc_size = va, raw_ptr, raw_size or vsize
            break

    if not rsrc_raw or rsrc_raw >= len(data):
        return None

    best_png: bytes | None = None
    best_area = -1

    def walk(dir_off: int, depth: int = 0) -> None:
        nonlocal best_png, best_area
        if depth > 4 or dir_off + 16 > len(data):
            return
        n_named, n_id = struct.unpack_from("<HH", data, dir_off + 12)
        total = n_named + n_id
        for idx in range(total):
            ent = dir_off + 16 + idx * 8
            if ent + 8 > len(data):
                break
            name_or_id, offset_to_data = struct.unpack_from("<II", data, ent)
            # At root level, only descend into RT_ICON (3)
            if depth == 0 and name_or_id != 3:
                continue
            if offset_to_data & 0x80000000:
                walk(rsrc_raw + (offset_to_data & 0x7FFFFFFF), depth + 1)
            else:
                de = rsrc_raw + offset_to_data
                if de + 16 > len(data):
                    continue
                data_rva, size = struct.unpack_from("<II", data, de)
                file_off = rsrc_raw + (data_rva - rsrc_va)
                if 0 <= file_off and file_off + size <= len(data) and size >= 24:
                    blob = data[file_off : file_off + size]
                    if blob[:8] == PNG_SIG:
                        w, h = struct.unpack_from(">II", blob, 16)
                        area = w * h
                        if area > best_area or (area == best_area and best_png and len(blob) > len(best_png)):
                            best_area = area
                            best_png = blob

    walk(rsrc_raw, 0)
    return best_png


def main() -> None:
    if len(sys.argv) != 3:
        sys.stderr.write("usage: extract-exe-icon.py <input.exe> <output.png>\n")
        raise SystemExit(2)
    src = Path(sys.argv[1])
    dst = Path(sys.argv[2])
    if not src.is_file():
        raise SystemExit(1)
    png = extract_largest_png(src)
    if not png:
        raise SystemExit(1)
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(png)


if __name__ == "__main__":
    main()
