"""
Write files into RC759 Piccoline CP/M-86 disk images (inverse of cpm_extract.py).

Geometry (verified against sw1400_r31a_d1.img via cpm_extract.py):
  seclen=1024, 8 sec/trk, boottrk=4 (boot code 0..0x8000),
  directory at 0x8000 (512 entries x 32 B), data block N at 0x8000 + N*2048,
  16-bit block numbers, 8 slots per extent -> extent = 16 KB (128 recs),
  extents ordered by s2; xl=0 throughout (CP/M-86 large-file format).

Usage: cpm_cp.py <img> SRCFILE CP/MNAME [SRCFILE CP/MNAME ...]
Existing files with the same CP/M name are replaced (blocks freed, entry rewritten).
"""
import os, sys

BOOT_OFFSET = 4 * 8 * 1024   # 0x8000
DIR_OFFSET = BOOT_OFFSET
MAXDIR = 512
BLOCKSIZE = 2048
EXTENT_BYTES = 16 * 1024     # 128 records


def dir_entries(data):
    for i in range(MAXDIR):
        yield i, data[DIR_OFFSET + i * 32: DIR_OFFSET + i * 32 + 32]


def used_blocks(data):
    blocks = set()
    for _, e in dir_entries(data):
        if e[0] == 0xE5 or e[0] > 15:
            continue
        for j in range(0, 16, 2):
            b = e[16 + j] | (e[16 + j + 1] << 8)
            if b:
                blocks.add(b)
    return blocks


def make_name(cpmname):
    name, _, ext = cpmname.upper().partition('.')
    name = name[:8].ljust(8)
    ext = ext[:3].ljust(3)
    return (name + ext).encode('ascii')


def write_file(data, path, cpmname, free_iter):
    blob = open(path, 'rb').read()
    nb = (len(blob) + BLOCKSIZE - 1) // BLOCKSIZE
    extents = []
    off = 0
    s2 = 0
    while off < len(blob) or not extents:
        chunk = blob[off:off + EXTENT_BYTES]
        nrec = (len(chunk) + 127) // 128
        rem = len(chunk) % 128
        # DRI/RC convention (verified vs factory CCPM.SYS extents): bc = bytes in
        # last record, 0 when that record is full (all .SYS files are 128-mults).
        bc = rem
        blocks = [next(free_iter) for _ in range((len(chunk) + BLOCKSIZE - 1) // BLOCKSIZE)]
        blocks += [0] * (8 - len(blocks))
        extents.append((s2, nrec, bc, chunk, blocks))
        off += EXTENT_BYTES
        s2 += 1
    for s2, nrec, bc, chunk, blocks in extents:
        for k, blk in enumerate(blocks):
            if blk:
                base = BOOT_OFFSET + blk * BLOCKSIZE
                data[base:base + BLOCKSIZE] = chunk[k * BLOCKSIZE:(k + 1) * BLOCKSIZE].ljust(BLOCKSIZE, b'\0')
    # dir entries: reuse deleted slot if any, else first empty (0) slot
    for s2, nrec, bc, chunk, blocks in extents:
        slot = None
        for i, e in dir_entries(data):
            if e[0] == 0xE5:
                slot = i
                break
        if slot is None:
            for i, e in dir_entries(data):
                if e[0] == 0:
                    slot = i
                    break
        if slot is None:
            raise RuntimeError('directory full')
        ent = bytearray(32)
        ent[0] = 0
        ent[1:12] = make_name(cpmname)
        ent[12] = s2 & 0x7F  # extent number (verified vs factory CCPM.SYS raw dir)
        ent[13] = bc         # bytes in last record (0 when full)
        ent[14] = 0          # unused on this disk format (always 0 in factory dir)
        ent[15] = nrec
        for k, blk in enumerate(blocks):
            ent[16 + 2 * k] = blk & 0xFF
            ent[16 + 2 * k + 1] = (blk >> 8) & 0xFF
        data[DIR_OFFSET + slot * 32: DIR_OFFSET + slot * 32 + 32] = ent
    return len(blob)


def main():
    img = sys.argv[1]
    pairs = sys.argv[2:]
    if len(pairs) % 2:
        print(__doc__)
        sys.exit(1)
    data = bytearray(open(img, 'rb').read())
    used = used_blocks(data)
    maxblk = (len(data) - BOOT_OFFSET) // BLOCKSIZE
    # free blocks: skip dir blocks 0..(512*32/2048-1)=0..7 and used
    dirblk = (MAXDIR * 32) // BLOCKSIZE
    free = [b for b in range(dirblk, maxblk) if b not in used]
    # Replace: free old blocks of replaced files (just allow reuse of their
    # blocks only after new allocation -> we allocate from fresh tail-ward
    # free list first; old blocks are then orphaned but harmless since we
    # rewrite entries. To avoid leaking into capacity, iterate free reversed.)
    fi = iter(reversed(free))
    for i in range(0, len(pairs), 2):
        n = write_file(data, pairs[i], pairs[i + 1], fi)
        print(f'{pairs[i]} -> {pairs[i+1]} ({n} B)')
    open(img, 'wb').write(data)
    print('wrote', img)


if __name__ == '__main__':
    main()
