// Loose Git object database (.git/objects/xx/yyyy...), tree/commit/tag codecs

import "std/fs"
import "strbuf"
import "hash"
import "zlib_codec"

model GitObject:
    oid: string
    kind: string
    size: int
    payload: vector[int]

model TreeEntry:
    mode: string
    name: string
    oid: string

model CommitObj:
    oid: string
    tree_oid: string
    parents: vector[string]
    author: string
    committer: string
    message: string

fn obj_path(git_dir: string, oid: string) -> string:
    if len(oid) < 3:
        return ""
    return sb_path_join(git_dir, "objects/" + oid[0:2] + "/" + oid[2:len(oid)])

fn obj_exists(git_dir: string, oid: string) -> bool:
    p := obj_path(git_dir, oid)
    if len(p) == 0:
        return false
    return path_exists(p) == 1

fn obj_write(git_dir: string, kind: string, &payload: vector[int], write_disk: bool) -> string:
    raw := git_object_raw(kind, payload)
    oid := git_sha1_bytes(raw)
    if write_disk:
        sub := sb_path_join(git_dir, "objects/" + oid[0:2])
        ensure_dir(sub)
        dst := obj_path(git_dir, oid)
        if path_exists(dst) == 0:
            zl := git_zlib_compress(raw)
            sb_write_file_bytes(dst, zl)
    return oid

fn obj_read(git_dir: string, oid: string) -> GitObject:
    p := obj_path(git_dir, oid)
    if len(p) == 0 or path_exists(p) == 0:
        return GitObject("", "", 0, vector[int]())
    zl := sb_read_file_bytes(p)
    if list_size(zl) == 0:
        return GitObject("", "", 0, vector[int]())
    raw := git_zlib_decompress(zl)
    n := list_size(raw)
    sp := -1
    nul := -1
    i := 0
    while i < n:
        b := raw[i] & 255
        if b == 32 and sp < 0:
            sp = i
        elif b == 0:
            nul = i
            i = n
        i = i + 1
    if sp < 0 or nul <= sp:
        return GitObject("", "", 0, vector[int]())
    kind_b := vector[int]()
    ki := 0
    while ki < sp:
        kind_b.push(raw[ki])
        ki = ki + 1
    kind := sb_bytes_to_str(kind_b)
    sz_b := vector[int]()
    si := sp + 1
    while si < nul:
        sz_b.push(raw[si])
        si = si + 1
    sz := to_int(sb_bytes_to_str(sz_b))
    payload := vector[int]()
    pi := nul + 1
    while pi < n:
        payload.push(raw[pi])
        pi = pi + 1
    return GitObject(oid, kind, sz, payload)

fn obj_hash_file(git_dir: string, file_path: string, write_disk: bool) -> string:
    data := sb_read_file_bytes(file_path)
    return obj_write(git_dir, "blob", data, write_disk)

fn _tree_sort_key(e: TreeEntry) -> string:
    if e.mode == "40000" or e.mode == "040000":
        return e.name + "/"
    return e.name

fn _sort_tree_entries(&entries: vector[TreeEntry]):
    n := list_size(entries)
    i := 0
    while i < n:
        j := i + 1
        while j < n:
            if _tree_sort_key(entries[j]) < _tree_sort_key(entries[i]):
                tmp := entries[i]
                entries[(i)] = entries[j]
                entries[(j)] = tmp
            j = j + 1
        i = i + 1

fn obj_write_tree(git_dir: string, &entries: vector[TreeEntry]) -> string:
    _sort_tree_entries(entries)
    buf := vector[int]()
    n := list_size(entries)
    i := 0
    while i < n:
        e := entries[i]
        m := e.mode
        if m == "040000":
            m = "40000"
        hdr := sb_str_to_bytes(m + " " + e.name)
        sb_append_bytes(buf, hdr)
        buf.push(0)
        oid_raw := sb_hex_to_bytes(e.oid)
        sb_append_bytes(buf, oid_raw)
        i = i + 1
    return obj_write(git_dir, "tree", buf, true)

fn obj_parse_tree(&payload: vector[int]) -> vector[TreeEntry]:
    out := vector[TreeEntry]()
    n := list_size(payload)
    i := 0
    while i < n:
        sp := -1
        nul := -1
        j := i
        while j < n:
            b := payload[j] & 255
            if b == 32 and sp < 0:
                sp = j
            elif b == 0:
                nul = j
                j = n
            j = j + 1
        if sp < 0 or nul <= sp or nul + 20 >= n:
            return out
        mb := vector[int]()
        mi := i
        while mi < sp:
            mb.push(payload[mi])
            mi = mi + 1
        nb := vector[int]()
        ni := sp + 1
        while ni < nul:
            nb.push(payload[ni])
            ni = ni + 1
        ob := vector[int]()
        oi := 0
        while oi < 20:
            ob.push(payload[nul + 1 + oi])
            oi = oi + 1
        mode_s := sb_bytes_to_str(mb)
        if mode_s == "40000":
            mode_s = "040000"
        out.push(TreeEntry(mode_s, sb_bytes_to_str(nb), sb_bytes_to_hex(ob)))
        i = nul + 21
    return out

fn obj_write_commit(git_dir: string, tree_oid: string, &parents: vector[string], author: string, msg: string) -> string:
    txt := "tree " + tree_oid + "\n"
    pi := 0
    while pi < list_size(parents):
        if len(parents[pi]) == 40:
            txt = txt + "parent " + parents[pi] + "\n"
        pi = pi + 1
    who := author
    if len(who) == 0:
        who = "Cluster Git <git@cluster-lang.org> 1733577600 +0000"
    txt = txt + "author " + who + "\n"
    txt = txt + "committer " + who + "\n\n"
    txt = txt + sb_trim_nl(msg) + "\n"
    data := sb_str_to_bytes(txt)
    return obj_write(git_dir, "commit", data, true)

fn obj_parse_commit(oid: string, &payload: vector[int]) -> CommitObj:
    txt := sb_bytes_to_str(payload)
    lines := sb_split_lines(txt)
    tree_oid := ""
    parents := vector[string]()
    author := ""
    committer := ""
    msg := ""
    in_msg := false
    i := 0
    while i < list_size(lines):
        ln := lines[i]
        if in_msg:
            if len(msg) > 0:
                msg = msg + "\n"
            msg = msg + ln
        elif len(ln) == 0:
            in_msg = true
        elif len(ln) >= 45 and ln[0:5] == "tree ":
            tree_oid = ln[5:len(ln)]
        elif len(ln) >= 47 and ln[0:7] == "parent ":
            parents.push(ln[7:len(ln)])
        elif len(ln) > 7 and ln[0:7] == "author ":
            author = ln[7:len(ln)]
        elif len(ln) > 10 and ln[0:10] == "committer ":
            committer = ln[10:len(ln)]
        i = i + 1
    return CommitObj(oid, tree_oid, parents, author, committer, msg)

fn obj_write_tag(git_dir: string, target_oid: string, target_type: string, tag_name: string, tagger: string, msg: string) -> string:
    txt := "object " + target_oid + "\ntype " + target_type + "\ntag " + tag_name + "\n"
    who := tagger
    if len(who) == 0:
        who = "Cluster Git <git@cluster-lang.org> 1733577600 +0000"
    txt = txt + "tagger " + who + "\n\n" + sb_trim_nl(msg) + "\n"
    data := sb_str_to_bytes(txt)
    return obj_write(git_dir, "tag", data, true)
