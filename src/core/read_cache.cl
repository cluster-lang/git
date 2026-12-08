// Binary Git staging area (.git/index DIRC v2) reader & writer

import "std/fs"
import "strbuf"
import "hash"

model IndexEntry:
    mtime_s: int
    size: int
    mode: int
    oid: string
    path: string

fn _sort_index_entries(&entries: vector[IndexEntry]):
    n := list_size(entries)
    i := 0
    while i < n:
        j := i + 1
        while j < n:
            if entries[j].path < entries[i].path:
                tmp := entries[i]
                entries[(i)] = entries[j]
                entries[(j)] = tmp
            j = j + 1
        i = i + 1

fn index_read(git_dir: string) -> vector[IndexEntry]:
    out := vector[IndexEntry]()
    ip := sb_path_join(git_dir, "index")
    if path_exists(ip) == 0:
        return out
    raw := sb_read_file_bytes(ip)
    n := list_size(raw)
    if n < 32:
        return out
    // Check DIRC signature (68, 73, 82, 67) and version 2
    if raw[0] != 68 or raw[1] != 73 or raw[2] != 82 or raw[3] != 67:
        return out
    count := sb_read_u32_be(raw, 8)
    pos := 12
    idx := 0
    while idx < count and pos + 62 < n:
        mtime_s := sb_read_u32_be(raw, pos + 8)
        mode := sb_read_u32_be(raw, pos + 24)
        sz := sb_read_u32_be(raw, pos + 36)
        ob := vector[int]()
        oi := 0
        while oi < 20:
            ob.push(raw[pos + 40 + oi])
            oi = oi + 1
        oid := sb_bytes_to_hex(ob)
        name_start := pos + 62
        name_end := name_start
        while name_end < n and raw[name_end] != 0:
            name_end = name_end + 1
        pb := vector[int]()
        pi := name_start
        while pi < name_end:
            pb.push(raw[pi])
            pi = pi + 1
        path_s := sb_bytes_to_str(pb)
        out.push(IndexEntry(mtime_s, sz, mode, oid, path_s))
        entry_len := (name_end - pos) + 1
        pad := (8 - (entry_len % 8)) % 8
        pos = pos + entry_len + pad
        idx = idx + 1
    return out

fn index_write(git_dir: string, &entries: vector[IndexEntry]) -> int:
    _sort_index_entries(entries)
    buf := vector[int]()
    // DIRC v2 header
    buf.push(68)
    buf.push(73)
    buf.push(82)
    buf.push(67)
    sb_push_u32_be(buf, 2)
    sb_push_u32_be(buf, list_size(entries))

    i := 0
    n := list_size(entries)
    while i < n:
        e := entries[i]
        entry_start := list_size(buf)
        // ctime_s, ctime_ns, mtime_s, mtime_ns
        sb_push_u32_be(buf, e.mtime_s)
        sb_push_u32_be(buf, 0)
        sb_push_u32_be(buf, e.mtime_s)
        sb_push_u32_be(buf, 0)
        // dev, ino, mode, uid, gid, file_size
        sb_push_u32_be(buf, 0)
        sb_push_u32_be(buf, 0)
        m := e.mode
        if m == 0:
            m = 33188
        sb_push_u32_be(buf, m)
        sb_push_u32_be(buf, 1000)
        sb_push_u32_be(buf, 1000)
        sb_push_u32_be(buf, e.size)
        oid_raw := sb_hex_to_bytes(e.oid)
        while list_size(oid_raw) < 20:
            oid_raw.push(0)
        sb_append_bytes(buf, oid_raw)
        plen := len(e.path)
        flags := plen
        if flags > 4095:
            flags = 4095
        buf.push((flags >> 8) & 255)
        buf.push(flags & 255)
        pb := sb_str_to_bytes(e.path)
        sb_append_bytes(buf, pb)
        buf.push(0)
        cur_len := list_size(buf) - entry_start
        while cur_len % 8 != 0:
            buf.push(0)
            cur_len = cur_len + 1
        i = i + 1

    checksum := git_sha1_raw_20(buf)
    sb_append_bytes(buf, checksum)
    return sb_write_file_bytes(sb_path_join(git_dir, "index"), buf)

fn index_upsert(&entries: vector[IndexEntry], new_e: IndexEntry):
    i := 0
    n := list_size(entries)
    while i < n:
        if entries[i].path == new_e.path:
            entries[(i)] = new_e
            return
        i = i + 1
    entries.push(new_e)

fn index_remove(&entries: vector[IndexEntry], path: string) -> bool:
    out := vector[IndexEntry]()
    removed := false
    i := 0
    while i < list_size(entries):
        if entries[i].path == path:
            removed = true
        else:
            out.push(entries[i])
        i = i + 1
    entries = out
    return removed
