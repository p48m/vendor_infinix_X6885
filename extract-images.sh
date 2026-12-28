#!/usr/bin/env bash
# Extract raw EROFS vendor/odm/dlkm images from stock XOS 155SP15 sparse super.img
# Zero external tools required (pure Python 3 sparse + LP v10.2 reader).
# Usage:
#   ./extract-images.sh /path/to/super.img
#   ./extract-images.sh --verify
set -euo pipefail

VENDOR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$VENDOR_DIR/images"

if [ "${1:-}" = "--verify" ]; then
  (cd "$VENDOR_DIR" && grep -v '^#' SHA256SUMS.txt | grep 'images/' | sha256sum -c -)
  exit 0
fi

if [ $# -lt 1 ]; then
  echo "Usage: $0 /path/to/stock_155SP15_super.img | --verify" >&2
  exit 1
fi

SUPER_IMG="$1"
mkdir -p "$OUT_DIR"

python3 - "$SUPER_IMG" "$OUT_DIR" << 'PY'
import hashlib, struct, sys
from pathlib import Path

super_path = Path(sys.argv[1])
out_dir = Path(sys.argv[2])
targets = ["odm_a", "odm_dlkm_a", "system_dlkm_a", "vendor_a", "vendor_dlkm_a"]
BUF = 8 * 1024 * 1024

with open(super_path, "rb") as f:
    magic, maj, minv, hdr_sz, chk_hdr_sz, blk_sz, total_blks, total_chunks, _ = struct.unpack("<IHHHHIIII", f.read(28))
    assert magic == 0xED26FF3A and maj == 1, f"Not an Android sparse image: {hex(magic)}"
    f.seek(hdr_sz)
    chunks = []
    cur = 0
    for _ in range(total_chunks):
        ctype, _, cblks, _ = struct.unpack("<HHII", f.read(12))
        if chk_hdr_sz > 12:
            f.seek(chk_hdr_sz - 12, 1)
        dp = f.tell()
        ln = cblks * blk_sz
        if ctype == 0xCAC1:
            chunks.append((cur, cur + ln, "RAW", dp, b""))
            f.seek(ln, 1)
        elif ctype == 0xCAC2:
            chunks.append((cur, cur + ln, "FILL", dp, f.read(4)))
        elif ctype == 0xCAC3:
            chunks.append((cur, cur + ln, "SKIP", dp, b""))
        else:
            raise ValueError(f"Unknown sparse chunk {hex(ctype)}")
        cur += ln

    def rv(start, length):
        out = bytearray()
        c, rem = start, length
        for vs, ve, ct, fo, fv in chunks:
            if ve <= c:
                continue
            if vs >= c + rem:
                break
            n = min(ve, c + rem) - c
            if ct == "RAW":
                f.seek(fo + (c - vs))
                out.extend(f.read(n))
            elif ct == "FILL":
                out.extend((fv * ((n + 3) // 4))[:n])
            else:
                out.extend(b"\x00" * n)
            c += n
            rem -= n
        return bytes(out)

    hdr = rv(12288, 256)
    assert hdr[:4] == b"0PLA", "Invalid LP metadata header"
    _, _, hsz = struct.unpack_from("<HHI", hdr, 4)
    tsz = struct.unpack_from("<I", hdr, 44)[0]
    tables = rv(12288 + hsz, tsz)
    p_off, p_num, p_esz = struct.unpack_from("<III", hdr, 80)
    e_off, e_num, e_esz = struct.unpack_from("<III", hdr, 92)

    found = {}
    for i in range(p_num):
        po = p_off + i * p_esz
        pn = tables[po:po + 36].split(b"\x00", 1)[0].decode()
        if pn in targets:
            _, fe, ne, _ = struct.unpack_from("<IIII", tables, po + 36)
            assert ne == 1, f"Expected single extent for {pn}, got {ne}"
            eo = e_off + fe * e_esz
            ns, _, td, _ = struct.unpack_from("<QIQI", tables, eo)
            sb = rv(td * 512 + 1024, 64)
            assert struct.unpack_from("<I", sb, 0)[0] == 0xE0F5E1E2, f"{pn} is not EROFS"
            esz = struct.unpack_from("<I", sb, 36)[0] * 4096
            found[pn] = (td * 512, esz)

    for pn in targets:
        start, esz = found[pn]
        dst = out_dir / f"{pn}.img"
        h = hashlib.sha256()
        with open(dst, "wb") as out:
            c, rem = start, esz
            for vs, ve, ct, fo, fv in chunks:
                if ve <= c:
                    continue
                if vs >= c + rem:
                    break
                n = min(ve, c + rem) - c
                if ct == "RAW":
                    f.seek(fo + (c - vs))
                    left = n
                    while left > 0:
                        b = f.read(min(BUF, left))
                        out.write(b)
                        h.update(b)
                        left -= len(b)
                elif ct == "FILL":
                    fb = fv * (BUF // 4)
                    left = n
                    while left > 0:
                        tk = min(BUF, left)
                        b = fb[:tk]
                        out.write(b)
                        h.update(b)
                        left -= tk
                else:
                    zb = b"\x00" * BUF
                    left = n
                    while left > 0:
                        tk = min(BUF, left)
                        b = zb[:tk]
                        out.write(b)
                        h.update(b)
                        left -= tk
                c += n
                rem -= n
        print(f"EXTRACTED {dst.name:18s} {esz:12,d} B  sha256={h.hexdigest()}")
PY

echo "Verifying against SHA256SUMS.txt..."
(cd "$VENDOR_DIR" && grep -v '^#' SHA256SUMS.txt | grep 'images/' | sha256sum -c -)
